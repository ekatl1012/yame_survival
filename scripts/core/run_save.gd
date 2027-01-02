class_name RunSave
## 하던 판을 파일로 남기고 되살린다. 보통 플레이는 칸마다 한 판씩, 시련과 연속 보스전 같은 놀이는 한 판씩 보관한다.
## 몹은 종류, 자리, 체력만 남기고, 보스전은 그 웨이브가 시작되던 때로 돌아간다.

const VERSION := 1
const SLOTS := 2 ## 처음부터 있는 보통 플레이의 저장 칸 수
const SLOTS_MOST := 10 ## YAME DICE로 늘릴 수 있는 끝
const SLOT_PRICE := 1 ## 저장 칸 하나를 늘리는 데 드는 YAME DICE
const NAME_LENGTH := 12
const DEV_PATHS := {false: "user://dev_run.save", true: "user://dev_run_trial.save"}
const PATHS := {false: "user://run.save", true: "user://run_trial.save"}
## 되살리지 않는 값: 다른 곳에서 채우거나 보스전에만 쓰는 것
const SKIPPED: Array[String] = ["allies", "facing_queen", "slowed", "shaded", "is_entranced", "stage", "whisper", "is_aided", "look"]

static var slot := 1 ## 지금 하는(또는 곧 시작할) 보통 플레이가 저장되는 칸. 1부터
static var is_resuming := false ## 다음에 열리는 판을 저장한 판으로 시작한다.


## 첫 칸은 칸이 없던 때의 파일을 그대로 쓴다.
static func _path(is_trial := Waves.trial != "", at := slot) -> String:
	if not is_trial and Modes.NAMES.has(Waves.play): # 놀이마다 한 판씩
		return "user://%srun_%s.save" % ["dev_" if SaveData.is_dev else "", Waves.play]
	var path: String = (DEV_PATHS if SaveData.is_dev else PATHS)[is_trial]
	return path if is_trial or at == 1 else "%s_%d.save" % [path.trim_suffix(".save"), at]


static func exists(is_trial: bool) -> bool:
	return not peek(is_trial).is_empty()


## 저장한 판. 없거나 읽을 수 없으면 빈 사전. at은 보통 플레이의 칸
static func peek(is_trial: bool, at := slot) -> Dictionary:
	var data := read_at(_path(is_trial, at))
	return data if data.get("version") == VERSION and Waves.THEMES.has(data.get("theme")) else {}


## 파일에 적힌 사전. 없거나 읽을 수 없으면 빈 사전
static func read_at(path: String) -> Dictionary:
	var file := FileAccess.open(SafeFile.find(path), FileAccess.READ)
	if file == null or file.get_length() < 4:
		return {}
	var data: Variant = file.get_var()
	return data if data is Dictionary else {}


static func slot_name(at: int, data: Dictionary) -> String:
	var name: String = data.get("name", "")
	return "SAVE %d" % at if name.is_empty() else name


## 저장한 판의 이름을 바꾼다. 비우면 SAVE 1 같은 이름으로 돌아간다.
static func rename(at: int, name: String) -> void:
	var data := peek(false, at)
	if not data.is_empty():
		data.name = name.strip_edges().left(NAME_LENGTH)
		_store(data, _path(false, at))


## 지금 칸에 저장한 보통 플레이를 다른 칸으로 옮긴다. 한 판은 한 칸에만 둔다. 옮기지 못하면 그대로 두고 false
static func move(to: int) -> bool:
	if to == slot:
		return true
	var data := peek(false)
	if data.is_empty() or not _store(data, _path(false, to)):
		return false
	erase(false)
	slot = to
	return true


## 저장한 때(유닉스 시각)
static func saved_at(at: int, data: Dictionary) -> int:
	return data.get("saved_at", FileAccess.get_modified_time(_path(false, at)))


static func write(data: Dictionary) -> bool:
	data.saved_at = int(Time.get_unix_time_from_system())
	if Waves.trial == "":
		data.name = peek(false).get("name", "")
	return _store(data, _path())


static func _store(data: Dictionary, path: String) -> bool:
	var bytes := var_to_bytes(data)
	var head := PackedByteArray([0, 0, 0, 0]) # peek()의 get_var()가 읽는 길이
	head.encode_u32(0, bytes.size())
	return SafeFile.write(path, head + bytes)


static func erase(is_trial := Waves.trial != "", at := slot) -> void:
	SafeFile.erase(_path(is_trial, at))


# --- 담기 ---

