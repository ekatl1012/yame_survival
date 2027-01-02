class_name PlayerStats
extends RefCounted
## 한 판 동안의 레벨, 스탯, 카드 효과.

const MAX_STAT := 100 ## 투자할 수 있는 최대치. 시련의 보상으로 오른다.
const START_STAT := 10
const ORDER: Array[String] = ["vit", "str", "agi", "mag", "pro"]
const NAMES := {"vit": "체력", "str": "근력", "agi": "민첩", "mag": "마력", "pro": "숙련"}

var values := {"vit": START_STAT, "str": START_STAT, "agi": START_STAT, "mag": START_STAT, "pro": START_STAT}
var level := 1
var xp := 0
var points := 0
var bonus := {
	"attack": 0.0, "hp": 0.0, "mp": 0.0, "speed": 0.0, "range": 0.0, "haste": 0.0, "pickup": 0.0, "luck": 0.0,
	"edge": 0.0, "spark": 0.0, "warmth": 0.0, "opening": 0.0, "brink": 0.0, "pact": 0.0, "reap": 0.0, "rest": 0.0,
} ## 카드로 얻은 값
var fused := {} ## 장착한 아이템의 합성으로 얻은 값. 키는 bonus와 같다.
var granted := {} ## 스탯 -> 별과 별의 패시브로 영구히 오른 값. 투자한 스탯(values)과 달리 MAX_STAT을 넘는다.
var agi_tilt := 0.0 ## 늦잠 자는 카나리아로 달라지는 민첩의 비율
var agi_more := 0.0 ## 빨라지는 선율로 늘어나는 민첩의 비율
var boost := {} ## 스탯 -> 별의 효과로 잠시 더해진 값. 마찬가지로 MAX_STAT을 넘는다.
var enhanced := {} ## 스탯 -> 장착한 아이템의 강화로 오른 값. MAX_STAT과 상관없이 더한다.
var lifted := {} ## 스탯 -> 장착한 아이템의 등급 보너스로 오르는 비율
var crew := 0.0 ## 다인전의 팀 효과(Crews)로 오른 공격력의 비율. Coop이 채운다.
var gear_mp := 0.0 ## 장착한 아이템으로 늘어난 최대 MP의 비율
var gear_hp := 0.0 ## 장착한 아이템으로 늘어난 최대 체력의 비율
var gear_katana := false ## 시 협회의 일본도를 들었다. 민첩 주사위를 다르게 굴린다.
var tattoo := false ## 마티아스의 원한 문신: 근력과 체력이 4마다 1씩 더 오른다.
var even := 0.0 ## 압도적인 생존력: 평균보다 낮은 스탯은 평균까지, 나머지는 이만큼 높게 친다.
var emperor := 0 ## 제왕귀환: 스탯이 이만큼마다 1씩 더 오른다. 0이면 없다.
var gear_bag := 0 ## 장착한 아이템으로 늘어난 인벤토리 칸
var stature := 1.0 ## 소인화와 전인화: 모든 스탯에 곱한다. 최대 MP는 그대로다.
var diagonal := 0.0 ## 대각선 행마: 짝수 스탯은 이만큼 높게, 홀수 스탯은 낮게 계산한다.
var is_mine := false ## 플레이어 자신의 스탯. 시련의 주사위 보상은 아군에게는 붙지 않는다.
var sealed := false ## 흐트러진 동안 true. 근력, 민첩, 숙련에 붙은 효과가 사라진다.
var always_top := false ## 격분: 모든 피해 주사위가 최댓값으로 나온다.
var always_most := false ## 필중: Q, E, R 스킬의 피해 주사위가 최댓값으로 나온다. SPACE 공격에는 붙지 않는다.
var fated := 0.0 ## 다이스 신의 미움을 받는 자: 보스전에서 주사위가 최댓값의 이 비율 아래면 한 번 더 굴려 더한다.
var throws_twice := false ## 뒈질래: 피해 주사위를 두 번 굴려 높은 쪽을 쓴다.
var top_strength := false ## 태산 밀기: 근력으로 굴리는 피해 주사위가 최댓값으로 나온다.
var insists := false ## 안 되면 되게 하라!: 아주 낮게 나온 피해 주사위를 다시 굴리고 값을 더한다.
var regrets := false ## 보스 아냐스타샤의 후회의 편지: 피해 주사위의 가장 큰 눈이 가장 작은 눈이 된다.
var second_chance := false ## 바로잡을 기회: 다음에 낮게 나온 피해 주사위를 한 번 다시 굴린다.
var top_bonus := 0.0 ## 튀어나온 진심: 최댓값에 가까운 주사위의 추가 피해
var omen_bonus := 0.0 ## 문명 :: 장엄제: 기댓값보다 높게 나온 주사위의 추가 피해
var bluffs := false ## 허세: 처음 때리는 적에게 피해 주사위를 두 번 굴린다. Vector가 채운다.
var _lows := 0 ## 이어서 나온 최솟값의 수
var _highs := 0 ## 이어서 나온 최댓값의 수
var rerolls := 0 ## 아집: 이번 스킬에서 낮게 나온 주사위를 더 굴릴 수 있는 횟수
var worn := 0 ## 아집으로 이번 웨이브 동안 줄어든 최대 체력(%)
var cards := {} ## 카드 id -> 선택 횟수
var fates: Array = [] ## 운명 굴리기에서 나온 것들. [스탯, 눈]

