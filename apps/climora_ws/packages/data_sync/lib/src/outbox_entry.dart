enum OutboxOp { upsert, delete }

/// صف في outbox المحلي: يُحفظ أولًا محليًا ثم يُرسل بالترتيب عند توفر الاتصال.
class OutboxEntry {
  const OutboxEntry({
    required this.id,
    required this.table,
    required this.op,
    required this.payload,
    this.attempts = 0,
    this.lastError,
    this.lastAttemptAt,
    this.needsAttention = false,
  });

  final String id;
  final String table;
  final OutboxOp op;
  final Map<String, Object?> payload;
  final int attempts;
  final String? lastError;
  final DateTime? lastAttemptAt;

  /// تعارض موعد (23P01) أو رفض صلاحية لا يُتجاهل: يُنقل لشاشة "تحتاج انتباهك".
  final bool needsAttention;

  OutboxEntry failed(String error, {bool attention = false, DateTime? at}) =>
      OutboxEntry(
        id: id,
        table: table,
        op: op,
        payload: payload,
        attempts: attempts + 1,
        lastError: error,
        lastAttemptAt: at ?? lastAttemptAt,
        needsAttention: attention || needsAttention,
      );
}
