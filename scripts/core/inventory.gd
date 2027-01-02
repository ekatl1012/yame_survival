class_name Inventory
extends RefCounted
## 이번 판에서 얻은 아이템, 장착한 아이템, 운명점, 강화 주사위.

signal changed
signal max_hp_scaled(ratio: float) ## 장비가 바뀌어 최대 체력이 ratio배가 됐다.

const TWINS := {"judge_sword": "slayer_sword", "slayer_sword": "judge_sword"}

const AUTO_MOST := 3 ## 줍자마자 추출하게 고를 수 있는 가장 높은 등급(신화)
const SORTS: Array[String] = ["등급순", "부위순", "인물순"]

var items: Array[Dictionary] = []
var sorted_by := "" ## 마지막으로 정렬한 순서(SORTS). 정렬한 적이 없으면 빈 문자열
var equipment := {} ## 칸 -> 장착한 아이템
var hidden: Array[String] = [] ## 외형 보기를 끈 칸
var fate_points := 0:
	set(value):
		if not is_fateless:
			fate_points = value
var is_fateless := false ## RP 모드: 이 판에서는 운명점을 어디서도 얻지 않는다.
var dice: Array[int] = [0, 0, 0, 0, 0, 0] ## 등급마다 가진 강화 주사위의 수

var is_elf := false ## 엘프로 취급되는지. 엘프 장비의 추가 효과를 받는다.

var wave := 0 ## 지금 웨이브. 특이 아이템의 등급 보너스가 이것을 따라 커진다.
var block := 0 ## 지금 웨이브가 든 10웨이브 묶음
var tuned_block := -1 ## 음색의 기억을 마지막으로 쓴 묶음
var is_stilled := false ## 보스 팀제의 현상 유지: 아이템의 효과가 멈춘 동안
var _stats: PlayerStats


func _init(stats: PlayerStats) -> void:
	_stats = stats


## 장착한 아이템들의 효과를 더한 값. owner는 효과를 받는 스킬의 갈래로, 아이템의 주인과 같으면 더 센 값을 쓴다. "a+b"는 두 사람의 스킬이다.
func effect(name: String, owner := "") -> float:
	if is_stilled:
		return 0.0
	var total := 0.0
	for item: Dictionary in equipment.values():
		if item.get("effects", {}).has(name):
			total += item.effects[name][1 if item.owner in owner.split("+") else 0]
		if is_elf:
			total += item.get("elf", {}).get(name, 0.0)
	return total + _twin(name, owner)


## 심판자의 검과 도살자의 검: 하나를 장착하고 다른 하나를 가방에 넣어 두면, 가방의 검이 스킬 공격력 효과를 절반 보탠다.
func _twin(name: String, owner: String) -> float:
	var partner: String = TWINS.get(equipment.get("weapon", {}).get("id", ""), "")
	if partner == "" or name not in ["key_power", "space_power"]:
		return 0.0
	for item in items:
		if item.get("id", "") == partner:
			return item.effects.get(name, [0.0, 0.0])[1 if item.owner in owner.split("+") else 0] * Balance.TWIN_SWORD
	return 0.0


## 시에나이드의 별을 열면 엘프가 된다.
func set_elf(on: bool) -> void:
	if on == is_elf:
		return
	is_elf = on
	_apply_enhance()
	changed.emit()


## 웨이브가 바뀌거나 저장한 판을 되살렸을 때 등급 보너스를 다시 셈한다.
func set_wave(number: int) -> void:
	wave = number
	_apply_enhance()


## 하나 뿐인 성냥개비를 태운다. 같은 물건이 성냥갑으로 바뀌고 강화는 남는다.
func burn_match() -> void:
	for item: Dictionary in equipment.values():
		if item.get("effects", {}).has("match"):
			item.merge(Items.MATCHBOX, true)
	changed.emit()


## 아이템을 장착한 동안 늘어나는 칸
func _room(item: Dictionary) -> int:
	return int(item.get("effects", {}).get("bag", [0])[0])


func capacity() -> int:
	return _stats.bag_size() + (Balance.DEV_ROOM if SaveData.is_dev or Practice.is_on() else 0)


## 줍자마자 추출할 아이템인지. 이미 강화하거나 합성한 것은 남의 손을 거친 것이라 그대로 줍는다.
func auto_takes(item: Dictionary) -> bool:
	return item.grade <= mini(SaveData.auto_extract, AUTO_MOST) and not is_fateless and not Items.is_worked(item)


func is_full() -> bool:
	return items.size() >= capacity()


func add(item: Dictionary) -> void:
	item.erase("locked") # 남이 던진 물건의 잠금은 따라오지 않는다.
	items.append(item)
	changed.emit()


