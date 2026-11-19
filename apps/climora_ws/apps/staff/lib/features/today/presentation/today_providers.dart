import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:staff/app/config.dart';
import 'package:staff/app/providers.dart';
import 'package:staff/core/sync/sync_providers.dart';
import 'package:staff/features/today/data/demo_today_repository.dart';
import 'package:staff/features/today/data/local_today_repository.dart';
import 'package:staff/features/today/domain/entities/today_overview.dart';
import 'package:staff/features/today/domain/repositories/today_repository.dart';
import 'package:staff/features/today/domain/usecases/get_today_overview.dart';

final todayRepositoryProvider = Provider<TodayRepository>(
  (ref) => kDemoData
      ? DemoTodayRepository()
      : LocalTodayRepository(ref.watch(appDatabaseProvider)),
);

final getTodayOverviewProvider = Provider<GetTodayOverview>(
  (ref) => GetTodayOverview(ref.watch(todayRepositoryProvider)),
);

final todayOverviewProvider =
    StreamProvider.autoDispose<TodayOverview>((ref) {
  final clinicId = ref.watch(activeContextProvider.select((c) => c?.clinicId));
  if (clinicId == null) {
    return Stream.error(StateError('لا توجد عيادة نشطة'));
  }
  return ref.watch(getTodayOverviewProvider)(clinicId: clinicId);
});
