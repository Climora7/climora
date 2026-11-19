import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:staff/core/sync/outbox_admin.dart';
import 'package:staff/core/sync/sync_providers.dart';
import 'package:staff/l10n/app_localizations.dart';

/// "تحتاج انتباهك": تعديلات رفضها الخادم (تعارض موعد، تكرار، صلاحية...). لا تُتجاهل بصمت.
Future<void> showAttentionSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) => const _AttentionSheet(),
    );

String _humanize(AppLocalizations l, String? error) {
  final e = error ?? '';
  if (e.contains('full_name_four_parts')) return l.errFourParts;
  if (e.startsWith('23505')) return l.errDuplicate;
  if (e.startsWith('42501')) return l.errForbidden;
  if (e.startsWith('23P01')) return l.errConflict;
  return l.errOther;
}

class _AttentionSheet extends ConsumerWidget {
  const _AttentionSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final items = ref.watch(attentionItemsProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.attentionTitle, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(l.attentionBody, style: t.bodyMedium),
            const SizedBox(height: 12),
            Flexible(
              child: items.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, __) => Text(l.failUnknown),
                data: (list) => list.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(child: Text(l.attentionEmpty)),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => _ItemCard(item: list[i]),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemCard extends ConsumerWidget {
  const _ItemCard({required this.item});
  final OutboxItem item;

  Future<void> _discard(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final admin = ref.read(outboxAdminProvider);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.discardTitle),
        content: Text(l.discardBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: ClimoraColors.danger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.discardChange),
          ),
        ],
      ),
    );
    if (ok == true) await admin.discard(item.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ClimoraColors.warning.withAlpha(30),
        borderRadius: BorderRadius.circular(ClimoraTheme.cardRadius),
        border: Border.all(color: ClimoraColors.warning.withAlpha(110)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.report_problem_rounded, color: ClimoraColors.slateText),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.summary,
                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(_humanize(l, item.lastError), style: t.bodyMedium),
          if (item.lastError != null)
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(item.lastError!, style: t.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
            ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: () async {
                  await ref.read(outboxAdminProvider).retry(item.id);
                  ref.read(syncControllerProvider.notifier).syncNow();
                },
                child: Text(l.retry),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: ClimoraColors.danger),
                onPressed: () => _discard(context, ref),
                child: Text(l.discardChange),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
