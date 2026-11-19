import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backdrop/climora_backdrop.dart';
import '../../core/providers.dart';
import '../../core/theme/colors.dart';
import '../../core/util/formatters.dart';
import '../../core/widgets/common.dart';
import '../../l10n/strings.dart';

void _soon(BuildContext context) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(const SnackBar(content: Text(S.comingSoon)));

class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).valueOrNull;
    final name = ((profile?['full_name'] ?? '') as String).trim();
    final first = name.isEmpty ? '' : name.split(RegExp(r'\s+')).first;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: CColors.tealDark,
        onRefresh: () async {
          ref.invalidate(appointmentsProvider);
          ref.invalidate(clinicsProvider);
          ref.invalidate(notificationsProvider);
          ref.invalidate(profileProvider);
          await ref.read(appointmentsProvider.future).catchError((_) => <Map<String, dynamic>>[]);
        },
        child: PageFrame(
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              _Header(name: name, first: first),
              const SizedBox(height: 20),
              const _HeroCard(),
              const SizedBox(height: 26),
              const SectionTitle(S.quickServices),
              const SizedBox(height: 12),
              const _QuickServices(),
              const SizedBox(height: 26),
              const SectionTitle(S.clinics),
              const SizedBox(height: 12),
              const _ClinicsList(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.name, required this.first});
  final String name;
  final String first;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref
            .watch(notificationsProvider)
            .valueOrNull
            ?.where((n) => n['status'] != 'read')
            .length ??
        0;
    return Row(
      children: [
        UserAvatar(name: name),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greetingFor(DateTime.now()),
                  style: const TextStyle(fontSize: 13, color: CColors.muted)),
              Text(first.isEmpty ? S.homeHello : first,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: CColors.navy)),
            ],
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: CColors.divider),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => context.go('/notifications'),
                child: const SizedBox(
                  width: 46,
                  height: 46,
                  child: Icon(Icons.notifications_none_rounded, color: CColors.navy),
                ),
              ),
            ),
            if (unread > 0)
              PositionedDirectional(
                top: -4,
                end: -4,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 20),
                  height: 20,
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: CColors.danger,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: CColors.cloud, width: 2),
                  ),
                  child: Text('$unread',
                      style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _HeroCard extends ConsumerWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appts = ref.watch(appointmentsProvider).valueOrNull ?? const [];
    final now = DateTime.now();
    Map<String, dynamic>? next;
    for (final a in appts) {
      final s = parseUtcToLocal(a['starts_at']);
      if (s.isAfter(now) && a['status'] != 'cancelled') {
        next = a;
        break;
      }
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Stack(
        children: [
          const Positioned.fill(child: ClimoraBackdrop(intensity: 0.85)),
          Padding(
            padding: const EdgeInsets.all(22),
            child: next == null ? const _NoAppointment() : _NextAppointment(a: next),
          ),
        ],
      ),
    );
  }
}

class _NoAppointment extends StatelessWidget {
  const _NoAppointment();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(S.noUpcomingTitle,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
        const SizedBox(height: 6),
        const Text(S.noUpcomingBody, style: TextStyle(fontSize: 14, color: Color(0xFFBDEFF4))),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: () => _soon(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text(S.bookNow),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: CColors.navy,
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
        ),
      ],
    );
  }
}

class _NextAppointment extends StatelessWidget {
  const _NextAppointment({required this.a});
  final Map<String, dynamic> a;

  @override
  Widget build(BuildContext context) {
    final s = parseUtcToLocal(a['starts_at']);
    final clinic = (a['clinics']?['name'] ?? '') as String;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Text(S.nextAppointment, style: TextStyle(fontSize: 12, color: Colors.white)),
        ),
        const SizedBox(height: 14),
        Text(clinic.isEmpty ? S.tabAppointments : clinic,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(Icons.event_rounded, size: 18, color: CColors.tealLight),
            const SizedBox(width: 6),
            Text(formatDay(s), style: const TextStyle(fontSize: 14, color: Colors.white)),
            const SizedBox(width: 16),
            const Icon(Icons.schedule_rounded, size: 18, color: CColors.tealLight),
            const SizedBox(width: 6),
            Text(formatTime(s), style: const TextStyle(fontSize: 14, color: Colors.white)),
          ],
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: () => context.go('/appointments'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: const BorderSide(color: Colors.white54),
            minimumSize: const Size(0, 44),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: const Text(S.tabAppointments),
        ),
      ],
    );
  }
}

class _QuickServices extends StatelessWidget {
  const _QuickServices();

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.add_circle_outline_rounded, S.svcBook, () => _soon(context)),
      (Icons.medication_outlined, S.svcRx, () => context.go('/records')),
      (Icons.biotech_outlined, S.svcResults, () => context.go('/records')),
      (Icons.receipt_long_outlined, S.svcPayments, () => _soon(context)),
    ];
    return LayoutBuilder(builder: (context, c) {
      final cols = c.maxWidth >= 480 ? 4 : 2;
      final w = (c.maxWidth - (cols - 1) * 12) / cols;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final it in items)
            SizedBox(
              width: w,
              child: SurfaceCard(
                onTap: it.$3,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration:
                          BoxDecoration(color: CColors.mint, borderRadius: BorderRadius.circular(13)),
                      child: Icon(it.$1, color: CColors.tealDark),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(it.$2,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600, color: CColors.navy)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    });
  }
}

class _ClinicsList extends ConsumerWidget {
  const _ClinicsList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clinics = ref.watch(clinicsProvider);
    return clinics.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator(color: CColors.tealDark)),
      ),
      error: (_, __) => LoadError(onRetry: () => ref.invalidate(clinicsProvider)),
      data: (rows) {
        if (rows.isEmpty) {
          return const EmptyState(icon: Icons.local_hospital_outlined, title: S.noClinics);
        }
        return Column(
          children: [
            for (final c in rows) ...[
              SurfaceCard(
                onTap: () => _soon(context),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [CColors.teal, CColors.tealDark],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.medical_services_rounded, color: Colors.white),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${c['name']}',
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w700, color: CColors.navy)),
                          if ((c['room_label'] ?? '') != '')
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text('${c['room_label']}',
                                  style: const TextStyle(fontSize: 13, color: CColors.muted)),
                            ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_left_rounded, color: CColors.muted),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        );
      },
    );
  }
}
