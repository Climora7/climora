/// Arabic UI strings (single locale for now). Keep ALL user-facing text here
/// so it can be moved to ARB files later without touching widgets.
abstract final class S {
  static const appName = 'CLIMORA';
  static const tagline = 'Smart Clinic Management';

  // Welcome
  static const welcomeTitle = 'رعايتك الصحية في مكان واحد';
  static const welcomeBody = 'احجز موعدك، وتابع روشتاتك ونتائجك بسهولة من هاتفك.';
  static const chipBooking = 'حجز سريع';
  static const chipRx = 'روشتات إلكترونية';
  static const chipPrivacy = 'خصوصية كاملة';
  static const getStarted = 'ابدأ الآن';
  static const haveAccount = 'لدي حساب بالفعل';

  // Login
  static const loginTitle = 'أهلًا بعودتك';
  static const loginSubtitle = 'سجّل دخولك لمتابعة مواعيدك وروشتاتك.';
  static const continueGoogle = 'المتابعة باستخدام Google';
  static const orEmail = 'أو بالبريد الإلكتروني';
  static const email = 'البريد الإلكتروني';
  static const password = 'كلمة المرور';
  static const forgotPassword = 'نسيت كلمة المرور؟';
  static const login = 'دخول';
  static const loginBiometric = 'الدخول بالبصمة';
  static const noAccount = 'ليس لديك حساب؟';
  static const createAccount = 'إنشاء حساب';
  static const registerNow = 'سجّل الآن';
  static const showPassword = 'إظهار كلمة المرور';
  static const hidePassword = 'إخفاء كلمة المرور';
  static const back = 'رجوع';

  // Register
  static const registerTitle = 'إنشاء حساب جديد';
  static const registerSubtitle = 'خطوة واحدة وتبدأ في حجز مواعيدك.';
  static const registerGoogle = 'التسجيل باستخدام Google';
  static const orRegisterEmail = 'أو أنشئ حسابًا بالبريد';
  static const fullName = 'الاسم الكامل';
  static const fullNameHint = 'الاسم رباعي كما في بطاقتك';
  static const whatsapp = 'رقم الواتساب';
  static const whatsappSame = 'رقم الواتساب هو نفس رقم الموبايل';
  static const phone = 'رقم الموبايل';
  static const phoneHint = '01xxxxxxxxx';
  static const passwordHint8 = '8 أحرف على الأقل';
  static const acceptPrefix = 'أوافق على ';
  static const terms = 'الشروط';
  static const and = ' و';
  static const privacy = 'سياسة الخصوصية';
  static const acceptSuffix = '، وعلى معالجة بياناتي الصحية لإدارة حجوزاتي وروشتاتي.';
  static const createAccountBtn = 'إنشاء الحساب';
  static const haveAccountQ = 'لديك حساب بالفعل؟';
  static const mustAccept = 'يجب الموافقة على الشروط وسياسة الخصوصية للمتابعة.';
  static const strength = ['', 'ضعيفة', 'مقبولة', 'جيدة', 'قوية'];

  // Verify
  static const verifyTitle = 'أدخل رمز التحقق';
  static const verifyBody = 'أرسلنا رمزًا من 6 أرقام إلى بريدك الإلكتروني';
  static const resendIn = 'لم يصلك الرمز؟ يمكنك إعادة الإرسال بعد ';
  static const resend = 'إعادة إرسال الرمز';
  static const checkSpam = 'تحقق من مجلد الرسائل غير المرغوب فيها.';
  static const confirm = 'تأكيد';
  static const wrongEmail = 'البريد غير صحيح؟';
  static const changeEmail = 'تغيير البريد';
  static const codeResent = 'تم إرسال رمز جديد.';

  // Forgot / new password
  static const forgotTitle = 'نسيت كلمة المرور؟';
  static const forgotBody = 'لا مشكلة. اكتب بريدك الإلكتروني وسنرسل لك رمزًا من 6 أرقام لإنشاء كلمة مرور جديدة.';
  static const sendCode = 'إرسال الرمز';
  static const rememberedQ = 'تذكرت كلمة المرور؟';
  static const newPasswordTitle = 'كلمة مرور جديدة';
  static const newPasswordBody = 'اختر كلمة مرور قوية لا تقل عن 8 أحرف.';
  static const newPassword = 'كلمة المرور الجديدة';
  static const confirmPassword = 'تأكيد كلمة المرور';
  static const saveAndEnter = 'حفظ ودخول';

  // Biometric
  static const bioTitle = 'فعّل الدخول بالبصمة';
  static const bioBody = 'ادخل إلى حسابك بلمسة واحدة في المرة القادمة، بدل كتابة كلمة المرور كل مرة.';
  static const bioPoint1 = 'دخول أسرع وأسهل';
  static const bioPoint2 = 'يمنع غيرك من فتح التطبيق على هاتفك';
  static const bioPoint3 = 'يمكنك إيقافه في أي وقت من الإعدادات';
  static const bioEnable = 'تفعيل الدخول بالبصمة';
  static const notNow = 'ليس الآن';
  static const bioReason = 'أكّد هويتك لفتح Climora';
  static const bioFailed = 'تعذّر التحقق. حاول مرة أخرى.';

