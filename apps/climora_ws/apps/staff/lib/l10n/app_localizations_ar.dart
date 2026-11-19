// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'CLIMORA';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get loginSubtitle => 'ادخل ببريدك وكلمة المرور لإدارة العيادة.';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get signIn => 'دخول';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get invalidCredentials =>
      'البريد أو كلمة المرور غير صحيحين. راجعهما وحاول مرة أخرى.';

  @override
  String get networkError =>
      'تعذّر الاتصال بالخادم. تأكد من الإنترنت وأعد المحاولة.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get offline => 'أنت غير متصل. تعمل على البيانات المحفوظة على الجهاز.';

  @override
  String get more => 'المزيد';

  @override
  String get loading => 'جارٍ التحميل';

  @override
  String get noAccessTitle => 'حسابك غير مفعّل لأي عيادة';

  @override
  String get noAccessBody =>
      'سجّلت الدخول بنجاح، لكن لا توجد عضوية فعّالة لحسابك. تواصل مع مدير المستشفى لتفعيلها.';

  @override
  String get sessionErrorTitle => 'تعذّر تحميل صلاحياتك';

  @override
  String get switchRole => 'تبديل الدور';

  @override
  String get switchClinic => 'تبديل العيادة';

  @override
  String get roleOrgAdmin => 'مدير المستشفى';

  @override
  String get roleDoctor => 'طبيب';

  @override
  String get roleSecretary => 'سكرتارية';

  @override
  String get navOverview => 'نظرة عامة';

  @override
  String get navClinics => 'العيادات';

  @override
  String get navTeam => 'الفريق';

  @override
  String get navImport => 'استيراد Excel';

  @override
  String get navAudit => 'سجل التدقيق';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get navToday => 'اليوم';

  @override
  String get navCalendar => 'الحجز والتقويم';

  @override
  String get navReception => 'الاستقبال والطابور';

  @override
  String get navPatients => 'المرضى';

  @override
  String get navPayments => 'المدفوعات';

  @override
  String get navAppointments => 'المواعيد';

  @override
  String get comingSoonTitle => 'هذه الشاشة قيد البناء';

  @override
  String get comingSoonBody => 'ستظهر هنا بعد المرحلة القادمة من التنفيذ.';

  @override
  String get demoDataNotice =>
      'بيانات تجريبية لعرض التصميم فقط، ولم ترتبط بقاعدة البيانات بعد.';

  @override
  String get todayLoadError => 'تعذّر تحميل بيانات اليوم';

  @override
  String get nextPatientLabel => 'المريض التالي';

  @override
  String get nextPatientNone => 'لا يوجد مرضى منتظرون الآن';

  @override
  String waitingSince(int minutes) {
    return 'ينتظر منذ $minutes د';
  }

  @override
  String get kpiAppointments => 'مواعيد اليوم';

  @override
  String get kpiWaiting => 'في الانتظار';

  @override
  String get kpiCompleted => 'اكتمل كشفهم';

  @override
  String get kpiAvgWait => 'متوسط الانتظار';

  @override
  String get kpiCancelled => 'ملغي وتغيّب';

  @override
  String get kpiCollected => 'المحصّل اليوم';

  @override
  String get minutesUnit => 'د';

  @override
  String get currencyEgp => 'ج.م';

  @override
  String get liveQueue => 'طابور اليوم';

  @override
  String get queueEmptyTitle => 'لا توجد مواعيد اليوم';

  @override
  String get queueEmptyBody => 'ستظهر هنا مواعيد العيادة فور حجزها.';

  @override
  String get colNumber => '#';

  @override
  String get colPatient => 'المريض';

  @override
  String get colTime => 'الموعد';

  @override
  String get colType => 'النوع';

  @override
  String get colStatus => 'الحالة';

  @override
  String get statusBooked => 'محجوز';

  @override
  String get statusConfirmed => 'مؤكد';

  @override
  String get statusCheckedIn => 'حاضر';

  @override
  String get statusInConsultation => 'داخل الكشف';

  @override
  String get statusCompleted => 'انتهى';

  @override
  String get statusCancelled => 'ملغي';

  @override
  String get statusNoShow => 'تغيّب';

  @override
  String get syncTooltip => 'مزامنة الآن';

  @override
  String get syncing => 'جارٍ المزامنة…';

  @override
  String get syncFailed => 'تعذّرت المزامنة. سنعيد المحاولة تلقائيًا.';

  @override
  String get syncNever => 'لم تتم مزامنة بعد';

  @override
  String syncLast(String time) {
    return 'آخر مزامنة: $time';
  }

  @override
  String pendingChanges(int count) {
    return '$count تغيير ينتظر الإرسال';
  }

  @override
  String needsAttention(int count) {
    return '$count تحتاج انتباهك';
  }

  @override
  String get emptyTodayTitle => 'لا توجد مواعيد اليوم';

  @override
  String get localDbError => 'تعذّر فتح قاعدة البيانات المحلية';

  @override
  String get navAccounts => 'الحسابات';

  @override
  String accountsSubtitle(int count) {
    return '$count حساب';
  }

  @override
  String get accountsListTitle => 'قائمة الحسابات';

  @override
  String get accountsLoadError => 'تعذّر تحميل الحسابات الجديدة';

  @override
  String get onlineOnlyNote => 'هذه الشاشة تحتاج اتصالًا بالإنترنت.';

  @override
  String get accountsEmptyTitle => 'لا توجد حسابات بعد';

  @override
  String get accountsEmptyBody =>
      'ستظهر هنا حسابات المرضى والفريق فور تسجيلها.';

  @override
  String get accountsNoMatch => 'لا توجد حسابات مطابقة للبحث';

  @override
  String get searchAccountsHint => 'ابحث بالاسم أو التليفون أو البريد';

  @override
  String get refresh => 'تحديث';

  @override
  String get colAccountName => 'الاسم';

  @override
  String get colPhone => 'التليفون';

  @override
  String get colEmail => 'البريد';

  @override
  String get colCreated => 'تاريخ التسجيل';

  @override
  String get colActions => 'الإجراء';

  @override
  String get linkExisting => 'اربط بملف موجود';

  @override
  String get createNew => 'أعطِ رقم ملف جديد';

  @override
  String get cancel => 'إلغاء';

  @override
  String get linkDialogTitle => 'ربط الحساب بملف مريض';

  @override
  String get linkSearchHint => 'ابحث برقم الملف أو الاسم أو التليفون';

  @override
  String get linkSearchHintExact => 'اكتب رقم الملف أو رقم التليفون كاملًا';

  @override
  String get linkSearchPrompt => 'اكتب حرفين على الأقل للبحث.';

  @override
  String get linkNoResults => 'لا توجد ملفات مطابقة.';

  @override
  String get linkConfirm => 'اربط';

  @override
  String get noFileNumber => 'بدون رقم ملف';

  @override
  String get linkSuccess => 'تم ربط الحساب بالملف.';

  @override
  String get createSuccess => 'تم إعطاء الحساب رقم الملف.';

  @override
  String get failPatientUnavailable =>
      'الملف غير متاح للربط: مرتبط بحساب آخر أو غير موجود.';

  @override
  String get failDuplicateFile => 'رقم الملف مستخدم لمريض آخر.';

  @override
  String get failForbidden => 'ليست لديك صلاحية لهذا الإجراء.';

  @override
  String get failOffline => 'تعذّر الاتصال بالخادم. هذه العملية تحتاج إنترنت.';

  @override
  String get failUnknown => 'حدث خطأ غير متوقع. حاول مرة أخرى.';

  @override
  String get loginWelcome => 'مرحبًا بعودتك';

  @override
  String get loginHelp => 'ادخل ببيانات حسابك لمتابعة العمل في العيادة.';

  @override
  String get taglineLine1 => 'عيادتك.';

  @override
  String get taglineLine2 => 'بذكاء أكبر.';

  @override
  String get taglineBody =>
      'منصة متكاملة لإدارة العيادات: من حجز الكشف حتى متابعة المريض، بسرعة وأمان، وتعمل حتى لو انقطع الإنترنت.';

  @override
  String get featAppointments => 'حجز ذكي للمواعيد';

  @override
  String get featPatients => 'إدارة المرضى';

  @override
  String get featRecords => 'ملفات طبية';

  @override
  String get featPrescriptions => 'روشتات';

  @override
  String get featReports => 'تقارير واضحة';

  @override
  String get accountsByAdminTitle => 'ليس لديك حساب؟';

  @override
  String get accountsByAdminBody =>
      'حسابات الفريق يُنشئها مدير المستشفى. اطلب منه دعوتك.';

  @override
  String get secureConnection => 'اتصال مشفّر وآمن';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get switchLanguage => 'تغيير اللغة';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterUnlinked => 'غير مرتبط';

  @override
  String get filterSuspended => 'موقوف';

  @override
  String get colFile => 'رقم الملف';

  @override
  String get colLastSignIn => 'آخر دخول';

  @override
  String get neverSignedIn => 'لم يسجّل دخولًا';

  @override
  String get viewDetails => 'التفاصيل';

  @override
  String get loadMore => 'تحميل المزيد';

  @override
  String get accStatusActive => 'نشط';

  @override
  String get accStatusSuspended => 'موقوف';

  @override
  String get linkedBadge => 'مرتبط بملف';

  @override
  String get unlinkedBadge => 'غير مرتبط';

  @override
  String get linkDialogHint =>
      'يُدمج ما حجزه المريض من مواعيد في الملف الموجود، ثم يُحذف سجله المؤقت.';

  @override
  String get fileNumberDialogTitle => 'إعطاء رقم ملف جديد';

  @override
  String fileNumberDialogBody(String name) {
    return 'سيُسجَّل الرقم على سجل $name الحالي ويُربط به.';
  }

  @override
  String get fileNumberLabel => 'رقم الملف';

  @override
  String get createFileConfirm => 'أعطِ الرقم';

  @override
  String get accountDetailsTitle => 'تفاصيل الحساب';

  @override
  String get accountNotLoaded => 'تعذّر عرض تفاصيل الحساب';

  @override
  String get backToList => 'العودة للقائمة';

  @override
  String get back => 'رجوع';

  @override
  String get sectionAccount => 'بيانات الحساب';

  @override
  String get labelRoles => 'الصفة';

  @override
  String get rolePatient => 'مريض';

  @override
  String get sectionFile => 'الملف الطبي';

  @override
  String get unlinkedNote =>
      'لم يُعطَ هذا الحساب رقم ملف بعد. يستطيع المريض الحجز، لكن بدون رقم ملف.';

  @override
  String get sectionManage => 'إدارة الحساب';

  @override
  String get orgAdminOnlyNote => 'إيقاف الحسابات وتفعيلها لمدير المستشفى فقط.';

  @override
  String get cannotSuspendSelfNote => 'لا يمكنك إيقاف حسابك أنت.';

  @override
  String get suspendAccount => 'إيقاف الحساب';

  @override
  String get activateAccount => 'تفعيل الحساب';

  @override
  String get suspendedNoReason => 'هذا الحساب موقوف.';

  @override
  String suspendedWithReason(String reason) {
    return 'هذا الحساب موقوف. السبب: $reason';
  }

  @override
  String suspendDialogTitle(String name) {
    return 'إيقاف حساب $name؟';
  }

  @override
  String get suspendDialogBody =>
      'سيُحجب الحساب فورًا عن كل البيانات، وسيرى صاحبه أن حسابه موقوف. يمكنك إعادة تفعيله لاحقًا.';

  @override
  String get reasonOptional => 'سبب الإيقاف (اختياري)';

  @override
  String get confirmSuspend => 'أوقف الحساب';

  @override
  String activateDialogTitle(String name) {
    return 'تفعيل حساب $name؟';
  }

  @override
  String get activateDialogBody => 'سيعود الحساب للعمل فورًا.';

  @override
  String get confirmActivate => 'فعّل الحساب';

  @override
  String get suspendSuccess => 'تم إيقاف الحساب.';

  @override
  String get activateSuccess => 'تم تفعيل الحساب.';

  @override
  String patientsSubtitle(int count) {
    return '$count مريض';
  }

  @override
  String get patientsListTitle => 'ملفات المرضى';

  @override
  String get searchPatientsHint => 'ابحث بالاسم أو التليفون أو رقم الملف';

  @override
  String get newPatient => 'مريض جديد';

  @override
  String get patientsEmptyTitle => 'لا يوجد مرضى بعد';

  @override
  String get patientsEmptyBody =>
      'ابدأ بإضافة أول مريض، أو استورد ملف Excel من لوحة الإدارة.';

  @override
  String get patientsNoMatch => 'لا يوجد مريض مطابق للبحث';

  @override
  String showingFirst(int count) {
    return 'يعرض أول $count نتيجة. ضيّق البحث لنتائج أدق.';
  }

  @override
  String get pendingSendBadge => 'لم يُرسل بعد';

  @override
  String get hasAccountBadge => 'لديه حساب';

  @override
  String get patientSaved =>
      'تم حفظ المريض على هذا الجهاز، وسيُرسل للخادم عند توفر الاتصال.';

  @override
  String get patientFormTitle => 'مريض جديد';

  @override
  String get patientNameLabel => 'الاسم الكامل';

  @override
  String get patientPhoneLabel => 'رقم التليفون';

  @override
  String get patientFileOptional => 'رقم الملف (اختياري)';

  @override
  String get birthDateLabel => 'تاريخ الميلاد (سنة-شهر-يوم)';

  @override
  String get genderLabel => 'النوع';

  @override
  String get genderFemale => 'أنثى';

  @override
  String get genderMale => 'ذكر';

  @override
  String get addressLabel => 'العنوان';

  @override
  String get emergencyNameLabel => 'اسم جهة الطوارئ';

  @override
  String get emergencyPhoneLabel => 'تليفون الطوارئ';

  @override
  String get savePatient => 'حفظ';

  @override
  String get phoneLandlineWarning => 'رقم غير محمول، وسيُحفظ كما هو.';

  @override
  String get issueInvalidName => 'اكتب اسمًا من حرفين على الأقل.';

  @override
  String get issueInvalidPhone =>
      'رقم الموبايل غير صالح. يبدأ بـ 010 أو 011 أو 012 أو 015 ويتكون من 11 رقمًا.';

  @override
  String get issueInvalidEmergencyPhone => 'تليفون الطوارئ غير صالح.';

  @override
  String get issueDuplicateFile => 'رقم الملف مستخدم لمريض آخر.';

  @override
  String get issueFutureBirth => 'تاريخ الميلاد لا يمكن أن يكون في المستقبل.';

  @override
  String get issueInvalidBirth =>
      'اكتب التاريخ بصيغة 2001-04-23 أو 23/04/2001.';

  @override
  String get duplicateTitle => 'يوجد مريض بنفس الاسم والتليفون';

  @override
  String duplicateBody(String name, String file) {
    return '$name (ملف $file). هل تريد إنشاء ملف جديد على أي حال؟';
  }

  @override
  String get createAnyway => 'أنشئ على أي حال';

  @override
  String get patientDetailsTitle => 'ملف المريض';

  @override
  String get labelBirth => 'تاريخ الميلاد';

  @override
  String get close => 'إغلاق';

  @override
  String get attentionTitle => 'تحتاج انتباهك';

  @override
  String get attentionBody =>
      'هذه التعديلات لم يقبلها الخادم. راجعها، ثم أعد المحاولة أو احذفها.';

  @override
  String get attentionEmpty => 'لا توجد تعديلات تحتاج انتباهك.';

  @override
  String get errDuplicate => 'بيانات مكررة على الخادم، مثل رقم ملف مستخدم.';

  @override
  String get errForbidden => 'ليست لديك صلاحية لهذه العملية.';

  @override
  String get errConflict => 'تعارض مع بيانات أخرى على الخادم.';

  @override
  String get errOther => 'رفض الخادم هذا التعديل.';

  @override
  String get discardTitle => 'حذف هذا التعديل؟';

  @override
  String get discardBody => 'سيُحذف المريض من هذا الجهاز ولن يُرسل للخادم.';

  @override
  String get discardChange => 'حذف التعديل';

  @override
  String get fileNumberOptionalLabel => 'رقم الملف (اختياري)';

  @override
  String get fileNumberAutoHint =>
      'اتركه فارغًا ليولّد النظام الرقم التالي تلقائيًا.';

  @override
  String get failAccountAlreadyLinked => 'هذا الحساب مرتبط بملف بالفعل.';

  @override
  String get failAccountNotFound => 'الحساب غير موجود.';

  @override
  String get failCannotSuspendSelf => 'لا يمكنك إيقاف حسابك أنت.';

  @override
  String get failInvalidInput => 'البيانات المُدخلة غير صالحة.';

  @override
  String get whatsappLabel => 'واتساب';

  @override
  String get accountSuspendedTitle => 'تم إيقاف حسابك';

  @override
  String get accountSuspendedBody =>
      'أوقف مدير المستشفى هذا الحساب. تواصل معه لإعادة تفعيله.';

  @override
  String accountSuspendedReason(String reason) {
    return 'السبب: $reason';
  }

  @override
  String get errFourParts => 'الاسم يجب أن يكون رباعيًا (أربع كلمات).';
}
