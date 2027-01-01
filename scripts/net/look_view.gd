class_name LookView
extends Node2D
## 다인전에서 다른 사람 하나가 몸에 두르거나 바닥에 남긴 것을 그린다. 내용은 LookLink가 받아 넘긴다.

const FOLLOW := 12.0
const SHADE_TIME := 1.2 ## 따라 쓴 분신이 사라지기까지(초)

var _who: RemotePlayer
var _game: Game
var _looks := {}
var _time := 0.0
var _drawn := false
var _iron := IronFloor.new()
var _fire := DabiFire.new()
var _flames := YehyeonLooks.new()
var _dye := SilaSkills.make_aura()
var _parry := MableSkills.make_glow()
var _shard := TimjeSkills.make_aura()
var _moon: MoonFloor
var _do: RemoteDo
var _shades: Array[HeroSprite] = []
var _echoed := -1
var _props := {} ## 번호 -> TaleProp
var _prop_goals := {}


func _init(who: RemotePlayer, game: Game) -> void:
	_who = who
	_game = game
	z_index = 1
	for node: Node in [_iron, _fire, _flames, _dye, _parry, _shard]:
		add_child(node)


func take(looks: Dictionary, lefts: Dictionary, sent: int, late: float) -> void:
	_looks = looks
	_take_iron(lefts)
	_fire.steps.clear()
	var steps: PackedVector2Array = looks.get("steps", PackedVector2Array())
	for i in steps.size():
		_fire.steps.append({"at": steps[i], "left": lefts.steps[i]})
	_fire.seas.clear()
	for sea: Array in looks.get("seas", []):
		_fire.seas.append({"at": sea[0], "radius": sea[1], "whole": sea[2], "left": lefts.seas[_fire.seas.size()]})
	_take_props(looks.get("props", []))
	if not looks.has("do"):
		if _do:
			_do.queue_free()
			_do = null
		return
	if _do == null:
		_do = RemoteDo.new(looks.do)
		_game.add_actor(_do)
	_do.take(looks.do, sent, late)


func _take_iron(lefts: Dictionary) -> void:
	var was := _iron.shards
	_iron.shards = []
	var kinds: PackedByteArray = _looks.get("shards", PackedByteArray())
	for i in kinds.size():
		var at: Vector2 = _looks.spots[i] if _looks.has("spots") else was[i].at if i < was.size() else _who.position
		_iron.shards.append({"at": at, "look": kinds[i], "left": lefts.shards[i]})
	_iron.wires.clear()
	var ends: PackedVector2Array = _looks.get("wires", PackedVector2Array())
	for i in range(0, ends.size() - 1, 2):
		_iron.wires.append(ends.slice(i, i + 2))
	_iron.clouds.clear()
	for cloud: Array in _looks.get("clouds", []):
		_iron.clouds.append({"at": cloud[0], "radius": cloud[1], "left": lefts.clouds[_iron.clouds.size()]})


func _take_props(rows: Array) -> void:
	var here := {}
	for row: Array in rows:
		if not TaleProp.SHEETS.has(row[1]):
			continue
		here[row[0]] = true
		if not _props.has(row[0]):
			_props[row[0]] = TaleProp.new(row[1], row[2])
			_game.add_actor(_props[row[0]])
		_prop_goals[row[0]] = row[2]
		_props[row[0]].flip_h = row[4]
		if row[3] >= 0:
			_props[row[0]].act(row[3])
	for id: int in _props.keys():
		if not here.has(id):
			_props[id].leave()
			_props.erase(id)
			_prop_goals.erase(id)


## 그 사람이 나갔다.
func leave() -> void:
	take({}, {}, 0, 0.0)
	for shade in _shades:
		shade.queue_free()
	if is_instance_valid(_moon):
		_moon.queue_free()
	queue_free()


func _process(delta: float) -> void:
	_time += delta
	# 쓰러졌거나 보이지 않는 사람의 몸에는 아무것도 두르지 않는다.
	var is_seen := not _who.dead and _who.visible and not (_who.is_hidden() and Party.now.are_foes(Party.now.me(), _who.id))
	_step_floor(delta)
	_step_body(delta, is_seen)
	_step_shades(delta, is_seen)
	for id: int in _props:
		_props[id].position = _props[id].position.lerp(_prop_goals[id], 1.0 - exp(-delta * FOLLOW))
	self_modulate.a = _who.hero.modulate.a if is_seen else 0.0
	var busy := not _looks.is_empty()
	if busy or _drawn:
		queue_redraw()
	_drawn = busy


func _step_floor(delta: float) -> void:
	for one in _iron.shards + _iron.clouds: # 주인이 치웠다고 할 때까지는 남겨 둔다.
		one.left = maxf(one.left - delta, 0.05)
	if not _looks.has("silver"):
		return
	var count := _iron.shards.size()
	for i in count:
		var goal := _who.position + Vector2.from_angle(_time * 3.2 + TAU * i / count) * Balance.SILVER_RADIUS * Vector2(1.0, 0.85)
		_iron.shards[i].at = _iron.shards[i].at.move_toward(goal, 420.0 * delta)