var stole := 0.0 ## 영대: 숙련의 이 비율만큼 근력이 늘어난다. Riche가 채운다.
var shift := {} ## 스탯 -> 지식과 펜던트, 보스 리케의 빼앗기로 달라진 값. Riche가 채운다.

var _thrown := Vector2.ZERO ## 허세: 이번에 나온 피해 주사위의 합과, 두 번 굴려 높은 쪽만 썼을 때의 합


## 카드로 얻은 값에 장착한 아이템의 합성과 팀 효과를 더한 값
func perk(key: String) -> float:
	return bonus[key] + fused.get(key, 0.0) + (crew if key == "attack" else 0.0)


## 투자한 값과 별로 영구히 오른 값
func base(stat: String) -> int:
	return values[stat] + granted.get(stat, 0)


## 신화, 전설, 특이 아이템의 등급 보너스로 오른 값. 레벨, 별, 아이템으로 오른 것만 세고 잠시 오른 값은 세지 않는다.
func geared(stat: String) -> int:
	return int((base(stat) + enhanced.get(stat, 0)) * lifted.get(stat, 0.0) + 0.001)


## base()에 잠시 더해진 값과 강화로 오른 값을 더한 스탯.
## 체력과 마력은 최대 HP, MP가 출렁이지 않도록 흐트러져도 그대로 둔다.
func raw(stat: String) -> float:
	var value := _plain(stat)
	return value if even <= 0.0 or _is_sealed(stat) else _evened(value)


func _plain(stat: String) -> float:
	var value: float = base(stat) + (0.0 if _is_sealed(stat) else boost.get(stat, 0.0)) + enhanced.get(stat, 0) + geared(stat) + shift.get(stat, 0.0)
	if stat == "str" and stole > 0.0:
		value += floorf(_plain("pro") * stole)
	return value if _is_sealed(stat) else value + _inked(stat, value) + _crowned(stat)


## 흐트러져도 값이 출렁이지 않게, 평균은 봉인을 빼고 센다.
func _evened(value: float) -> float:
	var was_sealed := sealed
	sealed = false
	var sum := 0.0
	for stat in ORDER:
		sum += _plain(stat)
	sealed = was_sealed
	var mean := sum / ORDER.size()
	return roundf(mean if value < mean else value * (1.0 + even))


