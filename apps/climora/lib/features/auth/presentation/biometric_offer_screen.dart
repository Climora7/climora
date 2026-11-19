import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/brand_mark.dart';
import '../../../core/widgets/error_banner.dart';
import '../../../l10n/strings.dart';
import '../data/biometric_service.dart';

class BiometricOfferScreen extends ConsumerStatefulWidget {
  const BiometricOfferScreen({super.key});

  @override
  ConsumerState<BiometricOfferScreen> createState() => _BiometricOfferScreenState();
}

class _BiometricOfferScreenState extends ConsumerState<BiometricOfferScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _enable() async {
    final bio = ref.read(biometricServiceProvider);
    setState(() {
      _busy = true;
      _error = null;
    });
    final status = await bio.authenticateDetailed(S.bioReason);
    if (!mounted) return;
    if (status == BioStatus.ok) {
      await bio.setEnabled(true);
      await bio.markAsked();
      if (mounted) context.go('/home');
    } else {
      setState(() {
        _busy = false;
        _error = bioMessage(status) ?? S.bioFailed;
      });
    }
  }

  Future<void> _skip() async {
    await ref.read(biometricServiceProvider).markAsked();
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: Column(
                children: [
                  const Align(alignment: AlignmentDirectional.centerEnd, child: BrandLockup()),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 24),
                          const _FingerprintHero(),
                          const SizedBox(height: 32),
                          const Text(S.bioTitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: CColors.navy)),
                          const SizedBox(height: 12),
                          const Text(S.bioBody,
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 15, height: 1.65, color: CColors.muted)),
                          const SizedBox(height: 24),
                          const _Point(S.bioPoint1),
                          const SizedBox(height: 12),
                          const _Point(S.bioPoint2),
                          const SizedBox(height: 12),
                          const _Point(S.bioPoint3),
                          ErrorBanner(_error),
                        ],
                      ),
                    ),
                  ),
                  AppButton(label: S.bioEnable, loading: _busy, onPressed: _enable),
                  const SizedBox(height: 8),
                  AppButton(label: S.notNow, style: AppButtonStyle.text, onPressed: _skip),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FingerprintHero extends StatelessWidget {
  const _FingerprintHero();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(decoration: const BoxDecoration(color: CColors.mint, shape: BoxShape.circle)),
          Container(
            margin: const EdgeInsets.all(26),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Color(0x1A0A3A63), blurRadius: 24, offset: Offset(0, 8))],
            ),
          ),
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(color: CColors.navy, borderRadius: BorderRadius.circular(30)),
            child: const Icon(Icons.fingerprint_rounded, size: 58, color: CColors.tealLight),
          ),
        ],
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(color: CColors.tealDark, shape: BoxShape.circle),
          child: const Icon(Icons.check_rounded, size: 16, color: Colors.white),
        ),
        const SizedBox(width: 10),
        Flexible(child: Text(text, style: const TextStyle(fontSize: 14, color: CColors.text))),
      ],
    );
  }
}
