# SomTalent

A mobile app connecting Somaliland youth with global remote jobs and
freelance opportunities — profile building, job discovery, voice-recorded
cover letters, career support, and Telesom ZAAD-based earnings, all backed by
Firebase.

Built for [assignment context: ALU Mobile Application Development, Final
Project] as a Flutter + Firebase app implementing Clean Architecture with
Riverpod for state management.

## Getting started

### Prerequisites
- Flutter 3.41+ / Dart 3.11+ (`flutter --version` to check)
- An Android emulator or physical device (this app targets **mobile only** —
  see note below)
- A Firebase project — see [`docs/FIREBASE_SETUP.md`](docs/FIREBASE_SETUP.md)
  for the full walkthrough (create project, enable Email/Password + Google
  auth, enable Firestore, run `flutterfire configure`, deploy rules)

### Run it

```bash
flutter pub get
flutter run   # pick an Android emulator/device when prompted
```

> **Web/desktop are intentionally out of scope.** This is a Mobile
> Application Development project; the Firebase config, security rules, and
> demo are all built and verified against Android.

### Tests, formatting, and lint

```bash
flutter test        # 14 tests: unit (Validators) + widget (PrimaryButton, AppTextField)
dart format lib test
flutter analyze      # 0 issues
```

## Architecture

Clean Architecture, feature-first:

```
lib/
  core/                     # theme, router, shared widgets, error mapping, SharedPreferences service
  features/
    auth/                   # sign up, sign in, Google Sign-In, password reset
      data/                 # Firebase-facing data sources, models, repository impls
      domain/               # entities, repository interfaces — no Firebase imports here
      presentation/         # Riverpod providers/controllers, screens, widgets
    onboarding/              # 5-step profile builder wizard
    jobs/                    # job marketplace, job detail, apply (incl. voice-to-text), applications
    dashboard/                # home shell (bottom nav) + dashboard screen
    earnings/                 # balance, transaction history, ZAAD withdrawal requests
    career_support/           # guidance articles, mentorship booking
    messages/                  # real-time support chat
    notifications/             # in-app notifications
    settings/                   # theme/language/notifications preferences
  app.dart, main.dart
```

Every feature follows the same three layers:
- **domain** — plain Dart entities and abstract repository interfaces; zero
  Firebase imports, so this layer is trivially unit-testable and swappable.
- **data** — Firestore/Auth-facing data sources, `*Model` classes
  that map to/from Firestore documents, and repository implementations.
- **presentation** — Riverpod `Notifier`/`AsyncNotifier` controllers and
  screens/widgets. Screens are `ConsumerWidget`s wherever no local
  controller/text-field lifecycle is needed; `ConsumerStatefulWidget` is used
  only where `TextEditingController`s or platform plugin instances
  (`SpeechToText`) require it — business/app state itself always lives in
  Riverpod, never in `setState`.

State management is **Riverpod** (`flutter_riverpod`, no code generation —
see "Known Limitations" for why), chosen over BLoC for less boilerplate
while keeping the same separation of concerns the BLoC folder structure in
the course video demonstrates.

## Database

See [`docs/ERD.md`](docs/ERD.md) for the full ER diagram and the exact
mapping from each entity to its Firestore collection path. Summary:

| Collection | Purpose |
|---|---|
| `users/{uid}` | Auth-linked account info |
| `profiles/{uid}` | Skills, education, languages, CV/portfolio references |
| `profiles/{uid}/files/{fileId}` | Base64-encoded CV/portfolio file content |
| `jobs/{jobId}` | Job listings |
| `applications/{id}` | Job applications (top-level, queried by `uid`) |
| `users/{uid}/savedJobs`, `transactions`, `notifications`, `careerMeetings` | Owner-scoped subcollections |
| `careerResources/{id}` | Public read-only guidance content |
| `conversations/{id}/messages` | Support chat |

## Security rules

`firestore.rules` (repo root) implements owner-only access throughout:

- **`users/{uid}` and `profiles/{uid}`**: only the signed-in user with
  matching `uid` may read or write their own document.
- **Subcollections** (`savedJobs`, `transactions`, `notifications`,
  `careerMeetings`, `profiles/{uid}/files`) inherit the same owner check via
  the parent path. `transactions` additionally disallows `update`/`delete`
  entirely once created, so a client can never edit its own financial
  history — it can only ever append new records. `profiles/{uid}/files`
  additionally caps `base64Data` length on `create` as a server-side backstop
  for the client-side file-size limit (see "Known Limitations").
- **`applications`**: a user can create an application with their own `uid`
  and read only applications where `resource.data.uid == request.auth.uid`;
  no client-side update/delete (status changes are a reviewer-side concern,
  out of scope for this app).
- **`jobs` and `careerResources`**: readable by any signed-in user, writable
  by nobody from the client — this is centrally managed reference data.
- **`conversations`/`messages`**: readable/writable only by users listed in
  that conversation's `participantIds`.

This directly satisfies the "restrict unauthorized access" requirement:
every read/write is scoped to `request.auth.uid` matching the resource's
owner, with no collection left open to arbitrary writes.

## Known Limitations and Future Work

- **CV/portfolio files are stored in Firestore (base64), not Firebase Cloud
  Storage.** Cloud Storage for Firebase now requires the paid Blaze plan for
  any usage at all, which this project deliberately avoids to keep the
  Firebase project on the free Spark plan. The trade-off is a hard 700KB
  per-file cap (Firestore's 1MiB document limit, minus base64 overhead and
  headroom) enforced both client-side (`ProfileRemoteDataSource`) and in
  `firestore.rules`. Fine for CVs and reasonably-sized images; migrating to
  Cloud Storage later is a small, contained change (only
  `ProfileRemoteDataSource.uploadDocument` and its call sites would need to
  move from writing Firestore docs to `Reference.putData`).
- **Apple Sign-In is UI-only.** The button appears (matching the Figma
  prototype) but is inert — the assignment requires two working methods
  (Email/Password + Google), and Apple Sign-In needs a paid Apple Developer
  account we don't have for this project. Tapping it shows an explanatory
  snackbar rather than failing silently.
- **Phone/OTP verification isn't implemented.** Firebase Phone Auth needs
  billing enabled and reCAPTCHA/SafetyNet setup beyond this project's scope;
  email verification (sent automatically on sign-up) covers the "verify the
  user owns this identity" requirement instead.
- **Messaging is a single support/mentor thread per user**, not general
  user-to-user chat — there's no employer side to this app yet, so there's
  no second real participant to message. The data model (`conversations`
  with a `participantIds` array) supports extending this later.
- **"Recommended for You" jobs are not personalized** — they're simply the
  most recent open listings. A real recommendation engine (matching against
  the user's `skills`) is future work.
- **`jobs` and `careerResources` have no in-app authoring UI** — they're
  seeded by whoever manages the Firebase project (see
  `docs/FIREBASE_SETUP.md` §6). A future version could add an employer/admin
  role.
- **Earnings are real but empty for new accounts** — there's no "mark a job
  complete and get paid" flow yet (no employer side), so a fresh account
  legitimately shows $0 rather than a faked balance. Withdrawal requests are
  fully functional and create real Firestore transaction documents.
- **Riverpod without code generation.** `riverpod_generator` currently
  requires a newer `analyzer` than this Flutter SDK's pinned `meta` version
  allows, so providers are hand-written `Notifier`/`AsyncNotifier` classes
  instead of `@riverpod`-annotated ones. Functionally equivalent, just more
  boilerplate per provider.