## phase는 되살릴 때 이어 갈 곳: start(웨이브의 처음), fight(싸우던 중), cards(카드 고르기)
static func capture(game: Game, phase: String) -> Dictionary:
	var player := game.player
	var data := {
		"version": VERSION, "phase": phase, "trial": Waves.trial, "tier": Trials.level(),
		"wave": game.wave, "kills": game.kills, "elapsed": game.elapsed,
		"theme": game._theme, "tree": game._elvenheim.tree, "felled": game._elvenheim.is_felled, "boss_kind": game._boss_kind,
		"to_spawn": game.to_spawn.duplicate(), "spawn_timer": game._spawn_timer, "spawn_interval": game._spawn_interval,
		"summoned": game._summoned.duplicate(), "vigil_lot": game.vigil_lot, "slain": game.slain.duplicate(), "split_used": game.split_used, "broken": game.prop_state().broken, "worn": game.prop_state().worn, "place": game._place,
		"cards": game._cards.duplicate(), "stagger_next": game._stagger_next, "offer": game._offer, "xp_rest": game._xp_rest,
		"orbs": game.orbs._orbs.duplicate(true), "drops": game.drops._drops.duplicate(true),
		"player": _fighter(player),
		"inventory": _state(player.inventory),
		"stars": player.techs.opened(), "strike": player.techs.strike, "switches": player.techs.switches,
		"chosen": player.techs._chosen.keys().map(func(key): return player.techs._chosen[key].id),
		"tally": game.tally.save(), "rush": game.rush_order.duplicate(true), "intruder": game.intruder, "intruder_wave": game._intruder_wave, "mode": game.mode_state(),
		"office": _state(player.office), "terra": _state(player.terra), "unru": _state(player.unru), "damyeon": _state(player.damyeon), "ruen": _state(player.ruen), "valentina": _state(player.valentina), "pilhyeon": _state(player.pilhyeon), "seolui": _state(player.seolui), "seonghyeon": _state(player.seonghyeon), "jinyeong": _state(player.jinyeong), "yehyeon": _state(player.yehyeon), "mable": _state(player.mable), "sila": _state(player.sila), "riche": _state(player.riche), "callisto": _state(player.callisto), "cheonhye": _state(player.cheonhye), "timje": _state(player.timje), "anastasia": _state(player.anastasia), "yongin": _state(player.yongin), "sisya": _state(player.sisya), "eloise": _state(player.eloise), "shinwoo": _state(player.shinwoo), "jagong": _state(player.jagong), "jaro": _state(player.jaro), "yoru": _state(player.yoru), "remiel": _state(player.remiel), "matthias": _state(player.matthias), "taehyeon": _state(player.taehyeon), "rin": _state(player.rin), "rei": _state(player.rei), "werna": _state(player.werna), "ceres": _state(player.ceres), "luna": _state(player.luna), "sienaid": _state(player.sienaid), "siren": _state(player.siren), "vector": _state(player.vector), "dabi": _state(player.dabi), "favor": _state(player.favor),
		"allies": game.summons.map(func(ally): return {"kind": ally.kind, "state": _fighter(ally)}),
		"blessed": game.summons.find(player.terra.blessed),
		"enemies": [],
	}
	for enemy in game.enemies:
		if not enemy.is_thing and not enemy.is_boss and enemy.kind_id != "":
			data.enemies.append({"kind": enemy.kind_id, "at": enemy.position, "hp": enemy.hp})
	return data


static func _fighter(fighter: Fighter) -> Dictionary:
	return {"at": fighter.position, "stats": _state(fighter.stats), "state": _state(fighter)}


## 스크립트에 적은 변수 가운데 노드나 다른 객체가 아닌 것들
static func _state(thing: Object) -> Dictionary:
	var state := {}
	for property in thing.get_property_list():
		if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and property.name not in SKIPPED:
			var value: Variant = thing.get(property.name)
			if _is_plain(value):
				state[property.name] = value.duplicate(true) if value is Array or value is Dictionary else value
	return state


static func _is_plain(value: Variant) -> bool:
	if value is Array:
		return value.all(_is_plain)
	if value is Dictionary:
		return value.keys().all(_is_plain) and value.values().all(_is_plain)
	return typeof(value) not in [TYPE_NIL, TYPE_OBJECT, TYPE_CALLABLE, TYPE_SIGNAL, TYPE_RID]


# --- 되살리기 ---

