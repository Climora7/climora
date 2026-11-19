import 'package:data/data.dart';
import 'package:flutter/foundation.dart';
import 'package:staff/features/accounts/domain/entities/accounts_entities.dart';
import 'package:staff/features/accounts/domain/repositories/accounts_repositories.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// صف admin_accounts كما يرجعه الخادم. (دالة نقية لتُختبر بلا شبكة.)
AccountSummary parseAccountSummary(Map<String, dynamic> r) => AccountSummary(
      userId: r['user_id'] as String,
      fullName: (r['full_name'] as String?) ?? '',
      email: r['email'] as String?,
      phone: r['phone'] as String?,
      whatsapp: r['whatsapp'] as String?,
      status: (r['status'] as String?) == 'suspended'
          ? AccountStatus.suspended
          : AccountStatus.active,
      suspendedReason: r['suspended_reason'] as String?,
      createdAt: DateTime.parse(r['created_at'] as String).toLocal(),
      lastSignInAt: r['last_sign_in_at'] == null
          ? null
          : DateTime.parse(r['last_sign_in_at'] as String).toLocal(),
      roles: [for (final e in (r['roles'] as List?) ?? const []) e.toString()],
      patientId: r['patient_id'] as String?,
      fileNumber: r['file_number'] as String?,
      isLinked: r['is_linked'] == true,
    );

/// يفسّر أخطاء RPC الحسابات بـ SQLSTATE + نص الرسالة (متفق عليها مع الخادم).
/// دالة نقية لتُختبر.
ActionFailure mapRpcFailure({required String? code, String? message, String? details}) {
  final text = '${message ?? ''} ${details ?? ''}'.toLowerCase();
  switch (code) {
    case '42501': // forbidden | cannot change your own status | account suspended
      if (text.contains('own status')) return ActionFailure.cannotSuspendSelf;
      return ActionFailure.forbidden;
    case 'P0002': // patient not found | account not found
      return text.contains('account not found')
          ? ActionFailure.accountNotFound
          : ActionFailure.patientUnavailable;
    case '23505':
      if (text.contains('patients_org_id_file_number_key') || text.contains('file_number')) {
        return ActionFailure.duplicateFileNumber;
      }
      if (text.contains('file already linked to another account')) {
        return ActionFailure.patientUnavailable;
      }
      if (text.contains('account already linked')) return ActionFailure.accountAlreadyLinked;
      return ActionFailure.unknown;
    case '22023': // bad status | bad filter | full_name_four_parts
      return ActionFailure.invalidInput;
    default:
      return ActionFailure.unknown;
  }
}

class SupabaseAccountsRepository implements AccountsRepository {
  SupabaseClient get _c => ClimoraClient.instance;

  @override
  Future<List<AccountSummary>> loadAccounts({
    String? search,
    AccountFilter filter = AccountFilter.all,
    required int limit,
    required int offset,
  }) async {
    final q = search?.trim();
    final rows = await _c.rpc('admin_accounts', params: {
      'p_search': (q == null || q.isEmpty) ? null : q,
      'p_limit': limit,
      'p_offset': offset,
      'p_filter': filter.wire,
    });
    return [
      for (final r in (rows as List)) parseAccountSummary(Map<String, dynamic>.from(r as Map)),
    ];
  }

  @override
  Future<ActionResult> linkToPatient({
    required String accountId,
    required String patientId,
  }) =>
      _call('link_account_to_patient', {'p_account': accountId, 'p_patient': patientId});

  @override
  Future<ActionResult> createFileForAccount({
    required String accountId,
    String? fileNumber,
  }) =>
      _call('create_file_for_account', {'p_account': accountId, 'p_file_number': fileNumber});

  @override
  Future<ActionResult> setStatus({
    required String userId,
    required bool suspend,
    String? reason,
  }) =>
      _call('admin_set_account_status', {
        'p_user': userId,
        'p_status': suspend ? 'suspended' : 'active',
        'p_reason': reason,
      });

  Future<ActionResult> _call(String fn, Map<String, Object?> params) async {
    try {
      await _c.rpc(fn, params: params);
      return const ActionResult.ok();
    } on PostgrestException catch (e) {
      debugPrint('RPC $fn failed: ${e.code} ${e.message}');
      return ActionResult.fail(
        mapRpcFailure(code: e.code, message: e.message, details: e.details?.toString()),
      );
    } catch (e) {
      debugPrint('RPC $fn network error: $e');
      return const ActionResult.fail(ActionFailure.offline);
    }
  }
}
