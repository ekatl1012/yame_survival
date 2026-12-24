class_name Codex
## 도감에 실리는 몹, 보스와 기믹, 상태 이상의 설명. 한 번이라도 쓰러뜨린 보스만 펼쳐 볼 수 있다. mate는 늘 함께 나오는 사람.

const BOSSES := [
	{"id": "queen", "name": "퀸", "theme": "chess", "sheet": preload("res://assets/sprites/queen.png"), "frames": 2, "notes": [
		["기물 4개", "처음에는 옥좌에 앉아 몹만 내보냅니다. 나온 몹을 모두 쓰러뜨리면 기물이 하나 줄어듭니다."],
		["대국", "기물이 남아 있는 동안 스킬 칸이 봉인됩니다. 기물이 줄수록 봉인도 하나씩 풀립니다."],
		["내려온 퀸", "기물이 다 떨어지면 판으로 내려와 10초간 흐트러집니다. 가장 크게 때릴 기회입니다."],
		["퀸의 길", "그 뒤로는 체스의 퀸처럼 곧은 길을 따라 움직입니다. 길은 먼저 붉어집니다."],
		["판 뒤집기", "검은 칸, 흰 칸이 차례로 터지고, 마지막에는 안전한 네 칸만 빼고 판 전체가 터집니다. 마지막 폭발에 맞으면 다음 웨이브를 흐트러진 채 시작합니다."],
	]},
	{"id": "yami", "name": "야미", "mate": "조감", "theme": "office", "sheet": preload("res://assets/sprites/boss_yami.png"), "frames": 5, "notes": [
		["지괴성도ㅡ페이셰니아", "12초마다 칼을 넣고 4초간 참습니다. 그동안 때린 만큼 발도의 줄이 늘어나 최대 5줄이 됩니다. 이때는 공격을 멈추세요."],
		["단지", "플레이어를 지나는 긴 줄이 그어집니다. 가장 아픈 기술입니다."],
		["2막", "발도가 두 줄부터 시작합니다."],
	]},
	{"id": "argia", "name": "아르지아", "mate": "가여매", "theme": "office", "sheet": preload("res://assets/sprites/boss_argia.png"), "frames": 5, "notes": [
		["분함", "공격이 빗나갈 때마다 분함이 하나 쌓입니다. 5가 되면 다음 공격의 범위와 피해가 1.5배가 됩니다."],
		["지침", "크게 터뜨린 뒤에는 3초간 지쳐서 피해를 30% 더 받습니다. 이때 몰아치세요."],
		["진창", "바닥에 5초간 진창이 남습니다. 밟으면 느려집니다."],
		["지옥행 급행 열차", "15초마다 가로 한 줄을 통째로 지나갑니다. 2막에는 두 줄입니다."],
	]},
	{"id": "eka", "name": "에카", "mate": "이음", "theme": "office", "sheet": preload("res://assets/sprites/boss_eka.png"), "frames": 5, "notes": [
		["인연의 검", "12초마다 푸른 실이 플레이어에게 이어집니다. 1초간 따라오다 멈추면, 그 줄을 벗어나세요."],
		["알고서도 붙잡는", "맞으면 에카 앞으로 끌려갑니다."],
		["엘리야의 오빠들", "체력이 75%, 50%, 25%가 될 때 백조 여섯 마리가 한 줄씩 차례로 지나갑니다."],
		["2막", "베였을 때 피가 더 오래 흐릅니다."],
	]},
	{"id": "jogam", "name": "조감", "mate": "야미", "theme": "office", "sheet": preload("res://assets/sprites/boss_jogam.png"), "frames": 5, "notes": [
		["땅다지기", "고리 세 개가 안에서 밖으로 퍼집니다. 고리와 고리 사이로 들어가면 맞지 않습니다."],
		["작살내기", "서 있는 자리를 세 번 찍습니다. 멈추지 말고 계속 움직이세요."],
		["백야", "2막에는 무대 가운데에 큰 시계가 뜨고, 시곗바늘이 한 바퀴 돕니다. 바늘과 같은 방향으로 돌며 피하세요."],
	]},
	{"id": "gayeomae", "name": "가여매", "mate": "아르지아", "theme": "office", "sheet": preload("res://assets/sprites/boss_gayeomae.png"), "frames": 5, "notes": [
		["심판", "맞을 때마다 죄가 하나 쌓입니다. 3이 되면 최대 체력의 15%를 잃습니다. 8초간 맞지 않으면 하나 줄어듭니다."],
		["구름장막", "구름이 3초간 시야를 가립니다. 구름 밑의 붉은 영역은 보이지 않습니다."],
		["종말새", "체력이 0이 되면 깨져가는 알 세 개를 남깁니다. 알을 모두 깨야 쓰러집니다."],
	]},
	{"id": "ieum", "name": "이음", "mate": "에카", "theme": "office", "sheet": preload("res://assets/sprites/boss_ieum.png"), "frames": 5, "notes": [
		["고요한 오케스트라", "8초마다 악장이 넘어갑니다. 1악장은 세로줄, 2악장은 가로줄, 3악장은 원이 번갈아 붉어집니다."],
		["피날레", "4악장에는 안전한 원 하나만 남기고 무대 전체가 붉어집니다. 원은 늘 가까운 곳에 생깁니다."],
		["마탄", "조준선이 1초간 따라오다 멈춥니다. 멈춘 뒤에 비키세요."],
		["2막", "악장이 6초마다 넘어갑니다."],
	]},
	{"id": "ruhen", "name": "뤼헨", "mate": "아르가네스", "theme": "terra", "sheet": preload("res://assets/sprites/boss_ruhen.png"), "frames": 5, "notes": [
		["대신 막기", "살아 있는 동안 아르가네스가 받을 피해의 절반을 대신 받습니다."],
		["단단해지기", "보호막을 두릅니다. 5초 안에 깨면 2초간 기절하고, 못 깨면 둘레로 충격파가 퍼집니다."],
		["들이받기", "방패를 세우고 돌진합니다. 맞으면 밀려납니다."],
		["합동기: 불길 돌파", "뤼헨이 세 번 돌진하고, 지나간 길이 4초간 파랗게 불탑니다. 불길을 건너지 마세요."],
		["혼자 남으면", "보호막이 두 배가 되고, 들이받기를 두 번 잇습니다."],
	]},
	{"id": "arganess", "name": "아르가네스", "mate": "뤼헨", "theme": "terra", "sheet": preload("res://assets/sprites/boss_arganess.png"), "frames": 5, "notes": [
		["업화 작열", "서 있던 자리를 따라 다섯 번 터집니다. 계속 움직이세요."],
		["운명의 수레바퀴", "1에서 4까지 나온 숫자만큼 원이 커지고 아파집니다."],
		["합동기: 불길 돌파", "뤼헨이 세 번 돌진하고, 지나간 길이 4초간 파랗게 불탑니다. 불길을 건너지 마세요."],
		["혼자 남으면", "플레임이 한 번에 세 갈래로 나갑니다."],
	]},
	{"id": "tanu", "name": "타누", "mate": "오태순", "theme": "terra", "sheet": preload("res://assets/sprites/boss_tanu.png"), "frames": 5, "notes": [
		["봉인 해제", "체력이 70%, 40%, 10% 아래로 내려갈 때마다 피해가 10%씩 늘어납니다."],
		["자해", "기술을 쓸 때마다 자기 체력을 1% 잃습니다."],
		["진심 내려찍기!!", "내려찍은 뒤 바깥 고리가 한 번 더 터집니다."],
		["불스아이네요!!!!", "봉인이 모두 풀리면 쓰는 가늘고 아주 아픈 직선입니다."],
		["합동기: 내가 돕겠다냥", "타누가 내려찍은 자리를 오태순이 X자로 벱니다. 세 번 되풀이하니 한쪽으로 크게 도세요."],
		["혼자 남으면", "봉인이 모두 풀리고, 기술마다 잃는 체력이 2%가 됩니다."],
	]},
	{"id": "taesun", "name": "오태순", "mate": "타누", "theme": "terra", "sheet": preload("res://assets/sprites/boss_taesun.png"), "frames": 5, "notes": [
		["연막", "연기 속으로 사라졌다 1.5초 뒤 다른 자리에 나타납니다. 다음 공격이 50% 더 아픕니다."],
		["성검의 빛", "2초간 빛나며 타누에게 보호막을 줍니다. 그동안 세 번 맞히면 막을 수 있습니다."],
		["합동기: 내가 돕겠다냥", "타누가 내려찍은 자리를 오태순이 X자로 벱니다. 세 번 되풀이하니 한쪽으로 크게 도세요."],
		["혼자 남으면", "X자 베기를 두 번 잇고, 12초마다 무대 전체를 치는 성검개방을 씁니다. 오태순의 둘레만 안전합니다."],
	]},
	{"id": "yukino", "name": "유키노", "mate": "트렌트", "theme": "terra", "sheet": preload("res://assets/sprites/boss_yukino.png"), "frames": 5, "notes": [
		["그림자의 권능", "발밑에서 검은 손이 솟습니다. 맞으면 2초간 이동속도가 절반이 됩니다."],
		["감춰진 달의 이면", "6초간 시야가 줄고, 2초마다 달빛이 여섯 자리에 떨어집니다."],
		["합동기: 월식의 대단원", "바깥이 먼저 터지고 이어서 가운데가 터집니다. 가운데에 있다가 바깥으로 나가세요."],
		["혼자 남으면", "영혼을 다섯 줄기로 쏘고, 달빛을 더 자주 부릅니다."],
	]},
	{"id": "trent", "name": "트렌트", "mate": "유키노", "theme": "terra", "sheet": preload("res://assets/sprites/boss_trent.png"), "frames": 5, "notes": [
		["크레센도", "맞을 때마다 하나씩 3까지 쌓이고, 하나마다 트렌트에게 받는 피해가 10% 늘어납니다. 6초간 맞지 않으면 사라집니다."],
		["아첼레란도", "다섯 번 점점 빠르게 벱니다. 맞힌 만큼 트렌트가 체력을 회복합니다."],
		["합동기: 월식의 대단원", "바깥이 먼저 터지고 이어서 가운데가 터집니다. 가운데에 있다가 바깥으로 나가세요."],
		["혼자 남으면", "크레센도가 한 번에 2씩 쌓입니다."],
	]},
	{"id": "unru", "name": "공운루", "theme": "china", "sheet": preload("res://assets/sprites/boss_unru.png"), "frames": 5, "notes": [
		["공격 복사", "SPACE, Q, E, R 공격이 빗나가면 그 공격을 베껴 싸움이 끝날 때까지 똑같이 씁니다. 확실히 맞을 때만 공격하세요."],
		["빠른 걸음", "아주 빠르게 둘레를 돕니다. 공격한 뒤 1초 동안 멈출 때가 때릴 기회입니다."],
		["우렁각시", "발밑에 원이 뜹니다. 맞으면 3초 동안 느려집니다."],
		["천이성도", "1.5초 동안 검을 비스듬히 세웁니다. 이때 때리면 흘려내고 그 공격을 베낍니다."],
		["퀴네에", "5초 동안 완전히 사라져 다치지 않습니다. 공격 예고는 그대로 보입니다."],
		["개화 E.G.O. 삭망", "체력이 절반 아래면 시작합니다. 5초마다 망월에는 더 아프고, 삭월에는 내 시야가 줄며 공격이 잦아집니다."],
		["시지프 :: 실존", "처음 쓰러질 때 체력 1로 버티고 큰 원을 터뜨립니다. 맞으면 체력을 10% 되찾으니 멀리 벗어나세요."],
	]},
	{"id": "damyeon", "name": "이담연", "theme": "taedok", "sheet": preload("res://assets/sprites/boss_damyeon.png"), "frames": 5, "notes": [
		["변칙", "순서도 박자도 정해져 있지 않습니다. 예고만 보여주고 거둔 뒤 자리를 옮겨 다른 기술을 쓰기도 합니다."],
		["빛광선", "무대 끝까지 곧게 뻗습니다. 체력이 70% 아래면 세 줄로 갈라집니다."],
		["고속이동", "내가 있는 쪽으로 꿰뚫고 지나갑니다. 지나간 길이 1초 뒤 한 번 더 터집니다."],
		["지식나무의 가지", "가장 아프고 넓은 휩쓸기입니다. 이담연의 등 뒤만 안전합니다."],
		["책갈피", "내가 쓰러뜨린 보스들의 기술 셋을 차례로 꺼냅니다. 머리 위의 그림이 나올 순서입니다."],
		["명상", "책갈피 셋을 다 쓰면 3초 동안 쉽니다. 이때 피해를 30% 더 받습니다."],
		["만상서고의 티끌", "체력이 40%와 10% 아래로 내려가면 화면이 가장자리부터 어두워집니다. 다 어두워지기 전에 이담연에게서 등을 돌리세요. 발밑이 붉으면 아직 보고 있는 것입니다."],
		["무하한", "흐트러진 뒤 안대를 벗어 던지고 8초 동안 다치지 않습니다. 끌어당기는 아오와 밀쳐내는 아카가 번갈아 나옵니다."],
	]},
	{"id": "pilhyeon", "name": "표필현", "theme": "taedok", "sheet": preload("res://assets/sprites/boss_pilhyeon.png"), "frames": 5, "notes": [
		["괴담", "위에 쪽지가 붙으면 적힌 규칙을 지키세요. 지키면 다치지 않고, 그동안 표필현은 가만히 서 있습니다."],
		["뒤를 돌아보지 마라", "4초 동안, 처음 바라보던 쪽의 반대를 보지 마세요. 돌아보면 최대 체력의 25%를 잃습니다."],
		["문은 이미 열려있다", "문 넷 가운데 하나만 닫혀 있습니다. 손이 뻗어 나오기 전에 닫힌 문 앞에 서세요."],
		["밤은 늘 내 곁에 있다", "5초 동안 시야가 절반이 됩니다. 멈춰 서면 모자 쓴 남자가 그 자리를 베니 계속 움직이세요."],
		["이야기는 아직 끝나지 않았다", "TV를 6초 안에 부수세요. 부수지 못하면 방금 쓴 기술 셋이 한꺼번에 다시 나옵니다."],
		["투척술", "단검 셋 가운데 진한 자리만 진짜입니다. 옅은 환상에 맞으면 시야가 좁아집니다. 진짜는 끝에서 한 번 꺾입니다."],
		["그림자 분신술", "그림자가 없는 쪽이 분신입니다. 한 대만 때려도 사라집니다."],
		["마탄", "일곱째 탄은 끝까지 따라옵니다. 표필현의 뒤로 돌아가 스스로 맞게 하면 2초 동안 기절합니다."],
		["거짓된 악마의 속삭임", "의식의 세계에서는 서로 공격할 수 없습니다. 머리 위에 뜨는 방향으로 움직이면 정신 피해를 막습니다. 500이 쌓이면 흐트러집니다."],
		["귀살", "나를 맞힐 때마다 흥분도가 올라 더 아프고 빨라집니다. 흥분도가 높을 때 흐트러뜨리면 그만큼 오래 쓰러져 있습니다."],
		["아라야사키", "체력이 10% 아래면 한 번, 무대를 가로질러 크게 벱니다. 피하면 스스로 남은 체력의 절반을 잃고 3초 동안 멈춥니다."],
	]},
	{"id": "seolui", "name": "유설의", "mate": "이성현", "theme": "taedok", "sheet": preload("res://assets/sprites/boss_seolui.png"), "frames": 5, "notes": [
		["육합검", "원, 직선, 부채꼴이 늘 같은 순서로 이어집니다. 세 번 다 맞으면 매화가 1 새겨집니다."],
		["천매낙강기-진", "매화가 3이 되면 발밑에 낙뢰가 세 번 떨어집니다. 매화는 8초 동안 새겨지지 않으면 사라집니다."],
		["작살", "긴 직선입니다. 맞으면 유설의 앞으로 끌려가 검집치기까지 이어집니다."],
		["월녀설의조화검", "3초 동안 춤추며 천천히 따라옵니다. 가까이 가지 마세요."],
		["뇌전낙하", "뛰어올라 그림자만 따라오다가, 멈춘 자리에 내리꽂힙니다. 멈춘 뒤에 벗어나세요."],
		["운기조식", "12초마다 3초 동안 숨을 골라 체력을 회복합니다. 세 번 때리면 주화입마에 빠져 3초 동안 멈추고 피해를 30% 더 받습니다."],
		["분노", "한 번에 크게 다치면 다음 기술이 40% 더 아파집니다. 대신 범위가 좁아집니다."],
		["원호 공격", "이성현이 기술을 쓰면 뒤따라 찌를 때가 있습니다."],
		["합동기: CQC", "번호가 적힌 자리가 한꺼번에 나타나고 번호 순서대로 터집니다. 1번이 터진 자리로 들어가세요."],
		["혼자 남으면", "이성현이 대신 쓰러지면 체력 30%로 버티고, 20% 더 아프고 빨라집니다."],
	]},
	{"id": "seonghyeon", "name": "이성현", "mate": "유설의", "theme": "taedok", "sheet": preload("res://assets/sprites/boss_seonghyeon.png"), "frames": 5, "notes": [
		["원호 방어", "발밑에 방패 고리가 보이면 가까이 있는 유설의가 맞을 공격을 한 번 대신 맞습니다. 10초마다 돌아옵니다."],
		["대신 쓰러지기", "유설의의 체력이 다하면 이성현이 대신 쓰러집니다. 싸움은 유설의까지 쓰러뜨려야 끝납니다."],
		["강화 방어", "3초 동안 바라보는 쪽의 공격을 모두 막고, 끝날 때 둘레를 칩니다. 뒤로 돌아가세요. 유설의가 운기조식을 하면 그 앞을 지킵니다."],
		["내려찍기", "맞으면 맞은 자리에 다시 내려찍습니다. 세 번까지 이어집니다."],
		["메치기", "짧은 부채꼴입니다. 맞으면 유설의가 있는 쪽으로 던져집니다."],
		["불굴의 군인", "체력을 5% 잃을 때마다 2% 더 아프게 때리고 2% 덜 다칩니다(최대 30%)."],
		["합동기: CQC", "번호가 적힌 자리가 한꺼번에 나타나고 번호 순서대로 터집니다. 1번이 터진 자리로 들어가세요."],
	]},
	{"id": "taehyeon", "name": "이태현", "theme": "nahia", "sheet": preload("res://assets/sprites/boss_taehyeon.png"), "frames": 5, "notes": [
		["혈마법", "가시, 장막, 창의 비는 이태현의 체력을 깎아서 씁니다. 피할수록 스스로 약해집니다."],
		["혈창", "두 번 찌르고 한 번 휩씁니다. 맞으면 피를 흘립니다."],
		["흡혈", "발밑의 원으로 달려들어 뭅니다. 맞히면 체력을 회복하고, 빗나가면 잠시 멈춥니다."],
		["능력 흡수", "흡혈에 물리면 스킬 한 칸을 8초 동안 빼앗깁니다. 이태현을 다섯 번 맞히면 바로 돌려받습니다."],
		["가시", "세 갈래로 뻗습니다. 갈래와 갈래 사이가 비어 있습니다."],
		["장막", "4초 안에 핏빛 고리를 깨면 이태현이 2초 동안 기절합니다. 깨지 못하면 둘레가 터집니다."],
		["사슬", "사방으로 네 줄이 뻗습니다. 맞으면 끌려가 혈창까지 이어집니다."],
		["창의 비", "여섯 번, 그때그때 발밑을 노립니다. 계속 움직이세요."],
		["꺾이지 않는 마음", "흐트러진 뒤 보호막을 두릅니다. 보호막이 있는 동안 기술을 더 자주 씁니다."],
		["찐돈 흉내", "체력이 30% 아래로 내려가면 무대를 세 번 가로지르고, 지쳐서 3초 동안 멈춥니다. 이때 몰아치세요."],
	]},
	{"id": "rin", "name": "시로가네 린", "theme": "nahia", "sheet": preload("res://assets/sprites/boss_rin.png"), "frames": 5, "notes": [
		["쇳조각", "린의 기술이 바닥에 남깁니다. 공격하면 부서집니다. 그대로 두면 철조망의 매듭이 되고, 등 뒤에서 날아옵니다."],
		["거미줄", "줄과 줄 사이의 빈칸에 서세요. 빈칸은 바깥쪽일수록 넓습니다."],
		["철조망", "쇳조각이 모두 철사로 이어집니다. 매듭을 부수면 이어진 줄도 끊어집니다."],
		["쇳가루", "맞으면 6초 동안 느려지고, 사슬촉과 쇠구슬이 움직이는 쪽으로 휘어 옵니다."],
		["사슬촉", "나를 겨누다가 붉은 띠가 멈추는 순간 쏩니다. 그때 옆으로 비키세요."],
		["쇠구슬", "하나씩 세 번 쏩니다. 한 방향으로 계속 움직이세요."],
		["회수", "바닥의 쇳조각이 모두 린에게 날아갑니다. 줄이 없는 자리로 옮기세요."],
		["짓이기기", "넓은 원을 벗어난 뒤, 퍼지는 고리의 끊긴 틈으로 지나가세요. 바닥의 쇳조각과 철골을 모두 가져다 씁니다."],
		["철골 낙하", "떨어진 철골이 5초 동안 길을 막습니다."],
		["철판 휩쓸기", "앞쪽을 반 바퀴 휩씁니다. 린의 뒤로 돌아가세요."],
		["기만", "체력이 75% 아래로 내려가면 가짜 둘과 섞입니다. 허리의 사슬이 흔들리는 쪽이 진짜입니다."],
		["오만", "흐트러진 뒤 가면을 쓰고 기술을 더 자주, 이어서 씁니다."],
		["태만", "체력이 25% 아래로 내려가면 쇠 장막을 두릅니다. 6초 안에 깨면 3초 동안 기절하고, 못 깨면 철골 여덟 개가 떨어집니다."],
	]},	{"id": "rei", "name": "키리사키 레이", "theme": "nahia", "sheet": preload("res://assets/sprites/boss_rei.png"), "frames": 5, "notes": [
		["쌍검술", "다가와서 엇갈려 두 번 벱니다. 등 뒤로 돌거나 멀리 물러나세요."],
		["약점 식별", "가는 띠를 따라 찔러 들어옵니다. 맞으면 6초 동안 육체 절단에 30% 더 아프게 맞습니다."],
		["육체 절단", "앞쪽 반원을 크게 가릅니다. 가장 아픈 기술이니 뒤로 돌아가세요."],
		["기능 차단", "레이를 둘러싼 원입니다. 맞으면 4초 동안 약하고 느려집니다."],
		["칼 던지기", "갈라지는 두 줄로 칼을 던집니다. 0.5초 뒤 같은 길로 돌아옵니다."],
		["절개선", "무대를 가로지르는 세 줄이 차례로 터집니다. 줄 사이로 들어가세요."],
		["개성 절단", "굵은 띠에 맞으면 머리 위에 보이던 것을 잃습니다. 생성은 스킬 하나, 제어는 움직임, 강화는 피해, 핵심은 모든 스킬입니다."],
		["투시", "체력이 75% 아래로 내려가면 움직이는 쪽을 앞서 노립니다. 방향을 자주 바꾸세요."],
		["약자 멸시", "흐트러진 뒤에는 체력이 절반 아래인 상대를 더 아프게 베고 체력을 되찾습니다."],
		["완벽한 집도", "체력이 25% 아래로 내려가면 네 방향에서 하나씩 잘라 냅니다. 모두 피하면 3초 동안 기절합니다."],
	]},

	{"id": "ruen", "name": "뤼엔", "theme": "web", "sheet": preload("res://assets/sprites/boss_ruen.png"), "frames": 5, "notes": [
		["카두세우스", "신탁 단말기에서 아홉 무기 가운데 하나를 무작위로 꺼냅니다. 순서도 박자도 정해져 있지 않습니다."],
		["바꿔 쥐기", "겨누던 무기를 거두고 자리를 옮겨 다른 무기를 꺼내기도 합니다. 이름보다 빨간 자리를 보세요."],
		["약하고 느린 무기", "손도끼, 스틸레토, 바스타드 소드. 대행 - 헤르메스가 1 쌓입니다."],
		["보통 무기", "망치, 레이피어, 커다란 검. 헤르메스가 2 쌓입니다."],
		["아프고 빠른 무기", "채찍, 랜스, 낫. 헤르메스가 3 쌓입니다. 채찍은 내 곁에 뜨는 원 안만 안전하고, 랜스는 무대 끝까지 돌진합니다."],
		["퓨리오소 - 레플리카", "헤르메스가 9가 되면 아홉 무기를 차례로 모두 씁니다. 20% 더 아프고 은신, 보호막, 피해 감소로 막을 수 없으니 빨간 자리에서 벗어나세요."],
		["숨 고르기", "레플리카가 끝나면 잠시 멈춥니다. 이때가 때릴 기회입니다."],
		["가면", "흐트러지면 가면이 깨집니다. 그 뒤로는 무기를 더 자주 꺼냅니다."],
	]},
]

