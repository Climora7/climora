import 'package:flutter_test/flutter_test.dart';
import 'package:staff/features/accounts/data/supabase_accounts_repository.dart';
import 'package:staff/features/accounts/domain/entities/accounts_entities.dart';
import 'package:staff/features/accounts/domain/repositories/accounts_repositories.dart';
import 'package:staff/features/accounts/domain/usecases/account_usecases.dart';

class FakeRepo implements AccountsRepository {
  Map<String, Object?>? lastCall;
  ActionResult result = const ActionResult.ok();

  @override
  Future<List<AccountSummary>> loadAccounts({
    String? search,
    AccountFilter filter = AccountFilter.all,
    required int limit,
    required int offset,
  }) async {
    lastCall = {'search': search, 'filter': filter.wire, 'limit': limit, 'offset': offset};
    return const [];
  }

  @override
  Future<ActionResult> linkToPatient({required String accountId, required String patientId}) async {
    lastCall = {'account': accountId, 'patient': patientId};
    return result;
  }

  @override
  Future<ActionResult> createFileForAccount({required String accountId, String? fileNumber}) async {
    lastCall = {'account': accountId, 'file': fileNumber};
    return result;
  }

  @override
  Future<ActionResult> setStatus({required String userId, required bool suspend, String? reason}) async {
    lastCall = {'user': userId, 'suspend': suspend, 'reason': reason};
    return result;
  }
}

class FakeSearch implements PatientSearch {
  final List<String> queries = [];
  @override
  bool get supportsNameSearch => true;
  @override
  Future<List<PatientCandidate>> search(String query) async {
    queries.add(query);
    return const [PatientCandidate(id: 'p1', fullName: 'س')];
  }
}

AccountSummary account({bool linked = false, List<String> roles = const []}) => AccountSummary(
      userId: 'u',
      fullName: 'سارة',
      status: AccountStatus.active,
      createdAt: DateTime(2026, 11, 14),
      isLinked: linked,
      roles: roles,
    );

