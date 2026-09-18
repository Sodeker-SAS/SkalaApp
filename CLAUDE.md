# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
flutter pub get        # install dependencies
flutter analyze        # lint (flutter_lints via analysis_options.yaml)
flutter test           # run tests — no test/ directory exists yet in this repo
flutter run -d <id>    # run on a device/emulator (flutter devices to list)
flutter run -d android
flutter run -d ios
```

There is no test suite yet (`test/` doesn't exist), so `flutter test` currently has nothing to run.

## Architecture

Skala is a Flutter app (offline-first) for managing construction-site material deliveries. It talks to a backend over HTTP (the backend's stack and database are not documented/known from this repo).

### Layers

Clean Architecture with dependencies pointing inward, under `lib/`:

```
presentation/  → UI: page/, controller/, widgets/, theme/, utils/ (UI-only mapping, no business rules)
application/   → use cases, one folder per module (auth, obras, remisiones, seguimiento, sync, ...)
domain/        → entities/ and repositories/ (interfaces only) — no flutter/http/sqflite imports
data/          → datasources/ + *_repository_impl.dart per module, implementing domain/repositories
core/          → cross-cutting: di/, network/, auth/, error/, logging/, background/, config/, media/, text/
```

Dependency rule: `presentation → application → domain ← data`. `domain` never imports `data`, `presentation`, or `package:flutter`. `presentation` never instantiates concrete datasources/repos — it receives use cases/contracts via DI.

Note: the domain folder was historically named `domian` (typo) and was renamed to `domain` in a recent refactor (see git log `renombrar domian a domain`). Some older `.claude`/`.cursor` skill docs still reference `domian/` — the actual folder on disk is `domain/`.

### Dependency injection

No DI framework — manual composition roots under `lib/core/di/`, one file per module/feature (`*_composition.dart`, e.g. `auth_composition.dart`, `remisiones_composition.dart`, `sync_composition.dart`, `network_composition.dart`, `background_sync_composition.dart`). Each wires `datasource → repository impl → use case` and exposes factory functions/top-level singletons consumed by `presentation`. `app_composition.dart` is the umbrella that the app entry point pulls from.

### Bootstrap and routing

`lib/main.dart` → loads `.env` via `AppEnv`, initializes date formatting (`es`), registers `AppLogger`, then `runApp(MainApp())`.

`lib/app/app_go.dart` (`MainApp`) owns:
- `AppLifecycleSyncObserver` — flushes pending sync on app resume.
- `startAppConnectivity()` — starts the connectivity monitor (see Sync below).
- `GoRouter` with all routes declared in one place (`/login`, `/menu`, `/listado_obras`, `/submennu_obra`, `/listado_remision`, `/scaner`, `/info_estructura`, `/firma`, `/instalar`, `/listado_estructura`, `/seguimiento`, `/noconformidades`, `/noconformidad_registro`). Session is restored via `createRestaurarSesionUseCase()`; routes are private by convention (no session → `/login`).

### Offline-first sync

Data is saved to SQLite first (with pending flags) and drained to the backend when there's session + connectivity. There is no single bidirectional "sync everything" — each domain has its own queue/service:

- Push: `FlushPendingSync` (built in `network_composition.dart`) fans out to per-domain repos: recepción/remisión, etiqueta, firma, instalación, seguimiento.
- Pull: separate from push — screens (obras list, remisión detail) fetch from the backend when online and cache into SQLite; no push/pull orchestration in common.

Triggers for push (no fixed polling interval — reactive to events or checked on demand):
- App resume → `AppLifecycleSyncObserver.onResumed` → `flushPendingSyncNow()`.
- Connectivity regained while the app process is alive → `ConnectivityMonitor` (`core/network/connectivity_monitor.dart`) listens to `connectivity_plus`'s `onConnectivityChanged` event stream and flushes on the offline→online transition.
- App closed/killed → `WorkManager` periodic task (`core/di/background_sync_composition.dart`, `core/background/background_sync_dispatcher.dart`), minimum interval 15 min (Android floor for `PeriodicWorkRequest`), requires `NetworkType.connected`. On failure it returns `false` so WorkManager retries with backoff. This is the fallback path when no in-memory listener is running.

### Backend access

`lib/core/network/api_client.dart` wraps `http` for calls to the backend; base host comes from `.env` (`AppEnv.hostApp`). Session/token comes from `AuthSessionStore` (`core/auth/`); `EnsureRemoteSession` renews it before privileged calls. Auth failures (`401`) raise `AuthException` from `core/error/app_exception.dart`, mapped to user-facing messages via `ErrorMapper`.

## Project conventions (enforced by `.claude`/`.cursor` skills — apply to every code change)

- Max 300 lines per application `.dart` file (excludes generated code). Extract in the same change if a diff would exceed it.
- One responsibility per file — never mix UI, HTTP/backend calls, image handling, and business rules in the same file.
- New/touched variable, parameter, and field names must be in English; UI copy and comments may stay in Spanish.
- Use `AppLogger.instance` (with a stable `tag`) for logging — no bare `debugPrint()` outside `core/logging/`.
- Minimal, surgical diffs that preserve existing behavior unless the fix explicitly requires a behavior change.
