import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/util/error_mapper.dart';
import '../../../core/util/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/error_banner.dart';
import '../../../l10n/strings.dart';
import 'auth_scaffold.dart';
import 'post_auth.dart';
import 'register_screen.dart' show PasswordStrengthMeter;

class NewPasswordScreen extends ConsumerStatefulWidget {
  const NewPasswordScreen({super.key});

  @override
  ConsumerState<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends ConsumerState<NewPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _p1 = TextEditingController();
  final _p2 = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _p1.dispose();
    _p2.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !(_form.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repo = ref.read(authRepositoryProvider);
      await repo.updatePassword(_p1.text);
      final email = repo.currentUser?.email;
      if (email != null) {
        ref.read(pendingCredsProvider.notifier).state = (email: email, password: _p1.text);
      }
      if (mounted) await goAfterAuth(context, ref);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      // Session already exists here; leaving means cancelling the reset.
      onBack: () async {
        await ref.read(authRepositoryProvider).signOut();
        if (context.mounted) context.go('/login');
      },
      children: [
        const AuthHeading(title: S.newPasswordTitle, subtitle: S.newPasswordBody),
        const SizedBox(height: 26),
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              children: [
                AppTextField(
                  label: S.newPassword,
                  hint: S.passwordHint8,
                  controller: _p1,
                  icon: Icons.lock_outline_rounded,
                  ltr: true,
                  obscure: true,
                  autofillHints: const [AutofillHints.newPassword],
                  validator: Validators.password,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 10),
                PasswordStrengthMeter(password: _p1.text),
                const SizedBox(height: 16),
                AppTextField(
                  label: S.confirmPassword,
                  hint: '••••••••',
                  controller: _p2,
                  icon: Icons.lock_outline_rounded,
                  ltr: true,
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  validator: Validators.confirm(() => _p1.text),
                  onSubmitted: (_) => _save(),
                ),
              ],
            ),
          ),
        ),
        ErrorBanner(_error),
      ],
      footer: AppButton(label: S.saveAndEnter, loading: _busy, onPressed: _save),
    );
  }
}
