import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/theme/colors.dart';
import '../../../core/util/error_mapper.dart';
import '../../../core/util/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/error_banner.dart';
import '../../../l10n/strings.dart';
import 'auth_scaffold.dart';
import 'verify_screen.dart';

class ForgotScreen extends ConsumerStatefulWidget {
  const ForgotScreen({super.key});

  @override
  ConsumerState<ForgotScreen> createState() => _ForgotScreenState();
}

class _ForgotScreenState extends ConsumerState<ForgotScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy || !(_form.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final email = _email.text.trim();
      await ref.read(authRepositoryProvider).sendRecoveryCode(email);
      if (mounted) {
        context.push('/verify', extra: VerifyArgs(email: email, purpose: VerifyPurpose.recovery));
      }
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      onBack: () => context.canPop() ? context.pop() : context.go('/login'),
      children: [
        const SizedBox(height: 16),
        const Center(child: HeroBadge(icon: Icons.lock_reset_rounded)),
        const SizedBox(height: 22),
        const AuthHeading(title: S.forgotTitle, subtitle: S.forgotBody, center: true),
        const SizedBox(height: 28),
        Form(
          key: _form,
          child: AppTextField(
            label: S.email,
            hint: 'name@example.com',
            controller: _email,
            icon: Icons.mail_outline_rounded,
            ltr: true,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            validator: Validators.email,
            onSubmitted: (_) => _send(),
          ),
        ),
        ErrorBanner(_error),
      ],
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(label: S.sendCode, loading: _busy, onPressed: _send),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(S.rememberedQ, style: TextStyle(fontSize: 14, color: CColors.muted)),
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
