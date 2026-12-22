# YAME_SURVIVAL (베타)

들개 떼를 상대로 웨이브를 버티는 도트 생존 게임입니다.

## 실행
- 바로 플레이: [최신 릴리스](https://github.com/ekatl1012/yame_survival/releases/latest)에서 `YAME_SURVIVAL.zip`을 받아 압축을 풀고 `YAME_SURVIVAL.exe` 실행 (exe와 pck 파일은 같은 폴더에 두기)
- 개발: 고도(Godot) 4.8에서 `project.godot`을 불러온 뒤 F5

## 조작
- 이동: WASD 또는 방향키
- 기본 공격: Space (누르고 있으면 반복)
- 스탯 분배: C 또는 Tab
- 가방, 아이템 추출: I
- 일시정지: Esc
- Q, E, R: 스킬 칸 (베타에서는 잠김)

## 자동 업데이트
`main` 브랜치에 올리면 깃허브가 새 버전을 만들어 릴리스로 배포하고, 게임은 켜질 때 새 버전을 확인해 받습니다. 인터넷이 없으면 지금 버전으로 실행됩니다. 고도 버전을 바꾼 경우에는 zip을 새로 받아야 합니다.

## 고칠 곳
- 난이도, 경험치, 흐트러짐 수치: `scripts/core/balance.gd`
- 능력 카드(임시): `scripts/core/cards.gd`
- 아이템 등급, 추출 포인트, 드랍 확률: `scripts/core/items.gd`
- 외형 색 팔레트: `scripts/core/save_data.gd`

글꼴: Galmuri (`assets/fonts/Galmuri_LICENSE.txt`)
