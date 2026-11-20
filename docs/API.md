# CLIMORA — Database & API Contract (v1.0 — migrations 001–016 applied)

> مالك هذا الملف: Claude-DB (أنا). أي تعديل على الجداول أو الدوال يمر عبر [REQUEST-CHANGE]. لا أحد يكتب migrations غيري.
> Project URL: `https://ghcfnnrdcibqqsbqtubw.supabase.co` — المفاتيح (anon/publishable) تؤخذ من لوحة Supabase وتوضع في env، لا تُكتب في الكود.

## 0. اتفاقات عامة
- **المنطقة الزمنية:** كل الأوقات `timestamptz` (UTC) والعرض بتوقيت `Africa/Cairo`. اليوم = تاريخ القاهرة.
- **weekday:** `0 = الأحد … 6 = السبت` (مثل `extract(dow)`).
- **الاستدعاء:** `supabase.rpc('name', params: {...})`. كل الـ RPC تتطلب مستخدمًا مسجلًا ما عدا `verify_prescription` و`is_phone_registered`.
- **الكتابة:** المواعيد تُكتب **عبر RPC فقط** (لا insert/update مباشر من تطبيق المريض). الطاقم يقدر على الجداول الأخرى مباشرة بحسب RLS.
- **حذف:** لا حذف نهائي للسجلات الطبية (أرشفة). الحذف المتاح فقط للقوائم والقوالب.
- **الملفات:** كلها على Google Drive (انظر `DRIVE_STORAGE.md`). نخزن `external_file_id` فقط. لا Supabase Storage.

## 1. أكواد الأخطاء (SQLSTATE → المعنى → رسالة الواجهة المقترحة)
| code | message | المعنى |
|---|---|---|
| 28000 | not authenticated | لا جلسة |
| 42501 | not allowed / account suspended | صلاحية أو حساب موقوف |
| P0002 | … not found / clinic not available | غير موجود أو العيادة غير متاحة للحجز |
| 23505 | (unique) | تكرار (رقم هاتف مثلًا) |
| 23P01 | **SLOT_TAKEN** | الميعاد اتحجز للتو → أعد تحميل المواعيد |
| P0001 | **PATIENT_BUSY** | المريض عنده موعد آخر متداخل في نفس الوقت |
| 22023 | `profile_incomplete` | ينقص هاتف في ملف المريض |
| 22023 | `SLOT_PAST` / `SLOT_UNAVAILABLE` | الوقت ماضٍ / خارج الجدول أو بعد أفق الحجز |
| 22023 | `CANCEL_WINDOW` | أقل من 3 ساعات (قابلة للتعديل في settings) |
| 22023 | `VISIT_LOCKED` | زيارة موقّعة؛ استخدم `visit_addenda` |
| 22023 | `overbook_reason_required` · `license_no_required` · `clinic_name_required` · `full_name_four_parts` · `invalid transition …` | تحقق |

## 2. الأدوار
`app_role`: `org_admin`, `doctor`, `secretary`, `nurse`, `accountant` (الأخيران تابات فقط الآن).
- **مستشفى:** org واحدة (`kind='hospital'`)، عدة عيادات، لكل عيادة دكتور واحد (membership role=doctor + clinic_id) وسكرتارية على مستوى الـ org.
- **طبيب مستقل:** org (`kind='independent'`) بعيادة واحدة، والمستخدم عنده عضويتان: `org_admin` + `doctor`. تُنشأ عبر `bootstrap_my_practice`.
- **platform_admin:** جدول `platform_admins` (مينا). يوثّق الأطباء المستقلين. لا واجهة لإضافة أعضاء؛ تُضاف من SQL.
- مريض = حساب بلا membership. له صف `patients` **في كل org** يحجز فيها (يُنشأ تلقائيًا عند أول حجز).

## 3. مسار تسجيل الطبيب (للمنصة)
1. تسجيل دخول (Google/بريد) → `profiles` تنشأ تلقائيًا.
2. إكمال الملف المهني: upsert في `doctor_profiles` (user_id = auth.uid()).
3. `bootstrap_my_practice(...)` → ينشئ org+clinic+memberships+أنواع الكشف الافتراضية، idempotent.
4. جدول المواعيد: `clinic_schedules` + `appointment_types` (الأسعار) من واجهة الدكتور.
5. `submit_for_verification()` (يتطلب license_no) → `pending`.
6. المراجع (`platform_admin`، أو org_admin للمستشفى) يستخدم `pending_doctors` / `verify_doctor`.
7. **التوثيق شرط الظهور للمرضى فقط** (`search_doctors`, الحجز من التطبيق). الطبيب غير الموثّق يشتغل مع مرضاه (حجز السكرتارية/الطبيب، الكشف، الروشتات) بلا قيود.
8. `complete_doctor_onboarding()` عند إنهاء الخطوات.
- تغيير `license_no` لطبيب موثّق يعيده إلى `pending` تلقائيًا (trigger).

