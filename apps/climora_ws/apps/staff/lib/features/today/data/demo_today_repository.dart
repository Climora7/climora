import 'package:data/data.dart' show AppointmentStatus;
import 'package:staff/features/today/domain/entities/queue_item.dart';
import 'package:staff/features/today/domain/entities/today_overview.dart';
import 'package:staff/features/today/domain/repositories/today_repository.dart';

/// بيانات تجريبية لعرض التصميم فقط. تُستبدل بمستودع يقرأ من Drift المحلي
/// دون أي تغيير في domain أو presentation.
class DemoTodayRepository implements TodayRepository {
  @override
  Stream<TodayOverview> watchToday({required String clinicId}) =>
      Stream.fromFuture(_load());

  Future<TodayOverview> _load() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    DateTime at(int h, int m) => day.add(Duration(hours: h, minutes: m));

    final items = <QueueItem>[
      QueueItem(id: '1', queueNumber: 1, patientName: 'سارة محمد', scheduledAt: at(10, 0), typeName: 'كشف', status: AppointmentStatus.completed, checkedInAt: at(9, 50)),
      QueueItem(id: '2', queueNumber: 2, patientName: 'منى عبد الله', scheduledAt: at(10, 20), typeName: 'متابعة', status: AppointmentStatus.completed, checkedInAt: at(10, 15)),
      QueueItem(id: '3', queueNumber: 3, patientName: 'هدى إبراهيم', scheduledAt: at(10, 40), typeName: 'كشف', status: AppointmentStatus.inConsultation, checkedInAt: at(10, 30)),
      QueueItem(id: '4', queueNumber: 4, patientName: 'نورهان أحمد', scheduledAt: at(11, 0), typeName: 'استشارة', status: AppointmentStatus.checkedIn, checkedInAt: now.subtract(const Duration(minutes: 35))),
      QueueItem(id: '5', queueNumber: 5, patientName: 'ياسمين خالد', scheduledAt: at(11, 20), typeName: 'كشف', status: AppointmentStatus.checkedIn, checkedInAt: now.subtract(const Duration(minutes: 18))),
      QueueItem(id: '6', queueNumber: 6, patientName: 'ريم السيد', scheduledAt: at(11, 40), typeName: 'متابعة', status: AppointmentStatus.confirmed),
      QueueItem(id: '7', queueNumber: 7, patientName: 'دعاء حسن', scheduledAt: at(12, 0), typeName: 'كشف', status: AppointmentStatus.booked),
      QueueItem(id: '8', queueNumber: 8, patientName: 'آية مصطفى', scheduledAt: at(12, 20), typeName: 'كشف', status: AppointmentStatus.cancelled),
    ];

    return TodayOverview(
      date: now,
      items: items,
      weekly: const [18, 22, 19, 25, 21, 16, 24],
      collectedToday: 4300,
    );
  }
}