  // Lock
  static const lockedTitle = 'التطبيق مقفل';
  static const lockedBody = 'استخدم بصمتك أو قفل الهاتف لفتح حسابك.';
  static const unlock = 'فتح التطبيق';
  static const useOtherAccount = 'استخدام حساب آخر';

  // Home (temporary)
  static const homeHello = 'أهلًا';
  static const linkedTitle = 'ملفك مرتبط بالعيادة';
  static const linkedBody = 'يمكنك قريبًا حجز المواعيد ومتابعة روشتاتك من هنا.';
  static const pendingTitle = 'حسابك قيد المراجعة';
  static const pendingBody = 'ستقوم إدارة المستشفى بربط حسابك بملفك الطبي. سنُعلمك فور اكتمال الربط.';
  static const settings = 'الإعدادات';
  static const biometricToggle = 'الدخول بالبصمة';
  static const logout = 'تسجيل الخروج';

  // Validation
  static const errEmailRequired = 'اكتب بريدك الإلكتروني';
  static const errEmailInvalid = 'البريد الإلكتروني غير صحيح';
  static const errPasswordRequired = 'اكتب كلمة المرور';
  static const errPasswordShort = 'كلمة المرور يجب ألا تقل عن 8 أحرف';
  static const errPasswordMismatch = 'كلمتا المرور غير متطابقتين';
  static const errNameRequired = 'اكتب اسمك';
  static const errNameFull = 'اكتب اسمك رباعيًا (الاسم + اسم الأب + الجد + العائلة)';
  static const errAccountExists = 'هذا المستخدم مسجّل بالفعل (الاسم ورقم الموبايل موجودان). سجّل الدخول بدلًا من إنشاء حساب جديد.';
  static const errWhatsappInvalid = 'رقم الواتساب غير صحيح (مثال: 01012345678)';
  static const errPhoneRequired = 'اكتب رقم الموبايل';
  static const errPhoneInvalid = 'رقم الموبايل غير صحيح (مثال: 01012345678)';
  static const errCodeShort = 'اكتب الرمز المكوّن من 6 أرقام';

  // Auth / network errors
  static const errInvalidCredentials = 'البريد أو كلمة المرور غير صحيحة.';
  static const errEmailNotConfirmed = 'لم يتم تأكيد بريدك بعد. أنشئ حسابًا جديدًا أو أعد إرسال الرمز.';
  static const errAlreadyRegistered = 'هذا البريد مسجّل بالفعل. جرّب تسجيل الدخول.';
  static const errRateLimit = 'محاولات كثيرة. انتظر قليلًا ثم حاول مجددًا.';
  static const errCodeInvalid = 'الرمز غير صحيح أو انتهت صلاحيته.';
  static const errWeakPassword = 'كلمة المرور ضعيفة. اختر كلمة أقوى.';
  static const errSamePassword = 'اختر كلمة مرور مختلفة عن القديمة.';
  static const errNetwork = 'لا يوجد اتصال بالإنترنت. تحقق من الشبكة وحاول مجددًا.';
  static const errGoogle = 'تعذّر الدخول باستخدام Google. حاول مرة أخرى.';
  static const errGoogleNotConfigured = 'الدخول بـ Google غير مفعّل بعد في هذه النسخة.';
  static const errUnknown = 'حدث خطأ غير متوقع. حاول مرة أخرى.';

  // Returning user / biometric login
  static const welcomeBack = 'أهلًا بعودتك';
  static const notYou = 'ليس أنت؟';
  static const useOtherAccount2 = 'استخدام حساب آخر';
  static const bioLoginHint = 'المس مستشعر البصمة لتسجيل الدخول';
  static const orPassword = 'أو بكلمة المرور';
  static const bioNeedsPassword = 'سجّل الدخول بكلمة المرور مرة واحدة لتفعيل الدخول بالبصمة.';
  static const bioStoredInvalid = 'تغيّرت كلمة المرور. سجّل الدخول بها مرة أخرى.';
  static const bioNotAvailable = 'البصمة غير متاحة على هذا الجهاز.';
  static const bioNotEnrolled = 'لا توجد بصمة مسجّلة في الهاتف. أضف بصمة من إعدادات الهاتف أولًا.';
  static const bioLockedOut = 'تم إيقاف البصمة مؤقتًا لكثرة المحاولات. حاول لاحقًا.';
  static const bioSetupError = 'إعداد الجهاز غير مكتمل للبصمة (MainActivity يجب أن يكون FlutterFragmentActivity).';
  static const bioConfirmPasswordTitle = 'تأكيد كلمة المرور';
  static const bioConfirmPasswordBody = 'اكتب كلمة المرور مرة واحدة لنتمكن من تسجيل دخولك بالبصمة بعد تسجيل الخروج.';
  static const cancel = 'إلغاء';
  static const ok = 'تأكيد';

