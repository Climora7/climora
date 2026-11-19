import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/colors.dart';
import '../../core/util/formatters.dart';
import '../../core/widgets/common.dart';
import '../../l10n/strings.dart';

class AppointmentsTab extends ConsumerStatefulWidget {
  const AppointmentsTab({super.key});

  @override
  ConsumerState<AppointmentsTab> createState() => _AppointmentsTabState();
}

class _AppointmentsTabState extends ConsumerState<AppointmentsTab> {
  bool _upcoming = true;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(appointmentsProvider);
    return SafeArea(
      bottom: false,
      child: PageFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 14),
              child: Text(S.tabAppointments,
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: CColors.navy)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: true, label: Text(S.upcoming)),
                  ButtonSegment(value: false, label: Text(S.past)),
                ],
                selected: {_upcoming},
                onSelectionChanged: (s) => setState(() => _upcoming = s.first),
                style: SegmentedButton.styleFrom(
                  backgroundColor: Colors.white,
                  selectedBackgroundColor: CColors.mint,
                  selectedForegroundColor: CColors.tealDark,
                  foregroundColor: CColors.muted,
                  side: const BorderSide(color: CColors.divider),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: RefreshIndicator(
                color: CColors.tealDark,
                onRefresh: () async {
                  ref.invalidate(appointmentsProvider);
                  await ref.read(appointmentsProvider.future).catchError((_) => <Map<String, dynamic>>[]);
                },
                child: async.when(
                  loading: () => const Center(child: CircularProgressIndicator(color: CColors.tealDark)),
                  error: (_, __) => ListView(children: [LoadError(onRetry: () => ref.invalidate(appointmentsProvider))]),
                  data: (rows) {
                    final now = DateTime.now();
                    final list = rows.where((a) {
                      final s = parseUtcToLocal(a['starts_at']);
                      return _upcoming ? s.isAfter(now) && a['status'] != 'cancelled' : !(s.isAfter(now) && a['status'] != 'cancelled');
                    }).toList();
                    if (!_upcoming) list.sort((a, b) => '${b['starts_at']}'.compareTo('${a['starts_at']}'));
                    if (list.isEmpty) {
                      return ListView(children: const [
                        EmptyState(
                          icon: Icons.event_available_outlined,
                          title: S.noAppointments,
                          body: S.noAppointmentsBody,
                        ),
                      ]);
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => _AppointmentCard(a: list[i]),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({required this.a});
  final Map<String, dynamic> a;

  (String, Color, Color) get _status => switch ('${a['status']}') {
        'booked' => (S.statusBooked, CColors.mint, CColors.tealDark),
        'cancelled' => (S.statusCancelled, CColors.dangerBg, CColors.danger),
        'completed' => (S.statusDone, const Color(0xFFE6EEF5), CColors.navy),
        'checked_in' => (S.statusCheckedIn, CColors.mint, CColors.tealDark),
        'no_show' => (S.statusNoShow, CColors.dangerBg, CColors.danger),
        final other => (other, const Color(0xFFE6EEF5), CColors.navy),
      };

  @override
  Widget build(BuildContext context) {
    final s = parseUtcToLocal(a['starts_at']);
    final clinic = (a['clinics']?['name'] ?? '') as String;
    final (label, bg, fg) = _status;
    return SurfaceCard(
      child: Row(
        children: [
          Container(
            width: 58,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(color: CColors.mint, borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                Text('${s.day}',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: CColors.navy)),
                Text(formatDay(s).split(' ').last,
                    style: const TextStyle(fontSize: 12, color: CColors.tealDark)),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(clinic.isEmpty ? S.tabAppointments : clinic,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: CColors.navy)),
                const SizedBox(height: 4),
                Text('${formatDay(s).split(' ').first} · ${formatTime(s)}',
                    style: const TextStyle(fontSize: 13, color: CColors.muted)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
            child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg)),
          ),
        ],
      ),
    );
  }
}
