import 'package:flutter/material.dart';

import '../../../core/backdrop/climora_backdrop.dart';
import '../../../core/theme/colors.dart';
import '../../../core/util/responsive.dart';
import '../../../core/widgets/brand_mark.dart';
import '../../../l10n/strings.dart';

/// Shared frame for all auth screens.
/// - Phones: single column, header (back + brand), scrollable, footer pinned to the bottom.
/// - Tablets / desktop / web: split layout with an animated brand panel.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.children,
    this.footer,
    this.onBack,
    this.showBack = true,
  });

  final List<Widget> children;
  final Widget? footer;
  final VoidCallback? onBack;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final wide = context.isWide;
    final form = _FormColumn(
      children: children,
      footer: footer,
      onBack: onBack,
      showBack: showBack,
      showBrand: !wide,
    );

    return Scaffold(
      body: SafeArea(
        child: wide
            ? Row(
                children: [
                  Expanded(child: form),
                  const SizedBox(width: 460, child: _BrandPanel()),
                ],
              )
            : form,
      ),
    );
  }
}

class _FormColumn extends StatelessWidget {
  const _FormColumn({
    required this.children,
    required this.footer,
    required this.onBack,
    required this.showBack,
    required this.showBrand,
  });

  final List<Widget> children;
  final Widget? footer;
  final VoidCallback? onBack;
  final bool showBack;
  final bool showBrand;

  @override
  Widget build(BuildContext context) {
    final pad = context.isCompact ? 24.0 : 40.0;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(pad, 12, pad, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 52,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (showBack)
                            _BackButton(onBack: onBack)
                          else
                            const SizedBox(width: 44),
                          if (showBrand) const BrandLockup() else const SizedBox.shrink(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...children,
                    if (footer != null) ...[
                      const Spacer(),
                      const SizedBox(height: 20),
                      footer!,
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({this.onBack});
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: S.back,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFFD3E1EA)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onBack ?? () => Navigator.of(context).maybePop(),
          child: const SizedBox(
            width: 44,
            height: 44,
            // arrow_back mirrors automatically in RTL (points right).
            child: Icon(Icons.arrow_back_rounded, color: CColors.navy, size: 22),
          ),
        ),
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadiusDirectional.horizontal(start: Radius.circular(36)).resolve(
        Directionality.of(context),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ClimoraBackdrop(),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const BrandIcon(size: 132),
                  const SizedBox(height: 28),
                  const Text(
                    S.appName,
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                        fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: 3, color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    S.tagline,
                    textDirection: TextDirection.ltr,
                    style: TextStyle(fontSize: 14, color: Color(0xFFBDEFF4), letterSpacing: 1),
                  ),
                  const SizedBox(height: 26),
                  Text(
                    S.welcomeBody,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, height: 1.7, color: CColors.mint),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Section heading used by all auth screens.
class AuthHeading extends StatelessWidget {
  const AuthHeading({super.key, required this.title, this.subtitle, this.center = false});
  final String title;
  final String? subtitle;
  final bool center;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: center ? TextAlign.center : TextAlign.start,
            style: const TextStyle(
                fontSize: 27, height: 1.3, fontWeight: FontWeight.w700, color: CColors.navy),
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(
            subtitle!,
            textAlign: center ? TextAlign.center : TextAlign.start,
            style: const TextStyle(fontSize: 15, height: 1.6, color: CColors.muted),
          ),
        ],
      ],
    );
  }
}

class OrDivider extends StatelessWidget {
  const OrDivider(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: CColors.divider)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(label, style: const TextStyle(fontSize: 13, color: CColors.muted)),
        ),
        const Expanded(child: Divider(color: CColors.divider)),
      ],
    );
  }
}

/// Icon badge on top of OTP / forgot screens.
class HeroBadge extends StatelessWidget {
  const HeroBadge({super.key, required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(color: CColors.mint, borderRadius: BorderRadius.circular(26)),
      child: Icon(icon, size: 42, color: CColors.tealDark),
    );
  }
}
