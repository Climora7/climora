import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';

/// Single place that decides where to go after ANY successful sign-in/sign-up:
///  1. suspended account  -> sign out + /suspended
///  2. profile incomplete (first Google sign-in: no phone) -> /complete-profile
///  3. otherwise make sure the patient record exists, then
///     offer biometrics once (if the device supports it) or go home.
Future<void> goAfterAuth(BuildContext context, WidgetRef ref) async {
  final repo = ref.read(authRepositoryProvider);
  final creds = ref.read(credentialStoreProvider);
  final bio = ref.read(biometricServiceProvider);

  await ref.read(softLogoutProvider.notifier).set(false);
  ref.read(lockProvider.notifier).unlock();

  Map<String, dynamic>? profile;
  try {
    profile = await repo.myProfile();
  } catch (_) {}

  if (profile?['status'] == 'suspended') {
    await repo.signOut();
    ref.read(suspendedProvider.notifier).state = true;
    return;
  }

  final user = repo.currentUser;
  final name = (profile?['full_name'] ?? user?.userMetadata?['full_name'] ?? user?.userMetadata?['name'] ?? '') as String;
  final email = (user?.email ?? profile?['email'] ?? '') as String;

  // A different account than the one remembered on this device: forget the
  // previous user's biometric choice and stored password.
  final previous = (creds.lastEmail ?? '').toLowerCase();
  if (previous.isNotEmpty && email.isNotEmpty && previous != email.toLowerCase()) {
    await bio.resetAll();
  }
  if (email.isNotEmpty) await creds.remember(email: email, name: name);

  final phone = (profile?['phone'] ?? '') as String;
  if (phone.isEmpty) {
    if (context.mounted) context.go('/complete-profile');
    return;
  }

  try {
    await repo.ensureMyPatient();
  } catch (_) {/* retried next launch; never blocks login */}

  final offer = !bio.alreadyAsked && !bio.enabled && await bio.isAvailable;
  if (!context.mounted) return;
  context.go(offer ? '/biometric-offer' : '/home');
}
