/// الأرقام غربية (0-9) في كل التطبيق حسب قرار التصميم، حتى في النص العربي.
/// intl يُنتج أرقامًا عربية-هندية للغة ar، فنحوّلها هنا.
String toWesternDigits(String s) {
  const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  final b = StringBuffer();
  for (final rune in s.runes) {
    final c = String.fromCharCode(rune);
    var i = arabicIndic.indexOf(c);
    if (i < 0) i = persian.indexOf(c);
    b.write(i >= 0 ? '$i' : c);
  }
  return b.toString();
}

/// 12500 -> 12,500
String formatThousands(int n) {
  final s = n.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return n < 0 ? '-$b' : b.toString();
}

/// 9:05 -> "09:05"
String formatHm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
