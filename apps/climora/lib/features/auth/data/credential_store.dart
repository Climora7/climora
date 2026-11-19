import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the last account (for the "welcome back" screen) and, ONLY when the
/// user enabled biometrics, the password in the OS keystore (encrypted) so that
/// a fingerprint can sign in after logout.
class CredentialStore {
  CredentialStore(this._prefs);

  final SharedPreferences _prefs;
  final _secure = const FlutterSecureStorage(
    // Default Android cipher (more reliable than EncryptedSharedPreferences on MIUI/Samsung);
    // resetOnError wipes a corrupted keystore entry instead of failing forever.
    aOptions: AndroidOptions(resetOnError: true),
  );

  static const _kEmail = 'last_email';
  static const _kName = 'last_name';
  static const _kPw = 'bio_password';
  static const _kSoft = 'soft_logout';

  /// "Logged out" while biometrics are on: the session is kept on the device and only a
  /// fingerprint (or the password) brings the user back in. No password is ever stored.
  bool get softLoggedOut => _prefs.getBool(_kSoft) ?? false;
  Future<void> setSoftLoggedOut(bool v) => v ? _prefs.setBool(_kSoft, true) : _prefs.remove(_kSoft);

  String? get lastEmail => _prefs.getString(_kEmail);
  String? get lastName => _prefs.getString(_kName);
  bool get hasReturningUser => (lastEmail ?? '').isNotEmpty;

  Future<void> remember({required String email, String? name}) async {
    await _prefs.setString(_kEmail, email.trim());
    if ((name ?? '').trim().isNotEmpty) await _prefs.setString(_kName, name!.trim());
  }

  /// Writes then reads back. Returns false if the device keystore did not keep it.
  Future<bool> savePassword(String password) async {
    try {
      await _secure.write(key: _kPw, value: password);
      return (await _secure.read(key: _kPw)) == password;
    } catch (e) {
      debugPrint('CredentialStore.savePassword failed: $e');
      return false;
    }
  }

  Future<String?> readPassword() async {
    try {
      return await _secure.read(key: _kPw);
    } catch (e) {
      debugPrint('CredentialStore.readPassword failed: $e');
      return null;
    }
  }

  Future<bool> hasPassword() async => (await readPassword() ?? '').isNotEmpty;

  Future<void> clearPassword() async {
    try {
      await _secure.delete(key: _kPw);
    } catch (_) {}
  }

  /// "Use another account": forget everything about this device's last user.
  Future<void> forgetAll() async {
    await clearPassword();
    await _prefs.remove(_kSoft);
    await _prefs.remove(_kEmail);
    await _prefs.remove(_kName);
  }
}
