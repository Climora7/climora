import 'package:flutter_test/flutter_test.dart';
import 'package:staff/features/patients/data/drift_patients_repository.dart';
import 'package:staff/features/patients/domain/entities/patient.dart';
import 'package:staff/features/patients/domain/patient_search.dart';

const ahmed = Patient(id: '1', orgId: 'o', fullName: 'أحمد إبراهيم', fileNumber: 'F-100', phone: '01001234567');
const mona = Patient(id: '2', orgId: 'o', fullName: 'منى علي', fileNumber: '2001', phone: '01112223334');
const hoda = Patient(id: '3', orgId: 'o', fullName: 'هدى', phone: '0233445566');

void main() {
  final all = [ahmed, mona, hoda];

  test('الاسم بدون همزات يطابق الاسم بهمزات', () {
    expect(filterPatients(all, 'احمد'), [ahmed]);
    expect(filterPatients(all, 'ابراهيم'), [ahmed]);
    expect(filterPatients(all, 'مني'), [mona]); // ى/ي
  });

  test('التليفون بصيغ مختلفة', () {
    expect(filterPatients(all, '+20 100 123 4567'), [ahmed]);
    expect(filterPatients(all, '01112223334'), [mona]);
    expect(filterPatients(all, '3334'), [mona]);
  });

  test('رقم الملف', () {
    expect(filterPatients(all, 'f-100'), [ahmed]);
    expect(filterPatients(all, '2001'), [mona]);
  });

  test('بحث فارغ يعرض الكل حتى الحد، ولا نتائج لغير المطابق', () {
    expect(filterPatients(all, ''), all);
    expect(filterPatients(all, '', limit: 2), [ahmed, mona]);
    expect(filterPatients(all, 'زززز'), isEmpty);
  });

  test('payload الإرسال بأسماء أعمدة قاعدة البيانات', () {
    final payload = patientPayload(
      Patient(
        id: 'p1',
        orgId: 'o1',
        fullName: 'سارة محمد',
        fileNumber: '9',
        phone: '01001234567',
        birthDate: DateTime(2001, 4, 3),
        gender: 'female',
      ),
      createdBy: 'u1',
    );
    expect(payload['id'], 'p1');
    expect(payload['org_id'], 'o1');
    expect(payload['full_name'], 'سارة محمد');
    expect(payload['birth_date'], '2001-04-03');
    expect(payload['gender'], 'female');
    expect(payload['created_by'], 'u1');
    expect(payload.containsKey('user_id'), isFalse); // لا نمس ملكية الحساب من هنا
  });
}
