import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';
import '../../l10n/strings.dart';

/// One slot of the bar. [branch] is the StatefulShellRoute branch index.
class NavSlot {
  const NavSlot({required this.branch, required this.icon, required this.selectedIcon, required this.label});
  final int branch;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// White bar with a smooth notch and a floating centre Home button (the app logo).
/// Same geometry as the shopping-app reference; every size scales with the screen width
/// (no extra package needed). [slots] has exactly 5 entries; index 2 is the centre button.
class ClimoraNavBar extends StatelessWidget {
  const ClimoraNavBar({
    super.key,
    required this.slots,
    required this.currentBranch,
    required this.onSelect,
    this.badgeBranch,
    this.badgeCount = 0,
  }) : assert(slots.length == 5);

  final List<NavSlot> slots;
  final int currentBranch;
  final ValueChanged<int> onSelect;
  final int? badgeBranch;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final barWidth = (mq.size.width - 28).clamp(280.0, 520.0);
    // 1.0 at a 390dp-wide phone; shrinks on small phones, grows (capped) on tablets.
    final s = ((barWidth + 28) / 390).clamp(0.8, 1.25);

    Widget item(int i) => _Item(
      slot: slots[i],
      s: s,
      selected: currentBranch == slots[i].branch,
      badge: badgeBranch == slots[i].branch ? badgeCount : 0,
      onTap: () => onSelect(slots[i].branch),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: mq.padding.bottom),
      child: Center(
        heightFactor: 1,
        child: SizedBox(
          width: barWidth,
          height: 100 * s,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              // Background shape (white, notch, soft shadow)
              Positioned(
                left: 0,
                right: 0,
                bottom: 8 * s,
                height: 74 * s,
                child: CustomPaint(
                  painter: _NavPainter(s),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14 * s),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        item(0),
                        item(1),
                        SizedBox(width: 58 * s),
                        item(3),
                        item(4),
                      ],
                    ),
                  ),
                ),
              ),
              // Floating Home button: the logo only, no backing shape
              Positioned(
                top: 0,
                child: _CenterButton(
                  slot: slots[2],
                  s: s,
                  selected: currentBranch == slots[2].branch,
                  onTap: () => onSelect(slots[2].branch),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavPainter extends CustomPainter {
  _NavPainter(this.s);
  final double s;

  @override
  void paint(Canvas canvas, Size size) {
    final r = 28 * s;
    final notchRadius = 42 * s;
    final depth = 34 * s;
    final cx = size.width / 2;

    final path = Path()
      ..moveTo(r, 0)
      ..quadraticBezierTo(0, 0, 0, r)
      ..lineTo(0, size.height - r)
      ..quadraticBezierTo(0, size.height, r, size.height)
      ..lineTo(size.width - r, size.height)
      ..quadraticBezierTo(size.width, size.height, size.width, size.height - r)
      ..lineTo(size.width, r)
      ..quadraticBezierTo(size.width, 0, size.width - r, 0)
    // ---- notch (right side first: the path runs right -> left on the top edge)
      ..lineTo(cx + notchRadius + 18 * s, 0)
      ..cubicTo(cx + notchRadius, 0, cx + notchRadius, depth, cx, depth)
      ..cubicTo(cx - notchRadius, depth, cx - notchRadius, 0, cx - notchRadius - 18 * s, 0)
      ..close();

    canvas.drawShadow(path, Colors.black26, 20, true);
    canvas.drawPath(path, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _NavPainter old) => old.s != s;
}

class _Item extends StatelessWidget {
  const _Item({
    required this.slot,
    required this.s,
    required this.selected,
    required this.badge,
    required this.onTap,
  });
  final NavSlot slot;
  final double s;
  final bool selected;
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = badge > 0 ? '${slot.label}، $badge غير مقروء' : slot.label;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: ExcludeSemantics(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(30 * s),
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              width: (selected ? 72 : 46) * s,
              height: 60 * s,
              decoration: BoxDecoration(
                color: selected ? const Color(0xFFE3F6F8) : Colors.transparent,
                borderRadius: BorderRadius.circular(26 * s),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  if (selected)
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(slot.selectedIcon, size: 22 * s, color: CColors.tealDark),
                        SizedBox(height: 3 * s),
                        Text(
                          slot.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10 * s,
                            fontWeight: FontWeight.w700,
                            color: CColors.tealDark,
                            height: 1,
                          ),
                        ),
                      ],
                    )
                  else
                    Center(child: Icon(slot.icon, size: 23 * s, color: const Color(0xFF667085))),
                  if (badge > 0)
                    Positioned(
                      right: selected ? 6 * s : 2 * s,
                      top: 4 * s,
                      child: _Badge(count: badge, s: s),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.count, required this.s});
  final int count;
  final double s;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minWidth: 18 * s, minHeight: 18 * s),
      padding: EdgeInsets.symmetric(horizontal: 4 * s),
      decoration: BoxDecoration(
        color: const Color(0xFFFF4D5A),
        borderRadius: BorderRadius.circular(12 * s),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 8, offset: Offset(0, 3))],
      ),
      alignment: Alignment.center,
      child: Text(
        count > 9 ? '9+' : '$count',
        style: TextStyle(color: Colors.white, fontSize: 10 * s, fontWeight: FontWeight.w800, height: 1),
      ),
    );
  }
}

class _CenterButton extends StatelessWidget {
  const _CenterButton({required this.slot, required this.s, required this.selected, required this.onTap});
  final NavSlot slot;
  final double s;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = 80 * s;
    return Semantics(
      button: true,
      selected: selected,
      label: slot.label,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedScale(
            scale: selected ? 1.05 : 1,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            child: SizedBox(
              width: size,
              height: size,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  // glow sits behind the opaque logo disc, so no backing shape is visible
                  Container(
                    width: size * 0.84,
                    height: size * 0.84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: CColors.teal.withValues(alpha: selected ? 0.5 : 0.3),
                          blurRadius: 24,
                          spreadRadius: 1,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                  ),
                  Image.asset(
                    'assets/images/climora_home.png',
                    width: size,
                    height: size,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

List<NavSlot> climoraSlots() => const [
  NavSlot(branch: 1, icon: Icons.event_outlined, selectedIcon: Icons.event_rounded, label: S.tabAppointments),
  NavSlot(
      branch: 2,
      icon: Icons.description_outlined,
      selectedIcon: Icons.description_rounded,
      label: S.tabRecords),
  NavSlot(branch: 0, icon: Icons.home_outlined, selectedIcon: Icons.home_rounded, label: S.tabHome),
  NavSlot(
      branch: 3,
      icon: Icons.notifications_none_rounded,
      selectedIcon: Icons.notifications_rounded,
      label: S.tabNotifications),
  NavSlot(branch: 4, icon: Icons.person_outline_rounded, selectedIcon: Icons.person_rounded, label: S.tabProfile),
];