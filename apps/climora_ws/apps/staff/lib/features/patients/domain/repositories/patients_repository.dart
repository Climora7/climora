import 'package:staff/features/patients/domain/entities/patient.dart';

abstract interface class PatientsRepository {
  /// يبث كل المرضى النشطين من المصدر المحلي مرتّبين بالاسم.
  Stream<List<Patient>> watchAll();

  Future<Patient?> findByFileNumber(String fileNumber);
  Future<List<Patient>> findByPhone(String phone);

  /// يكتب محليًا ويضيف للـ outbox في عملية واحدة (أوفلاين أولًا).
  Future<void> create(Patient patient, {required String createdBy});
}
