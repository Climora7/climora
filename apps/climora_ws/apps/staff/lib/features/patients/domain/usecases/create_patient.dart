import 'package:data/data.dart' show PhoneStatus, newUuid, normalizeArabic, normalizeEgyptPhone;
import 'package:staff/features/patients/domain/entities/patient.dart';
import 'package:staff/features/patients/domain/repositories/patients_repository.dart';

enum PatientIssue {
  invalidName,
  invalidPhone,
  invalidEmergencyPhone,
  duplicateFileNumber,
  futureBirthDate,
}

sealed class CreatePatientResult {
  const CreatePatientResult();
}

class PatientCreated extends CreatePatientResult {
  const PatientCreated(this.patient);
  final Patient patient;
}

class PatientRejected extends CreatePatientResult {
  const PatientRejected(this.issue);
  final PatientIssue issue;
}

/// يوجد مريض بنفس الاسم والتليفون. على الموظف أن يؤكد قبل إنشاء ملف ثانٍ.
class PatientNeedsConfirmation extends CreatePatientResult {
  const PatientNeedsConfirmation(this.existing);
  final Patient existing;
}

class CreatePatient {
  CreatePatient(this._repo, {String Function()? idGenerator})
      : _newId = idGenerator ?? newUuid;

  final PatientsRepository _repo;
  final String Function() _newId;

  Future<CreatePatientResult> call({
    required String orgId,
    required String createdBy,
    required String fullName,
    String? phone,
    String? fileNumber,
    DateTime? birthDate,
    String? gender,
    String? address,
    String? emergencyContactName,
    String? emergencyContactPhone,
    bool confirmDuplicate = false,
    DateTime? now,
  }) async {
    final name = fullName.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (name.length < 2) return const PatientRejected(PatientIssue.invalidName);

    final p = normalizeEgyptPhone(phone);
    if (p.status == PhoneStatus.invalid) {
      return const PatientRejected(PatientIssue.invalidPhone);
    }
    final ep = normalizeEgyptPhone(emergencyContactPhone);
    if (ep.status == PhoneStatus.invalid) {
      return const PatientRejected(PatientIssue.invalidEmergencyPhone);
    }
    if (birthDate != null && birthDate.isAfter(now ?? DateTime.now())) {
      return const PatientRejected(PatientIssue.futureBirthDate);
    }

    final file = fileNumber?.trim();
    final fileOrNull = (file == null || file.isEmpty) ? null : file;
    if (fileOrNull != null && await _repo.findByFileNumber(fileOrNull) != null) {
      return const PatientRejected(PatientIssue.duplicateFileNumber);
    }

    if (!confirmDuplicate && p.value != null) {
      final key = normalizeArabic(name);
      final same = (await _repo.findByPhone(p.value!))
          .where((x) => normalizeArabic(x.fullName) == key);
      if (same.isNotEmpty) return PatientNeedsConfirmation(same.first);
    }

    String? clean(String? s) {
      final t = s?.trim();
      return (t == null || t.isEmpty) ? null : t;
    }

    final patient = Patient(
      id: _newId(),
      orgId: orgId,
      fullName: name,
      fileNumber: fileOrNull,
      phone: p.value,
      birthDate: birthDate,
      gender: (gender == 'female' || gender == 'male') ? gender : null,
      address: clean(address),
      emergencyContactName: clean(emergencyContactName),
      emergencyContactPhone: ep.value,
    );
    await _repo.create(patient, createdBy: createdBy);
    return PatientCreated(patient);
  }
}