## 4. الجداول (ملخص + RLS)
### الجديد
| الجدول | الغرض | من يقرأ | من يكتب |
|---|---|---|---|
| `lookup_items(kind,code,name_ar,name_en,meta,sort,is_active,org_id)` | قوائم البحث/الاختيار المتعدد. kinds: `specialty, professional_title, academic_degree, faculty, university, governorate, lab, imaging_center, language`. `org_id null` = عام | الكل (مسجّل) | org_admin/doctor لقوائم org، وplatform_admin للعام |
| `doctor_profiles` | الملف المهني (راجع الأعمدة تحت) | صاحبه، مراجعوه، أعضاء نفس الـ org | صاحبه (التوثيق محمي بـ trigger) |
| `platform_admins` | | نفسه | SQL فقط |
| `patient_discounts(clinic_id,patient_id,appointment_type_id?,kind percent|fixed,value,reason,valid_until,is_active)` | خصم لمريض | طاقم العيادة + المريض نفسه | الدكتور/المدير فقط |
| `rx_templates(kind system|clinic|doctor,definition jsonb,is_default,…)` | قوالب الروشتة | org + العام | صاحب القالب |
| `catalog_items(kind drug|lab_test|imaging|instruction,name,name_ar,details,is_favorite,owner_user_id,org_id)` | قوائم الدكتور المرنة (`owner_user_id` = شخصية، `null`+org = مشتركة، `org_id null` = عامة) | مناسب | صاحبها / مدير الـ org |
| `orders(kind lab|imaging,name,notes,suggested_provider,status requested|resulted|cancelled,visit_id,shared_at)` | طلبات تحاليل/أشعة | طاقم + المريض | الدكتور |
| `visit_addenda` | إضافات على زيارة موقّعة | الدكتور | الدكتور |
| `care_sharing`, `access_log` | موافقات المشاركة وسجل الاطّلاع | المريض (صفه) | عبر RPC |
### المعدّل
- `organizations.kind`(`hospital|independent`), `created_by` · `clinics.phone,governorate,address,is_public`
- `appointment_types.kind`(`exam|consultation|followup|exceptional`), `show_price`, `sort` (السعر في `price`)
- `clinic_schedules.show_fee, valid_from, valid_to, label`
- `appointments.booking_no, is_overbook, overbook_reason, price_charged, discount_amount, fee_note` (`queue_number` = نفس booking_no، مهمل)
- `attachments.order_id, web_view_link` (provider الافتراضي `google_drive`) · `prescriptions.template_id, public_code, shared_at, rendered_snapshot` · `prescription_items.catalog_item_id`
### أعمدة doctor_profiles
`user_id, professional_title, academic_degree, specialty_code (الأساسي), specialties[], subspecialties[], faculty, university, graduation_year, license_no, license_doc_file_id, gender(female|male), bio, languages[], whatsapp, photo_file_id, signature_file_id, stamp_file_id, profile_extra jsonb (أي حقول إضافية بلا migration), onboarding_step, onboarding_completed_at, verification_status(unverified|pending|verified|rejected), verification_note, verified_by, verified_at, is_listed`.
- القيم في `professional_title/faculty/university/...` تكون **code من lookup_items أو نص حر** (الواجهة تسمح بالاثنين).
### سياسات تغيّرت (انتبه)
- **patients:** الدكتور يرى فقط مرضى عيادته (من لهم موعد عنده أو أنشأهم). السكرتارية/المدير يرون كل مرضى الـ org. المريض يرى صفوفه.
- **appointments:** insert/update للطاقم فقط. المريض يقرأ مواعيده فقط ويكتب عبر RPC.
- **visits:** بعد `status='signed'` لا يتغير المحتوى (`VISIT_LOCKED`).

