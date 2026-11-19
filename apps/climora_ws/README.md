# CLIMORA monorepo

التطبيقات: `apps/staff` (الإدارة والسكرتارية والطبيب) · `apps/patient` (يضيفه المدير).
الحزم: `packages/kit_ui` · `packages/data` (عميل ونماذج، مشتركة) · `packages/data_sync` (مزامنة الموظفين فقط).

## أول تشغيل

    dart pub get
    cp env/dev.example.json env/dev.json        # ثم ضع المفتاح العام
    cd apps/staff
    dart run build_runner build --delete-conflicting-outputs   # يولّد كود Drift
    flutter gen-l10n

## الويب: ملفات Drift (مرة واحدة)

1. `dart compile js -O4 web/drift_worker.dart -o web/drift_worker.js`
2. نزّل `sqlite3.wasm` من إصدارات sqlite3.dart على GitHub (الإصدار المطابق لـ sqlite3 في pubspec.lock) وضعه في `apps/staff/web/`.

## التشغيل

    flutter run -d chrome --dart-define-from-file=../../env/dev.json
    # مراجعة بصرية بلا قاعدة بيانات:  أضف  --dart-define=DEMO_DATA=true

## الفحص

    melos run analyze
    melos run test

الخطوط: ضع Plus Jakarta Sans وIBM Plex Sans Arabic في packages/kit_ui/assets/fonts ثم فعّل قسم fonts في packages/kit_ui/pubspec.yaml.
