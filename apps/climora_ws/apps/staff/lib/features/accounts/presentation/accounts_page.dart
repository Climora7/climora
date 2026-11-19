import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:staff/app/config.dart';
import 'package:staff/app/providers.dart';
import 'package:staff/core/sync/sync_providers.dart';
import 'package:staff/features/accounts/domain/entities/accounts_entities.dart';
import 'package:staff/features/accounts/presentation/account_widgets.dart';
import 'package:staff/features/accounts/presentation/accounts_providers.dart';
import 'package:staff/features/accounts/presentation/file_number_dialog.dart';
import 'package:staff/features/accounts/presentation/link_dialog.dart';
import 'package:staff/l10n/app_localizations.dart';

/// بعد نجاح ربط/إعطاء رقم ملف: حدّث القائمة وشغّل مزامنة، ثم أعلم المستخدم.
Future<void> afterAccountAction(
  BuildContext context,
  WidgetRef ref, {
  required bool? ok,
  required String message,
}) async {
  if (ok != true || !context.mounted) return;
  ref.read(accountsListProvider.notifier).refresh();
  if (!kDemoData) ref.read(syncControllerProvider.notifier).syncNow();
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

class AccountsPage extends ConsumerStatefulWidget {
  const AccountsPage({super.key});

  @override
  ConsumerState<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends ConsumerState<AccountsPage> {
  final _search = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(accountsListProvider.notifier).refresh();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) ref.read(accountsListProvider.notifier).setSearch(q);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(accountsListProvider);
    final notifier = ref.read(accountsListProvider.notifier);
    final role = ref.watch(activeContextProvider.select((c) => c?.role));

    if (!s.loaded && s.error == null) return const SkeletonList();
    if (!s.loaded && s.error != null) {
      return ErrorState(
        title: l.accountsLoadError,
        message: l.onlineOnlyNote,
        retryLabel: l.retry,
        onRetry: notifier.refresh,
      );
    }

    final visible = s.items;
    return PageBody(
      children: [
        PageHeader(
          title: l.navAccounts,
          subtitle: l.accountsSubtitle(visible.length),
          actions: [
            IconButton(
              tooltip: l.refresh,
              onPressed: s.loading ? null : notifier.refresh,
              icon: s.loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        TextField(
          controller: _search,
          onChanged: _onSearch,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded),
            hintText: l.searchAccountsHint,
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (f, label) in [
              (AccountFilter.all, l.filterAll),
              (AccountFilter.unlinked, l.filterUnlinked),
              (AccountFilter.suspended, l.filterSuspended),
            ])
              ChoiceChip(
                selected: s.filter == f,
                onSelected: (_) => notifier.setFilter(f),
                label: Text(label),
                selectedColor: ClimoraColors.softMint,
                checkmarkColor: ClimoraColors.darkTeal,
              ),
          ],
        ),
        if (s.error != null)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ClimoraColors.danger.withAlpha(24),
              borderRadius: BorderRadius.circular(ClimoraTheme.fieldRadius),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline_rounded, color: ClimoraColors.danger),
                const SizedBox(width: 8),
                Expanded(child: Text(l.accountsLoadError)),
                TextButton(onPressed: notifier.refresh, child: Text(l.retry)),
              ],
            ),
          ),
        SectionCard(
          title: l.accountsListTitle,
          child: visible.isEmpty
              ? EmptyState(
                  icon: Icons.manage_accounts_rounded,
                  title: (s.search.isEmpty && s.filter == AccountFilter.all)
                      ? l.accountsEmptyTitle
                      : l.accountsNoMatch,
                  message: (s.search.isEmpty && s.filter == AccountFilter.all)
                      ? l.accountsEmptyBody
                      : null,
                )
              : Column(
                  children: [
                    ResponsiveTable<AccountSummary>(
                      rows: visible,
                      onRowTap: (a) =>
                          context.push('${accountsBasePath(role)}/${a.userId}', extra: a),
                      columns: [
                        TableColumn(
                          label: l.colAccountName,
                          flex: 4,
                          cell: (_, a) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                a.fullName.isEmpty ? '—' : a.fullName,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              if (a.email != null)
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    a.email!,
                                    style: Theme.of(context).textTheme.bodySmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        TableColumn(
                          label: l.colStatus,
                          flex: 4,
                          cell: (_, a) => Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: accountPills(l, a),
                          ),
                        ),
                        TableColumn(
                          label: l.colFile,
                          flex: 2,
                          cell: (_, a) => Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(a.fileNumber ?? '—'),
                          ),
                        ),
                        TableColumn(
                          label: l.colLastSignIn,
                          flex: 2,
                          cell: (ctx, a) => Text(
                            a.lastSignInAt == null ? l.neverSignedIn : formatDate(ctx, a.lastSignInAt!),
                          ),
                        ),
                        TableColumn(
                          label: l.colActions,
                          flex: 4,
                          cell: (ctx, a) => a.isUnlinkedPatient
                              ? _LinkActions(account: a)
                              : TextButton(
                                  onPressed: () => context
                                      .push('${accountsBasePath(role)}/${a.userId}', extra: a),
                                  child: Text(l.viewDetails),
                                ),
                        ),
                      ],
                      mobileBuilder: (ctx, a) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.fullName.isEmpty ? '—' : a.fullName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              [if (a.phone != null) a.phone!, if (a.email != null) a.email!]
                                  .join('  ·  '),
                              style: Theme.of(ctx).textTheme.bodySmall,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(spacing: 6, runSpacing: 6, children: accountPills(l, a)),
                          if (a.isUnlinkedPatient) ...[
                            const SizedBox(height: 8),
                            _LinkActions(account: a),
                          ],
                        ],
                      ),
                    ),
                    if (s.hasMore)
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: OutlinedButton(
                          onPressed: s.loadingMore ? null : notifier.loadMore,
                          child: s.loadingMore
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(l.loadMore),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _LinkActions extends ConsumerWidget {
  const _LinkActions({required this.account});
  final AccountSummary account;

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<bool?> Function() dialog,
    String message,
  ) async {
    final ok = await dialog();
    if (!context.mounted) return;
    await afterAccountAction(context, ref, ok: ok, message: message);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton(
          onPressed: () => _run(context, ref, () => showLinkDialog(context, account), l.linkSuccess),
          child: Text(l.linkExisting),
        ),
        FilledButton(
          onPressed: () => _run(context, ref, () => showFileNumberDialog(context, account), l.createSuccess),
          child: Text(l.createNew),
        ),
      ],
    );
  }
}