## 인벤토리의 아이템을 맞는 칸에 장착한다. 이미 장착한 것이 있으면 자리를 맞바꾼다.
func equip(item: Dictionary) -> void:
	var index := _find(item)
	if index < 0:
		return
	if equipment.has(item.slot):
		if items.size() > capacity() - _room(equipment[item.slot]) + _room(item):
			return # 아공간 코트를 벗으면 가진 것이 다 들어가지 않는다.
		items[index] = equipment[item.slot]
	else:
		items.remove_at(index)
	equipment[item.slot] = item
	_apply_enhance()
	changed.emit()


## 장착을 풀어 인벤토리로 옮긴다. 자리가 없으면 그대로 두고 false.
func unequip(slot: String) -> bool:
	if not equipment.has(slot) or items.size() >= capacity() - _room(equipment[slot]):
		return false
	items.append(equipment[slot])
	equipment.erase(slot)
	_apply_enhance()
	changed.emit()
	return true


## 가방에서 빼서 남에게 준다. 가방에 없거나(장착 중이거나) 잠갔으면 false.
func give_away(item: Dictionary) -> bool:
	var index := _find(item)
	if index < 0 or Items.is_locked(item):
		return false
	items.remove_at(index)
	changed.emit()
	return true


## 보스에게 빼앗긴다. 장착하고 있던 칸을 돌려주고, 가방에 있었으면 빈 문자열
func lose(item: Dictionary) -> String:
	for slot: String in equipment:
		if is_same(equipment[slot], item):
			equipment.erase(slot)
			_apply_enhance()
			changed.emit()
			return slot
	var index := _find(item)
	if index >= 0:
		items.remove_at(index)
		changed.emit()
	return ""


## 빼앗겼던 것이 돌아온다. 끼고 있던 칸이 비어 있으면 그 칸으로, 아니면 가방으로
func regain(item: Dictionary, slot: String) -> void:
	if slot != "" and not equipment.has(slot):
		equipment[slot] = item
		_apply_enhance()
	else:
		items.append(item)
	changed.emit()


## 잠그거나 푼다. 푼 아이템에는 표시를 남기지 않는다.
func toggle_lock(item: Dictionary) -> void:
	if Items.is_locked(item):
		item.erase("locked")
	else:
		item.locked = true


## 부를 때마다 다음 순서로 가방을 정렬한다. 같은 것끼리는 등급이 높은 것부터 놓는다.
func sort_items() -> void:
	sorted_by = SORTS[(SORTS.find(sorted_by) + 1) % SORTS.size()]
	var ranks: Array = []
	for i in items.size():
		var item := items[i]
		var grade: int = -item.grade
		var slot := Items.SLOTS.find(item.slot)
		var owner := Crests.rank(item.get("owner", ""))
		var first: Array = {"등급순": [grade, slot, owner], "부위순": [slot, grade, owner], "인물순": [owner, grade, slot]}[sorted_by]
		ranks.append([first + [item.name, -Items.enhance_count(item), i], item])
	ranks.sort_custom(func(a, b): return a[0] < b[0])
	items.assign(ranks.map(func(rank): return rank[1]))


func set_shown(slot: String, shown: bool) -> void:
	hidden.erase(slot)
	if not shown:
		hidden.append(slot)
	changed.emit()


## 고른 아이템을 갈아 주사위로 굴리고 [{item, points}]를 돌려준다.
## 포인트는 주사위가 멈춘 뒤에 부르는 쪽에서 fate_points에 더한다.
func extract(picked: Array[Dictionary]) -> Array[Dictionary]:
	var rolls: Array[Dictionary] = []
	var tuned := _tune(picked)
	for item in picked:
		var index := _find(item)
		if index >= 0 and not Items.is_locked(item):
			items.remove_at(index)
			rolls.append({"item": item, "points": Items.point_range(item)[1] if is_same(item, tuned) else Items.roll_points(item)})
	changed.emit()
	return rolls


## 음색의 기억: 10웨이브에 한 번, 고른 것 가운데 등급이 가장 높은 하나의 주사위가 가장 높은 눈으로 나온다.
func _tune(picked: Array[Dictionary]) -> Dictionary:
	var ready := picked.filter(func(item): return _find(item) >= 0 and not Items.is_locked(item))
	if ready.is_empty() or effect("ana_tune") <= 0.0 or tuned_block == block:
		return {}
	tuned_block = block
	return ready.reduce(func(a, b): return a if a.grade >= b.grade else b)


## 고른 아이템을 갈아 하나마다 같은 등급의 강화 주사위를 만든다. 갈린 것을 [{item}]으로 돌려준다.
func make_dice(picked: Array[Dictionary]) -> Array[Dictionary]:
	var made: Array[Dictionary] = []
	for item in picked:
		var index := _find(item)
		if index >= 0 and not Items.is_locked(item):
			items.remove_at(index)
			dice[item.grade] += 1
			made.append({"item": item})
	changed.emit()
	return made


