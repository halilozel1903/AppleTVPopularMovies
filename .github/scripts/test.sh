#!/usr/bin/env bash
# Builds the app, installs it on a simulator and runs the UI tests in .github/ui-tests against it.
set -euo pipefail
mkdir -p screenshots

# With a key, the tests browse the live catalog. Without one, they check that the app asks for it.
if [ -n "${TMDB_API_KEY:-}" ]; then
  echo "TMDB_API_KEY = $TMDB_API_KEY" > Secrets.xcconfig
fi

if ! xcrun simctl list runtimes available | grep tvOS; then
  xcodebuild -downloadPlatform tvOS
fi

xcodebuild -project AppleTVMovieApp.xcodeproj -scheme AppleTVMovieApp -configuration Debug -sdk appletvsimulator \
  -destination "generic/platform=tvOS Simulator" ARCHS=arm64 CODE_SIGNING_ALLOWED=NO SYMROOT="$PWD/build" -quiet build

# The newest Apple TV.
DEVICE="$(xcrun simctl list devices available -j | python3 -c '
import json, sys
found = [d for r, l in json.load(sys.stdin)["devices"].items() if "tvOS" in r for d in l
         if d["name"].startswith("Apple TV")]
print(found[-1]["udid"] if found else "")')"
if [ -z "$DEVICE" ]; then
  RUNTIME="$(xcrun simctl list runtimes available -j | python3 -c '
import json, sys
print([r["identifier"] for r in json.load(sys.stdin)["runtimes"] if r["platform"] == "tvOS"][-1])')"
  TYPE="$(xcrun simctl list devicetypes -j | python3 -c '
import json, sys
names = {t["name"]: t["identifier"] for t in json.load(sys.stdin)["devicetypes"]}
print(next(names[n] for n in names if n.startswith("Apple TV 4K")))')"
  DEVICE="$(xcrun simctl create "CI Apple TV" "$TYPE" "$RUNTIME")"
fi
xcrun simctl boot "$DEVICE" || true
xcrun simctl bootstatus "$DEVICE" -b > /dev/null
xcrun simctl install "$DEVICE" build/Debug-appletvsimulator/*.app

command -v xcodegen > /dev/null || brew install --quiet xcodegen
(cd .github/ui-tests && xcodegen generate --quiet)
TEST_RUNNER_SCREENSHOTS="$PWD/screenshots" xcodebuild test \
  -project .github/ui-tests/UITests.xcodeproj -scheme UITests -destination "id=$DEVICE" \
  -derivedDataPath build/ui-tests CODE_SIGNING_ALLOWED=NO -quiet
