class Clinic {
  const Clinic({
    required this.id,
    required this.orgId,
    required this.name,
    this.roomLabel,
    this.specialtyPackId,
    this.isActive = true,
  });

  final String id;
  final String orgId;
  final String name;
  final String? roomLabel;
  final String? specialtyPackId;
  final bool isActive;

  factory Clinic.fromJson(Map<String, dynamic> j) => Clinic(
        id: j['id'] as String,
        orgId: j['org_id'] as String,
        name: j['name'] as String,
        roomLabel: j['room_label'] as String?,
        specialtyPackId: j['specialty_pack_id'] as String?,
        isActive: (j['is_active'] as bool?) ?? true,
      );
}
