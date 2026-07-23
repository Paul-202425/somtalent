# Firebase Setup

The repo ships with a **placeholder** `lib/firebase_options.dart` so the app
compiles out of the box. Follow these steps to point it at a real Firebase
project before running the app.

## 1. Create the Firebase project

1. Go to the [Firebase console](https://console.firebase.google.com/) → **Add project** → name it (e.g. `somtalent-app`).
2. Google Analytics is optional — skip it unless your team wants it.

## 2. Enable Authentication providers

In **Build → Authentication → Sign-in method**, enable:
- **Email/Password**
- **Google**

## 3. Create Firestore

- **Build → Firestore Database → Create database** (start in production mode — rules are provided below).

> **No Cloud Storage needed.** Firebase Storage now requires the paid Blaze
> plan for any usage, so this project deliberately stores CV/portfolio files
> as base64 in Firestore instead (capped at 700KB/file — see README "Known
> Limitations"). Skip enabling Storage entirely unless you plan to migrate
> away from this approach.

## 4. Run FlutterFire CLI

From the project root, with the Firebase CLI and FlutterFire CLI installed
(`dart pub global activate flutterfire_cli`):

```bash
flutterfire configure
```

Select the project you just created and the platforms you're targeting
(Android + iOS at minimum — **not web**, per the assignment's mobile-only
requirement). This **overwrites `lib/firebase_options.dart`** with real
credentials and drops `google-services.json` / `GoogleService-Info.plist`
into the platform folders. Nothing else in the codebase needs to change.

## 5. Deploy security rules

The rules live at the repo root (`firestore.rules`) and are already written
to match `docs/ERD.md`'s collections exactly:

```bash
firebase deploy --only firestore:rules
```

(Requires `firebase init` once, pointing at the same project, if you haven't
linked the CLI to it yet.)

## 6. Seed demo content (optional but recommended for the video demo)

Two collections are populated by the app itself as users interact with it
(`applications`, `users/{uid}/transactions`, etc.), but two are meant to be
seeded centrally since there's no in-app "post a job" or "publish an
article" flow for this MVP:

- **`jobs`** — add a few documents by hand in the Firestore console matching
  the shape in `docs/ERD.md` (title, company, description, remote, payRateMin,
  payRateMax, payRateUnit, skillsRequired, category, status: "open", postedAt).
- **`careerResources`** — a few CV/interview-prep tips (type, title, content,
  order).

Without seeding, the app still runs correctly — the Job Marketplace and
Career Support screens just show their empty states.

## 7. Google Sign-In on Android

`flutterfire configure` handles most of this, but Google Sign-In on Android
additionally requires your debug (and release) SHA-1/SHA-256 certificate
fingerprints registered on the Firebase project (**Project settings → Your
apps → Add fingerprint**). Get the debug fingerprint with:

```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

Without this step, email/password auth still works but Google Sign-In will
fail on Android with a `DEVELOPER_ERROR`.