## 몹. 시야 안에 들어오면 도감에 적힌다. 시테러는 계열로 묶고, 본 단계만 GRADES의 설명을 붙인다.
const MOBS := [
	{"id": "dog", "name": "들개", "theme": "체스 조각, 피스 사무소", "sheet": preload("res://assets/sprites/dog.png"), "frames": 4, "notes": [
		["물기", "가까이 쫓아와 멈춰 선 뒤, 붉어진 자리를 뭅니다."],
		["약점", "붉어진 동안 때려서 밀어내면 물지 못합니다."],
	]},
	{"id": "sword", "name": "폰: 검", "theme": "체스 조각, 피스 사무소", "sheet": preload("res://assets/sprites/pawn_sword.png"), "frames": 3, "notes": [
		["움직임", "앞뒤나 옆으로 한 칸씩 곧게 걷습니다."],
		["베기", "앞쪽 대각선 두 칸을 벱니다. 바로 앞 칸은 비어 있습니다."],
		["버티기", "공격을 준비하는 동안에는 밀려나지 않습니다."],
	]},
	{"id": "spear", "name": "폰: 창", "theme": "체스 조각, 피스 사무소", "sheet": preload("res://assets/sprites/pawn_spear.png"), "frames": 3, "notes": [
		["움직임", "앞뒤나 옆으로 한 칸씩 곧게 걷습니다."],
		["찌르기", "곧은 앞 두 칸을 찌릅니다. 대각선으로 비키세요."],
		["버티기", "공격을 준비하는 동안에는 밀려나지 않습니다."],
	]},
	{"id": "hammer", "name": "폰: 망치", "theme": "체스 조각, 피스 사무소", "sheet": preload("res://assets/sprites/pawn_hammer.png"), "frames": 3, "notes": [
		["움직임", "앞뒤나 옆으로 한 칸씩 곧게 걷습니다."],
		["내려찍기", "대각선 앞을 십자 모양으로 넓게 찍습니다. 느리지만 폰 가운데 가장 아픕니다."],
		["버티기", "공격을 준비하는 동안에는 밀려나지 않습니다."],
	]},
	{"id": "knight", "name": "나이트", "theme": "체스 조각, 피스 사무소", "sheet": preload("res://assets/sprites/piece_knight.png"), "frames": 3, "notes": [
		["도약", "체스의 나이트처럼 L자로 뛰어올라 내려앉는 칸만 칩니다. 그 칸에서 비키면 맞지 않습니다. 내가 빠를수록 더 자주 뜁니다."],
		["뚫는 공격", "피해의 일부는 보호막과 피해 감소로 막을 수 없습니다."],
	]},
	{"id": "bishop", "name": "비숍", "theme": "체스 조각, 피스 사무소", "sheet": preload("res://assets/sprites/piece_bishop.png"), "frames": 3, "notes": [
		["숨기", "가만히 있을 때는 흐릿하게 숨어 있습니다."],
		["미끄러지며 베기", "대각선으로 세 칸까지 미끄러지며 벱니다."],
		["X자 내려찍기", "8초마다 선 자리에서 X자로 두 칸씩 내려찍습니다."],
		["회복", "입힌 피해의 절반만큼 체력을 회복합니다."],
		["전개", "나온 지 10초가 지나면 피해가 25% 늘어납니다. 먼저 쓰러뜨리세요."],
	]},
	{"id": "rook", "name": "룩", "theme": "체스 조각, 피스 사무소", "sheet": preload("res://assets/sprites/piece_rook.png"), "frames": 3, "notes": [
		["단단한 몸", "받는 피해가 20% 줄어듭니다."],
		["돌진", "앞뒤나 옆으로 네 칸까지 돌진합니다. 가까이 있으면 십자 모양으로 내려칩니다."],
		["굳음", "맞을 때마다 하나씩 쌓이고, 5가 되면 둘레 전체를 크게 내려칩니다."],
		["캐슬링", "체력이 30% 아래인 기물과 한 번 자리를 바꿉니다."],
		["보호막", "내게 보호막이 있으면 큰 내려치기 말고는 다치지 않습니다."],
	]},
	{"id": "predator", "name": "포식자", "theme": "테라기담 1", "sheet": preload("res://assets/sprites/sea_predator_deep.png"), "frames": 4, "notes": [
		["찌르기", "짧고 빠르게 앞을 찌릅니다. 밀려나면 찌르지 못합니다."],
		["회피", "가끔 공격을 피합니다. 느려지거나 묶이거나 기절하면 피하지 못합니다."],
		["명흔", "명흔 위에서는 30% 빨라집니다."],
	]},
	{"id": "spewer", "name": "분출자", "theme": "테라기담 1", "sheet": preload("res://assets/sprites/sea_spewer_deep.png"), "frames": 4, "notes": [
		["가시", "멀리서 가시 세 줄기를 부채처럼 쏩니다."],
		["명흔", "명흔을 밟고 있으면 훨씬 먼 곳에서도 발밑을 노립니다."],
	]},
	{"id": "founder", "name": "정초자", "theme": "테라기담 1", "sheet": preload("res://assets/sprites/sea_founder_deep.png"), "frames": 4, "notes": [
		["내려치기", "바로 앞을 둥글게 내려칩니다."],
		["단단한 껍질", "마력 스킬로 받는 피해가 30% 줄어듭니다."],
		["명흔", "죽은 자리에 명흔을 남깁니다. 기절한 채 죽으면 남기지 못합니다."],
	]},
	{"id": "swirler", "name": "소용자", "theme": "테라기담 1", "sheet": preload("res://assets/sprites/sea_swirler_deep.png"), "frames": 4, "notes": [
		["소용돌이", "둘레의 붉은 원 안에 있으면 1초마다 다칩니다. 기절하면 원이 사라집니다."],
		["명흔", "명흔 위에서는 신경 손상을 두 배로 쌓습니다."],
	]},
	{"id": "guide", "name": "인도자", "theme": "테라기담 1", "sheet": preload("res://assets/sprites/sea_guide_deep.png"), "frames": 4, "notes": [
		["휩쓸기", "앞을 부채꼴로 넓게 휩씁니다."],
		["절반 아래", "체력이 절반 아래로 내려가면 받는 피해가 절반이 되고, 지나간 자리에 명흔을 흘립니다."],
	]},
	{"id": "reaper", "name": "열초자", "theme": "테라기담 1", "sheet": preload("res://assets/sprites/sea_reaper_deep.png"), "frames": 4, "notes": [
		["긴 찌르기", "멀리까지 가늘게 찌릅니다. 가까이 붙으면 두 배로 아픈 부채꼴로 벱니다."],
		["쌓이는 힘", "맞힐 때마다 피해가 늘어납니다(최대 10번). 3.5초 동안 맞지 않으면 줄어듭니다."],
		["명흔", "명흔 위에서는 흐릿해지고 받는 피해가 30% 줄어듭니다."],
	]},
	{"id": "rat", "name": "도시 쥐", "theme": "차이나타운", "sheet": preload("res://assets/sprites/fin_rat.png"), "frames": 4, "notes": [
		["주먹", "짧은 직선으로 주먹을 내지릅니다. 밀려나면 내지르지 못합니다."],
	]},
	{"id": "dart", "name": "비도꾼", "theme": "차이나타운", "sheet": preload("res://assets/sprites/fin_dart.png"), "frames": 4, "notes": [
		["비도", "거리를 두고 길고 가는 직선으로 단도를 던집니다. 다가가면 물러납니다."],
	]},
	{"id": "lamp", "name": "뒤틀림", "theme": "차이나타운", "sheet": preload("res://assets/sprites/fin_lamp.png"), "frames": 4, "notes": [
		["등롱", "천천히 떠서 다가와 둥글게 터지고 사라집니다. 터지기 전에 쓰러뜨리거나 기절시키면 터지지 않습니다."],
	]},
	{"id": "jiangshi", "name": "뒤틀림", "theme": "차이나타운", "sheet": preload("res://assets/sprites/fin_jiangshi.png"), "frames": 4, "notes": [
		["강시", "뛰어올라 내가 서 있던 자리에 떨어집니다. 밀쳐지지 않습니다."],
	]},
	{"id": "lion", "name": "뒤틀림", "theme": "차이나타운", "sheet": preload("res://assets/sprites/fin_lion.png"), "frames": 4, "notes": [
		["사자탈", "긴 직선으로 돌진합니다. 빗나가면 1.5초 동안 어지러워합니다. 이때가 때릴 기회입니다."],
	]},
	{"id": "chief", "name": "도시 쥐 우두머리", "theme": "차이나타운", "sheet": preload("res://assets/sprites/fin_chief.png"), "frames": 4, "notes": [
		["언월도", "앞을 넓게 벤 뒤 둘레를 고리 모양으로 한 번 더 벱니다. 바로 곁이나 멀리 떨어진 곳은 안전합니다."],
		["다그치기", "가까이 있는 도시 쥐와 비도꾼이 20% 빨라집니다."],
	]},
	{"id": "pup", "name": "땅강아쥐", "theme": "태독시", "sheet": preload("res://assets/sprites/ruin_pup.png"), "frames": 5, "notes": [
		["땅파기", "땅속으로 파고들어 다가옵니다. 땅속에 있는 동안에는 맞지 않고, 솟은 흙이 지나가는 자리를 알려줍니다."],
		["솟아오르기", "가까이 오면 튀어나옵니다. 이때부터 때릴 수 있습니다."],
		["물기", "앞의 붉어진 자리를 뭅니다. 밀려나면 물지 못합니다."],
		["알에서 난 것", "어둠파수꾼의 알에서도 나옵니다. 그런 것은 경험치와 아이템을 주지 않습니다."],
	]},
	{"id": "wolf", "name": "웨어울프", "theme": "태독시", "sheet": preload("res://assets/sprites/ruin_wolf.png"), "frames": 6, "notes": [
		["두 번 할퀴기", "앞을 잇달아 두 번 할큅니다. 첫 번째를 피해도 뒤로 더 물러나세요."],
		["도약", "멀리 있으면 붉은 자리로 뛰어내립니다."],
		["울부짖기", "둘레의 몹을 잠깐 빠르게 합니다. 먼저 쓰러뜨리세요."],
	]},
	{"id": "watcher", "name": "어둠파수꾼", "theme": "태독시", "sheet": preload("res://assets/sprites/ruin_watcher.png"), "frames": 4, "notes": [
		["보스에 가까운 몹", "한 번에 셋까지만 나오고, 머리 위에 체력이 보입니다."],
		["촉수 찌르기", "촉수 세 가닥을 부채꼴로 뻗습니다."],
		["땅에서 솟는 촉수", "발밑이 잇달아 세 번 붉어집니다. 멈추지 말고 걸으세요."],
		["알 심기", "촉수에 붙잡히면 몸에 알이 심깁니다. 시간이 다 되기 전에 어둠파수꾼을 세 번 때리면 떨어집니다."],
		["바닥의 알", "두면 땅강아쥐가 깨어납니다. 부수거나, 낳은 어둠파수꾼을 쓰러뜨리면 사라집니다."],
	]},
	{"id": "blade", "name": "신체파 자동 인형", "theme": "거미집", "sheet": preload("res://assets/sprites/web_coat.png"), "frames": 5, "notes": [
		["칼팔", "약지 신체파가 만든 자동 인형입니다. 멀면 앞으로 찌르고, 붙으면 가로로 벱니다. 밀려나면 공격이 끊깁니다."],
	]},
	{"id": "legs", "name": "신체파 자동 인형", "theme": "거미집", "sheet": preload("res://assets/sprites/web_ribs.png"), "frames": 5, "notes": [
		["칼다리", "조금 떨어진 곳에 서서 다리를 길게 찌릅니다. 옆으로 비켜서 붙으세요."],
		["가로 베기", "바로 앞에 서면 다리를 가로로 휘두릅니다."],
	]},
	{"id": "arms", "name": "신체파 자동 인형", "theme": "거미집", "sheet": preload("res://assets/sprites/web_arms.png"), "frames": 5, "notes": [
		["여러 팔", "앞을 넓게 두 번 벱니다. 두 번째는 나를 다시 겨누므로 첫 번째를 피했다고 멈추지 마세요."],
		["굵은 찌르기", "멀어지면 팔을 모아 굵게 찌릅니다."],
	]},
	{"id": "hero_rush", "name": "신입 히어로", "theme": "나히아", "sheet": preload("res://assets/sprites/hero_rush.png"), "frames": 4, "notes": [
		["곧은 주먹", "바로 앞을 곧게 칩니다."],
		["약점", "예고가 뜬 동안 때려서 밀어내면 공격이 끊깁니다."],
	]},
	{"id": "hero_flyer", "name": "비행 히어로", "theme": "나히아", "sheet": preload("res://assets/sprites/hero_flyer.png"), "frames": 4, "notes": [
		["급강하", "둘레를 돌다가 곧은 줄을 따라 내리꽂힙니다. 옆으로 비키세요."],
	]},
	{"id": "hero_brute", "name": "괴력 히어로", "theme": "나히아", "sheet": preload("res://assets/sprites/hero_brute.png"), "frames": 4, "notes": [
		["내려치기", "앞쪽을 넓게 내려칩니다. 느리니 뒤로 돌아가세요."],
		["무거운 몸", "맞아도 거의 밀려나지 않습니다."],
	]},
	{"id": "hero_regen", "name": "불굴의 히어로", "theme": "나히아", "sheet": preload("res://assets/sprites/hero_regen.png"), "frames": 4, "notes": [
		["재생", "3초 동안 맞지 않으면 초록빛을 내며 체력을 회복합니다. 쉬지 말고 때리세요."],
		["휘두르기", "앞쪽을 크게 휘두릅니다."],
	]},
	{"id": "villain_rush", "name": "골목 빌런", "theme": "나히아", "sheet": preload("res://assets/sprites/villain_rush.png"), "frames": 4, "notes": [
		["곧은 주먹", "바로 앞을 곧게 칩니다."],
		["약점", "예고가 뜬 동안 때려서 밀어내면 공격이 끊깁니다."],
	]},
	{"id": "villain_flyer", "name": "박쥐 빌런", "theme": "나히아", "sheet": preload("res://assets/sprites/villain_flyer.png"), "frames": 4, "notes": [
		["급강하", "둘레를 돌다가 곧은 줄을 따라 내리꽂힙니다. 옆으로 비키세요."],
	]},
	{"id": "villain_brute", "name": "거구 빌런", "theme": "나히아", "sheet": preload("res://assets/sprites/villain_brute.png"), "frames": 4, "notes": [
		["내려치기", "앞쪽을 넓게 내려칩니다. 느리니 뒤로 돌아가세요."],
		["무거운 몸", "맞아도 거의 밀려나지 않습니다."],
	]},
	{"id": "villain_regen", "name": "뇌무", "theme": "나히아", "sheet": preload("res://assets/sprites/villain_regen.png"), "frames": 4, "notes": [
		["재생", "3초 동안 맞지 않으면 초록빛을 내며 체력을 회복합니다. 쉬지 말고 때리세요."],
		["휘두르기", "앞쪽을 크게 휘두릅니다."],
	]},
]

