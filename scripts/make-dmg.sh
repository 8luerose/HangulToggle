#!/bin/bash
# 배포용 dmg를 build 폴더에 만든다. 앱을 새로 빌드한 뒤 응용 프로그램 폴더 바로가기와 함께 담는다.
set -euo pipefail
cd "$(dirname "$0")/.."

./scripts/build-app.sh

VERSION="$(plutil -extract CFBundleShortVersionString raw Resources/Info.plist)"
DMG="build/HangulToggle-$VERSION.dmg"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

ditto build/HangulToggle.app "$WORK/HangulToggle.app"
xattr -cr "$WORK/HangulToggle.app"
codesign --verify --strict "$WORK/HangulToggle.app"
ln -s /Applications "$WORK/Applications"
chmod 755 "$WORK"

hdiutil create -quiet -volname "HangulToggle" -srcfolder "$WORK" -fs HFS+ -format UDZO -ov "$DMG"
(cd build && shasum -a 256 "$(basename "$DMG")" > "$(basename "$DMG").sha256")
echo "만들었습니다: $DMG"
