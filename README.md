# EDITO App v1 — Flutter prototype

This is a runnable front-end prototype for the EDITO Android + Web app.

## Included screens
- Sign up / Log in UI
- Editor / Client role selection
- English / Hindi / Gujarati language selector (auth screen)
- Home dashboard
- Projects list demo
- Messages placeholder
- Profile / account page
- Editor profile contact-lock preview
- Subscription plan screen (₹199/month and ₹2,199/year)
- EDITO AI chat UI placeholder

## Run locally
1. Install Flutter SDK.
2. Extract this ZIP.
3. Open a terminal in the extracted `EDITO_App_v1` folder.
4. Run `flutter pub get`
5. Android: `flutter run`
6. Web: `flutter run -d chrome`

## Important: prototype, not production
The current project is a front-end demo. Authentication, Gmail/phone OTP, database, real chat, payment processing, AI API, contact permissions, one-free-deal enforcement, fraud prevention and customer care are NOT connected yet.

Before public launch, implement all security-critical rules on a trusted backend (e.g. Supabase Edge Functions / Firebase Cloud Functions). Do not expose private contact data to free users in API responses. Enforce one free deal per account server-side, verify subscription receipts server-side, and comply with Google Play billing requirements for Android digital subscriptions. Device/IP signals should be used for risk detection, not as the sole identity proof.
