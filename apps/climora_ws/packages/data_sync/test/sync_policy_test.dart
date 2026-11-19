import 'package:data_sync/data_sync.dart';
import 'package:test/test.dart';

void main() {
  final now = DateTime.utc(2026, 11, 14, 12);

  test('الجلسة أوفلاين 7 أيام بالضبط مسموحة وبعدها لا', () {
    expect(
      SessionPolicy.canWorkOffline(
        lastSuccessfulLogin: now.subtract(const Duration(days: 7)),
        now: now,
      ),
      isTrue,
    );
    expect(
      SessionPolicy.canWorkOffline(
        lastSuccessfulLogin: now.subtract(const Duration(days: 7, seconds: 1)),
        now: now,
      ),
      isFalse,
    );
  });

  test('مزامنة كاملة عند غياب المؤشر أو بعد أكثر من 30 يومًا', () {
    expect(SyncPolicy.needsFullResync(null, now), isTrue);
    expect(
      SyncPolicy.needsFullResync(now.subtract(const Duration(days: 30)), now),
      isFalse,
    );
    expect(
      SyncPolicy.needsFullResync(now.subtract(const Duration(days: 31)), now),
      isTrue,
    );
  });

  test('الحد الأدنى للاستعلام = المؤشر - دقيقتين', () {
    expect(
      SyncPolicy.queryFloor(now),
      now.subtract(const Duration(minutes: 2)),
    );
  });

  test('المؤشر الجديد أكبر updated_at من الخادم فقط', () {
    final a = DateTime.utc(2026, 11, 1);
    final b = DateTime.utc(2026, 11, 5);
    expect(SyncPolicy.nextCursor(null, [a, b]), b);
    expect(SyncPolicy.nextCursor(b, [a]), b);
    expect(SyncPolicy.nextCursor(null, const []), isNull);
  });

  test('عضوية معطلة تعني مسح المحلي', () {
    expect(SyncPolicy.mustWipeLocalData(membershipActive: false), isTrue);
    expect(SyncPolicy.mustWipeLocalData(membershipActive: true), isFalse);
  });

  test('backoff أسّي بسقف 5 دقائق', () {
    expect(outboxBackoff(0), const Duration(seconds: 2));
    expect(outboxBackoff(1), const Duration(seconds: 4));
    expect(outboxBackoff(3), const Duration(seconds: 16));
    expect(outboxBackoff(30), const Duration(minutes: 5));
  });

  test('فشل بتعارض موعد يرفع علم "تحتاج انتباهك" ويزيد المحاولات', () {
    const e = OutboxEntry(id: '1', table: 'appointments', op: OutboxOp.upsert, payload: {});
    final f = e.failed('23P01', attention: true);
    expect(f.attempts, 1);
    expect(f.needsAttention, isTrue);
  });
}
