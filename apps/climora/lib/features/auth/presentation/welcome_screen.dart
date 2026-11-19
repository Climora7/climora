import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/backdrop/climora_backdrop.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/brand_mark.dart';
import '../../../l10n/strings.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final short = size.height < 700;

    return Scaffold(
      backgroundColor: CColors.navy,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const ClimoraBackdrop(),
          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _Entrance(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: short ? 0 : 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _LogoHalo(size: short ? 96 : 132),
                            SizedBox(height: short ? 20 : 34),
                            const Text(
                              S.appName,
                              textDirection: TextDirection.ltr,
                              style: TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 3,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              S.tagline,
                              textDirection: TextDirection.ltr,
                              style: TextStyle(
                                fontSize: 13,
                                letterSpacing: 1,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFFBDEFF4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    ),
                  ),
                ),
                const _ActionSheet(),
              ],
            ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionSheet extends StatelessWidget {
  const _ActionSheet();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 18),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.97),
            borderRadius: BorderRadius.circular(32),
            boxShadow: const [
              BoxShadow(color: Color(0x40000000), blurRadius: 40, offset: Offset(0, -10)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: const Text(
                  S.welcomeTitle,
                  style: TextStyle(
                      fontSize: 24, height: 1.3, fontWeight: FontWeight.w700, color: CColors.navy),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                S.welcomeBody,
                style: TextStyle(fontSize: 14.5, height: 1.6, color: CColors.muted),
              ),
              const SizedBox(height: 16),
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Chip(S.chipBooking),
                  _Chip(S.chipRx),
                  _Chip(S.chipPrivacy),
                ],
              ),
              const SizedBox(height: 20),
              AppButton(label: S.getStarted, onPressed: () => context.go('/register')),
              const SizedBox(height: 6),
              AppButton(
                label: S.haveAccount,
                style: AppButtonStyle.text,
                height: 50,
                onPressed: () => context.go('/login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(color: CColors.mint, borderRadius: BorderRadius.circular(999)),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: CColors.tealDark),
      ),
    );
  }
}

/// Logo with two softly rotated outline frames around it.
class _LogoHalo extends StatelessWidget {
  const _LogoHalo({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    Widget frame(double inset, double angle, double alpha, double radius) => Positioned.fill(
          child: Transform.scale(
            scale: 1 + inset / size * 2,
            child: Transform.rotate(
              angle: angle,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  border: Border.all(color: CColors.tealLight.withValues(alpha: alpha), width: 1.4),
                ),
              ),
            ),
          ),
        );

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          frame(14, 0.14, 0.35, size * 0.3),
          frame(26, -0.14, 0.18, size * 0.38),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(size * 0.26),
              boxShadow: const [
                BoxShadow(color: Color(0x61000000), blurRadius: 48, offset: Offset(0, 24)),
              ],
            ),
            child: BrandIcon(size: size),
          ),
        ],
      ),
    );
  }
}

/// Fade + rise on first show.
class _Entrance extends StatelessWidget {
  const _Entrance({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (_, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, (1 - v) * 24), child: c),
      ),
      child: child,
    );
  }
}
