#!/usr/bin/env bash
set -euo pipefail

APP_NAME="AppKitTemplate"
BUILD_DIR=".build/release"
DIST_DIR="dist"
APP_BUNDLE="${DIST_DIR}/${APP_NAME}.app"
CONTENTS_DIR="${APP_BUNDLE}/Contents"
MACOS_DIR="${CONTENTS_DIR}/MacOS"
RESOURCES_DIR="${CONTENTS_DIR}/Resources"
DMG_PATH="${DIST_DIR}/${APP_NAME}.dmg"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "Error: macOS packaging (.app / .dmg) requires macOS (Darwin)." >&2
  exit 1
fi

swift build -c release

rm -rf "${APP_BUNDLE}" "${DMG_PATH}"
mkdir -p "${MACOS_DIR}" "${RESOURCES_DIR}"

cp "${BUILD_DIR}/${APP_NAME}" "${MACOS_DIR}/${APP_NAME}"
cp "Resources/Info.plist" "${CONTENTS_DIR}/Info.plist"

if [[ -n "${CODESIGN_IDENTITY:-}" ]]; then
  codesign --force --options runtime \
    --entitlements "Resources/AppKitTemplate.entitlements" \
    --sign "${CODESIGN_IDENTITY}" \
    "${APP_BUNDLE}"
else
  codesign --force --sign - \
    --entitlements "Resources/AppKitTemplate.entitlements" \
    "${APP_BUNDLE}"
fi

hdiutil create -volname "${APP_NAME}" \
  -srcfolder "${APP_BUNDLE}" \
  -ov -format UDZO \
  "${DMG_PATH}"

echo "Packaged: ${APP_BUNDLE} and ${DMG_PATH}"