## 강화 주사위를 굴려 아이템의 칸에 끼운다. 이미 찬 칸이면 전의 강화는 사라진다.
func enhance(item: Dictionary, socket: int, grade: int) -> Dictionary:
	if not _forge_free(item):
		dice[grade] -= 1
	var gain := {"grade": grade, "stat": PlayerStats.ORDER.pick_random(), "value": Items.roll_enhance(grade)}
	var sockets := Items.sockets(item)
	sockets[socket] = gain
	item.sockets = sockets
	item.enhances = Items.enhance_count(item) + 1
	_apply_enhance()
	changed.emit()
	return gain


## 니엔의 1회용 단조 기계: 장착해 두면 강화 한 번이 주사위를 쓰지 않고, 쓰면 사라진다.
func _forge_free(item: Dictionary) -> bool:
	if effect("ana_forge") <= 0.0:
		return false
	for slot: String in equipment.keys():
		if equipment[slot].get("effects", {}).has("ana_forge") and not is_same(equipment[slot], item):
			equipment.erase(slot)
			return true
	return false


## item보다 등급이 낮은 아이템들을 바쳐 웨이브 카드 하나를 무작위로 붙인다. 붙은 카드를 돌려주고, 바칠 수 없으면 빈 사전.
func fuse(item: Dictionary, offers: Array[Dictionary]) -> Dictionary:
	if offers.is_empty():
		return {}
	var grade: int = offers[0].grade
	if grade >= item.grade or offers.size() != Items.fuse_cost(item, grade):
		return {}
	if offers.any(func(offer): return offer.grade != grade or Items.is_locked(offer) or _find(offer) < 0):
		return {}
	for offer in offers:
		items.remove_at(_find(offer))
	var card: Dictionary = Cards.LIST.pick_random()
	if card.has("roll"):
		card = Cards.roll(card)
		_count_up(item, "faces", card.stat, card.face)
	_count_up(item, "fused", card.id)
	_count_up(item, "offered", grade)
	_apply_enhance()
	changed.emit()
	return card


## 아이템에 적어 둔 사전의 값을 올린다.
static func _count_up(item: Dictionary, field: String, key: Variant, amount := 1) -> void:
	var counts: Dictionary = item.get(field, {}).duplicate()
	counts[key] = counts.get(key, 0) + amount
	item[field] = counts


## 장착한 아이템이 올리는 스탯과 강화를 스탯에 더한다.
func _apply_enhance() -> void:
	var before := _stats.max_hp()
	_stats.enhanced.clear()
	_stats.fused.clear()
	_stats.lifted.clear()
	var faces := {}
	_stats.gear_mp = effect("max_mp")
	_stats.gear_hp = effect("max_hp")
	_stats.gear_bag = int(effect("bag"))
	_stats.gear_katana = effect("remi_katana") > 0.0
	for item: Dictionary in equipment.values():
		var raises: Dictionary = item.get("raises", {})
		for stat: String in raises:
			_stats.enhanced[stat] = _stats.enhanced.get(stat, 0) + raises[stat]
		var flat := Items.lift_flat(item)
		for stat: String in flat:
			_stats.enhanced[stat] = _stats.enhanced.get(stat, 0) + flat[stat]
		var ratios := Items.lift_ratio(item, wave)
		for stat: String in ratios:
			_stats.lifted[stat] = _stats.lifted.get(stat, 0.0) + ratios[stat]
		var gains := Items.enhanced(item)
		for stat: String in gains:
			_stats.enhanced[stat] = _stats.enhanced.get(stat, 0) + gains[stat]
		var fused: Dictionary = item.get("fused", {})
		for id: String in fused:
			var perks := Cards.fuse_gains(id, fused[id])
			for key: String in perks:
				_stats.fused[key] = _stats.fused.get(key, 0.0) + perks[key]
		var rolled: Dictionary = item.get("faces", {})
		for stat: String in rolled:
			faces[stat] = faces.get(stat, 0) + rolled[stat]
	for stat: String in faces: # 장착한 것을 모두 더해 1이 찰 때마다 1씩 오른다.
		var whole := int(faces[stat] * Balance.FUSE_RATIO + 0.001)
		if whole > 0:
			_stats.enhanced[stat] = _stats.enhanced.get(stat, 0) + whole
	if before > 0.0 and not is_equal_approx(before, _stats.max_hp()):
		max_hp_scaled.emit(_stats.max_hp() / before)


## 내용이 같은 다른 아이템과 헷갈리지 않도록 같은 물건인지로 찾는다.
func _find(item: Dictionary) -> int:
	for i in items.size():
		if is_same(items[i], item):
			return i
	return -1
