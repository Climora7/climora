import 'package:staff/features/accounts/domain/entities/accounts_entities.dart';
import 'package:staff/features/accounts/domain/repositories/accounts_repositories.dart';

class LoadAccounts {
  const LoadAccounts(this._repo);
  final AccountsRepository _repo;

  Future<List<AccountSummary>> call({
    String? search,
    AccountFilter filter = AccountFilter.all,
    required int limit,
    required int offset,
  }) =>
      _repo.loadAccounts(search: search, filter: filter, limit: limit, offset: offset);
}

class SearchPatientsForLink {
  const SearchPatientsForLink(this._search);
  final PatientSearch _search;

  static const minChars = 2;

  Future<List<PatientCandidate>> call(String query) {
    final q = query.trim();
    if (q.length < minChars) return Future.value(const []);
    return _search.search(q);
  }
}

class LinkAccountToPatient {
  const LinkAccountToPatient(this._repo);
  final AccountsRepository _repo;

  Future<ActionResult> call({required String accountId, required String patientId}) =>
      _repo.linkToPatient(accountId: accountId, patientId: patientId);
}

class CreateFileForAccount {
  const CreateFileForAccount(this._repo);
  final AccountsRepository _repo;

  /// رقم الملف اختياري: الفارغ يعني "ولّد لي الرقم التالي" (يتولاه الخادم بقفل).
  Future<ActionResult> call({required String accountId, String? fileNumber}) {
    final file = fileNumber?.trim();
    return _repo.createFileForAccount(
      accountId: accountId,
      fileNumber: (file == null || file.isEmpty) ? null : file,
    );
  }
}

class SetAccountStatus {
  const SetAccountStatus(this._repo);
  final AccountsRepository _repo;

  Future<ActionResult> call({
    required String userId,
    required bool suspend,
    String? reason,
  }) {
    final r = reason?.trim();
    return _repo.setStatus(
      userId: userId,
      suspend: suspend,
      reason: (suspend && r != null && r.isNotEmpty) ? r : null,
    );
  }
}
