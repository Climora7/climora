import 'package:flutter/material.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:staff/features/accounts/presentation/account_widgets.dart' show formatDate;
import 'package:staff/features/patients/domain/entities/patient.dart';
import 'package:staff/l10n/app_localizations.dart';
import 'package:staff/shared/info_row.dart';

Future<void> showPatientDetails(BuildContext context, Patient p) => showDialog<void>(
      context: context,
      builder: (_) => _PatientDetailsDialog(patient: p),
    );

class _PatientDetailsDialog extends StatelessWidget {
  const _PatientDetailsDialog({required this.patient});
  final Patient patient;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final p = patient;
    final gender = switch (p.gender) {
      'female' => l.genderFemale,
      'male' => l.genderMale,
      _ => '—',
    };

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.patientDetailsTitle, style: t.bodyMedium),
              Text(p.fullName, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: ClimoraColors.deepNavy)),
              const SizedBox(height: 8),
              InfoRow(label: l.fileNumberLabel, value: p.fileNumber ?? l.noFileNumber, ltr: true),
              InfoRow(label: l.colPhone, value: p.phone ?? '—', ltr: true),
              InfoRow(label: l.labelBirth, value: p.birthDate == null ? '—' : formatDate(context, p.birthDate!)),
              InfoRow(label: l.genderLabel, value: gender),
              InfoRow(label: l.addressLabel, value: p.address ?? '—'),
              InfoRow(label: l.emergencyNameLabel, value: p.emergencyContactName ?? '—'),
              InfoRow(label: l.emergencyPhoneLabel, value: p.emergencyContactPhone ?? '—', ltr: true),
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.close)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
