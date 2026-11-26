#!/usr/bin/env bash
# Builds a Release EventCountdown.app and zips it for sharing. Ad-hoc signed and not
# notarized, so the receiving Mac must use "Open Anyway" on first launch.
set -euo pipefail

usage() {
  echo "usage: scripts/package.sh [--universal] [--output <zip path>]"
  echo "  default: Apple Silicon only, zipped to ~/Desktop/EventCountdown.zip"
}

archs="arm64"
output="$HOME/Desktop/EventCountdown.zip"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --universal) archs="arm64 x86_64"; shift ;;
    --output) output="${2:?--output needs a path}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown option: $1" >&2; usage >&2; exit 1 ;;
  esac
done

root="$(cd "$(dirname "$0")/.." && pwd)"
derived="$root/build/package"
app="$derived/Build/Products/Release/EventCountdown.app"

xcodebuild \
  -project "$root/EventCountdown.xcodeproj" \
  -scheme EventCountdown \
  -configuration Release \
  -derivedDataPath "$derived" \
  ARCHS="$archs" ONLY_ACTIVE_ARCH=NO \
  -quiet build

rm -f "$output"
ditto -c -k --keepParent "$app" "$output"

echo "Built $(lipo -archs "$app/Contents/MacOS/EventCountdown") -> $output ($(du -h "$output" | cut -f1))"
