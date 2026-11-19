import 'package:staff/features/today/domain/entities/today_overview.dart';

abstract interface class TodayRepository {
  /// يبث ملخص اليوم من المصدر المحلي، ويتجدد تلقائيًا عند وصول بيانات جديدة.
  Stream<TodayOverview> watchToday({required String clinicId});
}
