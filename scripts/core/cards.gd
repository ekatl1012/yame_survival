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


## 합성으로 붙어도 줄지 않는 카드
const FUSE_WHOLE: Array[String] = ["edge", "warmth"]
## 합성으로 붙은 효과의 글. %s에는 붙은 횟수만큼 더한 값이 들어간다.
const FUSE_TEXTS := {
	"attack": "공격력 +%s%%", "hp": "최대 체력 +%s%%", "speed": "이동속도 +%s%%", "range": "공격 범위 +%s%%", "haste": "공격 속도 +%s%%",
	"pickup": "경험치 획득 범위 +%s%%", "luck": "아이템 드랍율 +%s%%", "edge": "피해 주사위의 가장 작은 눈 +%s",
	"spark": "처치한 적이 %s%% 확률로 터져 주변에 피해", "warmth": "1.5초 서 있으면 1초마다 체력 %s%% 회복",
	"opening": "웨이브 시작 후 10초 동안 가하는 피해 +%s%%", "brink": "체력 40%% 이하일 때 가하는 피해 +%s%%",
	"reap": "적을 처치할 때마다 체력 %s 회복", "rest": "웨이브 종료 회복량 +%s%%",
}
const FUSE_COUNTED: Array[String] = ["edge", "reap"] ## 비율이 아니라 수로 적는 효과


## except에 적힌 카드는 빼고 뽑는다.
static func draw(count: int, except: Array = []) -> Array[Dictionary]:
	var pool := LIST.filter(func(card): return card.id not in except)
	pool.shuffle()
	return pool.slice(0, count)


## 화면에 보이고 고르는 카드. 모닥불 지키기에서는 체력과 회복 카드가 나 대신 모닥불에 듣는다. wave는 방금 끝낸 웨이브
static func shown(id: String, is_camp: bool, wave := 0) -> Dictionary:
	var card := find(id)
	if not is_camp or id not in ["hp", "rest"]:
		return card
	card = card.duplicate()
	card.erase("gains")
	card.text = "웨이브 종료 시\n모닥불 회복량 +2%" if id == "rest" else "모닥불\n최대 체력 +%s" % (str(wave * Balance.CAMP_CARD_HP) if wave > 0 else "(웨이브 수)x%d" % Balance.CAMP_CARD_HP)
	return card


static func find(id: String) -> Dictionary:
	for card in LIST:
		if card.id == id:
			return card
	return {}


## 합성으로 count번 붙은 카드가 주는 값. pact는 붙은 횟수 그대로이고, 비율은 PlayerStats가 줄인다.
static func fuse_gains(id: String, count: int) -> Dictionary:
	var gains: Dictionary = find(id).get("gains", {}).duplicate()
	for key: String in gains:
		gains[key] *= count * (1.0 if id in FUSE_WHOLE or key == "pact" else Balance.FUSE_RATIO)
	return gains


## 합성으로 count번 붙은 카드의 효과를 적은 글. 운명 굴리기는 나온 눈이 따로 있어 여기서 적지 않는다.
static func fuse_text(id: String, count: int) -> String:
	var gains := fuse_gains(id, count)
	if id == "pact":
		var lost := 1.0 - pow(1.0 - Balance.PACT_COST * Balance.FUSE_RATIO, count)
		return "공격력 +%s%%, 최대 체력 -%s%%" % [_short(gains.attack * 100.0), _short(lost * 100.0)]
	return FUSE_TEXTS[id] % _short(gains[id] * (1.0 if id in FUSE_COUNTED else 100.0))


## 웨이브 보상으로 count번 고른 카드의 효과를 모두 더해 적은 글. 운명 굴리기는 나온 눈이 따로 있어 여기서 적지 않는다.
static func total_text(id: String, count: int) -> String:
	var gains: Dictionary = find(id).gains
	if id == "pact":
		return "공격력 +%s%%, 최대 체력 -%s%%" % [_short(gains.attack * count * 100.0), _short((1.0 - pow(1.0 - Balance.PACT_COST, count)) * 100.0)]
	var value: float = gains[id] * count * (1.0 if id in FUSE_COUNTED else 100.0)
	return FUSE_TEXTS[id] % _short(minf(value, 100.0) if id == "spark" else value)


## 소수는 한 자리까지, 0이면 떼고 적는다.
static func _short(value: float) -> String:
	return ("%.1f" % value).trim_suffix(".0")


## 운명 굴리기: 카드에 굴린 눈(face)과 오를 스탯(stat)을 적어 돌려준다.
static func roll(card: Dictionary) -> Dictionary:
	var rolled := card.duplicate()
	rolled.face = randi_range(Trials.other_low(6), 6)
	rolled.stat = PlayerStats.ORDER.pick_random()
	return rolled
