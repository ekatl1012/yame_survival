class_name PilhyeonSkills
extends SkillCaster
## 표필현의 SPACE, Q/E/R 스킬과 괴담, 그리고 공포를 퍼뜨리는 패시브와 아이템.

const DREAD_COLOR := Color("c4c0d0")
const DARK := Color("16141c")
const QUOTE := "모.불.■.위."
const NOT_SHADOWED: Array[String] = ["", "arayasaki", "tale", "whisper", "shade"] ## 그림자 분신이 따라 쓰지 않는 스킬
const SHADE_SPOTS: Array[Vector2] = [Vector2(-22, 5), Vector2(22, 5)]
const SHADE_TINT := Color(0.2, 0.19, 0.26, 0.85)

var _knives: Array[Dictionary] = [] ## 날아가는 단도 {at, way, left, real, bent, struck, is_show}
var _holding := {} ## R을 누르고 있는 괴담의 별
var _held := 0.0
var _is_long := false ## 이번 괴담은 무대화
var _shades: Array[HeroSprite] = []
var echoed := 0 ## 분신이 따라 쓴 횟수
var last_echo := "" ## 분신이 가장 최근에 따라 쓴 스킬
var _echoes := {} ## 분신이 따라 쓰는 중인 스킬 -> {shade, left}
var _whisper_left := 0.0
var _whisper_tick := 0.0
var _hat_wait := 0.0
var _props: Array[TaleProp] = []
var _shown: Array = [] ## 나와 있는 모든 형상. 다인전에서 다른 사람에게 알린다.
var _guard_prop: TaleProp ## 등 뒤를 지키는 귀신이나 곁을 따르는 모자 쓴 남자
var _stage_tick := 0.0
var _stage_from := ""
var _shadows: Array[Vector2] = [] ## 이야기 동안 쓰러진 적의 그림자


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	var pilhyeon := _player.pilhyeon
	pilhyeon.noted.connect(func(text): game.note(text, DREAD_COLOR))
	pilhyeon.panicked.connect(_on_panic)
	pilhyeon.threatened.connect(_on_threat)
	pilhyeon.whistled.connect(_on_whistle)
	pilhyeon.haunted.connect(_on_haunt)


func _frighten(enemy: Enemy, amount: int) -> void:
	if not _is_copy and enemy in _game.enemies:
		_player.pilhyeon.frighten(enemy, amount)


# --- 패시브 ---

## SPACE 스킬이 맞으면 겁을 준다.
func on_space_hit(enemy: Enemy) -> void:
	if _player.pilhyeon.passive("dread") > 0.0:
		_frighten(enemy, Balance.KNIFE_FEAR)


## 흑화: 겁먹은 적을 식칼로 맞히면 검은 불꽃이 붙는다.
func on_knife(enemy: Enemy, dealt: float, from: String) -> void:
	if from in Pilhyeon.FORMS and enemy.ill("fear") >= Balance.DARK_FEAR and _player.pilhyeon.passive("dark") > 0.0:
		enemy.ills.add_burn(dealt * Balance.DARK_BURN)
		enemy.ills.is_dark = true


func _on_panic(enemy: Enemy) -> void:
	_game.effects.number(enemy.position + Vector2(0, -enemy.height() + 8.0), "공포", DREAD_COLOR, 0.9)
	_game.effects.play("scare", enemy.position + Vector2(0, -12))
	_spread(enemy)


## 재앙 속 공포: 겁에 질린 적이 가까운 적들에게 공포를 옮긴다.
func _spread(enemy: Enemy) -> void:
	if _player.pilhyeon.passive("calamity") <= 0.0:
		return
	var others := _seen().filter(func(other): return other != enemy)
	others.sort_custom(func(a, b): return a.position.distance_squared_to(enemy.position) < b.position.distance_squared_to(enemy.position))
	for other: Enemy in others.slice(0, Balance.PANIC_SPREAD):
		_frighten(other, Balance.PANIC_SPREAD)


## 적이 쓰러질 때마다 부른다.
func on_fallen(enemy: Enemy) -> void:
	if enemy.ills.panic > 0.0:
		_spread(enemy)
	if _player.pilhyeon.stage == "tv" and _shadows.size() < Balance.TV_SHADOWS:
		_shadows.append(enemy.position)


## 위협하기: 나보다 체력이 적은 적을 겁준다.
func _on_threat() -> void:
	_play("scare", _middle(), 0.0, 1.6)
	for enemy in _seen():
		if enemy.hp < _player.hp and randf() < Balance.THREAT_CHANCE:
			_frighten(enemy, Balance.THREAT_FEAR)


