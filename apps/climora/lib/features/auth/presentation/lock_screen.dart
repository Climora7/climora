import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/backdrop/climora_backdrop.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/brand_mark.dart';
import '../../../l10n/strings.dart';
import '../data/biometric_service.dart';

/// Shown on cold start / after backgrounding when biometric lock is enabled.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  Future<void> _unlock() async {
    if (_busy) return;
    setState(() => _busy = true);
    final status = await ref.read(biometricServiceProvider).authenticateDetailed(S.bioReason);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = bioMessage(status);
    });
    if (status == BioStatus.ok) ref.read(lockProvider.notifier).unlock();
  }

  Future<void> _otherAccount() async {
    await ref.read(authRepositoryProvider).signOut();
    await ref.read(biometricServiceProvider).setEnabled(false);
    ref.read(lockProvider.notifier).unlock();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const ClimoraBackdrop(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const BrandIcon(size: 96),
                      const SizedBox(height: 28),
                      const Text(S.lockedTitle,
                          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: Colors.white)),
                      const SizedBox(height: 10),
                      const Text(S.lockedBody,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 15, height: 1.6, color: Color(0xFFBDEFF4))),
                      if (_error != null) ...[
                        const SizedBox(height: 14),
                        Text(_error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 13.5, height: 1.5, color: Color(0xFFFFB4B4))),
                      ],
                      const SizedBox(height: 28),
                      AppButton(
                        label: S.unlock,
                        loading: _busy,
                        icon: const Icon(Icons.fingerprint_rounded),
                        onPressed: _unlock,
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _otherAccount,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          minimumSize: const Size(48, 48),
                        ),
                        child: const Text(S.useOtherAccount),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
