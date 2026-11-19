import 'package:flutter/material.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:staff/features/today/domain/entities/queue_item.dart';
import 'package:staff/l10n/app_localizations.dart';

/// العنصر المميز في الشاشة: من التالي في الدور ومنذ متى ينتظر.
class NextPatientCard extends StatelessWidget {
  const NextPatientCard({super.key, required this.item, required this.waitingMinutes});
  final QueueItem? item;
  final int waitingMinutes;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final it = item;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(ClimoraTheme.cardRadius),
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [ClimoraColors.deepNavy, Color(0xFF1B5160)],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ClimoraColors.darkTeal,
              borderRadius: BorderRadius.circular(14),
            ),
            child: it == null
                ? const Icon(Icons.hourglass_empty_rounded, color: Colors.white)
                : Text(
                    '${it.queueNumber ?? '–'}',
                    style: t.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.nextPatientLabel,
                  style: t.labelLarge?.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 2),
                Text(
                  it?.patientName ?? l.nextPatientNone,
                  style: t.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (it != null)
                  Text(
                    '${l.waitingSince(waitingMinutes)} · ${it.typeName}',
                    style: t.bodyMedium?.copyWith(color: Colors.white70),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
