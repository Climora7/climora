import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/backdrop/climora_backdrop.dart';
import '../../../core/providers.dart';
import '../../../core/theme/colors.dart';
import '../../../core/util/error_mapper.dart';
import '../../../core/util/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/brand_mark.dart';
import '../../../core/widgets/error_banner.dart';
import '../../../l10n/strings.dart';
import 'post_auth.dart';
import 'register_screen.dart' show PasswordStrengthMeter, WhatsappField;

/// Shown once after the FIRST Google sign-in: four-part name, phone, WhatsApp and a password.
class CompleteProfileScreen extends ConsumerStatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  ConsumerState<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends ConsumerState<CompleteProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _whatsapp = TextEditingController();
  final _password = TextEditingController();
  bool _sameWhatsapp = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final u = ref.read(authRepositoryProvider).currentUser;
    _name.text = (u?.userMetadata?['full_name'] ?? u?.userMetadata?['name'] ?? '') as String;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _whatsapp.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !(_form.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    final repo = ref.read(authRepositoryProvider);
    try {
      final phone = normalizeEgyptPhone(_phone.text)!;
      final wa = _sameWhatsapp ? phone : normalizeEgyptPhone(_whatsapp.text)!;
      if (await repo.phoneRegistered(phone)) {
        if (mounted) setState(() => _error = S.errAccountExists);
        return;
      }
      await repo.ensureMyPatient(name: _name.text.trim(), phone: phone, whatsapp: wa);
      final pw = _password.text;
      await repo.updatePassword(pw);
      final email = repo.currentUser?.email;
      if (email != null) {
        ref.read(pendingCredsProvider.notifier).state = (email: email, password: pw);
      }
      if (mounted) await goAfterAuth(context, ref);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel() async {
    await ref.read(authRepositoryProvider).signOut();
    if (mounted) context.go('/welcome');
  }

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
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
                          Padding(
                            padding: EdgeInsets.fromLTRB(24, keyboardOpen ? 8 : 20, 24, keyboardOpen ? 8 : 20),
                            child: Column(
                              children: [
                                const BrandLockup(light: true),
                                if (!keyboardOpen) ...[
                                  const SizedBox(height: 18),
                                  const Text(S.completeTitle,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)),
                                  const SizedBox(height: 8),
                                  const Text(S.completeBody,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 14, height: 1.6, color: Color(0xFFBDEFF4))),
                                ],
                              ],
                            ),
                          ),
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                width: double.infinity,
                                margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                                padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.97),
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: const [
                                    BoxShadow(color: Color(0x40000000), blurRadius: 40, offset: Offset(0, -10)),
                                  ],
                                ),
                                child: Form(
                                  key: _form,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      AppTextField(
                                        label: S.fullName,
                                        hint: S.fullNameHint,
                                        controller: _name,
                                        icon: Icons.person_outline_rounded,
                                        keyboardType: TextInputType.name,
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
                                        label: S.passwordForNext,
                                        hint: S.passwordHint8,
                                        controller: _password,
                                        icon: Icons.lock_outline_rounded,
                                        ltr: true,
                                        obscure: true,
                                        textInputAction: TextInputAction.done,
                                        validator: Validators.password,
                                        onChanged: (_) => setState(() {}),
                                        onSubmitted: (_) => _save(),
                                      ),
                                      const SizedBox(height: 8),
                                      PasswordStrengthMeter(password: _password.text),
                                      const SizedBox(height: 6),
                                      const Text(S.passwordRequiredHint,
                                          style: TextStyle(fontSize: 12, color: CColors.muted)),
                                      ErrorBanner(_error),
                                      const SizedBox(height: 14),
                                      AppButton(label: S.startUsing, loading: _busy, onPressed: _save),
                                      TextButton(
                                        onPressed: _busy ? null : _cancel,
                                        style: TextButton.styleFrom(
                                            foregroundColor: CColors.muted, minimumSize: const Size(48, 44)),
                                        child: const Text(S.cancel),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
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
