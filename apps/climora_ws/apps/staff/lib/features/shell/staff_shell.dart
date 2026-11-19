import 'package:data/data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:staff/app/config.dart';
import 'package:staff/app/providers.dart';
import 'package:staff/core/sync/sync_providers.dart';
import 'package:staff/features/shell/attention_sheet.dart';
import 'package:staff/features/shell/destinations.dart';
import 'package:staff/l10n/app_localizations.dart';
import 'package:staff/shared/brand_mark.dart';

String _roleLabel(AppLocalizations l, AppRole r) => switch (r) {
      AppRole.orgAdmin => l.roleOrgAdmin,
      AppRole.doctor => l.roleDoctor,
      AppRole.secretary => l.roleSecretary,
    };

class StaffShell extends ConsumerWidget {
  const StaffShell({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final ctx = ref.watch(activeContextProvider);
    if (ctx == null) return const SizedBox.shrink();

    final dests = destinationsFor(ctx.role);
    final location = GoRouterState.of(context).matchedLocation;
    final idx = dests.indexWhere((d) => location.startsWith(d.path));
    final offline = ref.watch(isOfflineProvider).valueOrNull ?? false;
    ref.read(syncControllerProvider); // يشغّل المزامنة ويبقيها حيّة

    return AdaptiveScaffold(
      destinations: [
        for (final d in dests)
          AdaptiveDestination(
            icon: d.icon,
            selectedIcon: d.selectedIcon,
            label: d.label(l),
          ),
      ],
      selectedIndex: idx < 0 ? 0 : idx,
      onDestinationSelected: (i) => context.go(dests[i].path),
      isOffline: offline,
      offlineLabel: l.offline,
      moreLabel: l.more,
      brand: const BrandMark(),
      body: Column(
        children: [
          _ContextBar(ctx: ctx),
          const Divider(),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _ContextBar extends ConsumerWidget {
  const _ContextBar({required this.ctx});
  final ActiveContext ctx;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final clinicName = ctx.activeMembership?.clinic?.name;

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  clinicName ?? _roleLabel(l, ctx.role),
                  style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
                if (clinicName != null)
                  Text(_roleLabel(l, ctx.role), style: t.bodySmall),
              ],
            ),
          ),
          const _SyncButton(),
          if (ctx.roles.length > 1)
            PopupMenuButton<AppRole>(
              tooltip: l.switchRole,
              icon: const Icon(Icons.swap_horiz_rounded),
              onSelected: (r) {
                ref.read(activeContextProvider.notifier).selectRole(r);
                context.go(homePathFor(r));
              },
              itemBuilder: (_) => [
                for (final r in ctx.roles)
                  CheckedPopupMenuItem(
                    value: r,
                    checked: r == ctx.role,
                    child: Text(_roleLabel(l, r)),
                  ),
              ],
            ),
          if (ctx.roleMemberships.length > 1)
            PopupMenuButton<String>(
              tooltip: l.switchClinic,
              icon: const Icon(Icons.local_hospital_rounded),
              onSelected: (id) =>
                  ref.read(activeContextProvider.notifier).selectClinic(id),
              itemBuilder: (_) => [
                for (final m in ctx.roleMemberships)
                  if (m.clinicId != null)
                    CheckedPopupMenuItem(
                      value: m.clinicId!,
                      checked: m.clinicId == ctx.clinicId,
                      child: Text(m.clinic?.name ?? m.clinicId!),
                    ),
              ],
            ),
          IconButton(
            tooltip: l.signOut,
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => ref.read(syncControllerProvider.notifier).signOut(),
          ),
        ],
      ),
    );
  }
}

class _SyncButton extends ConsumerWidget {
  const _SyncButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (kDemoData) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final status = ref.watch(syncControllerProvider);
    final pending = ref.watch(pendingCountProvider).valueOrNull ?? 0;
    final attention = ref.watch(attentionCountProvider).valueOrNull ?? 0;

    final lines = <String>[
      if (status.syncing)
        l.syncing
      else if (status.error != null)
        l.syncFailed
      else if (status.lastSyncAt == null)
        l.syncNever
      else
        l.syncLast(formatHm(status.lastSyncAt!)),
      if (pending > 0) l.pendingChanges(pending),
      if (attention > 0) l.needsAttention(attention),
    ];

    final Widget icon = status.syncing
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Icon(
            status.offline
                ? Icons.cloud_off_rounded
                : status.error != null
                    ? Icons.sync_problem_rounded
                    : Icons.sync_rounded,
          );

    return IconButton(
      tooltip: lines.join('\n'),
      onPressed: status.syncing
          ? null
          : attention > 0
              ? () => showAttentionSheet(context)
              : () => ref.read(syncControllerProvider.notifier).syncNow(),
      icon: Badge.count(
        count: attention,
        isLabelVisible: attention > 0,
        child: icon,
      ),
    );
  }
}
