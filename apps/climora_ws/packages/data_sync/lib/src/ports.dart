import 'package:data_sync/src/outbox_entry.dart';
import 'package:data_sync/src/sync_models.dart';
import 'package:data_sync/src/sync_policy.dart';

/// الخادم (Supabase). يرمي RemoteException فقط.
abstract interface class RemoteSource {
  Future<List<Map<String, Object?>>> fetchPage(PageRequest request);

  Future<void> upsertBatch(String table, List<Map<String, Object?>> rows);

  Future<List<Tombstone>> fetchTombstones({
    required DateTime after,
    required int limit,
    required int offset,
  });
}

/// التخزين المحلي (Drift). المنفّذ الحقيقي في تطبيق الموظفين.
abstract interface class SyncStore {
  Future<DateTime?> readCursor(CursorKey key);
  Future<void> writeCursor(CursorKey key, DateTime value);

  Future<DateTime?> readLastSyncAt();
  Future<void> writeLastSyncAt(DateTime value);

  /// upsert على المحلي. الصفوف خام كما جاءت من الخادم.
  Future<void> applyPulled(String table, List<Map<String, Object?>> rows);
  Future<void> deleteLocal(String table, String id);

  Future<void> enqueue(OutboxEntry entry);

  /// الصفوف المرشحة للإرسال بترتيب الإضافة، بدون ما يحتاج انتباهًا.
  Future<List<OutboxEntry>> pendingOutbox({required int limit});

  /// معرّفات السجلات التي عليها تعديل محلي لم يُرسل (لحمايتها من الاستبدال).
  Future<Set<String>> pendingRecordIds(String table);

  Future<void> removeOutbox(List<String> entryIds);
  Future<void> recordOutboxFailure(
    String entryId,
    String error, {
    required bool attention,
    required DateTime at,
  });

  /// مسح كل البيانات المحلية (عضوية معطلة أو تسجيل خروج).
  Future<void> wipeAll();
}
