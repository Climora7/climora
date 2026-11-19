import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/colors.dart';
import '../../core/util/formatters.dart';
import '../../core/widgets/common.dart';
import '../../l10n/strings.dart';

/// Notifications tab (marking as read happens when the user leaves the tab, see MainShell).
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(notificationsProvider);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(S.notifications,
            style: TextStyle(fontWeight: FontWeight.w700, color: CColors.navy)),
      ),
      body: PageFrame(
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator(color: CColors.tealDark)),
          error: (_, __) => LoadError(onRetry: () => ref.invalidate(notificationsProvider)),
          data: (rows) {
            if (rows.isEmpty) {
              return const EmptyState(icon: Icons.notifications_none_rounded, title: S.noNotifications);
            }
            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: rows.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final n = rows[i];
                final unread = n['status'] != 'read';
                final t = parseUtcToLocal(n['created_at']);
                return SurfaceCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                            color: unread ? CColors.tealDark : CColors.mint,
                            borderRadius: BorderRadius.circular(13)),
                        child: Icon(Icons.notifications_rounded,
                            size: 22, color: unread ? Colors.white : CColors.tealDark),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${n['title']}',
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w700, color: CColors.navy)),
                            if ((n['body'] ?? '') != '') ...[
                              const SizedBox(height: 4),
                              Text('${n['body']}',
                                  style: const TextStyle(fontSize: 13.5, height: 1.6, color: CColors.muted)),
                            ],
                            const SizedBox(height: 6),
                            Text('${formatDay(t)} · ${formatTime(t)}',
                                style: const TextStyle(fontSize: 12, color: Color(0xFF8499A8))),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