func _on_whistle() -> void:
	_game.note("데스 휘슬", DREAD_COLOR)
	_game.effects.wave(_middle(), _player.sight(), DREAD_COLOR)
	for enemy in _seen():
		enemy.ills.whistle = Balance.WHISTLE_TIME
		_frighten(enemy, Balance.WHISTLE_FEAR)


## 마탄의 사수 코트: SPACE 스킬마다 악마의 탄환이 함께 나간다.
func fire_freeshot() -> void:
	var pilhyeon := _player.pilhyeon
	if _player.inventory.effect("freeshot") <= 0.0 or pilhyeon.bullets >= Balance.FREESHOTS or _player.mp <= _player.mp_cost(Balance.FREESHOT_MP):
		return
	var target := _nearest(_seen())
	if target == null:
		return
	_player.use_mp(Balance.FREESHOT_MP)
	pilhyeon.bullets += 1
	var is_last := pilhyeon.bullets == Balance.FREESHOTS
	_shoot("freeshot", target, func(enemy: Enemy, _way: Vector2): _strike_extra(enemy, _stats.roll_damage("mag") * (4.0 if is_last else 2.0)))
	if is_last:
		_game.note("일곱째 마탄", Color("8c9cf0"))
		_player.lose_hp(_player.stats.max_hp() * Balance.FREESHOT_COST)


# --- 투척술과 공간의 단검 ---

func _cast_throw() -> void:
	var length := _range() * Balance.KNIFE_FLIGHT
	_in_front(length, Balance.KNIFE_WIDTH) # 보스 공운루가 베낄 모양을 남긴다.
	for i: int in [-1, 1, 0]:
		var way := _player.facing.rotated(i * Balance.KNIFE_SPREAD)
		_knives.append({"at": _middle(), "way": way, "left": length, "real": i == 0, "bent": false, "struck": [], "is_show": false})
		_game.effects.launch("knife", _middle(), [way, length, i == 0])


## 날아가는 진짜 단도를 가장 가까운 다른 적에게 한 번 꺾는다. 꺾을 것이 없으면 false.
func bend() -> bool:
	for knife in _knives:
		if not knife.real or knife.bent or knife.is_show:
			continue
		var target: Enemy = null
		for enemy in _game.enemies:
			if not enemy in knife.struck and (target == null or enemy.position.distance_to(knife.at) < target.position.distance_to(knife.at)):
				target = enemy
		if target == null:
			return false
		knife.bent = true
		knife.way = knife.at.direction_to(target.position + Vector2(0, -7))
		knife.left = maxf(knife.left, knife.at.distance_to(target.position) + 30.0)
		_play("scare", knife.at, 0.0, 0.5)
		_game.effects.launch("bend", knife.at, [knife.way, knife.left])
		return true
	return false


func _step_knives(delta: float) -> void:
	for knife in _knives.duplicate():
		var gone := minf(Balance.KNIFE_SPEED * delta, knife.left)
		knife.at += knife.way * gone
		knife.left -= gone
		if not knife.is_show:
			var at: Vector2 = knife.at
			for enemy: Enemy in _game.enemies.duplicate():
				if enemy not in knife.struck and enemy.body().any(func(point): return point.distance_to(at) <= Balance.KNIFE_WIDTH + Enemy.RADIUS):
					knife.struck.append(enemy)
					_stab(enemy, knife)
		if knife.left <= 0.0:
			_knives.erase(knife)


func _stab(enemy: Enemy, knife: Dictionary) -> void:
	_game.aimed = 1
	var dice := _stats.roll_damage("agi") * 2.0
	if not knife.real:
		dice *= maxf(Balance.FAKE_RATIO, _player.skill_gear("true_fakes", "throw"))
	_play("shade_cut", enemy.position + Vector2(0, -9), knife.way.angle(), 0.7)
	_hit("throw", enemy, dice, knife.way * (120.0 if knife.real else 0.0))
	if not knife.real:
		_frighten(enemy, Balance.FAKE_FEAR)


## 공간의 단검: 단검을 던진 곳으로 옮겨 가 둘레를 벤다.
func _cast_space_dagger() -> void:
	var way := _player.facing
	var length := _range() * Balance.DAGGER_REACH
	_player.office.untouchable = maxf(_player.office.untouchable, 0.4)
	_knives.append({"at": _middle(), "way": way, "left": length, "real": true, "bent": true, "struck": [], "is_show": true})
	_game.effects.launch("knife", _middle(), [way, length, true])
	if not await _wait(length / Balance.KNIFE_SPEED):
		return
	_play("puff", _middle())
	_player.blink(way * length)
	var radius := _range() * Balance.DAGGER_RADIUS
	_play("space_cut", _middle(), 0.0, radius / 50.0)
	_game.shake(2.0)
	for enemy in _in_circle(_middle(), radius):
		_hit("space_dagger", enemy, _stats.roll_damage("agi") * 1.5, _player.position.direction_to(enemy.position) * 150.0)


