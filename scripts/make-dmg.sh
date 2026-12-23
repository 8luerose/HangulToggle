#!/bin/bash
# 배포용 dmg를 build 폴더에 만든다. 창에는 설치 방법과 처음 여는 방법을 그린 배경을 넣는다.
# 아이콘 위치를 정할 때 Finder 창이 잠깐 열린다.
set -euo pipefail
cd "$(dirname "$0")/.."

NAME="HangulToggle"
GUIDE="앱이 안 열리면.html"
if [[ -e "/Volumes/$NAME" ]]; then
  echo "이미 열려 있는 $NAME 디스크를 추출한 뒤 다시 실행해 주세요." >&2
  exit 1
fi

./scripts/build-app.sh

VERSION="$(plutil -extract CFBundleShortVersionString raw Resources/Info.plist)"
DMG="build/$NAME-$VERSION.dmg"
WORK="$(mktemp -d)"
cleanup() {
  if [[ -e "/Volumes/$NAME" ]]; then hdiutil detach -quiet "/Volumes/$NAME" || true; fi
  rm -rf "$WORK"
}
trap cleanup EXIT

CONTENT="$WORK/content"
mkdir -p "$CONTENT/.background"
chmod 755 "$CONTENT"
ditto "build/$NAME.app" "$CONTENT/$NAME.app"
xattr -cr "$CONTENT/$NAME.app"
cp Resources/dmg-background.tiff "$CONTENT/.background/background.tiff"
cp Resources/first-open.html "$CONTENT/$GUIDE"
ln -s /Applications "$CONTENT/Applications"

hdiutil create -quiet -volname "$NAME" -srcfolder "$CONTENT" -fs HFS+ -format UDRW -size 20m "$WORK/draft.dmg"
hdiutil attach -quiet -noautoopen "$WORK/draft.dmg"

osascript <<APPLESCRIPT
tell application "Finder"
  tell disk "$NAME"
    open
    set current view of container window to icon view
    set toolbar visible of container window to false
    set statusbar visible of container window to false
    set pathbar visible of container window to false
    set bounds of container window to {120, 80, 1030, 756}
    set options to icon view options of container window
    set arrangement of options to not arranged
    set icon size of options to 96
    set text size of options to 13
    set background picture of options to file ".background:background.tiff"
    set position of item "$NAME.app" to {170, 115}
    set position of item "Applications" to {430, 115}
    set position of item "$GUIDE" to {740, 115}
    update without registering applications
    delay 1
    close
    -- 창 크기는 다시 열어 한 번 더 정해야 확실히 저장된다.
    open
    delay 1
    set bounds of container window to {120, 80, 1031, 757}
    set bounds of container window to {120, 80, 1030, 756}
    delay 1
    close
  end tell
end tell
APPLESCRIPT

sync
codesign --verify --strict "/Volumes/$NAME/$NAME.app"
hdiutil detach -quiet "/Volumes/$NAME"
hdiutil convert -quiet "$WORK/draft.dmg" -format UDZO -ov -o "$DMG"
(cd build && shasum -a 256 "$(basename "$DMG")" > "$(basename "$DMG").sha256")
echo "만들었습니다: $DMG"
