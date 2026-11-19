import 'package:data/data.dart' show AppointmentStatus;
import 'package:flutter/material.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:staff/l10n/app_localizations.dart';

class StatusStyle {
  const StatusStyle(this.label, this.color, this.icon);
  final String label;
  final Color color;
  final IconData icon;
}

/// لون + أيقونة + نص لكل حالة (لا اعتماد على اللون وحده).
StatusStyle statusStyleOf(AppLocalizations l, AppointmentStatus s) => switch (s) {
      AppointmentStatus.booked => StatusStyle(l.statusBooked, ClimoraColors.statusBooked, Icons.schedule_rounded),
      AppointmentStatus.confirmed => StatusStyle(l.statusConfirmed, ClimoraColors.statusConfirmed, Icons.check_circle_outline_rounded),
      AppointmentStatus.checkedIn => StatusStyle(l.statusCheckedIn, ClimoraColors.statusCheckedIn, Icons.how_to_reg_rounded),
      AppointmentStatus.inConsultation => StatusStyle(l.statusInConsultation, ClimoraColors.statusInConsultation, Icons.medical_services_rounded),
      AppointmentStatus.completed => StatusStyle(l.statusCompleted, ClimoraColors.statusCompleted, Icons.task_alt_rounded),
      AppointmentStatus.cancelled => StatusStyle(l.statusCancelled, ClimoraColors.statusCancelled, Icons.cancel_outlined),
      AppointmentStatus.noShow => StatusStyle(l.statusNoShow, ClimoraColors.statusNoShow, Icons.person_off_rounded),
    };
