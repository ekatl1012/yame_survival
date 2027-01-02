class_name Condition
extends RefCounted
## 다인전에서 사람의 상태를 맞춘다. 방장의 보스와 몹이 RemotePlayer에 건 것은 그 사람에게 보내고, 그 사람의 값은 방장에게 돌아온다.
## 양쪽이 "저쪽이 알고 있는 값"을 똑같이 흘려 보내며 들고 있다가, 거기서 벗어난 것만 보내므로 서로 되돌려 보내지 않는다.

const TICK := 1.0 / 20.0
const SHEET_TICK := 0.1
const SLACK := 0.05 ## 이만큼까지의 차이는 보내지 않는다.
const SMOOTH := 25.0 ## 밀린 자리로 옮겨 가는 빠르기
const PUSH_MOST := 400.0 ## 한 번에 밀릴 수 있는 거리

## 방장의 보스가 직접 바꾸는 값. 앞의 것은 저절로 줄어드는 시간(초)
const SET_TIMES: Array[String] = ["snared_left", "dimmed_left", "tangled_left", "hazed_left", "rusty_left", "boss_wet_left", "stunned"]
const SET_VALUES: Array[String] = ["slowed", "shaded", "is_entranced"]
## 그 사람이 알려 주기만 하는 값
const TOLD_TIMES: Array[String] = ["boss_trapped_left", "charmed_left", "rei:exposed_left", "rei:blocked_left", "rei:cut_left"]
const TOLD_VALUES: Array[String] = ["crescendo", "radiance", "rei:exposed_hits", "rei:cut", "werna:resist", "sila:resist", "siren:despair", "yoru_trace:traces"]

## 맞았을 때에만 따라오는 것들. 그 사람이 피했으면 함께 사라진다.
const AFTER: Array[String] = ["dash", "add_bleed", "add_radiance", "add_crescendo", "add_nerve", "lose_mp", "stain", "drench", "trap", "cage", "rei_suffer", "rei_expose", "rei_block", "mable_wound", "timje_shock", "ana_expose", "jg_mark", "jg_shut", "jr_prey", "yo_traced", "yo_untraced", "siren_despair", "siren_weaken", "siren_lull", "siren_sink", "siren_pin", "siren_grieve", "riche_rob", "riche_lock", "riche_shuffle"]
const BLOWS: Array[String] = ["take_damage", "seep"]
## 테크의 객체에 있는 함수. 이름 -> [객체, 함수]
const INNER := {
	"rei_suffer": ["rei", "suffer"], "rei_expose": ["rei", "expose"], "rei_block": ["rei", "block"], "rei_clear": ["rei", "clear"],
	"rei_struck": ["rei", "on_struck_back"], "mable_wound": ["mable", "wound"], "timje_shock": ["timje", "shock"], "ana_expose": ["anastasia", "expose"], "jg_mark": ["jagong", "mark"], "jg_shut": ["jagong", "shut"], "jr_prey": ["jaro_prey", "mark"], "yo_traced": ["yoru_trace", "mark"], "yo_untraced": ["yoru_trace", "clear"],
	"siren_despair": ["siren", "add_despair"], "siren_weaken": ["siren", "weaken"], "siren_lull": ["siren", "lull"], "siren_sink": ["siren", "sink_down"], "siren_pin": ["siren", "pin"], "siren_grieve": ["siren", "grieve"],
	"riche_rob": ["riche", "rob"], "riche_lock": ["riche", "lock"], "riche_shuffle": ["riche", "shuffle"], "riche_bait": ["riche", "drop_bait"], "riche_litter": ["riche", "litter"], "riche_pick": ["riche", "pick_up"], "riche_gather": ["riche", "gather"], "ward": ["werna", "wards"], "sila_ward": ["sila", "wards"], "sila_shelter": ["sila", "shelter"],
	"bond_wool": ["bond", "take_wool"], "bond_aid": ["bond", "take_aid"], "bond_bless": ["bond", "take_bless"], "bond_domain": ["bond", "take_domain"], "bond_together": ["bond", "take_together"], "bond_command": ["bond", "take_command"], "bond_escort": ["bond", "take_escort"], "bond_parry": ["bond", "take_parry"],
	"bond_over": ["bond", "take_over"], "bond_share": ["bond", "take_share"],
}

