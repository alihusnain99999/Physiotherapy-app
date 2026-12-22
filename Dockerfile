# =============================================================================
# Mobile-Based AI Physiotherapy Assistant — Multi-Stage Docker Environment
# Built directly on Ubuntu 24.04 + official Google Flutter (stable) SDK
# (Replaces deprecated ghcr.io/cirruslabs/flutter images frozen at Flutter 3.44)
# =============================================================================

# -----------------------------------------------------------------------------
# Stage 1: Base Ubuntu 24.04 + Official Flutter Stable SDK + SQLite FFI runtime
# -----------------------------------------------------------------------------
FROM ubuntu:24.04 AS base

ENV DEBIAN_FRONTEND=noninteractive
ENV FLUTTER_HOME=/opt/flutter
ENV PUB_CACHE=/root/.pub-cache
ENV PATH="${FLUTTER_HOME}/bin:${FLUTTER_HOME}/bin/cache/dart-sdk/bin:${PATH}"

# Install minimal system dependencies + SQLite shared libs for sqflite_common_ffi
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    git \
    python3 \
    unzip \
    xz-utils \
    zip \
    libglu1-mesa \
    libsqlite3-0 \
    libsqlite3-dev \
    sqlite3 \
    && rm -rf /var/lib/apt/lists/*

# Install official pre-compiled Flutter stable SDK from Google's release manifest
# (Avoids shallow-clone '0.0.0-unknown' bugs and deprecated third-party images)
RUN set -eux; \
    ARCHIVE_URL=$(python3 -c "import json, urllib.request; d=json.loads(urllib.request.urlopen('https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json').read()); h=d['current_release']['stable']; r=next(x for x in d['releases'] if x['hash']==h); print(d['base_url'] + '/' + r['archive'])"); \
    curl -fsSL "${ARCHIVE_URL}" -o /tmp/flutter.tar.xz; \
    tar -xf /tmp/flutter.tar.xz -C /opt; \
    rm -f /tmp/flutter.tar.xz; \
    git config --global --add safe.directory '*'; \
    flutter config --no-analytics; \
    flutter --version

WORKDIR /app

# Copy dependency manifests first for fast Docker layer caching
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

# -----------------------------------------------------------------------------
# Stage 2: Static Analysis & Automated Unit/SQLite Test Runner
# -----------------------------------------------------------------------------
FROM base AS tester

COPY . .

# Default command runs static analysis + all 14 unit & SQLite FFI tests
CMD ["sh", "-c", "flutter analyze --no-fatal-infos && flutter test --coverage"]

# -----------------------------------------------------------------------------
# Stage 3: Android Debug APK Builder (adds OpenJDK 17 + Android SDK 35)
# -----------------------------------------------------------------------------
FROM base AS builder

ENV JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
ENV ANDROID_HOME=/opt/android-sdk
ENV ANDROID_SDK_ROOT=/opt/android-sdk
ENV PATH="${JAVA_HOME}/bin:${ANDROID_HOME}/cmdline-tools/latest/bin:${ANDROID_HOME}/platform-tools:${PATH}"

RUN apt-get update && apt-get install -y --no-install-recommends \
    openjdk-17-jdk-headless \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p "${ANDROID_HOME}/cmdline-tools" \
    && curl -fsSL https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip -o /tmp/cmdline-tools.zip \
    && unzip -q /tmp/cmdline-tools.zip -d "${ANDROID_HOME}/cmdline-tools" \
    && mv "${ANDROID_HOME}/cmdline-tools/cmdline-tools" "${ANDROID_HOME}/cmdline-tools/latest" \
    && rm -f /tmp/cmdline-tools.zip \
    && yes | sdkmanager --licenses >/dev/null 2>&1 || true \
    && sdkmanager "platform-tools" "platforms;android-35" "build-tools;35.0.0"

COPY . .

# Keep Gradle heap container-friendly (works smoothly on 3.8-4 GB Docker Desktop RAM)
RUN sed -i 's/-Xmx8G/-Xmx2G/g; s/-XX:MaxMetaspaceSize=4G/-XX:MaxMetaspaceSize=768m/g' android/gradle.properties

# Output APK into /output (mounted to ./docker-output on the host via docker-compose)
CMD ["sh", "-c", "mkdir -p /output && flutter build apk --debug && cp build/app/outputs/flutter-apk/app-debug.apk /output/physio-assistant-debug.apk && echo 'APK ready at ./docker-output/physio-assistant-debug.apk'"]
