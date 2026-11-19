import 'package:data_sync/src/backoff.dart';
import 'package:data_sync/src/outbox_entry.dart';
import 'package:data_sync/src/ports.dart';
import 'package:data_sync/src/sync_models.dart';
import 'package:data_sync/src/sync_policy.dart';

/// محرك المزامنة (القسم 5): إرسال outbox ثم جلب التغييرات ثم المحذوفات.
/// يعتمد على واجهات فقط، فيُختبر بلا شبكة ولا قاعدة بيانات.
class SyncEngine {
  SyncEngine({
    required this.remote,
    required this.store,
    DateTime Function()? clock,
    this.pageSize = SyncPolicy.pageSize,
  }) : _clock = clock ?? DateTime.now;

  final RemoteSource remote;
  final SyncStore store;
  final int pageSize;
  final DateTime Function() _clock;

  Future<SyncReport> run(SyncJob job) async {
    final now = _clock().toUtc();
    final lastSync = await store.readLastSyncAt();
    final full = SyncPolicy.needsFullResync(lastSync, now);

    final push = await _push(now);
    var pulled = 0;

    if (!push.networkDown) {
      try {
        pulled += await _pullAll(job, full: full, now: now);
        pulled += await _pullTombstones(job, full: full);
        await store.writeLastSyncAt(now);
      } on RemoteException catch (e) {
        if (e.kind != RemoteErrorKind.network) rethrow;
        return SyncReport(
          pulled: pulled,
          pushed: push.pushed,
          needsAttention: push.attention,
          networkDown: true,
          fullResync: full,
        );
      }
    }

    return SyncReport(
      pulled: pulled,
      pushed: push.pushed,
      needsAttention: push.attention,
      networkDown: push.networkDown,
      fullResync: full,
    );
  }

  // ------------------------------ الجلب ------------------------------

  Future<int> _pullAll(SyncJob job, {required bool full, required DateTime now}) async {
    var total = 0;
    for (final table in job.tables) {
      final pending = await store.pendingRecordIds(table.name);
      if (table.scopeKind == SyncScopeKind.org) {
        total += await _pullTable(table, job.orgId, null, full, now, pending);
      } else {
        for (final clinicId in job.clinicIds) {
          total += await _pullTable(table, clinicId, clinicId, full, now, pending);
        }
      }
    }
    return total;
  }

  Future<int> _pullTable(
    SyncTable table,
    String scopeValue,
    String? clinicId,
    bool full,
    DateTime now,
    Set<String> pendingIds,
  ) async {
    final key = CursorKey(table.name, clinicId);
    final cursor = full ? null : await store.readCursor(key);
    final floor = cursor == null ? DateTime.utc(1970) : SyncPolicy.queryFloor(cursor);

    String after = floor.toIso8601String();
    String? afterId;
    DateTime? maxSeen = cursor;
    var total = 0;

    final windowFrom = table.windowColumn == null ? null : now.subtract(SyncPolicy.appointmentsPast);
    final windowTo = table.windowColumn == null ? null : now.add(SyncPolicy.appointmentsFuture);

    while (true) {
      final rows = await remote.fetchPage(PageRequest(
        table: table,
        scopeValue: scopeValue,
        after: after,
        afterId: afterId,
        limit: pageSize,
        windowFrom: windowFrom,
        windowTo: windowTo,
      ));
      if (rows.isEmpty) break;

      // لا نستبدل سجلًا عليه تعديل محلي لم يُرسل بعد.
      final apply = [for (final r in rows) if (!pendingIds.contains(r['id'])) r];
      if (apply.isNotEmpty) await store.applyPulled(table.name, apply);
      total += rows.length;

      final last = rows.last;
      after = last['updated_at']! as String; // القيمة الخام لحفظ الدقة
      afterId = last['id']! as String;
      maxSeen = SyncPolicy.nextCursor(
        maxSeen,
        [for (final r in rows) DateTime.parse(r['updated_at']! as String).toUtc()],
      );

      if (rows.length < pageSize) break;
    }

    if (maxSeen != null && maxSeen != cursor) {
      await store.writeCursor(key, maxSeen);
    }
    return total;
  }