## 원한 문신으로 더 오르는 값. 이렇게 오른 값은 다시 세지 않는다.
func _inked(stat: String, value: float) -> float:
	return floorf(value / Balance.MAT_TATTOO) if tattoo and stat in ["str", "vit"] else 0.0


## 제왕귀환으로 더 오르는 값. 레벨, 별, 아이템으로 오른 것만 세고, 잠시 오른 값과 이렇게 오른 값은 세지 않는다.
func _crowned(stat: String) -> float:
	return floorf((base(stat) + enhanced.get(stat, 0) + geared(stat)) / float(emperor)) if emperor > 0 else 0.0


## 흐트러졌더라도 별, 효과, 강화를 모두 더한 스탯. 최종 프로필에 적는다.
func full() -> Dictionary:
	var list := {}
	for stat in ORDER:
		var value: float = base(stat) + boost.get(stat, 0.0) + enhanced.get(stat, 0) + geared(stat) + shift.get(stat, 0.0)
		if stat == "str" and stole > 0.0:
			value += floorf(_plain("pro") * stole)
		value += _inked(stat, value) + _crowned(stat)
		list[stat] = roundi(_evened(value) if even > 0.0 else value)
	return list


## 스탯과 카드로 정해진 능력을 한 줄씩 적은 글
func summary() -> Array[String]:
	var was_sealed := sealed
	sealed = false
	var lines: Array[String] = [
		"최대 HP %d, 최대 MP %d" % [roundi(max_hp()), roundi(max_mp())],
		"스킬 피해 +%d%%, 쿨타임 -%d%%" % [roundi((skill_mult() - 1.0) * 100.0), roundi((1.0 - skill_cooldown_mult()) * 100.0)],
		"이동속도 +%d%%, MP 회복 +%d%%" % [roundi((move_speed() / Balance.BASE_MOVE_SPEED - 1.0) * 100.0), roundi((mp_gain_mult() - 1.0) * 100.0)],
	]
	sealed = was_sealed
	if crew > 0.0:
		lines.append("팀 효과 공격력 +%d%%" % roundi(crew * 100.0))
	return lines


func add_boost(stat: String, amount: float) -> void:
	boost[stat] = boost.get(stat, 0.0) + amount


## 실제 계산에 쓰는 스탯. "mag+vit"처럼 이으면 더한 값이다.
func total(stat: String) -> float:
	if "+" in stat:
		var sum := 0.0
		for part in stat.split("+"):
			sum += total(part)
		return sum
	var value := raw(stat) * (1.0 + agi_more + agi_tilt if stat == "agi" else 1.0)
	if diagonal <= 0.0 or _is_sealed(stat):
		return value * stature
	return value * stature * (1.0 + diagonal if int(value) % 2 == 0 else 1.0 - diagonal)


func _is_sealed(stat: String) -> bool:
	return sealed and stat not in ["vit", "mag"]


## 1부터 스탯까지의 주사위(1d스탯)를 굴린다.
func roll(stat: String, mult := 1.0) -> int:
	return other_die(die(stat, mult))


## 피해가 아닌 주사위를 굴린다.
func other_die(sides: int) -> int:
	return randi_range(Trials.other_low(sides) if is_mine else 1, sides)


## 스탯 주사위의 가장 큰 눈. mult는 아이템으로 높게 계산하는 비율.
func die(stat: String, mult := 1.0) -> int:
	return maxi(int(total(stat) * mult), 1)


func max_hp() -> float:
	return total("vit") * 10.0 * (1.0 + perk("hp") + gear_hp) * pow(1.0 - Balance.PACT_COST, bonus.pact) * pow(1.0 - Balance.PACT_COST * Balance.FUSE_RATIO, fused.get("pact", 0.0)) * (1.0 - worn * 0.01)


func max_mp() -> float:
	return total("mag") / stature * 10.0 * (1.0 + perk("mp") + gear_mp)


