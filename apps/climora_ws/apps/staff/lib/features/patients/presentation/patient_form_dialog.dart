import 'package:data/data.dart' show PhoneStatus, normalizeEgyptPhone, parseBirthDate;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:staff/app/providers.dart';
import 'package:staff/features/patients/domain/usecases/create_patient.dart';
import 'package:staff/features/patients/presentation/patients_providers.dart';
import 'package:staff/l10n/app_localizations.dart';

String _issueMessage(AppLocalizations l, PatientIssue i) => switch (i) {
      PatientIssue.invalidName => l.issueInvalidName,
      PatientIssue.invalidPhone => l.issueInvalidPhone,
      PatientIssue.invalidEmergencyPhone => l.issueInvalidEmergencyPhone,
      PatientIssue.duplicateFileNumber => l.issueDuplicateFile,
      PatientIssue.futureBirthDate => l.issueFutureBirth,
    };

/// مريض جديد. يرجع true عند الحفظ (محليًا، والإرسال للخادم بعد ذلك).
Future<bool?> showPatientFormDialog(BuildContext context) =>
    showDialog<bool>(context: context, builder: (_) => const _PatientFormDialog());

class _PatientFormDialog extends ConsumerStatefulWidget {
  const _PatientFormDialog();

  @override
  ConsumerState<_PatientFormDialog> createState() => _PatientFormDialogState();
}

class _PatientFormDialogState extends ConsumerState<_PatientFormDialog> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _file = TextEditingController();
  final _birth = TextEditingController();
  final _address = TextEditingController();
  final _emName = TextEditingController();
  final _emPhone = TextEditingController();
  String? _gender;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _phone, _file, _birth, _address, _emName, _emPhone]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save({bool confirmDuplicate = false}) async {
    final l = AppLocalizations.of(context);
    final ctx = ref.read(activeContextProvider);
    final userId = ref.read(sessionUserIdProvider);
    if (ctx == null || userId == null) return;

    DateTime? birth;
    if (_birth.text.trim().isNotEmpty) {
      birth = parseBirthDate(_birth.text);
      if (birth == null) {
        setState(() => _error = l.issueInvalidBirth);
        return;
      }
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    final result = await ref.read(createPatientProvider)(
      orgId: ctx.orgId, // يؤخذ دائمًا من العضوية، لتطابق org_id مع العيادة
      createdBy: userId,
      fullName: _name.text,
      phone: _phone.text,
      fileNumber: _file.text,
      birthDate: birth,
      gender: _gender,
      address: _address.text,
      emergencyContactName: _emName.text,
      emergencyContactPhone: _emPhone.text,
      confirmDuplicate: confirmDuplicate,
    );
    if (!mounted) return;

    switch (result) {
      case PatientCreated():
        Navigator.of(context).pop(true);
      case PatientRejected(:final issue):
        setState(() {
          _saving = false;
          _error = _issueMessage(l, issue);
        });
      case PatientNeedsConfirmation(:final existing):
        setState(() => _saving = false);
        final go = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            icon: const Icon(Icons.people_alt_rounded, color: ClimoraColors.warning, size: 32),
            title: Text(l.duplicateTitle),
            content: Text(l.duplicateBody(existing.fullName, existing.fileNumber ?? l.noFileNumber)),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.cancel)),
              FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(l.createAnyway)),
            ],
          ),
        );
        if (go == true && mounted) await _save(confirmDuplicate: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final landline = normalizeEgyptPhone(_phone.text).status == PhoneStatus.landlineWarning;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 720),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(l.patientFormTitle, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _name,
                      enabled: !_saving,
                      autofocus: true,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(labelText: l.patientNameLabel),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _phone,
                      enabled: !_saving,
                      keyboardType: TextInputType.phone,
                      textDirection: TextDirection.ltr,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: l.patientPhoneLabel,
                        helperText: landline ? l.phoneLandlineWarning : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _file,
                      enabled: !_saving,
                      textDirection: TextDirection.ltr,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(labelText: l.patientFileOptional),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _birth,
                      enabled: !_saving,
                      keyboardType: TextInputType.datetime,
                      textDirection: TextDirection.ltr,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: l.birthDateLabel,
                        hintText: '2001-04-23',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(l.genderLabel, style: t.bodyMedium),
                    ),
                    const SizedBox(height: 6),
                    SegmentedButton<String>(
                      emptySelectionAllowed: true,
                      selected: _gender == null ? <String>{} : {_gender!},
                      onSelectionChanged: _saving
                          ? null
                          : (s) => setState(() => _gender = s.isEmpty ? null : s.first),
                      segments: [
                        ButtonSegment(value: 'female', label: Text(l.genderFemale)),
                        ButtonSegment(value: 'male', label: Text(l.genderMale)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _address,
                      enabled: !_saving,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(labelText: l.addressLabel),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _emName,
                      enabled: !_saving,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(labelText: l.emergencyNameLabel),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _emPhone,
                      enabled: !_saving,
                      keyboardType: TextInputType.phone,
                      textDirection: TextDirection.ltr,
                      onSubmitted: (_) => _save(),
                      decoration: InputDecoration(labelText: l.emergencyPhoneLabel),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Semantics(
                        liveRegion: true,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.error_outline_rounded, size: 20, color: ClimoraColors.danger),
                            const SizedBox(width: 8),
                            Expanded(child: Text(_error!, style: t.bodyMedium)),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _saving ? null : () => Navigator.of(context).pop(false),
                    child: Text(l.cancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(l.savePatient),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
