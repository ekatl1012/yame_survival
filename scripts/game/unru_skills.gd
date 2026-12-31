class_name UnruSkills
extends SkillCaster
## 공운루의 Q/E/R 스킬과 반격, 그리고 가장 악한 자와 달의 표시.

const JADE := Color("8fe6e0")
const GLANCE_LENGTH := 2.4 ## 흘겨본 감각의 직선이 닿는 거리(공격 범위의 배수)
const ARROW_AT := 30.0 ## 가장 악한 자를 가리키는 화살표가 뜨는 거리

var decoy := Fighter.new() ## 숨은 동안 적이 대신 뒤쫓는 자리


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	var unru := _player.unru
	unru.noted.connect(func(text): game.note(text))
	unru.evaded.connect(_on_evaded)
	# 맞는 도중에 되때리지 않도록 한 박자 늦게 부른다.
	unru.countered.connect(_on_countered, CONNECT_DEFERRED)
	unru.bloomed.connect(_on_bloomed)
	unru.turned.connect(_on_turned)
	unru.endured.connect(_on_endured)
	game.danger.evaded.connect(unru.on_evade)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		decoy.free()


# --- 회피와 반격 ---

func _on_evaded() -> void:
	_game.effects.number(_player.position + Vector2(-14, -10), "회피", JADE, 0.6, 24)


## 천이성도: 비스듬히 스치는 검선. SPACE 스킬을 쓴 것으로 세지 않는다.
func _on_countered(attacker: Enemy) -> void:
	if not is_instance_valid(attacker) or attacker not in _game.enemies or _player.dead or _player.is_staggered():
		return
	var strike := _player.techs.strike
	var way := _player.position.direction_to(attacker.position)
	_play("heaven", _middle(), way.angle())
	_play("heaven_hit", attacker.position + Vector2(0, -9), way.angle())
	_game.counter_hit(attacker, _stats.roll_strike(strike) * Balance.COUNTER_POWER * _player.unru.counter_power(), way * 90.0)


## 그림리퍼: 쓰러진 적의 혼불이 나에게 빨려 든다.
func draw_soul(from: Vector2) -> void:
	if _player.techs.passive("reaper") > 0.0:
		_shoot("wisp", _player, func(_target, _way): pass, from + Vector2(0, -12))


# --- 스킬 ---

## 우렁각시: 물결이 차오른다.
func _cast_snail() -> void:
	var center := _middle() + _player.facing * _range() * 0.75
	var radius := _range() * 0.95
	_play("snail", center, 0.0, radius / 46.0)
	for enemy in _in_circle(center, radius):
		enemy.ills.deep_sink = _time(Balance.ILL_TIME)
		_hit("snail", enemy, _stats.roll_damage("pro") * 2 + 10, Vector2.ZERO)


## 퀴네에: 완벽한 은신
func _cast_kynee() -> void:
	_game.unru_skills.hide_player(_time(Balance.HIDE_TIME))


func hide_player(time: float) -> void:
	decoy.position = _player.position
	_player.unru.hidden_left = time
	_game.effects.play_behind(_player.hero.fx("kynee"), _player.position + Vector2(0, -(YellowEye.HEIGHT if _player.hero.costume == YellowEye.ID else HeroSprite.EYE_HEIGHT)))


## 흘겨본 감각: 피했던 공격의 모양을 되살린다.
func _cast_glance() -> void:
	var shape := _player.unru.glance
	var is_mastered := shape in _player.unru.mastered
	var blow := {"rupture": Balance.GLANCE_MASTER_RUPTURE if is_mastered else Balance.GLANCE_RUPTURE}
	var reach := _range()
	var way := _player.facing
	var effects := _game.effects
	var targets: Array[Enemy] = []
	effects.play("glance", _player.position + Vector2(0, -30))
	match shape:
		"line":
			effects.line(_middle(), way, reach * GLANCE_LENGTH, JADE)
			targets = _in_front(reach * GLANCE_LENGTH, Balance.THRUST_HALF_WIDTH)
		"arc":
			effects.play("galla", _middle(), way.angle(), 1.5)
			targets = _game.targets_in_arc(_middle(), way, reach * 1.5)
		"circle":
			var center := _middle() + way * reach * 0.9
			effects.wave(center, reach, JADE)
			targets = _in_circle(center, reach)
		"cells":
			var cell := Board.cell_of(_player.position + way * Board.SKILL_CELL, Board.SKILL_CELL)
			for x in range(-1, 2):
				for y in range(-1, 2):
					effects.wave(Board.center(cell + Vector2i(x, y), Board.SKILL_CELL), Board.SKILL_CELL * 0.5, JADE)
			targets = _game.targets_in(func(at: Vector2): return Board.distance(Board.cell_of(at, Board.SKILL_CELL), cell) <= 1)
		_:
			effects.wave(_middle(), reach * 1.3, JADE)
			effects.wave(_middle(), reach * 0.7, JADE)
			targets = _in_circle(_middle(), reach * 1.3)
	for enemy in targets:
		_hit("glance", enemy, _stats.roll_damage("agi") * 3, way * 120.0, blow)


