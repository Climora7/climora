import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';

/// All Supabase Auth calls live here (screens never touch the client directly).
class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;
  static bool _googleReady = false;

  GoTrueClient get _auth => _client.auth;

  Session? get session => _auth.currentSession;

  Future<AuthResponse> signIn({required String email, required String password}) =>
      _auth.signInWithPassword(email: email.trim(), password: password);

  /// Creates the account. If "Confirm email" is ON in Supabase (recommended),
  /// no session is returned and a 6-digit code is emailed.
  Future<AuthResponse> signUp({
    required String name,
    required String phone,
    required String email,
    required String password,
    String? whatsapp,
  }) =>
      _auth.signUp(
        email: email.trim(),
        password: password,
        data: {'full_name': name.trim(), 'phone': phone, if (whatsapp != null) 'whatsapp': whatsapp},
      );

  /// true if this (normalized) phone already belongs to an account. Callable before sign-in.
  Future<bool> phoneRegistered(String phone) async {
    final r = await _client.rpc('is_phone_registered', params: {'p_phone': phone});
    return r == true;
  }

  /// Checks the password without touching the app session (no auth events, no router rebuild).
  Future<bool> verifyPassword(String password) async {
    final email = _auth.currentUser?.email;
    if (email == null) return false;
    final tmp = SupabaseClient(
      Env.supabaseUrl,
      Env.supabaseAnonKey,
      authOptions: const AuthClientOptions(autoRefreshToken: false, authFlowType: AuthFlowType.implicit),
    );
    try {
      await tmp.auth.signInWithPassword(email: email, password: password);
      return true;
    } on AuthException {
      return false;
    } finally {
      try {
        await tmp.dispose();
      } catch (_) {}
    }
  }

  Future<AuthResponse> verifySignupCode({required String email, required String code}) =>
      _auth.verifyOTP(email: email.trim(), token: code, type: OtpType.signup);

  Future<void> resendSignupCode(String email) =>
      _auth.resend(type: OtpType.signup, email: email.trim());

  Future<void> sendRecoveryCode(String email) =>
      _auth.resetPasswordForEmail(email.trim());

  Future<AuthResponse> verifyRecoveryCode({required String email, required String code}) =>
      _auth.verifyOTP(email: email.trim(), token: code, type: OtpType.recovery);

  Future<UserResponse> updatePassword(String password) =>
      _auth.updateUser(UserAttributes(password: password));

  Future<void> signOut() => _auth.signOut();

  /// Native Google sign-in -> Supabase session. Returns null if the user cancelled.
  Future<AuthResponse?> signInWithGoogle() async {
    final google = GoogleSignIn.instance;
    if (!_googleReady) {
      await google.initialize(
        clientId: Env.googleIosClientId.isEmpty ? null : Env.googleIosClientId,
        serverClientId: Env.googleWebClientId,
      );
      _googleReady = true;
    }
    try {
      // Forget the cached Google account so the account chooser is always shown.
      try {
        await google.signOut();
      } catch (_) {}
      final account = await google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const AuthException('Google did not return an ID token');
      }
      return await _auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  User? get currentUser => _auth.currentUser;

  Future<Map<String, dynamic>?> myProfile() async {
    final uid = _auth.currentUser?.id;
    if (uid == null) return null;
    return _client
        .from('profiles')
        .select('id,full_name,phone,whatsapp,email,status')
        .eq('id', uid)
        .maybeSingle();
  }

  /// Creates (or updates) the pending patient record so the account can book at once.
  Future<void> ensureMyPatient({String? name, String? phone, String? whatsapp}) => _client
      .rpc('ensure_my_patient', params: {'p_name': name, 'p_phone': phone, 'p_whatsapp': whatsapp});

  /// The patient record of this account (null until ensureMyPatient ran).
  Future<Map<String, dynamic>?> myPatient() async {
    final uid = _auth.currentUser?.id;
    if (uid == null) return null;
    return _client
        .from('patients')
        .select('id,file_number,full_name,phone,whatsapp')
        .eq('user_id', uid)
        .limit(1)
        .maybeSingle();
  }

  /// true if the hospital attached a real file number to this account.
  Future<bool> isLinkedToPatientFile() async {
    final p = await myPatient();
    return ((p?['file_number'] ?? '') as String).isNotEmpty;
  }
}