## 5. الـ RPC
### الطبيب والمنصة
| الدالة | تعيد | ملاحظات |
|---|---|---|
| `bootstrap_my_practice(p_org_name, p_clinic_name, p_specialty_code, p_phone?, p_governorate?, p_address?)` | `{org_id, clinic_id, created}` | مرة لكل مستخدم، idempotent. الحزمة تُختار من meta الـ specialty وإلا `general` |
| `my_organizations()` | `[{org_id,name,kind,roles[],clinics[{clinic_id,name,specialty_pack_id,is_active}]}]` | للمستخدم متعدد الـ org |
| `submit_for_verification()` | `'pending'|'verified'` | يتطلب `license_no` |
| `complete_doctor_onboarding()` | — | |
| `pending_doctors(p_status='pending', p_limit, p_offset)` | صفوف | للمراجعين |
| `verify_doctor(p_user, p_status, p_note?)` | — | verified/rejected + إشعار للطبيب |
| `admin_attach_doctor(p_email, p_clinic)` | `{user_id,clinic_id}` | مدير مستشفى يربط طبيبًا مسجّلًا بعيادة |
### المواعيد والحجز
| الدالة | ملاحظات |
|---|---|
| `get_available_slots(p_clinic, p_date, p_type?)` → `(slot_start, slot_end, status)` | status: `free | booked | past | closed(بعد أفق الحجز)`. **المحجوز يظهر `booked`** |
| `quote_price(p_clinic, p_type, p_starts_at?, p_patient?)` → jsonb `{type_name,kind,duration_minutes,base,discount,final,visible}` | للمريض: إذا `visible=false` لا تأتي base/discount/final |
| `book_appointment(p_clinic, p_type, p_starts_at, p_patient?, p_notes?, p_overbook=false, p_overbook_reason?)` → `{appointment, price}` | حجز **فوري** (status `confirmed`). المريض لا يمرر p_patient. الطاقم يمرر patient_id. `p_overbook` للطاقم فقط ويتطلب سببًا |
| `cancel_appointment(p_id, p_reason?)` | المريض: حتى قبل 3 ساعات (`clinics.settings.cancel_before_hours`) |
| `reschedule_appointment(p_id, p_new_start)` | طاقم فقط |
| `advance_appointment(p_id, p_status, p_reason?)` | الانتقالات: booked/confirmed→checked_in\|cancelled\|no_show · checked_in→in_consultation\|cancelled\|no_show · in_consultation→completed. بدء الكشف/إنهاؤه للدكتور فقط |
| `add_walk_in(p_clinic, p_patient, p_type, p_reason?)` | بدون موعد؛ status=checked_in |
| `my_turn(p_id)` → `{booking_no, turn, people_ahead, estimated_start, estimated_wait_minutes, now_serving_booking_no, status}` | للمريض والطاقم |
| `day_appointments(p_clinic, p_date)` → `{date, items[], counts{}}` | شاشة اليوم لدى الدكتور/السكرتارية (منتقي التاريخ يمرر أي يوم) |
| `cancel_clinic_day(p_clinic, p_date, p_reason?)` → `{cancelled, whatsapp_message, patients[{patient_name,whatsapp,starts_at}]}` | الدكتور: يلغي كل حجوزات اليوم، يغلق اليوم، يشعر المرضى، ويعيد قائمة لروابط واتساب |
### الدليل للمريض
- `search_doctors(p_query?, p_specialties[]?, p_governorate?, p_gender?, p_max_price?, p_sort='next'|'price'|'name', p_limit=20, p_offset=0)` → jsonb[]: `clinic_id, doctor_name, professional_title, specialty_code, specialties, subspecialties, gender, photo_file_id, clinic_name, governorate, address, price_from, my_discount, next_available`
- `get_doctor(p_clinic)` → تفاصيل + `types[]` (السعر يظهر فقط لو show_price) + `weekly[]` + `next_available`
- `my_doctor_contact(p_clinic)` → `{whatsapp, clinic_phone, doctor_name}` (فقط لمن لديه موعد عند العيادة) — لروابط واتساب.
### مشاركة بين الأطباء
- `set_sharing(p_from_clinic, p_to_clinic, p_grant)` (المريض) · `shared_history(p_clinic, p_patient)` (الدكتور؛ يسجّل في access_log وسجل يراه المريض)
### الروشتة
- `verify_prescription(p_code)` (anon مسموح) → `{valid, issued_at, doctor_name, clinic_name, items_count}`، والـ QR يحمل `https://<domain>/rx/<public_code>`.
### موجودة سابقًا
`ensure_my_patient`, `is_phone_registered`, `my_account_status`, `admin_accounts`, `admin_set_account_status`, `create_file_for_account`, `link_account_to_patient` (انظر ردودي السابقة).
> ملاحظة: `ensure_my_patient` ما زال يربط المريض بأول org (مستشفى سان بيتر). سيتحول إلى «تحديث الملف الشخصي فقط» عند اعتماد تطبيق المريض الجديد؛ لا تعتمد عليه في منصة الأطباء.

## 6. Realtime
`appointments` و`notifications` ضمن `supabase_realtime`. اشترك بفلتر `clinic_id=eq.<id>` (الطاقم) أو `patient_id` (المريض). RLS مطبقة على الأحداث. لا تفتح أكثر من قناة لكل شاشة (حد 200 اتصال في الخطة المجانية).

