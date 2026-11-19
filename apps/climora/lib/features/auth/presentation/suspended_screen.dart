import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/backdrop/climora_backdrop.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/app_button.dart';
import '../../../l10n/strings.dart';

class SuspendedScreen extends ConsumerWidget {
  const SuspendedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const ClimoraBackdrop(intensity: 0.6),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: const Icon(Icons.block_rounded, size: 46, color: Colors.white),
                      ),
                      const SizedBox(height: 28),
                      const Text(S.suspendedTitle,
                          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: Colors.white)),
                      const SizedBox(height: 12),
                      const Text(S.suspendedBody,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 15, height: 1.7, color: Color(0xFFBDEFF4))),
                      const SizedBox(height: 32),
                      AppButton(
                        label: S.backToLogin,
                        style: AppButtonStyle.secondary,
                        onPressed: () {
                          ref.read(suspendedProvider.notifier).state = false;
                          context.go('/login');
                        },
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
