# LX Music

Premium music streaming and creator-platform prototype by **LX Obsidian Labs**.

LX Music explores a modern African-focused listening experience that combines local music playback, streaming-oriented product flows, and creator/community features in one Flutter Android app.

> **Status:** Active prototype / early development. This repository contains product direction, UI flows, and backend scaffolding; it is not presented as a production-ready release.

## Why this project matters

- **Product thinking:** combines listening, creator tools, and social engagement in a single mobile product.
- **Mobile engineering:** Flutter/Dart codebase structured around providers, services, models, and screen-based feature areas.
- **Platform work:** Android project setup, audio playback integration, permissions/media access, and local persistence.
- **Backend exploration:** includes a `backend/` workspace for service-side development alongside the client app.

## Current feature areas (from codebase/docs)

- Local music scanning and playback foundations (`just_audio`, `audio_service`, device media access)
- Authentication and onboarding flows
- Home / explore / library / profile experiences
- Playlist and listening-state management
- Creator and community-oriented screens (profile, studio/upload, messaging/social concepts)
- Product, architecture, QA, and UI audit documentation in [`docs/`](./docs)

## Tech stack

| Area | Tools |
|---|---|
| Mobile app | Flutter, Dart |
| State management | Provider |
| Audio | just_audio, audio_service, audio_session |
| Local data | sqflite, shared_preferences, path/path_provider |
| Media/device | file_picker, image_picker, permission_handler, on_audio_query |
| Networking/utilities | http, crypto, uuid, intl |
| Platform | Android (Flutter project structure) |

## Repository structure

```text
lib/        Flutter application source (screens, providers, services, models, theme, widgets)
android/    Android host project
backend/    Backend/service workspace (in progress)
docs/       Architecture, master plan, QA acceptance, product copy/policy, research
assets/     App assets
test/       Flutter tests
```

## Getting started

### Prerequisites

- Flutter SDK (Dart `^3.9.0` per `pubspec.yaml`)
- Android Studio / Android SDK
- A connected Android device or emulator

### Run locally

```bash
git clone https://github.com/lx-obsidian-labs/lx-music.git
cd lx-music
flutter pub get
flutter run
```

### Useful commands

```bash
flutter analyze
flutter test
flutter build apk
```

## Documentation

- [Architecture](./docs/ARCHITECTURE.md)
- [Master plan](./docs/MASTER_PLAN.md)
- [Product copy & policy](./docs/PRODUCT_COPY_AND_POLICY.md)
- [QA acceptance](./docs/QA_ACCEPTANCE.md)
- [Research / premium spec](./docs/RESEARCH_PREMIUM_SPEC.md)
- [UI audit](./docs/SUNNY_UI_AUDIT.md)

## Engineering notes

This repo reflects real product iteration. Some areas are exploratory and still being hardened (backend integration, production auth/payments, end-to-end QA, release pipeline). Planned work should be tracked through issues/PRs rather than treated as shipped capability.

## Maintainer

Built by [Nathan Vilane](https://github.com/lx-obsidian-labs) / LX Obsidian Labs.

- Portfolio: https://github.com/lx-obsidian-labs
- Company: https://www.lxobsidianportal.co.za
- Contact: vilanenathan@gmail.com
