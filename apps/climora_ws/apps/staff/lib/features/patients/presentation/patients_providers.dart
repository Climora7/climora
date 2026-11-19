import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:staff/core/sync/sync_providers.dart';
import 'package:staff/features/patients/data/drift_patients_repository.dart';
import 'package:staff/features/patients/domain/entities/patient.dart';
import 'package:staff/features/patients/domain/repositories/patients_repository.dart';
import 'package:staff/features/patients/domain/usecases/create_patient.dart';

final patientsRepositoryProvider = Provider<PatientsRepository>(
  (ref) => DriftPatientsRepository(ref.watch(appDatabaseProvider)),
);

final patientsStreamProvider = StreamProvider.autoDispose<List<Patient>>(
  (ref) => ref.watch(patientsRepositoryProvider).watchAll(),
);

/// مرضى عليهم تعديل لم يُرسل للخادم بعد (للشارة "لم يُرسل").
final pendingPatientIdsProvider = StreamProvider.autoDispose<Set<String>>(
  (ref) => ref.watch(appDatabaseProvider).watchPendingRecordIds('patients'),
);

final createPatientProvider = Provider<CreatePatient>(
  (ref) => CreatePatient(ref.watch(patientsRepositoryProvider)),
);
