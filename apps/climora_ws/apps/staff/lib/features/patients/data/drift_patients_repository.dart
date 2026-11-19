import 'package:data/data.dart' show formatYmd, newUuid;
import 'package:data_sync/data_sync.dart';
import 'package:drift/drift.dart' show Value;
import 'package:staff/core/db/app_database.dart';
import 'package:staff/core/db/drift_sync_store.dart';
import 'package:staff/features/patients/domain/entities/patient.dart';
import 'package:staff/features/patients/domain/repositories/patients_repository.dart';

/// الصف الذي يُرسل للخادم (أسماء أعمدة قاعدة البيانات). دالة نقية لتُختبر.
Map<String, Object?> patientPayload(Patient p, {required String createdBy}) => {
      'id': p.id,
      'org_id': p.orgId,
      'full_name': p.fullName,
      'file_number': p.fileNumber,
      'phone': p.phone,
      'birth_date': p.birthDate == null ? null : formatYmd(p.birthDate!),
      'gender': p.gender,
      'address': p.address,
      'emergency_contact_name': p.emergencyContactName,
      'emergency_contact_phone': p.emergencyContactPhone,
      'created_by': createdBy,
    };

class DriftPatientsRepository implements PatientsRepository {
  DriftPatientsRepository(this._db);
  final AppDatabase _db;

  Patient _map(PatientRow r) => Patient(
        id: r.id,
        orgId: r.orgId,
        fullName: r.fullName,
        fileNumber: r.fileNumber,
        phone: r.phone,
        birthDate: r.birthDate == null ? null : DateTime.tryParse(r.birthDate!),
        gender: r.gender,
        address: r.address,
        emergencyContactName: r.emergencyContactName,
        emergencyContactPhone: r.emergencyContactPhone,
        userId: r.userId,
      );

  @override
  Stream<List<Patient>> watchAll() =>
      _db.watchAllPatients().map((rows) => [for (final r in rows) _map(r)]);

  @override
  Future<Patient?> findByFileNumber(String fileNumber) async {
    final rows = await _db.patientsByFileNumber(fileNumber);
    return rows.isEmpty ? null : _map(rows.first);
  }

  @override
  Future<List<Patient>> findByPhone(String phone) async =>
      [for (final r in await _db.patientsByPhone(phone)) _map(r)];

  @override
  Future<void> create(Patient p, {required String createdBy}) {
    final now = DateTime.now().toUtc().toIso8601String();
    return _db.transaction(() async {
      await _db.into(_db.localPatients).insertOnConflictUpdate(
            LocalPatientsCompanion.insert(
              id: p.id,
              orgId: p.orgId,
              fullName: p.fullName,
              updatedAt: now, // مؤقت: يُستبدل بقيمة الخادم عند أول جلب
              fileNumber: Value(p.fileNumber),
              phone: Value(p.phone),
              birthDate: Value(p.birthDate == null ? null : formatYmd(p.birthDate!)),
              gender: Value(p.gender),
              address: Value(p.address),
              emergencyContactName: Value(p.emergencyContactName),
              emergencyContactPhone: Value(p.emergencyContactPhone),
            ),
          );
      await DriftSyncStore(_db).enqueue(
        OutboxEntry(
          id: newUuid(),
          table: 'patients',
          op: OutboxOp.upsert,
          payload: patientPayload(p, createdBy: createdBy),
        ),
      );
    });
  }
}