func _step_body(delta: float, is_seen: bool) -> void:
	var hero := _who.hero
	hero.set_glow(_looks.get("glow", 0.0))
	hero.set_peel(clampi(_looks.get("peel", 0), 0, HeroSprite.PEELED.size() - 1))
	hero.set_ringing(_looks.has("ringing"))
	_flames.position = _who.position
	_flames.is_behind = _who.facing != Vector2.UP
	_flames.costume = hero.costume
	_flames.show_state(delta, is_seen and _looks.has("judge"), is_seen and _looks.has("slay"), is_seen and _looks.has("advent"))
	_dye.visible = is_seen and _looks.has("dye")
	if _dye.visible:
		SilaSkills.wrap_aura(_dye, _who)
	_parry.visible = is_seen and _looks.has("parry")
	_parry.position = _who.position
	_parry.frame = int(_time * 10.0) % MableSkills.GLOW_FRAMES
	_shard.visible = is_seen and _looks.has("timje")
	if _shard.visible:
		_shard.position = _who.position
		_shard.texture = load("res://assets/effects/%s.png" % hero.fx("tj_aura"))
		_shard.frame = int(_time * 10.0) % TimjeSkills.AURA_FRAMES
	for part: Node2D in [_flames, _dye, _parry, _shard]:
		part.modulate.a = hero.modulate.a
	if is_seen and _looks.has("moon") and not is_instance_valid(_moon):
		_moon = MoonFloor.new(_who)
		_moon.is_kept = func() -> bool: return _looks.has("moon") and _who.visible
		_game.add_child(_moon)


func _step_shades(delta: float, is_seen: bool) -> void:
	var told: Array = _looks.get("shades", [0, maxi(_echoed, 0), ""])
	if _echoed >= 0 and told[1] > _echoed and not _shades.is_empty():
		var shade: HeroSprite = _shades.pop_front()
		shade.strike()
		shade.act(told[2])
		_let_go(shade)
	_echoed = told[1]
	var count: int = clampi(told[0], 0, PilhyeonSkills.SHADE_SPOTS.size()) if is_seen else 0
	while _shades.size() > count:
		_let_go(_shades.pop_back(), 0.3)
	while _shades.size() < count:
		var shade := HeroSprite.new()
		shade.set_look(Party.now.members[_who.id].look)
		shade.follow(_who.hero.lent())
		shade.set_equipment(_who.gear[0], _who.gear[1])
		shade.modulate = PilhyeonSkills.SHADE_TINT
		shade.position = _who.position
		_shades.append(shade)
		_game.add_actor(shade)
	for i in _shades.size():
		_shades[i].position = _shades[i].position.lerp(_who.position + PilhyeonSkills.SHADE_SPOTS[i], minf(delta * 9.0, 1.0))
		_shades[i].animate(_who.facing, false, delta, 0.0)


## 분신이 동작을 마저 보이고 흐려진다.
func _let_go(shade: HeroSprite, time := SHADE_TIME) -> void:
	var way := _who.facing
	var tween := shade.create_tween()
	tween.tween_method(func(_part: float): shade.animate(way, false, shade.get_process_delta_time(), 0.0), 0.0, 1.0, time)
	tween.parallel().tween_property(shade, "modulate:a", 0.0, 0.3).set_delay(time - 0.3)
	tween.tween_callback(shade.queue_free)


func _draw() -> void:
	for at: Vector2 in _looks.get("shadows", PackedVector2Array()):
		PilhyeonSkills.draw_shadow(self, at)
	var at := _who.position
	if _looks.has("gale"):
		TaehyeonSkills.draw_gale(self, at, _time, _who.hero.costume == Taehyeon.HELL)
	if _looks.has("ring"):
		JinyeongSkills.draw_ring(self, at, _time, 15.0 if _looks.has("giant") else 9.0, _looks.has("giant"))
	if _looks.has("hook"):
		var enemy := _game.coop.enemy_of(_looks.hook)
		if enemy and not enemy.is_unseen():
			RemielSkills.draw_chain(self, at + Vector2(0, -9), enemy.position + Vector2(0, -9))
	if _looks.has("ward"):
		Effects.draw_ward(self, at.round() + Vector2(0, -11))
	if _looks.has("spirit"):
		DamyeonSkills.draw_spirit(self, (at + DamyeonSkills.spirit_spot(_time)).round(), _time)
	if _looks.has("bloom"):
		UnruSkills.draw_moon(self, _who, _looks.has("full"), 42.0) # 이름표에 가리지 않게 더 높이 띄운다.
	var spears: Array = _looks.get("spears", [])
	for i in spears.size():
		SirenSkills.draw_spear(self, at + SirenSkills.spear_spot(i, spears.size(), _time), i, _time, spears[i])
