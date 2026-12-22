class_name Techs
## 스킬 테크 목록. 별 하나가 테크 한 칸이고, needs의 별을 모두 열어야 열 수 있다.
## stars가 비어 있으면 갈래가 아직 정해지지 않은 것이고, cost가 없는 별은 내용이 정해지지 않아 잠겨 있다.
##
## 별에 붙는 효과
## - stats: 열 때 모든 스탯에 더하는 값
## - gain: 열 때 오르는 스탯 {스탯: 값}
## - bonus: 카드와 같은 영구 보너스 (PlayerStats.bonus)
## - passive: {효과 이름: 값}. TechTree.passive()로 읽는다.
## - key: 스킬을 쓰는 키. summon이 있으면 아군(SUMMONS)을 소환하고, skill이 있으면 SKILLS의 스킬을 쓴다.
## - follows: 때가 되면 이 별의 스킬 대신 나간다(Terra.active). 고르는 창에는 따로 나오지 않는다.
## - quote: 설명 아래에 붙는 대사
## - space: SPACE로 쓰는 공격 (STRIKES)
## - waits_for: 아직 열 수 없는 까닭이 되는 테크. 그 테크가 생기면 이 항목을 지운다.

const LIST: Array[Dictionary] = [
	{"name": "도시 유람기 1", "stars": [
		{"id": "city", "name": "도시 유람기 1", "needs": [], "cost": 1, "pos": Vector2(0, 0), "big": true, "stats": 1,
			"text": "모든 스탯이 1 증가합니다."},
		{"id": "chess", "name": "체스 조각", "needs": ["city"], "cost": 2, "pos": Vector2(-330, -90), "big": true, "passive": {"guard": 0.05},
			"text": "받는 피해가 5% 줄어듭니다."},
		{"id": "brainwashed", "name": "세뇌된 조각", "needs": ["chess"], "cost": 3, "pos": Vector2(-20, -190), "passive": {"mp_cost": 0.05},
			"text": "MP 소모량이 5% 줄어듭니다."},
		{"id": "obedient", "name": "순종한 조각", "needs": ["chess"], "cost": 3, "pos": Vector2(-700, -170), "passive": {"mp_regen": 0.05},
			"text": "MP 회복량이 5% 늘어납니다."},
		{"id": "stained", "name": "얼룩진 파편", "needs": ["chess"], "cost": 3, "pos": Vector2(-330, -215), "passive": {"shard": 1.0},
			"text": "적을 처치할 때마다 파편을 1 얻습니다(최대 99).\n흐트러질 때 파편 30을 써서 바로 벗어나고 MP를 20% 회복합니다."},
		{"id": "bishop", "name": "비숍", "needs": ["obedient"], "cost": 4, "pos": Vector2(-560, -285), "passive": {"cooldown": 0.1},
			"text": "스킬 쿨타임이 10% 줄어듭니다."},
		{"id": "stealth", "name": "은신", "needs": ["bishop"], "cost": 4, "pos": Vector2(-650, -385), "passive": {"stealth": 0.01},
			"text": "이번 웨이브에 처치한 적 하나마다 이동속도가 1% 늘어납니다.\n10의 배수 웨이브에는 앞 웨이브의 수치가 이어집니다."},
		{"id": "diagonal", "name": "대각선 행마", "needs": ["stealth"], "cost": 6, "pos": Vector2(-800, -480), "passive": {"diagonal": 0.3},
			"text": "짝수인 스탯은 30% 높게, 홀수인 스탯은 30% 낮게 계산합니다."},
		{"id": "recovery", "name": "리커버리 프로텍트", "needs": ["stealth"], "cost": 6, "pos": Vector2(-660, -605), "passive": {"leech": 0.25},
			"text": "내가 입힌 피해의 1/4만큼 체력을 회복하고, 쓴 MP의 1/4을 돌려받습니다."},
		{"id": "fianchetto", "name": "피앙게토", "needs": ["stealth"], "cost": 8, "pos": Vector2(-570, -480), "passive": {"fianchetto": 1.0},
			"text": "1의 자리가 1인 웨이브를 마칠 때마다 민첩이 25 증가합니다.\n스킬을 쓰면 10% 확률로 SPACE 스킬이 한 번 더 나갑니다."},
		{"id": "coward", "name": "이 비겁한...!", "needs": ["bishop"], "cost": 5, "pos": Vector2(-460, -385), "space": "coward"},
		{"id": "split", "name": "[Q] 좌우로 갈라 내려찍기", "needs": ["coward"], "cost": 8, "pos": Vector2(-400, -530), "key": "skill_q", "skill": "split"},
		{"id": "rook", "name": "룩", "needs": ["obedient"], "cost": 4, "pos": Vector2(-1150, -270), "bonus": {"hp": 0.1},
			"text": "최대 체력이 10% 늘어납니다."},
		{"id": "bastion", "name": "거성", "needs": ["rook"], "cost": 4, "pos": Vector2(-1360, -365), "passive": {"guard": 0.1, "power": 0.05},
			"text": "받는 피해가 10% 줄고, 가하는 피해가 5% 늘어납니다."},
		{"id": "stack", "name": "쌓아짐", "needs": ["bastion"], "cost": 6, "pos": Vector2(-1540, -465), "passive": {"harden": 1.0},
			"text": "피해를 받을 때마다 굳음을 1 얻습니다(최대 5, 웨이브마다 초기화). 굳음 1마다 받는 피해가 1 줄어듭니다.\n굳음이 5면 스톤 클러스트 스트라이크를 MP 없이 쓸 수 있고, 쓰면 굳음이 사라집니다."},
		{"id": "simple", "name": "단순하고도 무식하게", "needs": ["bastion"], "cost": 6, "pos": Vector2(-1410, -565), "passive": {"space_power": 0.2, "key_power": -0.1},
			"text": "SPACE 스킬 피해가 20% 늘고, Q/E/R 스킬 피해가 10% 줄어듭니다.\n스톤 클러스트 스트라이크는 줄어들지 않습니다."},
		{"id": "castling", "name": "캐슬링", "needs": ["bastion"], "cost": 8, "pos": Vector2(-1275, -470), "passive": {"castling": 1.0},
			"text": "1의 자리가 1인 웨이브를 마칠 때마다 근력이 25 증가합니다.\n웨이브마다 한 번, 흐트러질 때 소환된 아군과 자리를 바꾸고 흐트러짐을 없앱니다."},
		{"id": "jab", "name": "쥐어박기", "needs": ["rook"], "cost": 5, "pos": Vector2(-1130, -385), "space": "jab"},
		{"id": "beat", "name": "[E] 쳐죽임", "needs": ["jab"], "cost": 6, "pos": Vector2(-1110, -480), "key": "skill_e", "skill": "beat"},
		{"id": "stone", "name": "[R] 스톤 클러스트 스트라이크", "needs": ["jab"], "cost": 8, "pos": Vector2(-1000, -575), "key": "skill_r", "skill": "stone"},
		{"id": "guard", "name": "[Q] 방어", "needs": ["rook"], "cost": 5, "pos": Vector2(-950, -365), "key": "skill_q", "skill": "guard"},
		{"id": "knight", "name": "나이트", "needs": ["brainwashed"], "cost": 4, "pos": Vector2(400, -270), "bonus": {"speed": 0.1},
			"text": "이동속도가 10% 늘어납니다."},
		{"id": "march", "name": "기마 행진", "needs": ["knight"], "cost": 4, "pos": Vector2(370, -380), "passive": {"march": 1.0},
			"text": "시야 안의 가장 빠른 적보다 항상 20% 이상 빠르게 움직입니다."},
		{"id": "pierce", "name": "돌진", "needs": ["march"], "cost": 6, "pos": Vector2(300, -500), "passive": {"pierce": 0.1},
			"text": "맞은 적 바로 뒤의 적에게 피해의 10%만큼 관통 피해를 입힙니다."},
		{"id": "leap", "name": "자유분방", "needs": ["march"], "cost": 6, "pos": Vector2(410, -575), "passive": {"leap": 1.0},
			"text": "SPACE 스킬을 쓰면 20% 확률로 무작위 방향으로 짧게 도약합니다.\n도약하는 동안 피해를 받지 않고, 다음 SPACE 스킬 피해가 50% 늘어납니다."},
		{"id": "fork", "name": "포크", "needs": ["march"], "cost": 8, "pos": Vector2(505, -485), "passive": {"fork": 0.15},
			"text": "1의 자리가 1인 웨이브를 마칠 때마다 무작위 스탯 하나가 25 증가합니다.\nSPACE 스킬이 한 번에 둘 이상을 맞히면 피해가 15% 늘어납니다."},
		{"id": "lance", "name": "스피어 바이 스피어", "needs": ["knight"], "cost": 5, "pos": Vector2(580, -375), "space": "lance"},
		{"id": "travel", "name": "[R] 트레블 오브 나이트", "needs": ["lance"], "cost": 8, "pos": Vector2(710, -490), "key": "skill_r", "skill": "travel"},
		{"id": "sword", "name": "[Q] 검", "needs": ["brainwashed"], "cost": 4, "pos": Vector2(-150, -300), "key": "skill_q", "summon": "sword"},
		{"id": "spear", "name": "[E] 창", "needs": ["brainwashed"], "cost": 4, "pos": Vector2(0, -310), "key": "skill_e", "summon": "spear"},
		{"id": "hammer", "name": "[R] 망치", "needs": ["brainwashed"], "cost": 4, "pos": Vector2(150, -300), "key": "skill_r", "summon": "hammer"},
		{"id": "cleave", "name": "내려베기", "needs": ["sword"], "cost": 4, "pos": Vector2(-230, -405), "space": "cleave"},
		{"id": "thrust", "name": "내려찌르기", "needs": ["spear"], "cost": 4, "pos": Vector2(-70, -415), "space": "thrust"},
		{"id": "slam", "name": "내려찍기", "needs": ["hammer"], "cost": 4, "pos": Vector2(252, -405), "space": "slam"},
		{"id": "crowd", "name": "집단 행동", "needs": ["sword", "spear", "hammer"], "cost": 8, "pos": Vector2(98, -445), "passive": {"crowd": 1.0},
			"text": "쓰러진 아군의 스탯만큼 내 스탯이 증가합니다. 웨이브가 끝날 때까지 이어집니다."},
		{"id": "onion", "name": "양파상", "needs": ["crowd"], "cost": 10, "pos": Vector2(98, -545), "passive": {"onion": 1.0},
			"text": "내 체력 스탯보다 낮은 피해를 받지 않고 그대로 돌려줍니다. 1초에 한 번만 발동합니다."},
		{"id": "piece", "name": "피스 사무소", "needs": ["city"], "cost": 2, "pos": Vector2(800, -90), "big": true, "passive": {"power": 0.05},
			"text": "가하는 피해가 5% 늘어납니다."},
		{"id": "alas", "name": "알라스 공방 무기", "needs": ["piece"], "cost": 4, "pos": Vector2(800, -230), "passive": {"alas": 1.0 / 3.0},
			"text": "이동속도가 늘어난 비율의 1/3만큼 SPACE 스킬 피해가 늘어납니다(최대 20%)."},
		{"id": "yami", "name": "야미", "needs": ["piece"], "cost": 4, "pos": Vector2(1290, -170), "passive": {"space_power": 0.1},
			"text": "SPACE 스킬 피해가 10% 늘어납니다."},
		{"id": "patience", "name": "지괴성도ㅡ페이셰니아", "needs": ["yami"], "cost": 4, "pos": Vector2(1140, -265), "passive": {"restraint": 1.0},
			"text": "SPACE 스킬을 쓸 수 있는데도 참으면 1초마다 억누름을 1 얻습니다(최대 5).\n억누름 1마다 받는 피해가 3% 줄고, 다음 SPACE 스킬 피해가 50% 늘어납니다. SPACE 스킬을 쓰면 사라집니다."},
		{"id": "good_deeds", "name": "단 한 번의 악과 수백 번의 선행", "needs": ["patience"], "cost": 6, "pos": Vector2(990, -365), "passive": {"good_deeds": 0.02},
			"text": "SPACE 스킬이 적을 맞히면 나와 소환된 아군이 최대 체력의 2%를 회복합니다."},
		{"id": "scarecrow", "name": "지혜를 구하는 허수아비", "needs": ["patience"], "cost": 6, "pos": Vector2(1275, -419), "passive": {"scarecrow": 3.0},
			"text": "SPACE 스킬이 적을 맞히면 MP를 3 회복하고, 맞은 적에게 침잠을 겁니다."},
		{"id": "true_heart", "name": "튀어나온 진심", "needs": ["patience"], "cost": 8, "pos": Vector2(990, -473), "passive": {"true_heart": 3.0},
			"text": "피해 주사위가 최댓값의 90%를 넘으면 그 피해가 300% 늘어납니다."},
		{"id": "galaxy", "name": "은하수의 아이", "needs": ["patience"], "cost": 6, "pos": Vector2(1275, -527), "passive": {"galaxy": 0.02},
			"text": "5초마다 나와 소환된 아군이 최대 체력의 2%를 회복하고, 나는 MP를 3 회복합니다."},
		{"id": "crack", "name": "불완전한 공간의 갈라짐", "needs": ["patience"], "cost": 6, "pos": Vector2(990, -581), "passive": {"skill_power": 0.1, "ignore_reduce": 1.0},
			"text": "스킬 피해가 10% 늘어납니다. 적의 받는 피해 감소를 무시합니다."},
		{"id": "finger_hate", "name": "손가락 혐오증", "needs": ["patience"], "cost": 4, "pos": Vector2(1275, -635), "passive": {"finger_hate": 1.0}, "waits_for": "도시 유람기 2의 손가락 테크",
			"text": "손가락 소속 적에게 가하는 피해가 10% 늘어납니다. 검지 소속이면 대신 30% 늘어납니다."},
		{"id": "step", "name": "딛어베기", "needs": ["yami"], "cost": 5, "pos": Vector2(1440, -250), "space": "step"},
		{"id": "breath", "name": "[Q] 숨골라 가르기", "needs": ["step"], "cost": 6, "pos": Vector2(1565, -345), "key": "skill_q", "skill": "breath"},
		{"id": "danji", "name": "[R] 단지", "needs": ["step"], "cost": 8, "pos": Vector2(1565, -430), "key": "skill_r", "skill": "danji"},
		{"id": "argia", "name": "아르지아", "needs": ["piece"], "cost": 4, "pos": Vector2(2060, -170), "bonus": {"hp": 0.05}, "passive": {"guard": 0.05},
			"text": "최대 체력이 5% 늘고, 받는 피해가 5% 줄어듭니다."},
		{"id": "anger", "name": "분함의 칼 휘두르기", "needs": ["argia"], "cost": 4, "pos": Vector2(1910, -265), "passive": {"anger": 0.1},
			"text": "피해를 받거나 SPACE 스킬이 빗나가면 분함을 1 얻습니다(최대 10).\nSPACE 스킬이 맞으면 분함을 모두 쓰고, 1마다 그 피해가 10% 늘어납니다."},
		{"id": "despair", "name": "절망의 기사", "needs": ["anger"], "cost": 6, "pos": Vector2(1760, -365), "passive": {"despair": 0.1},
			"text": "웨이브를 시작할 때 최대 체력의 10%만큼 보호막을 얻습니다.\n보호막이 깨지면 그 웨이브 동안 가하는 피해가 10% 늘어납니다."},
		{"id": "hell_train", "name": "지옥행 급행 열차", "needs": ["anger"], "cost": 6, "pos": Vector2(2045, -419), "passive": {"train": 1.0},
			"text": "웨이브가 끝날 때 티켓을 1d2장 얻습니다(최대 4). 흐트러지는 순간 모두 써서,\n1~2장이면 체력을 10%, 3~4장이면 체력과 MP를 20% 회복합니다."},
		{"id": "black_army", "name": "검은 군단", "needs": ["anger"], "cost": 6, "pos": Vector2(1760, -473), "passive": {"black_army": 1.0},
			"text": "흐트러짐이 끝나면 5초 동안 검게 물든 마음이 됩니다.\n가하는 피해가 40% 늘고, 받는 피해가 20% 줄어듭니다."},
		{"id": "fury", "name": "격분", "needs": ["anger"], "cost": 8, "pos": Vector2(2045, -527), "passive": {"fury": 1.0},
			"text": "1의 자리가 1인 웨이브를 마칠 때마다 체력 스탯이 25 증가합니다.\n분함을 5 이상 쓰면 3초 동안 모든 피해 주사위가 최댓값으로 나옵니다(10초에 한 번)."},
		{"id": "queen_bee", "name": "여왕벌", "needs": ["anger"], "cost": 6, "pos": Vector2(1760, -581), "passive": {"spore": 1.5},
			"text": "내가 거는 파열이 포자로 바뀝니다. 포자는 저장한 피해를 3초에 걸쳐 1.5배로 입히고,\n그 적이 죽으면 남은 피해가 가장 가까운 적에게 옮겨 갑니다."},
		{"id": "whack", "name": "후려갈기기", "needs": ["argia"], "cost": 5, "pos": Vector2(2210, -250), "space": "whack"},
		{"id": "mud", "name": "[E] 진창다지기", "needs": ["whack"], "cost": 8, "pos": Vector2(2335, -345), "key": "skill_e", "skill": "mud"},
		{"id": "eka", "name": "에카", "needs": ["piece"], "cost": 4, "pos": Vector2(2830, -170), "passive": {"eka": 1.0},
			"text": "받는 피해가 5% 줄어듭니다. 체력이 절반 아래면 대신 15% 줄어듭니다."},
		{"id": "second_chance", "name": "바로잡을 기회", "needs": ["eka"], "cost": 4, "pos": Vector2(2680, -265), "passive": {"second_chance": 1.0},
			"text": "5초에 한 번, 절반 이하로 나온 피해 주사위를 다시 굴립니다."},
		{"id": "black_swan", "name": "흑조의 꿈", "needs": ["second_chance"], "cost": 6, "pos": Vector2(2530, -365), "passive": {"black_swan": 1.0},
			"text": "피해를 받을 때 1d6에서 1이 나오면 받지 않고 그대로 돌려줍니다."},
		{"id": "blue_star", "name": "푸른 별", "needs": ["second_chance"], "cost": 6, "pos": Vector2(2815, -419), "passive": {"blue_star": 0.03},
			"text": "SPACE 스킬이 맞을 때마다 푸른 별을 1 얻습니다(최대 5).\n1마다 가하는 피해가 3% 늘어납니다. 피해를 받으면 모두 사라집니다."},
		{"id": "corpses", "name": "웃는 시체들의 산", "needs": ["second_chance"], "cost": 8, "pos": Vector2(2530, -473), "passive": {"corpses": 1.0},
			"text": "적을 처치할 때마다 부패해가는 시체를 1 얻습니다(최대 300). 100마다 가하는 피해 +10%, 이동속도 +3%.\n웨이브마다 한 번, 체력이 절반 아래로 내려가면 시체 100을 써서 체력을 30% 회복합니다."},
		{"id": "old_lady", "name": "늙은 여인", "needs": ["second_chance"], "cost": 4, "pos": Vector2(2815, -527), "passive": {"old_lady": 1.0},
			"text": "웨이브마다 처음으로 나를 맞힌 적은 3초 동안 기절합니다. 보스는 1초."},
		{"id": "sheep", "name": "양", "needs": ["second_chance"], "cost": 4, "pos": Vector2(2530, -581), "passive": {"mp_regen": 0.2},
			"text": "MP 회복량이 20% 늘어납니다."},
		{"id": "protect", "name": "모두를 지키고자 하기에", "needs": ["second_chance"], "cost": 6, "pos": Vector2(2815, -635), "passive": {"protect": 0.2},
			"text": "소환된 아군이 받을 피해를 내가 대신 받습니다. 이때 받는 피해가 20% 줄어듭니다."},
		{"id": "whip", "name": "가르고도 붙잡는", "needs": ["eka"], "cost": 5, "pos": Vector2(2980, -250), "space": "whip"},
		{"id": "grasp", "name": "[E] 알고서도 붙잡는", "needs": ["whip"], "cost": 6, "pos": Vector2(3105, -345), "key": "skill_e", "skill": "grasp"},
		{"id": "bond", "name": "[R] 인연의 검", "needs": ["whip"], "cost": 8, "pos": Vector2(3105, -430), "key": "skill_r", "skill": "bond"},
		{"id": "jogam", "name": "조감", "needs": ["piece"], "cost": 4, "pos": Vector2(3600, -170), "bonus": {"speed": 0.05}, "passive": {"xp": 0.1},
			"text": "이동속도가 5%, 얻는 경험치가 10% 늘어납니다."},
		{"id": "watch", "name": "허버트의 개조 시계", "needs": ["jogam"], "cost": 4, "pos": Vector2(3450, -265), "passive": {"watch": 0.3},
			"text": "발밑에 적 공격의 빨간 영역이 생기면 1초 동안 이동속도가 30% 늘어납니다(3초에 한 번)."},
		{"id": "melting_love", "name": "녹아내리는 사랑", "needs": ["watch"], "cost": 6, "pos": Vector2(3300, -365), "passive": {"slime": 0.1},
			"text": "SPACE 스킬에 맞은 적에게 5초 동안 점액을 묻힙니다. 점액이 묻은 적은 받는 피해가 10% 늘어납니다."},
		{"id": "white_night", "name": "백야", "needs": ["watch"], "cost": 8, "pos": Vector2(3585, -419), "passive": {"white_night": 1.0},
			"text": "1의 자리가 1인 웨이브를 마칠 때마다 숙련이 25 증가합니다.\n신앙 12를 가지고 웨이브를 시작하며 1초마다 1씩 줄어듭니다. 0이 되면 웨이브 끝까지 강림하여\n가하는 피해가 20% 늘고, 받는 피해가 10% 줄어듭니다."},
		{"id": "elder", "name": "노인 공경", "needs": ["watch"], "cost": 4, "pos": Vector2(3300, -473), "passive": {"elder": 0.1},
			"text": "보스가 아닌 적에게 가하는 피해가 10% 늘어납니다."},
		{"id": "refraction", "name": "차원 굴절 변이체", "needs": ["watch"], "cost": 6, "pos": Vector2(3585, -527), "passive": {"refraction": 1.0},
			"text": "5초마다 가까이 있는 모든 적에게 2d(근력/2)만큼 피해를 줍니다."},
		{"id": "clock", "name": "조감ㅡ내리찍기", "needs": ["jogam"], "cost": 5, "pos": Vector2(3750, -250), "space": "clock"},
		{"id": "ground", "name": "[E] 땅다지기", "needs": ["clock"], "cost": 6, "pos": Vector2(3875, -345), "key": "skill_e", "skill": "ground"},
		{"id": "harpoon", "name": "[Q] 작살내기", "needs": ["clock"], "cost": 8, "pos": Vector2(3875, -430), "key": "skill_q", "skill": "harpoon"},
		{"id": "gayeomae", "name": "가여매", "needs": ["piece"], "cost": 4, "pos": Vector2(4370, -170), "passive": {"flat": 2.0},
			"text": "스킬이 한 번 맞을 때마다 피해가 2 늘어납니다."},
		{"id": "judgement", "name": "심판새", "needs": ["gayeomae"], "cost": 4, "pos": Vector2(4220, -265), "passive": {"sin": 1.0},
			"text": "스킬이 맞을 때마다 적에게 죄를 1 쌓습니다.\n죄가 5가 되면 최대 체력의 20%만큼 피해를 주고 0이 됩니다. 보스는 2%."},
		{"id": "bad_wolf", "name": "커다랗고 나쁠 늑대", "needs": ["judgement"], "cost": 6, "pos": Vector2(4070, -365), "passive": {"wolf": 1.0},
			"text": "체력이 절반 이상이면 출혈 피해가 50% 늘어납니다.\n절반 아래면 이동속도가 10% 늘고, SPACE 스킬이 맞을 때 최대 체력의 2%를 회복합니다."},
		{"id": "red_thread", "name": "운명의 붉은 실", "needs": ["judgement"], "cost": 6, "pos": Vector2(4355, -419), "passive": {"red_thread": 0.1},
			"text": "SPACE, Q, E 스킬 피해가 10%, R 스킬 피해가 20% 늘어납니다."},
		{"id": "apocalypse", "name": "종말새", "needs": ["judgement"], "cost": 8, "pos": Vector2(4070, -473), "passive": {"apocalypse": 1.0},
			"text": "죄가 5 대신 3에 터집니다. 1의 자리가 1인 웨이브를 시작할 때 깨져가는 알이 3개가 됩니다.\n죽을 피해를 받으면 알이 하나 깨지고, 체력 1로 버티며 1초 동안 피해를 받지 않습니다."},
		{"id": "big_bird", "name": "큰새", "needs": ["judgement"], "cost": 6, "pos": Vector2(4355, -527), "passive": {"charm": 1.0},
			"text": "SPACE 스킬로 맞힌 적에게 매혹을 1 겁니다. 4가 되면 구원이 발동해\n1d민첩 x 2만큼 피해를 주고 2초 동안 묶어 둡니다. 보스는 묶이지 않습니다."},
		{"id": "comrade", "name": "동료애", "needs": ["judgement"], "cost": 4, "pos": Vector2(4070, -581), "passive": {"comrade": 0.15},
			"text": "나나 소환된 아군의 체력이 절반 아래면 가하는 피해가 15% 늘어납니다."},
		{"id": "adventure", "name": "완벽한 모험", "needs": ["judgement"], "cost": 4, "pos": Vector2(4355, -635), "passive": {"adventure": 1.0},
			"text": "한 판에 한 번, 능력 카드를 전체 목록에서 원하는 것으로 고릅니다."},
		{"id": "cloud", "name": "구름가르기", "needs": ["gayeomae"], "cost": 5, "pos": Vector2(4520, -250), "space": "cloud"},
		{"id": "curtain", "name": "[Q] 구름장막", "needs": ["cloud"], "cost": 6, "pos": Vector2(4645, -345), "key": "skill_q", "skill": "curtain"},
		{"id": "cloudcut", "name": "[R] 구름베기", "needs": ["cloud"], "cost": 8, "pos": Vector2(4645, -430), "key": "skill_r", "skill": "cloudcut"},
		{"id": "ieum", "name": "이음", "needs": ["piece"], "cost": 4, "pos": Vector2(5140, -170), "passive": {"ieum_power": 0.1},
			"text": "Q/E/R 스킬 피해가 10% 늘어납니다."},
		{"id": "orchestra", "name": "고요한 오케스트라", "needs": ["ieum"], "cost": 4, "pos": Vector2(4990, -265), "passive": {"orchestra": 1.0},
			"text": "스킬을 쓸 때마다 악장을 1 얻습니다. 4가 되면 피날레로\n시야 안의 모든 적에게 1d마력 x 1.5만큼 피해를 주고 0이 됩니다."},
		{"id": "magic_bullet", "name": "마탄의 사수", "needs": ["orchestra"], "cost": 6, "pos": Vector2(4840, -365), "passive": {"bullet": 0.05},
			"text": "SPACE 스킬을 쓰면 가장 가까운 적에게 마탄이 날아가 1d(마력/2)만큼 피해를 줍니다.\n쏠 때마다 흑염을 1 얻고(최대 10, 웨이브마다 초기화), 1마다 마탄 피해가 5% 늘어납니다."},
		{"id": "revenge", "name": "가족을 위한 앙갚음", "needs": ["orchestra"], "cost": 6, "pos": Vector2(5125, -419), "passive": {"revenge": 0.02},
			"text": "나나 소환된 아군이 피해를 받으면 앙갚음을 1 얻습니다(최대 10, 웨이브마다 초기화).\n1마다 가하는 피해가 2% 늘어납니다."},
		{"id": "sacrifice", "name": "가족을 위한 희생은…", "needs": ["orchestra"], "cost": 8, "pos": Vector2(4840, -473), "passive": {"sacrifice": 1.0},
			"text": "1의 자리가 1인 웨이브를 마칠 때마다 마력이 25 증가합니다.\n에카의 별을 열었다면 가하는 피해가 10%, 받는 피해가 5% 늘어납니다."},
		{"id": "yin", "name": "음", "needs": ["orchestra"], "cost": 6, "pos": Vector2(5125, -527), "passive": {"yin": 0.1},
			"text": "SPACE 스킬에 맞은 적에게 침잠을 겁니다. 침잠에 걸린 적에게 가하는 피해가 10% 늘어납니다."},
		{"id": "dont_touch", "name": "만지지 마", "needs": ["orchestra"], "cost": 6, "pos": Vector2(4840, -581), "passive": {"dont_touch": 1.0},
			"text": "나를 맞힌 적은 1d마력만큼 피해를 받습니다(적마다 1초에 한 번)."},
		{"id": "lucky", "name": "행운아", "needs": ["orchestra"], "cost": 6, "pos": Vector2(5125, -635), "passive": {"luck": 0.05},
			"text": "적을 쓰러뜨렸을 때의 아이템 드랍율이 5% 늘어납니다(보스 제외)."},
		{"id": "gold", "name": "횡베기", "needs": ["ieum"], "cost": 5, "pos": Vector2(5290, -250), "space": "gold"},
		{"id": "crossing", "name": "[E] 베어가르기", "needs": ["gold"], "cost": 6, "pos": Vector2(5415, -345), "key": "skill_e", "skill": "crossing"},
		{"id": "carry", "name": "[R] 이어감", "needs": ["gold"], "cost": 8, "pos": Vector2(5415, -430), "key": "skill_r", "skill": "carry"},
	]},
	{"name": "도시 유람기 2", "stars": [
		{"id": "city2", "name": "도시 유람기 2", "needs": [], "cost": 1, "pos": Vector2(0, 0), "big": true, "bonus": {"speed": 0.05},
			"text": "이동속도가 5% 늘어납니다."},
		{"id": "finger", "name": "손가락", "needs": ["city2"], "cost": 2, "pos": Vector2(0, -110), "big": true, "stats": 1,
			"text": "모든 스탯이 1 증가합니다."},
		{"id": "soji", "name": "소지", "needs": ["finger"], "cost": 3, "pos": Vector2(0, -220), "big": true, "gain": {"pro": 5},
			"text": "숙련이 5 증가합니다."},
		{"id": "unru", "name": "공운루", "needs": ["soji"], "cost": 4, "pos": Vector2(0, -330), "big": true, "gain": {"agi": 10},
			"text": "민첩이 10 증가합니다."},
		{"id": "reaper", "name": "Skul :: 그림리퍼", "needs": ["unru"], "cost": 4, "pos": Vector2(-320, -420), "passive": {"reaper": 1.0},
			"text": "적을 처치할 때마다 공운루ㅡ영혼을 1 얻고, 1마다 숙련이 1 늘어납니다. 웨이브가 끝나면 0이 됩니다.\n10의 배수 웨이브에는 앞 웨이브의 영혼이 이어집니다."},
		{"id": "undefined", "name": "시지프 :: 미정의, 부정의", "needs": ["reaper"], "cost": 6, "pos": Vector2(-250, -540), "passive": {"undefined": 1.0},
			"text": "출혈, 진창, 그림자의 권능, 감춰진 달의 이면, 크레센도에 걸리지 않습니다.\n신경 손상은 절반만 쌓입니다. 흐트러짐은 막지 못합니다."},
		{"id": "amita", "name": "전두엽 :: 아미타", "needs": ["reaper"], "cost": 4, "pos": Vector2(-660, -540), "passive": {"amita": 1.0},
			"text": "최대 체력이 가장 많은 적을 \"가장 악한 자\"로 표시하고, 시야 밖이면 방향을 알려 줍니다.\n그 적에게 주는 피해가 15% 늘고, 그 적 쪽으로 움직일 때 이동속도가 10% 늘어납니다."},
		{"id": "requiem", "name": "문명 :: 장엄제", "needs": ["reaper"], "cost": 6, "pos": Vector2(-480, -480), "passive": {"requiem": 0.1},
			"text": "피해 주사위가 기댓값의 115% 이상이면 그 피해가 10% 늘어납니다.\n회피에 성공하면 다음 스킬 피해가 5% 늘어납니다(겹치지 않음)."},
		{"id": "galla", "name": "갈라베기", "needs": ["unru"], "cost": 5, "pos": Vector2(300, -420), "space": "galla"},
		{"id": "heaven", "name": "천이성도", "needs": ["galla"], "cost": 6, "pos": Vector2(330, -540), "passive": {"heaven": 1.0},
			"text": "적의 빨간 영역 안에 있다가 공격이 떨어지기 전에 빠져나오면 회피에 성공합니다.\n회피하면 그 적에게 지금 쓰는 SPACE 스킬의 절반 피해로 반격합니다. 1초에 한 번."},
		{"id": "hyeonga", "name": "현가불철", "needs": ["galla"], "cost": 4, "pos": Vector2(110, -510), "passive": {"hyeonga": 3.0},
			"text": "SPACE 스킬이 적을 맞히면 MP를 3 회복합니다. 개화한 동안에는 대신 최대 MP의 3%를 회복합니다."},
		{"id": "snail", "name": "[Q] 소망 :: 우렁각시", "needs": ["galla"], "cost": 6, "pos": Vector2(640, -500), "key": "skill_q", "skill": "snail"},
		{"id": "kynee", "name": "[Q] 퀴네에", "needs": ["heaven"], "cost": 6, "pos": Vector2(290, -650), "key": "skill_q", "skill": "kynee"},
		{"id": "glance", "name": "[E] 흘겨본 감각", "needs": ["heaven"], "cost": 8, "pos": Vector2(480, -620), "key": "skill_e", "skill": "glance"},
		{"id": "monster", "name": "[E] 소망 :: 고독의 괴물", "needs": ["snail"], "cost": 8, "pos": Vector2(760, -600), "key": "skill_e", "skill": "monster"},
		{"id": "syzygy", "name": "[R] 개화 E.G.O. 삭망", "needs": ["hyeonga"], "cost": 10, "pos": Vector2(70, -620), "key": "skill_r", "skill": "syzygy", "passive": {"bloom_ego": 1.0},
			"quote": "어두운 달은 눈을 가리며, 밝은 달은 눈을 띄우리라"},
		{"id": "existence", "name": "시지프 :: 실존", "needs": ["syzygy", "undefined"], "cost": 8, "pos": Vector2(-90, -720), "key": "skill_r", "skill": "existence", "follows": "syzygy",
			"quote": "외부에서 이유를 찾지 마라. 그 자체로 살아가는 것이다."},
	]},
	{"name": "테라기담 1", "stars": [
		{"id": "terra", "name": "테라기담 1", "needs": [], "cost": 1, "pos": Vector2(0, 0), "big": true, "passive": {"cooldown": 0.05},
			"text": "스킬 쿨타임이 5% 줄어듭니다."},
		{"id": "tanu", "name": "타누", "needs": ["terra"], "cost": 4, "pos": Vector2(-1500, -150), "big": true, "gain": {"str": 5, "vit": 5},
			"text": "근력과 체력이 5씩 증가합니다."},
		{"id": "wyvern", "name": "와이번", "needs": ["tanu"], "cost": 4, "pos": Vector2(-1800, -250), "passive": {"guard": 0.05, "wyvern": 10.0},
			"text": "받는 피해가 5% 줄어듭니다.\n웨이브를 시작할 때 그 웨이브 동안 근력이 10 늘어납니다."},
		{"id": "tough", "name": "강골", "needs": ["wyvern"], "cost": 6, "pos": Vector2(-2080, -350), "passive": {"guard": 0.1, "power": 0.1},
			"text": "받는 피해가 10% 줄고, 가하는 피해가 10% 늘어납니다."},
		{"id": "stubborn", "name": "아집", "needs": ["wyvern"], "cost": 6, "pos": Vector2(-1880, -350), "passive": {"stubborn": 0.5},
			"text": "상태 이상으로 받는 피해가 절반이 됩니다.\n스킬의 피해 주사위가 기댓값 이하면 다시 굴려 가장 높은 값을 씁니다(스킬 한 번에 3회까지).\n다시 굴릴 때마다 이번 웨이브 동안 최대 체력이 1% 줄어듭니다(30%까지)."},
		{"id": "bloom", "name": "피어오르는 전투의 향기", "needs": ["wyvern"], "cost": 4, "pos": Vector2(-1600, -350), "passive": {"seal": 1.0},
			"text": "웨이브를 시작할 때 피의 봉인을 10 얻습니다. 스킬이 적을 맞힐 때마다 1 줄어듭니다."},
		{"id": "bloody", "name": "피로 물들은 마검", "needs": ["bloom", "yap"], "cost": 6, "pos": Vector2(-1720, -460), "passive": {"counter": 1.0},
			"text": "나나 소환된 아군이 피해를 받으면 때린 적에게 얍!으로 반격합니다(5초에 한 번).\n봉인을 푸는 스킬을 쓸 수 있으면 대신 그 스킬로 반격합니다."},
		{"id": "yap", "name": "얍!", "needs": ["tanu"], "cost": 5, "pos": Vector2(-1200, -250), "space": "yap"},
		{"id": "tanu_slam", "name": "[Q] 타누ㅡ내려찍기!", "needs": ["yap"], "cost": 6, "pos": Vector2(-900, -330), "key": "skill_q", "skill": "tanu_slam"},
		{"id": "tanu_heart", "name": "[E] 타누ㅡ진심 내려찍기!!", "needs": ["yap"], "cost": 8, "pos": Vector2(-1020, -440), "key": "skill_e", "skill": "tanu_heart"},
		{"id": "unpack1", "name": "[R] 포장 하나 뜯을게요!!", "needs": ["yap", "bloom"], "cost": 8, "pos": Vector2(-1400, -460), "key": "skill_r", "skill": "unpack1"},
		{"id": "unpack2", "name": "두 번째 포장지 까지 뜯게되네요!", "needs": ["unpack1"], "cost": 4, "pos": Vector2(-1400, -560), "key": "skill_r", "skill": "unpack2", "follows": "unpack1"},
		{"id": "unpack3", "name": "여기까지 뜯는 것도, 오랜만인데요?", "needs": ["unpack2"], "cost": 6, "pos": Vector2(-1400, -660), "key": "skill_r", "skill": "unpack3", "follows": "unpack1"},
		{"id": "scent", "name": "전투의 향이 느껴 지시나요?", "needs": ["unpack3", "tanu_heart"], "cost": 6, "pos": Vector2(-1180, -770), "key": "skill_e", "skill": "scent", "follows": "tanu_heart"},
		{"id": "bullseye", "name": "불스아이네요!!!!", "needs": ["unpack3"], "cost": 8, "pos": Vector2(-1560, -770), "key": "skill_r", "skill": "bullseye", "follows": "unpack1"},
		{"id": "arganess", "name": "아르가네스", "needs": ["terra"], "cost": 4, "pos": Vector2(-560, -190), "big": true, "gain": {"mag": 5, "pro": 5},
			"text": "악의의 범람 - 아르가네스. 마력과 숙련이 5씩 증가합니다.\n인적 사항: 아르가네스 플레르묀 오르바나 뒤센트 솔레 데 폰테네시아 퓌조\n(Arganess Frerwmenn Orvana Desencth Sole` De Pawnthenecia Fiwzo)\n빅토리아, 프라이멀 캐스터. 키워드: 테라기담, 드라코 (인간이 아님)"},
		{"id": "flame", "name": "아르가네스 - 플레임", "needs": ["arganess"], "cost": 5, "pos": Vector2(-560, -300), "space": "flame",
			"quote": "하, 이 몸이 가장 먼저 깨우친, 이 몸을 상징하는 불꽃이 아니겠느냐."},
		{"id": "deep_burn", "name": "염열 화상", "needs": ["flame"], "cost": 8, "pos": Vector2(-780, -400), "passive": {"deep_burn": 0.5},
			"text": "소각 폭발 중인 적에게 주는 피해의 50%를 막을 수 없는 피해로 더 줍니다.\n그 적의 화상은 두 배로 들어가고, 한도를 넘은 화상은 바로 피해가 됩니다.",
			"quote": "그대의 추악함마저, 이 몸의 아름다운 불꽃 아래 가려지는 것 같구나."},
		{"id": "inferno", "name": "[Q] 업화 작열", "needs": ["flame"], "cost": 6, "pos": Vector2(-560, -400), "key": "skill_q", "skill": "inferno",
			"quote": "이 몸이 친히 더러운 죄를 품은 그대를 작열케 하니, 엎드려 감복하거라."},
		{"id": "wheel", "name": "[E] 운명의 수레바퀴", "needs": ["flame"], "cost": 8, "pos": Vector2(-328, -430), "key": "skill_e", "skill": "wheel",
			"quote": "운명의 수레바퀴를 스스로 굴리는 이야 말로, 드높은 고결함에 닿을 자격이 있나니."},
		{"id": "deathfire", "name": "[R] 죽음에서 타오르는 불꽃", "needs": ["inferno"], "cost": 8, "pos": Vector2(-560, -505), "key": "skill_r", "skill": "deathfire",
			"quote": "이 몸의 긍지가 죽음 앞에 꺼지지 않듯, 불꽃 또한 그러하노라."},
		{"id": "ruhen", "name": "뤼헨", "needs": ["terra"], "cost": 4, "pos": Vector2(0, -150), "big": true, "gain": {"vit": 5, "agi": 5},
			"text": "체력과 민첩이 5씩 증가합니다.\n인적 사항: 종족 엘라피아"},
		{"id": "ram", "name": "들이받기", "needs": ["ruhen"], "cost": 5, "pos": Vector2(0, -255), "passive": {"plate": 1.0}, "space": "ram"},
		{"id": "wall", "name": "부딪쳐 쌓는 벽", "needs": ["ram"], "cost": 6, "pos": Vector2(-70, -355), "passive": {"wall": 0.3},
			"text": "스킬로 입힌 피해의 30%만큼 방패를 얻습니다. 단단해지기로 돌려준 피해도 셉니다.\n방패는 웨이브가 끝날 때까지 남고, 최대 체력의 30%까지 쌓입니다."},
		{"id": "stand", "name": "무너져도 선 자리", "needs": ["wall"], "cost": 8, "pos": Vector2(-70, -455), "passive": {"stand": 1.0},
			"text": "방패가 깨질 때 넘친 피해를 받지 않고, 1d체력 - 넘친 피해/5만큼 체력을 회복합니다(최소 1).\n3초에 한 번 일어납니다."},
		{"id": "harden_up", "name": "[Q] 단단해지기", "needs": ["ram"], "cost": 6, "pos": Vector2(170, -355), "key": "skill_q", "skill": "harden_up"},
		{"id": "solid", "name": "[R] 부숴지지 않는 방패", "needs": ["harden_up"], "cost": 8, "pos": Vector2(210, -455), "passive": {"blessing": 0.5}, "key": "skill_r", "skill": "solid"},
		{"id": "yukino", "name": "유키노", "needs": ["terra"], "cost": 4, "pos": Vector2(640, -150), "big": true, "gain": {"mag": 5, "agi": 5},
			"text": "마력과 민첩이 5씩 증가합니다."},
		{"id": "absorb", "name": "영혼 흡수", "needs": ["yukino"], "cost": 4, "pos": Vector2(460, -250), "passive": {"souls": 1.0},
			"text": "웨이브를 시작할 때 영혼이 5가 됩니다. 적을 처치할 때마다 영혼을 1 얻습니다(최대 10)."},
		{"id": "soul", "name": "영혼 방류", "needs": ["yukino"], "cost": 5, "pos": Vector2(740, -250), "space": "soul"},
		{"id": "moonlight", "name": "월광의 그림자", "needs": ["soul"], "cost": 4, "pos": Vector2(600, -355), "passive": {"moon": 1.0},
			"text": "SPACE, Q, R 스킬이 적을 맞힐 때마다 월광을 1 얻습니다(최대 10).\n한 번의 공격이 여러 명을 맞혀도 1입니다."},
		{"id": "grip", "name": "[Q] 그림자의 권능", "needs": ["soul"], "cost": 6, "pos": Vector2(880, -355), "key": "skill_q", "skill": "grip"},
		{"id": "eclipse", "name": "[E] 월식", "needs": ["moonlight"], "cost": 6, "pos": Vector2(520, -460), "key": "skill_e", "skill": "eclipse"},
		{"id": "total_eclipse", "name": "개기 월식", "needs": ["eclipse"], "cost": 6, "pos": Vector2(520, -560), "key": "skill_e", "skill": "total_eclipse", "follows": "eclipse"},
		{"id": "domain", "name": "[R] 감춰진 달의 이면", "needs": ["grip", "moonlight"], "cost": 8, "pos": Vector2(800, -470), "key": "skill_r", "skill": "domain"},
		{"id": "taesun", "name": "오태순", "needs": ["terra"], "cost": 4, "pos": Vector2(1440, -150), "big": true, "gain": {"mag": 5, "vit": 5}, "passive": {"dual": 1.0},
			"text": "마력과 체력이 5씩 증가합니다. 이중인격이 함께 생깁니다.\n이중인격: 5초마다 1d28을 굴려 28이 나오면 5초 동안 내가 주는 모든 회복이 공격으로 바뀌어,\n시야 안의 나, 아군, 적 가운데 무작위 하나에게 그만큼 피해를 줍니다."},
		{"id": "sword_talent", "name": "검술 재능", "needs": ["taesun"], "cost": 4, "pos": Vector2(1140, -250), "passive": {"skill_power": 0.1},
			"text": "스킬 피해가 10% 늘어납니다. 단검을 장착하면 적용되지 않습니다."},
		{"id": "devotion", "name": "희생적인 힐", "needs": ["taesun"], "cost": 6, "pos": Vector2(1370, -250), "passive": {"devotion": 1.0},
			"text": "10초마다 나나 아군이 다쳐 있으면 내 최대 체력의 1d5%(체력이 절반 아래면 5%)를 잃고, 1초 뒤 그 2~4배를 회복합니다.\n다친 아군에게는 그 1d14배를 나눠 회복합니다. 이 자해로는 흐트러지거나 쓰러지지 않습니다."},
		{"id": "holy", "name": "성검의 빛", "needs": ["taesun"], "cost": 5, "pos": Vector2(1660, -250), "space": "holy"},
		{"id": "aid", "name": "[Q] 성검의 빛ㅡ아군", "needs": ["holy"], "cost": 6, "pos": Vector2(1530, -355), "key": "skill_q", "skill": "aid"},
		{"id": "smoke", "name": "[E] 연막", "needs": ["holy"], "cost": 6, "pos": Vector2(1820, -355), "key": "skill_e", "skill": "smoke"},
		{"id": "help", "name": "내가 돕겠다냥", "needs": ["aid"], "cost": 6, "pos": Vector2(1370, -460), "passive": {"help": 1.0},
			"text": "성검의 빛으로 강해진 아군이 SPACE로 적을 맞히면, 내가 그 적에게\n마력 x 0.8 + 1d(마력 x 0.6)의 막을 수 없는 피해를 줍니다. 아군이 한 번 공격할 때 한 번입니다."},
		{"id": "holy_sword", "name": "성검", "needs": ["aid"], "cost": 6, "pos": Vector2(1640, -460), "passive": {"light": 1.0},
			"text": "내 스킬이나 희생적인 힐로 회복이나 보호막을 줄 때마다 성광을 3 얻습니다(최대 40)."},
		{"id": "holy_form", "name": "[R] 성검현현", "needs": ["holy_sword"], "cost": 8, "pos": Vector2(1640, -560), "key": "skill_r", "skill": "holy_form"},
		{"id": "release", "name": "성검개방", "needs": ["holy_form"], "cost": 8, "pos": Vector2(1640, -660), "key": "skill_r", "skill": "release", "follows": "holy_form"},
		{"id": "trent", "name": "트렌트", "needs": ["terra"], "cost": 4, "pos": Vector2(2200, -60), "big": true, "gain": {"pro": 5, "vit": 5},
			"text": "숙련과 체력이 5씩 증가합니다.\n인적 사항: 에기르, 로도스 아일랜드의 오퍼레이터"},
		{"id": "resonance", "name": "공명검", "needs": ["trent"], "cost": 5, "pos": Vector2(2200, -165), "space": "resonance"},
		{"id": "sharpen", "name": "[Q] 공격강화 a", "needs": ["resonance"], "cost": 6, "pos": Vector2(1980, -250), "key": "skill_q", "skill": "sharpen"},
		{"id": "accel", "name": "[E] 아첼레란도", "needs": ["resonance"], "cost": 6, "pos": Vector2(2220, -300), "passive": {"crescendo": 1.0}, "key": "skill_e", "skill": "accel"},
		{"id": "no_guard", "name": "노 가드", "needs": ["resonance"], "cost": 4, "pos": Vector2(2400, -260), "passive": {"no_guard": 1.0, "power": 0.1, "guard": -0.05},
			"text": "SPACE 스킬이 빗나가면 시야 안의 가장 가까운 적에게 반드시 맞습니다.\n가하는 피해가 10%, 받는 피해가 5% 늘어납니다."},
		{"id": "grand", "name": "[R] 대단원", "needs": ["accel"], "cost": 8, "pos": Vector2(2220, -395), "key": "skill_r", "skill": "grand"},
	]},
	{"name": "테라기담 2", "stars": []},
	{"name": "태독시", "stars": []},
	{"name": "나히아", "stars": []},
]

