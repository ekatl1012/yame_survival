class_name PlayerStats
extends RefCounted
## 한 판 동안의 레벨, 스탯, 카드 효과.

const MAX_STAT := 100
const START_STAT := 10
const ORDER: Array[String] = ["vit", "str", "agi", "mag", "pro"]
const NAMES := {"vit": "체력", "str": "근력", "agi": "민첩", "mag": "마력", "pro": "숙련"}

var values := {"vit": START_STAT, "str": START_STAT, "agi": START_STAT, "mag": START_STAT, "pro": START_STAT}
var level := 1
var xp := 0
var points := 0
var bonus := {"attack": 0.0, "hp": 0.0, "speed": 0.0, "range": 0.0, "haste": 0.0, "pickup": 0.0}
var cards := {} ## 카드 id -> 선택 횟수


func max_hp() -> float:
	return values.vit * 10.0 * (1.0 + bonus.hp)


func max_mp() -> float:
	return values.mag * 10.0


func attack() -> float:
	return values.str * (1.0 + bonus.attack)


func move_speed() -> float:
	return Balance.BASE_MOVE_SPEED * (1.0 + values.agi * 0.01) * (1.0 + bonus.speed)


## 보이는 반지름
func sight() -> float:
	return Balance.SIGHT_RADIUS * (1.0 + values.agi * 0.005)


## 스킬이 추가되면 스킬 피해량에 곱한다.
func skill_damage_mult() -> float:
	return 1.0 + values.pro * 0.5 / 100.0


## 스킬이 추가되면 스킬 쿨타임에 곱한다.
func skill_cooldown_mult() -> float:
	return 1.0 - values.pro * 0.5 / 100.0


func attack_interval() -> float:
	return Balance.ATTACK_INTERVAL / (1.0 + bonus.haste)


func attack_range() -> float:
	return Balance.ATTACK_RANGE * (1.0 + bonus.range)


func pickup_range() -> float:
	return Balance.PICKUP_RANGE * (1.0 + bonus.pickup)


## 경험치를 더하고 오른 레벨 수를 돌려준다.
func add_xp(amount: int) -> int:
	xp += amount
	var gained := 0
	while xp >= Balance.xp_to_next(level):
		xp -= Balance.xp_to_next(level)
		level += 1
		gained += 1
		points += Balance.POINTS_PER_LEVEL
	return gained


## 실제로 투자된 포인트 수를 돌려준다.
func invest(stat: String, amount: int) -> int:
	var n := mini(amount, mini(points, MAX_STAT - values[stat]))
	values[stat] += n
	points -= n
	return n


func can_invest() -> bool:
	return points > 0 and values.values().any(func(v): return v < MAX_STAT)


func add_card(card: Dictionary) -> void:
	bonus[card.stat] += card.amount
	cards[card.id] = cards.get(card.id, 0) + 1
