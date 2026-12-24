class_name Cards
## 웨이브가 끝날 때 고르는 능력 카드. gains는 PlayerStats.bonus에 더하는 값이며, 같은 카드를 여러 번 골라 쌓을 수 있다.
## roll이 있는 카드는 고를 때 주사위를 굴려, 나온 눈만큼 무작위 스탯이 오른다.

const LIST: Array[Dictionary] = [
	{"id": "attack", "name": "날 세우기", "text": "공격력 +5%", "gains": {"attack": 0.05}},
	{"id": "hp", "name": "단단한 몸", "text": "최대 체력 +5%", "gains": {"hp": 0.05}},
	{"id": "speed", "name": "가벼운 발", "text": "이동속도 +5%", "gains": {"speed": 0.05}},
	{"id": "range", "name": "긴 궤적", "text": "공격 범위 +5%", "gains": {"range": 0.05}},
	{"id": "haste", "name": "빠른 손", "text": "공격 속도 +5%", "gains": {"haste": 0.05}},
	{"id": "pickup", "name": "끌어당김", "text": "경험치 획득 범위 +20%", "gains": {"pickup": 0.2}},
	{"id": "luck", "name": "행운", "text": "아이템\n드랍율 +0.5%", "gains": {"luck": 0.005}},
	{"id": "edge", "name": "무거운 주사위", "text": "피해 주사위의\n가장 작은 눈 +1", "gains": {"edge": 1.0}},
	{"id": "fate", "name": "운명 굴리기", "text": "주사위를 굴려\n나온 눈만큼\n무작위 스탯 상승", "roll": true},
	{"id": "spark", "name": "남은 불씨", "text": "처치한 적이\n10% 확률로 터져\n주변에 피해", "gains": {"spark": 0.1}},
	{"id": "warmth", "name": "불가의 온기", "text": "1.5초 서 있으면\n1초마다\n체력 1% 회복", "gains": {"warmth": 0.01}},
	{"id": "opening", "name": "타오르는 시작", "text": "웨이브 시작 후\n10초 동안\n가하는 피해 +15%", "gains": {"opening": 0.15}},
	{"id": "brink", "name": "배수진", "text": "체력 40% 이하일 때\n가하는 피해 +15%", "gains": {"brink": 0.15}},
	{"id": "pact", "name": "피의 계약", "text": "공격력 +12%\n최대 체력 -10%", "gains": {"attack": 0.12, "pact": 1.0}},
	{"id": "reap", "name": "거두는 손", "text": "적을 처치할 때마다\n체력 1 회복", "gains": {"reap": 1.0}},
	{"id": "rest", "name": "모닥불 곁", "text": "웨이브 종료\n회복량 +2%", "gains": {"rest": 0.02}},
]


## except에 적힌 카드는 빼고 뽑는다.
static func draw(count: int, except: Array = []) -> Array[Dictionary]:
	var pool := LIST.filter(func(card): return card.id not in except)
	pool.shuffle()
	return pool.slice(0, count)


static func find(id: String) -> Dictionary:
	for card in LIST:
		if card.id == id:
			return card
	return {}


## 운명 굴리기: 카드에 굴린 눈(face)과 오를 스탯(stat)을 적어 돌려준다.
static func roll(card: Dictionary) -> Dictionary:
	var rolled := card.duplicate()
	rolled.face = randi_range(Trials.other_low(6), 6)
	rolled.stat = PlayerStats.ORDER.pick_random()
	return rolled
