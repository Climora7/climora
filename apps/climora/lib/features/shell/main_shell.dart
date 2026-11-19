import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/theme/colors.dart';
import '../../core/util/responsive.dart';
import 'climora_nav_bar.dart';

/// Bottom navigation on phones, navigation rail on tablets / desktop.
/// Also re-checks on start/resume that the hospital has not suspended this account.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAccount());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkAccount();
  }

  Future<void> _checkAccount() async {
    final repo = ref.read(authRepositoryProvider);
    try {
      final p = await repo.myProfile();
      if (p?['status'] == 'suspended') {
        await repo.signOut();
        ref.read(suspendedProvider.notifier).state = true;
        return;
      }
      if ((p?['phone'] ?? '') == '' && mounted) {
        context.go('/complete-profile');
        return;
      }
      await repo.ensureMyPatient(); // idempotent; covers accounts created before self-service
      ref.invalidate(myPatientProvider);
      ref.invalidate(unreadCountProvider);
    } catch (_) {}
  }

  int _lastBranch = 0;

  void _go(int i) {
    // Leaving the notifications tab marks everything as read.
    if (_lastBranch == _notifBranch && i != _notifBranch) _markNotificationsRead();
    _lastBranch = i;
    if (i == _notifBranch) ref.invalidate(notificationsProvider);
    widget.shell.goBranch(i, initialLocation: i == widget.shell.currentIndex);
  }

  static const _notifBranch = 3;

  Future<void> _markNotificationsRead() async {
    try {
      await ref.read(supabaseProvider).from('notifications').update({'status': 'read'}).neq('status', 'read');
    } catch (_) {}
    if (mounted) {
      ref.invalidate(unreadCountProvider);
      ref.invalidate(notificationsProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final index = widget.shell.currentIndex;
    _lastBranch = index;
    final unread = ref.watch(unreadCountProvider).valueOrNull ?? 0;
    final slots = climoraSlots();

    if (context.isWide) {
      // Rail order mirrors the phone bar: home first, then the others.
      const order = [0, 1, 2, 3, 4];
      final byBranch = {for (final s in slots) s.branch: s};
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: index,
              onDestinationSelected: _go,
              backgroundColor: Colors.white,
              labelType: NavigationRailLabelType.all,
              indicatorColor: CColors.mint,
              selectedIconTheme: const IconThemeData(color: CColors.tealDark),
              unselectedIconTheme: const IconThemeData(color: CColors.muted),
              selectedLabelTextStyle:
                  const TextStyle(color: CColors.tealDark, fontWeight: FontWeight.w700, fontSize: 12),
              unselectedLabelTextStyle: const TextStyle(color: CColors.muted, fontSize: 12),
              destinations: [
                for (final b in order)
                  NavigationRailDestination(
                    icon: Badge(
                      isLabelVisible: b == _notifBranch && unread > 0,
                      label: Text(unread > 9 ? '9+' : '$unread'),
                      child: Icon(byBranch[b]!.icon),
                    ),
                    selectedIcon: Icon(byBranch[b]!.selectedIcon),
                    label: Text(byBranch[b]!.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1, color: CColors.divider),
            Expanded(child: widget.shell),
          ],
        ),
      );
    }
    return Scaffold(
      body: widget.shell,
      bottomNavigationBar: ClimoraNavBar(
        slots: slots,
        currentBranch: index,
        onSelect: _go,
        badgeBranch: _notifBranch,
        badgeCount: unread,
      ),
    );
  }
}
