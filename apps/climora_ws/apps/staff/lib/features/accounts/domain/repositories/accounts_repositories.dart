import 'package:staff/features/accounts/domain/entities/accounts_entities.dart';

/// كل العمليات أونلاين عبر RPC على الخادم (لا UPDATE/INSERT مباشر على patients أو profiles).
abstract interface class AccountsRepository {
  Future<List<AccountSummary>> loadAccounts({
    String? search,
    AccountFilter filter = AccountFilter.all,
    required int limit,
    required int offset,
  });

  /// link_account_to_patient: يربط الحساب بملف موجود ويدمج مواعيد السجل المؤقت ثم يحذفه.
  Future<ActionResult> linkToPatient({
    required String accountId,
    required String patientId,
  });

  /// create_file_for_account: [fileNumber] اختياري. لو null يولّد الخادم (أكبر رقم + 1 بقفل).
  Future<ActionResult> createFileForAccount({
    required String accountId,
    String? fileNumber,
  });

  /// admin_set_account_status: لمدير المستشفى فقط، ولا يمكن إيقاف النفس.
  Future<ActionResult> setStatus({
    required String userId,
    required bool suspend,
    String? reason,
  });
}

abstract interface class PatientSearch {
  /// الإدارة لا تزامن المرضى محليًا، فبحثها بالمطابقة التامة فقط (بلا ilike على الخادم).
  bool get supportsNameSearch;

  /// ملفات غير مملوكة لحساب (user_id فارغ) فقط.
  Future<List<PatientCandidate>> search(String query);
}
