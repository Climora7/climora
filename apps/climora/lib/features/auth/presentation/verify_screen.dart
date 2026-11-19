import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/theme/colors.dart';
import '../../../core/util/error_mapper.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/error_banner.dart';
import '../../../core/widgets/otp_input.dart';
import '../../../l10n/strings.dart';
import 'auth_scaffold.dart';
import 'post_auth.dart';

enum VerifyPurpose { signup, recovery }

class VerifyArgs {
  const VerifyArgs({required this.email, required this.purpose});
  final String email;
  final VerifyPurpose purpose;
}

class VerifyScreen extends ConsumerStatefulWidget {
  const VerifyScreen({super.key, required this.args});
  final VerifyArgs args;

  @override
  ConsumerState<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends ConsumerState<VerifyScreen> {
  static const _cooldown = 60;
  final _code = TextEditingController();
  Timer? _timer;
  int _left = _cooldown;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _left = _cooldown);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_left <= 1) {
        t.cancel();
      }
      if (mounted) setState(() => _left = (_left - 1).clamp(0, _cooldown));
    });
  }

  String get _maskedEmail {
    final e = widget.args.email;
    final at = e.indexOf('@');
    if (at < 2) return e;
    return '${e[0]}${'•' * (at - 1).clamp(2, 6)}${e.substring(at)}';
  }

  Future<void> _verify([String? value]) async {
    final code = value ?? _code.text;
    if (_busy) return;
    if (code.length != 6) {
      setState(() => _error = S.errCodeShort);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    final repo = ref.read(authRepositoryProvider);
    try {
      if (widget.args.purpose == VerifyPurpose.signup) {
        await repo.verifySignupCode(email: widget.args.email, code: code);
        if (mounted) await goAfterAuth(context, ref);
      } else {
        await repo.verifyRecoveryCode(email: widget.args.email, code: code);
        if (mounted) context.go('/new-password');
      }
    } catch (e) {
      if (mounted) {
        _code.clear();
        setState(() => _error = friendlyError(e));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    final repo = ref.read(authRepositoryProvider);
    try {
      if (widget.args.purpose == VerifyPurpose.signup) {
        await repo.resendSignupCode(widget.args.email);
      } else {
        await repo.sendRecoveryCode(widget.args.email);
      }
      if (!mounted) return;
      _startTimer();
      setState(() => _error = null);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(S.codeResent)));
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final mm = (_left ~/ 60).toString().padLeft(2, '0');
    final ss = (_left % 60).toString().padLeft(2, '0');
    return AuthScaffold(
      children: [
        const SizedBox(height: 16),
        const Center(child: HeroBadge(icon: Icons.mark_email_unread_outlined)),
        const SizedBox(height: 22),
        const AuthHeading(title: S.verifyTitle, center: true),
        const SizedBox(height: 10),
        Text(
          S.verifyBody,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, height: 1.6, color: CColors.muted),
        ),
        const SizedBox(height: 4),
        Text(
          _maskedEmail,
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 32),
        OtpInput(
          controller: _code,
          hasError: _error != null,
          enabled: !_busy,
          onCompleted: _verify,
        ),
        ErrorBanner(_error),
        const SizedBox(height: 24),
        if (_left > 0)
          Text.rich(
            TextSpan(
              style: const TextStyle(fontSize: 14, color: CColors.muted),
              children: [
                const TextSpan(text: S.resendIn),
                TextSpan(
                  text: '$mm:$ss',
                  style: const TextStyle(fontWeight: FontWeight.w700, color: CColors.text),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          )
        else
          Center(
            child: TextButton(
              onPressed: _resend,
              style: TextButton.styleFrom(foregroundColor: CColors.tealDark, minimumSize: const Size(48, 44)),
              child: const Text(S.resend, style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        const SizedBox(height: 6),
        const Text(S.checkSpam,
            textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: CColors.muted)),
      ],
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(label: S.confirm, loading: _busy, onPressed: _verify),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(S.wrongEmail, style: TextStyle(fontSize: 14, color: CColors.muted)),
              TextButton(
                onPressed: () => context.canPop() ? context.pop() : context.go('/register'),
                style: TextButton.styleFrom(foregroundColor: CColors.tealDark, minimumSize: const Size(48, 44)),
                child: const Text(S.changeEmail, style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
