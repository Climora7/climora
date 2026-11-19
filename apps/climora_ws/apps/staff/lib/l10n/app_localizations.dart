import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'CLIMORA'**
  String get appName;

  /// No description provided for @loginTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'ادخل ببريدك وكلمة المرور لإدارة العيادة.'**
  String get loginSubtitle;

  /// No description provided for @email.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get email;

  /// No description provided for @password.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get signOut;

  /// No description provided for @fieldRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get fieldRequired;

  /// No description provided for @invalidCredentials.
  ///
  /// In ar, this message translates to:
  /// **'البريد أو كلمة المرور غير صحيحين. راجعهما وحاول مرة أخرى.'**
  String get invalidCredentials;

  /// No description provided for @networkError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال بالخادم. تأكد من الإنترنت وأعد المحاولة.'**
  String get networkError;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @offline.
  ///
  /// In ar, this message translates to:
  /// **'أنت غير متصل. تعمل على البيانات المحفوظة على الجهاز.'**
  String get offline;

  /// No description provided for @more.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get more;

  /// No description provided for @loading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل'**
  String get loading;

  /// No description provided for @noAccessTitle.
  ///
  /// In ar, this message translates to:
  /// **'حسابك غير مفعّل لأي عيادة'**
  String get noAccessTitle;

  /// No description provided for @noAccessBody.
  ///
  /// In ar, this message translates to:
  /// **'سجّلت الدخول بنجاح، لكن لا توجد عضوية فعّالة لحسابك. تواصل مع مدير المستشفى لتفعيلها.'**
  String get noAccessBody;

  /// No description provided for @sessionErrorTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل صلاحياتك'**
  String get sessionErrorTitle;

  /// No description provided for @switchRole.
  ///
  /// In ar, this message translates to:
  /// **'تبديل الدور'**
  String get switchRole;

  /// No description provided for @switchClinic.
  ///
  /// In ar, this message translates to:
  /// **'تبديل العيادة'**
  String get switchClinic;

  /// No description provided for @roleOrgAdmin.
  ///
  /// In ar, this message translates to:
  /// **'مدير المستشفى'**
  String get roleOrgAdmin;

  /// No description provided for @roleDoctor.
  ///
  /// In ar, this message translates to:
  /// **'طبيب'**
  String get roleDoctor;

  /// No description provided for @roleSecretary.
  ///
  /// In ar, this message translates to:
  /// **'سكرتارية'**
  String get roleSecretary;

  /// No description provided for @navOverview.
  ///
  /// In ar, this message translates to:
  /// **'نظرة عامة'**
  String get navOverview;

  /// No description provided for @navClinics.
  ///
  /// In ar, this message translates to:
  /// **'العيادات'**
  String get navClinics;

  /// No description provided for @navTeam.
  ///
  /// In ar, this message translates to:
  /// **'الفريق'**
  String get navTeam;

  /// No description provided for @navImport.
  ///
  /// In ar, this message translates to:
  /// **'استيراد Excel'**
  String get navImport;

  /// No description provided for @navAudit.
  ///
  /// In ar, this message translates to:
  /// **'سجل التدقيق'**
  String get navAudit;

  /// No description provided for @navSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get navSettings;

  /// No description provided for @navToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get navToday;

  /// No description provided for @navCalendar.
  ///
  /// In ar, this message translates to:
  /// **'الحجز والتقويم'**
  String get navCalendar;

  /// No description provided for @navReception.
  ///
  /// In ar, this message translates to:
  /// **'الاستقبال والطابور'**
  String get navReception;

  /// No description provided for @navPatients.
  ///
  /// In ar, this message translates to:
  /// **'المرضى'**
  String get navPatients;

  /// No description provided for @navPayments.
  ///
  /// In ar, this message translates to:
  /// **'المدفوعات'**
  String get navPayments;

  /// No description provided for @navAppointments.
  ///
  /// In ar, this message translates to:
  /// **'المواعيد'**
  String get navAppointments;

  /// No description provided for @comingSoonTitle.
  ///
  /// In ar, this message translates to:
  /// **'هذه الشاشة قيد البناء'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonBody.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر هنا بعد المرحلة القادمة من التنفيذ.'**
  String get comingSoonBody;

  /// No description provided for @demoDataNotice.
  ///
  /// In ar, this message translates to:
  /// **'بيانات تجريبية لعرض التصميم فقط، ولم ترتبط بقاعدة البيانات بعد.'**
  String get demoDataNotice;

  /// No description provided for @todayLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل بيانات اليوم'**
  String get todayLoadError;

  /// No description provided for @nextPatientLabel.
  ///
  /// In ar, this message translates to:
  /// **'المريض التالي'**
  String get nextPatientLabel;

  /// No description provided for @nextPatientNone.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مرضى منتظرون الآن'**
  String get nextPatientNone;

  /// No description provided for @waitingSince.
  ///
  /// In ar, this message translates to:
  /// **'ينتظر منذ {minutes} د'**
  String waitingSince(int minutes);

  /// No description provided for @kpiAppointments.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد اليوم'**
  String get kpiAppointments;

  /// No description provided for @kpiWaiting.
  ///
  /// In ar, this message translates to:
  /// **'في الانتظار'**
  String get kpiWaiting;

  /// No description provided for @kpiCompleted.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل كشفهم'**
  String get kpiCompleted;

  /// No description provided for @kpiAvgWait.
  ///
  /// In ar, this message translates to:
  /// **'متوسط الانتظار'**
  String get kpiAvgWait;

  /// No description provided for @kpiCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغي وتغيّب'**
  String get kpiCancelled;

  /// No description provided for @kpiCollected.
  ///
  /// In ar, this message translates to:
  /// **'المحصّل اليوم'**
  String get kpiCollected;

  /// No description provided for @minutesUnit.
  ///
  /// In ar, this message translates to:
  /// **'د'**
  String get minutesUnit;

  /// No description provided for @currencyEgp.
  ///
  /// In ar, this message translates to:
  /// **'ج.م'**
  String get currencyEgp;

  /// No description provided for @liveQueue.
  ///
  /// In ar, this message translates to:
  /// **'طابور اليوم'**
  String get liveQueue;

  /// No description provided for @queueEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مواعيد اليوم'**
  String get queueEmptyTitle;

  /// No description provided for @queueEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر هنا مواعيد العيادة فور حجزها.'**
  String get queueEmptyBody;

  /// No description provided for @colNumber.
  ///
  /// In ar, this message translates to:
  /// **'#'**
  String get colNumber;

  /// No description provided for @colPatient.
  ///
  /// In ar, this message translates to:
  /// **'المريض'**
  String get colPatient;

  /// No description provided for @colTime.
  ///
  /// In ar, this message translates to:
  /// **'الموعد'**
  String get colTime;

  /// No description provided for @colType.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get colType;

  /// No description provided for @colStatus.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get colStatus;

  /// No description provided for @statusBooked.
  ///
  /// In ar, this message translates to:
  /// **'محجوز'**
  String get statusBooked;

  /// No description provided for @statusConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'مؤكد'**
  String get statusConfirmed;

  /// No description provided for @statusCheckedIn.
  ///
  /// In ar, this message translates to:
  /// **'حاضر'**
  String get statusCheckedIn;

  /// No description provided for @statusInConsultation.
  ///
  /// In ar, this message translates to:
  /// **'داخل الكشف'**
  String get statusInConsultation;

  /// No description provided for @statusCompleted.
  ///
  /// In ar, this message translates to:
  /// **'انتهى'**
  String get statusCompleted;

  /// No description provided for @statusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get statusCancelled;

  /// No description provided for @statusNoShow.
  ///
  /// In ar, this message translates to:
  /// **'تغيّب'**
  String get statusNoShow;

  /// No description provided for @syncTooltip.
  ///
  /// In ar, this message translates to:
  /// **'مزامنة الآن'**
  String get syncTooltip;

  /// No description provided for @syncing.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ المزامنة…'**
  String get syncing;

  /// No description provided for @syncFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت المزامنة. سنعيد المحاولة تلقائيًا.'**
  String get syncFailed;

  /// No description provided for @syncNever.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم مزامنة بعد'**
  String get syncNever;

  /// No description provided for @syncLast.
  ///
  /// In ar, this message translates to:
  /// **'آخر مزامنة: {time}'**
  String syncLast(String time);

  /// No description provided for @pendingChanges.
  ///
  /// In ar, this message translates to:
  /// **'{count} تغيير ينتظر الإرسال'**
  String pendingChanges(int count);

  /// No description provided for @needsAttention.
  ///
  /// In ar, this message translates to:
  /// **'{count} تحتاج انتباهك'**
  String needsAttention(int count);

  /// No description provided for @emptyTodayTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مواعيد اليوم'**
  String get emptyTodayTitle;

  /// No description provided for @localDbError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح قاعدة البيانات المحلية'**
  String get localDbError;

  /// No description provided for @navAccounts.
  ///
  /// In ar, this message translates to:
  /// **'الحسابات'**
  String get navAccounts;

  /// No description provided for @accountsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'{count} حساب'**
  String accountsSubtitle(int count);

  /// No description provided for @accountsListTitle.
  ///
  /// In ar, this message translates to:
  /// **'قائمة الحسابات'**
  String get accountsListTitle;

  /// No description provided for @accountsLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الحسابات الجديدة'**
  String get accountsLoadError;

  /// No description provided for @onlineOnlyNote.
  ///
  /// In ar, this message translates to:
  /// **'هذه الشاشة تحتاج اتصالًا بالإنترنت.'**
  String get onlineOnlyNote;

  /// No description provided for @accountsEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حسابات بعد'**
  String get accountsEmptyTitle;

  /// No description provided for @accountsEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر هنا حسابات المرضى والفريق فور تسجيلها.'**
  String get accountsEmptyBody;

  /// No description provided for @accountsNoMatch.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حسابات مطابقة للبحث'**
  String get accountsNoMatch;

  /// No description provided for @searchAccountsHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو التليفون أو البريد'**
  String get searchAccountsHint;

  /// No description provided for @refresh.
  ///
  /// In ar, this message translates to:
  /// **'تحديث'**
  String get refresh;

  /// No description provided for @colAccountName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get colAccountName;

  /// No description provided for @colPhone.
  ///
  /// In ar, this message translates to:
  /// **'التليفون'**
  String get colPhone;

  /// No description provided for @colEmail.
  ///
  /// In ar, this message translates to:
  /// **'البريد'**
  String get colEmail;

  /// No description provided for @colCreated.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ التسجيل'**
  String get colCreated;

  /// No description provided for @colActions.
  ///
  /// In ar, this message translates to:
  /// **'الإجراء'**
  String get colActions;

  /// No description provided for @linkExisting.
  ///
  /// In ar, this message translates to:
  /// **'اربط بملف موجود'**
  String get linkExisting;

  /// No description provided for @createNew.
  ///
  /// In ar, this message translates to:
  /// **'أعطِ رقم ملف جديد'**
  String get createNew;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @linkDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'ربط الحساب بملف مريض'**
  String get linkDialogTitle;

  /// No description provided for @linkSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث برقم الملف أو الاسم أو التليفون'**
  String get linkSearchHint;

  /// No description provided for @linkSearchHintExact.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رقم الملف أو رقم التليفون كاملًا'**
  String get linkSearchHintExact;

  /// No description provided for @linkSearchPrompt.
  ///
  /// In ar, this message translates to:
  /// **'اكتب حرفين على الأقل للبحث.'**
  String get linkSearchPrompt;

  /// No description provided for @linkNoResults.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد ملفات مطابقة.'**
  String get linkNoResults;

  /// No description provided for @linkConfirm.
  ///
  /// In ar, this message translates to:
  /// **'اربط'**
  String get linkConfirm;

  /// No description provided for @noFileNumber.
  ///
  /// In ar, this message translates to:
  /// **'بدون رقم ملف'**
  String get noFileNumber;

  /// No description provided for @linkSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم ربط الحساب بالملف.'**
  String get linkSuccess;

  /// No description provided for @createSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إعطاء الحساب رقم الملف.'**
  String get createSuccess;

  /// No description provided for @failPatientUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'الملف غير متاح للربط: مرتبط بحساب آخر أو غير موجود.'**
  String get failPatientUnavailable;

  /// No description provided for @failDuplicateFile.
  ///
  /// In ar, this message translates to:
  /// **'رقم الملف مستخدم لمريض آخر.'**
  String get failDuplicateFile;

  /// No description provided for @failForbidden.
  ///
  /// In ar, this message translates to:
  /// **'ليست لديك صلاحية لهذا الإجراء.'**
  String get failForbidden;

  /// No description provided for @failOffline.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال بالخادم. هذه العملية تحتاج إنترنت.'**
  String get failOffline;

  /// No description provided for @failUnknown.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع. حاول مرة أخرى.'**
  String get failUnknown;

  /// No description provided for @loginWelcome.
  ///
  /// In ar, this message translates to:
  /// **'مرحبًا بعودتك'**
  String get loginWelcome;

  /// No description provided for @loginHelp.
  ///
  /// In ar, this message translates to:
  /// **'ادخل ببيانات حسابك لمتابعة العمل في العيادة.'**
  String get loginHelp;

  /// No description provided for @taglineLine1.
  ///
  /// In ar, this message translates to:
  /// **'عيادتك.'**
  String get taglineLine1;

  /// No description provided for @taglineLine2.
  ///
  /// In ar, this message translates to:
  /// **'بذكاء أكبر.'**
  String get taglineLine2;

  /// No description provided for @taglineBody.
  ///
  /// In ar, this message translates to:
  /// **'منصة متكاملة لإدارة العيادات: من حجز الكشف حتى متابعة المريض، بسرعة وأمان، وتعمل حتى لو انقطع الإنترنت.'**
  String get taglineBody;

  /// No description provided for @featAppointments.
  ///
  /// In ar, this message translates to:
  /// **'حجز ذكي للمواعيد'**
  String get featAppointments;

  /// No description provided for @featPatients.
  ///
  /// In ar, this message translates to:
  /// **'إدارة المرضى'**
  String get featPatients;

  /// No description provided for @featRecords.
  ///
  /// In ar, this message translates to:
  /// **'ملفات طبية'**
  String get featRecords;

  /// No description provided for @featPrescriptions.
  ///
  /// In ar, this message translates to:
  /// **'روشتات'**
  String get featPrescriptions;

  /// No description provided for @featReports.
  ///
  /// In ar, this message translates to:
  /// **'تقارير واضحة'**
  String get featReports;

  /// No description provided for @accountsByAdminTitle.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك حساب؟'**
  String get accountsByAdminTitle;

  /// No description provided for @accountsByAdminBody.
  ///
  /// In ar, this message translates to:
  /// **'حسابات الفريق يُنشئها مدير المستشفى. اطلب منه دعوتك.'**
  String get accountsByAdminBody;

  /// No description provided for @secureConnection.
  ///
  /// In ar, this message translates to:
  /// **'اتصال مشفّر وآمن'**
  String get secureConnection;

  /// No description provided for @showPassword.
  ///
  /// In ar, this message translates to:
  /// **'إظهار كلمة المرور'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء كلمة المرور'**
  String get hidePassword;

  /// No description provided for @switchLanguage.
  ///
  /// In ar, this message translates to:
  /// **'تغيير اللغة'**
  String get switchLanguage;

  /// No description provided for @filterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get filterAll;

  /// No description provided for @filterUnlinked.
  ///
  /// In ar, this message translates to:
  /// **'غير مرتبط'**
  String get filterUnlinked;

  /// No description provided for @filterSuspended.
  ///
  /// In ar, this message translates to:
  /// **'موقوف'**
  String get filterSuspended;

  /// No description provided for @colFile.
  ///
  /// In ar, this message translates to:
  /// **'رقم الملف'**
  String get colFile;

  /// No description provided for @colLastSignIn.
  ///
  /// In ar, this message translates to:
  /// **'آخر دخول'**
  String get colLastSignIn;

  /// No description provided for @neverSignedIn.
  ///
  /// In ar, this message translates to:
  /// **'لم يسجّل دخولًا'**
  String get neverSignedIn;

  /// No description provided for @viewDetails.
  ///
  /// In ar, this message translates to:
  /// **'التفاصيل'**
  String get viewDetails;

  /// No description provided for @loadMore.
  ///
  /// In ar, this message translates to:
  /// **'تحميل المزيد'**
  String get loadMore;

  /// No description provided for @accStatusActive.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get accStatusActive;

  /// No description provided for @accStatusSuspended.
  ///
  /// In ar, this message translates to:
  /// **'موقوف'**
  String get accStatusSuspended;

  /// No description provided for @linkedBadge.
  ///
  /// In ar, this message translates to:
  /// **'مرتبط بملف'**
  String get linkedBadge;

  /// No description provided for @unlinkedBadge.
  ///
  /// In ar, this message translates to:
  /// **'غير مرتبط'**
  String get unlinkedBadge;

  /// No description provided for @linkDialogHint.
  ///
  /// In ar, this message translates to:
  /// **'يُدمج ما حجزه المريض من مواعيد في الملف الموجود، ثم يُحذف سجله المؤقت.'**
  String get linkDialogHint;

  /// No description provided for @fileNumberDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعطاء رقم ملف جديد'**
  String get fileNumberDialogTitle;

  /// No description provided for @fileNumberDialogBody.
  ///
  /// In ar, this message translates to:
  /// **'سيُسجَّل الرقم على سجل {name} الحالي ويُربط به.'**
  String fileNumberDialogBody(String name);

  /// No description provided for @fileNumberLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الملف'**
  String get fileNumberLabel;

  /// No description provided for @createFileConfirm.
  ///
  /// In ar, this message translates to:
  /// **'أعطِ الرقم'**
  String get createFileConfirm;

  /// No description provided for @accountDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الحساب'**
  String get accountDetailsTitle;

  /// No description provided for @accountNotLoaded.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر عرض تفاصيل الحساب'**
  String get accountNotLoaded;

  /// No description provided for @backToList.
  ///
  /// In ar, this message translates to:
  /// **'العودة للقائمة'**
  String get backToList;

  /// No description provided for @back.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get back;

  /// No description provided for @sectionAccount.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الحساب'**
  String get sectionAccount;

  /// No description provided for @labelRoles.
  ///
  /// In ar, this message translates to:
  /// **'الصفة'**
  String get labelRoles;

  /// No description provided for @rolePatient.
  ///
  /// In ar, this message translates to:
  /// **'مريض'**
  String get rolePatient;

  /// No description provided for @sectionFile.
  ///
  /// In ar, this message translates to:
  /// **'الملف الطبي'**
  String get sectionFile;

  /// No description provided for @unlinkedNote.
  ///
  /// In ar, this message translates to:
  /// **'لم يُعطَ هذا الحساب رقم ملف بعد. يستطيع المريض الحجز، لكن بدون رقم ملف.'**
  String get unlinkedNote;

  /// No description provided for @sectionManage.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الحساب'**
  String get sectionManage;

  /// No description provided for @orgAdminOnlyNote.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف الحسابات وتفعيلها لمدير المستشفى فقط.'**
  String get orgAdminOnlyNote;

  /// No description provided for @cannotSuspendSelfNote.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك إيقاف حسابك أنت.'**
  String get cannotSuspendSelfNote;

  /// No description provided for @suspendAccount.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف الحساب'**
  String get suspendAccount;

  /// No description provided for @activateAccount.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل الحساب'**
  String get activateAccount;

  /// No description provided for @suspendedNoReason.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحساب موقوف.'**
  String get suspendedNoReason;

  /// No description provided for @suspendedWithReason.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحساب موقوف. السبب: {reason}'**
  String suspendedWithReason(String reason);

  /// No description provided for @suspendDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف حساب {name}؟'**
  String suspendDialogTitle(String name);

  /// No description provided for @suspendDialogBody.
  ///
  /// In ar, this message translates to:
  /// **'سيُحجب الحساب فورًا عن كل البيانات، وسيرى صاحبه أن حسابه موقوف. يمكنك إعادة تفعيله لاحقًا.'**
  String get suspendDialogBody;

  /// No description provided for @reasonOptional.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإيقاف (اختياري)'**
  String get reasonOptional;

  /// No description provided for @confirmSuspend.
  ///
  /// In ar, this message translates to:
  /// **'أوقف الحساب'**
  String get confirmSuspend;

  /// No description provided for @activateDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل حساب {name}؟'**
  String activateDialogTitle(String name);

  /// No description provided for @activateDialogBody.
  ///
  /// In ar, this message translates to:
  /// **'سيعود الحساب للعمل فورًا.'**
  String get activateDialogBody;

  /// No description provided for @confirmActivate.
  ///
  /// In ar, this message translates to:
  /// **'فعّل الحساب'**
  String get confirmActivate;

  /// No description provided for @suspendSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إيقاف الحساب.'**
  String get suspendSuccess;

  /// No description provided for @activateSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم تفعيل الحساب.'**
  String get activateSuccess;

  /// No description provided for @patientsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'{count} مريض'**
  String patientsSubtitle(int count);

  /// No description provided for @patientsListTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملفات المرضى'**
  String get patientsListTitle;

  /// No description provided for @searchPatientsHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو التليفون أو رقم الملف'**
  String get searchPatientsHint;

  /// No description provided for @newPatient.
  ///
  /// In ar, this message translates to:
  /// **'مريض جديد'**
  String get newPatient;

  /// No description provided for @patientsEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مرضى بعد'**
  String get patientsEmptyTitle;

  /// No description provided for @patientsEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بإضافة أول مريض، أو استورد ملف Excel من لوحة الإدارة.'**
  String get patientsEmptyBody;

  /// No description provided for @patientsNoMatch.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مريض مطابق للبحث'**
  String get patientsNoMatch;

  /// No description provided for @showingFirst.
  ///
  /// In ar, this message translates to:
  /// **'يعرض أول {count} نتيجة. ضيّق البحث لنتائج أدق.'**
  String showingFirst(int count);

  /// No description provided for @pendingSendBadge.
  ///
  /// In ar, this message translates to:
  /// **'لم يُرسل بعد'**
  String get pendingSendBadge;

  /// No description provided for @hasAccountBadge.
  ///
  /// In ar, this message translates to:
  /// **'لديه حساب'**
  String get hasAccountBadge;

  /// No description provided for @patientSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ المريض على هذا الجهاز، وسيُرسل للخادم عند توفر الاتصال.'**
  String get patientSaved;

  /// No description provided for @patientFormTitle.
  ///
  /// In ar, this message translates to:
  /// **'مريض جديد'**
  String get patientFormTitle;

  /// No description provided for @patientNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get patientNameLabel;

  /// No description provided for @patientPhoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم التليفون'**
  String get patientPhoneLabel;

  /// No description provided for @patientFileOptional.
  ///
  /// In ar, this message translates to:
  /// **'رقم الملف (اختياري)'**
  String get patientFileOptional;

  /// No description provided for @birthDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الميلاد (سنة-شهر-يوم)'**
  String get birthDateLabel;

  /// No description provided for @genderLabel.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get genderLabel;

  /// No description provided for @genderFemale.
  ///
  /// In ar, this message translates to:
  /// **'أنثى'**
  String get genderFemale;

  /// No description provided for @genderMale.
  ///
  /// In ar, this message translates to:
  /// **'ذكر'**
  String get genderMale;

  /// No description provided for @addressLabel.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get addressLabel;

  /// No description provided for @emergencyNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم جهة الطوارئ'**
  String get emergencyNameLabel;

  /// No description provided for @emergencyPhoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'تليفون الطوارئ'**
  String get emergencyPhoneLabel;

  /// No description provided for @savePatient.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get savePatient;

  /// No description provided for @phoneLandlineWarning.
  ///
  /// In ar, this message translates to:
  /// **'رقم غير محمول، وسيُحفظ كما هو.'**
  String get phoneLandlineWarning;

  /// No description provided for @issueInvalidName.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسمًا من حرفين على الأقل.'**
  String get issueInvalidName;

  /// No description provided for @issueInvalidPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الموبايل غير صالح. يبدأ بـ 010 أو 011 أو 012 أو 015 ويتكون من 11 رقمًا.'**
  String get issueInvalidPhone;

  /// No description provided for @issueInvalidEmergencyPhone.
  ///
  /// In ar, this message translates to:
  /// **'تليفون الطوارئ غير صالح.'**
  String get issueInvalidEmergencyPhone;

  /// No description provided for @issueDuplicateFile.
  ///
  /// In ar, this message translates to:
  /// **'رقم الملف مستخدم لمريض آخر.'**
  String get issueDuplicateFile;

  /// No description provided for @issueFutureBirth.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الميلاد لا يمكن أن يكون في المستقبل.'**
  String get issueFutureBirth;

  /// No description provided for @issueInvalidBirth.
  ///
  /// In ar, this message translates to:
  /// **'اكتب التاريخ بصيغة 2001-04-23 أو 23/04/2001.'**
  String get issueInvalidBirth;

  /// No description provided for @duplicateTitle.
  ///
  /// In ar, this message translates to:
  /// **'يوجد مريض بنفس الاسم والتليفون'**
  String get duplicateTitle;

  /// No description provided for @duplicateBody.
  ///
  /// In ar, this message translates to:
  /// **'{name} (ملف {file}). هل تريد إنشاء ملف جديد على أي حال؟'**
  String duplicateBody(String name, String file);

  /// No description provided for @createAnyway.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ على أي حال'**
  String get createAnyway;

  /// No description provided for @patientDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملف المريض'**
  String get patientDetailsTitle;

  /// No description provided for @labelBirth.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الميلاد'**
  String get labelBirth;

  /// No description provided for @close.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get close;

  /// No description provided for @attentionTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج انتباهك'**
  String get attentionTitle;

  /// No description provided for @attentionBody.
  ///
  /// In ar, this message translates to:
  /// **'هذه التعديلات لم يقبلها الخادم. راجعها، ثم أعد المحاولة أو احذفها.'**
  String get attentionBody;

  /// No description provided for @attentionEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تعديلات تحتاج انتباهك.'**
  String get attentionEmpty;

  /// No description provided for @errDuplicate.
  ///
  /// In ar, this message translates to:
  /// **'بيانات مكررة على الخادم، مثل رقم ملف مستخدم.'**
  String get errDuplicate;

  /// No description provided for @errForbidden.
  ///
  /// In ar, this message translates to:
  /// **'ليست لديك صلاحية لهذه العملية.'**
  String get errForbidden;

  /// No description provided for @errConflict.
  ///
  /// In ar, this message translates to:
  /// **'تعارض مع بيانات أخرى على الخادم.'**
  String get errConflict;

  /// No description provided for @errOther.
  ///
  /// In ar, this message translates to:
  /// **'رفض الخادم هذا التعديل.'**
  String get errOther;

  /// No description provided for @discardTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف هذا التعديل؟'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In ar, this message translates to:
  /// **'سيُحذف المريض من هذا الجهاز ولن يُرسل للخادم.'**
  String get discardBody;

  /// No description provided for @discardChange.
  ///
  /// In ar, this message translates to:
  /// **'حذف التعديل'**
  String get discardChange;

  /// No description provided for @fileNumberOptionalLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الملف (اختياري)'**
  String get fileNumberOptionalLabel;

  /// No description provided for @fileNumberAutoHint.
  ///
  /// In ar, this message translates to:
  /// **'اتركه فارغًا ليولّد النظام الرقم التالي تلقائيًا.'**
  String get fileNumberAutoHint;

  /// No description provided for @failAccountAlreadyLinked.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحساب مرتبط بملف بالفعل.'**
  String get failAccountAlreadyLinked;

  /// No description provided for @failAccountNotFound.
  ///
  /// In ar, this message translates to:
  /// **'الحساب غير موجود.'**
  String get failAccountNotFound;

  /// No description provided for @failCannotSuspendSelf.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك إيقاف حسابك أنت.'**
  String get failCannotSuspendSelf;

  /// No description provided for @failInvalidInput.
  ///
  /// In ar, this message translates to:
  /// **'البيانات المُدخلة غير صالحة.'**
  String get failInvalidInput;

  /// No description provided for @whatsappLabel.
  ///
  /// In ar, this message translates to:
  /// **'واتساب'**
  String get whatsappLabel;

  /// No description provided for @accountSuspendedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم إيقاف حسابك'**
  String get accountSuspendedTitle;

  /// No description provided for @accountSuspendedBody.
  ///
  /// In ar, this message translates to:
  /// **'أوقف مدير المستشفى هذا الحساب. تواصل معه لإعادة تفعيله.'**
  String get accountSuspendedBody;

  /// No description provided for @accountSuspendedReason.
  ///
  /// In ar, this message translates to:
  /// **'السبب: {reason}'**
  String accountSuspendedReason(String reason);

  /// No description provided for @errFourParts.
  ///
  /// In ar, this message translates to:
  /// **'الاسم يجب أن يكون رباعيًا (أربع كلمات).'**
  String get errFourParts;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
