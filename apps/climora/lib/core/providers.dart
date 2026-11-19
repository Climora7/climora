import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/auth/data/auth_repository.dart';
import '../features/auth/data/biometric_service.dart';
import '../features/auth/data/credential_store.dart';

final sharedPrefsProvider = Provider<SharedPreferences>(
  (_) => throw UnimplementedError('Override sharedPrefsProvider in main()'),
);

final supabaseProvider = Provider<SupabaseClient>((_) => Supabase.instance.client);

final authRepositoryProvider =
    Provider((ref) => AuthRepository(ref.watch(supabaseProvider)));

final biometricServiceProvider =
    Provider((ref) => BiometricService(ref.watch(sharedPrefsProvider)));

final credentialStoreProvider =
    Provider((ref) => CredentialStore(ref.watch(sharedPrefsProvider)));

/// Email + password typed in THIS session. Used once to store the password in the
/// keystore when the user turns biometrics on. Never persisted by itself.
final pendingCredsProvider =
    StateProvider<({String email, String password})?>((_) => null);

/// Set when the hospital suspended the account; the router shows /suspended.
final suspendedProvider = StateProvider<bool>((_) => false);

/// true => app is locked and the lock screen must be shown.
class LockController extends StateNotifier<bool> {
  LockController(super.locked);
  void lock() => state = true;
  void unlock() => state = false;
}

final lockProvider = StateNotifierProvider<LockController, bool>((ref) {
  final signedIn = ref.watch(supabaseProvider).auth.currentSession != null;
  final enabled = ref.watch(biometricServiceProvider).enabled;
  final soft = ref.watch(credentialStoreProvider).softLoggedOut;
  return LockController(signedIn && enabled && !soft); // cold start
});

/// true => the user pressed "log out" while biometrics are on: the Supabase session is kept
/// but the app behaves as signed out (login screen) until fingerprint/password succeeds.
class SoftLogoutController extends StateNotifier<bool> {
  SoftLogoutController(this._store) : super(_store.softLoggedOut);
  final CredentialStore _store;
  Future<void> set(bool v) async {
    await _store.setSoftLoggedOut(v);
    state = v;
  }
}

final softLogoutProvider = StateNotifierProvider<SoftLogoutController, bool>(
  (ref) => SoftLogoutController(ref.watch(credentialStoreProvider)),
);

// ---- Data (all protected by RLS) ----

final profileProvider = FutureProvider.autoDispose<Map<String, dynamic>?>(
  (ref) => ref.watch(authRepositoryProvider).myProfile(),
);

final myPatientProvider = FutureProvider.autoDispose<Map<String, dynamic>?>(
  (ref) => ref.watch(authRepositoryProvider).myPatient(),
);

final appointmentsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final rows = await ref
      .watch(supabaseProvider)
      .from('appointments')
      .select('id,starts_at,ends_at,status,clinics(name)')
      .order('starts_at', ascending: true)
      .limit(100);
  return List<Map<String, dynamic>>.from(rows);
});

final clinicsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final rows = await ref
      .watch(supabaseProvider)
      .from('clinics')
      .select('id,name,room_label')
      .eq('is_active', true)
      .order('name');
  return List<Map<String, dynamic>>.from(rows);
});

/// Number of unread in-app notifications (red badge on the bell tab).
final unreadCountProvider = FutureProvider.autoDispose<int>((ref) async {
  final rows = await ref
      .watch(supabaseProvider)
      .from('notifications')
      .select('id')
      .eq('channel', 'in_app')
      .neq('status', 'read')
      .limit(99);
  return (rows as List).length;
});

final notificationsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final rows = await ref
      .watch(supabaseProvider)
      .from('notifications')
      .select('id,title,body,status,created_at')
      .eq('channel', 'in_app')
      .order('created_at', ascending: false)
      .limit(50);
  return List<Map<String, dynamic>>.from(rows);
});
