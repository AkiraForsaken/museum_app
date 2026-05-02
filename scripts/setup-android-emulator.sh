#!/usr/bin/env bash
# One-shot setup: Android cmdline-tools + emulator + AVD on Linux (Debian/Ubuntu/Parrot).
# After running this, you can `flutter run` against an Android emulator without Android Studio.
#
# Usage:  bash scripts/setup-android-emulator.sh
# Prereq: Flutter on PATH, sudo password (for kvm group + apt deps), ~5GB disk free.

set -euo pipefail

ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
CMDLINE_VERSION="11076708"   # bump if Google releases newer; see developer.android.com/studio
API_LEVEL="34"
AVD_NAME="pixel34"
DEVICE_PROFILE="pixel_6"
SYSTEM_IMAGE="system-images;android-${API_LEVEL};google_apis;x86_64"

log() { printf "\n\033[1;36m▶ %s\033[0m\n" "$*"; }
warn() { printf "\033[1;33m! %s\033[0m\n" "$*"; }
die() { printf "\033[1;31m✗ %s\033[0m\n" "$*" >&2; exit 1; }

# 0. Sanity checks
log "Checking prerequisites…"
command -v flutter >/dev/null || die "flutter not on PATH. Run: source ~/.bashrc"
command -v curl >/dev/null || sudo apt install -y curl
command -v unzip >/dev/null || sudo apt install -y unzip
[[ -e /dev/kvm ]] || die "/dev/kvm missing. CPU virtualization (AMD-V/VT-x) must be enabled in BIOS."
egrep -q '(vmx|svm)' /proc/cpuinfo || die "CPU has no vmx/svm flag. Cannot run accelerated emulator."
# sdkmanager only supports JDK 8/11/17. Newer JDKs (21/25) crash it silently.
JDK17_HOME="/usr/lib/jvm/java-17-openjdk-amd64"
if [[ ! -d "$JDK17_HOME" ]]; then
  log "Installing OpenJDK 17 (sdkmanager needs it; system JDK is too new)…"
  sudo apt install -y openjdk-17-jdk-headless
fi
export JAVA_HOME="$JDK17_HOME"
export PATH="$JAVA_HOME/bin:$PATH"
java -version 2>&1 | head -1

# 1. KVM group
if ! groups | grep -qw kvm; then
  log "Adding $USER to kvm group (needs sudo)…"
  sudo usermod -aG kvm "$USER"
  warn "You must LOG OUT and back in (or reboot) for kvm group to take effect."
  warn "Or run 'newgrp kvm' in a fresh shell before running emulator."
fi

# 2. Download cmdline-tools if absent
if [[ ! -d "$ANDROID_HOME/cmdline-tools/latest/bin" ]]; then
  log "Downloading Android cmdline-tools (~150MB)…"
  mkdir -p "$ANDROID_HOME/cmdline-tools"
  TMPZIP="$(mktemp --suffix=.zip)"
  curl -L -o "$TMPZIP" "https://dl.google.com/android/repository/commandlinetools-linux-${CMDLINE_VERSION}_latest.zip"
  unzip -q "$TMPZIP" -d "$ANDROID_HOME/cmdline-tools/"
  rm "$TMPZIP"
  mv "$ANDROID_HOME/cmdline-tools/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest"
fi

# 3. PATH (idempotent — keyed off a stable marker comment that has no shell vars)
ANDROID_RC_MARKER="# Android SDK (added by museum_app/scripts/setup-android-emulator.sh)"
if ! grep -qF "$ANDROID_RC_MARKER" ~/.bashrc; then
  log "Persisting Android PATH to ~/.bashrc"
  cat >> ~/.bashrc <<EOF

$ANDROID_RC_MARKER
export ANDROID_HOME=\$HOME/Android/Sdk
export PATH="\$ANDROID_HOME/cmdline-tools/latest/bin:\$ANDROID_HOME/platform-tools:\$ANDROID_HOME/emulator:\$PATH"
EOF
fi
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"

# 4. SDK packages
# `yes | sdkmanager` triggers SIGPIPE when sdkmanager closes stdin → with
# `pipefail` it kills the script. Wrap with `|| true` and disable pipefail.
log "Accepting SDK licenses…"
set +o pipefail
yes | sdkmanager --licenses >/dev/null || true
set -o pipefail

log "Installing platform-tools, platforms;android-${API_LEVEL}, build-tools, emulator, system image (~3GB)…"
sdkmanager \
  "platform-tools" \
  "platforms;android-${API_LEVEL}" \
  "build-tools;${API_LEVEL}.0.0" \
  "emulator" \
  "$SYSTEM_IMAGE"

# 5. Create AVD if missing
if ! avdmanager list avd 2>/dev/null | grep -q "Name: $AVD_NAME"; then
  log "Creating AVD '$AVD_NAME' (device: $DEVICE_PROFILE, API $API_LEVEL)…"
  echo "no" | avdmanager create avd -n "$AVD_NAME" -k "$SYSTEM_IMAGE" --device "$DEVICE_PROFILE" --force
else
  log "AVD '$AVD_NAME' already exists — skipping."
fi

# 6. Tell Flutter where the SDK lives + accept licenses
log "Configuring Flutter…"
flutter config --android-sdk "$ANDROID_HOME"
set +o pipefail
yes | flutter doctor --android-licenses >/dev/null || true
set -o pipefail
flutter doctor

cat <<EOF

\033[1;32m✓ Done.\033[0m

To boot the emulator:
  emulator -avd $AVD_NAME &

To run the app on it (in repo root):
  flutter run

If 'emulator' command is not found in this shell, open a NEW terminal
(so ~/.bashrc reloads) — or run:  source ~/.bashrc

If you see KVM permission errors, log out and log back in to apply the
'kvm' group membership.
EOF
