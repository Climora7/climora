/// نتيجة rpc('my_account_status'): حالة حسابي أنا. الحساب الموقوف تُقفل عليه كل الجداول،
/// فهذه الدالة هي الطريقة الوحيدة لمعرفة سبب "لا شيء يظهر".
class MyAccountStatus {
  const MyAccountStatus({required this.status, this.suspendedReason});

  final String status; // 'active' | 'suspended'
  final String? suspendedReason;

  bool get isSuspended => status == 'suspended';

  /// يقبل صفًا واحدًا أو قائمة بصف واحد (حسب كيفية رجوع الدالة من PostgREST).
  static MyAccountStatus? fromRpc(Object? result) {
    final row = result is List ? (result.isEmpty ? null : result.first) : result;
    if (row is! Map) return null;
    return MyAccountStatus(
      status: (row['status'] as String?) ?? 'active',
      suspendedReason: row['suspended_reason'] as String?,
    );
  }
}