## 시테러의 단계
const GRADES := {
	"deep": ["심해", "가장 먼저 만나는 기본 단계입니다."],
	"eutrophic": ["부영양", "체력이 더 많고 공격이 더 아픕니다."],
	"regressed": ["퇴행", "신경 손상을 더 많이 쌓고, 죽으면 유해를 남깁니다. 다른 시테러가 먹으면 체력을 회복하고 강해져 파랗게 빛납니다. 유해는 세 번 맞히면 부서집니다."],
}

## 상태 이상. color는 적의 머리 위에 뜨는 점의 색이고, 점이 없는 것에는 적지 않는다. 전투에서 한 번이라도 걸리거나 걸면 도감에 적힌다.
const ILLS := [
	{"id": "stagger", "name": "흐트러짐", "icon": preload("res://assets/ui/ill_stagger.png"), "on": "나",
		"text": "체력이 70%, 40%, 10% 아래로 내려가거나 MP가 0이 되면 5초 동안 이어집니다. 이동속도와 시야가 절반이 되고, 스킬과 패시브를 쓸 수 없습니다."},
	{"id": "nerve", "name": "신경 손상", "icon": preload("res://assets/ui/ill_nerve.png"), "on": "나와 아군",
		"text": "시테러의 공격과 명흔 위에서 쌓입니다. 최대치가 되면 최대 체력의 25%를 막을 수 없는 피해로 잃고 1.5초 동안 기절합니다. 5초 동안 쌓이지 않으면 줄어듭니다."},
	{"id": "bleed", "name": "출혈", "icon": preload("res://assets/ui/ill_bleed.png"), "color": Color("e5443a"), "on": "나와 적",
		"text": "받은 피해의 일부가 3초에 걸쳐 나뉘어 한 번 더 들어옵니다. 다시 걸리면 남은 피해에 더해집니다."},
	{"id": "rupture", "name": "파열", "icon": preload("res://assets/ui/ill_rupture.png"), "color": Color("a874e0"), "on": "적",
		"text": "준 피해의 일부가 저장되었다가, 다음에 맞을 때 한꺼번에 터집니다."},
	{"id": "spore", "name": "포자", "icon": preload("res://assets/ui/ill_spore.png"), "color": Color("b8d070"), "on": "적",
		"text": "파열이 변한 것입니다. 저장한 피해를 3초에 걸쳐 1.5배로 입히고, 그 적이 죽으면 남은 피해가 가장 가까운 적에게 옮겨 갑니다."},
	{"id": "sink", "name": "침잠", "icon": preload("res://assets/ui/ill_sink.png"), "color": Color("4f8ff0"), "on": "적",
		"text": "3초 동안 움직임이 20% 느려집니다. 보스는 10%만 느려집니다."},
	{"id": "fear", "name": "공포", "icon": preload("res://assets/ui/ill_fear.png"), "color": Color("c4c0d0"), "on": "적",
		"text": "6초 동안 이어지고, 1마다 표필현의 스킬에 받는 피해가 2% 늘어납니다. 10이 되면 겁에 질려 2초 동안 달아납니다. 보스는 달아나지 않고 20% 느려집니다."},
	{"id": "slime", "name": "점액", "icon": preload("res://assets/ui/ill_slime.png"), "color": Color("ff9ac8"), "on": "적",
		"text": "5초 동안 받는 피해가 10% 늘어납니다."},
	{"id": "mud", "name": "진창", "icon": preload("res://assets/ui/ill_mud.png"), "on": "나와 적",
		"text": "발이 빠져 움직임이 느려집니다. 적은 2초 동안 절반, 보스는 4분의 1만큼 느려집니다. 보스가 남긴 진창에서는 벗어날 때까지 내가 느려집니다."},
	{"id": "weak", "name": "단지", "icon": preload("res://assets/ui/ill_weak.png"), "on": "적",
		"text": "5초 동안 주는 피해가 30% 줄어듭니다."},
	{"id": "charm", "name": "매혹", "icon": preload("res://assets/ui/ill_charm.png"), "color": Color("f2cf3c"), "on": "적",
		"text": "4가 되면 구원이 발동해 피해를 받고 2초 동안 묶입니다. 보스는 묶이지 않습니다."},
	{"id": "sin", "name": "죄", "icon": preload("res://assets/ui/count_sin.png"), "color": Color("ffffff"), "on": "적",
		"text": "5가 되면 심판이 내려 최대 체력의 20%를 잃습니다. 보스는 2%를 잃습니다."},
	{"id": "scorch", "name": "소각 손상", "icon": preload("res://assets/ui/ill_scorch.png"), "on": "적",
		"text": "머리 위에 숫자로 쌓입니다. 30마다 아르가네스의 불꽃에 받는 피해가 10% 늘고, 99가 되면 소각 폭발이 일어납니다."},
	{"id": "burst", "name": "소각 폭발", "icon": preload("res://assets/ui/ill_burst.png"), "on": "적",
		"text": "큰 피해를 받고 5초 동안 이어집니다. 그동안은 소각 손상 대신 화상이 걸리고, 끝나면 소각 손상이 사라집니다."},
	{"id": "burn", "name": "화상", "icon": preload("res://assets/ui/ill_burn.png"), "on": "적",
		"text": "소각 폭발 중이거나 불의 탄 마음을 장착했을 때, 준 피해의 일부가 3초에 걸쳐 나뉘어 들어갑니다."},
	{"id": "taunt", "name": "도발", "icon": preload("res://assets/ui/ill_taunt.png"), "on": "적",
		"text": "3초 동안 소환된 아군 대신 나만 노립니다."},
	{"id": "bind", "name": "그림자 속박", "icon": preload("res://assets/ui/ill_bind.png"), "color": Color("8a6cf0"), "on": "적",
		"text": "움직임이 절반으로 느려집니다. 보스는 20%만 느려집니다. 3초마다 1씩 줄어 0이 되면 풀립니다."},
	{"id": "snare", "name": "그림자의 권능", "icon": preload("res://assets/ui/ill_snare.png"), "on": "나",
		"text": "그림자에 발이 묶여 잠시 이동속도가 절반이 됩니다."},
	{"id": "dim", "name": "감춰진 달의 이면", "icon": preload("res://assets/ui/ill_dim.png"), "on": "나",
		"text": "달이 가려져 잠시 시야가 30% 줄어듭니다."},
	{"id": "crescendo", "name": "크레센도", "icon": preload("res://assets/ui/ill_crescendo.png"), "color": Color("7cd0ff"), "on": "나와 적",
		"text": "트렌트의 공격에 맞을 때마다 1씩, 3까지 쌓입니다. 적은 1마다 트렌트의 스킬로 받는 피해가 10% 늘어납니다. 내게 쌓인 것은 6초 동안 맞지 않으면 사라집니다."},
	{"id": "decrescendo", "name": "데크레센도", "icon": preload("res://assets/ui/ill_decrescendo.png"), "color": Color("2c5ca8"), "on": "적",
		"text": "1마다 주는 피해가 5% 줄어듭니다."},
	{"id": "plum", "name": "매화", "icon": preload("res://assets/ui/petal.png"), "color": Color("ffc4dc"), "on": "적",
		"text": "육합검의 세 초식을 모두 맞히거나 검집치기로 맞히면 1 새겨집니다(최대 3, 8초). Q, E, R 스킬로 맞히면 모두 터져 1마다 1d근력 x 0.4 피해를 줍니다."},
	{"id": "tremor", "name": "진동", "icon": preload("res://assets/ui/ill_tremor.png"), "color": Color("7fd8d0"), "on": "적",
		"text": "이성현의 스킬로 쌓입니다. 10이 되면 자세가 무너져 잠깐 기절하고, 받는 피해가 늘어납니다."},
	{"id": "rust", "name": "쇳가루", "icon": preload("res://assets/ui/ill_rust.png"), "color": Color("aab2c4"), "on": "나와 적",
		"text": "6초 동안 15% 느려집니다. 내게 묻으면 보스 린의 사슬촉과 쇠구슬이 휘어 옵니다."},
	{"id": "poison", "name": "중독", "icon": preload("res://assets/ui/ill_poison.png"), "color": Color("9ad05c"), "on": "적",
		"text": "독침이 준 피해의 30%가 3초에 걸쳐 한 번 더 들어옵니다."},
	{"id": "watched", "name": "관찰", "icon": preload("res://assets/ui/ill_watched.png"), "color": Color("48d8c8"), "on": "적",
		"text": "레이의 투시로 붙습니다. 관찰이 붙은 적에게 받는 피해가 줄어듭니다."},
	{"id": "exposed", "name": "약점 식별", "icon": preload("res://assets/ui/ill_exposed.png"), "color": Color("e83c8c"), "on": "나와 적",
		"text": "적에게 붙으면 내가 주는 피해가 10% 늘어납니다. 내게 붙으면 보스 레이의 육체 절단이 30% 더 아픕니다."},
	{"id": "blocked", "name": "기능 차단", "icon": preload("res://assets/ui/ill_blocked.png"), "color": Color("8a7cb0"), "on": "나와 적",
		"text": "주는 피해가 20% 줄고 30% 느려집니다. 보스는 15%만 느려집니다."},
	{"id": "quirk", "name": "개성 절단", "icon": preload("res://assets/ui/cut_core.png"), "color": Color("e83c8c"), "on": "나와 적",
		"text": "생성, 제어, 강화, 핵심 가운데 하나를 잃습니다.\n적은 다치고 느려지거나, 서로 싸우거나, 피해가 1이 되거나, 공격하지 못합니다."},
]


