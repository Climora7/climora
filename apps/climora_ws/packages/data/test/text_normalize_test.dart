import 'package:data/data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalizeArabic', () {
    test('يوحّد الهمزات والياء والتاء المربوطة ويزيل التشكيل', () {
      expect(normalizeArabic('أَحْمَد'), normalizeArabic('احمد'));
      expect(normalizeArabic('إبراهيم'), normalizeArabic('ابراهيم'));
      expect(normalizeArabic('منى'), normalizeArabic('مني'));
      expect(normalizeArabic('فاطمة'), normalizeArabic('فاطمه'));
    });
    test('يحوّل الأرقام العربية ويضغط المسافات', () {
      expect(normalizeArabic('  ملف   ١٢٣ '), 'ملف 123');
    });
  });

  group('normalizeEgyptPhone', () {
    test('موبايل صالح بصيغ مختلفة', () {
      for (final raw in ['01001234567', '+20 100 123 4567', '0100-123-4567', '1001234567', '00201001234567', '٠١٠٠١٢٣٤٥٦٧']) {
        final r = normalizeEgyptPhone(raw);
        expect(r.status, PhoneStatus.validMobile, reason: raw);
        expect(r.value, '01001234567', reason: raw);
      }
    });
    test('موبايل بصيغة 01 غير صالحة يُرفض', () {
      expect(normalizeEgyptPhone('01301234567').status, PhoneStatus.invalid);
      expect(normalizeEgyptPhone('0100123').status, PhoneStatus.invalid);
    });
    test('أرضي يُقبل بتحذير', () {
      final r = normalizeEgyptPhone('02 3344 5566');
      expect(r.status, PhoneStatus.landlineWarning);
      expect(r.value, '0233445566');
    });
    test('فارغ وحروف', () {
      expect(normalizeEgyptPhone(null).status, PhoneStatus.empty);
      expect(normalizeEgyptPhone('  ').status, PhoneStatus.empty);
      expect(normalizeEgyptPhone('abc').status, PhoneStatus.invalid);
      expect(normalizeEgyptPhone('').isAcceptable, isTrue);
    });
  });
}
