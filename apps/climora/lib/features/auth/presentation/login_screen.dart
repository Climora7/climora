import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException, AuthRetryableFetchException;

import '../../../core/backdrop/climora_backdrop.dart';
import '../../../core/providers.dart';
import '../../../core/theme/colors.dart';
import '../../../core/util/error_mapper.dart';
import '../../../core/util/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/error_banner.dart';
import '../../../l10n/strings.dart';
import '../data/biometric_service.dart';
import 'auth_scaffold.dart';
import 'post_auth.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _otherAccount = false;
  bool _canBio = false;
  String? _error;

  bool get _returning => !_otherAccount && ref.read(credentialStoreProvider).hasReturningUser;

  @override
  void initState() {
    super.initState();
    _prepareBiometric();
  }

  Future<void> _prepareBiometric() async {
    final bio = ref.read(biometricServiceProvider);
    final creds = ref.read(credentialStoreProvider);
    final hasSession = ref.read(supabaseProvider).auth.currentSession != null;
    final available = bio.enabled && creds.hasReturningUser && hasSession && await bio.isAvailable;
    if (!mounted) return;
    setState(() => _canBio = available);
    // Prompt right away when the app is opened on the login screen.
    if (available && _returning) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _biometricLogin();
      });
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn(String email, String password) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).signIn(email: email, password: password);
      ref.read(pendingCredsProvider.notifier).state = (email: email.trim(), password: password);
      if (mounted) await goAfterAuth(context, ref);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    if (_busy || !(_form.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final email = _returning ? ref.read(credentialStoreProvider).lastEmail! : _email.text;
    await _signIn(email, _password.text);
  }

  /// Fingerprint => resume the session kept on this device. No password is stored anywhere.
  Future<void> _biometricLogin() async {
    if (_busy) return;
    final bio = ref.read(biometricServiceProvider);
    final status = await bio.authenticateDetailed(S.bioReason);
    if (!mounted) return;
    if (status != BioStatus.ok) {
      final msg = bioMessage(status);
      if (msg != null) setState(() => _error = msg);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final auth = ref.read(supabaseProvider).auth;
      if (auth.currentSession == null) throw const AuthException('no session');
      await auth.refreshSession(); // proves the kept session is still valid
      if (mounted) await goAfterAuth(context, ref);
    } on AuthRetryableFetchException {
      if (mounted) setState(() => _error = S.errNetwork);
    } catch (_) {
      // Session expired or was revoked: one normal password login, then the fingerprint works again.
      try {
        await ref.read(authRepositoryProvider).signOut();
      } catch (_) {}
      if (mounted) {
        setState(() {
          _canBio = false;
          _error = S.bioSessionExpired;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _switchAccount() async {
    try {
      await ref.read(authRepositoryProvider).signOut(); // end the session kept for the fingerprint
    } catch (_) {}
    await ref.read(softLogoutProvider.notifier).set(false);
    await ref.read(credentialStoreProvider).forgetAll();
    await ref.read(biometricServiceProvider).resetAll();
    if (!mounted) return;
    setState(() {
      _otherAccount = true;
      _canBio = false;
      _error = null;
      _password.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_returning) return _buildReturning(context);
    return _buildStandard(context);
  }

  // ---------------------------------------------------------------- standard
  Widget _buildStandard(BuildContext context) {
    return AuthScaffold(
      onBack: () => context.go('/welcome'),
      children: [
        const AuthHeading(title: S.loginTitle, subtitle: S.loginSubtitle),
        const SizedBox(height: 22),
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              children: [
                AppTextField(
                  label: S.email,
                  hint: 'name@example.com',
                  controller: _email,
                  icon: Icons.mail_outline_rounded,
                  ltr: true,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  validator: Validators.email,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: S.password,
                  hint: '••••••••',
                  controller: _password,
                  icon: Icons.lock_outline_rounded,
                  ltr: true,
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  validator: Validators.loginPassword,
                  onSubmitted: (_) => _submit(),
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () => context.push('/forgot'),
            style: TextButton.styleFrom(
                foregroundColor: CColors.tealDark, padding: const EdgeInsets.symmetric(vertical: 10)),
            child: const Text(S.forgotPassword, style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ),
        ErrorBanner(_error),
      ],
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(label: S.login, loading: _busy, onPressed: _submit),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(S.noAccount, style: TextStyle(fontSize: 14, color: CColors.muted)),
              TextButton(
                onPressed: () => context.go('/register'),
                style: TextButton.styleFrom(
                    foregroundColor: CColors.tealDark, minimumSize: const Size(48, 44)),
                child: const Text(S.registerNow, style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------- returning
  Widget _buildReturning(BuildContext context) {
    final creds = ref.read(credentialStoreProvider);
    final name = (creds.lastName ?? '').trim();
    final email = creds.lastEmail ?? '';
    final initial = (name.isNotEmpty ? name : email).characters.first.toUpperCase();
    final first = name.isEmpty ? '' : name.split(RegExp(r'\s+')).first;
    final mq = MediaQuery.of(context);
    final keyboardOpen = mq.viewInsets.bottom > 0;
    final short = mq.size.height < 700;

    final hero = keyboardOpen
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Avatar(initial: initial, size: 44),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(first.isEmpty ? email : '${S.welcomeBack} $first',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ],
            ),
          )
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Avatar(initial: initial, size: short ? 76 : 104),
                SizedBox(height: short ? 10 : 18),
                const Text(S.welcomeBack,
                    style: TextStyle(fontSize: 14, color: Color(0xFFBDEFF4), letterSpacing: .3)),
                const SizedBox(height: 4),
                Text(first.isEmpty ? email : first,
                    textDirection: first.isEmpty ? TextDirection.ltr : null,
                    style: TextStyle(
                        fontSize: short ? 24 : 28, fontWeight: FontWeight.w700, color: Colors.white)),
                if (first.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(email,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF9FD8E6))),
                ],
              ],
            ),
          );

    final sheet = Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.97),
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 40, offset: Offset(0, -10))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_canBio) ...[
            _BioButton(onTap: _busy ? null : _biometricLogin, busy: _busy),
            const SizedBox(height: 6),
            const Text(S.bioLoginHint,
                textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: CColors.muted)),
            const SizedBox(height: 12),
            const OrDivider(S.orPassword),
            const SizedBox(height: 12),
          ],
          Form(
            key: _form,
            child: AppTextField(
              label: S.password,
              hint: '••••••••',
              controller: _password,
              icon: Icons.lock_outline_rounded,
              ltr: true,
              obscure: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              validator: Validators.loginPassword,
              onSubmitted: (_) => _submit(),
            ),
          ),
          ErrorBanner(_error),
          const SizedBox(height: 12),
          AppButton(label: S.login, loading: _busy, onPressed: _submit),
          const SizedBox(height: 4),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton(
                onPressed: () => context.push('/forgot'),
                style: TextButton.styleFrom(foregroundColor: CColors.tealDark, minimumSize: const Size(48, 44)),
                child: const Text(S.forgotPassword, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              ),
              TextButton(
                onPressed: _switchAccount,
                style: TextButton.styleFrom(foregroundColor: CColors.muted, minimumSize: const Size(48, 44)),
                child: const Text('${S.notYou} ${S.useOtherAccount2}', style: TextStyle(fontSize: 13)),
              ),
            ],
          ),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(S.noAccount, style: TextStyle(fontSize: 13.5, color: CColors.muted)),
              TextButton(
                onPressed: () => context.go('/register'),
                style: TextButton.styleFrom(foregroundColor: CColors.tealDark, minimumSize: const Size(48, 44)),
                child: const Text(S.registerNow, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
              ),
            ],
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: CColors.navy,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const ClimoraBackdrop(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: CustomScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Column(
                        children: [
                          Expanded(child: Center(child: hero)),
                          sheet,
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initial, this.size = 104});
  final String initial;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.05),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: CColors.tealLight.withValues(alpha: 0.55), width: 1.6),
      ),
      child: Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [CColors.teal, CColors.tealDark],
          ),
        ),
        alignment: Alignment.center,
        child: Text(initial,
            style: TextStyle(fontSize: size * 0.38, fontWeight: FontWeight.w700, color: Colors.white)),
      ),
    );
  }
}

class _BioButton extends StatelessWidget {
  const _BioButton({required this.onTap, required this.busy});
  final VoidCallback? onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        button: true,
        label: S.loginBiometric,
        child: InkResponse(
          onTap: onTap,
          radius: 56,
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: CColors.mint,
              border: Border.all(color: CColors.teal.withValues(alpha: 0.5), width: 1.6),
            ),
            child: busy
                ? const Padding(
                    padding: EdgeInsets.all(26),
                    child: CircularProgressIndicator(strokeWidth: 2.6, color: CColors.tealDark),
                  )
                : const Icon(Icons.fingerprint_rounded, size: 50, color: CColors.tealDark),
          ),
        ),
      ),
    );
  }
}
