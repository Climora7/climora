import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:staff/features/accounts/domain/entities/accounts_entities.dart';
import 'package:staff/features/accounts/domain/usecases/account_usecases.dart';
import 'package:staff/features/accounts/presentation/accounts_providers.dart';
import 'package:staff/features/accounts/presentation/action_messages.dart';
import 'package:staff/l10n/app_localizations.dart';

/// اربط الحساب بملف مريض موجود (RPC: link_account_to_patient). يرجع true عند النجاح.
Future<bool?> showLinkDialog(BuildContext context, AccountSummary account) =>
    showDialog<bool>(
      context: context,
      builder: (_) => _LinkDialog(account: account),
    );

class _LinkDialog extends ConsumerStatefulWidget {
  const _LinkDialog({required this.account});
  final AccountSummary account;

  @override
  ConsumerState<_LinkDialog> createState() => _LinkDialogState();
}

class _LinkDialogState extends ConsumerState<_LinkDialog> {
  final _controller = TextEditingController();
  Timer? _debounce;
  List<PatientCandidate> _results = const [];
  bool _searching = false;
  bool _submitting = false;
  bool _searched = false;
  String? _selectedId;
  String? _error;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String q) {
    _debounce?.cancel();
    setState(() {
      _error = null;
      _selectedId = null;
    });
    if (q.trim().length < SearchPatientsForLink.minChars) {
      setState(() {
        _results = const [];
        _searched = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      setState(() => _searching = true);
      try {
        final r = await ref.read(searchPatientsForLinkProvider)(q);
        if (!mounted || _controller.text != q) return;
        setState(() {
          _results = r;
          _searched = true;
        });
      } catch (_) {
        if (mounted) setState(() => _error = AppLocalizations.of(context).failOffline);
      } finally {
        if (mounted) setState(() => _searching = false);
      }
    });
  }

  Future<void> _confirm() async {
    final l = AppLocalizations.of(context);
    setState(() {
      _submitting = true;
      _error = null;
    });
    final result = await ref.read(linkAccountToPatientProvider)(
      accountId: widget.account.userId,
      patientId: _selectedId!,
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
    final supportsName = ref.watch(patientSearchProvider).supportsNameSearch;
    final a = widget.account;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 640),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.linkDialogTitle, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(l.linkDialogHint, style: t.bodySmall),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ClimoraColors.softMint,
                  borderRadius: BorderRadius.circular(ClimoraTheme.fieldRadius),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.fullName, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    if (a.phone != null)
                      Directionality(textDirection: TextDirection.ltr, child: Text(a.phone!)),
                    if (a.email != null)
                      Directionality(textDirection: TextDirection.ltr, child: Text(a.email!)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                autofocus: true,
                enabled: !_submitting,
                onChanged: _onChanged,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  labelText: supportsName ? l.linkSearchHint : l.linkSearchHintExact,
                ),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: _searching
                    ? const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : !_searched
                        ? Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(l.linkSearchPrompt, style: t.bodyMedium),
                          )
                        : _results.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.all(16),
                                child: Text(l.linkNoResults, style: t.bodyMedium),
                              )
                            : ListView(
                                shrinkWrap: true,
                                children: [
                                  for (final p in _results)
                                    ListTile(
                                      minTileHeight: 56,
                                      selected: p.id == _selectedId,
                                      selectedTileColor: ClimoraColors.softMint,
                                      leading: Icon(
                                        p.id == _selectedId
                                            ? Icons.radio_button_checked_rounded
                                            : Icons.radio_button_unchecked_rounded,
                                      ),
                                      title: Text(p.fullName),
                                      subtitle: Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: Align(
                                          alignment: AlignmentDirectional.centerStart,
                                          child: Text(
                                            [
                                              p.fileNumber ?? l.noFileNumber,
                                              if (p.phone != null) p.phone!,
                                            ].join('  ·  '),
                                          ),
                                        ),
                                      ),
                                      onTap: _submitting
                                          ? null
                                          : () => setState(() => _selectedId = p.id),
                                    ),
                                ],
                              ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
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
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _submitting ? null : () => Navigator.of(context).pop(false),
                    child: Text(l.cancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: (_selectedId == null || _submitting) ? null : _confirm,
                    child: _submitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(l.linkConfirm),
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
