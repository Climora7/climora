import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/common.dart';
import '../../l10n/strings.dart';

/// Medical record (visits, prescriptions, results). Data screens come with the next design.
class RecordsTab extends ConsumerWidget {
  const RecordsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patient = ref.watch(myPatientProvider).valueOrNull;
    final linked = ((patient?['file_number'] ?? '') as String).isNotEmpty;

    return SafeArea(
      bottom: false,
      child: PageFrame(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            const Text(S.recordsTitle,
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: CColors.navy)),
            const SizedBox(height: 16),
            if (linked)
              SurfaceCard(
                child: Row(
                  children: [
                    const Icon(Icons.verified_rounded, color: CColors.tealDark),
                    const SizedBox(width: 10),
                    Text('${S.fileLinked} ${patient!['file_number']}',
                        style: const TextStyle(fontWeight: FontWeight.w700, color: CColors.navy)),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: CColors.mint, borderRadius: BorderRadius.circular(16)),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, size: 20, color: CColors.tealDark),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(S.recordsLinkHint,
                          style: TextStyle(fontSize: 13, height: 1.7, color: CColors.text)),
                    ),
                  ],
                ),
              ),
            const EmptyState(
              icon: Icons.description_outlined,
              title: S.recordsEmpty,
              body: S.recordsEmptyBody,
            ),
          ],
        ),
      ),
    );
  }
}
