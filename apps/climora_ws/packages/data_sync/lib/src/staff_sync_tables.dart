import 'package:data_sync/src/sync_models.dart';

/// ترتيب الجلب مهم (القسم 5): العيادات ثم الأنواع ثم المرضى ثم المواعيد.
/// الأعمدة مأخوذة من مخطط قاعدة البيانات الفعلي.
const List<SyncTable> staffSyncTables = [
  SyncTable(
    name: 'clinics',
    columns: 'id,org_id,specialty_pack_id,name,room_label,is_active,updated_at',
    scopeKind: SyncScopeKind.clinic,
    scopeColumn: 'id',
  ),
  SyncTable(
    name: 'appointment_types',
    columns: 'id,clinic_id,name,duration_minutes,price,is_active,updated_at',
    scopeKind: SyncScopeKind.clinic,
    scopeColumn: 'clinic_id',
  ),
  SyncTable(
    name: 'patients',
    columns:
        'id,org_id,user_id,file_number,legacy_ref,full_name,phone,birth_date,gender,address,'
        'emergency_contact_name,emergency_contact_phone,is_active,updated_at',
    scopeKind: SyncScopeKind.org,
    scopeColumn: 'org_id',
  ),
  SyncTable(
    name: 'appointments',
    columns:
        'id,org_id,clinic_id,patient_id,appointment_type_id,starts_at,ends_at,status,'
        'source,queue_number,checked_in_at,notes,cancelled_reason,updated_at',
    scopeKind: SyncScopeKind.clinic,
    scopeColumn: 'clinic_id',
    windowColumn: 'starts_at',
  ),
];
