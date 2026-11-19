import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:kit_ui/kit_ui.dart';
import 'package:staff/features/accounts/domain/entities/accounts_entities.dart';
import 'package:staff/l10n/app_localizations.dart';

export 'package:staff/shared/info_row.dart';

String formatDate(BuildContext context, DateTime d) => toWesternDigits(
      DateFormat('d MMM yyyy', Localizations.localeOf(context).toString()).format(d),
    );

String roleLabel(AppLocalizations l, String role) => switch (role) {
      'org_admin' => l.roleOrgAdmin,
      'doctor' => l.roleDoctor,
      'secretary' => l.roleSecretary,
      _ => role,
    };

/// شارات الحالة: كل واحدة بنص وأيقونة (لا اعتماد على اللون وحده).
List<Widget> accountPills(AppLocalizations l, AccountSummary a) => [
      a.isSuspended
          ? StatusPill(label: l.accStatusSuspended, color: ClimoraColors.danger, icon: Icons.block_rounded)
          : StatusPill(label: l.accStatusActive, color: ClimoraColors.success, icon: Icons.check_circle_rounded),
      if (a.isStaff)
        for (final r in a.roles)
          StatusPill(label: roleLabel(l, r), color: ClimoraColors.deepNavy, icon: Icons.badge_rounded)
      else if (a.isLinked)
        StatusPill(label: l.linkedBadge, color: ClimoraColors.darkTeal, icon: Icons.link_rounded)
      else
        StatusPill(label: l.unlinkedBadge, color: ClimoraColors.warning, icon: Icons.link_off_rounded),
    ];
