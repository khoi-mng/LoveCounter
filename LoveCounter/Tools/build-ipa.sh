#!/usr/bin/env bash
# Builds an unsigned LoveCounter.ipa on macOS - no Apple Developer account needed.
# AltStore re-signs it with your own (free) Apple ID when installing.
#
# Usage:   bash Tools/build-ipa.sh
# Output:  build/LoveCounter.ipa
set -euo pipefail

cd "$(dirname "$0")/.."

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "xcodebuild not found. Install Xcode from the Mac App Store first, then run this again." >&2
  exit 1
fi

echo "Building LoveCounter (unsigned)..."
xcodebuild \
  -project LoveCounter.xcodeproj \
  -scheme LoveCounter \
  -configuration Release \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -derivedDataPath build \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO \
  build

rm -rf build/ipa
mkdir -p build/ipa/Payload
cp -R build/Build/Products/Release-iphoneos/LoveCounter.app build/ipa/Payload/
( cd build/ipa && zip -qry ../LoveCounter.ipa Payload )

echo
echo "Done: $(pwd)/build/LoveCounter.ipa"
echo "Send it to your iPhone (AirDrop / iCloud Drive / Files), then in AltStore: My Apps -> + -> pick LoveCounter.ipa"