import 'package:data/data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  myAccountStatusTests();
  test('newUuid: صيغة v4 صحيحة وغير مكررة', () {
    final re = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');
    final seen = <String>{};
    for (var i = 0; i < 2000; i++) {
      final id = newUuid();
      expect(re.hasMatch(id), isTrue, reason: id);
      seen.add(id);
    }
    expect(seen.length, 2000);
  });

  group('parseBirthDate', () {
    test('الصيغ المقبولة', () {
      expect(parseBirthDate('2001-04-23'), DateTime(2001, 4, 23));
      expect(parseBirthDate('2001/4/3'), DateTime(2001, 4, 3));
      expect(parseBirthDate('23/04/2001'), DateTime(2001, 4, 23));
      expect(parseBirthDate('٢٣-٠٤-٢٠٠١'), DateTime(2001, 4, 23));
      expect(parseBirthDate('  1999-12-31 '), DateTime(1999, 12, 31));
    });
    test('الرفض', () {
      expect(parseBirthDate(null), isNull);
      expect(parseBirthDate(''), isNull);
      expect(parseBirthDate('31/02/2001'), isNull);
      expect(parseBirthDate('2001-13-01'), isNull);
      expect(parseBirthDate('abc'), isNull);
      expect(parseBirthDate('23.04.2001'), isNull);
    });
    test('formatYmd', () {
      expect(formatYmd(DateTime(2001, 4, 3)), '2001-04-03');
    });
  });
}

void myAccountStatusTests() {
  group('MyAccountStatus.fromRpc', () {
    test('صف واحد أو قائمة بصف', () {
      final a = MyAccountStatus.fromRpc({'status': 'suspended', 'suspended_reason': 'مخالفة'});
      expect(a!.isSuspended, isTrue);
      expect(a.suspendedReason, 'مخالفة');
      final b = MyAccountStatus.fromRpc([
        {'status': 'active', 'suspended_reason': null}
      ]);
      expect(b!.isSuspended, isFalse);
    });
    test('قيم غير متوقعة', () {
      expect(MyAccountStatus.fromRpc(null), isNull);
      expect(MyAccountStatus.fromRpc(const []), isNull);
      expect(MyAccountStatus.fromRpc('x'), isNull);
    });
  });
}
