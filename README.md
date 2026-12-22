# Mobile-Based AI Physiotherapy Assistant

[![Flutter CI/CD Pipeline](https://github.com/alihusnain99999/Physiotherapy-app/actions/workflows/flutter_ci_cd.yml/badge.svg)](https://github.com/alihusnain99999/Physiotherapy-app/actions/workflows/flutter_ci_cd.yml)
[![Docker Build & Test Pipeline](https://github.com/alihusnain99999/Physiotherapy-app/actions/workflows/docker_ci.yml/badge.svg)](https://github.com/alihusnain99999/Physiotherapy-app/actions/workflows/docker_ci.yml)
[![Ansible Automation Pipeline](https://github.com/alihusnain99999/Physiotherapy-app/actions/workflows/ansible_ci.yml/badge.svg)](https://github.com/alihusnain99999/Physiotherapy-app/actions/workflows/ansible_ci.yml)
![Version](https://img.shields.io/badge/version-v0.3.0-0B6E6E)
![Platform](https://img.shields.io/badge/platform-Android%2010%2B%20(API%2029%2B)-3DDC84)

An offline-first, bilingual (**English & Urdu**) Android physiotherapy assistant built with **Flutter**, a **Kotlin Android native bridge**, and a relational **SQLite** database (`physio_assistant.db`).

## Key Capabilities (`v0.3.0`)
* **Secure Patient Accounts & Profiles:** Registration/login with salted stretched SHA-256 (`crypto`) and relational SQLite persistence (`users`, `app_session`, `patients`, `consents`, `intake_records`, `exercise_sessions`) scoped strictly by `profile_id`.
* **Bilingual Input & Interactive Body Map:** English, Urdu (with global RTL layout), and Roman Urdu symptom input via interactive Body Map, typing, or native Android Speech-to-Text (`en-US` / `ur-PK`).
* **Severity-Adaptive Exercise Recommendations:** 22 curated exercises across 6 body regions with strictly disjoint sets for **Severe (7–10)**, **Moderate (4–6)**, and **Mild (1–3)** pain levels.
* **Animated Demos & Sequential Audio Guidance:** 60 FPS anatomical animations, Hold/Rest countdown timers, zero-skip sequential Android `TextToSpeech` with `0.5x / 0.75x / 1.0x` speed control, and pre/post pain check-in tracking.

## Mobile DevOps Pipeline
This repository uses **GitHub Actions** (`.github/workflows/flutter_ci_cd.yml`) for lightweight, reproducible Mobile DevOps without external servers:

* **Continuous Integration (CI) & Coverage:** Triggered on every `push` to `main`/`dev` and every `pull_request` to `main`. Runs `flutter pub get`, `flutter analyze --no-fatal-infos`, and `flutter test --coverage` (14 automated unit & SQLite FFI tests), publishing a line-coverage summary and `lcov.info` artifact.
* **DevSecOps Secret Scanning:** Runs **Gitleaks** (`gitleaks/gitleaks-action@v2`) on every push and PR to block accidental leaks of API keys, passwords, or signing keystores.
* **Continuous Delivery (CD):** Builds `app-debug.apk` on `ubuntu-latest` (Java 17 Zulu + stable Flutter) and uploads it as the downloadable `physio-assistant-debug-apk` workflow artifact.
* **Branching Strategy (`main` / `dev`):** Active development happens on `dev` (or feature branches merged into `dev`); verified changes are promoted into `main` via Pull Requests using `.github/PULL_REQUEST_TEMPLATE.md`.
* **Automated Releases:** Pushing a semantic version tag (`v*`, e.g., `v0.3.0`) triggers the gated `release` job (`permissions: contents: write`) to publish a GitHub Release with auto-generated release notes and the attached APK via `softprops/action-gh-release@v2`.
* **Secrets Management:** Signing keystores (`android/key.properties`, `*.jks`, `*.keystore`) and API credentials (`.env`, `google-services.json`) are excluded in `.gitignore`. Safe templates are committed as `android/key.properties.example` and `.env.example` for local setup or GitHub Actions Secrets injection.
* **Docker Containerization:** Multi-stage `Dockerfile` + `docker-compose.yml` package the full Flutter, Android SDK, Java, and SQLite FFI environment into a reproducible Linux container (also verified automatically by `.github/workflows/docker_ci.yml`). Run `docker compose run --rm physio-test` for containerized tests or `docker compose run --rm physio-build` to export the APK to `docker-output/`.
* **Ansible Configuration Management & Automation:** `ansible/` playbooks (`setup_env.yml`, `deploy_pipeline.yml`), inventory (`hosts.ini`), and centralized variables (`group_vars/all.yml`) automate environment provisioning, secret hygiene checks, compliance reporting, and build orchestration — runnable on Windows via `docker compose run --rm physio-ansible` and verified natively on Linux in `.github/workflows/ansible_ci.yml`.
* **Automated Dependency Hygiene:** `.github/dependabot.yml` checks `pub` packages and `github-actions` versions weekly and opens update PRs automatically.
* **Planned Monitoring (Phase 2):** Firebase Crashlytics & anonymized diagnostics are planned once Phase 2 cloud/privacy governance decisions (SRDS OD-05/OD-06) are approved.

See [DEVOPS.md](DEVOPS.md) for the exact Git commands to push branches and trigger an automated `v0.3.0` release.