const SUMMON_MP := 30.0
const SUMMON_STAT_RATIO := 1.0 / 3.0
## 소환되는 아군. offset은 플레이어를 기준으로 나타나는 자리.
const SUMMONS := {
	"sword": {"name": "검", "offset": Vector2(-30, 8), "picture": "sword", "sheet": preload("res://assets/sprites/ally_sword.png")},
	"spear": {"name": "창", "offset": Vector2(30, 8), "picture": "spear", "sheet": preload("res://assets/sprites/ally_spear.png")},
	"hammer": {"name": "망치", "offset": Vector2(0, -28), "picture": "hammer", "sheet": preload("res://assets/sprites/ally_hammer.png")},
}

const BASIC := "basic"
## SPACE 공격. 피해는 PlayerStats.roll_strike()에서 굴리고 mult를 곱한다.
## owner는 그 스킬이 속한 갈래(주인이 같은 아이템의 효과가 달라진다).
## count는 주사위 수, sides는 스탯에서 주사위 한 개의 눈이 되는 비율, hits는 베는 횟수. stat의 best는 근력, 민첩, 체력 가운데 가장 높은 것.
## bleed와 rupture는 입힌 피해에서 출혈과 파열이 되는 비율, sink는 침잠, push는 밀쳐내는 힘.
## 여러 번 베는 공격은 sides와 flat(스탯에서 그대로 더하는 비율)을 베기마다의 배열로 적을 수 있다. scorch는 소각 손상, taunt는 도발. bonus는 mult를 곱하기 전에 더하는 값.
## shape는 arc(부채꼴), line(찌르기), circle(앞쪽 원)이고 reach는 공격 범위의 배수.
const STRIKES := {
	"basic": {"name": "기본 공격", "stat": "str", "mult": 1.0, "dice": "1d근력", "shape": "arc", "reach": 1.0, "color": Color.WHITE, "picture": "basic"},
	"cleave": {"name": "내려베기", "owner": "chess", "stat": "str", "mult": 2.0, "dice": "1d근력 x 2", "shape": "arc", "reach": 1.0, "color": Color("efd875"), "picture": "cleave"},
	"thrust": {"name": "내려찌르기", "owner": "chess", "stat": "agi", "mult": 2.0, "dice": "1d민첩 x 2", "shape": "line", "reach": 1.0, "color": Color.WHITE, "picture": "thrust"},
	"slam": {"name": "내려찍기", "owner": "chess", "stat": "vit", "mult": 2.0, "dice": "1d체력 x 2", "shape": "circle", "reach": 1.0, "color": Color.WHITE, "picture": "slam"},
	"coward": {"name": "이 비겁한...!", "owner": "chess", "stat": "agi", "mult": 2.0, "dice": "1d민첩 x 2", "shape": "arc", "reach": 1.0, "color": Color("b7a0e8"), "picture": "coward",
		"text": "쓴 뒤 2초 동안 이동속도가 10% 늘어납니다."},
	"jab": {"name": "쥐어박기", "owner": "chess", "stat": "str", "mult": 1.0, "count": 5, "sides": 0.2, "dice": "5d(근력/5)", "shape": "circle", "reach": 0.75, "color": Color("e0a070"), "picture": "jab",
		"text": "사거리가 짧은 대신 피해가 고르게 나옵니다."},
	"lance": {"name": "스피어 바이 스피어", "owner": "chess", "stat": "agi", "mult": 1.0, "dice": "1d민첩 x 3 - 1d민첩", "shape": "line", "reach": 1.25, "color": Color("9fd0f0"), "picture": "lance"},
	"step": {"name": "딛어베기", "owner": "yami", "stat": "str", "mult": 2.0, "dice": "1d근력 x 2", "shape": "arc", "reach": 1.0, "color": Color("d9d3ee"), "picture": "step", "rupture": 0.3, "step": 16.0,
		"text": "한 걸음 내디디며 벱니다. 파열(30%)."},
	"whack": {"name": "후려갈기기", "owner": "argia", "stat": "vit", "mult": 1.5, "dice": "1d체력 x 1.5", "shape": "arc", "reach": 1.0, "color": Color("d8433a"), "picture": "whack", "rupture": 0.4, "push": 300.0,
		"text": "적을 살짝 밀쳐냅니다. 파열(40%)."},
	"whip": {"name": "가르고도 붙잡는", "owner": "eka", "stat": "best", "mult": 1.5, "dice": "1d(근력, 민첩, 체력 중 가장 높은 것) x 1.5", "shape": "arc", "reach": 1.5, "color": Color("dfe6ee"), "picture": "whip", "bleed": 0.4,
		"text": "기본 공격보다 1.5배 넓게 휘두릅니다. 출혈(40%)."},
	"clock": {"name": "조감ㅡ내리찍기", "owner": "jogam", "stat": "str", "count": 2, "sides": 0.5, "mult": 1.5, "dice": "2d(근력/2) x 1.5", "shape": "circle", "reach": 1.0, "color": Color("fff6dc"), "picture": "clock", "sink": true,
		"text": "앞쪽 원 안을 내리찍습니다. 침잠."},
	"cloud": {"name": "구름가르기", "owner": "gayeomae", "stat": "agi", "sides": 0.6, "hits": 3, "mult": 1.0, "dice": "1d(민첩 x 0.6)", "shape": "arc", "reach": 1.0, "color": Color("f4d9d4"), "picture": "cloud", "bleed": 0.2,
		"text": "세 번 빠르게 벱니다. 출혈(20%)."},
	"gold": {"name": "횡베기", "owner": "ieum", "stat": "mag", "mult": 1.5, "dice": "1d마력 x 1.5", "shape": "arc", "reach": 1.0, "color": Color("f2cf5c"), "picture": "gold", "bleed": 0.3,
		"text": "출혈(30%)."},
	"yap": {"name": "얍!", "owner": "tanu", "stat": "str", "count": 2, "sides": 0.5, "mult": 1.5, "dice": "2d(근력/2) x 1.5", "shape": "arc", "reach": 1.0, "color": Color("d8a860"), "picture": "yap"},
	"flame": {"name": "아르가네스 - 플레임", "owner": "arganess", "stat": "mag", "mult": 1.5, "dice": "1d마력 x 1.5", "shape": "line", "reach": 1.2, "color": Color("5cb8ff"), "picture": "flame", "scorch": 10, "burns": true,
		"text": "앞으로 불꽃을 뻗습니다. 소각 손상(10)."},
	"ram": {"name": "들이받기", "owner": "ruhen", "stat": "mag+vit+pro", "mult": 1.0, "dice": "1d(마력+체력+숙련)", "shape": "line", "reach": 0.9, "color": Color("a8c0a0"), "picture": "ram", "step": 34.0, "push": 220.0, "taunt": true,
		"text": "짧게 돌진해 들이받고 도발합니다. 피해를 받을 때마다 남은 쿨타임이 1초 줄어듭니다."},
	"soul": {"name": "영혼 방류", "owner": "yukino", "stat": "mag", "sides": [0.8, 0.7, 0.7], "mult": 1.0, "dice": "1d(마력 x 0.8)", "shape": "line", "reach": 1.6, "color": Color("8cd0ff"), "picture": "soul",
		"text": "앞으로 영혼을 쏩니다. 영혼이 있으면 1씩 써서 1d(마력 x 0.7)을 두 번까지 더 쏩니다."},
	"resonance": {"name": "공명검", "owner": "trent", "stat": "str+pro", "sides": 0.5, "mult": 1.5, "dice": "1d((근력+숙련)/2) x 1.5", "shape": "arc", "reach": 1.1, "color": Color("8cc8ff"), "picture": "resonance"},
	"holy": {"name": "성검의 빛", "owner": "taesun", "stat": "mag", "mult": 1.5, "dice": "1d마력 x 1.5", "shape": "arc", "reach": 1.0, "color": Color("ffe08a"), "picture": "holy"},
	"manifest": {"name": "성검발현", "owner": "taesun", "stat": "mag", "sides": [0.5, 0.6], "flat": [0.5, 0.4], "hits": 2, "mult": 1.5, "dice": "마력/2 + 1d(마력/2)", "shape": "arc", "reach": 1.3, "color": Color("fff6d0"), "picture": "holy_form"},
	"galla": {"name": "갈라베기", "owner": "unru", "stat": "str+pro", "sides": 0.5, "bonus": 2.0, "mult": 1.5, "dice": "1d((근력+숙련)/2) x 1.5 + 3", "shape": "arc", "reach": 1.0, "color": Color("dff4f8"), "picture": "galla"},
}

