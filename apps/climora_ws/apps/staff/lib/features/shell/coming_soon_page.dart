import 'package:flutter/material.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:staff/l10n/app_localizations.dart';

/// بديل مؤقت للشاشات التي لم تُبنَ بعد (حالة فراغ حقيقية، لا شاشة بيضاء).
class ComingSoonPage extends StatelessWidget {
  const ComingSoonPage({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return EmptyState(
      icon: Icons.construction_rounded,
      title: '$title — ${l.comingSoonTitle}',
      message: l.comingSoonBody,
    );
  }
}