## 고독의 괴물: 그림자가 앞을 덮친다.
func _cast_monster() -> void:
	var dice := _stats.roll_damage("vit", 2)
	var center := _middle() + _player.facing * _range() * 0.8
	var radius := _range() * 1.1
	_play("monster", center, 0.0, radius / 46.0, false, false)
	_game.shake(5.0)
	var dealt := 0.0
	for enemy in _in_circle(center, radius):
		var before := enemy.hp
		_hit("monster", enemy, dice + Balance.MONSTER_FLAT, _player.facing * 150.0)
		dealt += enemy.lost(before)
	_player.heal(minf(dealt, _stats.max_hp() * Balance.MONSTER_HEAL) * _player.care())
	for stat in ["str", "agi"]:
		_stats.add_boost(stat, roundf(dice * Balance.MONSTER_RAISE))


func _cast_syzygy() -> void:
	_player.unru.bloom()


## 실존: 색이 빠진 뒤 흰 파문이 퍼진다.
func _cast_existence() -> void:
	var stats := _stats
	var radius := _range() * Balance.EXIST_RADIUS
	_game.flash(Color("c8ccd4"), 0.5, 0.6)
	_play("existence", _middle(), 0.0, radius / 60.0)
	_game.shake(6.0)
	var dealt := 0.0
	for enemy in _in_circle(_middle(), radius):
		var before := enemy.hp
		_hit("existence", enemy, stats.roll_damage("pro") * 1.5 + stats.roll_damage("mag") + Balance.EXIST_FLAT, _middle().direction_to(enemy.position) * 200.0)
		dealt += enemy.lost(before)
	_player.heal(minf(dealt, stats.max_hp() * Balance.EXIST_HEAL) * _player.care())


func _on_endured() -> void:
	_game.note(Techs.SKILLS[_player.unru.endured_by].name)
	_game.effects.wave(_middle(), 50.0, Color.WHITE)


func _on_bloomed(on: bool) -> void:
	_game.note("개화" if on else "개화가 풀렸다")
	if on:
		_game.flash(Color("0a1a24"), 0.6, 0.7)
		_play("syzygy", _middle() + Vector2(0, -34))


func _on_turned(is_full: bool) -> void:
	_game.note("망월" if is_full else "삭월")


# --- 표시 ---

func _process(delta: float) -> void:
	super(delta)
	queue_redraw()


func _draw() -> void:
	super()
	if _is_copy:
		return
	var unru := _player.unru
	if is_instance_valid(unru.worst) and not unru.worst.is_unseen():
		_draw_worst(unru.worst)
	if unru.is_blooming:
		draw_moon(self, _player, unru.is_full)


## 가장 악한 자: 보이면 머리 위에 눈을, 보이지 않으면 그쪽을 가리키는 화살표를 그린다.
func _draw_worst(enemy: Enemy) -> void:
	if enemy.position.distance_to(_player.position) <= _player.sight():
		var eye := preload("res://assets/ui/worst_eye.png")
		draw_texture(eye, (enemy.position + Vector2(-eye.get_width() / 2.0, -enemy.height() - 20.0)).round())
		return
	var way := _player.position.direction_to(enemy.position)
	var tip := _middle() + way * (ARROW_AT + 6.0)
	for i in 6:
		var half := way.orthogonal() * i * 0.8
		for at: Vector2 in [tip - way * i + half, tip - way * i - half]:
			draw_rect(Rect2(at.round(), Vector2(2, 2)), JADE)


## 머리 위에 뜬 달
static func draw_moon(on: CanvasItem, who: Player, is_full: bool, lift := 26.0) -> void:
	var moon := preload("res://assets/ui/moon_full.png") if is_full else preload("res://assets/ui/moon_new.png")
	on.draw_texture(moon, (who.position + Vector2(-moon.get_width() / 2.0, -who.hero.height() - lift)).round())