## MP가 회복되는 모든 양에 곱한다.
func mp_gain_mult() -> float:
	return 1.0 + total("mag") * Balance.MAG_MP_GAIN


## 계산에 쓰는 스탯의 이름. best는 근력, 민첩, 체력 가운데 가장 높은 것.
func resolve(stat: String) -> String:
	if stat != "best":
		return stat
	var best := "str"
	for other in ["agi", "vit"]:
		if total(other) > total(best):
			best = other
	return best


## 피해 주사위 count개를 굴린 합. sides는 스탯에서 한 개의 눈이 되는 비율.
## 다시 굴리거나 최댓값이 나오는 패시브는 여기서만 적용된다.
## low는 주사위 하나의 가장 작은 눈.
func roll_damage(stat: String, count := 1, sides := 1.0, low := 1) -> int:
	stat = resolve(stat)
	if top_strength and stat == "str":
		return _full_throw(count, die(stat, sides))
	if gear_katana and stat == "agi":
		return throw_damage(count, _thin(die(stat, sides)), low) + Balance.REMI_KATANA.y * count
	return throw_damage(count, die(stat, sides), low)


## 시 협회의 일본도로 굴리는 민첩 주사위의 가장 큰 눈. 나온 눈에는 따로 더한다.
func _thin(sides: int) -> int:
	return maxi(sides + Balance.REMI_KATANA.x, 1)


## 피해 주사위 하나의 기댓값
func mean_damage(stat: String, sides := 1.0) -> float:
	var most := die(stat, sides)
	var added := 0
	if gear_katana and stat == "agi":
		most = _thin(most)
		added = Balance.REMI_KATANA.y
	most = top_face(most)
	return (low_face(most) + most) / 2.0 + added


## 다시 굴리는 패시브가 붙지 않는 피해 주사위 하나
func plain_damage(stat: String) -> int:
	return throw_plain(die(stat))


func throw_plain(sides: int) -> int:
	return _throw(1, top_face(sides))


func throw_damage(count: int, sides: int, low := 1) -> int:
	sides = top_face(sides)
	var top := count * sides
	var sum := top
	var added := 0.0
	if not always_top and not always_most:
		sum = _throw(count, sides, low)
		if throws_twice:
			sum = maxi(sum, _throw(count, sides, low))
		if second_chance and sum * 2 <= top:
			second_chance = false
			sum = _throw(count, sides, low)
		while rerolls > 0 and worn < Balance.WORN_MAX and sum * 2 <= top + count:
			rerolls -= 1
			worn += 1
			sum = maxi(sum, _throw(count, sides, low))
		if insists:
			for i in Balance.INSIST_TRIES:
				if sum >= top * Balance.INSIST_LINE:
					break
				sum = maxi(sum, _throw(count, sides, low))
				added += top * Balance.INSIST_ADD
	if fated > 0.0 and sum < top * fated:
		sum += _throw(count, sides, low)
	var mult := 1.0 + top_bonus if sum > top * 0.9 else 1.0
	if omen_bonus > 0.0 and sum >= (top + count) / 2.0 * Balance.OMEN_LINE:
		mult *= 1.0 + omen_bonus
	var thrown := roundi((sum + added) * mult)
	if bluffs:
		_thrown += Vector2(thrown, maxi(thrown, _throw(count, sides, low)))
	return thrown


## 허세: 방금 굴린 피해 주사위를 두 번 굴린 것으로 바꾸는 배수. 부르면 비운다.
func take_bluff() -> float:
	var ratio := _thrown.y / _thrown.x if _thrown.x > 0.0 else 1.0
	_thrown = Vector2.ZERO
	return ratio


## 모든 눈이 가장 크게 나온 것으로 친다.
func _full_throw(count: int, sides: int) -> int:
	var was := always_top
	always_top = true
	var sum := throw_damage(count, sides)
	always_top = was
	return sum


