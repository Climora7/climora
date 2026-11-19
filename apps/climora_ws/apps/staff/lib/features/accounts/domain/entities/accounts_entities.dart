enum AccountStatus { active, suspended }

/// المرشح يُطبَّق على الخادم (p_filter) فيشمل كل الحسابات لا الصفحة المحمّلة فقط.
enum AccountFilter {
  all('all'),
  unlinked('unlinked'),
  suspended('suspended');

  const AccountFilter(this.wire);
  final String wire;
}

class AccountSummary {
  const AccountSummary({
    required this.userId,
    required this.fullName,
    required this.status,
    required this.createdAt,
    required this.isLinked,
    this.email,
    this.phone,
    this.whatsapp,
    this.suspendedReason,
    this.lastSignInAt,
    this.roles = const [],
    this.patientId,
    this.fileNumber,
  });

  final String userId;
  final String fullName;
  final String? email;
  final String? phone;
  final String? whatsapp;
  final AccountStatus status;
  final String? suspendedReason;
  final DateTime createdAt;
  final DateTime? lastSignInAt;

  /// app_role. السكرتيرة لا ترى أدوار الموظفين (يراها org_admin فقط)، فتأتي فارغة لها.
  final List<String> roles;
  final String? patientId;
  final String? fileNumber;

  /// is_linked = (file_number is not null).
  final bool isLinked;

  bool get isSuspended => status == AccountStatus.suspended;
  bool get isStaff => roles.isNotEmpty;

  /// حساب مريض لم يُعطَ رقم ملف بعد (تعريف الخادم: roles فارغة وfile_number null).
  bool get isUnlinkedPatient => !isLinked && !isStaff;
}

class PatientCandidate {
  const PatientCandidate({
    required this.id,
    required this.fullName,
    this.phone,
    this.fileNumber,
  });
  final String id;
  final String fullName;
  final String? phone;
  final String? fileNumber;
}

enum ActionFailure {
  patientUnavailable, // 'file already linked to another account' | 'patient not found'
  accountAlreadyLinked, // 'account already linked to a file / another file'
  duplicateFileNumber, // constraint patients_org_id_file_number_key
  accountNotFound, // P0002
  cannotSuspendSelf, // 42501 'cannot change your own status'
  forbidden, // 42501
  invalidInput, // 22023
  offline,
  unknown,
}

class ActionResult {
  const ActionResult.ok() : failure = null;
  const ActionResult.fail(ActionFailure this.failure);
  final ActionFailure? failure;
  bool get ok => failure == null;
}