  // Complete profile (first Google sign-in)
  static const completeTitle = 'أكمل بياناتك';
  static const completeBody = 'خطوة أخيرة: اكتب اسمك رباعيًا ورقم موبايلك وواتساب، واختر كلمة مرور لتسجيل الدخول بها لاحقًا.';
  static const optional = '(اختياري)';
  static const passwordForNext = 'كلمة مرور للدخول بالبريد لاحقًا';
  static const passwordRequiredHint = 'ستحتاجها لتسجيل الدخول لاحقًا وتفعيل البصمة';
  static const startUsing = 'ابدأ استخدام Climora';

  // Suspended
  static const suspendedTitle = 'تم إيقاف حسابك';
  static const suspendedBody = 'تم إيقاف هذا الحساب من إدارة المستشفى. للاستفسار يرجى التواصل مع العيادة.';
  static const backToLogin = 'العودة لتسجيل الدخول';

  // Shell / tabs
  static const tabHome = 'الرئيسية';
  static const tabAppointments = 'مواعيدي';
  static const tabRecords = 'سجلي الطبي';
  static const tabProfile = 'حسابي';
  static const morning = 'صباح الخير';
  static const evening = 'مساء الخير';
  static const nextAppointment = 'موعدك القادم';
  static const noUpcomingTitle = 'لا توجد مواعيد قادمة';
  static const noUpcomingBody = 'احجز موعدك مع طبيبك في ثوانٍ.';
  static const bookNow = 'احجز موعدًا';
  static const quickServices = 'خدمات سريعة';
  static const svcBook = 'حجز موعد';
  static const svcRx = 'روشتاتي';
  static const svcResults = 'نتائجي';
  static const svcPayments = 'مدفوعاتي';
  static const comingSoon = 'قريبًا';
  static const clinics = 'العيادات';
  static const noClinics = 'لا توجد عيادات متاحة حاليًا.';
  static const upcoming = 'القادمة';
  static const past = 'السابقة';
  static const noAppointments = 'لا توجد مواعيد بعد';
  static const noAppointmentsBody = 'ستظهر هنا مواعيدك عند حجزها.';
  static const recordsTitle = 'سجلي الطبي';
  static const recordsEmpty = 'لا توجد زيارات مسجّلة بعد';
  static const recordsEmptyBody = 'ستظهر هنا روشتاتك ونتائجك بعد زيارتك للعيادة.';
  static const recordsLinkHint = 'لعرض سجلك القديم في المستشفى، أخبر السكرتارية باسمك ورقم موبايلك عند أول زيارة وسيتم ربط ملفك.';
  static const notifications = 'الإشعارات';
  static const noNotifications = 'لا توجد إشعارات';
  static const fileLinked = 'ملف رقم';
  static const fileNotLinked = 'لم يُربط بملف المستشفى بعد';
  static const editProfile = 'تعديل البيانات';
  static const save = 'حفظ';
  static const saved = 'تم الحفظ';
  static const security = 'الأمان';
  static const account = 'الحساب';
  static const statusBooked = 'محجوز';
  static const statusCancelled = 'ملغي';
  static const statusDone = 'مكتمل';
  static const statusCheckedIn = 'تم الحضور';
  static const statusNoShow = 'لم يحضر';
  static const retry = 'إعادة المحاولة';
  static const loadFailed = 'تعذّر تحميل البيانات.';
  static const bioNeedsPasswordInfo = 'البصمة مفعّلة، لكن كلمة المرور غير محفوظة على هذا الجهاز. ادخل بكلمة المرور مرة واحدة وستعمل البصمة بعدها.';
  static const bioSessionExpired = 'انتهت صلاحية الجلسة. ادخل بكلمة المرور مرة واحدة وستعمل البصمة بعدها.';
  static const bioStoreFailed = 'تعذّر حفظ كلمة المرور بأمان على هذا الجهاز، لذلك لم يتم تفعيل البصمة. حاول مرة أخرى.';
  static const aiGreeting = 'أهلًا! أنا مساعد Climora 👋 كيف يمكنني مساعدتك اليوم؟';
  static const aiOnline = 'متصل الآن';
  static const aiHint = 'اكتب رسالتك…';
  static const aiSend = 'إرسال';
  static const aiClose = 'إغلاق';
  static const aiNotReady = 'أنا قيد التجهيز حاليًا وسأتمكن قريبًا من الإجابة عن أسئلتك. حاليًا يمكنك حجز موعد أو متابعة روشتاتك من التبويبات بالأسفل.';
  static const logoutConfirmTitle = 'تسجيل الخروج';
  static const logoutConfirmBody = 'هل تريد تسجيل الخروج من حسابك؟ بعد الخروج يمكنك الدخول بكلمة المرور أو بالبصمة.';
  static const stay = 'البقاء';
  static const tabNotifications = 'الإشعارات';
  static const assistantTitle = 'المساعد الذكي';
  static const assistantBody = 'مساعدك الصحي الذكي قادم قريبًا: يجيب عن أسئلتك، يذكّرك بمواعيدك ويساعدك في فهم روشتتك.';
  static const assistantSemantics = 'المساعد الذكي';
  static const whatsappTileTitle = 'واتساب';
  static const bioNextLoginHint = 'تم التفعيل. لتسجيل الدخول بالبصمة بعد الخروج، ادخل بكلمة المرور مرة واحدة.';
}
