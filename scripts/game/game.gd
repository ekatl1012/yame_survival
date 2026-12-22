class_name Game
extends Node2D
## 한 판의 진행: 웨이브, 전투, 보상, 사망.

var player := Player.new()
var orbs := XpOrbs.new()
var drops := ItemDrops.new()
var effects := Effects.new()
var enemies: Array[Enemy] = []
var wave := 0
var kills := 0
var elapsed := 0.0
var to_spawn := 0

var _ground := Ground.new()
var _actors := Node2D.new()
var _camera := Camera2D.new()
var _hud := Hud.new()
var _screens := CanvasLayer.new()
var _spawn_timer := 0.0
var _spawn_interval := 1.0
var _wave_running := false
var _sight := 0.0 ## 지금 보이는 반지름
var _sight_material := ShaderMaterial.new()


func _ready() -> void:
	_actors.y_sort_enabled = true
	_actors.add_child(player)
	effects.player = player
	_screens.layer = 10
	_camera.position_smoothing_enabled = true
	_camera.position_smoothing_speed = 10.0
	_camera.position = Vector2(0, -12)
	for node: Node in [_ground, orbs, drops, _actors, effects, _hud, _screens]:
		add_child(node)
	player.add_child(_camera)
	_camera.zoom = Vector2.ONE * Balance.BASE_ZOOM
	player.attacked.connect(_on_attack)
	player.died.connect(_on_death)
	player.staggered.connect(_on_stagger)
	orbs.collected.connect(_on_xp)
	drops.collected.connect(_on_item)
	_add_sight()
	_hud.setup(self)
	_start_wave(1)


func _process(delta: float) -> void:
	if player.dead:
		return
	elapsed += delta
	_ground.follow(player.position)
	_update_sight(delta)
	orbs.step(player.position + Vector2(0, -8), player.stats.pickup_range(), delta)
	drops.step(player.position + Vector2(0, -8), player.stats.pickup_range(), delta)
	_spawn(delta)
	_move_enemies(delta)
	if _wave_running and to_spawn == 0 and enemies.is_empty() and not player.dead:
		_finish_wave()


func _unhandled_input(event: InputEvent) -> void:
	if player.dead or _screens.get_child_count() > 0:
		return
	if event.is_action_pressed("stat_panel"):
		get_viewport().set_input_as_handled()
		open_stats()
	elif event.is_action_pressed("bag"):
		get_viewport().set_input_as_handled()
		open_bag()
	elif event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		open_pause()
	elif event.is_action_pressed("skill_q") or event.is_action_pressed("skill_e") or event.is_action_pressed("skill_r"):
		_hud.notice("스킬은 아직 잠겨 있습니다")


## 시야: 플레이어 둘레의 원 안만 보이고, 밖은 어두워서 적이 보이지 않는다.
func _add_sight() -> void:
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sight_material.shader = preload("res://scripts/game/sight.gdshader")
	shade.material = _sight_material
	var layer := CanvasLayer.new()
	layer.layer = 0
	layer.add_child(shade)
	add_child(layer)


func _update_sight(delta: float) -> void:
	_sight = lerpf(_sight, player.sight(), minf(delta * 6.0, 1.0))
	var view := get_viewport_rect().size
	var center := player.get_global_transform_with_canvas() * Vector2(0, -10)
	_sight_material.set_shader_parameter("center", center / view)
	_sight_material.set_shader_parameter("view", view)
	_sight_material.set_shader_parameter("radius", _sight * Balance.BASE_ZOOM)
	for enemy in enemies:
		var distance := enemy.position.distance_to(player.position)
		enemy.modulate.a = 1.0 - smoothstep(_sight - 8.0, _sight + 6.0, distance)


# --- 웨이브 ---

func _start_wave(number: int) -> void:
	wave = number
	to_spawn = Balance.enemy_count(wave)
	_spawn_interval = Balance.SPAWN_DURATION / to_spawn
	_spawn_timer = 1.0
	_wave_running = true
	_hud.banner("WAVE %d" % wave)


func _spawn(delta: float) -> void:
	if to_spawn == 0:
		return
	_spawn_timer -= delta
	while _spawn_timer <= 0.0 and to_spawn > 0 and enemies.size() < Balance.MAX_ALIVE:
		_spawn_timer += _spawn_interval
		to_spawn -= 1
		var enemy := Dog.new(wave)
		enemy.position = _edge_position()
		enemies.append(enemy)
		_actors.add_child(enemy)
	_spawn_timer = maxf(_spawn_timer, 0.0)


func _view_radius() -> float:
	return get_viewport_rect().size.length() / 2.0 / Balance.BASE_ZOOM


