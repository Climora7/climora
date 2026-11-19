import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:kit_ui/kit_ui.dart';
import 'package:staff/app/config.dart';
import 'package:staff/features/today/domain/entities/queue_item.dart';
import 'package:staff/features/today/domain/entities/today_overview.dart';
import 'package:staff/features/today/presentation/today_providers.dart';
import 'package:staff/features/today/presentation/widgets/next_patient_card.dart';
import 'package:staff/features/today/presentation/widgets/status_style.dart';
import 'package:staff/l10n/app_localizations.dart';

enum TodayVariant { doctor, secretary }

class TodayPage extends ConsumerWidget {
  const TodayPage({super.key, required this.variant});
  final TodayVariant variant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return ref.watch(todayOverviewProvider).when(
          loading: () => const SkeletonList(),
          error: (_, __) => ErrorState(
            title: l.todayLoadError,
            retryLabel: l.retry,
            onRetry: () => ref.invalidate(todayOverviewProvider),
          ),
          data: (o) => _TodayContent(overview: o, variant: variant),
        );
  }
}

class _TodayContent extends StatelessWidget {
  const _TodayContent({required this.overview, required this.variant});
  final TodayOverview overview;
  final TodayVariant variant;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final now = DateTime.now();
    final locale = Localizations.localeOf(context).toString();
    final date = toWesternDigits(DateFormat('EEEE d MMMM', locale).format(overview.date));
    final next = overview.nextPatient;
    final avg = overview.averageWaitMinutes(now);

    final kpis = <Widget>[
      KpiCard(
        icon: Icons.event_available_rounded,
        label: l.kpiAppointments,
        value: '${overview.total}',
        series: overview.weekly,
      ),
      KpiCard(
        icon: Icons.hourglass_top_rounded,
        label: l.kpiWaiting,
        value: '${overview.waiting}',
      ),
      if (variant == TodayVariant.doctor) ...[
        KpiCard(
          icon: Icons.task_alt_rounded,
          label: l.kpiCompleted,
          value: '${overview.completed}',
        ),
        KpiCard(
          icon: Icons.timer_outlined,
          label: l.kpiAvgWait,
          value: avg == null ? 'â€”' : '$avg',
          unit: avg == null ? null : l.minutesUnit,
        ),
      ] else ...[
        KpiCard(
          icon: Icons.event_busy_rounded,
          label: l.kpiCancelled,
          value: '${overview.cancelledOrNoShow}',
        ),
        KpiCard(
          icon: Icons.payments_rounded,
          label: l.kpiCollected,
          value: overview.collectedToday == null
              ? 'â€”'
              : formatThousands(overview.collectedToday!),
          unit: overview.collectedToday == null ? null : l.currencyEgp,
        ),
      ],
    ];

    return PageBody(
      children: [
        PageHeader(title: l.navToday, subtitle: date),
        if (kDemoData) _DemoNotice(text: l.demoDataNotice),
        NextPatientCard(
          item: next,
          waitingMinutes: next == null ? 0 : overview.waitingMinutes(next, now),
        ),
        KpiGrid(children: kpis),
        SectionCard(
          title: l.liveQueue,
          child: overview.items.isEmpty
              ? EmptyState(
                  icon: Icons.event_available_rounded,
                  title: l.queueEmptyTitle,
                  message: l.queueEmptyBody,
                )
              : ResponsiveTable<QueueItem>(
                  rows: overview.schedule,
                  columns: [
                    TableColumn(
                      label: l.colNumber,
                      width: 56,
                      cell: (_, r) => Text('${r.queueNumber ?? 'â€“'}'),
                    ),
                    TableColumn(
                      label: l.colPatient,
                      flex: 3,
                      cell: (_, r) => Text(
                        r.patientName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    TableColumn(
                      label: l.colTime,
                      flex: 2,
                      cell: (_, r) => Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(formatHm(r.scheduledAt)),
                      ),
                    ),
                    TableColumn(label: l.colType, flex: 2, cell: (_, r) => Text(r.typeName)),
                    TableColumn(
                      label: l.colStatus,
                      flex: 3,
                      cell: (ctx, r) {
                        final s = statusStyleOf(l, r.status);
                        return StatusPill(label: s.label, color: s.color, icon: s.icon);
                      },
                    ),
                  ],
                  mobileBuilder: (ctx, r) {
                    final s = statusStyleOf(l, r.status);
                    return Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: ClimoraColors.softMint,
                          child: Text(
                            '${r.queueNumber ?? 'â€“'}',
                            style: const TextStyle(
                              color: ClimoraColors.deepNavy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.patientName,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              Text(
                                '${formatHm(r.scheduledAt)} Â· ${r.typeName}',
                                style: Theme.of(ctx).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusPill(label: s.label, color: s.color, icon: s.icon),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: ClimoraColors.warning.withAlpha(38),
        borderRadius: BorderRadius.circular(ClimoraTheme.fieldRadius),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, size: 20, color: ClimoraColors.slateText),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
        ],
      ),
    );
  }
}

