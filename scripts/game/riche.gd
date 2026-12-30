class_name Riche
extends RefCounted
## 도시 유람기 2의 리케 옐바냐 테크로 쌓이는 상태들과, 보스 리케가 나에게서 빼앗은 것.
## 스킬과 연출은 RicheSkills가 맡는다. 빼앗기는 것은 저마다 자기 화면에서 셈하고, 결과만 보스에게 알린다.

signal noted(text: String)
signal robbed(item: String, amount: int) ## 보스에게 빼앗겼다. 아이템의 id(없으면 빈 문자열)와 스탯의 양
signal spilled(item: Dictionary) ## 가방의 칸이 줄어 아이템이 넘쳤다.
signal picked(at: Vector2) ## 보스가 바닥의 아이템을 주우려 한다.
signal hid ## 리케 옐바냐ㅡ퀴네에: 맞는 순간 숨는다.
signal burst(at: Vector2) ## 가짜를 건드려 터졌다.

const ID := "riche"
const FEAT_ITEMS := 5
const FEAT_STAT := 0.3
const LIGHT := Color("e8b23c")
const KEYS: Array[String] = ["skill_q", "skill_e", "skill_r"]
const LETTERS := {"skill_q": "Q", "skill_e": "E", "skill_r": "R"}
const RELICS: Array[String] = ["heaven_blade", "patience_sword", "kynee_eye", "dim_foresight", "dainsleif"] ## 유물: 가방에 있어도 먼저 빼앗긴다.
const TOUCH := 13.0 ## 바닥의 열쇠나 미끼에 닿는 거리

var knowledge := 0 ## 지식
var lost := 0.0 ## 이번 웨이브에 열쇠파 펜던트로 잃은 숙련
var stolen := {} ## 보스에게 빼앗긴 스탯 -> 양
var loot: Array = [] ## 보스에게 빼앗긴 아이템 {item, slot}
var locks := {} ## 자물쇠로 잠긴 칸 -> 남은 시간
var shuffle_left := 0.0 ## 칸 바꿔치기
var slots := {} ## 칸 -> 그 칸에서 나가는 스킬의 원래 칸
var traps: Array = [] ## 바닥에 놓인 것 {kind: key, fake, bait / at, left, slot, item}

var hide_wait := 0.0 ## 리케 옐바냐ㅡ퀴네에: 다시 숨을 수 있을 때까지

var _first := {} ## 싸움을 시작할 때의 스탯
var is_dark := false ## 야바위의 어둠 속. 바닥의 것이 보이지 않으니 그동안 멈춘다.
var _is_fresh := false ## 이번 스킬이 아직 아무도 맞히지 않았다.
var _p: Player


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	hide_wait = maxf(hide_wait - delta, 0.0)
	if shuffle_left > 0.0:
		shuffle_left -= delta
		if shuffle_left <= 0.0:
			slots.clear()
	for key: String in locks.keys():
		locks[key] -= delta
		if locks[key] <= 0.0:
			_unlock(key)
	for trap: Dictionary in [] if is_dark else traps.duplicate():
		trap.left -= delta
		if trap.kind == "bait" and not _p.dead: # 슬금슬금 다가온다.
			trap.at = trap.at.move_toward(_p.position, Balance.RIC_BOSS_CRAWL * delta)
		if trap.left <= 0.0:
			traps.erase(trap)
		elif not _p.dead and trap in traps and trap.at.distance_to(_p.position) <= TOUCH:
			traps.erase(trap)
			_touch(trap)
	_weigh()


func start_wave() -> void:
	_forget()
	_weigh()


func finish_wave() -> void:
	_forget()
	_weigh()


func _forget() -> void:
	knowledge = 0
	lost = 0.0
	stolen.clear()
	loot.clear()
	_first.clear()
	hide_wait = 0.0
	_let_go()


## 잠긴 칸과 뒤바뀐 칸, 바닥의 것을 거둔다.
func _let_go() -> void:
	locks.clear()
	slots.clear()
	shuffle_left = 0.0
	traps.clear()


# --- 별 ---