## 소환이 아닌 Q, E, R 스킬
const SKILLS := {
	"split": {"name": "좌우로 갈라 내려찍기", "owner": "chess", "mp": 50.0, "cooldown": 10.0, "picture": "split",
		"text": "1d마력 + 1d민첩 x 2 피해를 주고 적을 뒤로 밀쳐냅니다. 쓰면 이번 웨이브 동안 민첩 +10."},
	"beat": {"name": "쳐죽임", "owner": "chess", "mp": 30.0, "cooldown": 8.0, "picture": "beat",
		"text": "1d근력 x 3 피해를 줍니다. 이 스킬로 적을 쓰러뜨리면 쿨타임이 초기화됩니다."},
	"stone": {"name": "스톤 클러스트 스트라이크", "owner": "chess", "mp": 50.0, "cooldown": 15.0, "picture": "stone",
		"text": "주변의 모든 적에게 2d근력 x 2 피해를 주고 1초 동안 기절시킵니다."},
	"guard": {"name": "방어", "owner": "chess", "mp": 20.0, "cooldown": 10.0, "picture": "guard",
		"text": "3초 동안 2d체력만큼 피해를 막는 보호막을 두릅니다."},
	"travel": {"name": "트레블 오브 나이트", "owner": "chess", "mp": 40.0, "cooldown": 10.0, "picture": "travel",
		"text": "앞으로 돌진하며 1d민첩 x 2 + 1d(이동속도 증가 %) 피해를 줍니다.\n빗나가면 가장 가까운 적에게 스피어 바이 스피어가 절반의 피해로 나갑니다."},
	"breath": {"name": "숨골라 가르기", "owner": "yami", "mp": 30.0, "cooldown": 8.0, "picture": "breath", "rupture": 0.3,
		"text": "X자로 두 번 베어 각각 1d근력 x 1.5 피해를 줍니다. 파열(30%)."},
	"danji": {"name": "단지", "owner": "yami", "mp": 50.0, "cooldown": 15.0, "picture": "danji",
		"text": "앞의 적 하나에게 1d근력 x 5 피해를 줍니다. 5초 동안 그 적이 주는 피해가 30% 줄어듭니다."},
	"mud": {"name": "진창다지기", "owner": "argia", "mp": 40.0, "cooldown": 10.0, "picture": "mud", "rupture": 0.4,
		"text": "주변을 두 번 내리쳐 각각 1d체력 x 1.5 피해를 주고, 2초 동안 적의 이동속도를 절반으로 줄입니다. 파열(40%)."},
	"grasp": {"name": "알고서도 붙잡는", "owner": "eka", "mp": 30.0, "cooldown": 8.0, "picture": "grasp", "bleed": 0.4,
		"text": "사복검을 길게 뻗어 1d(근력, 민첩, 체력 중 가장 높은 것) x 2.5 피해를 주고 앞으로 끌어당깁니다. 출혈(40%)."},
	"bond": {"name": "인연의 검", "owner": "eka", "mp": 50.0, "cooldown": 15.0, "picture": "bond", "bleed": 0.4,
		"text": "앞을 길게 베어 근력, 민첩, 체력 중 가장 높은 스탯 x 1.5 + 1d(그 스탯) 피해를 줍니다. 출혈(40%)."},
	"ground": {"name": "땅다지기", "owner": "jogam", "mp": 30.0, "cooldown": 8.0, "picture": "ground", "sink": true,
		"text": "주변 바닥을 내리쳐 2d(근력/2) x 3 피해를 줍니다. 침잠."},
	"harpoon": {"name": "작살내기", "owner": "jogam", "mp": 40.0, "cooldown": 10.0, "picture": "harpoon",
		"text": "시야 안에서 체력이 가장 많은 적에게 뛰어들어 근력 + 1d근력 x 2 피해를 줍니다.\n침잠에 걸린 적에게는 30% 더 줍니다."},
	"curtain": {"name": "구름장막", "owner": "gayeomae", "mp": 30.0, "cooldown": 8.0, "picture": "curtain", "bleed": 0.3,
		"text": "주변을 세 번 베어 각각 1d(민첩 x 0.8) 피해를 줍니다. 출혈(30%). 베는 0.6초 동안 피해를 받지 않습니다."},
	"cloudcut": {"name": "구름베기", "owner": "gayeomae", "mp": 50.0, "cooldown": 15.0, "picture": "cloudcut", "bleed": 0.3,
		"text": "앞으로 가로지르며 다섯 번 베어 각각 1d민첩 피해를 줍니다. 출혈(30%)."},
	"crossing": {"name": "베어가르기", "owner": "ieum", "mp": 30.0, "cooldown": 8.0, "picture": "crossing", "bleed": 0.3,
		"text": "앞으로 날아가는 검기로 1d마력 + 1d마력 x 2 피해를 줍니다. 출혈(30%)."},
	"carry": {"name": "이어감", "owner": "ieum", "mp": 50.0, "cooldown": 15.0, "picture": "carry", "bleed": 0.5,
		"text": "검은 불길 3발이 가까운 적부터 하나씩 날아가 각각 1d마력 x 1.5 피해를 줍니다. 출혈(50%)."},
	"tanu_slam": {"name": "타누ㅡ내려찍기!", "owner": "tanu", "mp": 30.0, "cooldown": 8.0, "picture": "tanu_slam",
		"text": "앞쪽 원 안을 내려찍어 2d(근력/2) x 3 피해를 줍니다."},
	"tanu_heart": {"name": "타누ㅡ진심 내려찍기!!", "owner": "tanu", "mp": 40.0, "cooldown": 10.0, "picture": "tanu_heart",
		"text": "더 넓은 원 안을 내려찍어 2d(근력/2) x 3.5 피해를 줍니다."},
	"unpack1": {"name": "포장 하나 뜯을게요!!", "owner": "tanu", "mp": 10.0, "cooldown": 15.0, "once": true, "picture": "unpack1",
		"text": "봉인이 7 이하일 때 2d(근력/2) x 4 피해를 주고 1단계 봉인 해제: 이번 웨이브 동안\n타누 스킬 피해 +20%, 타누 스킬을 쓸 때마다 최대 체력의 1%를 잃습니다."},
	"unpack2": {"name": "두 번째 포장지 까지 뜯게되네요!", "owner": "tanu", "mp": 10.0, "cooldown": 15.0, "once": true, "picture": "unpack2",
		"text": "봉인이 4 이하일 때 R이 이 스킬로 바뀝니다. 2d(근력/2) x 5 피해를 주고 2단계 봉인 해제:\n타누 스킬 피해 +40%, 타누 스킬을 쓸 때마다 최대 체력의 2%를 잃습니다."},
	"unpack3": {"name": "여기까지 뜯는 것도, 오랜만인데요?", "owner": "tanu", "mp": 10.0, "cooldown": 15.0, "once": true, "picture": "unpack3",
		"text": "봉인이 0일 때 R이 이 스킬로 바뀝니다. 3d(근력/2) x 4 피해를 주고 마검 - 다인슬레이브: 타누 스킬 피해 +70%,\n쓸 때마다 최대 체력의 3%를 잃고, 적이 보이는데 5초 동안 피해를 주지 못하면 20%를 잃습니다."},
	"scent": {"name": "전투의 향이 느껴 지시나요?", "owner": "tanu", "mp": 40.0, "cooldown": 10.0, "picture": "scent",
		"text": "다인슬레이브일 때 E가 이 스킬로 바뀝니다. 앞을 크게 베어 3d(근력/2) x 3 피해를 줍니다."},
	"bullseye": {"name": "불스아이네요!!!!", "owner": "tanu", "mp": 50.0, "cooldown": 15.0, "picture": "bullseye",
		"text": "다인슬레이브일 때 R이 이 스킬로 바뀝니다. 앞을 길게 꿰뚫어 4d(근력/2) x 3 피해를 20% 더 줍니다.\n이 스킬로는 체력을 잃지 않습니다."},
	"inferno": {"name": "업화 작열", "owner": "arganess", "mp": 40.0, "cooldown": 10.0, "picture": "inferno", "scorch": 20, "burns": true,
		"text": "시야 안의 모든 적에게 2d(마력/2) x 2.5 피해를 줍니다. 소각 손상(20)."},
	"wheel": {"name": "운명의 수레바퀴", "owner": "arganess", "mp": 30.0, "cooldown": 8.0, "picture": "wheel",
		"text": "1d4를 굴려 가장 가까운 적에게 마력의 3%, 25%, 250%, 500% 피해와 소각 손상 0, 5, 50, 99를 줍니다."},
	"deathfire": {"name": "죽음에서 타오르는 불꽃", "owner": "arganess", "mp": 50.0, "cooldown": 15.0, "picture": "deathfire", "scorch": 25, "burns": true,
		"text": "불꽃 3발이 가까운 적부터 날아가 2d((마력+숙련)/2) x 1.2 피해와 화상(30%)을 줍니다. 소각 손상(25).\n같은 적에게 겹치면 절반이 되고, 체력이 절반 아래가 된 적은 업화 작열을 절반의 피해로 한 번 더 맞습니다."},
	"harden_up": {"name": "단단해지기", "owner": "ruhen", "mp": 20.0, "cooldown": 8.0, "picture": "harden_up",
		"text": "1d(숙련+체력)만큼 방패를 얻고(방패가 남아 있으면 절반) 주변의 적을 도발합니다.\n방패가 깨질 때까지 받는 피해가 1d(체력/3)만큼 줄고, 줄어든 만큼 때린 적에게 돌려줍니다."},
	"solid": {"name": "부숴지지 않는 방패", "owner": "ruhen", "mp": 40.0, "cooldown": 15.0, "picture": "solid",
		"text": "가호: 소환된 아군 하나가 받는 피해의 절반을 대신 받고, 그 아군이 쓰러지면 10초 동안 그 스탯을 얻습니다.\n쓰면 나와 그 아군이 1d(두 체력의 합)만큼 방패를 얻고, 아군의 방패를 깬 적은 반격을 받습니다.\n아군이 없으면 1d체력 x 2만큼 방패를 얻고, 깨질 때 네 번 반격합니다."},
	"grip": {"name": "그림자의 권능", "owner": "yukino", "mp": 30.0, "cooldown": 8.0, "picture": "grip",
		"text": "가까운 적 5명까지 2d(마력/2) x 1.5 피해를 주고 그림자 속박을 3 겁니다. 이미 속박된 적은 한 번 더 맞습니다.\n속박된 적은 이동속도가 절반이 되고(보스는 20%), 3초마다 1씩 줄어듭니다."},
	"eclipse": {"name": "월식", "owner": "yukino", "mp": 0.0, "cooldown": 1.0, "picture": "eclipse",
		"text": "월광 5를 써서 가까운 적 5명까지 1d마력 x 2 피해를 줍니다."},
	"total_eclipse": {"name": "개기 월식", "owner": "yukino", "mp": 0.0, "cooldown": 1.0, "picture": "total_eclipse",
		"text": "월광이 7 이상이면 E가 이 스킬로 바뀝니다. 월광 7을 써서 가까운 적 3명까지 1d마력 x 2 피해와\n1d마력 x 1.5의 막을 수 없는 피해를 주고 영혼을 1 얻습니다."},
	"domain": {"name": "감춰진 달의 이면", "owner": "yukino", "mp": 50.0, "cooldown": 20.0, "picture": "domain",
		"text": "4.5초 동안 영역을 폅니다. 가까운 적에게 1d마력 x 4, 이어서 시야 안의 모든 적에게 1d마력 x 2와 1d마력 x 1.5,\n마지막에 3d(마력 x 월광/10) x 2 피해를 줍니다. 그동안 아군의 피해가 20% 늘지만,\n나는 SPACE, Q, E를 쓸 수 없고 MP가 회복되지 않습니다."},
	"sharpen": {"name": "공격강화 a", "owner": "trent", "mp": 10.0, "cooldown": 0.0, "again": "SPACE 스킬을 5번 맞히면 다시", "picture": "sharpen",
		"text": "다음 SPACE 스킬의 피해가 (100+숙련)% 늘어납니다."},
	"accel": {"name": "아첼레란도", "owner": "trent", "mp": 30.0, "cooldown": 8.0, "picture": "accel",
		"text": "트렌트의 스킬이 맞을 때마다 크레센도를 1 겁니다(최대 3). 1마다 트렌트의 스킬로 받는 피해가 10% 늘어납니다.\n쓰면 크레센도가 3인 가까운 적에게 5d(근력/3) x 2 피해를 주고 주사위 값만큼 회복합니다.\n그 적의 크레센도는 사라지고 데크레센도가 3 걸려, 1마다 주는 피해가 5% 줄어듭니다."},
	"grand": {"name": "대단원", "owner": "trent", "mp": 50.0, "cooldown": 15.0, "picture": "grand",
		"text": "크레센도와 데크레센도가 모두 3인 적이 보일 때 씁니다. 시야 안의 모든 적에게\n1d(숙련+근력) + 숙련 + 근력 피해를 주고, 둘 다 3인 적은 둘을 없애며 같은 값의 막을 수 없는 피해를 한 번 더 줍니다."},
	"aid": {"name": "성검의 빛ㅡ아군", "owner": "taesun", "mp": 20.0, "cooldown": 8.0, "picture": "aid",
		"text": "체력 비율이 가장 낮은 아군에게 5초 동안 1d마력 x 2의 보호막을 주고 가하는 피해를 20% 늘립니다.\n그동안 내가 가하는 피해와 이동속도는 10% 줄어듭니다. 아군이 없으면 나에게 보호막만 줍니다."},
	"smoke": {"name": "연막", "owner": "taesun", "mp": 30.0, "cooldown": 15.0, "picture": "smoke",
		"text": "5초 동안 내가 가하는 피해가 50% 늘어납니다."},
	"holy_form": {"name": "성검현현", "owner": "taesun", "mp": 0.0, "cooldown": 0.0, "picture": "holy_form",
		"text": "성광이 20 이상일 때 씁니다. 15초 동안 SPACE가 두 번 베는 성검발현으로 바뀌고, 준 피해의 절반만큼\n체력 비율이 가장 낮은 아군을 회복합니다. 끝나면 성광이 0이 됩니다."},
	"release": {"name": "성검개방", "owner": "taesun", "mp": 0.0, "cooldown": 0.0, "picture": "release",
		"text": "성검현현의 마지막 5초에 R이 이 스킬로 바뀝니다(한 번). 시야 안의 모든 적에게 마력 x (성광/10) + 1d(마력 x 2)\n피해를 주고, 준 피해의 절반만큼 나를 뺀 모든 아군을 회복합니다."},
	"snail": {"name": "소망 :: 우렁각시", "owner": "unru", "mp": 30.0, "cooldown": 8.0, "picture": "snail", "sink": true,
		"text": "앞쪽 원 안에 1d숙련 x 2 + 10 피해를 줍니다. 침잠을 걸고, 이 침잠은 느려짐이 두 배(40%, 보스 20%)입니다."},
	"kynee": {"name": "퀴네에", "owner": "unru", "mp": 40.0, "cooldown": 15.0, "picture": "kynee",
		"text": "2초 동안 완벽하게 숨습니다. 적이 나를 노리지 못하고, 닿은 공격은 모두 회피합니다."},
	"glance": {"name": "흘겨본 감각", "owner": "unru", "mp": 30.0, "cooldown": 8.0, "picture": "glance", "rupture": 0.3,
		"text": "마지막으로 회피한 공격과 같은 모양으로 1d민첩 x 3 피해를 줍니다. 파열(30%). 기억은 웨이브가 끝나면 사라집니다.\n같은 모양을 3번 더 회피하면 숙달되어 이번 판 동안 남고, 파열이 50%로 늘어납니다."},
	"monster": {"name": "소망 :: 고독의 괴물", "owner": "unru", "mp": 40.0, "cooldown": 0.0, "once": true, "picture": "monster",
		"text": "앞쪽 원 안에 2d체력 + 15 피해를 주고, 준 피해만큼 체력을 회복합니다(최대 체력의 30%까지).\n웨이브가 끝날 때까지 주사위 값의 20%만큼 근력과 민첩이 늘어납니다."},
	"syzygy": {"name": "개화 E.G.O. 삭망", "owner": "unru", "mp": 0.0, "cooldown": 0.0, "once": true, "picture": "syzygy",
		"text": "체력, 근력, 민첩이 30 늘고, 5초마다 최대 MP의 20 - 1d(숙련/10)%를 잃습니다. MP가 0이 되면 풀립니다.\n망월: 주는 피해 +50%, 공격 중이 아닌 적에게는 +75%. 5초마다 삭월과 번갈아 옵니다.\n삭월: 적이 20%(보스 10%) 느려지고, 적이 우리 편보다 적지 않으면 쿨타임이 25% 빨리 찹니다."},
	"existence": {"name": "시지프 :: 실존", "owner": "unru", "mp": 0.0, "cooldown": 0.0, "once": true, "picture": "existence",
		"text": "체력이 10% 이하면 R이 이 스킬로 바뀌고, 흐트러져도 쓸 수 있습니다. 주변에 1d숙련 x 1.5 + 1d마력 + 10 피해를 주고\n준 피해만큼 회복합니다(최대 체력의 50%까지). 쓰지 않은 웨이브에는 죽을 피해를 한 번 체력 1로 버팁니다."},
}


