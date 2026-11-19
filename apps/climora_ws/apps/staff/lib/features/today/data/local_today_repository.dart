import 'package:data/data.dart' show AppointmentStatus;
import 'package:flutter/foundation.dart';
import 'package:staff/core/db/app_database.dart';
import 'package:staff/features/today/domain/entities/queue_item.dart';
import 'package:staff/features/today/domain/entities/today_overview.dart';
import 'package:staff/features/today/domain/repositories/today_repository.dart';

/// يقرأ من قاعدة البيانات المحلية (Drift) دائمًا، لا من الخادم مباشرة (القسم 5).
class LocalTodayRepository implements TodayRepository {
  LocalTodayRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<TodayOverview> watchToday({required String clinicId}) async* {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day + 1);

    await for (final rows in _db.watchAppointmentsBetween(
      clinicId,
      start.toUtc().toIso8601String(),
      end.toUtc().toIso8601String(),
    )) {
      final weekly = await _db.weeklyCounts(clinicId, now);
      yield TodayOverview(
        date: now,
        items: [for (final r in rows) _toItem(r)],
        weekly: weekly,
        collectedToday: null, // المدفوعات لم تُزامَن بعد
      );
    }
  }

  QueueItem _toItem(TodayAppointmentRow r) {
    final a = r.appointment;
    return QueueItem(
      id: a.id,
      queueNumber: a.queueNumber,
      patientName: r.patientName ?? '—',
      scheduledAt: DateTime.parse(a.startsAt).toLocal(),
      typeName: r.typeName ?? '',
      status: _status(a.status),
      checkedInAt: a.checkedInAt == null ? null : DateTime.parse(a.checkedInAt!).toLocal(),
    );
  }

  AppointmentStatus _status(String wire) {
    try {
      return AppointmentStatus.fromWire(wire);
    } on FormatException catch (e) {
      debugPrint('حالة موعد غير معروفة: ${e.message}');
      return AppointmentStatus.booked;
    }
  }
}