## 화면 바로 바깥의 무작위 위치
func _edge_position() -> Vector2:
	return player.position + Vector2.from_angle(randf() * TAU) * (_view_radius() + 20.0)


func _move_enemies(delta: float) -> void:
	# 너무 멀어진 적는 화면 근처로 옮겨 웨이브가 늘어지지 않게 한다.
	var limit := _view_radius() * 1.6
	for enemy in enemies:
		enemy.chase(player, delta)
		if player.dead:
			return
		if enemy.position.distance_to(player.position) > limit:
			enemy.position = _edge_position()
	# 서로 겹치지 않게 밀어낸다.
	for i in enemies.size():
		var a := enemies[i]
		for j in range(i + 1, enemies.size()):
			var gap := enemies[j].position - a.position
			var d2 := gap.length_squared()
			if d2 < 4.0 * Enemy.RADIUS * Enemy.RADIUS and d2 > 0.001:
				var d := sqrt(d2)
				var push := gap / d * (2.0 * Enemy.RADIUS - d) * minf(delta * 12.0, 0.5)
				a.position -= push
				enemies[j].position += push


func _finish_wave() -> void:
	_wave_running = false
	player.heal(player.stats.max_hp() * Balance.WAVE_HEAL_RATIO)
	_hud.banner("WAVE %d 클리어" % wave, "체력 30% 회복")
	await get_tree().create_timer(1.4, false).timeout
	var cards := CardScreen.new()
	cards.chosen.connect(_on_card)
	_open(cards)


func _on_card(card: Dictionary) -> void:
	player.change_stats(player.stats.add_card.bind(card))
	if player.stats.can_invest():
		open_stats().tree_exited.connect(_next_wave)
	else:
		_next_wave()


func _next_wave() -> void:
	if is_inside_tree():
		_start_wave(wave + 1)


# --- 전투 ---

func _on_attack(origin: Vector2, direction: Vector2) -> void:
	var reach := player.stats.attack_range()
	effects.slash(origin, direction, reach)
	for i in range(enemies.size() - 1, -1, -1):
		var enemy := enemies[i]
		var offset := enemy.position + Vector2(0, -7) - origin
		var distance := offset.length()
		if distance > reach + Enemy.RADIUS:
			continue
		# 바로 붙은 적은 각도와 상관없이 맞는다.
		if distance > Enemy.RADIUS and absf(direction.angle_to(offset)) > deg_to_rad(Balance.ATTACK_HALF_ANGLE):
			continue
		var damage := player.stats.attack()
		effects.number(enemy.position, str(roundi(damage)), Color("fff3d6"))
		if enemy.hit(damage, direction * 170.0):
			kills += 1
			orbs.drop(enemy.position, enemy.xp)
			if randf() < Items.DROP_CHANCE:
				drops.drop(enemy.position, Items.roll())
			enemies.remove_at(i)
			enemy.queue_free()


func _on_xp(amount: int) -> void:
	var gained := player.stats.add_xp(amount)
	if gained > 0:
		effects.number(player.position + Vector2(0, -16), "LEVEL UP", UiKit.GOLD)
		_hud.notice("레벨 업! 스탯 포인트 +%d" % (gained * Balance.POINTS_PER_LEVEL))


func _on_item(item: Dictionary) -> void:
	player.inventory.add(item)
	_hud.item_toast(item)


func _on_stagger() -> void:
	effects.number(player.position + Vector2(0, -16), "흐트러짐", UiKit.GOLD)


func _on_death() -> void:
	_wave_running = false
	_hud.visible = false
	await get_tree().create_timer(1.0).timeout
	_open(DeathScreen.new(make_record()))


# --- 화면 ---

func open_stats() -> StatScreen:
	var screen := StatScreen.new(player)
	_open(screen)
	return screen


func open_bag() -> void:
	_open(BagScreen.new(player.inventory))


func open_pause() -> void:
	_open(PauseScreen.new())


## 화면을 띄우는 동안 게임을 멈춘다.
func _open(screen: Control) -> void:
	get_tree().paused = true
	screen.process_mode = Node.PROCESS_MODE_ALWAYS
	_hud.visible = false
	screen.tree_exiting.connect(func():
		get_tree().paused = false
		_hud.visible = not player.dead)
	_screens.add_child(screen)


func make_record() -> Dictionary:
	var s := player.stats
	return {
		"date": Time.get_datetime_string_from_system(false, true).left(16),
		"wave": wave,
		"level": s.level,
		"kills": kills,
		"time": int(elapsed),
		"stats": s.values.duplicate(),
		"cards": s.cards.duplicate(),
		"look": SaveData.look.duplicate(),
	}
