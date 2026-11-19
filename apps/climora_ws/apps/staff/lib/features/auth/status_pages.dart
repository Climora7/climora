import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:staff/app/providers.dart';
import 'package:staff/l10n/app_localizations.dart';

class LoadingPage extends StatelessWidget {
  const LoadingPage({super.key});
  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: SafeArea(child: SkeletonList()));
}

class NoAccessPage extends ConsumerWidget {
  const NoAccessPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final status = ref.watch(myAccountStatusProvider);

    if (status.isLoading) {
      return const Scaffold(body: SafeArea(child: SkeletonList()));
    }
    final suspended = status.valueOrNull?.isSuspended ?? false;
    final reason = status.valueOrNull?.suspendedReason;

    return Scaffold(
      body: EmptyState(
        icon: suspended ? Icons.block_rounded : Icons.lock_outline_rounded,
        title: suspended ? l.accountSuspendedTitle : l.noAccessTitle,
        message: suspended
            ? [
                l.accountSuspendedBody,
                if (reason != null && reason.isNotEmpty) l.accountSuspendedReason(reason),
              ].join('\n')
            : l.noAccessBody,
        actionLabel: l.signOut,
        onAction: () => ref.read(authRepositoryProvider).signOut(),
      ),
    );
  }
}

class SessionErrorPage extends ConsumerWidget {
  const SessionErrorPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: ErrorState(
        title: l.sessionErrorTitle,
        message: l.networkError,
        retryLabel: l.retry,
        onRetry: () => ref.invalidate(membershipsProvider),
      ),
    );
  }
}
