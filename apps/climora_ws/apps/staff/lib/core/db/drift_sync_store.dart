import 'dart:convert';

import 'package:data_sync/data_sync.dart';
import 'package:drift/drift.dart';
import 'package:staff/core/db/app_database.dart';

String? _s(Object? v) => v?.toString();
String? _ts(Object? v) =>
    v == null ? null : DateTime.parse(v.toString()).toUtc().toIso8601String();
double _d(Object? v) => v is num ? v.toDouble() : double.parse(v.toString());
int? _i(Object? v) => v == null ? null : (v as num).toInt();
bool _b(Object? v) => v != false; // الافتراضي true عند الغياب

class DriftSyncStore implements SyncStore {
  DriftSyncStore(this.db);
  final AppDatabase db;

  // ---------------- المؤشرات ----------------

  @override
  Future<DateTime?> readCursor(CursorKey key) async {
    final r = await (db.select(db.localCursors)
          ..where((t) => t.cursorKey.equals(key.toString())))
        .getSingleOrNull();
    return r == null ? null : DateTime.parse(r.cursorValue).toUtc();
  }

  @override
  Future<void> writeCursor(CursorKey key, DateTime value) =>
      db.into(db.localCursors).insertOnConflictUpdate(
            LocalCursorsCompanion.insert(
              cursorKey: key.toString(),
              cursorValue: value.toUtc().toIso8601String(),
            ),
          );

  @override
  Future<DateTime?> readLastSyncAt() async {
    final r = await (db.select(db.localMeta)
          ..where((t) => t.metaKey.equals('last_sync_at')))
        .getSingleOrNull();
    return r == null ? null : DateTime.parse(r.metaValue).toUtc();
  }

  @override
  Future<void> writeLastSyncAt(DateTime value) =>
      db.into(db.localMeta).insertOnConflictUpdate(
            LocalMetaCompanion.insert(
              metaKey: 'last_sync_at',
              metaValue: value.toUtc().toIso8601String(),
            ),
          );

  // ---------------- التطبيق على المحلي ----------------

  @override
  Future<void> applyPulled(String table, List<Map<String, Object?>> rows) async {
    switch (table) {
      case 'clinics':
        await db.batch((b) => b.insertAllOnConflictUpdate(db.localClinics, [
              for (final r in rows)
                LocalClinicsCompanion.insert(
                  id: r['id']! as String,
                  orgId: r['org_id']! as String,
                  name: r['name']! as String,
                  updatedAt: _ts(r['updated_at'])!,
                  specialtyPackId: Value(_s(r['specialty_pack_id'])),
                  roomLabel: Value(_s(r['room_label'])),
                  isActive: Value(_b(r['is_active'])),
                ),
            ]));
      case 'appointment_types':
        await db.batch((b) => b.insertAllOnConflictUpdate(db.localAppointmentTypes, [
              for (final r in rows)
                LocalAppointmentTypesCompanion.insert(
                  id: r['id']! as String,
                  clinicId: r['clinic_id']! as String,
                  name: r['name']! as String,
                  durationMinutes: _i(r['duration_minutes']) ?? 15,
                  updatedAt: _ts(r['updated_at'])!,
                  price: Value(r['price'] == null ? 0 : _d(r['price'])),
                  isActive: Value(_b(r['is_active'])),
                ),
            ]));
      case 'patients':
        await db.batch((b) => b.insertAllOnConflictUpdate(db.localPatients, [
              for (final r in rows)
                LocalPatientsCompanion.insert(
                  id: r['id']! as String,
                  orgId: r['org_id']! as String,
                  fullName: r['full_name']! as String,
                  updatedAt: _ts(r['updated_at'])!,
                  userId: Value(_s(r['user_id'])),
                  fileNumber: Value(_s(r['file_number'])),
                  legacyRef: Value(_s(r['legacy_ref'])),
                  phone: Value(_s(r['phone'])),
                  birthDate: Value(_s(r['birth_date'])),
                  gender: Value(_s(r['gender'])),
                  address: Value(_s(r['address'])),
                  emergencyContactName: Value(_s(r['emergency_contact_name'])),
                  emergencyContactPhone: Value(_s(r['emergency_contact_phone'])),
                  isActive: Value(_b(r['is_active'])),
                ),
            ]));
      case 'appointments':
        await db.batch((b) => b.insertAllOnConflictUpdate(db.localAppointments, [
              for (final r in rows)
                LocalAppointmentsCompanion.insert(
                  id: r['id']! as String,
                  orgId: r['org_id']! as String,
                  clinicId: r['clinic_id']! as String,
                  patientId: r['patient_id']! as String,
                  startsAt: _ts(r['starts_at'])!,
                  endsAt: _ts(r['ends_at'])!,
                  status: r['status']! as String,
                  source: r['source']! as String,
                  updatedAt: _ts(r['updated_at'])!,
                  appointmentTypeId: Value(_s(r['appointment_type_id'])),
                  queueNumber: Value(_i(r['queue_number'])),
                  checkedInAt: Value(_ts(r['checked_in_at'])),
                  notes: Value(_s(r['notes'])),
                  cancelledReason: Value(_s(r['cancelled_reason'])),
                ),
            ]));
      default:
        throw ArgumentError('جدول غير مدعوم محليًا: $table');
    }
  }

