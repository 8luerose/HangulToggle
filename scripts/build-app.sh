#!/bin/bash
# HangulToggle.app을 build 폴더에 만든다. --install을 붙이면 응용 프로그램 폴더에 넣고 실행한다.
set -euo pipefail
cd "$(dirname "$0")/.."

INSTALLED="/Applications/HangulToggle.app"

# iCloud로 동기화되는 폴더에서는 파일에 붙는 추가 정보 때문에 서명이 실패한다.
# 그래서 임시 폴더에서 앱을 조립하고 서명한다.
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
APP="$WORK/HangulToggle.app"

build() {
  swift build -c release --triple "$1-apple-macosx13.0" --scratch-path ".build/$1" --product HangulToggle
}

echo "Apple Silicon용과 Intel용을 함께 빌드합니다."
build arm64 & ARM_JOB=$!
build x86_64 & INTEL_JOB=$!
wait "$ARM_JOB"
wait "$INTEL_JOB"

mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
lipo -create -output "$APP/Contents/MacOS/HangulToggle" \
  .build/arm64/release/HangulToggle .build/x86_64/release/HangulToggle
cp Resources/Info.plist "$APP/Contents/"
cp Resources/HangulToggle.icns "$APP/Contents/Resources/"
xattr -cr "$APP"
codesign --force --sign - "$APP"
codesign --verify --strict "$APP"

rm -rf build
mkdir build
ditto "$APP" build/HangulToggle.app
echo "만들었습니다: build/HangulToggle.app"

if [[ "${1:-}" == "--install" ]]; then
  if pkill -TERM -x HangulToggle; then sleep 2; fi
  rm -rf "$INSTALLED"
  ditto "$APP" "$INSTALLED"
  open "$INSTALLED"
  echo "설치하고 실행했습니다: $INSTALLED"
fi