## 움직이지 못하는 동안(is_entranced) 눌렀다고 방장에게 알리는 키. attack은 보스 시샤에게 삼켜졌을 때
const PRESSED: Array[String] = ["move_left", "move_right", "move_up", "move_down", "attack"]

## 다른 사람이 방장의 보스에게 시킬 수 있는 것
const ASKED: Array[String] = ["turn_back", "lock_skill", "on_skilled", "glimpses", "dodges", "strike_iron", "riche_took", "riche_sees", "riche_got", "hide_away"]

var pushed := 0 ## 받는 쪽: 방장이 민 것을 어디까지 옮겼는지
var to_push := Vector2.ZERO ## 받는 쪽: 아직 옮기지 못한 거리

var _coop: Coop
var _game: Game
var _wait := 0.0
var _sheet_wait := 0.0
var _wave := 0
var _sheet := {} ## 마지막으로 보낸 표
var _landed := true ## 받는 쪽: 방장이 알린 마지막 공격에 맞았는지
var _heard := 0 ## 받는 쪽: 방장이 건 것을 어디까지 받았는지
var _base := {} ## 받는 쪽: 방장이 알고 있는 내 값
var _ill_share: IllShare
var _books := {} ## 방장: 번호 -> {base, seq, last}


func _init(coop: Coop, game: Game) -> void:
	_coop = coop
	_game = game
	_ill_share = IllShare.new(coop, game)
	coop.listen("inflict", _on_inflict)
	coop.listen("condition", _on_condition)
	coop.listen("shift", _on_shift)
	coop.listen("sheet", _on_sheet)
	coop.listen("keys", _on_keys)
	coop.listen("boss_call", _on_boss_call)


## 매 프레임, 방장은 보스와 몹이 움직인 뒤에 부른다.
func step(delta: float) -> void:
	_wait -= delta
	var is_due := _wait <= 0.0
	if is_due:
		_wait = maxf(_wait + TICK, 0.0)
	_step_sheet(delta)
	_ill_share.step(delta)
	if _coop.is_host():
		for id: int in _coop.others:
			_step_other(_coop.others[id], delta, is_due)
		return
	var player := _game.player
	if player.dead:
		to_push = Vector2.ZERO
		return
	var part := to_push * (1.0 - exp(-delta * SMOOTH)) if to_push.length() > 0.5 else to_push
	player.position += part
	to_push -= part
	_report(delta)
	if player.is_entranced and not Fighter.is_busy:
		for key: String in PRESSED:
			if Input.is_action_just_pressed(key):
				Party.now.tell("keys", [key], 1)


## 내 자리에, 방장이 민 것을 어디까지 받았는지 적는다. 아직 옮기는 중인 거리도 옮긴 것으로 친다.
func mark_state(state: Array) -> Array:
	state[0] += to_push
	state[7] = pushed
	return state


## 누가 새로 들어왔다. 표를 처음부터 모두 다시 보낸다.
func forget_sheet() -> void:
	_sheet.clear()
	_sheet_wait = 0.0


## 나간 사람의 것을 잊는다.
func forget(id: int) -> void:
	_books.erase(id)


# --- 값 견주기 ---

static func _is_time(name: String) -> bool:
	return name in SET_TIMES or name in TOLD_TIMES


## 시간이 흐른 만큼 줄인다. 때려야 풀리는 약점 식별은 줄지 않는다.
static func _fade(base: Dictionary, player: Player, delta: float) -> void:
	for name: String in base:
		if _is_time(name) and not (name == "rei:exposed_left" and player.rei.exposed_hits > 0):
			base[name] = maxf(base[name] - delta, 0.0)


