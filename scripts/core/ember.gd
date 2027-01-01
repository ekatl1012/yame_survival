class_name Ember
## 불씨: 일반전의 후반에 쌓이는 어려운 규칙.
## 50웨이브부터 10웨이브마다 하나씩 저절로 붙고, 100웨이브부터는 웨이브를 마칠 때마다 보상 카드 대신 둘 중 하나를 고른다.

const FIRST := 50
const STEP := 10
const LAST_CARD := 100 ## 이 웨이브를 마친 뒤부터 보상 카드가 없고, 붙일 규칙을 고른다.
## 저절로 붙는 차례. FIRST 웨이브부터 STEP마다 하나씩
const ORDER: Array[String] = ["warn", "cards", "heal", "hp", "harm"]
## 고르는 규칙과, 저절로 붙은 것까지 더해 쌓일 수 있는 수. 0이면 끝이 없다.
const PICKS := {"warn": 4, "heal": 3, "hp": 0, "harm": 0, "slow": 4, "swing": 4, "dry": 0}
const OFFERS := 2
const TEXTS := {
	"warn": "적의 공격 예고가\n5% 짧아집니다",
	"cards": "보상 카드가\n2장만 나옵니다",
	"heal": "받는 모든 회복이\n5% 줄어듭니다",
	"hp": "적의 체력이\n5% 늘어납니다",
	"harm": "적의 피해가\n5% 늘어납니다",
	"slow": "내 이동속도가\n5% 줄어듭니다",
	"swing": "내 공격 속도가\n5% 줄어듭니다",
	"dry": "아이템 등장 확률이\n0.5%p 줄어듭니다",
}
## 규칙 하나의 세기는 보상 카드 한 장(Cards.LIST의 5%, 드랍율 0.5%)과 같다.
const WARN := 0.95
const HEAL := 0.95
const HP := 0.05
const HARM := 0.05
const SLOW := 0.95
const SWING := 0.95
const DRY := 0.005
const FEW_CARDS := 2
## 고르는 규칙과 따로, LAST_CARD를 넘긴 웨이브마다 저절로 깊어지는 것
const DEEP_HEAL := 0.99 ## 받는 회복에 웨이브마다 곱하는 값
const DEEP_BITE := 1.01 ## 몹의 공격 한 번이 깎는 체력의 한도에 웨이브마다 곱하는 값
const DEEP_SURE := 0.005 ## 몹의 공격이 저절로 피하거나 막는 효과를 뚫을 확률. 웨이브마다 이만큼 는다.
const DEEP_SURE_MOST := 0.75
const CARDS := 3

static var wave := 0 ## 지금 판의 웨이브. Game이 옮겨 적는다.
static var picks := {} ## 고른 규칙 -> 고른 횟수


static func forget() -> void:
	wave = 0
	picks = {}


## 규칙이 쌓이는 놀이인지: 혼자 하는 일반전과 협력전의 일반전
static func is_here() -> bool:
	return Waves.trial == "" and Waves.play == "" and not Party.is_rival()


## 저절로 붙은 규칙의 수
static func level() -> int:
	return clampi(floori((wave - FIRST) / float(STEP)) + 1, 0, ORDER.size()) if is_here() else 0


## 그 규칙이 쌓인 수
static func count(id: String) -> int:
	return (int(picks.get(id, 0)) + int(ORDER.find(id) in range(level()))) if is_here() else 0


## 쌓인 규칙 -> 쌓인 수
static func counts() -> Dictionary:
	var list := {}
	for id: String in TEXTS:
		if count(id) > 0:
			list[id] = count(id)
	return list


## 이 웨이브를 마치면 보상 카드 대신 규칙을 고르는지
static func has_no_cards(after: int) -> bool:
	return is_here() and after >= LAST_CARD


## 서로 다른 규칙 둘. 끝까지 쌓인 것은 나오지 않고, 아이템이 거의 나오지 않는 사람이 있으면(is_dry) 등장 확률을 줄이는 것도 빠진다. last는 방금 나온 것이라 똑같은 짝은 피한다.
static func draw(is_dry: bool, last: Array = []) -> Array:
	var left := PICKS.keys().filter(func(id): return (PICKS[id] == 0 or count(id) < PICKS[id]) and not (id == "dry" and is_dry))
	var two := []
	while two.is_empty() or left.size() > OFFERS and two.all(func(id): return id in last):
		left.shuffle()
		two = left.slice(0, OFFERS)
	return two


static func add(id: String) -> void:
	picks[id] = int(picks.get(id, 0)) + 1


## 쌓인 만큼을 모두 셈한 글
static func now_text(id: String) -> String:
	match id:
		"warn": return "적의 공격 예고 -%d%%" % roundi((1.0 - warn()) * 100.0)
		"cards": return "보상 카드 %d장" % FEW_CARDS if wave < LAST_CARD else "보상 카드 없음"
		"heal": return "받는 회복 -%s%%" % String.num((1.0 - heal()) * 100.0, 1).trim_suffix(".0")
		"hp": return "적의 체력 +%d%%" % roundi((hp() - 1.0) * 100.0)
		"harm": return "적의 피해 +%d%%" % roundi((harm() - 1.0) * 100.0)
		"swing": return "공격 속도 -%d%%" % roundi((1.0 - swing()) * 100.0)
		"dry": return "아이템 등장 확률 -%s%%p" % String.num(dry() * 100.0, 1).trim_suffix(".0")
	return "이동속도 -%d%%" % roundi((1.0 - pace()) * 100.0)


static func warn() -> float:
	return pow(WARN, count("warn"))


static func cards() -> int:
	return FEW_CARDS if count("cards") > 0 else CARDS


static func heal() -> float:
	return pow(HEAL, count("heal")) * pow(DEEP_HEAL, depth())


## 규칙을 고르기 시작한 뒤로 지난 웨이브의 수
static func depth() -> int:
	return maxi(wave - LAST_CARD, 0) if is_here() else 0


static func bite() -> float:
	return pow(DEEP_BITE, depth())


static func sure() -> float:
	return minf(DEEP_SURE * depth(), DEEP_SURE_MOST)


static func hp() -> float:
	return 1.0 + HP * count("hp")


static func harm() -> float:
	return 1.0 + HARM * count("harm")


static func pace() -> float:
	return pow(SLOW, count("slow"))


static func swing() -> float:
	return pow(SWING, count("swing"))


## 아이템 등장 확률에서 빼는 값
static func dry() -> float:
	return DRY * count("dry")


## 몹 하나를 강하게 한다. 보스는 Balance.boss_stats가 곱한다.
static func toughen(enemy: Enemy) -> void:
	enemy.max_hp *= hp()
	enemy.hp *= hp()
	enemy.damage *= harm()
