import 'package:data/data.dart';
import 'package:data_sync/data_sync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// تنفيذ RemoteSource على Supabase. أي خطأ غير Postgrest يُعامل كانقطاع شبكة.
class SupabaseRemoteSource implements RemoteSource {
  SupabaseClient get _c => ClimoraClient.instance;

  @override
  Future<List<Map<String, Object?>>> fetchPage(PageRequest r) async {
    try {
      var q = _c
          .from(r.table.name)
          .select(r.table.columns)
          .eq(r.table.scopeColumn, r.scopeValue);

      final col = r.table.windowColumn;
      if (col != null && r.windowFrom != null && r.windowTo != null) {
        q = q
            .gte(col, r.windowFrom!.toUtc().toIso8601String())
            .lte(col, r.windowTo!.toUtc().toIso8601String());
      }

      q = r.afterId == null
          ? q.gt('updated_at', r.after)
          : q.or(
              'updated_at.gt.${r.after},'
              'and(updated_at.eq.${r.after},id.gt.${r.afterId})',
            );

      final rows = await q
          .order('updated_at', ascending: true)
          .order('id', ascending: true)
          .limit(r.limit);
      return [for (final row in rows) Map<String, Object?>.from(row)];
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<void> upsertBatch(String table, List<Map<String, Object?>> rows) async {
    try {
      await _c.from(table).upsert(rows, onConflict: 'id');
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<List<Tombstone>> fetchTombstones({
    required DateTime after,
    required int limit,
    required int offset,
  }) async {
    try {
      final rows = await _c
          .from('sync_tombstones')
          .select('table_name,record_id,deleted_at')
          .gt('deleted_at', after.toUtc().toIso8601String())
          .order('deleted_at', ascending: true)
          .order('id', ascending: true)
          .range(offset, offset + limit - 1);
      return [
        for (final r in rows)
          Tombstone(
            tableName: r['table_name'] as String,
            recordId: r['record_id'] as String,
            deletedAt: DateTime.parse(r['deleted_at'] as String).toUtc(),
          ),
      ];
    } catch (e) {
      throw _map(e);
    }
  }

  RemoteException _map(Object e) {
    if (e is RemoteException) return e;
    if (e is PostgrestException) {
      final code = e.code;
      final kind = switch (code) {
        kPgExclusionViolation || '23505' || '22023' => RemoteErrorKind.conflict,
        kPgInsufficientPrivilege => RemoteErrorKind.forbidden,
        _ => RemoteErrorKind.other,
      };
      return RemoteException(kind, e.message, code: code);
    }
    return RemoteException(RemoteErrorKind.network, e.toString());
  }
}
