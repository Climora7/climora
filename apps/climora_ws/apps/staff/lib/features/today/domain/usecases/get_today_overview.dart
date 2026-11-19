import 'package:staff/features/today/domain/entities/today_overview.dart';
import 'package:staff/features/today/domain/repositories/today_repository.dart';

class GetTodayOverview {
  const GetTodayOverview(this._repository);
  final TodayRepository _repository;

  Stream<TodayOverview> call({required String clinicId}) =>
      _repository.watchToday(clinicId: clinicId);
}
