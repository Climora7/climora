import 'package:flutter/material.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:staff/features/accounts/domain/entities/accounts_entities.dart';
import 'package:staff/l10n/app_localizations.dart';

/// تأكيد الإيقاف مع سبب اختياري. يرجع نص السبب ('' لو تُرك فارغًا)، أو null عند الإلغاء.
Future<String?> showSuspendDialog(BuildContext context, AccountSummary account) =>
    showDialog<String>(
      context: context,
      builder: (_) => _SuspendDialog(account: account),
    );

class _SuspendDialog extends StatefulWidget {
  const _SuspendDialog({required this.account});
  final AccountSummary account;

  @override
  State<_SuspendDialog> createState() => _SuspendDialogState();
}

class _SuspendDialogState extends State<_SuspendDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;

    return AlertDialog(
      icon: const Icon(Icons.block_rounded, color: ClimoraColors.danger, size: 32),
      title: Text(l.suspendDialogTitle(widget.account.fullName)),
      content: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.suspendDialogBody, style: t.bodyMedium),
              const SizedBox(height: 16),
              TextField(
                controller: _reason,
                maxLines: 2,
                maxLength: 200,
                decoration: InputDecoration(labelText: l.reasonOptional),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: ClimoraColors.danger),
          onPressed: () => Navigator.of(context).pop(_reason.text),
          child: Text(l.confirmSuspend),
        ),
      ],
    );
  }
}

Future<bool> confirmActivate(BuildContext context, AccountSummary account) async {
  final l = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.check_circle_outline_rounded, color: ClimoraColors.success, size: 32),
      title: Text(l.activateDialogTitle(account.fullName)),
      content: Text(l.activateDialogBody),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.cancel)),
        FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(l.confirmActivate)),
      ],
    ),
  );
  return ok == true;
}
