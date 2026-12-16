#!/usr/bin/env bash
# Full local proof: naming gate, build, Swift + ObjC tests, ObjC demo, iOS build.
set -euo pipefail

cd "$(dirname "$0")/.."

echo "==> naming gate"
./scripts/check-naming.sh

echo "==> swift build"
swift build

echo "==> swift test (Swift + Objective-C consumer tests)"
swift test

echo "==> swift run ObjCDemo"
swift run ObjCDemo

if command -v xcodebuild >/dev/null 2>&1 && xcrun --sdk iphoneos --show-sdk-path >/dev/null 2>&1; then
    echo "==> xcodebuild (iOS)"
    xcodebuild build \
        -scheme ObjectiveS \
        -destination 'generic/platform=iOS' \
        -derivedDataPath "${TMPDIR:-/tmp}/objectives-ios-build" \
        CODE_SIGNING_ALLOWED=NO
else
    echo "==> skipping iOS build (no iphoneos SDK)"
fi

echo "==> all checks passed"
