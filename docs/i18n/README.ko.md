<div align="center">

# Arbor

**macOS용으로 네이티브하게 만든 Windows 파일 탐색기 경험.**

[English](../../README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · **한국어** · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [Bahasa Indonesia](README.id.md) · [Svenska](README.sv.md) · [العربية](README.ar.md)

[![CI](https://github.com/iebb/arbor/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/iebb/arbor/actions/workflows/ci.yml)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)
![Swift + AppKit](https://img.shields.io/badge/Swift-AppKit-F05138?logo=swift&logoColor=white)
![Languages: 20](https://img.shields.io/badge/languages-20-2EA44F)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)
[![Website](https://img.shields.io/badge/website-arbor.ieb.app-ec4899)](https://arbor.ieb.app)

진짜 잘라내기와 붙여넣기(`⌘X` / `⌘V`) · `Enter`로 열기 · `F2`로 이름 바꾸기 · 직접 입력하는 주소 표시줄 · 7z/ZIP/TAR 관리자 내장 · 이중 창 모드 · 휴지통과 Finder 태그 · 20개 언어 · 네이티브 AppKit 속도

<br/>

**[최신 릴리스 다운로드](https://github.com/iebb/arbor/releases/latest)** · **[웹사이트](https://arbor.ieb.app)** · **[Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795)** · **[TestFlight 공개 베타](https://testflight.apple.com/join/hhZMEqaN)**

```bash
brew install --cask iebb/tap/arbor
```

<br/>

![Arbor 자세히 보기와 세부 정보 창](../screenshots/details-en.png)

</div>

---

## 왜 Arbor인가요?

Windows에서 macOS로 옮기면 수십 년 동안 손에 익은 파일 관리 습관을 다시 배워야 하는 경우가 많습니다. **Arbor**는 Windows 11 파일 탐색기의 작업 흐름을 그대로 Mac으로 가져옵니다. **Swift와 AppKit**으로 처음부터 작성했기 때문에(Electron도, 웹 뷰도 없습니다) 빠르고 가벼우며 네이티브하고, macOS 탭, 훑어보기, Finder와의 드래그 앤 드롭, 다크 모드를 지원합니다.

- **익숙한 손놀림 그대로:** `⌘X` / `⌘V`는 파일을 실제로 잘라내어 이동합니다(잘라낸 항목은 흐리게 표시되며 `Esc`로 취소). `Enter`로 열고, `F2`로 이름을 바꾸며(확장자를 뺀 이름만 선택), `Backspace`로 뒤로 이동합니다.
- **파일 탐색기와 같은 레이아웃:** 왼쪽의 폴더 트리, 경로 직접 입력과 `cmd`/`zsh` 입력을 지원하는 클릭 가능한 이동 경로 표시줄, 선택 사항인 창 내 메뉴 막대, 이중 창 모드(`⌥⌘2`), 아이콘/간단히/자세히/내용 등 8가지 레이아웃, 축소 가능한 그룹, 미리 보기 창과 세부 정보 창, 상태 표시줄을 갖추고 있습니다.
- **아카이브와 고급 도구 내장:** `.7z`, `.zip`, `.tar.gz`, `.tar.bz2`, `.tar.xz`, `.tar`의 압축과 압축 풀기를 지원하며 7-Zip 스타일의 **아카이브에 추가** 대화 상자를 제공합니다. 아카이브를 두 번 클릭하면 폴더처럼 내부를 탐색할 수 있고, 동적인 **새로 만들기 ▸** 메뉴와 여러 탭으로 구성된 **속성**(파일 이름 편집, EXIF, SHA-256/MD5 체크섬, POSIX 권한)도 제공합니다.
- **20개 언어:** English, 简体中文, 繁體中文, 日本語, 한국어, Español, Français, Deutsch, Português (Brasil), Italiano, Русский, Nederlands, Polski, Türkçe, Українська, Tiếng Việt, ไทย, Bahasa Indonesia, Svenska, العربية. 설정에서 전환할 수 있으며 Windows 11 파일 탐색기와 같은 용어를 사용합니다.

---

## 스크린샷

| 큰 아이콘과 세부 정보 창(다크 모드) | 폴더 옵션(설정) |
| :---: | :---: |
| ![Arbor 다크 모드 사진](../screenshots/photos-dark-en.png) | ![Arbor 폴더 옵션](../screenshots/settings-en.png) |

| 축소 가능한 그룹 | 속성 대화 상자 |
| :---: | :---: |
| ![Arbor 축소 가능한 그룹](../screenshots/grouped-en.png) | ![Arbor 속성](../screenshots/properties-en.png) |

<div align="center">

![Arbor 내 Mac 보기](../screenshots/thismac-en.png)

</div>

<details>
<summary><strong>简体中文界面截图 / 중국어 간체 스크린샷</strong></summary>

<br/>

| 자세히 보기와 세부 정보 창 | 다크 모드 큰 아이콘 |
| :---: | :---: |
| ![Arbor 중국어 자세히 보기](../screenshots/details-zh.png) | ![Arbor 중국어 다크 모드](../screenshots/photos-dark-zh.png) |

| 폴더 옵션 | 파일 속성 |
| :---: | :---: |
| ![Arbor 폴더 옵션(중국어)](../screenshots/settings-zh.png) | ![Arbor 속성(중국어)](../screenshots/properties-zh.png) |

</details>

---

## 기능

### 창과 탐색
- **macOS 네이티브 탭과 이중 창 모드** — `⌘T`, 탭 막대의 `+`, `⇧⌘T` 닫은 탭 다시 열기, `⇧⌘D` 탭 복제, 다른 탭 닫기, 또는 폴더를 **가운데 클릭**하세요. 폴더 하나당 창 하나가 좋다면 설정에서 탭을 끌 수 있습니다. `⌥⌘2`로 어느 창이든 좌우로 나눌 수 있고(`F6`으로 포커스 전환), 제목 표시줄 아래에 클래식한 **창 내 메뉴 막대**를 켤 수도 있습니다.
- **직접 입력할 수 있는 이동 경로 주소 표시줄** — 뒤로, 앞으로, 위로, 새로 고침 버튼. 경로의 각 부분을 클릭할 수 있고 하위 폴더 드롭다운이 표시되며, 넘치는 부분은 자동으로 `«` 메뉴에 모입니다. 뒤로/앞으로를 오른쪽 클릭하면 기록이 표시됩니다. 빈 곳을 클릭하거나 `⌘L` / `⌥D` / `F4`를 누르면 경로를 입력할 수 있으며 폴더 이름이 바로 자동 완성됩니다(`~`, 상대 경로, 따옴표로 묶은 경로, `This Mac`, `Trash`, `\\server\share`, `smb://…`). `cmd` / `zsh`를 입력하면 현재 폴더에서 터미널이 열립니다.
- **Spotlight 기반 검색과 필터** — 입력하는 즉시 Spotlight(`MDQuery`)로 현재 폴더와 하위 폴더를 검색하며, 색인되지 않은 볼륨, 숨긴 항목, ZIP 아카이브는 자동으로 파일 시스템 검색으로 전환합니다. 와일드카드(`*.pdf`, `IMG_????.jpg`)와 필터 구문(`kind:image`, `ext:pdf`, `tag:Red`, `size:>10MB`, `modified:week`)을 지원합니다.
- **탐색 창과 휴지통** — 홈, iCloud Drive, 즐겨찾기에 고정한 폴더, 자주 사용하는 폴더, 내 Mac › 드라이브 › 폴더, 그리고 **휴지통**(삭제한 항목 탐색, 원래 폴더로 **되돌려 놓기**, 휴지통으로 드래그 앤 드롭, **휴지통 비우기…**).
- **명령 모음과 상태 표시줄** — `New ▾` · 잘라내기 · 복사 · 붙여넣기 · 이름 바꾸기 · 공유 · 삭제 · `Sort ▾` · `View ▾` · `⋯` · 미리 보기 · 자세히. 항목 수와 선택한 항목의 개수/크기를 실시간으로 보여 주며, 자세히/큰 아이콘을 빠르게 전환할 수 있습니다.

### 보기와 창
- **파일 탐색기의 8가지 레이아웃 전부**(`⌃⇧1`…`8`, `⌘+` / `⌘−`로 부드럽게 확대/축소) — 아주 큰 아이콘, 큰 아이콘, 보통 아이콘, 작은 아이콘, 간단히, **자세히**, 타일, **내용**. 폴더마다 레이아웃, 정렬 순서, 그룹화를 기억합니다.
- **자세히 보기와 빈 공간 동작** — 이름(네이티브 **Finder 태그 색상 점** 포함), 수정한 날짜, 유형, 크기(파일 탐색기처럼 KB 단위), 태그, 만든 날짜, 폴더(검색 결과에서). 자연스러운 정렬(`file2`가 `file10`보다 앞), 폴더 우선 정렬, 열 표시/숨기기, 드래그로 열 순서 변경, *모든 열 크기 맞추기*를 지원합니다. 마지막 열 오른쪽에서 클릭, 오른쪽 클릭, 드래그 선택을 하면 Windows 파일 탐색기와 똑같이 폴더의 빈 공간으로 처리됩니다.
- **축소 가능한 그룹** — 이름, 수정한 날짜(*오늘*, *어제*, *지난주*…), 유형, 크기(*매우 작음*, *작음*, *보통*…)로 그룹화합니다. 그룹 머리글을 클릭하면 축소/확장되고, 오른쪽 클릭으로 모든 그룹을 축소/확장할 수 있습니다.
- **미리 보기 창(`⌥P`)과 세부 정보 창(`⌥⇧P`)** — 훑어보기 기반의 미리 보기 창, 또는 Windows 11 스타일의 세부 정보 창을 표시합니다. 세부 정보 창에는 큰 썸네일, 파일 유형, 정확한 바이트 크기, 실시간 폴더 크기와 항목 수, Finder 태그, 이미지/동영상 해상도, 오디오/동영상 길이, PDF 페이지 수, 날짜, 위치가 표시됩니다.
- **내 Mac** — 사용자 폴더, 둥근 용량 막대가 있는 마운트된 드라이브, 연결된 네트워크 위치, 즐겨찾기를 한눈에 볼 수 있습니다.

### 파일 작업과 아카이브
- **진짜 잘라내기, 복사, 붙여넣기** — 시스템 클립보드를 통해 Finder와도 함께 동작합니다. 잘라낸 항목은 붙여넣을 때까지 흐리게 표시됩니다(`Esc`로 취소). **가상본 붙여넣기**를 지원하며, 같은 위치에 붙여넣으면 `name - Copy.ext` 형식으로 이름이 붙습니다.
- **똑똑한 충돌 처리와 폴더 병합** — 덮어쓰기, 건너뛰기, 둘 다 유지 중에서 고를 수 있고 *현재 항목 모두에 적용*할 수도 있습니다. 기존 폴더는 병합할 수 있습니다(최상위에서 한 번만 묻고, 하위 폴더는 조용히 병합하며 파일이 충돌할 때만 묻습니다).
- **드래그 앤 드롭** — 같은 볼륨 안에서는 이동, 다른 볼륨으로는 복사합니다. `⌥`를 누르고 있으면 복사, `⌘`를 누르고 있으면 이동합니다. Arbor 안에서, 탭과 창 사이에서, 사이드바의 휴지통 위로, 그리고 Finder와의 사이에서 동작합니다.
- **설치된 앱의 서비스** — 오른쪽 클릭 메뉴의 **서비스 ▸** 하위 메뉴에는 설치된 앱과 직접 만든 워크플로가 선택한 항목에 제공하는 파일 서비스와 Automator 빠른 동작(비교 도구, 터미널, 압축 도구…)이 표시됩니다. Arbor가 Finder를 대신하므로 Apple이 Finder 전용으로 제한한 서비스도 포함됩니다. 시스템 설정 › 키보드 › 키보드 단축키 › 서비스에서 끈 서비스는 숨겨지고, 새로 설치한 서비스는 30초 안에 나타납니다. Finder 확장 프로그램(Dropbox나 OneDrive 메뉴 등)은 Finder 안에서만 실행되므로 나타나지 않습니다. 메뉴 레이아웃은 폴더 옵션 › 보기에서 고를 수 있습니다. 서비스를 묶어서 보여 주는 전체 메뉴(기본값), 서비스를 하나씩 나열하는 전체 메뉴, 또는 **추가 옵션 표시**가 있는 Windows 11의 짧은 메뉴 중에서 선택하세요. `⌥`를 누른 채 오른쪽 클릭하거나 `⇧F10`을 누르면 항상 전체 메뉴가 열립니다.
- **바로 이름 바꾸기와 일괄 이름 바꾸기** — `F2`를 누르거나 천천히 한 번 더 클릭하면 확장자를 뺀 이름만 선택됩니다. 여러 항목을 선택하고 하나의 이름을 바꾸면 `Holiday (1).jpg`, `Holiday (2).jpg`…처럼 이름이 만들어집니다. 보이는 확장자를 바꾸기 전에는 경고합니다.
- **똑똑한 `New ▸` 메뉴** — 텍스트, Markdown, 서식 있는 텍스트, 셸 스크립트, ZIP 아카이브 템플릿을 항상 제공하고, Word, Excel, PowerPoint, LibreOffice, WPS 템플릿은 설치되어 있을 때만 자동으로 감지해 표시하며, `~/Library/Application Support/Arbor/Templates/`에 넣어 둔 사용자 템플릿도 사용할 수 있습니다.
- **7z, ZIP, TAR 아카이브 관리자 내장** — `.zip`, `.7z`, `.tar.gz`, `.tar.bz2`, `.tar.xz`, `.tar` 아카이브를 두 번 클릭하면 폴더처럼 내부를 탐색할 수 있으며, 스페이스 바로 훑어보기와 개별 항목 압축 풀기를 지원합니다. 빠른 형식으로 압축하거나 7-Zip 스타일의 **아카이브에 추가…** 대화 상자(압축 수준, LZMA2/PPMd, 솔리드 아카이브, 분할 볼륨, 메타데이터 제외, 암호 보호 — 7-Zip이 설치되어 있으면 AES-256)를 사용할 수 있습니다.
- **파일과 폴더의 연결 프로그램** — 파일, 폴더, 둘을 섞은 선택, 또는 폴더의 빈 공간을 오른쪽 클릭하면 **연결 프로그램 ▸**을 사용할 수 있습니다. 선택한 모든 항목을 열 수 있다고 macOS에 알린 앱이 나열되며, 파일의 경우 macOS 기본 앱이 맨 앞에 옵니다. **다른 앱 선택…**을 누르면 설치된 모든 앱을 고정됨, 추천, 다른 앱으로 나누어 보여 주는 검색 가능한 선택 창이 열립니다. 선택 창에서 연 앱은 고정을 해제할 때까지 해당 파일 형식의 연결 프로그램 맨 위에 고정되며(폴더에는 별도의 목록이 있습니다), 어떤 앱이든 목록에서 숨길 수 있습니다. 같은 형식의 파일이라면 선택 창에서 앱을 macOS 기본 앱으로 지정(**항상 이 앱을 사용하여 .ext 파일 열기**)하거나 **기본값 제거**로 Arbor가 바꾸기 전에 macOS가 사용하던 앱으로 되돌릴 수도 있습니다. 속성에는 **연결 프로그램 … 변경…**이 표시되며, 같은 선택 창이 열립니다. Arbor에는 특정 앱에 대한 지식이 전혀 내장되어 있지 않으므로, 새로 설치한 편집기나 IDE도 macOS가 인식하는 즉시 나타납니다.
- **Finder 태그와 여러 탭으로 된 속성** — 오른쪽 클릭 **태그 ▸** 메뉴에서 macOS 색상 태그(`Red`…`Gray` 또는 사용자 지정 태그)를 지정하고, 모든 레이아웃에서 색상 점을 보며, 검색에서 `tag:`로 필터링할 수 있습니다. **속성**(`⌥Return` / `⌘I`)에는 전체 너비의 편집 가능한 파일 이름 필드와 **일반**, **자세히**(EXIF + 필요할 때 계산하는 SHA-256/MD5 체크섬), 실시간으로 반영되는 POSIX **권한** 탭이 있습니다.
- **안전한 삭제, 휴지통, 완전한 실행 취소/다시 실행** — `Delete` / `⌘⌫`는 휴지통으로 이동하고, `⇧Delete` / `⌥⌘⌫`는 확인 후 영구 삭제하며, `⇧⌘⌫`는 휴지통을 비웁니다. 앱 전체에서 쓰이는 `⌘Z` / `⇧⌘Z`로 복사, 이동, 이름 바꾸기, 삭제, 새 폴더/파일 만들기, 압축 작업을 실행 취소하고 다시 실행할 수 있습니다.

### 네트워크, 단축키, 폴더 옵션
- **네트워크 공유** — 서버에 연결(`⌘K`)과 네트워크 드라이브 연결로 SMB, NFS, WebDAV, FTP(`\\server\share` 또는 `smb://server/share`)를 지원하며, 시작할 때 다시 연결하도록 설정할 수 있습니다.
- **어디서나 열기** — 선택 사항인 전역 단축키(예: `Win+E`처럼 `⌥⌘E`)와 *로그인 시 Arbor 열기*.
- **폴더 옵션(`⌘,`)** — 파일 탐색기와 같은 3개 탭 대화 상자(*일반*, *보기*, *검색*)로, 확인 / 취소 / 적용과 기본값 복원을 갖추고 있습니다. 시작 위치, 한 번 클릭해서 열기(가리키면 밑줄 표시), 항목 확인란, 압축 보기, 알려진 파일 형식의 파일 확장명 숨기기, 숨김 파일과 보호된 운영 체제 파일, 시작할 때 이전 폴더 창 복원, Backspace 키 동작, 입력하여 검색 등을 설정할 수 있습니다.
- **Windows 스타일 창 단추(선택 사항)** — 폴더 옵션 › 보기에서 신호등 단추를 Windows 11의 최소화, 최대화 / 이전 크기로 복원, 닫기 단추로 바꿔 제목 표시줄 오른쪽에 표시할 수 있으며, 닫기 단추는 마우스를 올리면 빨간색으로 바뀝니다. 기본값은 꺼짐입니다.
- **첫 실행 시작 화면** — 한 페이지에서 Mac 또는 Windows 스타일 창 단추, 전체 또는 짧은 오른쪽 클릭 메뉴, 파일 확장명 표시 여부를 고르고 **Finder 대신 Arbor 사용**과 **로그인 시 Arbor 열기**도 설정할 수 있습니다. 도움말 › **시작 화면 다시 표시**로 다시 열 수 있습니다.
- **Finder 대신 Arbor 사용** — 폴더 옵션 › 일반의 **Arbor를 기본값으로 설정**은 다른 앱의 **Finder에서 보기** 및 위치 표시 명령(편집기, 브라우저의 다운로드 목록 등)을 Arbor로 보내고, macOS에도 폴더를 Arbor로 열도록 요청합니다. 최신 macOS 버전은 데스크탑, Dock, 일부 앱에서 연 폴더에는 계속 Finder를 사용하며, 실제로 적용된 내용은 대화 상자에 표시됩니다. **Finder로 복원**으로 되돌릴 수 있습니다. (App Store 에디션에서는 사용할 수 없습니다.)

---

## 키보드 단축키

파일 탐색기 단축키를 표준 Mac 단축키와 함께 사용할 수 있습니다(Mac 키보드에서 Alt는 `⌥`입니다).

| 동작 | 파일 탐색기 | Mac |
| --- | --- | --- |
| 선택한 항목 열기 | `Enter` | `⌘↓` |
| 새 탭에서 폴더 열기 | 가운데 클릭 | |
| 맨 위에 고정한 앱으로 폴더 열기(연결 프로그램) | | `⌥` + 두 번 클릭 |
| 뒤로 / 앞으로 | `⌥←` / `⌥→`, `Backspace` | `⌘[` / `⌘]` |
| 상위 폴더로 이동 | `⌥↑` | `⌘↑` |
| 이름 바꾸기 | `F2` | |
| 잘라내기 / 복사 / 붙여넣기 | | `⌘X` / `⌘C` / `⌘V` |
| 대기 중인 잘라내기 취소 | `Esc` | `Esc` |
| 경로로 복사 | | `⌥⌘C` |
| 실행 취소 / 다시 실행 | | `⌘Z` / `⇧⌘Z` |
| 휴지통으로 삭제 | `Delete (⌦)` | `⌘⌫` |
| 영구 삭제 | `⇧Delete` | `⌥⌘⌫` |
| 휴지통 비우기 | | `⇧⌘⌫` |
| 새 폴더 / 새 텍스트 파일 | `⌃⇧N` | `⇧⌘N` / `⌥⌘N` |
| 주소 표시줄 편집 | `⌥D`, `F4` | `⌘L`, `⇧⌘G` |
| 검색 | `F3` | `⌘F` |
| 새로 고침 | `F5` | `⌘R` |
| 속성 | `⌥Enter` | `⌘I` |
| 전체 오른쪽 클릭 메뉴 | `⇧F10` | `⌥` + 오른쪽 클릭 |
| 미리 보기 창 | `⌥P` | `⌥⌘P` |
| 세부 정보 창 | `⌥⇧P` | `⇧⌥⌘P` |
| 이중 창 / 창 포커스 전환 | `F6` | `⌥⌘2` |
| 훑어보기 | | `Space`, `⌘Y` |
| 레이아웃 전환(1…8) / 확대/축소 | `⌃⇧1`…`8` | `⌘+` / `⌘−` |
| 서버에 연결 | | `⌘K` |
| 첫 번째 / 마지막 항목 | `Home` / `End` | |
| 새 탭 / 닫은 탭 다시 열기 / 탭 복제 / 탭 닫기 | | `⌘T` / `⇧⌘T` / `⇧⌘D` / `⌘W` |
| 내 Mac / 홈 / 숨긴 항목 | | `⇧⌘C` / `⇧⌘H` / `⇧⌘.` |

---

## 에디션

Arbor는 같은 코드베이스에서 두 가지 에디션을 빌드합니다.

| | 직접 다운로드(`Arbor`) | Mac App Store(`Arbor Files`) |
| --- | --- | --- |
| **배포** | GitHub Releases(공증됨), Homebrew | [Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795) (무료) · [TestFlight 공개 베타](https://testflight.apple.com/join/hhZMEqaN) |
| **샌드박스** | 아니요(macOS 표준 폴더 권한 / 전체 디스크 접근 권한 사용) | 예(보안 범위 북마크로 디스크 접근 권한을 한 번만 허용) |
| **업데이트** | Sparkle 자동 업데이트 | App Store |
| **기본 폴더 뷰어로 설정** | 예 | 아니요(샌드박스 제한) |

---

## 소스에서 빌드하기

**요구 사항:** macOS 14 이상, Xcode 16 이상, [XcodeGen](https://github.com/yonaskolb/XcodeGen)(`brew install xcodegen`).

```bash
make run      # generate Arbor.xcodeproj, build Debug, and launch Arbor
make test     # run all unit tests
make app      # build Release Arbor.app into build/
```

특정 폴더나 언어로 실행하기:

```bash
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor ~/Downloads
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor -AppleLanguages "(zh-Hans)"
```

### 아키텍처

```text
Arbor/
  App/            AppDelegate (windows, tabs, key monitor), MainMenu, BrowserWindowController
  Core/           Pure, unit-tested model: FileItem, Location, NavigationHistory, ViewSettings
                  & FileGrouping, NameGenerator, Format, PathResolver, Preferences
  Services/       DirectoryLoader, async DirectoryWatcher, Spotlight SearchService, VolumeService,
                  IconCache, ThumbnailProvider, FileClipboard, FileOperations, TransferPlanner,
                  NetworkLocations, GlobalHotKey, Distribution (Edition, SandboxAccess, Sparkle)
  UI/
    Browser/      BrowserViewController (+Commands, +Menus, +Delegates) — single command path
    AddressBar/   Breadcrumbs, path editing with autocomplete, search box
    CommandBar/   Command bar and status bar
    NavigationPane/ Lazy folder tree with auto-reveal and drag-and-drop
    Content/      ItemPresenter protocol, DetailsViewController, IconGridViewController (7 layouts),
                  ThisMacViewController, PreviewPaneController, DetailsPaneController
    Panels/       Properties, Folder Options, transfer progress
  Resources/      Assets, Info plists, 20 localizations (*.lproj)
ArborTests/       Unit tests for Core, Search, Grouping, Folder Merge, Network, and Clipboard
```

---

## 라이선스

Arbor는 [MIT 라이선스](../../LICENSE)로 배포되는 오픈 소스 소프트웨어입니다.
