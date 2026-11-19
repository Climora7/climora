/// ثوابت وقواعد المزامنة (القسم 5). منطق خالص بلا اعتماد على قاعدة بيانات.
abstract final class SyncPolicy {
  static const pageSize = 500;
  static const outboxBatchSize = 200;
  static const cursorOverlap = Duration(minutes: 2);
  static const fullResyncAfter = Duration(days: 30);
  static const periodicInterval = Duration(minutes: 5);
  static const writeDebounce = Duration(seconds: 3);

  /// نافذة المواعيد المحلية: من 7 أيام مضت إلى 60 يومًا قادمة.
  static const appointmentsPast = Duration(days: 7);
  static const appointmentsFuture = Duration(days: 60);

  /// بعد هذا العدد من فشل الخادم (غير الشبكة) ينتقل الصف لشاشة "تحتاج انتباهك".
  static const maxOutboxAttempts = 5;

  /// جلب كامل من الصفر لو لا توجد مزامنة سابقة أو مرّ أكثر من 30 يومًا.
  static bool needsFullResync(DateTime? lastSync, DateTime now) =>
      lastSync == null || now.difference(lastSync) > fullResyncAfter;

  /// الاستعلام: updated_at > (cursor - دقيقتين)، والتكرار يتحمله upsert.
  static DateTime queryFloor(DateTime cursor) => cursor.subtract(cursorOverlap);

  /// المؤشر الجديد = أكبر updated_at وصلك من الخادم (لا تستخدم ساعة الجهاز أبدًا).
  static DateTime? nextCursor(DateTime? current, Iterable<DateTime> serverUpdatedAt) {
    DateTime? best = current;
    for (final t in serverUpdatedAt) {
      if (best == null || t.isAfter(best)) best = t;
    }
    return best;
  }

  /// عضوية معطلة أو مفقودة => امسح قاعدة البيانات المحلية فورًا.
  static bool mustWipeLocalData({required bool membershipActive}) =>
      !membershipActive;
}

/// مفتاح المؤشر: لكل جدول ولكل عيادة.
class CursorKey {
  const CursorKey(this.table, this.clinicId);
  final String table;
  final String? clinicId;

  @override
  bool operator ==(Object other) =>
      other is CursorKey && other.table == table && other.clinicId == clinicId;

  @override
  int get hashCode => Object.hash(table, clinicId);

  @override
  String toString() => '$table@${clinicId ?? '*'}';
}
