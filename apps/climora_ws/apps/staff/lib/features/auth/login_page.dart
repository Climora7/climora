import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:staff/app/providers.dart';
import 'package:staff/l10n/app_localizations.dart';
import 'package:staff/shared/brand_mark.dart';
import 'package:staff/shared/language_toggle.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _artAsset = 'assets/brand/login_art.jpg';
const _mintGlow = Color(0xFF5EE6D2); // للعناوين الكبيرة على الكحلي فقط

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .signIn(email: _email.text, password: _password.text);
      // التوجيه بعد النجاح يتم عبر redirect في الـ router.
    } on AuthException catch (e) {
      debugPrint('AuthException ${e.statusCode}: ${e.message}');
      _error = e.statusCode == '400' ? l.invalidCredentials : l.networkError;
    } catch (e) {
      debugPrint('Login error: $e');
      _error = l.networkError;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ClimoraColors.cloudWhite,
      body: LayoutBuilder(
        builder: (context, c) {
          final wide = c.maxWidth >= 900;
          if (wide) {
            return Row(
              children: [
                Expanded(flex: 5, child: _FormSide(formCard: _formCard(context))),
                const Expanded(flex: 6, child: _ArtPanel()),
              ],
            );
          }
          return SingleChildScrollView(
            child: Column(
              children: [
                const _ArtHeader(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: _Entrance(child: _formCard(context)),
                    ),
                  ),
                ),
                const _SecureFooter(),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _formCard(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: AutofillGroup(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l.loginWelcome,
                  style: t.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: ClimoraColors.deepNavy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(l.loginHelp, style: t.bodyMedium),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _email,
                  enabled: !_busy,
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  autofillHints: const [AutofillHints.username],
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l.email,
                    prefixIcon: const Icon(Icons.mail_outline_rounded),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? l.fieldRequired : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _password,
                  enabled: !_busy,
                  obscureText: _obscure,
                  textDirection: TextDirection.ltr,
                  autofillHints: const [AutofillHints.password],
                  onFieldSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: l.password,
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      tooltip: _obscure ? l.showPassword : l.hidePassword,
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? l.fieldRequired : null,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 14),
                  Semantics(
                    liveRegion: true,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: ClimoraColors.danger.withAlpha(24),
                        borderRadius: BorderRadius.circular(ClimoraTheme.fieldRadius),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.error_outline_rounded,
                              size: 20, color: ClimoraColors.danger),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(_error!, style: t.bodyMedium),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: _busy
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: Colors.white,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(l.signIn),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, size: 20),
                          ],
                        ),
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: ClimoraColors.softMint,
                    borderRadius: BorderRadius.circular(ClimoraTheme.fieldRadius),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.admin_panel_settings_outlined,
                          size: 22, color: ClimoraColors.darkTeal),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.accountsByAdminTitle,
                              style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 2),
                            Text(l.accountsByAdminBody, style: t.bodySmall),
                          ],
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
    );
  }
}

/// حركة دخول خفيفة، وتُعطَّل عند تفعيل "تقليل الحركة" في النظام.
class _Entrance extends StatelessWidget {
  const _Entrance({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduce ? 1 : 0, end: 1),
      duration: reduce ? Duration.zero : const Duration(milliseconds: 550),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 20 * (1 - v)), child: child),
      ),
      child: child,
    );
  }
}

class _SecureFooter extends StatelessWidget {
  const _SecureFooter();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.lock_rounded, size: 16, color: ClimoraColors.darkTeal),
        const SizedBox(width: 6),
        Text(l.secureConnection, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _FormSide extends StatelessWidget {
  const _FormSide({required this.formCard});
  final Widget formCard;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: LanguageToggle(),
            ),
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: _Entrance(child: formCard),
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 20),
            child: _SecureFooter(),
          ),
        ],
      ),
    );
  }
}

/// اللوحة الفنية (الشاشات الواسعة): الاسم والشعار والرسالة ومزايا المنتج.
class _ArtPanel extends StatelessWidget {
  const _ArtPanel();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;

    final features = <(IconData, String)>[
      (Icons.calendar_month_rounded, l.featAppointments),
      (Icons.groups_rounded, l.featPatients),
      (Icons.folder_shared_rounded, l.featRecords),
      (Icons.medication_rounded, l.featPrescriptions),
      (Icons.insights_rounded, l.featReports),
    ];

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(_artAsset, fit: BoxFit.cover, alignment: Alignment.center,
            errorBuilder: (_, __, ___) => const ColoredBox(color: ClimoraColors.deepNavy)),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x73082630), Color(0x00082630), Color(0x8C082630)],
              stops: [0, 0.45, 1],
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(48, 40, 48, 44),
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: IntrinsicHeight(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ClimoraWordmark(height: 54),
                ),
                const Spacer(flex: 3),
                Text(
                  l.taglineLine1,
                  style: t.displaySmall?.copyWith(
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                Text(
                  l.taglineLine2,
                  style: t.displaySmall?.copyWith(
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                    color: _mintGlow,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 14),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Text(
                    l.taglineBody,
                    style: t.bodyLarge?.copyWith(color: Colors.white.withAlpha(220)),
                  ),
                ),
                const Spacer(flex: 5),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final f in features) _FeatureChip(icon: f.$1, label: f.$2),
                  ],
                ),
              ],
            )),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 14, 10),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(31),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withAlpha(51)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: _mintGlow),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// ترويسة الموبايل والتابلت العمودي.
class _ArtHeader extends StatelessWidget {
  const _ArtHeader();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: Container(
        constraints: const BoxConstraints(minHeight: 270),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(_artAsset, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const ColoredBox(color: ClimoraColors.deepNavy)),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x80082630), Color(0x1A082630), Color(0x99082630)],
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: LanguageToggle(onDark: true),
                    ),
                    const SizedBox(height: 14),
                    const ClimoraWordmark(height: 40),
                    const SizedBox(height: 14),
                    Text(
                      '${l.taglineLine1} ${l.taglineLine2}',
                      style: t.titleLarge?.copyWith(
                        color: _mintGlow,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
