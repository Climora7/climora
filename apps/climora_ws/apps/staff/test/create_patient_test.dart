import 'package:flutter_test/flutter_test.dart';
import 'package:staff/features/patients/domain/entities/patient.dart';
import 'package:staff/features/patients/domain/repositories/patients_repository.dart';
import 'package:staff/features/patients/domain/usecases/create_patient.dart';

class FakeRepo implements PatientsRepository {
  final List<Patient> saved = [];
  final List<Patient> existing = [];
  String? lastCreatedBy;

  @override
  Stream<List<Patient>> watchAll() => Stream.value(existing);

  @override
  Future<Patient?> findByFileNumber(String f) async {
    for (final p in existing) {
      if (p.fileNumber == f) return p;
    }
    return null;
  }

  @override
  Future<List<Patient>> findByPhone(String phone) async =>
      [for (final p in existing) if (p.phone == phone) p];

  @override
  Future<void> create(Patient patient, {required String createdBy}) async {
    saved.add(patient);
    lastCreatedBy = createdBy;
  }
}

void main() {
  late FakeRepo repo;
  late CreatePatient create;

  setUp(() {
    repo = FakeRepo();
    create = CreatePatient(repo, idGenerator: () => 'new-id');
  });

  Future<CreatePatientResult> run({
    String name = 'سارة محمد',
    String? phone,
    String? file,
    DateTime? birth,
    String? gender,
    String? emPhone,
    bool confirm = false,
  }) =>
      create(
        orgId: 'o1',
        createdBy: 'u1',
        fullName: name,
        phone: phone,
        fileNumber: file,
        birthDate: birth,
        gender: gender,
        emergencyContactPhone: emPhone,
        confirmDuplicate: confirm,
        now: DateTime(2026, 11, 14),
      );

  PatientIssue? issueOf(CreatePatientResult r) => r is PatientRejected ? r.issue : null;

  test('اسم قصير يُرفض ولا يُكتب شيء', () async {
    expect(issueOf(await run(name: ' س ')), PatientIssue.invalidName);
    expect(repo.saved, isEmpty);
  });

  test('موبايل 01 غير صالح يُرفض، وتليفون الطوارئ كذلك', () async {
    expect(issueOf(await run(phone: '01301234567')), PatientIssue.invalidPhone);
    expect(issueOf(await run(emPhone: '0100')), PatientIssue.invalidEmergencyPhone);
    expect(repo.saved, isEmpty);
  });

  test('تاريخ ميلاد في المستقبل يُرفض', () async {
    expect(issueOf(await run(birth: DateTime(2027, 1, 1))), PatientIssue.futureBirthDate);
  });

  test('رقم ملف مكرر محليًا يُرفض', () async {
    repo.existing.add(const Patient(id: 'x', orgId: 'o1', fullName: 'منى', fileNumber: '1042'));
    expect(issueOf(await run(file: ' 1042 ')), PatientIssue.duplicateFileNumber);
  });

  test('نفس الاسم والتليفون يطلب تأكيدًا، ثم يمرّ عند التأكيد', () async {
    repo.existing.add(const Patient(id: 'x', orgId: 'o1', fullName: 'سارة محمد', phone: '01001234567', fileNumber: '7'));
    final r = await run(name: 'ساره  محمد', phone: '+20 100 123 4567');
    expect(r, isA<PatientNeedsConfirmation>());
    expect((r as PatientNeedsConfirmation).existing.id, 'x');
    expect(repo.saved, isEmpty);

    final ok = await run(name: 'ساره  محمد', phone: '+20 100 123 4567', confirm: true);
    expect(ok, isA<PatientCreated>());
    expect(repo.saved, hasLength(1));
  });

  test('نفس التليفون باسم مختلف لا يطلب تأكيدًا (أخ/أخت مثلًا)', () async {
    repo.existing.add(const Patient(id: 'x', orgId: 'o1', fullName: 'منى علي', phone: '01001234567'));
    expect(await run(name: 'سارة محمد', phone: '01001234567'), isA<PatientCreated>());
  });

  test('النجاح: توحيد الهاتف وتنظيف الحقول وتمرير المنشئ', () async {
    final r = await run(
      name: '  سارة   محمد ',
      phone: '+20 100 123 4567',
      file: '  ',
      gender: 'other',
      emPhone: '0100-123-4568',
    );
    final p = (r as PatientCreated).patient;
    expect(p.id, 'new-id');
    expect(p.orgId, 'o1');
    expect(p.fullName, 'سارة محمد');
    expect(p.phone, '01001234567');
    expect(p.fileNumber, isNull);
    expect(p.gender, isNull); // قيد قاعدة البيانات: female أو male فقط
    expect(p.emergencyContactPhone, '01001234568');
    expect(repo.lastCreatedBy, 'u1');
  });

  test('النوع الصالح يُحفظ', () async {
    final p = ((await run(gender: 'female')) as PatientCreated).patient;
    expect(p.gender, 'female');
  });
}
