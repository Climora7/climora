import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:staff/features/accounts/domain/entities/accounts_entities.dart';
import 'package:staff/features/accounts/presentation/accounts_providers.dart';
import 'package:staff/features/accounts/presentation/action_messages.dart';
import 'package:staff/l10n/app_localizations.dart';

/// أعطِ الحساب رقم ملف جديد على سجله الحالي (RPC: create_file_for_account).
Future<bool?> showFileNumberDialog(BuildContext context, AccountSummary account) =>
    showDialog<bool>(
      context: context,
      builder: (_) => _FileNumberDialog(account: account),
    );

class _FileNumberDialog extends ConsumerStatefulWidget {
  const _FileNumberDialog({required this.account});
  final AccountSummary account;

  @override
  ConsumerState<_FileNumberDialog> createState() => _FileNumberDialogState();
}

class _FileNumberDialogState extends ConsumerState<_FileNumberDialog> {
  final _file = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _file.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    setState(() {
      _submitting = true;
      _error = null;
    });
    final result = await ref.read(createFileForAccountProvider)(
      accountId: widget.account.userId,
      fileNumber: _file.text,
    );
    if (!mounted) return;
    if (result.ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _submitting = false;
        _error = actionFailureMessage(l, result.failure!);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.fileNumberDialogTitle,
                  style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(l.fileNumberDialogBody(widget.account.fullName), style: t.bodyMedium),
              const SizedBox(height: 16),
              TextField(
                controller: _file,
                autofocus: true,
                enabled: !_submitting,
                textDirection: TextDirection.ltr,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l.fileNumberOptionalLabel,
                  helperText: l.fileNumberAutoHint,
                  helperMaxLines: 2,
                  prefixIcon: const Icon(Icons.tag_rounded),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.error_outline_rounded, size: 20, color: ClimoraColors.danger),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_error!, style: t.bodyMedium)),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _submitting ? null : () => Navigator.of(context).pop(false),
                    child: Text(l.cancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _submitting ? null : _submit,
                    child: _submitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(l.createFileConfirm),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
