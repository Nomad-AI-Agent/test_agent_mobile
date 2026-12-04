<p align="center">
  <img src="docs/showcase/nomad_showcase.png" alt="Nomad: your AI tester that never sleeps" width="100%">
</p>

<h1 align="center">Nomad: AI Test Agent for mobile</h1>

<p align="center">
  Describe a user journey in plain language. Nomad's AI agent tests your web app like a real person,<br>
  and you watch every step live from your phone, with screenshots, a final verdict and a recording.
</p>

<p align="center">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-3.11-0175C2?logo=dart&logoColor=white">
  <img alt="Riverpod" src="https://img.shields.io/badge/State-Riverpod%203-00B4AB">
  <img alt="Platforms" src="https://img.shields.io/badge/Platforms-Android%20%7C%20iOS-black">
</p>

---

## What is Nomad?

Nomad is an AI testing agent. You give it a starting URL and a user story, for example
*"User signs up, adds an item to the cart and checks out"*. It opens a real browser,
reads the interface, and works through the journey the way a careful human tester would.

This repository is the **mobile app**. It lets you start runs, follow them live, and review
the results from anywhere. The web dashboard lives in
[Test-Agent-Frontend](https://github.com/Nomad-AI-Agent/Test-Agent-Frontend), and both talk
to the same backend.

## Features

| | |
|---|---|
| **Plain-language runs** | Pick a URL (or several roles: *customer*, *admin*…), write the story, tap **Launch run**. Example stories help you get started. |
| **Live execution** | Steps stream in real time over Server-Sent Events. A live frame shows what the agent sees, updated with each step's screenshot. |
| **Run control** | Pause (with a saved checkpoint), resume, or stop a run while it's going. |
| **Clear verdicts** | A pass/fail verdict, duration, passed and failed steps, and the agent's written analysis. |
| **Screenshots and recording** | Every step's screenshot, zoomable full screen. Watch the full recording of a finished run. |
| **Projects** | Group runs into projects, with a pass-rate ring per project. Start a new run straight from a project. |
| **Dashboard and history** | Success rate, recent runs, and a searchable history filtered by status and grouped by day. |
| **Works offline** | Projects and runs are cached locally (Drift/SQLite) and refresh when you're back online. |
| **Light and dark** | Same black-and-white design system as the web app, dark by default. |

## How a run works

```text
Run tab ──► POST /api/runs ──► run_id
                                 │
                                 ▼
          Live screen ◄── GET /api/runs/{id}/stream   (SSE: step · paused · resumed ·
                │                                      cancel_requested · finished · done)
                │   step screenshots:  /screenshot/{run_id}/{file}
                ▼
          Report  ──► verdict · analysis · steps · recording (/video/{run_id})
```

## Tech stack

| Area | Packages |
|---|---|
| UI | Flutter, `flutter_screenutil`, custom design system (Newsreader + Inter) |
| State and DI | `flutter_riverpod` 3 (Notifier / AsyncNotifier, families) |
| Navigation | `go_router` |
| Networking | `dio`, `retrofit`, SSE client on top of `dio` streams |
| Models | `freezed`, `json_serializable` |
| Local data | `drift` (SQLite), `shared_preferences`, `flutter_secure_storage` (auth token) |
| Media | `video_player` |
| Connectivity | `connectivity_plus` |

## Architecture

Feature-first **Clean Architecture** with four layers and one dependency rule:
**core ← shared ← features ← app**. Each layer may only import the layers to its left.

```text
lib/
├── main.dart              # bootstrap only
├── app/                   # composition root: the only place that knows every feature
│   ├── app.dart           # NomadApp: theme, router, session-ended handling
│   ├── app_overrides.dart # wires core abstractions to feature implementations
│   └── router/            # go_router config, initial route
├── core/                  # infrastructure, no business logic
│   ├── auth/              # token store, session, sign-out, user-data caches
│   ├── network/           # Dio + interceptors, API constants, errors, connectivity
│   ├── storage/           # Drift database (tables, DAOs), preferences
│   ├── data/              # fetch strategies (network/cache-first), small state helpers
│   └── design/            # theme, colour tokens, shared widgets, assets
├── shared/
│   ├── routes.dart        # route names used by every feature
│   └── runs/              # the run module: models, RunRepo facade, live stream, run cards
└── features/              # one folder per screen area, each with data / domain / presentation
    ├── splash/  onboarding/  auth/  navigation/
    ├── dashboard/  run/  run_details/  history/
    └── projects/  project_details/
```

Repositories pick where data comes from with a **fetch strategy** (network-first or
cache-first) and keep an offline copy in Drift. Screens read state through Riverpod
providers, and everything about runs goes through the `RunRepo` facade.

## Notifications

The bell on the dashboard shows the latest 3 notifications; **See all** opens the
Notifications screen. Today they come from **push messages** (Firebase Cloud Messaging)
received by the device and stored locally. The backend does not have notification or
invitation endpoints yet; this is the contract the app expects.

**Push payload** (`data` fields of the FCM message):

| `type` | Extra fields | Shown as |
|---|---|---|
| `run_finished` | `run_id` | Tapping opens that run's report (`/run/{run_id}`) |
| `invitation` | `invitation_id`, `project_name`, `inviter_name` | Accept / Decline buttons |
| `run_input` | `run_id`, `prompt`, `input_type`, `target` | **Reply** and **Skip** in the notification; the answer goes to `POST /api/runs/{run_id}/input` |
| anything else | | Plain notification |

Any message may also carry `link`, an in-app path such as `/run/abc` or
`/projectDetails/p1`; tapping the notification opens it. This works whether the app was
open, in the background or closed.

**Duplicates.** Send a `notification_id` in `data` that stays the same if the same event is
sent again, and use it as the Android `notification.tag` (and the iOS `apns-collapse-id`).
The app already merges repeats of the same event (by `notification_id`, else by `run_id` /
`invitation_id`). The tag also makes the phone replace the tray notification it shows
while the app is in the background, instead of stacking a second one.

**When a run finishes**, the backend should send a `run_finished` push to the user's
devices. The app reports its Firebase installation ID through `sendToken` in
`push_notification_service.dart`, which still needs a backend endpoint to store it.

**When a run needs the user's input**, the backend should send a `run_input` push to the
user's devices. On Android, send it **data-only** (no `notification` block). The app then
shows it with a reply box (Reply / Skip), like a chat message, even when the app is closed.
If the push has a `notification` block, Android shows it without the reply box. On iOS, send
an alert push with `aps.category = "run_input"`. Password and PIN questions get an
"Answer in app" button instead of a reply box.

**Invitation answers** (to be added to the backend, authenticated like other calls):

```text
POST /api/invitations/{invitation_id}/accept
POST /api/invitations/{invitation_id}/decline
```

Until these exist, Accept / Decline show the server's error and the invitation stays pending.

## Getting started

**Requirements:** Flutter 3.50+ (Dart 3.11+), Android Studio or Xcode, and a device or emulator.

```bash
git clone https://github.com/Nomad-AI-Agent/test_agent_mobile.git
cd test_agent_mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

**Backend URL.** The app talks to the production API by default
(`lib/core/network/api_const.dart`). To use another server, pass it at build time; no code
change or code generation is needed:

```bash
flutter run --dart-define=API_BASE_URL=https://your-server.example.com/api
```

**Useful commands**

```bash
flutter run --profile                 # real-speed build for checking animations
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols  # Play Store build
dart run flutter_launcher_icons       # regenerate app icons from assets/icon/
python3 docs/showcase/make_showcase.py  # regenerate the README banner
```

## Release signing (Android)

Release builds are signed with the key described in `android/key.properties`
(never committed). Create the key once and keep it and its passwords somewhere safe:
losing it means you can't update the app on Google Play.

```bash
keytool -genkey -v -keystore ~/nomad-upload-keystore.jks -keyalg RSA \
  -keysize 2048 -validity 10000 -alias upload
```

`android/key.properties`:

```properties
storeFile=/home/you/nomad-upload-keystore.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

Without this file, release builds fall back to the debug key (fine locally, rejected by
Google Play). Keep `build/symbols` from each release: it's needed to read crash stack
traces from obfuscated builds.

## Related repositories

- **Web dashboard:** [Nomad-AI-Agent/Test-Agent-Frontend](https://github.com/Nomad-AI-Agent/Test-Agent-Frontend)
- **Mobile app:** this repository
