# ShapBill Play Console Release Checklist

## Current posture
- Deployment is paused until the Play Console registration fee is available.
- Local release prep can continue now.
- Assumed Android package name: `com.shapbill.app`

## Before opening Play Console
- Confirm the final Android package name.
- Keep the generated release keystore and `android/key.properties` private.
- Test the release `.aab` on at least one physical Android device.
- Make sure the app store listing only promises features that are actually live in the shipped build.

## Product truthfulness
- Local-first workspace flow is live.
- PDF, image, and system share flows are live.
- ShapBill is free to use in this launch build; there is no in-app digital purchase.
- AI assistant runs in offline suggestions mode in this build.

## Play Console setup
- Create the developer account and complete identity verification.
- Choose the app category and pricing.
- Add support email and developer contact information.
- Configure Play App Signing.

## App content declarations
- Privacy policy URL
- Data safety form
- Ads declaration: `No`
- App access instructions
- Target audience and content
- Content rating questionnaire

## Store listing assets still needed
- Play listing icon: `512x512` PNG
- Feature graphic: `1024x500`
- At least 2 phone screenshots
- Short description
- Full description

## Testing path
- Internal test build
- Closed test build
- If the Play account is a new personal account, gather at least 12 testers for 14 continuous days before production access

## Monetization note
- If ShapBill later adds a paid digital unlock inside the Play-distributed app, use Google Play Billing.
- Customer payment links inside invoices are external business payment details, not an app purchase.

## Final release commands
```powershell
flutter analyze
flutter test
flutter build appbundle --release
```
