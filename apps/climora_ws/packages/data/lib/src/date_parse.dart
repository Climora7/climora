import 'package:data/src/text_normalize.dart';

/// يقبل yyyy-MM-dd وyyyy/MM/dd وdd/MM/yyyy وdd-MM-yyyy (أرقام عربية أو غربية).
/// يرجع null لو غير صالح أو تاريخ غير موجود (مثل 31/02).
DateTime? parseBirthDate(String? raw) {
  if (raw == null) return null;
  final s = digitsToWestern(raw).trim();
  if (s.isEmpty) return null;

  int y, mo, d;
  final iso = RegExp(r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})$').firstMatch(s);
  final dmy = RegExp(r'^(\d{1,2})[-/](\d{1,2})[-/](\d{4})$').firstMatch(s);
  if (iso != null) {
    y = int.parse(iso.group(1)!);
    mo = int.parse(iso.group(2)!);
    d = int.parse(iso.group(3)!);
  } else if (dmy != null) {
    d = int.parse(dmy.group(1)!);
    mo = int.parse(dmy.group(2)!);
    y = int.parse(dmy.group(3)!);
  } else {
    return null;
  }
  final dt = DateTime(y, mo, d);
  if (dt.year != y || dt.month != mo || dt.day != d) return null;
  return dt;
}

/// صيغة عمود date في Postgres.
String formatYmd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
