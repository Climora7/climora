class Patient {
  const Patient({
    required this.id,
    required this.orgId,
    required this.fullName,
    this.fileNumber,
    this.phone,
    this.birthDate,
    this.gender,
    this.address,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.userId,
  });

  final String id;
  final String orgId;
  final String fullName;
  final String? fileNumber;
  final String? phone;
  final DateTime? birthDate;

  /// 'female' أو 'male' (قيد في قاعدة البيانات).
  final String? gender;
  final String? address;
  final String? emergencyContactName;
  final String? emergencyContactPhone;

  /// حساب المريض في التطبيق، إن وُجد.
  final String? userId;
}
