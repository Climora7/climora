const _arabicIndic = '٠١٢٣٤٥٦٧٨٩';
const _persian = '۰۱۲۳۴۵۶۷۸۹';

String digitsToWestern(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    final c = String.fromCharCode(r);
    var i = _arabicIndic.indexOf(c);
    if (i < 0) i = _persian.indexOf(c);
    b.write(i >= 0 ? '$i' : c);
  }
  return b.toString();
}

/// توحيد للمقارنة والبحث فقط (القسم 8): إزالة التشكيل والتطويل،
/// أ/إ/آ ← ا، ى ← ي، ة ← ه، الأرقام غربية، وحروف صغيرة. الأسماء تُخزَّن كما هي.
String normalizeArabic(String input) {
  final b = StringBuffer();
  for (final r in digitsToWestern(input).runes) {
    if ((r >= 0x064B && r <= 0x0652) || r == 0x0640 || r == 0x0670) continue;
    if (r == 0x0623 || r == 0x0625 || r == 0x0622) {
      b.writeCharCode(0x0627);
    } else if (r == 0x0649) {
      b.writeCharCode(0x064A);
    } else if (r == 0x0629) {
      b.writeCharCode(0x0647);
    } else {
      b.writeCharCode(r);
    }
  }
  return b.toString().toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
}

enum PhoneStatus { empty, validMobile, landlineWarning, invalid }

class PhoneNormalization {
  const PhoneNormalization(this.status, [this.value]);
  final PhoneStatus status;

  /// الرقم بعد التوحيد (01xxxxxxxxx للموبايل). null لو فارغ أو غير صالح.
  final String? value;

  bool get isAcceptable =>
      status == PhoneStatus.validMobile ||
      status == PhoneStatus.landlineWarning ||
      status == PhoneStatus.empty;
}

/// قاعدة الهاتف (القسم 8): تنظيف المسافات والشرطات، +20 تتحول لـ 0،
/// الموبايل غير الصالح يُرفض، وأي رقم آخر (أرضي) يُقبل بتحذير.
PhoneNormalization normalizeEgyptPhone(String? raw) {
  if (raw == null) return const PhoneNormalization(PhoneStatus.empty);
  var s = digitsToWestern(raw).replaceAll(RegExp(r'[\s\-().]'), '');
  if (s.isEmpty) return const PhoneNormalization(PhoneStatus.empty);

  if (s.startsWith('+')) s = s.substring(1);
  if (s.startsWith('00')) s = s.substring(2);
  if (!RegExp(r'^\d+$').hasMatch(s)) return const PhoneNormalization(PhoneStatus.invalid);

  if (s.startsWith('20') && s.length == 12) s = '0${s.substring(2)}';
  if (s.length == 10 && s.startsWith('1')) s = '0$s';

  if (s.startsWith('01')) {
    return RegExp(r'^01[0125]\d{8}$').hasMatch(s)
        ? PhoneNormalization(PhoneStatus.validMobile, s)
        : const PhoneNormalization(PhoneStatus.invalid);
  }
  if (s.startsWith('0') && s.length >= 9 && s.length <= 11) {
    return PhoneNormalization(PhoneStatus.landlineWarning, s);
  }
  return const PhoneNormalization(PhoneStatus.invalid);
}
