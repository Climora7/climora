import 'package:data/src/models/clinic.dart';
import 'package:data/src/models/enums.dart';

class Membership {
  const Membership({
    required this.id,
    required this.userId,
    required this.orgId,
    required this.role,
    required this.isActive,
    this.clinicId,
    this.clinic,
  });

  final String id;
  final String userId;
  final String orgId;
  final String? clinicId; // null لدور org_admin
  final AppRole role;
  final bool isActive;
  final Clinic? clinic;

  factory Membership.fromJson(Map<String, dynamic> j) {
    final c = j['clinic'];
    return Membership(
      id: j['id'] as String,
      userId: j['user_id'] as String,
      orgId: j['org_id'] as String,
      clinicId: j['clinic_id'] as String?,
      role: AppRole.fromWire(j['role'] as String),
      isActive: (j['is_active'] as bool?) ?? true,
      clinic: c is Map<String, dynamic> ? Clinic.fromJson(c) : null,
    );
  }
}