# --- 그림자 분신술 ---

func _cast_shade() -> void:
	_player.pilhyeon.shades = Balance.SHADES
	_player.pilhyeon.shades_left = Balance.SHADE_TIME
	_play("puff", _middle(), 0.0, 1.5)


## 내 스킬이 처음 맞는 순간 분신 하나가 따라 쓰기 시작하고, 그 스킬이 끝나면 사라진다.
func shadow(enemy: Enemy, dealt: float, blow: Dictionary) -> void:
	var from: String = blow.get("from", "")
	if not blow.has("skill") or from in NOT_SHADOWED:
		return
	if not _echoes.has(from):
		if _player.pilhyeon.shades <= 0:
			return
		_player.pilhyeon.shades -= 1
		var shade: HeroSprite = _shades.pop_front() if not _shades.is_empty() else null
		if shade:
			shade.strike()
			shade.act(from)
			echoed += 1
			last_echo = from
		_echoes[from] = {"shade": shade, "left": 1.2}
	if dealt <= 0.0 or not await _wait(Balance.SHADE_DELAY) or not is_instance_valid(enemy) or enemy not in _game.enemies:
		return
	_play("shade_cut", enemy.position + Vector2(0, -9), randf_range(-0.7, 0.7), 1.1)
	_game.extra_hit(enemy, dealt * Balance.SHADE_RATIO, DREAD_COLOR)


func _step_shades(delta: float) -> void:
	var count := _player.pilhyeon.shades
	while _shades.size() > count:
		_fade(_shades.pop_back())
	while _shades.size() < count:
		var shade := HeroSprite.new()
		shade.set_look(_player.look)
		shade.follow(_player.hero.lent())
		shade.set_equipment(_player.inventory.equipment, _player.inventory.hidden)
		shade.modulate = SHADE_TINT
		shade.position = _player.position
		_shades.append(shade)
		_game._actors.add_child(shade)
	for i in _shades.size():
		_shades[i].position = _shades[i].position.lerp(_player.position + SHADE_SPOTS[i], minf(delta * 9.0, 1.0))
		_shades[i].animate(_player.facing, false, delta, 0.0)
	for skill: String in _echoes.keys():
		var echo: Dictionary = _echoes[skill]
		echo.left -= delta
		if echo.shade:
			echo.shade.animate(_player.facing, false, delta, 0.0)
		if echo.left <= 0.0:
			_echoes.erase(skill)
			if echo.shade:
				_fade(echo.shade)


func _fade(shade: HeroSprite) -> void:
	_game.effects.play("puff", shade.position + Vector2(0, -9), 0.0, 0.8)
	shade.queue_free()


# --- 거짓된 악마의 속삭임 ---

## 시야 안에서 체력이 가장 많은 적을 의식의 세계로 부른다.
func _cast_whisper() -> void:
	var target: Enemy = null
	for enemy in _seen():
		if not enemy.is_thing and (target == null or enemy.hp > target.hp):
			target = enemy
	if target == null:
		return
	_player.pilhyeon.whisper = target
	target.stun(Balance.WHISPER_TIME)
	_whisper_left = Balance.WHISPER_TIME
	_whisper_tick = Balance.WHISPER_TICK
	_game.effects.play("mind", target.position + Vector2(0, -target.height() / 2.0), 0.0, 1.4)


func _step_whisper(delta: float) -> void:
	var target := _player.pilhyeon.whisper
	if not is_instance_valid(target) or target not in _game.enemies or _whisper_left <= 0.0:
		_player.pilhyeon.whisper = null
		return
	_whisper_left -= delta
	_whisper_tick -= delta
	if _whisper_tick > 0.0:
		return
	_whisper_tick += Balance.WHISPER_TICK
	var bite := _player.stats.other_die(100)
	target.ills.mind += bite
	_game.effects.play("mind", target.position + Vector2(0, -target.height() / 2.0))
	_game.effects.number(target.position + _game._scatter(), "정신 " + Tally.short(target.ills.mind), DREAD_COLOR, 0.8, 24)
	if target.ills.mind < (Balance.WHISPER_BOSS if target.is_boss else Balance.WHISPER_MOB):
		return
	_player.pilhyeon.whisper = null
	target.ills.mind = 0.0
	_game.effects.number(target.position + Vector2(0, -target.height()), "정신 붕괴", DREAD_COLOR, 1.2)
	if target.is_boss:
		target.stun(Balance.WHISPER_TIME)
		_game.extra_hit(target, target.max_hp * Balance.WHISPER_BREAK, DREAD_COLOR)
	else:
		_game.extra_hit(target, target.hp + 1.0, DREAD_COLOR)


