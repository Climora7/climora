# تخزين الملفات على Google Drive (بدون Supabase Storage)

## القرار
كل الملفات (أشعة، تحاليل، صور شخصية، ختم/توقيع، PDF الروشتة) على **Google Drive** لحساب واحد تابع للمشروع. قاعدة البيانات تحفظ فقط `attachments.external_file_id` (+`web_view_link` اختياري). الملفات **خاصة** (غير مشاركة بالرابط).

## المعمارية
```
الجهاز → ضغط الصورة (≤1MB) → Edge Function `drive-upload` (يتحقق من الـ JWT والصلاحية)
        → Google Drive API (OAuth لحساب المشروع) → يرجع fileId → insert في attachments
القراءة → Edge Function `drive-get?id=` (يتحقق RLS على attachments ثم يمرر الملف) 
```
- **لا تستخدم Service Account** مع Gmail شخصي: الحساب الخدمي لا يملك مساحة تخزين شخصية وقد يفشل الرفع. نستخدم **OAuth refresh token** لحساب Google المشروع.
- نطاق الصلاحية المقترح: `drive.file` (يصل فقط للملفات التي ينشئها التطبيق). تأكد في Google Cloud أن شاشة الموافقة **In production** وليست Testing، لأن رموز Testing تنتهي بعد أسبوع.
- هيكل المجلدات: `Climora/{org_id}/{clinic_id}/{patient_id}/{yyyy-mm}/`.
- أسرار الدالة (Supabase secrets): `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `GOOGLE_REFRESH_TOKEN`, `DRIVE_ROOT_FOLDER_ID`.

## التحقق من الصلاحية (داخل الدالة)
- الرفع: المريض لنفسه (`is_patient_of`) بفئات `lab|imaging|other`، والطاقم لعيادتهم. ثم insert في `attachments` (سياسات RLS الموجودة تحمي الصف).
- القراءة: select على `attachments` بـ JWT المستخدم؛ إن رجع الصف فالمستخدم مسموح له.

## حدود وتحذيرات (للمراجعة قبل الاعتماد)
- مساحة Drive المجانية 15GB مشتركة مع حساب Gmail كله. تمرّ الملفات عبر Edge Function فتُحسب ضمن حدود Supabase (Egress 5GB، 500k استدعاء) — لذلك الضغط الإلزامي.
- حدّ حجم الطلب على Edge Functions: **تأكد من التوثيق الحالي** قبل رفع ملفات كبيرة (PDF ثقيل). الصور ≤1MB آمنة.
- صاحب حساب Drive يمكنه رؤية الملفات الطبية → مسألة خصوصية/قانون 151 لسنة 2020 (راجع مستشار قانوني). يفضّل حساب مخصص للمشروع بتحقق ثنائي.
- بديل لاحق عند الكِبَر: نفس الواجهة (provider enum) مع تخزين آخر دون تغيير التطبيقات.

## ما أحتاجه من مينا لتفعيله
1. إنشاء Google Cloud project، تفعيل Drive API، OAuth Client (Web).
2. إنشاء المجلد الجذر وإرسال معرّفه.
3. الحصول على refresh token (سأعطيك خطوات بالتفصيل عند التنفيذ) وإضافة الأسرار في Supabase.
> بعد ذلك أكتب الدالتين وأنشرهما.
