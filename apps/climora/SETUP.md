# Climora Patient App — Setup

> Code was written without a Flutter SDK available, so it has NOT been compiled.
> First run: `flutter pub get && flutter analyze && flutter test` and send me the output.
> Requires Flutter >= 3.27 (uses `Color.withValues`).

## 1. Generate platform folders (once)
```
flutter create --org com.climora --project-name climora_patient --platforms=android,ios,web .
flutter pub get
```
(`flutter create .` keeps our `lib/`, `pubspec.yaml`, `assets/`; if it overwrites `test/widget_test.dart`, delete that file.)

## 2. Run
```
flutter run \
  --dart-define=GOOGLE_WEB_CLIENT_ID=xxxx.apps.googleusercontent.com \
  --dart-define=GOOGLE_IOS_CLIENT_ID=yyyy.apps.googleusercontent.com   # iOS only
```
`SUPABASE_URL` / `SUPABASE_ANON_KEY` default to the Climora project (publishable key only — never ship service_role).
Google sign-in appears on the **registration** screen only (it always shows the account chooser). Without `GOOGLE_WEB_CLIENT_ID` it shows a friendly "not enabled" message.

## 3. Platform config
**Android (REQUIRED for fingerprint):** in `android/app/src/main/kotlin/.../MainActivity.kt`
```kotlin
import io.flutter.embedding.android.FlutterFragmentActivity
class MainActivity : FlutterFragmentActivity()
```
Without this the fingerprint prompt fails ("تعذّر التحقق" / setup error). Also set `minSdk = 23` and add the USE_BIOMETRIC permission.

**Android** `android/app/src/main/AndroidManifest.xml`: `<uses-permission android:name="android.permission.USE_BIOMETRIC"/>`
`MainActivity.kt` must extend `FlutterFragmentActivity` (required by local_auth). Set `minSdk 23`.
**iOS** `Info.plist`: `NSFaceIDUsageDescription` = "نستخدم Face ID لفتح حسابك بأمان" and the Google `CFBundleURLTypes` (REVERSED_CLIENT_ID).
**Icon**: `assets/images/app_icon.png` → generate launcher icons later (flutter_launcher_icons).

## 4. Supabase dashboard (manual — cannot be done from code)
1. **Reset-password email (fixes the "localhost" link):** Authentication → Emails → Templates → **Reset password**.
   Subject: `رمز استعادة كلمة المرور – Climora`. Replace the body with `supabase/email_templates/recovery.html`
   (it prints `{{ .Token }}`, the 6-digit code the app asks for). Save. Never use `{{ .ConfirmationURL }}`.
2. Auth → Sign In / Providers → Email: **Confirm email OFF**; OTP length = 6; expiry 3600s.
3. Auth → SMTP: custom SMTP (Brevo / Resend). The built-in mailer only sends to team members and is rate-limited,
   so friends will NOT receive reset codes without this.
4. Auth → Providers → Google: Client IDs = `WEB_ID,ANDROID_ID,IOS_ID` (web first) + the Web client secret. iOS: *Skip nonce check*.
5. Google Cloud → OAuth consent screen: while in "Testing", add your friends' Gmail addresses under *Test users*.
6. Auth → Attack protection: enable **Leaked password protection** if your plan allows it.

## 5. How linking works (no hospital step in the app)
Registration creates an auth user + `profiles` row (name, phone, email) via trigger.
Hospital staff then links the account to a patient file from the admin/secretary dashboard
(`link_account_to_patient`) or creates a file (`create_file_for_account`). Patients can book and see clinics immediately; linking only attaches the old hospital file.

**Registration rules (enforced in app AND database):** four-part full name, unique phone number, WhatsApp number (checkbox "same as phone"), password required (also for first-time Google users).

## 6. Structure
```
lib/
  core/        config, theme, router, providers, backdrop (animated painter), shared widgets, utils
  features/auth/{data,presentation}   features/home
  l10n/strings.dart                   all Arabic strings (move to ARB later)
test/          validators, redirect logic, backdrop smoke tests
```
