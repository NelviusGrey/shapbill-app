# ShapBill

ShapBill is a local-first Flutter app for creating receipts and invoices for Nigerian small businesses, freelancers, vendors, consultants, and POS-style workflows.

## What is live

- Local workspace with Hive storage
- Invoice and receipt creation
- PDF, image, email/share-sheet export
- Branding uploads for logo and signature
- Template, theme, watermark, and layout controls
- Dashboard, analytics, and history
- Offline AI guidance, with optional Vercel/Hugging Face backend
- Manual payment-link support for Nigerian invoices and receipts

## Local launch posture

The app can launch as a direct Android APK before Google Play Console registration is funded. ShapBill is free to use in this launch build; payment links are only for helping users collect money from their own customers.

Demo data is disabled by default. To seed sample data for development:

```bash
flutter run --dart-define=SHAPBILL_ENABLE_DEMO_DATA=true
```

## Run locally

```bash
flutter pub get
flutter run
```

## Verify

```bash
flutter analyze
flutter test
flutter build apk --release
```

## Build Windows Installer

Build the Windows release, ZIP fallback, and setup installer:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build_windows_installer.ps1
```

For quick repackaging when `build\windows\x64\runner\Release` already exists:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build_windows_installer.ps1 -SkipFlutterBuild
```

## Next integrations

- Backend payment verification for Paystack or Flutterwave invoice links
- Payment webhooks and document payment status records
- Store-specific billing for Google Play or Amazon builds
- Optional cloud sync/auth after the local-first workflow is stable
- Stronger production background-removal service