## 지식, 잃은 숙련, 빼앗긴 스탯, 영대를 스탯에 옮긴다.
func _weigh() -> void:
	var stats := _p.stats
	stats.stole = _p.passive("ric_stole") + _p.inventory.effect("ric_robe") if _p.passive("ric_stole") > 0.0 else 0.0
	var now := {}
	for stat: String in stolen:
		now[stat] = -float(stolen[stat])
	var pro := (knowledge if _p.passive("ric_learn") > 0.0 else 0) - lost
	if pro != 0.0:
		now.pro = now.get("pro", 0.0) + pro
	if now == stats.shift:
		return
	if now.get("vit", 0.0) != stats.shift.get("vit", 0.0) or now.get("mag", 0.0) != stats.shift.get("mag", 0.0):
		_p.change_stats(func(): stats.shift = now)
	else:
		stats.shift = now


## 공격이나 스킬을 한 번 쓸 때마다 부른다.
func ready() -> void:
	_is_fresh = true


## 리케 옐바냐ㅡ퀴네에: 이번 공격을 피했는지. 가끔은 피하면서 숨는다.
func dodges() -> bool:
	var chance := _p.passive("ric_kynee")
	if chance <= 0.0:
		return false
	if hide_wait <= 0.0 and randf() < Balance.RIC_KYNEE_CHANCE:
		hide_wait = Balance.RIC_KYNEE_REST
		noted.emit("퀴네에")
		hid.emit()
		return true
	if randf() >= chance:
		return false
	noted.emit("회피")
	return true


## 지식 집착: 리케의 스킬 한 번이 누구든 맞히면 지식을 얻는다.
func on_hit(owner: String) -> void:
	if _is_fresh and ID in owner.split("+") and _p.passive("ric_learn") > 0.0:
		_is_fresh = false
		knowledge = mini(knowledge + 1, Balance.RIC_LEARN_MAX)


## 지식을 모두 쓴다. 피해의 배수를 돌려준다.
func spend() -> float:
	var ratio := 1.0 + (knowledge * Balance.RIC_LEARN_POWER if _p.passive("ric_learn") > 0.0 else 0.0)
	knowledge = 0
	return ratio


## 열쇠파 펜던트: 숙련을 2d2 잃는다. 위력에 넣을, 줄이기 전의 값을 돌려준다.
func give_up_memory() -> int:
	var amount := randi_range(1, 2) + randi_range(1, 2)
	lost += amount * (1.0 - _p.inventory.effect("ric_key"))
	_weigh()
	return amount


## 유물 집착: 서로 다른 아이템 하나마다 스킬 피해가 늘어난다.
func skill_power() -> float:
	if _p.passive("ric_relic") <= 0.0:
		return 1.0
	var kinds := {}
	for item: Dictionary in _p.inventory.items + _p.inventory.equipment.values():
		kinds[item.get("id", item.name)] = true
	return 1.0 + minf(kinds.size() * 0.01, Balance.RIC_RELIC_MAX)


## 잃은 기억
func power() -> float:
	return minf(floorf(lost / Balance.RIC_LOST_STEP) * _p.passive("ric_lost"), Balance.RIC_LOST_MAX)


func cast_block(skill: String) -> String:
	if skill == "ric_pendant" and _p.stats.raw("pro") <= Balance.RIC_PENDANT_LEAST:
		return "숙련이 %d 이하라 쓸 수 없습니다" % int(Balance.RIC_PENDANT_LEAST)
	return ""


## 타짜: 얻을 아이템의 등급을 한 단계 올리거나, 특이 등급이면 하나를 더 준다.
func hustle(item: Dictionary, theme: String) -> Array[Dictionary]:
	var list: Array[Dictionary] = [item]
	if _p.passive("ric_hustler") <= 0.0 or randf() * 100.0 >= _p.stats.total("pro") / 10.0:
		return list
	var better := Items.better(theme, item.grade)
	if better.is_empty():
		list.append(Items.roll(theme))
	else:
		list[0] = better
	noted.emit("타짜")
	return list


