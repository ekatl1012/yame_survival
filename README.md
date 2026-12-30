# YAME_SURVIVAL

웨이브마다 몰려오는 적과 보스를 상대로 버티는 도트 생존 게임입니다.

## 실행
1. [최신 릴리스](https://github.com/ekatl1012/yame_survival/releases/latest)에서 `YAME_SURVIVAL.zip`을 받습니다.
2. 압축을 풀고 `YAME_SURVIVAL.exe`를 실행합니다. exe와 pck 파일은 같은 폴더에 두세요.

윈도우 64비트용입니다. "Windows의 PC 보호" 창이 뜨면 "추가 정보"를 누르고 "실행"을 고르세요. 서명하지 않은 프로그램이라 뜨는 창입니다.

## 조작
- 이동: WASD 또는 방향키
- 공격: Space (누르고 있으면 반복)
- 스킬: Q, E, R (TABLE에서 열면 생김)
- 프로필, 가방, 도감: C 또는 I
- TABLE(스킬 테크): T
- 이모지: 숫자키 1~9, 0 (` 키를 누르면 목록)
- 화면 캡처: Tab (사진 폴더의 YAME_SURVIVAL에 저장)
- 일시정지, 창 닫기: Esc

## 자동 업데이트
게임은 켜질 때 새 버전을 확인해 받습니다. 인터넷이 없으면 지금 버전으로 실행됩니다. 노래는 따로, 새로 생기거나 바뀐 것만 받습니다.

## 개발
고도(Godot) 4.8에서 `project.godot`을 불러온 뒤 F5를 누릅니다. `main` 브랜치에 올리면 깃허브가 새 버전을 만들어 릴리스로 배포합니다. 고도 버전을 바꾸면 자동 업데이트로 받을 수 없으니 zip을 새로 받아야 합니다.

- 난이도와 전투 수치: `scripts/core/balance.gd`
- 능력 카드: `scripts/core/cards.gd`
- 아이템: `scripts/core/items.gd`
- 테크: `scripts/core/techs.gd`
- 도감: `scripts/core/codex.gd`

글꼴: Gothic A1을 도트로 바꾼 YameHeadlineDot (`assets/fonts/YameHeadlineDot_LICENSE.txt`)
