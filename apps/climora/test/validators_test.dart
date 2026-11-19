import '../lib/core/util/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalizeEgyptPhone', () {
    test('accepts local, +20 and 0020 forms', () {
      expect(normalizeEgyptPhone('01012345678'), '+201012345678');
      expect(normalizeEgyptPhone('+20 101 234 5678'), '+201012345678');
      expect(normalizeEgyptPhone('00201112345678'), '+201112345678');
    });
    test('accepts Arabic-Indic digits', () {
      expect(normalizeEgyptPhone('٠١٠١٢٣٤٥٦٧٨'), '+201012345678');
    });
    test('rejects invalid numbers', () {
      expect(normalizeEgyptPhone('01312345678'), isNull);
      expect(normalizeEgyptPhone('0101234'), isNull);
      expect(normalizeEgyptPhone('abc'), isNull);
    });
  });

  group('Validators', () {
    test('email', () {
      expect(Validators.email('a@b.co'), isNull);
      expect(Validators.email('bad'), isNotNull);
      expect(Validators.email('  '), isNotNull);
    });
    test('password needs 8+ chars', () {
      expect(Validators.password('1234567'), isNotNull);
      expect(Validators.password('12345678'), isNull);
    });
    test('full name needs four parts', () {
      expect(Validators.fullName('Mina'), isNotNull);
      expect(Validators.fullName('Mina Heshmat'), isNotNull);
      expect(Validators.fullName('مينا حشمت جرجس ساويرس'), isNull);
      expect(Validators.fullName('مينا حشمت جرجس 123'), isNotNull);
    });
    test('whatsapp', () {
      expect(Validators.whatsapp('01012345678'), isNull);
      expect(Validators.whatsapp(''), isNotNull);
      expect(Validators.whatsapp('123'), isNotNull);
    });
    test('confirm password', () {
      final v = Validators.confirm(() => 'secret123');
      expect(v('secret123'), isNull);
      expect(v('other'), isNotNull);
    });
  });

  test('passwordStrength grows with complexity', () {
    expect(passwordStrength(''), 0);
    expect(passwordStrength('abc'), 0);
    expect(passwordStrength('abcdefgh'), 1);
    expect(passwordStrength('Abcdefgh1'), 3);
    expect(passwordStrength('Abcdefgh1!'), 4);
  });
}
