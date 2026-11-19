// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'CLIMORA';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle =>
      'Use your email and password to manage the clinic.';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get invalidCredentials =>
      'The email or password is incorrect. Check them and try again.';

  @override
  String get networkError =>
      'Could not reach the server. Check your connection and try again.';

  @override
  String get retry => 'Retry';

  @override
  String get offline =>
      'You are offline. Working with data saved on this device.';

  @override
  String get more => 'More';

  @override
  String get loading => 'Loading';

  @override
  String get noAccessTitle => 'Your account has no active clinic';

  @override
  String get noAccessBody =>
      'You signed in, but there is no active membership for your account. Ask the hospital admin to activate it.';

  @override
  String get sessionErrorTitle => 'Could not load your permissions';

  @override
  String get switchRole => 'Switch role';

  @override
  String get switchClinic => 'Switch clinic';

  @override
  String get roleOrgAdmin => 'Hospital admin';

  @override
  String get roleDoctor => 'Doctor';

  @override
  String get roleSecretary => 'Secretary';

  @override
  String get navOverview => 'Overview';

  @override
  String get navClinics => 'Clinics';

  @override
  String get navTeam => 'Team';

  @override
  String get navImport => 'Excel import';

  @override
  String get navAudit => 'Audit log';

  @override
  String get navSettings => 'Settings';

  @override
  String get navToday => 'Today';

  @override
  String get navCalendar => 'Booking & calendar';

  @override
  String get navReception => 'Reception & queue';

  @override
  String get navPatients => 'Patients';

  @override
  String get navPayments => 'Payments';

  @override
  String get navAppointments => 'Appointments';

  @override
  String get comingSoonTitle => 'This screen is being built';

  @override
  String get comingSoonBody =>
      'It will appear here in an upcoming build phase.';

  @override
  String get demoDataNotice =>
      'Demo data for design preview only. Not connected to the database yet.';

  @override
  String get todayLoadError => 'Could not load today\'s data';

  @override
  String get nextPatientLabel => 'Next patient';

  @override
  String get nextPatientNone => 'No patients waiting right now';

  @override
  String waitingSince(int minutes) {
    return 'Waiting for $minutes min';
  }

  @override
  String get kpiAppointments => 'Today\'s appointments';

  @override
  String get kpiWaiting => 'Waiting';

  @override
  String get kpiCompleted => 'Completed';

  @override
  String get kpiAvgWait => 'Average wait';

  @override
  String get kpiCancelled => 'Cancelled & no-show';

  @override
  String get kpiCollected => 'Collected today';

  @override
  String get minutesUnit => 'min';

  @override
  String get currencyEgp => 'EGP';

  @override
  String get liveQueue => 'Today\'s queue';

  @override
  String get queueEmptyTitle => 'No appointments today';

  @override
  String get queueEmptyBody =>
      'Clinic appointments will appear here as soon as they are booked.';

  @override
  String get colNumber => '#';

  @override
  String get colPatient => 'Patient';

  @override
  String get colTime => 'Time';

  @override
  String get colType => 'Type';

  @override
  String get colStatus => 'Status';

  @override
  String get statusBooked => 'Booked';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusCheckedIn => 'Checked in';

  @override
  String get statusInConsultation => 'In consultation';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusNoShow => 'No-show';

  @override
  String get syncTooltip => 'Sync now';

  @override
  String get syncing => 'Syncing…';

  @override
  String get syncFailed => 'Sync failed. We will retry automatically.';

  @override
  String get syncNever => 'Not synced yet';

  @override
  String syncLast(String time) {
    return 'Last sync: $time';
  }

  @override
  String pendingChanges(int count) {
    return '$count changes waiting to send';
  }

  @override
  String needsAttention(int count) {
    return '$count need your attention';
  }

  @override
  String get emptyTodayTitle => 'No appointments today';

  @override
  String get localDbError => 'Could not open the local database';

  @override
  String get navAccounts => 'Accounts';

  @override
  String accountsSubtitle(int count) {
    return '$count accounts';
  }

  @override
  String get accountsListTitle => 'Accounts list';

  @override
  String get accountsLoadError => 'Could not load new accounts';

  @override
  String get onlineOnlyNote => 'This screen needs an internet connection.';

  @override
  String get accountsEmptyTitle => 'No accounts yet';

  @override
  String get accountsEmptyBody =>
      'Patient and team accounts will appear here as soon as they register.';

  @override
  String get accountsNoMatch => 'No accounts match your search';

  @override
  String get searchAccountsHint => 'Search by name, phone or email';

  @override
  String get refresh => 'Refresh';

  @override
  String get colAccountName => 'Name';

  @override
  String get colPhone => 'Phone';

  @override
  String get colEmail => 'Email';

  @override
  String get colCreated => 'Signed up';

  @override
  String get colActions => 'Action';

  @override
  String get linkExisting => 'Link to existing file';

  @override
  String get createNew => 'Assign a new file number';

  @override
  String get cancel => 'Cancel';

  @override
  String get linkDialogTitle => 'Link account to a patient file';

  @override
  String get linkSearchHint => 'Search by file number, name or phone';

  @override
  String get linkSearchHintExact =>
      'Enter the full file number or phone number';

  @override
  String get linkSearchPrompt => 'Type at least 2 characters to search.';

  @override
  String get linkNoResults => 'No matching files.';

  @override
  String get linkConfirm => 'Link';

  @override
  String get noFileNumber => 'No file number';

  @override
  String get linkSuccess => 'Account linked to the file.';

  @override
  String get createSuccess => 'The account now has its file number.';

  @override
  String get failPatientUnavailable =>
      'This file cannot be linked: it is linked to another account or does not exist.';

  @override
  String get failDuplicateFile =>
      'This file number belongs to another patient.';

  @override
  String get failForbidden => 'You do not have permission for this action.';

  @override
  String get failOffline =>
      'Could not reach the server. This action needs internet.';

  @override
  String get failUnknown => 'Something went wrong. Please try again.';

  @override
  String get loginWelcome => 'Welcome back';

  @override
  String get loginHelp =>
      'Sign in with your account to continue working in the clinic.';

  @override
  String get taglineLine1 => 'Your Clinic.';

  @override
  String get taglineLine2 => 'Smarter.';

  @override
  String get taglineBody =>
      'A complete clinic management platform: from booking to patient follow-up, fast and secure, and it keeps working when the internet drops.';

  @override
  String get featAppointments => 'Smart appointments';

  @override
  String get featPatients => 'Patient management';

  @override
  String get featRecords => 'Medical records';

  @override
  String get featPrescriptions => 'Prescriptions';

  @override
  String get featReports => 'Insightful reports';

  @override
  String get accountsByAdminTitle => 'Don\'t have an account?';

  @override
  String get accountsByAdminBody =>
      'Team accounts are created by the hospital admin. Ask them to invite you.';

  @override
  String get secureConnection => 'Encrypted, secure connection';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get switchLanguage => 'Change language';

  @override
  String get filterAll => 'All';

  @override
  String get filterUnlinked => 'Unlinked';

  @override
  String get filterSuspended => 'Suspended';

  @override
  String get colFile => 'File no.';

  @override
  String get colLastSignIn => 'Last sign-in';

  @override
  String get neverSignedIn => 'Never signed in';

  @override
  String get viewDetails => 'Details';

  @override
  String get loadMore => 'Load more';

  @override
  String get accStatusActive => 'Active';

  @override
  String get accStatusSuspended => 'Suspended';

  @override
  String get linkedBadge => 'Linked to a file';

  @override
  String get unlinkedBadge => 'Unlinked';

  @override
  String get linkDialogHint =>
      'Appointments the patient booked are merged into the existing file, then their temporary record is removed.';

  @override
  String get fileNumberDialogTitle => 'Assign a new file number';

  @override
  String fileNumberDialogBody(String name) {
    return 'The number will be recorded on $name\'s current record and linked to it.';
  }

  @override
  String get fileNumberLabel => 'File number';

  @override
  String get createFileConfirm => 'Assign number';

  @override
  String get accountDetailsTitle => 'Account details';

  @override
  String get accountNotLoaded => 'Could not show the account details';

  @override
  String get backToList => 'Back to the list';

  @override
  String get back => 'Back';

  @override
  String get sectionAccount => 'Account information';

  @override
  String get labelRoles => 'Role';

  @override
  String get rolePatient => 'Patient';

  @override
  String get sectionFile => 'Medical file';

  @override
  String get unlinkedNote =>
      'This account has no file number yet. The patient can book, but without a file number.';

  @override
  String get sectionManage => 'Manage account';

  @override
  String get orgAdminOnlyNote =>
      'Only the hospital admin can suspend or activate accounts.';

  @override
  String get cannotSuspendSelfNote => 'You cannot suspend your own account.';

  @override
  String get suspendAccount => 'Suspend account';

  @override
  String get activateAccount => 'Activate account';

  @override
  String get suspendedNoReason => 'This account is suspended.';

  @override
  String suspendedWithReason(String reason) {
    return 'This account is suspended. Reason: $reason';
  }

  @override
  String suspendDialogTitle(String name) {
    return 'Suspend $name\'s account?';
  }

  @override
  String get suspendDialogBody =>
      'The account will be blocked from all data immediately, and its owner will see that it is suspended. You can reactivate it later.';

  @override
  String get reasonOptional => 'Reason for suspension (optional)';

  @override
  String get confirmSuspend => 'Suspend account';

  @override
  String activateDialogTitle(String name) {
    return 'Activate $name\'s account?';
  }

  @override
  String get activateDialogBody => 'The account will work again immediately.';

  @override
  String get confirmActivate => 'Activate account';

  @override
  String get suspendSuccess => 'Account suspended.';

  @override
  String get activateSuccess => 'Account activated.';

  @override
  String patientsSubtitle(int count) {
    return '$count patients';
  }

  @override
  String get patientsListTitle => 'Patient files';

  @override
  String get searchPatientsHint => 'Search by name, phone or file number';

  @override
  String get newPatient => 'New patient';

  @override
  String get patientsEmptyTitle => 'No patients yet';

  @override
  String get patientsEmptyBody =>
      'Start by adding the first patient, or import an Excel file from the admin panel.';

  @override
  String get patientsNoMatch => 'No patients match your search';

  @override
  String showingFirst(int count) {
    return 'Showing the first $count results. Narrow your search for more precise results.';
  }

  @override
  String get pendingSendBadge => 'Not sent yet';

  @override
  String get hasAccountBadge => 'Has an account';

  @override
  String get patientSaved =>
      'Patient saved on this device. It will be sent to the server when a connection is available.';

  @override
  String get patientFormTitle => 'New patient';

  @override
  String get patientNameLabel => 'Full name';

  @override
  String get patientPhoneLabel => 'Phone number';

  @override
  String get patientFileOptional => 'File number (optional)';

  @override
  String get birthDateLabel => 'Date of birth (year-month-day)';

  @override
  String get genderLabel => 'Gender';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderMale => 'Male';

  @override
  String get addressLabel => 'Address';

  @override
  String get emergencyNameLabel => 'Emergency contact name';

  @override
  String get emergencyPhoneLabel => 'Emergency contact phone';

  @override
  String get savePatient => 'Save';

  @override
  String get phoneLandlineWarning =>
      'Not a mobile number. It will be saved as entered.';

  @override
  String get issueInvalidName => 'Enter a name of at least 2 characters.';

  @override
  String get issueInvalidPhone =>
      'Invalid mobile number. It starts with 010, 011, 012 or 015 and has 11 digits.';

  @override
  String get issueInvalidEmergencyPhone =>
      'The emergency phone number is invalid.';

  @override
  String get issueDuplicateFile =>
      'This file number belongs to another patient.';

  @override
  String get issueFutureBirth => 'Date of birth cannot be in the future.';

  @override
  String get issueInvalidBirth => 'Enter the date as 2001-04-23 or 23/04/2001.';

  @override
  String get duplicateTitle => 'A patient with the same name and phone exists';

  @override
  String duplicateBody(String name, String file) {
    return '$name (file $file). Create a new file anyway?';
  }

  @override
  String get createAnyway => 'Create anyway';

  @override
  String get patientDetailsTitle => 'Patient file';

  @override
  String get labelBirth => 'Date of birth';

  @override
  String get close => 'Close';

  @override
  String get attentionTitle => 'Needs your attention';

  @override
  String get attentionBody =>
      'The server did not accept these changes. Review them, then retry or discard.';

  @override
  String get attentionEmpty => 'No changes need your attention.';

  @override
  String get errDuplicate =>
      'Duplicate data on the server, such as a file number already in use.';

  @override
  String get errForbidden => 'You do not have permission for this action.';

  @override
  String get errConflict => 'Conflicts with other data on the server.';

  @override
  String get errOther => 'The server rejected this change.';

  @override
  String get discardTitle => 'Discard this change?';

  @override
  String get discardBody =>
      'The patient will be removed from this device and will not be sent to the server.';

  @override
  String get discardChange => 'Discard change';

  @override
  String get fileNumberOptionalLabel => 'File number (optional)';

  @override
  String get fileNumberAutoHint =>
      'Leave empty and the system assigns the next number automatically.';

  @override
  String get failAccountAlreadyLinked =>
      'This account is already linked to a file.';

  @override
  String get failAccountNotFound => 'Account not found.';

  @override
  String get failCannotSuspendSelf => 'You cannot suspend your own account.';

  @override
  String get failInvalidInput => 'The entered data is not valid.';

  @override
  String get whatsappLabel => 'WhatsApp';

  @override
  String get accountSuspendedTitle => 'Your account has been suspended';

  @override
  String get accountSuspendedBody =>
      'The hospital admin suspended this account. Contact them to have it reactivated.';

  @override
  String accountSuspendedReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get errFourParts => 'The name must have four parts (four words).';
}