## 저쪽이 아는 것과 달라진 값들. 견준 뒤에는 저쪽도 아는 것으로 친다.
static func _changes(player: Player, names: Array[String], base: Dictionary) -> Dictionary:
	var changed := {}
	for name in names:
		var value: Variant = player.get_indexed(name)
		var was: Variant = base.get(name)
		if was == null and _is_time(name):
			was = 0.0
		var is_same: bool = absf(value - was) <= (SLACK if value > 0.0 else 0.0) if _is_time(name) else typeof(value) == typeof(was) and value == was
		if not is_same:
			changed[name] = value
			base[name] = value
	return changed


## 받은 값 가운데 정해 둔 이름이고 모양이 맞는 것만 넣는다.
static func _fill(player: Player, values: Dictionary, allowed: Array[String]) -> void:
	for name: Variant in values:
		if name is String and name in allowed and typeof(values[name]) == typeof(player.get_indexed(name)):
			player.set_indexed(name, values[name])


# --- 방장 ---

func _book(id: int) -> Dictionary:
	if not _books.has(id):
		_books[id] = {"base": _calm(), "seq": 0, "last": {}, "push": Vector2.ZERO, "push_seq": 0}
	return _books[id]


## 아무것도 걸리지 않은 값들. RemotePlayer는 처음에 이렇다.
static func _calm() -> Dictionary:
	return {"slowed": 0.0, "shaded": 1.0, "is_entranced": false}


func _step_other(other: RemotePlayer, delta: float, is_due: bool) -> void:
	var book := _book(other.id)
	other.pressed.clear()
	var push := other.take_push()
	if other.dead:
		book.push = Vector2.ZERO
		return
	var changed := _changes(other, SET_TIMES + SET_VALUES, book.base)
	if not changed.is_empty():
		book.seq += 1
		for name: String in changed:
			book.last[name] = book.seq
		Party.now.tell("inflict", [book.seq, changed, other.is_just_hit(1)], other.id)
	_fade(book.base, other, delta)
	for name in SET_TIMES + TOLD_TIMES:
		if not (name == "rei:exposed_left" and other.rei.exposed_hits > 0):
			other.set_indexed(name, maxf(other.get_indexed(name) - delta, 0.0))
	book.push += push
	if is_due and book.push.length() > 0.01:
		book.push_seq += 1
		Party.now.tell("shift", [book.push_seq, book.push], other.id)
		other.wait_push(book.push_seq, book.push)
		book.push = Vector2.ZERO


## 그 사람의 값이 바뀌었다. 방장이 그 뒤에 새로 건 것은 덮어쓰지 않는다.
func _on_condition(from: int, args: Array) -> void:
	var other: RemotePlayer = _coop.others.get(from)
	if not _coop.is_host() or other == null:
		return
	var book := _book(from)
	var values: Dictionary = args[1]
	for name: Variant in values.keys():
		if book.last.get(name, 0) > args[0]:
			values.erase(name)
	_fill(other, values, SET_TIMES + SET_VALUES + TOLD_TIMES + TOLD_VALUES)
	for name: String in SET_TIMES + SET_VALUES:
		if values.has(name):
			book.base[name] = other.get_indexed(name)


func _on_keys(from: int, args: Array) -> void:
	if _coop.others.has(from) and args[0] in PRESSED:
		_coop.others[from].pressed[args[0]] = true


# --- 받는 쪽 ---

func _report(delta: float) -> void:
	if _base.is_empty():
		_base = _calm()
	var changed := _changes(_game.player, SET_TIMES + SET_VALUES + TOLD_TIMES + TOLD_VALUES, _base)
	if not changed.is_empty():
		Party.now.tell("condition", [_heard, changed], 1)
	_fade(_base, _game.player, delta)


## 방장의 보스가 내 값을 바꿨다. 피한 공격에 딸려 온 것이면 받지 않고, 내 값이 도로 방장에게 간다.
func _on_inflict(from: int, args: Array) -> void:
	if from != 1 or _coop.is_host():
		return
	_heard = args[0]
	var values: Dictionary = args[1]
	if not args[2] or _landed:
		_fill(_game.player, values, SET_TIMES + SET_VALUES)
	else:
		_fill(_game.player, values, SET_VALUES)
	for name: Variant in values:
		if name in SET_TIMES or name in SET_VALUES:
			_base[name] = values[name]