## 유적 탐사: 내가 구조물을 부쉈다. 나온 아이템들을 돌려준다.
func dig() -> Array[Dictionary]:
	if randf() >= _p.passive("ric_ruins"):
		return []
	var theme: String = Items.THEMES.keys().pick_random()
	noted.emit("유적 탐사")
	return _p.cheonhye.twist(Items.roll(theme), theme)


# --- 보스 리케에게 당하는 것 ---

## 빼앗기: 맞았을 때 아이템과 스탯을 빼앗긴다.
func rob(is_trial: bool) -> void:
	var id := ""
	if randf() < (Balance.RIC_BOSS_ITEM if _relics().is_empty() else Balance.RIC_BOSS_RELIC):
		id = _snatch(is_trial)
	var amount := _drain(is_trial) if randf() < _pick(Balance.RIC_BOSS_STAT, is_trial) else 0
	if id != "" or amount > 0:
		robbed.emit(id, amount)


static func _pick(pair: Variant, is_trial: bool) -> Variant:
	return pair.y if is_trial else pair.x


## 유물을 먼저, 없으면 장착한 것, 그것도 없으면 가방의 것을 빼앗긴다.
func _snatch(is_trial: bool) -> String:
	if Party.is_on() and loot.size() >= _pick(Balance.RIC_BOSS_PARTY_ITEM_MAX, is_trial):
		return ""
	var worn: Array = _p.inventory.equipment.values()
	var bag: Array = _p.inventory.items
	var picks := _relics()
	if picks.is_empty():
		picks = worn if not worn.is_empty() else bag
	if picks.is_empty():
		return ""
	var item: Dictionary = picks.pick_random()
	loot.append({"item": item, "slot": _p.inventory.lose(item)})
	noted.emit("빼앗김: " + item.name)
	_count_losses()
	return item.get("id", "")


## 가지고 있는 유물들
func _relics() -> Array:
	return (_p.inventory.equipment.values() + _p.inventory.items).filter(func(item): return item.get("id", "") in RELICS)


## 싸움을 시작할 때의 값에 비례해 빼앗긴다.
func _drain(is_trial: bool) -> int:
	if _first.is_empty():
		for stat in PlayerStats.ORDER:
			_first[stat] = _p.stats.raw(stat)
	var stat: String = PlayerStats.ORDER.pick_random()
	var most := floori(_first[stat] * (Balance.RIC_BOSS_PARTY_STAT_MAX if Party.is_on() else _pick(Balance.RIC_BOSS_STAT_MAX, is_trial)))
	var amount: int = mini(maxi(roundi(_first[stat] * _pick(Balance.RIC_BOSS_STAT_SHARE, is_trial)), 1), most - stolen.get(stat, 0))
	if amount <= 0:
		return 0
	stolen[stat] = stolen.get(stat, 0) + amount
	_count_losses()
	_weigh()
	if stat == "vit":
		_spill()
	noted.emit("%s -%d" % [PlayerStats.NAMES[stat], amount])
	return amount


## 업적 "오히려 더한 지랄을 막았던 걸 지도?": 한 싸움에서 스탯 하나를 30%까지, 또는 아이템을 다섯 개 이상 빼앗겼다.
## 다인전의 한도가 30%를 내림한 값이라 여기서도 내려서 견준다.
func _count_losses() -> void:
	if loot.size() >= FEAT_ITEMS or stolen.keys().any(func(stat): return stolen[stat] >= maxi(floori(_first.get(stat, 1e9) * FEAT_STAT), 1)):
		SaveData.do_deed("robbed_riche")


## 가방의 칸이 줄어, 나중에 얻은 것부터 바닥에 쏟아진다. 잠근 것은 마지막까지 남는다.
func _spill() -> void:
	var bag := _p.inventory
	while bag.items.size() > bag.capacity():
		var loose := bag.items.filter(func(item): return not Items.is_locked(item))
		var item: Dictionary = (bag.items if loose.is_empty() else loose).back()
		bag.lose(item)
		spilled.emit(item)


## 다인전의 야바위: 모두 같은 자리에서 시작한다.
func gather(at: Vector2) -> void:
	_p.stop_at(at)


## 보스가 at에 떨어진 내 아이템을 주우려 한다.
func pick_up(at: Vector2) -> void:
	picked.emit(at)


