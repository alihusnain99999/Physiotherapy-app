# =============================================================================
# Mobile-Based AI Physiotherapy Assistant — Multi-Stage Docker Environment
# Provides a reproducible Linux + Flutter + Android SDK + SQLite FFI container
# for static analysis, automated unit/DB testing, and Android APK builds.
# =============================================================================

# -----------------------------------------------------------------------------
# Stage 1: Base Flutter + Android SDK + SQLite runtime
# -----------------------------------------------------------------------------
FROM ghcr.io/cirruslabs/flutter:stable AS base

# Install SQLite shared library required by sqflite_common_ffi unit tests
RUN apt-get update && apt-get install -y --no-install-recommends \
    libsqlite3-dev \
    sqlite3 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Disable interactive analytics prompts inside CI/Docker
RUN flutter config --no-analytics

# Copy dependency manifests first for efficient Docker layer caching
# (Auto-upgrades Flutter stable if the base image lags behind pubspec Dart SDK)
COPY pubspec.yaml pubspec.lock ./
RUN flutter --version && (flutter pub get || (flutter channel stable && flutter upgrade --force && flutter pub get))

# -----------------------------------------------------------------------------
# Stage 2: Analyze & Automated Unit/SQLite Test Runner
# -----------------------------------------------------------------------------
FROM base AS tester

COPY . .

# Default command runs static analysis + all 14 unit & SQLite FFI tests
CMD ["sh", "-c", "flutter analyze --no-fatal-infos && flutter test --coverage"]

# -----------------------------------------------------------------------------
# Stage 3: Android Debug APK Builder
# -----------------------------------------------------------------------------
FROM base AS builder

COPY . .

# Keep Gradle heap container-friendly (works smoothly on 3.8-4 GB Docker Desktop RAM)
RUN sed -i 's/-Xmx8G/-Xmx2G/g; s/-XX:MaxMetaspaceSize=4G/-XX:MaxMetaspaceSize=768m/g' android/gradle.properties \
    && (yes | sdkmanager --licenses >/dev/null 2>&1 || true)

# Output APK into /output (mounted to ./docker-output on the host via docker-compose)
CMD ["sh", "-c", "mkdir -p /output && flutter build apk --debug && cp build/app/outputs/flutter-apk/app-debug.apk /output/physio-assistant-debug.apk && echo 'APK ready at ./docker-output/physio-assistant-debug.apk'"]
