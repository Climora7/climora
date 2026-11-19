import 'package:data/data.dart' show AppointmentStatus;
import 'package:staff/features/today/domain/entities/queue_item.dart';

class TodayOverview {
  const TodayOverview({
    required this.date,
    required this.items,
    required this.weekly,
    this.collectedToday,
  });

  final DateTime date;
  final List<QueueItem> items;

  /// عدد المواعيد لآخر 7 أيام (للخط الصغير).
  final List<double> weekly;

  /// إيراد اليوم بالجنيه. null يعني أن الدور لا يراه.
  final int? collectedToday;

  int get total => items.length;
  int get waiting => _count(AppointmentStatus.checkedIn);
  int get inConsultation => _count(AppointmentStatus.inConsultation);
  int get completed => _count(AppointmentStatus.completed);
  int get cancelledOrNoShow =>
      _count(AppointmentStatus.cancelled) + _count(AppointmentStatus.noShow);

  int _count(AppointmentStatus s) => items.where((i) => i.status == s).length;

  /// الجدول الزمني حسب وقت الموعد.
  List<QueueItem> get schedule =>
      [...items]..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

  /// ترتيب الدور بـ checked_in_at (لا بـ queue_number، فقد يتكرر).
  List<QueueItem> get waitingQueue {
    final w = items.where((i) => i.status == AppointmentStatus.checkedIn).toList()
      ..sort((a, b) => (a.checkedInAt ?? a.scheduledAt)
          .compareTo(b.checkedInAt ?? b.scheduledAt));
    return w;
  }

  QueueItem? get nextPatient {
    final q = waitingQueue;
    return q.isEmpty ? null : q.first;
  }

  int waitingMinutes(QueueItem item, DateTime now) {
    final since = item.checkedInAt ?? item.scheduledAt;
    final m = now.difference(since).inMinutes;
    return m < 0 ? 0 : m;
  }

  int? averageWaitMinutes(DateTime now) {
    final q = waitingQueue;
    if (q.isEmpty) return null;
    final sum = q.fold<int>(0, (a, i) => a + waitingMinutes(i, now));
    return (sum / q.length).round();
  }
}
