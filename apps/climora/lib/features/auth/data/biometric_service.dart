import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../l10n/strings.dart';

enum BioStatus { ok, cancelled, notAvailable, notEnrolled, lockedOut, setupError, error }

String? bioMessage(BioStatus s) => switch (s) {
      BioStatus.ok || BioStatus.cancelled => null,
      BioStatus.notAvailable => S.bioNotAvailable,
      BioStatus.notEnrolled => S.bioNotEnrolled,
      BioStatus.lockedOut => S.bioLockedOut,
      BioStatus.setupError => S.bioSetupError,
      BioStatus.error => S.bioFailed,
    };

/// Biometric prompt + the on/off flag. Credentials live in CredentialStore.
class BiometricService {
  BiometricService(this._prefs);

  final SharedPreferences _prefs;
  final _auth = LocalAuthentication();

  static const _kEnabled = 'biometric_enabled';
  static const _kAsked = 'biometric_asked';

  bool get enabled => _prefs.getBool(_kEnabled) ?? false;
  bool get alreadyAsked => _prefs.getBool(_kAsked) ?? false;

  Future<void> setEnabled(bool v) => _prefs.setBool(_kEnabled, v);
  Future<void> markAsked() => _prefs.setBool(_kAsked, true);

  /// New account on this device: forget the previous user's biometric choice.
  Future<void> resetAll() async {
    await _prefs.remove(_kEnabled);
    await _prefs.remove(_kAsked);
  }

  Future<bool> get isAvailable async {
    try {
      if (!await _auth.isDeviceSupported()) return false;
      final types = await _auth.getAvailableBiometrics();
      return types.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticate(String reason) async =>
      (await authenticateDetailed(reason)) == BioStatus.ok;

  Future<BioStatus> authenticateDetailed(String reason) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(stickyAuth: true),
      );
      return ok ? BioStatus.ok : BioStatus.cancelled;
    } on PlatformException catch (e) {
      final code = e.code.toLowerCase();
      if (code.contains('fragment') || code == 'no_activity') return BioStatus.setupError;
      if (code.contains('notenrolled')) return BioStatus.notEnrolled;
      if (code.contains('lockedout')) return BioStatus.lockedOut;
      if (code.contains('notavailable') || code.contains('passcodenotset')) {
        return BioStatus.notAvailable;
      }
      return BioStatus.error;
    } catch (_) {
      return BioStatus.error;
    }
  }
}
