import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/env.dart';
import '../../../core/providers.dart';
import '../../../core/theme/colors.dart';
import '../../../core/util/error_mapper.dart';
import '../../../core/util/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/error_banner.dart';
import '../../../core/widgets/google_button.dart';
import '../../../l10n/strings.dart';
import 'auth_scaffold.dart';
import 'post_auth.dart';
import 'verify_screen.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _whatsapp = TextEditingController();
  bool _sameWhatsapp = true;
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _accepted = false;
  bool _busy = false;
  bool _googleBusy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _whatsapp.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final valid = _form.currentState?.validate() ?? false;
    if (!valid) return;
    if (!_accepted) {
      setState(() => _error = S.mustAccept);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final email = _email.text.trim();
      final repo = ref.read(authRepositoryProvider);
      final phone = normalizeEgyptPhone(_phone.text)!;
      final wa = _sameWhatsapp ? phone : normalizeEgyptPhone(_whatsapp.text)!;
      if (await repo.phoneRegistered(phone)) {
        if (mounted) setState(() => _error = S.errAccountExists);
        return;
      }
      final res = await repo.signUp(
        name: _name.text,
        phone: phone,
        email: email,
        password: _password.text,
        whatsapp: wa,
      );
      if (!mounted) return;
      if (res.session != null) {
        // "Confirm email" is OFF: already signed in.
        ref.read(pendingCredsProvider.notifier).state = (email: email, password: _password.text);
        await goAfterAuth(context, ref);
      } else {
        context.push('/verify', extra: VerifyArgs(email: email, purpose: VerifyPurpose.signup));
      }
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _google() async {
    if (!Env.googleConfigured) {
      setState(() => _error = S.errGoogleNotConfigured);
      return;
    }
    setState(() {
      _googleBusy = true;
      _error = null;
    });
    try {
      final res = await ref.read(authRepositoryProvider).signInWithGoogle();
      if (res != null && mounted) await goAfterAuth(context, ref);
    } catch (_) {
      if (mounted) setState(() => _error = S.errGoogle);
    } finally {
      if (mounted) setState(() => _googleBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      onBack: () => context.go('/welcome'),
      children: [
        const AuthHeading(title: S.registerTitle, subtitle: S.registerSubtitle),
        const SizedBox(height: 18),
        if (!kIsWeb) ...[
          GoogleButton(label: S.registerGoogle, onPressed: _google, loading: _googleBusy),
          const SizedBox(height: 16),
          const OrDivider(S.orRegisterEmail),
          const SizedBox(height: 16),
        ],
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              children: [
                AppTextField(
                  label: S.fullName,
                  hint: S.fullNameHint,
                  controller: _name,
                  icon: Icons.person_outline_rounded,
                  keyboardType: TextInputType.name,
                  autofillHints: const [AutofillHints.name],
                  validator: Validators.fullName,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: S.phone,
                  hint: S.phoneHint,
                  controller: _phone,
                  icon: Icons.phone_iphone_rounded,
                  ltr: true,
                  keyboardType: TextInputType.phone,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  validator: Validators.phone,
                ),
                const SizedBox(height: 6),
                WhatsappField(
                  controller: _whatsapp,
                  same: _sameWhatsapp,
                  onSameChanged: (v) => setState(() => _sameWhatsapp = v),
                ),
                const SizedBox(height: 14),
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
                const SizedBox(height: 14),
                AppTextField(
                  label: S.password,
                  hint: S.passwordHint8,
                  controller: _password,
                  icon: Icons.lock_outline_rounded,
                  ltr: true,
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  validator: Validators.password,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 10),
                PasswordStrengthMeter(password: _password.text),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        _TermsRow(
          value: _accepted,
          onChanged: (v) => setState(() {
            _accepted = v;
            if (v && _error == S.mustAccept) _error = null;
          }),
        ),
        ErrorBanner(_error),
      ],
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(label: S.createAccountBtn, loading: _busy, onPressed: _submit),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(S.haveAccountQ, style: TextStyle(fontSize: 14, color: CColors.muted)),
              TextButton(
                onPressed: () => context.go('/login'),
                style: TextButton.styleFrom(foregroundColor: CColors.tealDark, minimumSize: const Size(48, 44)),
                child: const Text(S.login, style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TermsRow extends StatelessWidget {
  const _TermsRow({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    const link = TextStyle(color: CColors.tealDark, fontWeight: FontWeight.w600);
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => onChanged(!value),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: Checkbox(
              value: value,
              onChanged: (v) => onChanged(v ?? false),
              activeColor: CColors.tealDark,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: const TextStyle(fontSize: 13, height: 1.6, color: CColors.muted),
                children: [
                  const TextSpan(text: S.acceptPrefix),
                  TextSpan(text: S.terms, style: link, recognizer: TapGestureRecognizer()..onTap = () {}),
                  const TextSpan(text: S.and),
                  TextSpan(text: S.privacy, style: link, recognizer: TapGestureRecognizer()..onTap = () {}),
                  const TextSpan(text: S.acceptSuffix),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({super.key, required this.password});
  final String password;

  @override
  Widget build(BuildContext context) {
    final score = passwordStrength(password);
    final color = score <= 1
        ? CColors.danger
        : score == 2
            ? const Color(0xFFD98E04)
            : CColors.teal;
    return Semantics(
      label: score == 0 ? null : S.strength[score],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(4, (i) {
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 4,
                  margin: EdgeInsetsDirectional.only(end: i == 3 ? 0 : 6),
                  decoration: BoxDecoration(
                    color: i < score ? color : CColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
          if (score > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(S.strength[score], style: TextStyle(fontSize: 12, color: color)),
            ),
        ],
      ),
    );
  }
}


/// "Same as phone" checkbox + an optional separate WhatsApp number field.
class WhatsappField extends StatelessWidget {
  const WhatsappField({super.key, required this.controller, required this.same, required this.onSameChanged});
  final TextEditingController controller;
  final bool same;
  final ValueChanged<bool> onSameChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => onSameChanged(!same),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: same,
                    onChanged: (v) => onSameChanged(v ?? false),
                    activeColor: CColors.tealDark,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(S.whatsappSame, style: TextStyle(fontSize: 13.5, color: CColors.text)),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: same
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: AppTextField(
                    label: S.whatsapp,
                    hint: S.phoneHint,
                    controller: controller,
                    icon: Icons.chat_outlined,
                    ltr: true,
                    keyboardType: TextInputType.phone,
                    validator: Validators.whatsapp,
                  ),
                ),
        ),
      ],
    );
  }
}
