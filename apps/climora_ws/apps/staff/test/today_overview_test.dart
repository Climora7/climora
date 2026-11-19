import 'package:data/data.dart' show AppointmentStatus;
import 'package:flutter_test/flutter_test.dart';
import 'package:staff/features/today/domain/entities/queue_item.dart';
import 'package:staff/features/today/domain/entities/today_overview.dart';

QueueItem item(String id, AppointmentStatus s, {int number = 1, DateTime? checkedIn, DateTime? at}) =>
    QueueItem(
      id: id,
      queueNumber: number,
      patientName: id,
      scheduledAt: at ?? DateTime(2026, 11, 14, 10),
      typeName: 'كشف',
      status: s,
      checkedInAt: checkedIn,
    );

void main() {
  final now = DateTime(2026, 11, 14, 10, 30);

  TodayOverview make(List<QueueItem> items) =>
      TodayOverview(date: now, items: items, weekly: const [1, 2]);

  test('التالي = الأقدم تسجيلًا للوصول، لا الأصغر في queue_number', () {
    final o = make([
      item('A', AppointmentStatus.checkedIn, number: 1, checkedIn: DateTime(2026, 11, 14, 10, 0)),
      item('B', AppointmentStatus.checkedIn, number: 1, checkedIn: DateTime(2026, 11, 14, 9, 30)),
      item('C', AppointmentStatus.completed),
    ]);
    expect(o.nextPatient?.id, 'B');
    expect(o.waiting, 2);
  });

  test('متوسط الانتظار للحاضرين فقط، ويُرجع null عند عدم وجود منتظرين', () {
    final o = make([
      item('A', AppointmentStatus.checkedIn, checkedIn: DateTime(2026, 11, 14, 10, 0)),
      item('B', AppointmentStatus.checkedIn, checkedIn: DateTime(2026, 11, 14, 9, 30)),
      item('C', AppointmentStatus.completed, checkedIn: DateTime(2026, 11, 14, 8, 0)),
    ]);
    expect(o.averageWaitMinutes(now), 45); // (30 + 60) / 2
    expect(make([item('C', AppointmentStatus.completed)]).averageWaitMinutes(now), isNull);
  });

  test('العدّادات تفصل الملغي والتغيّب عن المنتهي', () {
    final o = make([
      item('1', AppointmentStatus.cancelled),
      item('2', AppointmentStatus.noShow),
      item('3', AppointmentStatus.completed),
      item('4', AppointmentStatus.inConsultation),
    ]);
    expect(o.cancelledOrNoShow, 2);
    expect(o.completed, 1);
    expect(o.inConsultation, 1);
    expect(o.total, 4);
  });

  test('زمن الانتظار لا يكون سالبًا', () {
    final o = make([item('A', AppointmentStatus.checkedIn, checkedIn: DateTime(2026, 11, 14, 11))]);
    expect(o.waitingMinutes(o.items.first, now), 0);
  });
}
