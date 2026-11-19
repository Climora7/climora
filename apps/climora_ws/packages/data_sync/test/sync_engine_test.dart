import 'package:data_sync/data_sync.dart';
import 'package:test/test.dart';

// ------------------------- fakes -------------------------

class FakeRemote implements RemoteSource {
  final Map<String, List<Map<String, Object?>>> tables = {};
  final List<Tombstone> tombstones = [];
  final List<PageRequest> requests = [];
  final List<List<Map<String, Object?>>> upserts = [];
  RemoteException? Function(String table, List<Map<String, Object?>> rows)? onUpsert;
  RemoteException? fetchError;

  @override
  Future<List<Map<String, Object?>>> fetchPage(PageRequest r) async {
    requests.add(r);
    if (fetchError != null) throw fetchError!;
    final rows = [...?tables[r.table.name]]..sort((a, b) {
        final c = (a['updated_at']! as String).compareTo(b['updated_at']! as String);
        return c != 0 ? c : (a['id']! as String).compareTo(b['id']! as String);
      });
    final filtered = rows.where((row) {
      final ts = row['updated_at']! as String;
      if (r.afterId == null) return ts.compareTo(r.after) > 0;
      final c = ts.compareTo(r.after);
      return c > 0 || (c == 0 && (row['id']! as String).compareTo(r.afterId!) > 0);
    });
    return filtered.take(r.limit).toList();
  }

  @override
  Future<void> upsertBatch(String table, List<Map<String, Object?>> rows) async {
    final err = onUpsert?.call(table, rows);
    if (err != null) throw err;
    upserts.add(rows);
  }

  @override
  Future<List<Tombstone>> fetchTombstones({
    required DateTime after,
    required int limit,
    required int offset,
  }) async =>
      tombstones.where((t) => t.deletedAt.isAfter(after)).skip(offset).take(limit).toList();
}

class FakeStore implements SyncStore {
  final Map<CursorKey, DateTime> cursors = {};
  DateTime? lastSync;
  final Map<String, Map<String, Map<String, Object?>>> rows = {};
  final List<OutboxEntry> outbox = [];

  @override
  Future<DateTime?> readCursor(CursorKey key) async => cursors[key];
  @override
  Future<void> writeCursor(CursorKey key, DateTime value) async => cursors[key] = value;
  @override
  Future<DateTime?> readLastSyncAt() async => lastSync;
  @override
  Future<void> writeLastSyncAt(DateTime value) async => lastSync = value;

  @override
  Future<void> applyPulled(String table, List<Map<String, Object?>> r) async {
    for (final row in r) {
      (rows[table] ??= {})[row['id']! as String] = row;
    }
  }

  @override
  Future<void> deleteLocal(String table, String id) async => rows[table]?.remove(id);

  @override
  Future<void> enqueue(OutboxEntry entry) async => outbox.add(entry);

  @override
  Future<List<OutboxEntry>> pendingOutbox({required int limit}) async =>
      outbox.where((e) => !e.needsAttention).take(limit).toList();

  @override
  Future<Set<String>> pendingRecordIds(String table) async => {
        for (final e in outbox)
          if (e.table == table) e.payload['id']! as String,
      };

  @override
  Future<void> removeOutbox(List<String> ids) async =>
      outbox.removeWhere((e) => ids.contains(e.id));

  @override
  Future<void> recordOutboxFailure(String id, String error,
      {required bool attention, required DateTime at}) async {
    final i = outbox.indexWhere((e) => e.id == id);
    outbox[i] = outbox[i].failed(error, attention: attention, at: at);
  }

  @override
  Future<void> wipeAll() async {
    cursors.clear();
    rows.clear();
    outbox.clear();
    lastSync = null;
  }
}

// ------------------------- helpers -------------------------

Map<String, Object?> patient(String id, String ts) =>
    {'id': id, 'updated_at': ts, 'full_name': id};

const patientsOnly = [
  SyncTable(
    name: 'patients',
    columns: 'id,updated_at',
    scopeKind: SyncScopeKind.org,
    scopeColumn: 'org_id',
  ),
];

const job = SyncJob(orgId: 'o1', clinicIds: ['c1'], tables: patientsOnly);

OutboxEntry entry(String id, {String table = 'patients', String? recordId}) => OutboxEntry(
      id: id,
      table: table,
      op: OutboxOp.upsert,
      payload: {'id': recordId ?? 'rec-$id'},
    );

