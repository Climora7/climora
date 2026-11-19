import 'package:flutter/material.dart';
import 'package:kit_ui/src/breakpoints.dart';
import 'package:kit_ui/src/colors.dart';
import 'package:kit_ui/src/states.dart';

class AdaptiveDestination {
  const AdaptiveDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// هيكل التنقل المتجاوب الوحيد في المشروع:
/// compact: شريط سفلي (5 كحد أقصى، والزائد في "المزيد") · medium: NavigationRail
/// expanded/large: قائمة جانبية ثابتة (large بحد أقصى 1440 للمحتوى).
class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.isOffline = false,
    this.offlineLabel = '',
    this.moreLabel = 'More',
    this.brand,
  });

  final List<AdaptiveDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;
  final bool isOffline;
  final String offlineLabel;
  final String moreLabel;
  final Widget? brand;

  static const int _maxBottomItems = 5;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wc = windowClassOf(constraints.maxWidth);
        final content = Column(
          children: [
            if (isOffline) OfflineBanner(label: offlineLabel),
            Expanded(
              child: wc == WindowClass.large
                  ? Align(
                      alignment: AlignmentDirectional.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: kLargeContentMaxWidth,
                        ),
                        child: body,
                      ),
                    )
                  : body,
            ),
          ],
        );

        switch (wc) {
          case WindowClass.compact:
            return _compact(context, content);
          case WindowClass.medium:
            return _medium(content);
          case WindowClass.expanded:
          case WindowClass.large:
            return _sidebar(content);
        }
      },
    );
  }

  Widget _compact(BuildContext context, Widget content) {
    final overflow = destinations.length > _maxBottomItems;
    final visibleCount = overflow ? _maxBottomItems - 1 : destinations.length;
    final items = <NavigationDestination>[
      for (final d in destinations.take(visibleCount))
        NavigationDestination(
          icon: Icon(d.icon),
          selectedIcon: Icon(d.selectedIcon),
          label: d.label,
        ),
      if (overflow)
        NavigationDestination(
          icon: const Icon(Icons.more_horiz_rounded),
          label: moreLabel,
        ),
    ];
    final navSelected =
        overflow && selectedIndex >= visibleCount ? visibleCount : selectedIndex;

    return Scaffold(
      body: SafeArea(bottom: false, child: content),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navSelected,
        destinations: items,
        onDestinationSelected: (i) {
          if (overflow && i == visibleCount) {
            _showMore(context, visibleCount);
          } else {
            onDestinationSelected(i);
          }
        },
      ),
    );
  }

  void _showMore(BuildContext context, int from) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = from; i < destinations.length; i++)
              ListTile(
                minTileHeight: 48,
                leading: Icon(destinations[i].icon),
                title: Text(destinations[i].label),
                selected: i == selectedIndex,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  onDestinationSelected(i);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _medium(Widget content) {
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final d in destinations)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: Text(d.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }

  Widget _sidebar(Widget content) {
    return Scaffold(
      body: Row(
        children: [
          Container(
            width: 260,
            color: ClimoraColors.deepNavy,
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: brand ??
                        const Text(
                          'CLIMORA',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: [
                        for (var i = 0; i < destinations.length; i++)
                          _SidebarItem(
                            destination: destinations[i],
                            selected: i == selectedIndex,
                            onTap: () => onDestinationSelected(i),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: SafeArea(child: content)),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final AdaptiveDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? Colors.white.withAlpha(31) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            hoverColor: Colors.white.withAlpha(20),
            focusColor: Colors.white.withAlpha(38),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Icon(
                      selected ? destination.selectedIcon : destination.icon,
                      color: selected ? Colors.white : Colors.white70,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        destination.label,
                        style: TextStyle(
                          color: selected ? Colors.white : Colors.white70,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