  Future<int> _pullTombstones(SyncJob job, {required bool full}) async {
    const key = CursorKey('sync_tombstones', null);
    final cursor = full ? null : await store.readCursor(key);
    final floor = cursor == null ? DateTime.utc(1970) : SyncPolicy.queryFloor(cursor);
    final allowed = {for (final t in job.tables) t.name};
    final pendingCache = <String, Set<String>>{};

    var offset = 0;
    var total = 0;
    DateTime? maxSeen = cursor;

    while (true) {
      final page = await remote.fetchTombstones(after: floor, limit: pageSize, offset: offset);
      if (page.isEmpty) break;
      for (final t in page) {
        if (!allowed.contains(t.tableName)) continue;
        final pending = pendingCache[t.tableName] ??= await store.pendingRecordIds(t.tableName);
        if (pending.contains(t.recordId)) continue;
        await store.deleteLocal(t.tableName, t.recordId);
      }
      total += page.length;
      maxSeen = SyncPolicy.nextCursor(maxSeen, [for (final t in page) t.deletedAt.toUtc()]);
      if (page.length < pageSize) break;
      offset += page.length;
    }

    if (maxSeen != null && maxSeen != cursor) await store.writeCursor(key, maxSeen);
    return total;
  }

  // ------------------------------ الإرسال ------------------------------

  Future<_PushResult> _push(DateTime now) async {
    var pushed = 0;
    var attention = 0;

    while (true) {
      final pending = await store.pendingOutbox(limit: SyncPolicy.outboxBatchSize * 2);
      final due = [for (final e in pending) if (_isDue(e, now)) e];
      if (due.isEmpty) break;

      final table = due.first.table;
      final batch = due
          .takeWhile((e) => e.table == table && e.op == OutboxOp.upsert)
          .take(SyncPolicy.outboxBatchSize)
          .toList();

      if (batch.isEmpty) {
        // الحذف من التطبيق غير مدعوم بعد: لا نتجاهله بصمت.
        await store.recordOutboxFailure(due.first.id, 'delete غير مدعوم بعد', attention: true, at: now);
        attention++;
        continue;
      }

      try {
        await remote.upsertBatch(table, [for (final e in batch) e.payload]);
        await store.removeOutbox([for (final e in batch) e.id]);
        pushed += batch.length;
      } on RemoteException catch (e) {
        if (e.kind == RemoteErrorKind.network) {
          return _PushResult(pushed, attention, networkDown: true);
        }
        if (batch.length > 1) {
          // نعزل الصف المسبب بإرسال كل صف وحده.
          for (final entry in batch) {
            try {
              await remote.upsertBatch(table, [entry.payload]);
              await store.removeOutbox([entry.id]);
              pushed++;
            } on RemoteException catch (single) {
              if (single.kind == RemoteErrorKind.network) {
                return _PushResult(pushed, attention, networkDown: true);
              }
              if (await _recordFailure(entry, single, now)) attention++;
            }
          }
        } else if (await _recordFailure(batch.first, e, now)) {
          attention++;
        }
      }
    }
    return _PushResult(pushed, attention);
  }

  /// يرجع true إذا انتقل الصف لـ "تحتاج انتباهك".
  Future<bool> _recordFailure(OutboxEntry entry, RemoteException e, DateTime now) async {
    final toAttention = e.kind == RemoteErrorKind.conflict ||
        e.kind == RemoteErrorKind.forbidden ||
        entry.attempts + 1 >= SyncPolicy.maxOutboxAttempts;
    await store.recordOutboxFailure(
      entry.id,
      e.code == null ? e.message : '${e.code}: ${e.message}',
      attention: toAttention,
      at: now,
    );
    return toAttention;
  }

  bool _isDue(OutboxEntry e, DateTime now) {
    if (e.needsAttention) return false;
    if (e.attempts == 0 || e.lastAttemptAt == null) return true;
    return now.difference(e.lastAttemptAt!) >= outboxBackoff(e.attempts - 1);
  }
}

class _PushResult {
  const _PushResult(this.pushed, this.attention, {this.networkDown = false});
  final int pushed;
  final int attention;
  final bool networkDown;
}
