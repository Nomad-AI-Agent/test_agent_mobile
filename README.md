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

Feature-first **Clean Architecture**. Each feature keeps its own `data → domain → presentation`
layers, and shared building blocks live in `core/`.

```text
lib/
├── core/
│   ├── network/        # ApiService (Retrofit), API constants, error handling
│   ├── run/            # run models, run repository, SSE stream + run controls
│   ├── local_storage/  # Drift database and DAOs (offline cache)
│   ├── routing/        # go_router routes
│   ├── styles/         # colour tokens (AppPalette) shared with the web app
│   ├── theme/          # light/dark ThemeData, theme mode provider
│   └── widgets/        # shared UI (search, logo, error states…)
└── features/
    ├── splash/  onboarding/  auth/
    ├── navigation/     # floating dock + tab shell
    ├── dashboard/      # success rate, stats, recent runs
    ├── run/            # "launch a test run" form
    ├── run_details/    # live execution + run report
    ├── history/        # searchable, filterable run history
    ├── projects/       # project list, create project
    └── project_details/
```

Each screen is built from small widgets, one per file, and reads its data through Riverpod
providers backed by repositories and use cases.

## Getting started

**Requirements:** Flutter 3.50+ (Dart 3.11+), Android Studio or Xcode, and a device or emulator.

```bash
git clone https://github.com/Nomad-AI-Agent/test_agent_mobile.git
cd test_agent_mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

**Backend URL.** The API address is set in `lib/core/network/api_const.dart` (`baseUrl`).
After changing it, run `build_runner` again: Retrofit copies the URL into the generated client.

**Useful commands**

```bash
flutter run --profile                 # real-speed build for checking animations
flutter build apk --release           # Android release build
dart run flutter_launcher_icons       # regenerate app icons from assets/icon/
python3 docs/showcase/make_showcase.py  # regenerate the README banner
```

## Related repositories

- **Web dashboard:** [Nomad-AI-Agent/Test-Agent-Frontend](https://github.com/Nomad-AI-Agent/Test-Agent-Frontend)
- **Mobile app:** this repository