# --- 괴담 ---

## R을 눌렀다. 바로 떼면 빙의, 조금 더 누르고 있으면 무대화
func hold(star: Dictionary) -> void:
	_holding = star
	_held = 0.0


func _step_hold(delta: float) -> void:
	if _holding.is_empty():
		return
	_held += delta
	_is_long = Input.is_action_pressed(_player.riche.key_for("skill_r"))
	if _is_long and _held < Balance.TALE_HOLD:
		return
	var star := _holding
	_holding = {}
	if _game.cast_block(star).is_empty():
		_game._perform(star)


func _cast_tale() -> void:
	var pilhyeon := _player.pilhyeon
	var id := pilhyeon.take_tale()
	_game.note(Pilhyeon.TALES[id].name, DREAD_COLOR)
	if pilhyeon.passive("revealed") > 0.0:
		for enemy in _seen():
			_frighten(enemy, Balance.REVEALED_FEAR)
	if _is_long:
		_open_stage(id)
	else:
		pilhyeon.possess(id)


## 이야기가 몸에 깃들었다. 풀리면 id가 비어 있다.
func _on_haunt(id: String) -> void:
	if is_instance_valid(_guard_prop):
		_guard_prop.leave()
	_guard_prop = null
	if id in ["back", "night"]:
		_guard_prop = _add_prop("ghost" if id == "back" else "hat", _player.position)
	_hat_wait = 1.0


func _add_prop(kind: String, at: Vector2, time := INF) -> TaleProp:
	var prop := TaleProp.new(kind, at, time)
	_game._actors.add_child(prop)
	_shown.append(prop)
	return prop


## 지금 나와 있는 괴담의 형상들
func shown() -> Array:
	_shown = _shown.filter(func(prop): return is_instance_valid(prop) and not prop.is_queued_for_deletion())
	return _shown


## 일어난 그림자
static func draw_shadow(on: CanvasItem, at: Vector2) -> void:
	on.draw_rect(Rect2(at.round() + Vector2(-4, -20), Vector2(8, 9)), DARK)
	on.draw_rect(Rect2(at.round() + Vector2(-6, -12), Vector2(12, 13)), DARK)
	on.draw_rect(Rect2(at.round() + Vector2(-2, -17), Vector2.ONE), Color.WHITE)
	on.draw_rect(Rect2(at.round() + Vector2(1, -17), Vector2.ONE), Color.WHITE)


## 무서운 이야기는 민첩과 마력 가운데 높은 쪽으로 굴린다.
func _tale_dice() -> int:
	return _stats.roll_damage("agi" if _stats.total("agi") >= _stats.total("mag") else "mag")


func _step_haunt(delta: float) -> void:
	if not is_instance_valid(_guard_prop):
		return
	var spot := _player.position - _player.facing * 18.0 + Vector2(0, -3) if _player.pilhyeon.tale == "back" else _player.position + Vector2(-20 if _player.facing.x >= 0.0 else 20, -4)
	_guard_prop.position = _guard_prop.position.lerp(spot, minf(delta * 8.0, 1.0))
	_guard_prop.flip_h = _player.facing.x < 0.0
	if _player.pilhyeon.tale != "night":
		return
	_hat_wait -= delta
	if _hat_wait > 0.0:
		return
	var target := _nearest(_seen())
	if target == null:
		return
	_hat_wait = Balance.NIGHT_EVERY
	var side := -1.0 if target.position.x > _player.position.x else 1.0
	_add_prop("hat", target.position + Vector2(side * 18.0, 2), 0.45).act(3)
	_play("hat_slash", target.position + Vector2(0, -10), 0.0 if side < 0.0 else PI)
	_strike_extra(target, _tale_dice())


## 문은 이미 열려있다: 가장 가까운 적 곁에 문을 연다. {at, way}. 적이 없으면 빈 사전
func open_door() -> Dictionary:
	var target := _nearest(_seen())
	if target == null:
		return {}
	var way := _player.position.direction_to(target.position)
	if way == Vector2.ZERO:
		way = _player.facing
	var at := target.position - way * 30.0
	_add_prop("door", at, 0.5).act(2)
	return {"at": at + Vector2(0, -9), "way": way}


