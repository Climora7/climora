import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

// الطابع الزمني يُخزَّن نصًّا بصيغة ISO بتوقيت UTC (مُطبَّعة عند الكتابة)،
// فالترتيب النصي = الترتيب الزمني، ولا مشاكل توقيت بين الويب والموبايل.

@DataClassName('ClinicRow')
class LocalClinics extends Table {
  TextColumn get id => text()();
  TextColumn get orgId => text()();
  TextColumn get specialtyPackId => text().nullable()();
  TextColumn get name => text()();
  TextColumn get roomLabel => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AppointmentTypeRow')
class LocalAppointmentTypes extends Table {
  TextColumn get id => text()();
  TextColumn get clinicId => text()();
  TextColumn get name => text()();
  IntColumn get durationMinutes => integer()();
  RealColumn get price => real().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PatientRow')
class LocalPatients extends Table {
  TextColumn get id => text()();
  TextColumn get orgId => text()();
  TextColumn get userId => text().nullable()(); // مالك الملف (حساب مريض)، فارغ للملفات القديمة
  TextColumn get fileNumber => text().nullable()();
  TextColumn get legacyRef => text().nullable()();
  TextColumn get fullName => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get birthDate => text().nullable()();
  TextColumn get gender => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get emergencyContactName => text().nullable()();
  TextColumn get emergencyContactPhone => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AppointmentRow')
@TableIndex(name: 'idx_local_appt_clinic_start', columns: {#clinicId, #startsAt})
class LocalAppointments extends Table {
  TextColumn get id => text()();
  TextColumn get orgId => text()();
  TextColumn get clinicId => text()();
  TextColumn get patientId => text()();
  TextColumn get appointmentTypeId => text().nullable()();
  TextColumn get startsAt => text()();
  TextColumn get endsAt => text()();
  TextColumn get status => text()();
  TextColumn get source => text()();
  IntColumn get queueNumber => integer().nullable()();
  TextColumn get checkedInAt => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get cancelledReason => text().nullable()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CursorRow')
class LocalCursors extends Table {
  TextColumn get cursorKey => text()();
  TextColumn get cursorValue => text()();

  @override
  Set<Column> get primaryKey => {cursorKey};
}

@DataClassName('MetaRow')
class LocalMeta extends Table {
  TextColumn get metaKey => text()();
  TextColumn get metaValue => text()();

  @override
  Set<Column> get primaryKey => {metaKey};
}

@DataClassName('OutboxRow')
class LocalOutbox extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get entryId => text().unique()();
  TextColumn get targetTable => text()();
  TextColumn get op => text()();
  TextColumn get payload => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  TextColumn get lastAttemptAt => text().nullable()();
  BoolColumn get needsAttention => boolean().withDefault(const Constant(false))();
}

class TodayAppointmentRow {
  const TodayAppointmentRow(this.appointment, this.patientName, this.typeName);
  final AppointmentRow appointment;
  final String? patientName;
  final String? typeName;
}

@DriftDatabase(
  tables: [
    LocalClinics,
    LocalAppointmentTypes,
    LocalPatients,
    LocalAppointments,
    LocalCursors,
    LocalMeta,
    LocalOutbox,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  static QueryExecutor _open() => driftDatabase(
        name: 'climora',
        web: DriftWebOptions(
          sqlite3Wasm: Uri.parse('sqlite3.wasm'),
          driftWorker: Uri.parse('drift_worker.js'),
        ),
      );

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(localPatients, localPatients.userId);
            // أعد جلب المرضى كاملين ليصل user_id.
            await customStatement("DELETE FROM local_cursors WHERE cursor_key LIKE 'patients@%'");
          }
        },
      );

  /// مواعيد عيادة في نطاق زمني (UTC ISO)، مع اسم المريض ونوع الحجز.
  Stream<List<TodayAppointmentRow>> watchAppointmentsBetween(
    String clinicId,
    String fromIso,
    String toIso,
  ) {
    final q = select(localAppointments).join([
      leftOuterJoin(
        localPatients,
        localPatients.id.equalsExp(localAppointments.patientId),
      ),
      leftOuterJoin(
        localAppointmentTypes,
        localAppointmentTypes.id.equalsExp(localAppointments.appointmentTypeId),
      ),
    ])
      ..where(
        localAppointments.clinicId.equals(clinicId) &
            localAppointments.startsAt.isBiggerOrEqualValue(fromIso) &
            localAppointments.startsAt.isSmallerThanValue(toIso),
      )
      ..orderBy([OrderingTerm.asc(localAppointments.startsAt)]);

    return q.watch().map(
          (rows) => [
            for (final r in rows)
              TodayAppointmentRow(
                r.readTable(localAppointments),
                r.readTableOrNull(localPatients)?.fullName,
                r.readTableOrNull(localAppointmentTypes)?.name,
              ),
          ],
        );
  }

  /// عدد المواعيد (غير الملغاة) لكل يوم من آخر 7 أيام شاملة اليوم، الأقدم أولًا.
  Future<List<double>> weeklyCounts(String clinicId, DateTime now) async {
    final today = DateTime(now.year, now.month, now.day);
    final from = DateTime(today.year, today.month, today.day - 6);
    final to = DateTime(today.year, today.month, today.day + 1);

    final rows = await (selectOnly(localAppointments)
          ..addColumns([localAppointments.startsAt])
          ..where(
            localAppointments.clinicId.equals(clinicId) &
                localAppointments.startsAt.isBiggerOrEqualValue(from.toUtc().toIso8601String()) &
                localAppointments.startsAt.isSmallerThanValue(to.toUtc().toIso8601String()) &
                localAppointments.status.equals('cancelled').not(),
          ))
        .get();

    final counts = List<double>.filled(7, 0);
    for (final r in rows) {
      final d = DateTime.parse(r.read(localAppointments.startsAt)!).toLocal();
      final day = DateTime(d.year, d.month, d.day);
      final i = day.difference(from).inDays;
      if (i >= 0 && i < 7) counts[i] += 1;
    }
    return counts;
  }

  /// بحث بالأرقام (تليفون/رقم ملف/مرجع قديم) في الملفات غير المملوكة لحساب.
  Future<List<PatientRow>> findUnownedPatientsByNumber(String needle, {int limit = 20}) =>
      (select(localPatients)
            ..where(
              (t) =>
                  t.userId.isNull() &
                  (t.phone.contains(needle) |
                      t.fileNumber.contains(needle) |
                      t.legacyRef.contains(needle)),
            )
            ..limit(limit))
          .get();

  Future<List<PatientRow>> allUnownedPatients() => (select(localPatients)
        ..where((t) => t.isActive.equals(true) & t.userId.isNull()))
      .get();

  // ---------------- المرضى (واجهة السكرتارية) ----------------

  Stream<List<PatientRow>> watchAllPatients() => (select(localPatients)
        ..where((t) => t.isActive.equals(true))
        ..orderBy([(t) => OrderingTerm.asc(t.fullName)]))
      .watch();

  Future<List<PatientRow>> patientsByFileNumber(String fileNumber) =>
      (select(localPatients)..where((t) => t.fileNumber.equals(fileNumber))).get();

  Future<List<PatientRow>> patientsByPhone(String phone) =>
      (select(localPatients)..where((t) => t.phone.equals(phone))).get();

  // ---------------- outbox ----------------

  /// معرّفات سجلات جدول معيّن التي عليها تعديل لم يُرسل بعد.
  Stream<Set<String>> watchPendingRecordIds(String table) => (select(localOutbox)
        ..where((t) => t.targetTable.equals(table)))
      .watch()
      .map((rows) {
    final ids = <String>{};
    for (final r in rows) {
      final id = (jsonDecode(r.payload) as Map)['id'];
      if (id is String) ids.add(id);
    }
    return ids;
  });

  Stream<List<OutboxRow>> watchAttentionEntries() => (select(localOutbox)
        ..where((t) => t.needsAttention.equals(true))
        ..orderBy([(t) => OrderingTerm.asc(t.seq)]))
      .watch();

  Future<void> retryOutboxEntry(String entryId) =>
      (update(localOutbox)..where((t) => t.entryId.equals(entryId))).write(
        const LocalOutboxCompanion(
          attempts: Value(0),
          needsAttention: Value(false),
          lastError: Value(null),
          lastAttemptAt: Value(null),
        ),
      );

  /// حذف تعديل رفضه الخادم. الإنشاء المحلي لمريض يُحذف معه (لم يصل الخادم أصلًا).
  Future<void> discardOutboxEntry(String entryId) => transaction(() async {
        final row = await (select(localOutbox)..where((t) => t.entryId.equals(entryId)))
            .getSingleOrNull();
        if (row == null) return;
        if (row.targetTable == 'patients') {
          final id = (jsonDecode(row.payload) as Map)['id'];
          if (id is String) {
            await (delete(localPatients)..where((t) => t.id.equals(id))).go();
          }
        }
        await (delete(localOutbox)..where((t) => t.entryId.equals(entryId))).go();
      });

  /// عدد التعديلات المحلية التي لم تُرسل بعد، وعدد من تحتاج انتباهًا.
  Stream<int> watchPendingCount() => customSelect(
        'SELECT COUNT(*) AS c FROM local_outbox WHERE needs_attention = 0',
        readsFrom: {localOutbox},
      ).watchSingle().map((r) => r.read<int>('c'));

  Stream<int> watchAttentionCount() => customSelect(
        'SELECT COUNT(*) AS c FROM local_outbox WHERE needs_attention = 1',
        readsFrom: {localOutbox},
      ).watchSingle().map((r) => r.read<int>('c'));
}