## 테크나 아이템으로 내게 쌓이는 것. 쓸 수 있게 되면 도감의 상태 이상에 함께 적힌다.
const POWERS := [
	{"id": "shard", "name": "얼룩진 파편", "icon": preload("res://assets/ui/shard.png"), "on": "나",
		"text": "적을 처치할 때마다 1 얻습니다(최대 99). 흐트러질 때 30을 써서 바로 벗어나고 MP를 20% 회복합니다."},
	{"id": "harden", "name": "굳음", "icon": preload("res://assets/ui/harden.png"), "on": "나",
		"text": "피해를 받을 때마다 1 얻습니다(최대 5). 1마다 받는 피해가 1 줄고, 5면 스톤 클러스트 스트라이크를 MP 없이 씁니다."},
	{"id": "restraint", "name": "억누름", "icon": preload("res://assets/ui/count_restraint.png"), "on": "나",
		"text": "SPACE 스킬을 쓸 수 있는데도 참으면 1초마다 1 얻습니다(최대 5). 1마다 받는 피해가 3% 줄고, 다음 SPACE 스킬 피해가 50% 늘어납니다."},
	{"id": "anger", "name": "분함", "icon": preload("res://assets/ui/count_anger.png"), "on": "나",
		"text": "피해를 받거나 SPACE 스킬이 빗나가면 1 얻습니다(최대 10). SPACE 스킬이 맞으면 모두 쓰고, 1마다 그 피해가 10% 늘어납니다."},
	{"id": "train", "name": "티켓", "icon": preload("res://assets/ui/count_ticket.png"), "on": "나",
		"text": "웨이브가 끝날 때 1~2장 얻습니다(최대 4). 흐트러지는 순간 모두 써서, 1~2장이면 체력을 10%, 3~4장이면 체력과 MP를 20% 회복합니다."},
	{"id": "blue_star", "name": "푸른 별", "icon": preload("res://assets/ui/count_blue_star.png"), "on": "나",
		"text": "SPACE 스킬이 맞을 때마다 1 얻습니다(최대 5). 1마다 가하는 피해가 3% 늘고, 피해를 받으면 모두 사라집니다."},
	{"id": "thrill", "name": "흥분도", "icon": preload("res://assets/ui/count_thrill.png"), "on": "나",
		"text": "적을 맞힐 때마다 1 얻습니다(최대 10). 1마다 주는 피해가 3% 늘고, 5초 동안 맞히지 못하면 사라집니다. 흐트러지면 1마다 0.2초 더 오래 흐트러집니다."},
	{"id": "corpses", "name": "부패해가는 시체", "icon": preload("res://assets/ui/count_corpses.png"), "on": "나",
		"text": "적을 처치할 때마다 1 얻습니다(최대 300). 100마다 가하는 피해가 10%, 이동속도가 3% 늘어납니다. 웨이브마다 한 번, 체력이 절반 아래로 내려가면 100을 써서 체력을 30% 회복합니다."},
	{"id": "white_night", "name": "신앙", "icon": preload("res://assets/ui/count_faith.png"), "on": "나",
		"text": "12를 가지고 웨이브를 시작해 1초마다 1씩 줄어듭니다. 0이 되면 웨이브 끝까지 강림하여, 가하는 피해가 20% 늘고 받는 피해가 10% 줄어듭니다."},
	{"id": "apocalypse", "name": "깨져가는 알", "icon": preload("res://assets/ui/count_egg.png"), "on": "나",
		"text": "1의 자리가 1인 웨이브를 시작할 때 3개가 됩니다. 죽을 피해를 받으면 하나 깨지고, 체력 1로 버티며 1초 동안 다치지 않습니다."},
	{"id": "orchestra", "name": "악장", "icon": preload("res://assets/ui/count_movement.png"), "on": "나",
		"text": "스킬을 쓸 때마다 1 얻습니다. 4가 되면 피날레로 시야 안의 모든 적에게 피해를 주고 0이 됩니다."},
	{"id": "bullet", "name": "흑염", "icon": preload("res://assets/ui/count_flame.png"), "on": "나",
		"text": "마탄을 쏠 때마다 1 얻습니다(최대 10). 1마다 마탄 피해가 5% 늘고, 웨이브마다 사라집니다."},
	{"id": "revenge", "name": "앙갚음", "icon": preload("res://assets/ui/count_revenge.png"), "on": "나",
		"text": "나나 소환된 아군이 피해를 받으면 1 얻습니다(최대 10). 1마다 가하는 피해가 2% 늘고, 웨이브마다 사라집니다."},
	{"id": "grudge", "name": "원한", "icon": preload("res://assets/ui/count_grudge.png"), "on": "나",
		"text": "피해를 받을 때마다 1 얻고(최대 5) 5초 동안 남습니다. 1마다 스킬 피해가 2%, 이음의 스킬이면 4% 늘어납니다."},
	{"id": "seal", "name": "피의 봉인", "icon": preload("res://assets/ui/count_seal.png"), "on": "나",
		"text": "10으로 웨이브를 시작해 스킬이 적을 맞힐 때마다 1씩 줄어듭니다. 줄어들수록 타누의 봉인을 풀 수 있습니다."},
	{"id": "plate", "name": "방패", "icon": preload("res://assets/ui/count_plate.png"), "on": "나",
		"text": "체력보다 먼저 닳습니다. 웨이브가 끝나면 사라집니다."},
	{"id": "souls", "name": "영혼", "icon": preload("res://assets/ui/count_soul.png"), "on": "나",
		"text": "적을 처치할 때마다 1 얻습니다(최대 10). 유키노의 스킬이 영혼을 써서 더 강해집니다."},
	{"id": "moon", "name": "월광", "icon": preload("res://assets/ui/count_moon.png"), "on": "나",
		"text": "SPACE, Q, R 스킬이 적을 맞힐 때마다 1 얻습니다(최대 10). 유키노의 E 스킬을 쓰는 데 들어갑니다."},
	{"id": "light", "name": "성광", "icon": preload("res://assets/ui/count_light.png"), "on": "나",
		"text": "스킬로 회복이나 보호막을 줄 때마다 3 얻습니다(최대 40). 20이 되면 성검현현을 쓸 수 있습니다."},
	{"id": "reaper", "name": "공운루ㅡ영혼", "icon": preload("res://assets/ui/count_reaper.png"), "on": "나",
		"text": "적을 처치할 때마다 1 얻고, 1마다 숙련이 1 늘어납니다. 웨이브가 끝나면 사라지지만 10의 배수 웨이브에는 이어집니다."},
	{"id": "heaven_stack", "name": "천이성도", "icon": preload("res://assets/ui/item_heaven_blade.png"), "on": "나",
		"text": "공운루의 별 천이성도를 열고 무기 천이성도를 장착하면, 회피할 때마다 반격 피해가 1.3배씩 곱해집니다(10번까지). 피해를 받거나 웨이브가 끝나면 사라집니다."},
	{"id": "ambush", "name": "퀴네에", "icon": preload("res://assets/ui/item_kynee_eye.png"), "on": "나",
		"text": "공운루의 별 퀴네에를 열고 퀴네에를 장착하면, 은신 중에 회피할 때마다 2배씩 곱해집니다(4번까지). 은신이 끝난 뒤 5초 안에 쓰는 첫 스킬의 피해에 곱해집니다."},
	{"id": "bloom_ego", "name": "망월, 삭월", "icon": preload("res://assets/ui/count_syzygy.png"), "on": "나",
		"text": "개화한 동안 5초마다 번갈아 옵니다. 망월에는 주는 피해가 크게 늘고, 삭월에는 적이 느려지며 적이 많으면 쿨타임이 빨리 찹니다."},
	{"id": "dullard", "name": "검술 둔재", "icon": preload("res://assets/ui/count_dullard.png"), "on": "나",
		"text": "육합검을 20번 맞힐 때마다 SPACE 스킬의 피해가 1% 늘어납니다(최대 20%). 웨이브가 끝나도 사라지지 않습니다."},
	{"id": "forge", "name": "40년 전통 대장간", "icon": preload("res://assets/ui/count_forge.png"), "on": "나",
		"text": "웨이브를 시작할 때 주사위를 굴려, 나온 품질만큼 이번 웨이브 동안 SPACE 스킬의 피해가 늘어납니다."},
]


## 지금 그 상태 이상에 걸려 있는지
static func has_ill(id: String, player: Player, enemies: Array[Enemy]) -> bool:
	for power: Dictionary in POWERS:
		if power.id == id:
			return player.techs.passive(id) > 0.0 or player.inventory.effect(id) > 0.0
	match id:
		"stagger": return player.is_staggered()
		"nerve": return player.nerve > 0.0
		"snare": return player.snared_left > 0.0
		"dim": return player.dimmed_left > 0.0
		"quirk": return player.rei.cut_left > 0.0 or enemies.any(func(enemy): return not enemy.ills.cuts().is_empty())
		"exposed": if player.rei.exposed_left > 0.0: return true
		"blocked": if player.rei.blocked_left > 0.0: return true
		"bleed": if player.is_bleeding(): return true
		"mud": if player.slowed > 0.0: return true
		"crescendo": if player.crescendo > 0: return true
	return enemies.any(func(enemy): return enemy.ills.get(id) > 0)