# --- 무대화 ---

func _open_stage(id: String) -> void:
	_player.pilhyeon.stage = id
	_player.pilhyeon.stage_left = Balance.STAGE_TIME
	_stage_from = id
	_stage_tick = 0.5
	_shadows.clear()
	_game.flash(DARK, 0.4, 0.6)
	match id:
		"door":
			for i in 3:
				var prop := _add_prop("door", _player.position + Vector2.from_angle(TAU * i / 3.0 - PI / 2.0) * Vector2(50, 38))
				prop.act(3)
				_props.append(prop)
		"night": _props.append(_add_prop("hat", _player.position + Vector2(0, -16)))
		"tv": _props.append(_add_prop("tv", _player.position + Vector2(24, -6)))


func _step_stage(delta: float) -> void:
	if _stage_from == "":
		return
	var pilhyeon := _player.pilhyeon
	pilhyeon.stage_left -= delta
	if pilhyeon.stage == "" or pilhyeon.stage_left <= 0.0 or not Input.is_action_pressed(_player.riche.key_for("skill_r")):
		_close_stage()
		return
	if pilhyeon.stage == "night":
		for enemy in _seen():
			enemy.ills.night = 0.2
	_stage_tick -= delta
	if _stage_tick > 0.0:
		return
	_stage_tick += 1.0
	_haunt_all(pilhyeon.stage)


## 무대에 선 동안 1초마다
func _haunt_all(id: String) -> void:
	_game.shake(1.5)
	var center := _middle()
	var targets := _in_circle(center, Balance.DOOR_RADIUS) if id == "door" else _seen()
	_game.aimed = targets.size()
	for enemy in targets:
		var at := enemy.position
		match id:
			"back": _add_prop("ghost", at + (at - _player.position).normalized() * 9.0, 0.7)
			"door":
				_play("grasp_dark", at + Vector2(0, -8), at.angle_to_point(center), 0.55)
				if not enemy.is_boss:
					enemy.knockback = at.direction_to(center) * minf(at.distance_to(center) * 4.0, 260.0)
			"night": _play("hat_slash", at + Vector2(0, -10), randf() * TAU, 0.8)
			"tv": _play("static", at + Vector2(0, -10), 0.0, 0.7)
		var pull := enemy.knockback
		var is_down := _hit("tale", enemy, _tale_dice() * Balance.STAGE_RATIO[id], pull if id == "door" else Vector2.ZERO)
		if id == "back" and not is_down:
			_frighten(enemy, Balance.FAKE_FEAR)


func _close_stage() -> void:
	var id := _stage_from
	_stage_from = ""
	_player.pilhyeon.stage = ""
	for prop in _props:
		if is_instance_valid(prop):
			prop.leave()
	_props.clear()
	if id != "tv":
		return
	var spots := _shadows.duplicate() # 터지는 동안 쓰러진 적은 더 일어나지 않는다.
	_shadows.clear()
	for at: Vector2 in spots:
		_play("shadow_burst", at + Vector2(0, -8), 0.0, Balance.TV_RADIUS / 40.0)
		for enemy in _in_circle(at + Vector2(0, -7), Balance.TV_RADIUS):
			_hit("tale", enemy, _tale_dice(), at.direction_to(enemy.position) * 120.0)


# --- 아라야사키 ---

## 장착한 Q나 E 하나를 바치고 앞의 모든 것을 벤다.
func _cast_arayasaki() -> void:
	var pilhyeon := _player.pilhyeon
	pilhyeon.sealed_key = pilhyeon.sealable().pick_random()
	var length := _player.sight()
	_game.note(QUOTE, Color.WHITE)
	_game.flash(Color("050408"), 0.45, 0.8)
	_game.shake(9.0)
	_play("arayasaki", _middle(), _player.facing.angle(), length / 160.0)
	for enemy in _in_front(length, Balance.ARAYA_WIDTH):
		_hit("arayasaki", enemy, _stats.roll_damage("agi") * Balance.ARAYA_POWER, _player.facing * 300.0)
	_player.lose_hp(_player.stats.max_hp() * Balance.ARAYA_COST)


# --- 매 프레임 ---

func _process(delta: float) -> void:
	super(delta)
	_step_knives(delta)
	if not _is_copy and not _player.dead:
		_step_hold(delta)
		_step_shades(delta)
		_step_whisper(delta)
		_step_haunt(delta)
		_step_stage(delta)
	queue_redraw()


func _draw() -> void:
	super()
	for at in _shadows:
		draw_shadow(self, at)
	for knife in _knives:
		Flights.draw_knife(self, knife)
