import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:data/data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final authRepositoryProvider =
    Provider<AuthRepository>((ref) => AuthRepository(ClimoraClient.instance));

final sessionProvider = StreamProvider<Session?>((ref) async* {
  final auth = ClimoraClient.instance.auth;
  yield auth.currentSession;
  await for (final s in auth.onAuthStateChange) {
    yield s.session;
  }
});

/// معرّف المستخدم الحالي. أثناء تحميل أول قيمة نقرأ الجلسة المحفوظة مباشرة
/// لتفادي وميض شاشة الدخول.
final sessionUserIdProvider = Provider<String?>((ref) {
  return ref.watch(sessionProvider).when(
        data: (s) => s?.user.id,
        loading: () => ClimoraClient.instance.auth.currentUser?.id,
        error: (_, __) => null,
      );
});

final membershipsProvider = FutureProvider<List<Membership>>((ref) async {
  final userId = ref.watch(sessionUserIdProvider);
  if (userId == null) return const [];
  try {
    return await ref.watch(authRepositoryProvider).fetchMemberships();
  } on PostgrestException catch (e) {
    // 42501 = محتمل أن الحساب موقوف (policy مقيِّدة). نعامله كأنه بلا عضويات،
    // فتظهر شاشة "لا وصول" التي تسأل my_account_status.
    if (e.code == '42501') return const [];
    rethrow;
  }
});

/// حالة حسابي (نشط/موقوف). تُقرأ فقط في شاشة "لا وصول" لتمييز الإيقاف.
final myAccountStatusProvider = FutureProvider.autoDispose<MyAccountStatus?>((ref) async {
  try {
    return await ref.watch(authRepositoryProvider).myAccountStatus();
  } catch (_) {
    return null; // لا نخمّن: تظهر الرسالة العامة
  }
});

/// السياق النشط: الدور (والعيادة) المختار حاليًا.
class ActiveContext {
  const ActiveContext({
    required this.memberships,
    required this.role,
    this.clinicId,
  });

  final List<Membership> memberships;
  final AppRole role;
  final String? clinicId;

  List<AppRole> get roles =>
      {for (final m in memberships) m.role}.toList(growable: false);

  List<Membership> get roleMemberships =>
      memberships.where((m) => m.role == role).toList(growable: false);

  String get orgId => memberships.first.orgId;

  Membership? get activeMembership {
    for (final m in roleMemberships) {
      if (m.clinicId == clinicId) return m;
    }
    return roleMemberships.isEmpty ? null : roleMemberships.first;
  }

  ActiveContext copyWith({AppRole? role, String? clinicId}) => ActiveContext(
        memberships: memberships,
        role: role ?? this.role,
        clinicId: clinicId ?? this.clinicId,
      );
}

class ActiveContextNotifier extends Notifier<ActiveContext?> {
  @override
  ActiveContext? build() {
    final memberships = ref.watch(membershipsProvider).valueOrNull;
    if (memberships == null || memberships.isEmpty) return null;
    // الافتراضي: سريري أولًا (طبيب ثم سكرتارية) ثم الإدارة، لأن دور الإدارة
    // وحده لا يعطي وصولًا للبيانات السريرية.
    final role = _defaultRole(memberships);
    return ActiveContext(
      memberships: memberships,
      role: role,
      clinicId: _firstClinic(memberships, role),
    );
  }

  void selectRole(AppRole role) {
    final s = state;
    if (s == null) return;
    state = ActiveContext(
      memberships: s.memberships,
      role: role,
      clinicId: _firstClinic(s.memberships, role),
    );
  }

  void selectClinic(String clinicId) {
    final s = state;
    if (s == null) return;
    state = s.copyWith(clinicId: clinicId);
  }

  static AppRole _defaultRole(List<Membership> m) {
    for (final r in const [AppRole.doctor, AppRole.secretary, AppRole.orgAdmin]) {
      if (m.any((x) => x.role == r)) return r;
    }
    return m.first.role;
  }

  static String? _firstClinic(List<Membership> m, AppRole role) {
    for (final x in m) {
      if (x.role == role) return x.clinicId;
    }
    return null;
  }
}

final activeContextProvider =
    NotifierProvider<ActiveContextNotifier, ActiveContext?>(
  ActiveContextNotifier.new,
);

/// connectivity_plus يخبرنا بوجود شبكة لا بوجود إنترنت فعلي. كافٍ لشريط التنبيه.
final isOfflineProvider = StreamProvider<bool>((ref) async* {
  final c = Connectivity();
  bool off(List<ConnectivityResult> r) =>
      r.isEmpty || r.every((x) => x == ConnectivityResult.none);
  yield off(await c.checkConnectivity());
  await for (final r in c.onConnectivityChanged) {
    yield off(r);
  }
});
