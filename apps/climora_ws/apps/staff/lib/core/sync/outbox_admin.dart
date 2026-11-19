import 'dart:convert';

import 'package:staff/core/db/app_database.dart';

/// تعديل محلي رفضه الخادم وينتظر قرار الموظف.
class OutboxItem {
  const OutboxItem({
    required this.id,
    required this.table,
    required this.recordId,
    required this.summary,
    required this.attempts,
    this.lastError,
  });

  final String id;
  final String table;
  final String? recordId;
  final String summary; // اسم المريض مثلًا
  final int attempts;
  final String? lastError;
}

class OutboxAdmin {
  OutboxAdmin(this._db);
  final AppDatabase _db;

  Stream<List<OutboxItem>> watchAttention() => _db.watchAttentionEntries().map(
        (rows) => [
          for (final r in rows)
            () {
              final payload = Map<String, Object?>.from(jsonDecode(r.payload) as Map);
              return OutboxItem(
                id: r.entryId,
                table: r.targetTable,
                recordId: payload['id'] as String?,
                summary: (payload['full_name'] as String?) ?? (payload['id'] as String? ?? ''),
                attempts: r.attempts,
                lastError: r.lastError,
              );
            }(),
        ],
      );

  Future<void> retry(String id) => _db.retryOutboxEntry(id);
  Future<void> discard(String id) => _db.discardOutboxEntry(id);
}
