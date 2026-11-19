import 'package:staff/features/accounts/domain/entities/accounts_entities.dart';
import 'package:staff/l10n/app_localizations.dart';

String actionFailureMessage(AppLocalizations l, ActionFailure f) => switch (f) {
      ActionFailure.patientUnavailable => l.failPatientUnavailable,
      ActionFailure.accountAlreadyLinked => l.failAccountAlreadyLinked,
      ActionFailure.duplicateFileNumber => l.failDuplicateFile,
      ActionFailure.accountNotFound => l.failAccountNotFound,
      ActionFailure.cannotSuspendSelf => l.failCannotSuspendSelf,
      ActionFailure.forbidden => l.failForbidden,
      ActionFailure.invalidInput => l.failInvalidInput,
      ActionFailure.offline => l.failOffline,
      ActionFailure.unknown => l.failUnknown,
    };
