import 'package:data/data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Membership.fromJson بأسماء أعمدة قاعدة البيانات الحقيقية', () {
    final m = Membership.fromJson({
      'id': 'm1',
      'user_id': 'u1',
      'org_id': 'o1',
      'clinic_id': 'c1',
      'role': 'secretary',
      'is_active': true,
      'clinic': {
        'id': 'c1',
        'org_id': 'o1',
        'name': 'عيادة النساء والتوليد',
        'room_label': '1',
        'specialty_pack_id': 'p1',
        'is_active': true,
      },
    });
    expect(m.role, AppRole.secretary);
    expect(m.clinic?.name, 'عيادة النساء والتوليد');
  });

  test('org_admin بدون عيادة', () {
    final m = Membership.fromJson({
      'id': 'm2',
      'user_id': 'u1',
      'org_id': 'o1',
      'clinic_id': null,
      'role': 'org_admin',
      'is_active': true,
      'clinic': null,
    });
    expect(m.role, AppRole.orgAdmin);
    expect(m.clinic, isNull);
  });

  test('دور غير معروف يرمي FormatException ولا يمرّ بصمت', () {
    expect(() => AppRole.fromWire('nurse'), throwsFormatException);
  });
}