void main() {
  late FakeRemote remote;
  late FakeStore store;
  final fixedNow = DateTime.utc(2026, 11, 14, 12);

  SyncEngine engine({int pageSize = 500}) => SyncEngine(
        remote: remote,
        store: store,
        clock: () => fixedNow,
        pageSize: pageSize,
      );

  setUp(() {
    remote = FakeRemote();
    store = FakeStore();
  });

  test('الجلب على صفحات، والمؤشر = أكبر updated_at من الخادم', () async {
    remote.tables['patients'] = [
      patient('a', '2026-11-01T10:00:00.000Z'),
      patient('b', '2026-11-02T10:00:00.000Z'),
      patient('c', '2026-11-03T10:00:00.000Z'),
      patient('d', '2026-11-04T10:00:00.000Z'),
      patient('e', '2026-11-05T10:00:00.000Z'),
    ];
    final report = await engine(pageSize: 2).run(job);
    expect(report.pulled, 5);
    expect(store.rows['patients']!.keys.toSet(), {'a', 'b', 'c', 'd', 'e'});
    expect(store.cursors[const CursorKey('patients', null)], DateTime.utc(2026, 11, 5, 10));
    expect(remote.requests.length, 3); // 2 + 2 + 1
  });

  test('المزامنة الثانية تبدأ من المؤشر - دقيقتين', () async {
    remote.tables['patients'] = [patient('a', '2026-11-10T10:00:00.000Z')];
    await engine().run(job);
    remote.requests.clear();
    await engine().run(job);
    expect(remote.requests.first.after, '2026-11-10T09:58:00.000Z');
    expect(remote.requests.first.afterId, isNull);
  });

  test('جلب كامل بعد أكثر من 30 يومًا يتجاهل المؤشر', () async {
    remote.tables['patients'] = [patient('a', '2026-11-10T10:00:00.000Z')];
    store.cursors[const CursorKey('patients', null)] = DateTime.utc(2026, 11, 10, 10);
    store.lastSync = fixedNow.subtract(const Duration(days: 40));
    final report = await engine().run(job);
    expect(report.fullResync, isTrue);
    expect(remote.requests.first.after, '1970-01-01T00:00:00.000Z');
  });

  test('تعديل محلي لم يُرسل لا يُستبدل بنسخة الخادم', () async {
    remote.tables['patients'] = [patient('x', '2026-11-10T10:00:00.000Z')];
    remote.onUpsert = (_, __) => const RemoteException(RemoteErrorKind.other, 'boom');
    store.outbox.add(entry('e1', recordId: 'x'));
    await engine().run(job);
    expect(store.rows['patients']?['x'], isNull);
  });

  test('الإرسال دفعات 200 بالترتيب', () async {
    for (var i = 0; i < 450; i++) {
      store.outbox.add(entry('e$i'));
    }
    final report = await engine().run(job);
    expect(report.pushed, 450);
    expect(remote.upserts.map((b) => b.length).toList(), [200, 200, 50]);
    expect(store.outbox, isEmpty);
  });

  test('تعارض في دفعة: نعزل الصف الفاسد ونرسل الباقي', () async {
    remote.onUpsert = (_, rows) => rows.any((r) => r['id'] == 'bad')
        ? const RemoteException(RemoteErrorKind.conflict, 'exclusion', code: '23P01')
        : null;
    store.outbox.addAll([entry('e1'), entry('e2', recordId: 'bad'), entry('e3')]);
    final report = await engine().run(job);
    expect(report.pushed, 2);
    expect(report.needsAttention, 1);
    expect(store.outbox.single.id, 'e2');
    expect(store.outbox.single.needsAttention, isTrue);
    expect(store.outbox.single.lastError, contains('23P01'));
  });

  test('انقطاع الشبكة: لا نزيد المحاولات ولا نجلب، والصفوف تبقى', () async {
    remote.onUpsert = (_, __) => const RemoteException(RemoteErrorKind.network, 'offline');
    store.outbox.add(entry('e1'));
    final report = await engine().run(job);
    expect(report.networkDown, isTrue);
    expect(report.pushed, 0);
    expect(store.outbox.single.attempts, 0);
    expect(remote.requests, isEmpty);
    expect(store.lastSync, isNull);
  });

  test('خطأ خادم متكرر ينتقل لـ "تحتاج انتباهك" بعد 5 محاولات', () async {
    remote.onUpsert = (_, __) => const RemoteException(RemoteErrorKind.other, 'invalid', code: '22P02');
    store.outbox.add(OutboxEntry(
      id: 'e1',
      table: 'patients',
      op: OutboxOp.upsert,
      payload: const {'id': 'r1'},
      attempts: 4,
      lastAttemptAt: fixedNow.subtract(const Duration(hours: 1)),
    ));
    final report = await engine().run(job);
    expect(report.needsAttention, 1);
    expect(store.outbox.single.needsAttention, isTrue);
  });

  test('صف في فترة التراجع لا يُرسل الآن', () async {
    store.outbox.add(OutboxEntry(
      id: 'e1',
      table: 'patients',
      op: OutboxOp.upsert,
      payload: const {'id': 'r1'},
      attempts: 3,
      lastAttemptAt: fixedNow.subtract(const Duration(seconds: 1)),
    ));
    final report = await engine().run(job);
    expect(report.pushed, 0);
    expect(remote.upserts, isEmpty);
    expect(store.outbox, hasLength(1));
  });

  test('المحذوفات: تُحذف محليًا، وتُتجاهل جداول خارج الخطة', () async {
    store.rows['patients'] = {'gone': patient('gone', '2026-11-01T00:00:00.000Z')};
    store.rows['visits'] = {'v1': patient('v1', '2026-11-01T00:00:00.000Z')};
    remote.tombstones.addAll([
      Tombstone(tableName: 'patients', recordId: 'gone', deletedAt: DateTime.utc(2026, 11, 9)),
      Tombstone(tableName: 'visits', recordId: 'v1', deletedAt: DateTime.utc(2026, 11, 9)),
    ]);
    await engine().run(job);
    expect(store.rows['patients']!.containsKey('gone'), isFalse);
    expect(store.rows['visits']!.containsKey('v1'), isTrue);
  });
}
