import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:staff/app/config.dart';
import 'package:staff/core/sync/sync_providers.dart';
import 'package:staff/features/patients/domain/entities/patient.dart';
import 'package:staff/features/patients/domain/patient_search.dart';
import 'package:staff/features/patients/presentation/patient_details_dialog.dart';
import 'package:staff/features/patients/presentation/patient_form_dialog.dart';
import 'package:staff/features/patients/presentation/patients_providers.dart';
import 'package:staff/l10n/app_localizations.dart';

class PatientsPage extends ConsumerStatefulWidget {
  const PatientsPage({super.key});

  @override
  ConsumerState<PatientsPage> createState() => _PatientsPageState();
}

class _PatientsPageState extends ConsumerState<PatientsPage> {
  static const _limit = 100;
  String _query = '';

  Future<void> _create() async {
    final message = AppLocalizations.of(context).patientSaved;
    final saved = await showPatientFormDialog(context);
    if (saved != true || !mounted) return;
    if (!kDemoData) ref.read(syncControllerProvider.notifier).scheduleSync();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(patientsStreamProvider);
    final pending = ref.watch(pendingPatientIdsProvider).valueOrNull ?? const <String>{};

    return async.when(
      loading: () => const SkeletonList(),
      error: (_, __) => ErrorState(
        title: l.localDbError,
        retryLabel: l.retry,
        onRetry: () => ref.invalidate(patientsStreamProvider),
      ),
      data: (all) {
        final filtered = filterPatients(all, _query, limit: _limit);
        final capped = _query.isEmpty ? all.length > _limit : false;

        return PageBody(
          children: [
            PageHeader(
              title: l.navPatients,
              subtitle: l.patientsSubtitle(all.length),
              actions: [
                FilledButton.icon(
                  onPressed: _create,
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: Text(l.newPatient),
                ),
              ],
            ),
            TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: l.searchPatientsHint,
              ),
            ),
            SectionCard(
              title: l.patientsListTitle,
              child: filtered.isEmpty
                  ? EmptyState(
                      icon: Icons.groups_rounded,
                      title: all.isEmpty ? l.patientsEmptyTitle : l.patientsNoMatch,
                      message: all.isEmpty ? l.patientsEmptyBody : null,
                      actionLabel: all.isEmpty ? l.newPatient : null,
                      onAction: all.isEmpty ? _create : null,
                    )
                  : Column(
                      children: [
                        ResponsiveTable<Patient>(
                          rows: filtered,
                          onRowTap: (p) => showPatientDetails(context, p),
                          columns: [
                            TableColumn(
                              label: l.colPatient,
                              flex: 4,
                              cell: (_, p) => Text(
                                p.fullName,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            TableColumn(
                              label: l.colFile,
                              flex: 2,
                              cell: (_, p) => Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(p.fileNumber ?? '—'),
                              ),
                            ),
                            TableColumn(
                              label: l.colPhone,
                              flex: 3,
                              cell: (_, p) => Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(p.phone ?? '—'),
                              ),
                            ),
                            TableColumn(
                              label: l.colStatus,
                              flex: 3,
                              cell: (_, p) => Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: _pills(l, p, pending.contains(p.id)),
                              ),
                            ),
                          ],
                          mobileBuilder: (ctx, p) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.fullName, style: const TextStyle(fontWeight: FontWeight.w600)),
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  [if (p.fileNumber != null) p.fileNumber!, if (p.phone != null) p.phone!]
                                      .join('  ·  '),
                                  style: Theme.of(ctx).textTheme.bodySmall,
                                ),
                              ),
                              if (pending.contains(p.id) || p.userId != null) ...[
                                const SizedBox(height: 6),
                                Wrap(spacing: 6, runSpacing: 6, children: _pills(l, p, pending.contains(p.id))),
                              ],
                            ],
                          ),
                        ),
                        if (capped || filtered.length == _limit)
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(l.showingFirst(_limit), style: Theme.of(context).textTheme.bodySmall),
                          ),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _pills(AppLocalizations l, Patient p, bool pendingSend) => [
        if (pendingSend)
          StatusPill(label: l.pendingSendBadge, color: ClimoraColors.warning, icon: Icons.cloud_upload_rounded),
        if (p.userId != null)
          StatusPill(label: l.hasAccountBadge, color: ClimoraColors.darkTeal, icon: Icons.smartphone_rounded),
      ];
}