## 플레이어와 바닥에 떨어진 것들을 되살린다. 웨이브와 몹은 Game이 잇는다.
static func restore(game: Game, data: Dictionary) -> void:
	var player := game.player
	Trials.tier = clampi(int(data.get("tier", 1)), 1, Trials.TIERS)
	Ember.wave = data.wave
	game.wave = data.wave
	game.kills = data.kills
	game.elapsed = data.elapsed
	game.slain = Array(data.get("slain", [])).filter(func(kind): return kind in Feats.WRATH + Waves.FINGERS)
	game._theme = data.theme
	game._elvenheim.tree = data.get("tree", Vector2.INF)
	game._elvenheim.is_felled = data.get("felled", false)
	game._boss_kind = data.boss_kind
	game.intruder = data.get("intruder", "")
	game._intruder_wave = int(data.get("intruder_wave", 0))
	game._stagger_next = data.stagger_next
	game._offer = data.get("offer", "")
	game._cards.assign(data.get("cards", []))
	game._xp_rest = data.xp_rest
	game.tally.restore(data.get("tally", {}))
	game.rush_order = data.get("rush", [])
	game.take_mode(data.get("mode", {}))
	game.orbs._orbs.assign(data.orbs)
	game.drops._drops.assign(data.drops)
	_restore_techs(player.techs, data)
	player.take_spear()
	_apply(player.inventory, data.inventory)
	_apply(player.stats, data.player.stats)
	player.inventory.changed.emit()
	_apply_fighter(player, data.player)
	player.inventory.set_wave(data.wave) # 등급 보너스가 없던 버전의 저장에도 붙는다.
	_apply(player.office, data.office)
	_apply(player.terra, data.terra)
	_apply(player.unru, data.unru)
	_apply(player.damyeon, data.get("damyeon", {}))
	_apply(player.ruen, data.get("ruen", {}))
	_apply(player.valentina, data.get("valentina", {}))
	_apply(player.pilhyeon, data.get("pilhyeon", {}))
	_apply(player.seolui, data.get("seolui", {}))
	_apply(player.seonghyeon, data.get("seonghyeon", {}))
	_apply(player.jinyeong, data.get("jinyeong", {}))
	player.jinyeong.mend(data.get("jinyeong", {}))
	_apply(player.yehyeon, data.get("yehyeon", {}))
	_apply(player.mable, data.get("mable", {}))
	_apply(player.sila, data.get("sila", {}))
	_apply(player.riche, data.get("riche", {}))
	player.riche.knowledge = mini(player.riche.knowledge, Balance.RIC_LEARN_MAX) # 한도가 100이던 v2.0.29의 저장
	_apply(player.callisto, data.get("callisto", {}))
	_apply(player.cheonhye, data.get("cheonhye", {}))
	_apply(player.timje, data.get("timje", {}))
	_apply(player.anastasia, data.get("anastasia", {}))
	_apply(player.yongin, data.get("yongin", {}))
	_apply(player.sisya, data.get("sisya", {}))
	_apply(player.eloise, data.get("eloise", {}))
	_apply(player.shinwoo, data.get("shinwoo", {}))
	_apply(player.jagong, data.get("jagong", {}))
	_apply(player.jaro, data.get("jaro", {}))
	_apply(player.yoru, data.get("yoru", {}))
	_apply(player.remiel, data.get("remiel", {}))
	_apply(player.matthias, data.get("matthias", {}))
	_apply(player.taehyeon, data.get("taehyeon", {}))
	_apply(player.rin, data.get("rin", {}))
	_apply(player.rei, data.get("rei", {}))
	_apply(player.werna, data.get("werna", {}))
	_apply(player.ceres, data.get("ceres", {}))
	_apply(player.luna, data.get("luna", {}))
	_apply(player.sienaid, data.get("sienaid", {}))
	_apply(player.siren, data.get("siren", {}))
	_apply(player.vector, data.get("vector", {}))
	_apply(player.dabi, data.get("dabi", {}))
	_apply(player.favor, data.get("favor", {}))
	for saved: Dictionary in data.allies:
		if Techs.SUMMONS.has(saved.kind):
			_apply_fighter(game.add_ally(saved.kind), saved.state)
	player.terra.blessed = game.summons[data.blessed] if data.blessed >= 0 and data.blessed < game.summons.size() else null


static func _restore_techs(techs: TechTree, data: Dictionary) -> void:
	techs.forget_sums()
	for tech in Techs.LIST:
		for star: Dictionary in tech.stars:
			if star.id in data.stars:
				techs._opened[star.id] = star
	# 연 순서를 되살린다.
	var opened := techs._opened.duplicate()
	techs._opened.clear()
	for id: String in data.stars:
		if opened.has(id):
			techs._opened[id] = opened[id]
	for id: String in data.chosen:
		if opened.has(id) and opened[id].has("key") and not techs._chosen.has(opened[id].key): # 스킬이던 별이 패시브로 바뀌었을 수 있다.
			techs._chosen[opened[id].key] = opened[id]
	# 저장한 뒤에 스킬의 키가 바뀌어 빈 칸이 생겼으면, 그 키의 연 스킬을 넣는다.
	for star: Dictionary in opened.values():
		if star.has("key") and techs.skill_on(star.key).is_empty():
			techs.choose(star)
	techs.strike = data.strike if Techs.STRIKES.has(data.strike) else Techs.BASIC
	techs.switches = data.switches


static func _apply_fighter(fighter: Fighter, saved: Dictionary) -> void:
	fighter.position = saved.at
	_apply(fighter.stats, saved.stats)
	_apply(fighter, saved.state)
	if fighter.hp < 0.0 and not fighter.dead: # 회복이 체력을 깎던 v2.0.55까지의 저장
		fighter.hp = fighter.stats.max_hp()


## 지금도 있는 변수에만 넣는다. 목록은 함께 쓰는 곳이 있으므로 바꾸지 않고 채운다.
static func _apply(thing: Object, state: Dictionary) -> void:
	for property in thing.get_property_list():
		if not property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE or not state.has(property.name) or property.name in SKIPPED:
			continue
		var value: Variant = state[property.name]
		var now: Variant = thing.get(property.name)
		if now is Array and value is Array:
			if value.is_empty(): # 빈 목록은 종류가 맞지 않아 옮겨 담지 못할 수 있다.
				now.clear()
			else:
				now.assign(value)
		elif now is Dictionary and value is Dictionary:
			now.merge(value, true)
		elif typeof(now) == typeof(value):
			thing.set(property.name, value)
