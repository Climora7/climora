import 'package:data/data.dart' show AppRole;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:staff/app/providers.dart';
import 'package:staff/features/accounts/domain/entities/accounts_entities.dart';
import 'package:staff/features/accounts/presentation/account_widgets.dart';
import 'package:staff/features/accounts/presentation/accounts_page.dart';
import 'package:staff/features/accounts/presentation/accounts_providers.dart';
import 'package:staff/features/accounts/presentation/action_messages.dart';
import 'package:staff/features/accounts/presentation/file_number_dialog.dart';
import 'package:staff/features/accounts/presentation/link_dialog.dart';
import 'package:staff/features/accounts/presentation/status_dialogs.dart';
import 'package:staff/l10n/app_localizations.dart';

/// تفاصيل مستخدم. `initial` تأتي من القائمة (go_router extra)، وبعد أي إجراء
/// نقرأ النسخة المحدّثة من القائمة. لو فُتحت الصفحة مباشرة بلا بيانات نعود للقائمة.
class AccountDetailsPage extends ConsumerStatefulWidget {
  const AccountDetailsPage({super.key, required this.userId, this.initial});
  final String userId;
  final AccountSummary? initial;

  @override
  ConsumerState<AccountDetailsPage> createState() => _AccountDetailsPageState();
}

class _AccountDetailsPageState extends ConsumerState<AccountDetailsPage> {
  bool _busy = false;

  void _back(AppRole? role) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(accountsBasePath(role));
    }
  }

  Future<void> _linkExisting(AccountSummary a) async {
    final message = AppLocalizations.of(context).linkSuccess;
    final ok = await showLinkDialog(context, a);
    if (!mounted) return;
    await afterAccountAction(context, ref, ok: ok, message: message);
  }

  Future<void> _assignFile(AccountSummary a) async {
    final message = AppLocalizations.of(context).createSuccess;
    final ok = await showFileNumberDialog(context, a);
    if (!mounted) return;
    await afterAccountAction(context, ref, ok: ok, message: message);
  }

  Future<void> _setStatus(AccountSummary a, {required bool suspend}) async {
    final l = AppLocalizations.of(context);
    String? reason;
    if (suspend) {
      reason = await showSuspendDialog(context, a);
      if (reason == null) return; // أُلغي
    } else if (!await confirmActivate(context, a)) {
      return;
    }
    if (!mounted) return;

    setState(() => _busy = true);
    final result = await ref.read(setAccountStatusProvider)(
      userId: a.userId,
      suspend: suspend,
      reason: reason,
    );
    if (!mounted) return;
    setState(() => _busy = false);

    final messenger = ScaffoldMessenger.of(context);
    if (result.ok) {
      ref.read(accountsListProvider.notifier).refresh();
      messenger.showSnackBar(
        SnackBar(content: Text(suspend ? l.suspendSuccess : l.activateSuccess)),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(actionFailureMessage(l, result.failure!))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final role = ref.watch(activeContextProvider.select((c) => c?.role));
    final myId = ref.watch(sessionUserIdProvider);

    final fromList = ref.watch(accountsListProvider.select(
      (s) => s.items.where((x) => x.userId == widget.userId).firstOrNull,
    ));
    final a = fromList ?? widget.initial;

    if (a == null) {
      return EmptyState(
        icon: Icons.person_search_rounded,
        title: l.accountNotLoaded,
        actionLabel: l.backToList,
        onAction: () => context.go(accountsBasePath(role)),
      );
    }

    final isSelf = a.userId == myId;
    final isAdmin = role == AppRole.orgAdmin;

    return PageBody(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: l.back,
              onPressed: () => _back(role),
              icon: const Icon(Icons.arrow_back_rounded), // يتعكس تلقائيًا في RTL
            ),
            Expanded(
              child: PageHeader(
                title: a.fullName.isEmpty ? '—' : a.fullName,
                subtitle: l.accountDetailsTitle,
              ),
            ),
          ],
        ),
        Wrap(spacing: 8, runSpacing: 8, children: accountPills(l, a)),
        if (a.isSuspended)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ClimoraColors.danger.withAlpha(24),
              borderRadius: BorderRadius.circular(ClimoraTheme.fieldRadius),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.block_rounded, color: ClimoraColors.danger),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    a.suspendedReason == null || a.suspendedReason!.isEmpty
                        ? l.suspendedNoReason
                        : l.suspendedWithReason(a.suspendedReason!),
                    style: t.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        SectionCard(
          title: l.sectionAccount,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoRow(label: l.email, value: a.email ?? '—', ltr: true),
                InfoRow(label: l.colPhone, value: a.phone ?? '—', ltr: true),
                InfoRow(label: l.whatsappLabel, value: a.whatsapp ?? '—', ltr: true),
                InfoRow(label: l.colCreated, value: formatDate(context, a.createdAt)),
                InfoRow(
                  label: l.colLastSignIn,
                  value: a.lastSignInAt == null ? l.neverSignedIn : formatDate(context, a.lastSignInAt!),
                ),
                InfoRow(
                  label: l.labelRoles,
                  value: a.roles.isEmpty
                      ? l.rolePatient
                      : a.roles.map((r) => roleLabel(l, r)).join('، '),
                ),
              ],
            ),
          ),
        ),
        SectionCard(
          title: l.sectionFile,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoRow(label: l.fileNumberLabel, value: a.fileNumber ?? l.noFileNumber, ltr: true),
                if (a.isUnlinkedPatient) ...[
                  const SizedBox(height: 4),
                  Text(l.unlinkedNote, style: t.bodyMedium),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: _busy ? null : () => _linkExisting(a),
                        child: Text(l.linkExisting),
                      ),
                      FilledButton(
                        onPressed: _busy ? null : () => _assignFile(a),
                        child: Text(l.createNew),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        SectionCard(
          title: l.sectionManage,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isAdmin)
                  Text(l.orgAdminOnlyNote, style: t.bodyMedium)
                else if (isSelf)
                  Text(l.cannotSuspendSelfNote, style: t.bodyMedium)
                else if (a.isSuspended)
                  FilledButton.icon(
                    onPressed: _busy ? null : () => _setStatus(a, suspend: false),
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: Text(l.activateAccount),
                  )
                else
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: ClimoraColors.danger),
                    onPressed: _busy ? null : () => _setStatus(a, suspend: true),
                    icon: const Icon(Icons.block_rounded),
                    label: Text(l.suspendAccount),
                  ),
                if (_busy)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: LinearProgressIndicator(),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
