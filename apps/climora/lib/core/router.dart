import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthChangeEvent;

import '../features/appointments/appointments_tab.dart';
import '../features/auth/presentation/biometric_offer_screen.dart';
import '../features/auth/presentation/complete_profile_screen.dart';
import '../features/auth/presentation/forgot_screen.dart';
import '../features/auth/presentation/lock_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/new_password_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/auth/presentation/suspended_screen.dart';
import '../features/auth/presentation/verify_screen.dart';
import '../features/auth/presentation/welcome_screen.dart';
import '../features/home/home_tab.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/profile/profile_tab.dart';
import '../features/records/records_tab.dart';
import '../features/shell/main_shell.dart';
import 'providers.dart';

/// Pure routing decision (unit-testable).
String? decideRedirect({
  required String location,
  required bool signedIn,
  required bool locked,
  bool suspended = false,
  bool returning = false,
}) {
  const entry = {'/welcome', '/login', '/register', '/forgot'};
  if (suspended && !signedIn) return location == '/suspended' ? null : '/suspended';
  if (!signedIn) {
    if (entry.contains(location) || location == '/verify') return null;
    return returning ? '/login' : '/welcome';
  }
  if (locked) return location == '/lock' ? null : '/lock';
  if (location == '/lock' || location == '/suspended' || entry.contains(location)) return '/home';
  return null; // /verify, /new-password, /complete-profile, /biometric-offer, tabs stay put
}

CustomTransitionPage<void> _fade(GoRouterState s, Widget child) => CustomTransitionPage<void>(
      key: s.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 260),
      transitionsBuilder: (_, a, __, c) => FadeTransition(
        opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
        child: c,
      ),
    );

final routerProvider = Provider<GoRouter>((ref) {
  final client = ref.watch(supabaseProvider);
  final creds = ref.read(credentialStoreProvider);
  final refresh = ValueNotifier<int>(0);
  final sub = client.auth.onAuthStateChange.listen((data) {
    if (data.event == AuthChangeEvent.signedOut) {
      ref.read(pendingCredsProvider.notifier).state = null; // never keep a password after logout
    }
    refresh.value++;
  });
  ref.listen<bool>(lockProvider, (_, __) => refresh.value++);
  ref.listen<bool>(softLogoutProvider, (_, __) => refresh.value++);
  ref.listen<bool>(suspendedProvider, (_, __) => refresh.value++);
  ref.onDispose(() {
    sub.cancel();
    refresh.dispose();
  });

  return GoRouter(
    initialLocation: creds.hasReturningUser ? '/login' : '/welcome',
    refreshListenable: refresh,
    redirect: (context, state) => decideRedirect(
      location: state.matchedLocation,
      signedIn: client.auth.currentSession != null && !ref.read(softLogoutProvider),
      locked: ref.read(lockProvider),
      suspended: ref.read(suspendedProvider),
      returning: creds.hasReturningUser,
    ),
    routes: [
      GoRoute(path: '/welcome', pageBuilder: (c, s) => _fade(s, const WelcomeScreen())),
      GoRoute(path: '/login', pageBuilder: (c, s) => _fade(s, const LoginScreen())),
      GoRoute(path: '/register', pageBuilder: (c, s) => _fade(s, const RegisterScreen())),
      GoRoute(path: '/forgot', pageBuilder: (c, s) => _fade(s, const ForgotScreen())),
      GoRoute(
        path: '/verify',
        pageBuilder: (c, s) {
          final args = s.extra;
          if (args is! VerifyArgs) return _fade(s, const WelcomeScreen());
          return _fade(s, VerifyScreen(args: args));
        },
      ),
      GoRoute(path: '/new-password', pageBuilder: (c, s) => _fade(s, const NewPasswordScreen())),
      GoRoute(path: '/complete-profile', pageBuilder: (c, s) => _fade(s, const CompleteProfileScreen())),
      GoRoute(path: '/biometric-offer', pageBuilder: (c, s) => _fade(s, const BiometricOfferScreen())),
      GoRoute(path: '/lock', pageBuilder: (c, s) => _fade(s, const LockScreen())),
      GoRoute(path: '/suspended', pageBuilder: (c, s) => _fade(s, const SuspendedScreen())),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', pageBuilder: (c, s) => NoTransitionPage(key: s.pageKey, child: const HomeTab())),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/appointments',
                pageBuilder: (c, s) => NoTransitionPage(key: s.pageKey, child: const AppointmentsTab())),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/records',
                pageBuilder: (c, s) => NoTransitionPage(key: s.pageKey, child: const RecordsTab())),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/notifications',
                pageBuilder: (c, s) => NoTransitionPage(key: s.pageKey, child: const NotificationsScreen())),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/profile',
                pageBuilder: (c, s) => NoTransitionPage(key: s.pageKey, child: const ProfileTab())),
          ]),
        ],
      ),
    ],
  );
});