void main() {
  group('CreateFileForAccount (رقم الملف اختياري)', () {
    test('الفارغ يُرسل null ليولّد الخادم الرقم', () async {
      final repo = FakeRepo();
      final r = await CreateFileForAccount(repo)(accountId: 'a', fileNumber: '   ');
      expect(r.ok, isTrue);
      expect(repo.lastCall, {'account': 'a', 'file': null});
      await CreateFileForAccount(repo)(accountId: 'a');
      expect(repo.lastCall!['file'], isNull);
    });

    test('الرقم المكتوب يُمرَّر بعد التقليم', () async {
      final repo = FakeRepo();
      await CreateFileForAccount(repo)(accountId: 'a', fileNumber: ' 1042 ');
      expect(repo.lastCall, {'account': 'a', 'file': '1042'});
    });
  });

  group('SetAccountStatus', () {
    test('الإيقاف يمرّر السبب بعد التقليم، والفارغ يصير null', () async {
      final repo = FakeRepo();
      await SetAccountStatus(repo)(userId: 'u', suspend: true, reason: '  مخالفة  ');
      expect(repo.lastCall, {'user': 'u', 'suspend': true, 'reason': 'مخالفة'});
      await SetAccountStatus(repo)(userId: 'u', suspend: true, reason: '   ');
      expect(repo.lastCall!['reason'], isNull);
    });

    test('التفعيل لا يرسل سببًا حتى لو مُرّر', () async {
      final repo = FakeRepo();
      await SetAccountStatus(repo)(userId: 'u', suspend: false, reason: 'x');
      expect(repo.lastCall, {'user': 'u', 'suspend': false, 'reason': null});
    });
  });

  test('البحث عن ملف لا يستدعي المصدر قبل حرفين', () async {
    final s = FakeSearch();
    final uc = SearchPatientsForLink(s);
    expect(await uc(' س '), isEmpty);
    expect(s.queries, isEmpty);
    expect(await uc('سا'), hasLength(1));
    expect(s.queries, ['سا']);
  });

  test('فشل الربط يصل كما هو من المستودع', () async {
    final repo = FakeRepo()..result = const ActionResult.fail(ActionFailure.patientUnavailable);
    final r = await LinkAccountToPatient(repo)(accountId: 'a', patientId: 'p');
    expect(r.failure, ActionFailure.patientUnavailable);
    expect(repo.lastCall, {'account': 'a', 'patient': 'p'});
  });

  test('LoadAccounts يمرّر البحث والمرشح والصفحة للخادم', () async {
    final repo = FakeRepo();
    await LoadAccounts(repo)(search: 'سارة', filter: AccountFilter.unlinked, limit: 30, offset: 60);
    expect(repo.lastCall, {'search': 'سارة', 'filter': 'unlinked', 'limit': 30, 'offset': 60});
  });

  test('قيم المرشح تطابق ما يقبله الخادم (p_filter)', () {
    expect([for (final f in AccountFilter.values) f.wire], ['all', 'unlinked', 'suspended']);
  });

  test('"غير مرتبط" = حساب بلا roles وبلا file_number (تعريف الخادم)', () {
    expect(account().isUnlinkedPatient, isTrue);
    expect(account(linked: true).isUnlinkedPatient, isFalse);
    expect(account(roles: ['secretary']).isUnlinkedPatient, isFalse);
  });

  group('mapRpcFailure (SQLSTATE + الرسالة)', () {
    ActionFailure m(String? code, [String? msg, String? details]) =>
        mapRpcFailure(code: code, message: msg, details: details);

    test('42501', () {
      expect(m('42501', 'forbidden'), ActionFailure.forbidden);
      expect(m('42501', 'account suspended'), ActionFailure.forbidden);
      expect(m('42501', 'cannot change your own status'), ActionFailure.cannotSuspendSelf);
    });
    test('P0002', () {
      expect(m('P0002', 'patient not found'), ActionFailure.patientUnavailable);
      expect(m('P0002', 'account not found'), ActionFailure.accountNotFound);
    });
    test('23505 يُفرَّق بالرسالة والـ constraint', () {
      expect(m('23505', 'file already linked to another account'), ActionFailure.patientUnavailable);
      expect(m('23505', 'account already linked to another file'), ActionFailure.accountAlreadyLinked);
      expect(m('23505', 'account already linked to a file'), ActionFailure.accountAlreadyLinked);
      expect(
        m('23505', 'duplicate key value violates unique constraint "patients_org_id_file_number_key"'),
        ActionFailure.duplicateFileNumber,
      );
      expect(m('23505', 'something else'), ActionFailure.unknown);
    });
    test('22023 وغيره', () {
      expect(m('22023', 'bad filter'), ActionFailure.invalidInput);
      expect(m('22023', 'full_name_four_parts'), ActionFailure.invalidInput);
      expect(m('XX000', 'boom'), ActionFailure.unknown);
      expect(m(null), ActionFailure.unknown);
    });
  });

  group('parseAccountSummary', () {
    test('يقرأ صف admin_accounts كاملًا (مع whatsapp)', () {
      final a = parseAccountSummary({
        'user_id': 'u1',
        'full_name': 'منى علي',
        'email': 'mona@example.com',
        'phone': '01001234567',
        'whatsapp': '01001234567',
        'status': 'suspended',
        'suspended_reason': 'طلب المريض',
        'created_at': '2026-11-10T10:00:00+00:00',
        'last_sign_in_at': '2026-11-14T08:30:00.123456+00:00',
        'roles': ['secretary', 'doctor'],
        'patient_id': 'p1',
        'file_number': '1042',
        'is_linked': true,
      });
      expect(a.isSuspended, isTrue);
      expect(a.suspendedReason, 'طلب المريض');
      expect(a.whatsapp, '01001234567');
      expect(a.roles, ['secretary', 'doctor']);
      expect(a.fileNumber, '1042');
      expect(a.isLinked, isTrue);
      expect(a.lastSignInAt, isNotNull);
    });

    test('يتحمل القيم الفارغة (حساب مريض جديد، أو سكرتيرة لا ترى الأدوار)', () {
      final a = parseAccountSummary({
        'user_id': 'u2',
        'full_name': null,
        'email': null,
        'phone': null,
        'whatsapp': null,
        'status': 'active',
        'suspended_reason': null,
        'created_at': '2026-11-10T10:00:00Z',
        'last_sign_in_at': null,
        'roles': null,
        'patient_id': 'p2',
        'file_number': null,
        'is_linked': false,
      });
      expect(a.fullName, '');
      expect(a.roles, isEmpty);
      expect(a.lastSignInAt, isNull);
      expect(a.isUnlinkedPatient, isTrue);
    });
  });
}
