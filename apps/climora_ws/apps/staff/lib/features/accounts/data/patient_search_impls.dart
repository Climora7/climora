import 'package:data/data.dart';
import 'package:staff/core/db/app_database.dart';
import 'package:staff/features/accounts/domain/entities/accounts_entities.dart';
import 'package:staff/features/accounts/domain/repositories/accounts_repositories.dart';

PatientCandidate _fromRow(PatientRow r) => PatientCandidate(
      id: r.id,
      fullName: r.fullName,
      phone: r.phone,
      fileNumber: r.fileNumber,
    );

/// السكرتارية والطبيب: بحث محلي بلا أي طلب للخادم (القسم 5)، على الملفات
/// غير المملوكة لحساب فقط (user_id فارغ). السجلات المؤقتة لحسابات المرضى مستبعدة.
/// مؤقت: مقارنة بالتوحيد في Dart. يُستبدل بـ FTS5 مع شاشة المرضى.
class LocalPatientSearch implements PatientSearch {
  LocalPatientSearch(this._db);
  final AppDatabase _db;

  @override
  bool get supportsNameSearch => true;

  @override
  Future<List<PatientCandidate>> search(String query) async {
    final q = query.trim();
    final numeric = RegExp(r'^[\d٠-٩+\-\s]+$').hasMatch(q);

    if (numeric) {
      final phone = normalizeEgyptPhone(q).value;
      final needle = phone ?? normalizeArabic(q).replaceAll(RegExp(r'[\s+\-]'), '');
      final rows = await _db.findUnownedPatientsByNumber(needle);
      return [for (final r in rows) _fromRow(r)];
    }

    final needle = normalizeArabic(q);
    final all = await _db.allUnownedPatients();
    return [
      for (final r in all)
        if (normalizeArabic(r.fullName).contains(needle)) _fromRow(r),
    ].take(20).toList();
  }
}

/// الإدارة: لا مزامنة محلية للمرضى، فنكتفي بمطابقة تامة لرقم الملف أو التليفون.
class RemoteExactPatientSearch implements PatientSearch {
  @override
  bool get supportsNameSearch => false;

  @override
  Future<List<PatientCandidate>> search(String query) async {
    final c = ClimoraClient.instance;
    final q = query.trim();
    final found = <String, PatientCandidate>{};

    void add(List<Map<String, dynamic>> rows) {
      for (final r in rows) {
        found[r['id'] as String] = PatientCandidate(
          id: r['id'] as String,
          fullName: r['full_name'] as String,
          phone: r['phone'] as String?,
          fileNumber: r['file_number'] as String?,
        );
      }
    }

    add(await c
        .from('patients')
        .select('id,full_name,phone,file_number')
        .eq('file_number', q)
        .isFilter('user_id', null)
        .limit(10));
    final phone = normalizeEgyptPhone(q).value;
    if (phone != null) {
      add(await c
          .from('patients')
          .select('id,full_name,phone,file_number')
          .eq('phone', phone)
          .isFilter('user_id', null)
          .limit(10));
    }
    return found.values.toList();
  }
}
