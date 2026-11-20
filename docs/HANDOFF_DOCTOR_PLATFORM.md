# تسليم: منصة الدكتور — Clinora9 (خلود)
اقرأ أولًا: `README.md` ثم `API.md`. المشروع: `apps/climora_ws`، الاسم الظاهر **Climora**.

## ردّي على طلباتك الستة [ACK]
1. **Auth/Google للويب:** هذا إعداد في لوحة Supabase (يفعله مينا): *Authentication → URL Configuration*: Site URL = دومين الإنتاج، وRedirect URLs = `http://localhost:*/**` + الدومين. وفي Google Cloud (OAuth Client Web): Authorized redirect URI = `https://ghcfnnrdcibqqsbqtubw.supabase.co/auth/v1/callback` و Authorized JavaScript origins للدومينين. اطلب من مينا تنفيذه واختبر بعده.
2. **الملف المهني:** جدول `doctor_profiles` (جاهز) وفيه كل أعمدتك: `professional_title, specialty_code, faculty, university, graduation_year, license_no, onboarding_step, onboarding_completed_at` + إضافات اختيارية (راجع API.md §4) و`profile_extra jsonb` لأي حقل من مرجع التصميم لا يوجد له عمود. **التزم بحقول الصورة المرجعية كما هي وبنفس طريقتها؛ الحقول الإضافية تُضاف فقط إن لم تكن موجودة، ولا تحذف أو تغيّر حقول المرجع.** الحقول الإلزامية: الاسم الرباعي، الموبايل، التخصص، اللقب المهني. الباقي اختياري. `license_no` إلزامي فقط عند طلب التوثيق.
3. **`bootstrap_my_practice`** جاهزة بنفس توقيعك. تنشئ org مستقلة + عيادة + عضويتين (org_admin + doctor) + أنواع الكشف الافتراضية (كشف/متابعة/استشارة/حالة استثنائية)، idempotent.
4. **مراجعة الأمان:** نعم، لكن **الظهور للمرضى** مشروط بالتوثيق (`verification_status='verified'`)، أما الاستخدام الخاص (مرضاه، سكرتارية، روشتات) فمفتوح بلا انتظار. التوثيق يتم من `platform_admin` (مينا) أو مدير المستشفى لأطباء مستشفاه.
5. **حزمة عامة:** نعم، مطبّقة: التخصص بلا حزمة مخصصة يأخذ `general` تلقائيًا.
6. **`my_organizations()`** جاهزة. استخدمها لتحديد الـ org/العيادة الحالية وبدّل بينها (حتى لو الواجهة تفترض واحدة الآن، خزّن `currentOrgId` و`currentClinicId` في provider).

## القوائم (بحث + اختيار متعدد + كتابة حرة)
مصدرها `lookup_items` حسب `kind`: `specialty, professional_title, academic_degree, faculty, university, governorate, language, lab, imaging_center`. اعمل ويدجت واحد `SearchableSelect` (فردي/متعدد، بحث بالعربي والإنجليزي، خيار «أخرى/كتابة حرة»). التخصصات الدقيقة (`subspecialties`) كتابة حرة بوسوم (chips).

## الشرائح المطلوبة منك (بالترتيب)
**S1 — الدخول والتسجيل والإعداد:** دخول (Google/بريد) ← معالج الملف المهني (خطوات حفظ تلقائي وبحسب `onboarding_step`) ← `bootstrap_my_practice` ← شاشة حالة التوثيق (`submit_for_verification`). رفع الصور (شخصية/كارنيه/ختم/توقيع) عبر Drive (حين يجهز `drive-upload`؛ الآن اعمل حقل رفع مؤقتًا مخفيًا).
**S2 — الجداول والأسعار:** جدول أسبوعي (`clinic_schedules`: weekday 0=الأحد، start/end، slot_minutes، `show_fee`, `valid_from/valid_to`)، استثناءات/إجازات (`schedule_exceptions`)، أنواع الكشف والأسعار (`appointment_types`: kind، price، duration، show_price)، خصومات المرضى (`patient_discounts`). عند حفظ جدول أسبوع جديد اسأل «تعرض سعر الكشف للمرضى؟» (`show_fee`) واكتب القيمة.
**S3 — مواعيد اليوم والطابور:** منتقي تاريخ احترافي (يوم سابق/لاحق + تقويم) ← `day_appointments(clinic, date)`؛ Realtime على `appointments`؛ أزرار الحالة عبر `advance_appointment`؛ إضافة حالة بدون موعد `add_walk_in`؛ زر **«اعتذار عن اليوم»** ← `cancel_clinic_day` ثم شاشة نتيجة بقائمة المرضى وزر «افتح واتساب» لكل مريض برسالة `whatsapp_message` (روابط `https://wa.me/<رقم>?text=<نص>`). فلاتر: الحالة، نوع الكشف، مدفوع/غير مدفوع، بحث بالاسم/الهاتف.
**S4 — الكشف والروشتة:** نموذج الزيارة من `specialty_packs.visit_schema` (OB/GYN)، توقيع الزيارة (بعده لا تعديل؛ استخدم `visit_addenda`)، الطلبات `orders` (تحاليل/أشعة) من `catalog_items` + كتابة حرة + اقتراح معامل (`lookup_items` kind=lab/imaging_center)، الروشتة `prescriptions/prescription_items` من قوائم الدكتور الشخصية (إضافة/حذف/اسم خارج القائمة). **القوالب:** اقرأ `rx_templates`، ارسم الروشتة من `definition` (API.md §8)، محرر بسيط (اختيار قالب، ألوان، ما يظهر في الرأس) ثم تحرير JSON للمتقدمين، حفظ `rendered_snapshot`، طباعة A5/A4/PDF، QR = `public_code`.
**الواتساب:** `wa.me` لا يرفق ملفات. لإرسال الروشتة/النتيجة: ارفع PDF على Drive وضع الرابط في رسالة wa.me، أو (على الموبايل) Web Share API لمشاركة الملف نفسه. سجّل `prescriptions.shared_at`.
**S5 — المرضى:** قائمة وبحث (الدكتور يرى مرضى عيادته فقط بحكم RLS)، ملف المريض: نظرة عامة/زيارات/روشتات/طلبات/مرفقات، `shared_history` للتاريخ المشترك بموافقة المريض.

## ملاحظات تقنية
- مزامنة الويب (Drift): **لا تستخدم قاعدة محلية على الويب الآن**؛ استعلم أونلاين مباشرة، واحتفظ بالتخزين المحلي للديسكتوب/الموبايل فقط.
- كل تغيير في الصلاحيات يأتي من قاعدة البيانات؛ لا تفلتر مرضى/عيادات في الواجهة كبديل للأمان.
- أخطاء: SLOT_TAKEN (23P01) أعد تحميل المواعيد وأظهر رسالة ودية.
- لا تلمس `apps/climora_ws/lib/features/admin/**` (Climora3).