func _on_shift(from: int, args: Array) -> void:
	if from == 1 and not _coop.is_host() and args[1] is Vector2 and args[1].is_finite():
		pushed = args[0]
		to_push = (to_push + args[1]).limit_length(PUSH_MOST)


## 방장의 보스와 몹이 나에게 부른 것. marks는 {after: 맞았을 때에만, beside: 맞은 공격에 딸린 피해, blow: 그 공격의 성질}
func suffer(method: String, args: Array, marks: Dictionary) -> void:
	var player := _game.player
	if marks.has("after") and not _landed:
		return
	if marks.has("beside") and method in ["add_bleed", "take_sure_damage"]:
		args[0] = player.beside_blow(args[0])
		if method == "take_sure_damage": # 심판은 쓰러뜨리지 않는다.
			args[0] = minf(args[0], maxf(player.hp - 1.0, 0.0))
	if INNER.has(method):
		player.get(INNER[method][0]).callv(INNER[method][1], args)
		return
	var attacker: Enemy = args[1] if method in BLOWS and args.size() > 1 and args[1] is Enemy else null
	var was := []
	if attacker and marks.has("blow"): # 공격마다 달라지는 것은 그때의 값으로 맞는다.
		was = trait_of(attacker)
		_set_trait(attacker, marks.blow)
	player.is_aided = method == "heal"
	var result: Variant = player.callv(method, args)
	player.is_aided = false
	if is_instance_valid(attacker) and not was.is_empty():
		_set_trait(attacker, was)
	if method in BLOWS:
		_landed = result


static func trait_of(attacker: Enemy) -> Array:
	return [attacker.relentless, attacker.blow_cap * attacker.blow_weight, attacker.sure_ratio]


static func _set_trait(attacker: Enemy, values: Array) -> void:
	attacker.relentless = values[0]
	attacker.blow_cap = values[1]
	attacker.blow_weight = 1.0 # 보낸 쪽이 이미 곱했다.
	attacker.sure_ratio = values[2]


# --- 표: 별, 스킬, 스탯처럼 가끔 바뀌는 것 ---

func _step_sheet(delta: float) -> void:
	if _game.wave != _wave: # 먼저 들어온 사람의 것을 놓쳤을 수 있으므로 웨이브마다 모두 다시 보낸다.
		_wave = _game.wave
		_sheet.clear()
		_sheet_wait = 0.0
	_sheet_wait -= delta
	if _sheet_wait > 0.0:
		return
	_sheet_wait = SHEET_TICK
	var changed := {}
	var now := sheet_of(_game.player)
	for key: String in now:
		if not _sheet.has(key) or _sheet[key] != now[key]:
			changed[key] = now[key]
	if not changed.is_empty():
		_sheet = now
		Party.now.tell("sheet", [changed])


static func sheet_of(player: Player) -> Dictionary:
	var techs := player.techs
	var totals := {}
	for stat in PlayerStats.ORDER:
		totals[stat] = snappedf(player.stats.total(stat), 0.1)
	return {
		"stars": techs.opened(), "strike": techs.strike, "chosen": techs._chosen.values().map(func(star): return star.id), "switches": techs.switches,
		"totals": totals, "most_mp": roundf(player.stats.max_mp()), "speed": roundf(player.stats.move_speed()), "pace": roundf(player.move_speed()),
		"last_key": player.last_key, "is_flaming": player.is_flaming, "flame": roundf(player.flame_length()), "hero_sword": player.inventory.effect("ana_hero") > 0.0,
	}


func _on_sheet(from: int, args: Array) -> void:
	if _coop.others.has(from) and args[0] is Dictionary:
		_coop.others[from].take_sheet(args[0])


# --- 보스에게 시키는 것 ---