## 스킬을 쓰는 장면을 그린 카드 그림
static func art(picture: String) -> Texture2D:
	return load("res://assets/skills/%s.png" % picture)


## 스킬 칸에 넣는, 카드 그림의 한가운데
static func icon(picture: String) -> Texture2D:
	return load("res://assets/skills/%s_icon.png" % picture)


## 그 키(attack은 SPACE)에 놓을 수 있는 모든 별. 아직 열지 않은 것도 들어 있다.
static func stars_for(key: String) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	if key == "attack":
		list.append({"id": BASIC, "space": BASIC})
	for tech in LIST:
		for star: Dictionary in tech.stars:
			if star.has("space") if key == "attack" else star.get("key", "") == key and not star.has("follows"):
				list.append(star)
	return list


## 그 스킬을 쓰는 키
static func key_of(skill: String) -> String:
	for tech in LIST:
		for star: Dictionary in tech.stars:
			if star.get("skill", "") == skill:
				return star.key
	return ""


## 키에 놓는 스킬의 이름과 그림
static func skill_info(star: Dictionary) -> Dictionary:
	if star.has("space"):
		return STRIKES[star.space]
	if star.has("summon"):
		var ally: Dictionary = SUMMONS[star.summon]
		return {"name": SaveData.ally_name(ally.name) + " 소환", "mp": SUMMON_MP, "picture": star.summon}
	return SKILLS[star.skill]


