# HangulToggle

**원격으로 접속한 Mac에서 한영 전환과 화면 이동을 도와주는 macOS 메뉴 막대 앱입니다.**

윈도우에서 크롬 원격 데스크톱으로 Mac에 접속하면 한영 전환이나 화면 이동 단축키가 안 될 때가 있습니다. HangulToggle을 켜 두면 원격에서도 아래 단축키를 쓸 수 있습니다.

| 단축키 | 하는 일 |
|---|---|
| `Shift + Space` | 한글과 영어를 바꿉니다 |
| `Control + Shift + ↑` | 열려 있는 모든 화면을 한눈에 펼칩니다 |

> A macOS menu bar app that toggles Korean and English input with `Shift + Space` and opens Mission Control with `Control + Shift + ↑`, even over Chrome Remote Desktop.

## 특징

- 원격 접속 중에도 한영 전환과 화면 이동이 됩니다.
- 손쉬운 사용이나 입력 모니터링 같은 권한이 필요 없습니다.
- 입력한 글자를 읽거나 저장하지 않고, 인터넷에도 연결하지 않습니다.
- 로그인하면 자동으로 켜집니다.

## 설치

앱은 **원격으로 접속할 Mac**에만 설치합니다. 윈도우 PC에는 설치할 것이 없습니다. macOS 13 이상에서 쓸 수 있습니다.

1. **[최신 버전 다운로드](https://github.com/8luerose/HangulToggle/releases/latest)** 페이지에서 `HangulToggle-버전.dmg` 파일을 받습니다.
2. 받은 파일을 열고 `HangulToggle`을 `Applications` 폴더로 끌어다 놓습니다.
3. 응용 프로그램 폴더에서 `HangulToggle`을 엽니다.

### 처음 열 때 경고가 나오면

Apple의 공증을 받지 않은 앱이라 macOS가 처음 한 번 실행을 막습니다. 아래 그림대로 허용하면 다음부터는 바로 열립니다.

`.dmg` 창의 **`시스템 설정 열기`** 아이콘을 두 번 누르면 2번 화면이 바로 열립니다.

![1. 경고 창에서 완료를 누릅니다. 2. 시스템 설정의 개인정보 보호 및 보안에서 그래도 열기를 누릅니다. 3. 다시 나온 창에서 그래도 열기를 누르고 Mac 암호를 입력합니다.](docs/first-open.png)

**`그래도 열기` 버튼이 안 보이나요?** 이 버튼은 앱을 열려고 한 뒤 약 1시간 동안만 나옵니다. 앱을 한 번 더 열고 다시 확인해 보세요. 자세한 내용은 [Apple 안내](https://support.apple.com/ko-kr/102445)에 있습니다.

앱이 켜지면 메뉴 막대에 키보드 아이콘이 나타납니다.

### 새 버전으로 바꾸기

메뉴에서 `HangulToggle 종료`를 누른 뒤, 새 `.dmg`의 앱을 `Applications` 폴더로 옮기고 `대치`를 누릅니다. 공증을 받지 않은 앱이라 새 버전도 처음 한 번은 위 그림처럼 허용해야 합니다.

## 사용법

### 한영 전환

`Shift + Space`를 누르면 한영이 바뀝니다. 아이콘 옆의 `한` 또는 `A`가 현재 입력 언어입니다.

### 다른 화면으로 이동

1. `Control + Shift + ↑`를 누릅니다. 전체 화면으로 띄운 앱까지 모두 펼쳐집니다.
2. 화면 위쪽의 작은 화면 중에서 이동할 것을 누릅니다.

### 메뉴

아이콘을 누르면 다음 메뉴가 나옵니다.

| 메뉴 | 하는 일 |
|---|---|
| 한영 전환 | 마우스로 한영을 바꿉니다 |
| 모든 화면 보기 | 열려 있는 모든 화면을 펼칩니다 |
| 로그인 시 실행 | 자동 실행을 켜거나 끕니다 |
| HangulToggle 종료 | 앱을 끕니다 |

앱이 켜져 있는 동안에는 모든 앱에서 `Shift + Space`가 띄어쓰기 대신 한영 전환으로 작동합니다. `Control + Shift + ↑`도 다른 앱의 기능보다 화면 펼치기가 먼저 작동합니다.

## 잘 안 될 때

| 증상 | 해결 방법 |
|---|---|
| 한영이 바뀌지 않음 | 메뉴 막대에 키보드 아이콘이 있는지 확인합니다. 없으면 앱을 다시 엽니다 |
| 자판이 없다는 안내가 나옴 | `시스템 설정 → 키보드 → 입력 소스`에서 한국어와 ABC 자판을 추가합니다 |
| 단축키를 쓸 수 없다는 안내가 나옴 | 같은 단축키를 쓰는 다른 앱의 설정을 바꿉니다 |
| 재부팅한 뒤 작동하지 않음 | Mac에 로그인해야 앱이 켜집니다 |

## 삭제

1. 메뉴에서 `로그인 시 실행`의 체크를 해제합니다.
2. `HangulToggle 종료`를 누릅니다.
3. 응용 프로그램 폴더에서 `HangulToggle`을 휴지통으로 옮깁니다.

## 직접 빌드하기

코드를 고치려는 개발자를 위한 방법입니다. Apple 명령어 도구(`xcode-select --install`)가 필요합니다.

```bash
git clone https://github.com/8luerose/HangulToggle.git
cd HangulToggle
./scripts/build-app.sh --install   # 빌드하고 이 Mac에 설치
./scripts/make-dmg.sh              # 배포용 dmg 만들기
```

## 확인한 환경

macOS 27.3(Apple Silicon)에 윈도우의 크롬 원격 데스크톱으로 접속해 확인했습니다. Intel Mac용도 함께 빌드하지만 실제 기기에서는 확인하지 못했습니다. 다른 환경에서 써 보셨다면 [Issues](https://github.com/8luerose/HangulToggle/issues)에 알려 주세요.

## 라이선스

[MIT](LICENSE)