## 내가 방장의 보스에게 일으킨 일. 방장이면 나를 상대로 하는 것처럼 바로 부른다.
func ask(enemy: Enemy, method: String, args: Array = []) -> void:
	if _coop.is_host():
		as_person(enemy, _game.player, enemy.callv.bind(method, args))
	elif enemy.is_boss and enemy.net_id != 0:
		Party.now.tell("boss_call", [enemy.net_id, method, Parcel.pack(args)], 1)


## 보스가 노리던 사람 대신 person을 상대로 하는 것처럼 부른다.
static func as_person(enemy: Enemy, person: Player, to_do: Callable) -> Variant:
	var was: Variant = enemy.get("_player") if enemy.is_boss else null
	if enemy.is_boss and person and not is_instance_valid(was): # 노리던 사람이 판에서 나갔다.
		enemy.set("_player", person)
		was = person
	if not was is Player or was == person or person == null:
		return to_do.call()
	enemy.set("_player", person)
	var result: Variant = to_do.call()
	if is_instance_valid(enemy) and enemy.get("_player") == person:
		enemy.set("_player", was if is_instance_valid(was) else person)
	return result


## 방장: person이 준 피해. 쓰러지면 true
static func strike_as(enemy: Enemy, person: Player, amount: float, push: Vector2, is_hit: bool) -> bool:
	return as_person(enemy, person, func(): return enemy.hit(amount, push) if is_hit else enemy.lose(amount))


func _on_boss_call(from: int, args: Array) -> void:
	var enemy := _boss_of(args[0])
	var method: Variant = args[1]
	if not _coop.is_host() or enemy == null or not _coop.others.has(from) or not method is String or method not in ASKED or not enemy.has_method(method):
		return
	var inner: Array = Parcel.unpack(args[2], _coop)
	if method == "strike_iron":
		var points: Array = inner[0]
		inner = [func(at: Vector2): return points.any(func(point): return point is Vector2 and point.distance_to(at) < 2.0)]
	if enemy.get_method_argument_count(method) != inner.size():
		return
	as_person(enemy, _coop.others[from], enemy.callv.bind(method, inner))


func _boss_of(id: int) -> Boss:
	for boss in _game.bosses():
		if is_instance_valid(boss) and boss.net_id == id and id != 0:
			return boss
	return null


## 적이 내 공격을 피했는지. 받는 쪽의 보스는 인형이라서, 피하느라 쓴 것은 방장이 센다.
func dodges(enemy: Enemy) -> bool:
	if _coop.is_host():
		return as_person(enemy, _game.player, enemy.dodges)
	if enemy is BossRiche:
		var way := (enemy as BossRiche).roll_dodge()
		if way == BossRiche.Dodge.HIDE:
			ask(enemy, "hide_away")
		return way != BossRiche.Dodge.NONE
	if enemy is BossYongin: # 육감은 10초에 한 번이라, 방장의 소식이 오기 전에도 쓴 것으로 친다.
		if not (enemy as BossYongin).can_dodge():
			return false
		ask(enemy, "dodges")
		(enemy as BossYongin).spend_sense()
		return true
	if not enemy is BossMable:
		return enemy.dodges()
	if not (enemy as BossMable).can_dodge():
		return false
	ask(enemy, "dodges")
	return true


func glimpses(enemy: Enemy, amount: float) -> bool:
	var eyes: Variant = enemy.get("eyes")
	var is_seen := enemy.glimpses(amount)
	if not _coop.is_host() and enemy.get("eyes") != eyes: # 피하지 못했어도 한 번 쓴 것이다.
		ask(enemy, "glimpses", [amount])
	return is_seen


## 다른 사람이 린의 쇳조각이나 우리를 쳤다. 닿은 자리만 알린다.
func strike_iron(boss: BossRin, is_hit: Callable) -> void:
	if _coop.is_host():
		boss.strike_iron(is_hit)
		return
	var points := boss.iron_points().filter(is_hit)
	if not points.is_empty():
		ask(boss, "strike_iron", [points])