func _throw(count: int, sides: int, low := 1) -> int:
	var sum := 0
	low = clampi(low, low_face(sides), sides)
	for i in count:
		var face := randi_range(low, sides)
		sum += low if regrets and face == sides else face
	if is_mine and low < sides:
		_count_streak(sum == low * count, sum == sides * count)
	return sum


## 업적: 한 번에 굴린 주사위가 모두 최솟값이거나 모두 최댓값인 것이 이어지는지 센다.
func _count_streak(is_low: bool, is_high: bool) -> void:
	_lows = _lows + 1 if is_low else 0
	_highs = _highs + 1 if is_high else 0
	if _lows == Feats.STREAK:
		SaveData.do_deed("dice_low")
	if _highs == Feats.STREAK:
		SaveData.do_deed("dice_high")


## 피해 주사위의 가장 큰 눈. 업적의 보상으로 커진다.
func top_face(sides: int) -> int:
	return sides + (Feats.gift("high") if is_mine else 0)


## 피해 주사위의 가장 작은 눈. 무거운 주사위와 자격의 시련, 업적의 보상으로 커진다.
func low_face(sides: int) -> int:
	return Trials.low_face(int(perk("edge")) + (int(Trials.bonus("damage_low")) + Feats.gift("low") if is_mine else 0), sides)


## 투자할 수 있는 최대치
func cap(stat: String) -> int:
	return MAX_STAT + int(Trials.bonus(stat))


## SPACE 공격이 한 번 맞을 때의 피해를 굴린다. turn은 여러 번 베는 공격에서 몇 번째인지.
func roll_strike(strike: String, stat_mult := 1.0, turn := 0) -> float:
	var data: Dictionary = Techs.STRIKES[strike]
	var was_most := always_most
	always_most = false
	if data.has("parts"): # 서로 다른 스탯의 주사위를 함께 굴린다.
		var sum: float = data.parts.reduce(func(total, part): return total + roll_damage(part[0], 1, stat_mult) * part[1], 0.0)
		always_most = was_most
		return sum * strike_mult(strike)
	var dice := roll_damage(data.stat, data.get("count", 1), _part(data, "sides", 1.0, turn) * stat_mult, _edge(data, stat_mult))
	always_most = was_most
	if strike == "lance":
		dice = maxi(dice * 3 - randi_range(1, die(data.stat, stat_mult)), 1)
	return (dice + _flat(data, turn) + _part(data, "bonus", 0.0, turn)) * strike_mult(strike) * _part(data, "turns", 1.0, turn)


## 날이 늘 서 있는 공격(edge)은 주사위가 이보다 작게 나오지 않는다.
func _edge(data: Dictionary, stat_mult: float) -> int:
	return maxi(int(die(data.stat, stat_mult) * data.edge), 1) if data.has("edge") else 1


## 베기마다 값이 다르면 배열로 적혀 있다.
func _part(data: Dictionary, key: String, fallback: float, turn: int) -> float:
	var value: Variant = data.get(key, fallback)
	return value[mini(turn, value.size() - 1)] if value is Array else value


func _flat(data: Dictionary, turn: int) -> float:
	return total(data.stat) * _part(data, "flat", 0.0, turn) if data.has("flat") else 0.0


## roll_strike()로 나올 수 있는 [최소, 최대]
func strike_range(strike: String, stat_mult := 1.0) -> Array[float]:
	var data: Dictionary = Techs.STRIKES[strike]
	if data.has("parts"):
		var ends: Array[float] = [0.0, 0.0]
		for part: Array in data.parts:
			ends[0] += low_face(top_face(die(part[0], stat_mult))) * part[1] * strike_mult(strike)
			ends[1] += top_face(die(part[0], stat_mult)) * part[1] * strike_mult(strike)
		return ends
	var count: int = data.get("count", 1)
	var is_katana: bool = gear_katana and resolve(data.stat) == "agi"
	var sides := die(resolve(data.stat), _part(data, "sides", 1.0, 0) * stat_mult)
	sides = top_face(_thin(sides) if is_katana else sides)
	var added := Balance.REMI_KATANA.y * count if is_katana else 0
	var low := maxi(low_face(sides), _edge(data, stat_mult)) * count + added
	var top := sides * count + added
	if strike == "lance":
		low = maxi(low * 3 - die(data.stat, stat_mult), 1)
		top = top * 3 - 1
	var flat: float = _flat(data, 0) + _part(data, "bonus", 0.0, 0)
	return [(low + flat) * strike_mult(strike), (top + flat) * strike_mult(strike)]