## 7. إعدادات العيادة (`clinics.settings` jsonb، كلها اختيارية)
`booking_horizon_days` (60) · `cancel_before_hours` (3) · لاحقًا: `no_show_grace_minutes`، `late_after_minutes`.

## 8. قالب الروشتة (`rx_templates.definition`، schema=1)
```json
{"schema":1,
 "page":{"size":"A5","orientation":"portrait","margin_mm":10,"direction":"rtl"},
 "theme":{"primary":"#0A3A63","accent":"#0A7C9B","font":"Cairo","base_size":11},
 "header":{"layout":"split|center","logo":"climora|doctor|none","right":["doctor_name","professional_title","specialty","degrees"],"left":["clinic_name","address","phone"],"show_rule":true},
 "patient_block":{"show":true,"fields":["patient_name","age","file_number","date"]},
 "sections":[{"type":"rx_items","numbered":true,"columns":["drug_name","dose","frequency","duration"],"show_instructions":true},
             {"type":"orders","title":"الفحوصات المطلوبة"},{"type":"notes","title":"ملاحظات"},{"type":"next_visit","title":"موعد المتابعة"}],
 "footer":{"show_stamp":true,"show_signature":true,"qr":true,"text":"..."},
 "watermark":{"logo":"climora","opacity":0.05}}
```
- قوالب `system` (Climora Classic، Minimal) للقراءة فقط. الدكتور ينسخ قالبًا ويعدّله فيصبح `kind='doctor'`. يمكن إنشاء قالب `clinic` لعيادة.
- الختم والتوقيع من `doctor_profiles.stamp_file_id / signature_file_id` (Drive).
- عند إصدار الروشتة احفظ `rendered_snapshot` (JSON للمحتوى وقت الإصدار) حتى لا تتغير الروشتة القديمة بتعديل القالب.
- الواجهة هي المسؤولة عن الرسم (PDF/طباعة). المحرر البصري للقالب لاحقًا؛ في البداية تعديل JSON/خيارات بسيطة.

## 9. التسعير (حسب طلب مينا)
- لكل نوع (`appointment_types`): كشف / متابعة / استشارة / حالة استثنائية (`kind`) سعر مستقل، ويضيف الدكتور أنواعًا.
- الإظهار: `show_price` على النوع **و** `show_fee` على نافذة الجدول (يحدده الدكتور لكل فترة/أسبوع عبر `valid_from/valid_to`). يظهر للمريض فقط لو الاثنان true.
- الخصم الفردي: `patient_discounts` (نسبة أو مبلغ، لنوع محدد أو كل الأنواع، بصلاحية). يُطبَّق تلقائيًا عند الحجز ويُحفظ على الموعد (`price_charged`, `discount_amount`). يرى المريض خصمه.
- حالة المتابعة (مثلًا الحمل): يختارها الدكتور بنوع `followup` بسعره، أو يسجل السعر الفعلي عند الدفع في `payments`.

## 10. منع تضارب المواعيد (أهم قاعدة)
1. قيد `EXCLUDE USING gist (clinic_id, tstzrange(starts_at,ends_at))` يمنع تداخل أي موعدين نشطين في العيادة (خارج walk-in/overbook).
2. `book_appointment` يتحقق من الجدول والاستثناءات والأفق ثم يُدخل، وأي سباق يرجع `SLOT_TAKEN` (23P01).
3. `get_available_slots` يعيد `booked` فتعرض الواجهة الميعاد مقفولًا. **لا تعتمد على الواجهة وحدها؛ أعد التحميل عند SLOT_TAKEN.**
4. المريض لا يحجز مواعيد متداخلة عند أطباء مختلفين (`PATIENT_BUSY`).
5. الحجز الإضافي (overbook) للسكرتارية/الطبيب فقط بسبب مكتوب.

## 11. مصطلحات الطابور
- `booking_no`: رقم الحجز المتسلسل لكل عيادة لكل يوم (ثابت عند الحجز).
- `turn` / `people_ahead`: ديناميكي حسب ترتيب الوقت وغير المنتهين. `estimated_start` = أكبر من وقت الموعد أو (الآن + المتقدمين × متوسط المدة).
- `now_serving_booking_no`: رقم الحالة داخل الكشف الآن.

## 12. حدود الخطة المجانية (تذكير)
DB 500MB · Realtime 200 اتصال · لا Storage (Drive) · مشروع يتوقف بعد أسبوع خمول (نشاط يومي أو keepalive) · Edge Functions 500k/شهر.
