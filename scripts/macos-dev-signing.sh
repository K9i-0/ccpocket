#!/usr/bin/env bash
# Refreshes the signing profile of the macOS development app ("Sozoro Dev",
# bundle id com.k9i.ccpocket.dev) so that `flutter run -d macos` and
# `flutter build macos --debug` can sign it.
#
# Run it when a macOS debug build fails with
#   Provisioning profile "..." doesn't include signing certificate "..."
# or "No profiles for 'com.k9i.ccpocket.dev' were found". That happens on a
# new machine and whenever the Apple Development certificate is renewed: the
# Flutter tool does not let Xcode update provisioning for macOS, so the
# profile Xcode cached goes stale. This script does one build with
# -allowProvisioningUpdates, which lets Xcode fetch (or create) the profile.
#
# Requires an Apple ID of team X4XA2SC7M4 signed in to Xcode (Settings >
# Accounts). See docs/macos-dev-app.md.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

cd "$ROOT/apps/mobile"
# Generates macos/Flutter/ephemeral, which the Xcode project needs.
flutter pub get >/dev/null

echo "Building once with -allowProvisioningUpdates (takes a few minutes)..."
if ! xcodebuild -workspace macos/Runner.xcworkspace -scheme Runner \
  -configuration Debug -derivedDataPath "$work" \
  -allowProvisioningUpdates build >"$work/build.log" 2>&1; then
  grep -E "error:|BUILD FAILED" "$work/build.log" | sort -u >&2
  exit 1
fi

app="$work/Build/Products/Debug/Sozoro Dev.app"
codesign -dv "$app" 2>&1 | grep -E "^(Identifier|TeamIdentifier|Authority=Apple Development)" || true
echo "Signing profile is ready. Run: (cd apps/mobile && flutter run -d macos)"