## 별을 가리켰을 때 보여줄 설명
static func describe(star: Dictionary) -> String:
	return _effect(star).strip_edges() + ("\n\"%s\"" % star.quote if star.has("quote") else "")


static func _effect(star: Dictionary) -> String:
	if star.has("summon"):
		return "내 스탯의 1/3을 가진 %s 소환합니다. 내 입력대로 움직이고 내 SPACE 공격을 씁니다.\nMP %d 소모, 웨이브마다 한 번, 필드에 한 명까지." % [
			SaveData.ally_name(SUMMONS[star.summon].name) + ("를" if star.summon == "hammer" else "을"), roundi(SUMMON_MP)]
	if star.has("space"):
		var strike: Dictionary = STRIKES[star.space]
		return "SPACE 공격: %s 피해%s, 쿨타임 %s초\n%s" % [strike.dice, " %d번" % strike.hits if strike.has("hits") else "", String.num(Balance.STRIKE_COOLDOWN[star.space], 1).trim_suffix(".0"), strike.get("text", "")]
	if star.has("skill"):
		var skill: Dictionary = SKILLS[star.skill]
		return "%s\nMP %d 소모, %s" % [skill.text, roundi(skill.mp), rest(skill)]
	return star.get("text", "")


## 스킬을 다시 쓸 수 있을 때까지를 적은 글
static func rest(skill: Dictionary) -> String:
	if skill.has("again"):
		return skill.again
	if skill.has("once"):
		return "웨이브마다 한 번"
	return "쿨타임 %d초" % roundi(skill.cooldown) if skill.cooldown > 0.0 else "쿨타임 없음"
