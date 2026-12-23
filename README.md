# HangulToggle

**`Shift + Space`로 한글과 영어를 바꾸는 macOS 메뉴 막대 앱입니다.**

윈도우에서 크롬 원격 데스크톱으로 Mac에 접속하면 한영 전환이 안 될 때가 있습니다. HangulToggle은 원격으로 접속한 상태에서도 `Shift + Space`로 한영을 바꿔 줍니다.

> A macOS menu bar app that toggles Korean and English input with `Shift + Space`, even over Chrome Remote Desktop.

## 특징

- 원격 접속 중에도 한영 전환이 됩니다.
- 손쉬운 사용이나 입력 모니터링 같은 권한이 필요 없습니다.
- 입력한 글자를 읽거나 저장하지 않고, 인터넷에도 연결하지 않습니다.
- 로그인하면 자동으로 켜집니다.

## 설치

앱은 **원격으로 접속할 Mac**에만 설치합니다. 윈도우 PC에는 설치할 것이 없습니다.

**1. 준비**

- macOS 13 이상
- Apple 명령어 도구. 없으면 터미널에서 아래 명령을 실행해 설치합니다.

```bash
xcode-select --install
```

**2. 설치하고 실행**

```bash
git clone https://github.com/8luerose/HangulToggle.git
cd HangulToggle
./scripts/build-app.sh --install
```

응용 프로그램 폴더에 `HangulToggle`이 생기고, 메뉴 막대에 키보드 아이콘이 나타납니다.

## 사용법

`Shift + Space`를 누르면 한영이 바뀝니다. 아이콘 옆의 `한` 또는 `A`가 현재 입력 언어입니다.

아이콘을 누르면 다음 메뉴가 나옵니다.

| 메뉴 | 하는 일 |
|---|---|
| 한영 전환 | 마우스로 한영을 바꿉니다 |
| 로그인 시 실행 | 자동 실행을 켜거나 끕니다 |
| HangulToggle 종료 | 앱을 끕니다 |

앱이 켜져 있는 동안에는 모든 앱에서 `Shift + Space`가 띄어쓰기 대신 한영 전환으로 작동합니다.

## 잘 안 될 때

| 증상 | 해결 방법 |
|---|---|
| 한영이 바뀌지 않음 | 메뉴 막대에 키보드 아이콘이 있는지 확인합니다. 없으면 앱을 다시 엽니다 |
| 자판이 없다는 안내가 나옴 | `시스템 설정 → 키보드 → 입력 소스`에서 한국어와 ABC 자판을 추가합니다 |
| 단축키를 쓸 수 없다는 안내가 나옴 | `Shift + Space`를 쓰는 다른 앱의 단축키를 바꿉니다 |
| 재부팅한 뒤 작동하지 않음 | Mac에 로그인해야 앱이 켜집니다 |

## 삭제

1. 메뉴에서 `로그인 시 실행`의 체크를 해제합니다.
2. `HangulToggle 종료`를 누릅니다.
3. 응용 프로그램 폴더에서 `HangulToggle`을 휴지통으로 옮깁니다.

## 확인한 환경

macOS 27.3(Apple Silicon)에 윈도우의 크롬 원격 데스크톱으로 접속해 확인했습니다. Intel Mac용도 함께 빌드하지만 실제 기기에서는 확인하지 못했습니다. 다른 환경에서 써 보셨다면 [Issues](https://github.com/8luerose/HangulToggle/issues)에 알려 주세요.

## 라이선스

[MIT](LICENSE)
