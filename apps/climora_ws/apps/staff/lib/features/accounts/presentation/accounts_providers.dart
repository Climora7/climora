import 'package:data/data.dart' show AppRole;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:staff/app/providers.dart';
import 'package:staff/core/sync/sync_providers.dart';
import 'package:staff/features/accounts/data/patient_search_impls.dart';
import 'package:staff/features/accounts/data/supabase_accounts_repository.dart';
import 'package:staff/features/accounts/domain/entities/accounts_entities.dart';
import 'package:staff/features/accounts/domain/repositories/accounts_repositories.dart';
import 'package:staff/features/accounts/domain/usecases/account_usecases.dart';

final accountsRepositoryProvider =
    Provider<AccountsRepository>((_) => SupabaseAccountsRepository());

final patientSearchProvider = Provider<PatientSearch>((ref) {
  final role = ref.watch(activeContextProvider.select((c) => c?.role));
  return role == AppRole.orgAdmin
      ? RemoteExactPatientSearch()
      : LocalPatientSearch(ref.watch(appDatabaseProvider));
});

final loadAccountsProvider =
    Provider<LoadAccounts>((ref) => LoadAccounts(ref.watch(accountsRepositoryProvider)));
final searchPatientsForLinkProvider = Provider<SearchPatientsForLink>(
  (ref) => SearchPatientsForLink(ref.watch(patientSearchProvider)),
);
final linkAccountToPatientProvider = Provider<LinkAccountToPatient>(
  (ref) => LinkAccountToPatient(ref.watch(accountsRepositoryProvider)),
);
final createFileForAccountProvider = Provider<CreateFileForAccount>(
  (ref) => CreateFileForAccount(ref.watch(accountsRepositoryProvider)),
);
final setAccountStatusProvider = Provider<SetAccountStatus>(
  (ref) => SetAccountStatus(ref.watch(accountsRepositoryProvider)),
);

/// مسار قائمة الحسابات حسب الدور (للانتقال لصفحة التفاصيل).
String accountsBasePath(AppRole? role) =>
    role == AppRole.orgAdmin ? '/admin/accounts' : '/secretary/accounts';

class AccountsListState {
  const AccountsListState({
    this.items = const [],
    this.loaded = false,
    this.loading = false,
    this.loadingMore = false,
    this.hasMore = false,
    this.error,
    this.search = '',
    this.filter = AccountFilter.all,
  });

  final List<AccountSummary> items;
  final bool loaded;
  final bool loading;
  final bool loadingMore;
  final bool hasMore;
  final String? error;
  final String search;
  final AccountFilter filter;

  AccountsListState copyWith({
    List<AccountSummary>? items,
    bool? loaded,
    bool? loading,
    bool? loadingMore,
    bool? hasMore,
    String? error,
    bool clearError = false,
    String? search,
    AccountFilter? filter,
  }) =>
      AccountsListState(
        items: items ?? this.items,
        loaded: loaded ?? this.loaded,
        loading: loading ?? this.loading,
        loadingMore: loadingMore ?? this.loadingMore,
        hasMore: hasMore ?? this.hasMore,
        error: clearError ? null : (error ?? this.error),
        search: search ?? this.search,
        filter: filter ?? this.filter,
      );
}

class AccountsListNotifier extends Notifier<AccountsListState> {
  static const pageSize = 30;
  int _requestId = 0; // يتجاهل ردود قديمة عند تتابع البحث

  @override
  AccountsListState build() => const AccountsListState();

  Future<void> refresh() async {
    final id = ++_requestId;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final rows = await ref.read(loadAccountsProvider)(
        search: state.search,
        filter: state.filter,
        limit: pageSize,
        offset: 0,
      );
      if (id != _requestId) return;
      state = state.copyWith(
        items: rows,
        loaded: true,
        loading: false,
        hasMore: rows.length == pageSize,
      );
    } catch (e) {
      if (id != _requestId) return;
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> loadMore() async {
    if (state.loadingMore || state.loading || !state.hasMore) return;
    final id = _requestId;
    state = state.copyWith(loadingMore: true, clearError: true);
    try {
      final rows = await ref.read(loadAccountsProvider)(
        search: state.search,
        filter: state.filter,
        limit: pageSize,
        offset: state.items.length,
      );
      if (id != _requestId) return;
      state = state.copyWith(
        items: [...state.items, ...rows],
        loadingMore: false,
        hasMore: rows.length == pageSize,
      );
    } catch (e) {
      if (id != _requestId) return;
      state = state.copyWith(loadingMore: false, error: e.toString());
    }
  }

  Future<void> setSearch(String q) {
    state = state.copyWith(search: q.trim());
    return refresh();
  }

  /// المرشح على الخادم: يعيد التحميل من أول صفحة.
  Future<void> setFilter(AccountFilter f) {
    if (f == state.filter) return Future.value();
    state = state.copyWith(filter: f);
    return refresh();
  }
}

final accountsListProvider =
    NotifierProvider<AccountsListNotifier, AccountsListState>(AccountsListNotifier.new);
