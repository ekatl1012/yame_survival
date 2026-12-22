class_name Cards
## 베타용 임시 능력 카드. 카드 내용이 확정되면 LIST만 교체하면 된다.

const LIST: Array[Dictionary] = [
	{"id": "attack", "name": "날 세우기", "text": "공격력 +10%", "stat": "attack", "amount": 0.1},
	{"id": "hp", "name": "단단한 몸", "text": "최대 체력 +10%", "stat": "hp", "amount": 0.1},
	{"id": "speed", "name": "가벼운 발", "text": "이동속도 +10%", "stat": "speed", "amount": 0.1},
	{"id": "range", "name": "긴 궤적", "text": "공격 범위 +10%", "stat": "range", "amount": 0.1},
	{"id": "haste", "name": "빠른 손", "text": "공격 속도 +10%", "stat": "haste", "amount": 0.1},
	{"id": "pickup", "name": "끌어당김", "text": "경험치 획득 범위 +20%", "stat": "pickup", "amount": 0.2},
	{"id": "luck", "name": "행운", "text": "아이템\n드랍율 +1%", "stat": "luck", "amount": 0.01},
]


static func draw(count: int) -> Array[Dictionary]:
	var pool := LIST.duplicate()
	pool.shuffle()
	return pool.slice(0, count)


static func find(id: String) -> Dictionary:
	for card in LIST:
		if card.id == id:
			return card
	return {}
