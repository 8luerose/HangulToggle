#!/bin/bash
# 배포용 dmg를 build 폴더에 만든다. 창에는 설치 방법과 처음 여는 방법을 그린 배경을 넣는다.
# 아이콘 위치를 정할 때 Finder 창이 잠깐 열린다.
set -euo pipefail
cd "$(dirname "$0")/.."

NAME="HangulToggle"
SHORTCUT="시스템 설정 열기.inetloc"
SETTINGS_URL="x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Security"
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

# 두 번 누르면 '그래도 열기'가 있는 설정 화면을 바로 여는 바로가기를 만든다.
plutil -create xml1 "$CONTENT/$SHORTCUT"
plutil -insert URL -string "$SETTINGS_URL" "$CONTENT/$SHORTCUT"
osascript -l JavaScript - "$PWD/Resources/settings-icon.png" "$CONTENT/$SHORTCUT" >/dev/null <<'JXA'
ObjC.import("AppKit");
function run([icon, file]) {
  const image = $.NSImage.alloc.initWithContentsOfFile(icon);
  if (!$.NSWorkspace.sharedWorkspace.setIconForFileOptions(image, file, 0)) throw new Error("아이콘을 넣지 못했습니다.");
}
JXA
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
    set icon size of options to 80
    set text size of options to 13
    set background picture of options to file ".background:background.tiff"
    set position of item "$NAME.app" to {280, 115}
    set position of item "Applications" to {630, 115}
    set position of item "$SHORTCUT" to {455, 396}
    set extension hidden of item "$SHORTCUT" to true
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
