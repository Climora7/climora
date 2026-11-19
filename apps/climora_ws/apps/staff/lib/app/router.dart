import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:staff/app/providers.dart';
import 'package:staff/features/accounts/domain/entities/accounts_entities.dart';
import 'package:staff/features/accounts/presentation/account_details_page.dart';
import 'package:staff/features/accounts/presentation/accounts_page.dart';
import 'package:staff/features/auth/login_page.dart';
import 'package:staff/features/auth/status_pages.dart';
import 'package:staff/features/patients/presentation/patients_page.dart';
import 'package:staff/features/shell/coming_soon_page.dart';
import 'package:staff/features/shell/destinations.dart';
import 'package:staff/features/shell/staff_shell.dart';
import 'package:staff/features/today/presentation/today_page.dart';
import 'package:staff/l10n/app_localizations.dart';

/// منطق الحراسة منفصل ليُختبر مباشرة.
@visibleForTesting
String? guardRedirect({
  required String location,
  required String? userId,
  required AsyncValue<Object?> membershipsState,
  required ActiveContext? ctx,
}) {
  String? to(String target) => location == target ? null : target;

  if (userId == null) return to('/login');
  if (membershipsState.isLoading && !membershipsState.hasValue) {
    return to('/loading');
  }
  if (membershipsState.hasError) return to('/session-error');
  if (ctx == null) return to('/no-access');
  if (!location.startsWith('/${rolePrefix(ctx.role)}/')) {
    return homePathFor(ctx.role);
  }
  return null;
}

/// الشاشات المبنيّة فعلًا. أي مسار غيرها يعرض "قيد البناء".
final Map<String, WidgetBuilder> _builtPages = {
  '/doctor/today': (_) => const TodayPage(variant: TodayVariant.doctor),
  '/secretary/today': (_) => const TodayPage(variant: TodayVariant.secretary),
  '/secretary/patients': (_) => const PatientsPage(),
  '/admin/accounts': (_) => const AccountsPage(),
  '/secretary/accounts': (_) => const AccountsPage(),
};

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionUserIdProvider, (_, __) => refresh.value++);
  ref.listen(membershipsProvider, (_, __) => refresh.value++);
  ref.listen(activeContextProvider, (_, __) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/loading',
    refreshListenable: refresh,
    redirect: (context, state) => guardRedirect(
      location: state.matchedLocation,
      userId: ref.read(sessionUserIdProvider),
      membershipsState: ref.read(membershipsProvider),
      ctx: ref.read(activeContextProvider),
    ),
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(path: '/loading', builder: (_, __) => const LoadingPage()),
      GoRoute(path: '/no-access', builder: (_, __) => const NoAccessPage()),
      GoRoute(
        path: '/session-error',
        builder: (_, __) => const SessionErrorPage(),
      ),
      ShellRoute(
        builder: (_, __, child) => StaffShell(child: child),
        routes: [
          for (final d in staffDestinations)
            GoRoute(
              path: d.path,
              builder: (context, _) =>
                  _builtPages[d.path]?.call(context) ??
                  ComingSoonPage(title: d.label(AppLocalizations.of(context))),
              routes: [
                if (d.path.endsWith('/accounts'))
                  GoRoute(
                    path: ':userId',
                    builder: (context, state) => AccountDetailsPage(
                      userId: state.pathParameters['userId']!,
                      initial: state.extra is AccountSummary ? state.extra! as AccountSummary : null,
                    ),
                  ),
              ],
            ),
        ],
      ),
    ],
  );
});
