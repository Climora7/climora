import 'package:data/data.dart' show normalizeArabic, normalizeEgyptPhone;
import 'package:staff/features/patients/domain/entities/patient.dart';

/// بحث محلي فوري بالاسم (بتوحيد الهمزات والتشكيل) أو التليفون أو رقم الملف.
/// يُستبدل بـ FTS5 عند كبر عدد المرضى.
List<Patient> filterPatients(List<Patient> all, String query, {int limit = 100}) {
  final q = normalizeArabic(query);
  if (q.isEmpty) return all.take(limit).toList();

  final digits = q.replaceAll(RegExp(r'[\s+\-]'), '');
  final numeric = RegExp(r'^\d+$').hasMatch(digits);
  final phoneNeedle = numeric ? (normalizeEgyptPhone(query).value ?? digits) : null;

  bool matches(Patient p) {
    if (normalizeArabic(p.fullName).contains(q)) return true;
    if ((p.fileNumber ?? '').toLowerCase().contains(q)) return true;
    if (phoneNeedle != null && (p.phone ?? '').contains(phoneNeedle)) return true;
    return false;
  }

  return [for (final p in all) if (matches(p)) p].take(limit).toList();
}
