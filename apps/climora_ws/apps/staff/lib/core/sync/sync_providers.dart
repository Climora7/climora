import 'dart:async';

import 'package:data/data.dart';
import 'package:data_sync/data_sync.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:staff/app/config.dart';
import 'package:staff/app/providers.dart';
import 'package:staff/core/db/app_database.dart';
import 'package:staff/core/db/drift_sync_store.dart';
import 'package:staff/core/sync/outbox_admin.dart';
import 'package:staff/core/sync/supabase_remote_source.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final syncStoreProvider =
    Provider<SyncStore>((ref) => DriftSyncStore(ref.watch(appDatabaseProvider)));

final syncEngineProvider = Provider<SyncEngine>(
  (ref) => SyncEngine(
    remote: SupabaseRemoteSource(),
    store: ref.watch(syncStoreProvider),
  ),
);

final outboxAdminProvider =
    Provider<OutboxAdmin>((ref) => OutboxAdmin(ref.watch(appDatabaseProvider)));

final attentionItemsProvider = StreamProvider.autoDispose<List<OutboxItem>>(
  (ref) => ref.watch(outboxAdminProvider).watchAttention(),
);

final pendingCountProvider = StreamProvider<int>(
  (ref) => ref.watch(appDatabaseProvider).watchPendingCount(),
);

final attentionCountProvider = StreamProvider<int>(
  (ref) => ref.watch(appDatabaseProvider).watchAttentionCount(),
);

/// ما يُزامَن لهذا الدور. الإدارة أونلاين فقط (القسم 5) فلا مزامنة لها.
SyncJob? syncJobFor(ActiveContext c) {
  if (c.role == AppRole.orgAdmin) return null;
  final clinicIds = {
    for (final m in c.memberships)
      if (m.role != AppRole.orgAdmin && m.clinicId != null) m.clinicId!,
  }.toList();
  if (clinicIds.isEmpty) return null;
  return SyncJob(orgId: c.orgId, clinicIds: clinicIds, tables: staffSyncTables);
}

class SyncStatus {
  const SyncStatus({this.syncing = false, this.lastSyncAt, this.error, this.offline = false});
  final bool syncing;
  final DateTime? lastSyncAt;
  final String? error;
  final bool offline;

  SyncStatus copyWith({
    bool? syncing,
    DateTime? lastSyncAt,
    String? error,
    bool clearError = false,
    bool? offline,
  }) =>
      SyncStatus(
        syncing: syncing ?? this.syncing,
        lastSyncAt: lastSyncAt ?? this.lastSyncAt,
        error: clearError ? null : (error ?? this.error),
        offline: offline ?? this.offline,
      );
}

/// يشغّل المزامنة: عند الدخول، وكل 5 دقائق، وعند العودة للتطبيق، ويدويًا.
class SyncController extends Notifier<SyncStatus> {
  Timer? _timer;
  AppLifecycleListener? _lifecycle;
  Timer? _writeTimer;
  bool _running = false;

  @override
  SyncStatus build() {
    _timer = Timer.periodic(SyncPolicy.periodicInterval, (_) => syncNow());
    _lifecycle = AppLifecycleListener(onResume: syncNow);
    ref.onDispose(() {
      _timer?.cancel();
      _writeTimer?.cancel();
      _lifecycle?.dispose();
    });

    ref.listen(activeContextProvider, (_, next) {
      if (next != null) Future.microtask(syncNow);
    }, fireImmediately: true);

    // عضوية معطلة أو مفقودة => مسح المحلي فورًا (القسم 5-8).
    ref.listen(membershipsProvider, (_, next) {
      final memberships = next.valueOrNull;
      if (!kDemoData &&
          memberships != null &&
          ref.read(sessionUserIdProvider) != null &&
          SyncPolicy.mustWipeLocalData(membershipActive: memberships.isNotEmpty)) {
        ref.read(syncStoreProvider).wipeAll();
      }
    });

    return const SyncStatus();
  }

  /// بعد أي كتابة محلية: مزامنة بعد 3 ثوانٍ من آخر كتابة (القسم 5).
  void scheduleSync() {
    _writeTimer?.cancel();
    _writeTimer = Timer(SyncPolicy.writeDebounce, syncNow);
  }

  Future<void> syncNow() async {
    if (_running) return;
    if (kDemoData) return;
    final ctx = ref.read(activeContextProvider);
    final job = ctx == null ? null : syncJobFor(ctx);
    if (job == null) return;

    _running = true;
    state = state.copyWith(syncing: true, clearError: true);
    try {
      final report = await ref.read(syncEngineProvider).run(job);
      state = state.copyWith(
        lastSyncAt: report.networkDown ? null : DateTime.now(),
        offline: report.networkDown,
      );
    } on RemoteException catch (e) {
      debugPrint('Sync error: $e');
      // 42501 أثناء المزامنة: محتمل إيقاف الحساب. أعد فحص العضويات (تؤدي لشاشة الإيقاف).
      if (e.kind == RemoteErrorKind.forbidden) ref.invalidate(membershipsProvider);
      state = state.copyWith(error: e.toString());
    } catch (e) {
      debugPrint('Sync error: $e');
      state = state.copyWith(error: e.toString());
    } finally {
      _running = false;
      state = state.copyWith(syncing: false);
    }
  }

  /// تسجيل الخروج يمسح البيانات المحلية (الويب قد يكون جهازًا مشتركًا).
  Future<void> signOut() async {
    if (!kDemoData) await ref.read(syncStoreProvider).wipeAll();
    await ref.read(authRepositoryProvider).signOut();
  }
}

final syncControllerProvider =
    NotifierProvider<SyncController, SyncStatus>(SyncController.new);