## 바닥에서 주워 간 것도 빼앗긴 것과 같이 돌려받는다.
func keep(item: Dictionary) -> void:
	loot.append({"item": item, "slot": ""})
	noted.emit("빼앗김: " + item.name)
	_count_losses()


## 자물쇠: Q, E, R 가운데 하나가 잠기고 spots에 열쇠가 떨어진다. 하나만 진짜다.
func lock(spots: Array, is_trial: bool) -> void:
	var open := KEYS.filter(func(key): return not locks.has(key) and not _p.techs.skill_on(key).is_empty())
	if shuffle_left > 0.0 or locks.size() >= Balance.RIC_BOSS_LOCK_MAX or open.is_empty():
		return
	var key: String = open.pick_random()
	locks[key] = Balance.RIC_BOSS_LOCK
	var real := randi() % spots.size()
	for i in spots.size():
		traps.append({"kind": "key" if i == real else "fake", "slot": key, "at": spots[i], "left": Balance.RIC_BOSS_LOCK, "trial": is_trial})
	noted.emit("자물쇠: " + LETTERS[key])


## 도망치며 흘린 가짜 열쇠. 어느 칸의 것도 아니다.
func litter(at: Vector2, is_trial: bool) -> void:
	traps.append({"kind": "fake", "slot": "", "at": at, "left": Balance.RIC_BOSS_LITTER, "trial": is_trial})


func _unlock(key: String) -> void:
	locks.erase(key)
	traps = traps.filter(func(trap): return trap.get("slot", "") != key)


## 칸 바꿔치기: Q, E, R이 서로 뒤바뀐다. 잠긴 칸이 있으면 하지 않는다.
func shuffle() -> void:
	if not locks.is_empty():
		return
	var turn := randi_range(1, 2)
	for i in KEYS.size():
		slots[KEYS[i]] = KEYS[(i + turn) % KEYS.size()]
	shuffle_left = Balance.RIC_BOSS_SHUFFLE
	noted.emit("칸 바꿔치기")


## 그 칸에서 나가는 스킬의 원래 칸
func slot_of(key: String) -> String:
	return slots.get(key, key)


## 그 스킬이 지금 들어 있는 칸. slot_of를 거꾸로 찾는다.
func key_for(slot: String) -> String:
	var found: Variant = slots.find_key(slot)
	return found if found is String else slot


func drop_bait(at: Vector2, is_trial: bool) -> void:
	traps = traps.filter(func(trap): return trap.kind != "bait")
	var picks := Items.all().filter(func(item): return item.grade == 5)
	traps.append({"kind": "bait", "at": at, "left": Balance.RIC_BOSS_BAIT, "item": picks.pick_random().id, "trial": is_trial})


func _touch(trap: Dictionary) -> void:
	match trap.kind:
		"key":
			_unlock(trap.slot)
			noted.emit("열림: " + LETTERS[trap.slot])
		"fake":
			burst.emit(trap.at)
			_swap_keys(trap.slot)
			robbed.emit("", _drain(trap.trial))
		"bait":
			burst.emit(trap.at)
			noted.emit("미끼 아이템")
			var id := _snatch(trap.trial)
			if id != "":
				robbed.emit(id, 0)


## 가짜를 밟으면 남은 열쇠들의 자리가 뒤섞인다.
func _swap_keys(slot: String) -> void:
	var keys := traps.filter(func(trap): return slot != "" and trap.get("slot", "") == slot)
	var spots := keys.map(func(trap): return trap.at)
	spots.shuffle()
	for i in keys.size():
		keys[i].at = spots[i]


## 보스를 쓰러뜨렸다. 스탯은 모두, 아이템은 하나마다 30%(다인전 50%)로 돌아온다.
func win_back() -> void:
	stolen.clear()
	_first.clear()
	_let_go()
	for thing: Dictionary in loot:
		if randf() < (Balance.RIC_BOSS_PARTY_BACK if Party.is_on() else Balance.RIC_BOSS_BACK):
			_p.inventory.regain(thing.item, thing.slot)
			noted.emit("되찾음: " + thing.item.name)
	loot.clear()
	_weigh()
