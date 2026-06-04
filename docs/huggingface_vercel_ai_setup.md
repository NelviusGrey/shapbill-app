# ShapBill AI Setup with Hugging Face + Vercel

## First: rotate the token

If a Hugging Face token was ever pasted into chat, screenshots, or source files, revoke it in your Hugging Face settings and create a new one before using live AI.

Use the new token only as a Vercel environment variable, never in Flutter source code.

## What this setup does

- The Flutter app talks to your Vercel backend
- The Vercel backend talks to Hugging Face using `HF_TOKEN`
- The mobile app never sees the Hugging Face secret

## 1. Prepare Hugging Face

- Log into Hugging Face
- Enable billing or credits for Inference Providers if needed
- Create a new token with the minimum permissions needed for inference
- Test your chosen model in the Hugging Face Playground before production use

Official docs:
- https://huggingface.co/docs/hub/security-tokens
- https://huggingface.co/docs/inference-providers/main/tasks/chat-completion
- https://huggingface.co/docs/inference-providers/main/guides/structured-output

## 2. Prepare the Vercel project

Use the `distribution_portal` folder as its own Vercel project.

Environment variables to add in Vercel:

- `HF_TOKEN`
- `HF_CHAT_MODEL`
- `HF_STRUCTURED_MODEL`
- `NEXT_PUBLIC_APP_VERSION`
- `NEXT_PUBLIC_APK_FILE`
- `NEXT_PUBLIC_PRIVACY_URL`

Suggested starting values:

- `HF_CHAT_MODEL=meta-llama/Llama-3.1-8B-Instruct:fastest`
- `HF_STRUCTURED_MODEL=Qwen/Qwen3-32B`
- `NEXT_PUBLIC_APP_VERSION=1.0.0+1`
- `NEXT_PUBLIC_APK_FILE=/downloads/shapbill-1.0.0+1-release.apk`
- `NEXT_PUBLIC_PRIVACY_URL=/privacy`

Official Vercel docs:
- https://vercel.com/docs/functions
- https://vercel.com/docs/environment-variables

## 3. Local development

From `distribution_portal`:

```powershell
npm install
npm run dev
```

This gives you:

- `GET /api/health`
- `POST /api/ai/chat`
- `POST /api/ai/parse-document`

## 4. Flutter connection

Build the Flutter app with your Vercel base URL:

```powershell
flutter run --dart-define=SHAPBILL_AI_BASE_URL=https://your-vercel-domain.vercel.app
```

For release:

```powershell
flutter build apk --release --dart-define=SHAPBILL_AI_BASE_URL=https://your-vercel-domain.vercel.app
```

## 5. What is already wired in Flutter

- AI Assistant chat can call the live backend
- Invoice and receipt editor can generate a draft from a plain-English brief
- If no backend URL is provided, the app falls back to honest offline guidance

## 6. First production checks

- Ask the AI assistant for a payment reminder
- Ask it to summarize monthly transactions
- Use "Generate from AI" inside invoice creation
- Confirm the backend returns valid JSON for document parsing
- Verify that no Hugging Face token appears anywhere in the app bundle or logs

## 7. Hardening later

- Add rate limiting to Vercel routes
- Add request logging and error monitoring
- Add abuse controls before broad public distribution
- Add a billing guard if heavy AI traffic begins