  @override
  Future<void> deleteLocal(String table, String id) async {
    switch (table) {
      case 'clinics':
        await (db.delete(db.localClinics)..where((t) => t.id.equals(id))).go();
      case 'appointment_types':
        await (db.delete(db.localAppointmentTypes)..where((t) => t.id.equals(id))).go();
      case 'patients':
        await (db.delete(db.localPatients)..where((t) => t.id.equals(id))).go();
      case 'appointments':
        await (db.delete(db.localAppointments)..where((t) => t.id.equals(id))).go();
      default:
        break;
    }
  }

  // ---------------- outbox ----------------

  @override
  Future<void> enqueue(OutboxEntry entry) =>
      db.into(db.localOutbox).insert(
            LocalOutboxCompanion.insert(
              entryId: entry.id,
              targetTable: entry.table,
              op: entry.op.name,
              payload: jsonEncode(entry.payload),
            ),
          );

  @override
  Future<List<OutboxEntry>> pendingOutbox({required int limit}) async {
    final rows = await (db.select(db.localOutbox)
          ..where((t) => t.needsAttention.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.seq)])
          ..limit(limit))
        .get();
    return [
      for (final r in rows)
        OutboxEntry(
          id: r.entryId,
          table: r.targetTable,
          op: OutboxOp.values.firstWhere((o) => o.name == r.op),
          payload: Map<String, Object?>.from(jsonDecode(r.payload) as Map),
          attempts: r.attempts,
          lastError: r.lastError,
          lastAttemptAt: r.lastAttemptAt == null ? null : DateTime.parse(r.lastAttemptAt!),
          needsAttention: r.needsAttention,
        ),
    ];
  }

  @override
  Future<Set<String>> pendingRecordIds(String table) async {
    final rows = await (db.select(db.localOutbox)
          ..where((t) => t.targetTable.equals(table)))
        .get();
    return {
      for (final r in rows)
        (jsonDecode(r.payload) as Map)['id'] as String,
    };
  }

  @override
  Future<void> removeOutbox(List<String> entryIds) =>
      (db.delete(db.localOutbox)..where((t) => t.entryId.isIn(entryIds))).go();

  @override
  Future<void> recordOutboxFailure(
    String entryId,
    String error, {
    required bool attention,
    required DateTime at,
  }) async {
    final row = await (db.select(db.localOutbox)
          ..where((t) => t.entryId.equals(entryId)))
        .getSingleOrNull();
    if (row == null) return;
    await (db.update(db.localOutbox)..where((t) => t.entryId.equals(entryId))).write(
      LocalOutboxCompanion(
        attempts: Value(row.attempts + 1),
        lastError: Value(error),
        lastAttemptAt: Value(at.toUtc().toIso8601String()),
        needsAttention: Value(attention || row.needsAttention),
      ),
    );
  }

  @override
  Future<void> wipeAll() => db.transaction(() async {
        for (final t in db.allTables) {
          await db.delete(t).go();
        }
      });
}
