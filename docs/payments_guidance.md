# ShapBill Payment Guidance

## Current launch posture

ShapBill is free to use in the local launch build. There is no in-app paywall, paid plan, activation code, or app purchase requirement.

Payment support now means one thing: helping ShapBill users collect money from their own customers through invoice and receipt payment links.

## Nigerian customer payments

For launch today, use simple payment links:

- Create a payment link from Payoneer, Paystack, Flutterwave, your bank, or any provider you already have access to.
- Paste that link into the ShapBill document `Payment link` field.
- The link appears in the document preview and PDF payment details.
- After the customer pays, mark the invoice as paid or partial inside ShapBill.

This keeps the app launch simple and avoids storing gateway secrets in Flutter.

## Automated gateway integration later

When Paystack or Flutterwave approves your account, a production automated flow can be added:

1. Flutter asks your backend to initialize a transaction.
2. Backend calls Paystack/Flutterwave using secret keys.
3. Flutter opens the returned checkout URL or access code.
4. Gateway webhook notifies your backend.
5. Backend verifies the transaction server-side.
6. Backend records the invoice payment status.
7. Flutter refreshes the document payment state.

Recommended backend options:

- Existing Vercel `distribution_portal` API routes for a small MVP.
- Supabase Edge Functions plus Postgres for payment records.

## Do not do this

- Do not put Paystack, Flutterwave, or Payoneer secrets in Flutter source.
- Do not auto-mark invoices paid from an unverified client-side callback alone.
- Do not promise automatic payment confirmation in app copy until the backend and webhooks are live.