## 주사위 눈에 곱하는 값
func strike_mult(strike: String) -> float:
	return Techs.STRIKES[strike].mult * (1.0 + perk("attack") if strike == Techs.BASIC else skill_mult())


## 모든 스킬 피해에 곱하는 값
func skill_mult() -> float:
	return (1.0 + perk("attack")) * skill_damage_mult()


func move_speed() -> float:
	return Balance.BASE_MOVE_SPEED * (1.0 + total("agi") * 0.01) * (1.0 + perk("speed") + (Trials.bonus("pace") / 100.0 if is_mine else 0.0))


## 보이는 반지름
func sight() -> float:
	return Balance.SIGHT_RADIUS * (1.0 + total("agi") * 0.005)


## 인벤토리 칸 수. 체력 스탯 1마다 1칸이고 아공간 코트로 늘어난다. 보스 리케에게 체력을 빼앗긴 만큼 줄어든다.
func bag_size() -> int:
	return maxi(base("vit") + mini(int(shift.get("vit", 0.0)), 0), 1) + gear_bag


## 스킬 피해량에 곱한다. 근력으로 늘고, 쿨타임을 한계까지 줄이고 남은 숙련도 더해진다.
func skill_damage_mult() -> float:
	return 1.0 + total("str") * Balance.STR_SKILL_POWER + spare_pro() * Balance.PRO_SKILL_POWER


## 스킬 쿨타임에 곱한다.
func skill_cooldown_mult() -> float:
	return 1.0 - minf(total("pro") * Balance.PRO_COOLDOWN, _cooldown_limit())


## 쿨타임을 한계까지 줄이고 남은 숙련
func spare_pro() -> float:
	return maxf(total("pro") - _cooldown_limit() / Balance.PRO_COOLDOWN, 0.0)


func _cooldown_limit() -> float:
	return Balance.PRO_COOLDOWN_MAX + (Trials.bonus("cooldown") / 100.0 if is_mine else 0.0)


func attack_interval(strike: String) -> float:
	var interval: float = Balance.STRIKE_COOLDOWN[strike] / (1.0 + perk("haste"))
	return interval if strike == Techs.BASIC else maxf(interval * skill_cooldown_mult(), Balance.COOLDOWN_MIN)


func attack_range() -> float:
	return Balance.ATTACK_RANGE * (1.0 + perk("range") + (Trials.bonus("reach") / 100.0 if is_mine else 0.0))


func pickup_range() -> float:
	return Balance.PICKUP_RANGE * (1.0 + perk("pickup"))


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
	var n := mini(amount, mini(points, cap(stat) - values[stat]))
	values[stat] += n
	points -= n
	return n


func raise_all(amount: int) -> void:
	for stat in ORDER:
		raise(stat, amount)


func raise(stat: String, amount: int) -> void:
	granted[stat] = granted.get(stat, 0) + amount


func can_invest() -> bool:
	return points > 0 and ORDER.any(func(stat): return values[stat] < cap(stat))


func add_card(card: Dictionary) -> void:
	for key: String in card.get("gains", {}):
		bonus[key] += card.gains[key]
	if card.has("face"):
		raise(card.stat, card.face)
		fates.append([card.stat, card.face])
	cards[card.id] = cards.get(card.id, 0) + 1
