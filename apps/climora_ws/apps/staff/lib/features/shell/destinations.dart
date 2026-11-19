import 'package:data/data.dart';
import 'package:flutter/material.dart';
import 'package:staff/l10n/app_localizations.dart';

class StaffDestination {
  const StaffDestination({
    required this.role,
    required this.path,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final AppRole role;
  final String path;
  final IconData icon;
  final IconData selectedIcon;
  final String Function(AppLocalizations) label;
}

String rolePrefix(AppRole r) => switch (r) {
      AppRole.orgAdmin => 'admin',
      AppRole.doctor => 'doctor',
      AppRole.secretary => 'secretary',
    };

/// قوائم كل دور (القسم 3). السكرتارية 5 عناصر لتناسب الشريط السفلي.
final List<StaffDestination> staffDestinations = [
  // الإدارة
  StaffDestination(role: AppRole.orgAdmin, path: '/admin/overview', icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard_rounded, label: (l) => l.navOverview),
  StaffDestination(role: AppRole.orgAdmin, path: '/admin/clinics', icon: Icons.local_hospital_outlined, selectedIcon: Icons.local_hospital_rounded, label: (l) => l.navClinics),
  StaffDestination(role: AppRole.orgAdmin, path: '/admin/team', icon: Icons.groups_outlined, selectedIcon: Icons.groups_rounded, label: (l) => l.navTeam),
  StaffDestination(role: AppRole.orgAdmin, path: '/admin/accounts', icon: Icons.person_add_alt_1_outlined, selectedIcon: Icons.person_add_alt_1_rounded, label: (l) => l.navAccounts),
  StaffDestination(role: AppRole.orgAdmin, path: '/admin/import', icon: Icons.upload_file_outlined, selectedIcon: Icons.upload_file_rounded, label: (l) => l.navImport),
  StaffDestination(role: AppRole.orgAdmin, path: '/admin/audit', icon: Icons.fact_check_outlined, selectedIcon: Icons.fact_check_rounded, label: (l) => l.navAudit),
  StaffDestination(role: AppRole.orgAdmin, path: '/admin/settings', icon: Icons.settings_outlined, selectedIcon: Icons.settings_rounded, label: (l) => l.navSettings),
  // السكرتارية
  StaffDestination(role: AppRole.secretary, path: '/secretary/today', icon: Icons.today_outlined, selectedIcon: Icons.today_rounded, label: (l) => l.navToday),
  StaffDestination(role: AppRole.secretary, path: '/secretary/calendar', icon: Icons.calendar_month_outlined, selectedIcon: Icons.calendar_month_rounded, label: (l) => l.navCalendar),
  StaffDestination(role: AppRole.secretary, path: '/secretary/reception', icon: Icons.meeting_room_outlined, selectedIcon: Icons.meeting_room_rounded, label: (l) => l.navReception),
  StaffDestination(role: AppRole.secretary, path: '/secretary/patients', icon: Icons.people_outline_rounded, selectedIcon: Icons.people_rounded, label: (l) => l.navPatients),
  StaffDestination(role: AppRole.secretary, path: '/secretary/accounts', icon: Icons.person_add_alt_1_outlined, selectedIcon: Icons.person_add_alt_1_rounded, label: (l) => l.navAccounts),
  StaffDestination(role: AppRole.secretary, path: '/secretary/payments', icon: Icons.payments_outlined, selectedIcon: Icons.payments_rounded, label: (l) => l.navPayments),
  // الطبيب
  StaffDestination(role: AppRole.doctor, path: '/doctor/today', icon: Icons.today_outlined, selectedIcon: Icons.today_rounded, label: (l) => l.navToday),
  StaffDestination(role: AppRole.doctor, path: '/doctor/patients', icon: Icons.people_outline_rounded, selectedIcon: Icons.people_rounded, label: (l) => l.navPatients),
  StaffDestination(role: AppRole.doctor, path: '/doctor/appointments', icon: Icons.event_note_outlined, selectedIcon: Icons.event_note_rounded, label: (l) => l.navAppointments),
];

List<StaffDestination> destinationsFor(AppRole role) =>
    staffDestinations.where((d) => d.role == role).toList(growable: false);

String homePathFor(AppRole role) => destinationsFor(role).first.path;
