class_name ClearView
extends Node2D
## 몹이 많을 때 내 캐릭터와 붉은 자리가 묻히지 않게 한다.
## 캐릭터는 밝은 외곽선을 두르고 몹과 연출보다 위에 보이고, 곁에서 붉은 자리를 가린 몹은 옅어져 바닥의 예고가 드러난다.

const CROWD := 12 ## 시야 안의 몹이 이만큼이면 붐비는 것으로 본다.
const COVERS := 2 ## 몹이 적어도 이만큼이 몸을 가리면 캐릭터를 위로 올려 보인다.
const SHOW_TIME := 0.2
const FAINT := 0.18 ## 바로 곁에서 붉은 자리를 가린 몹의 짙기
const NEAR := 55.0 ## 이 안의 몹은 FAINT까지, 여기서 FAR까지는 멀수록 덜 옅어진다.
const FAR := 105.0
const SIDES: Array[Vector2] = [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]
const FADE_TIME := 0.15
const TURNS := 4 ## 몹을 이만큼으로 나누어 돌아가며 본다.

var is_crowded := false

var _player: Player
var _enemies: Array[Enemy]
var _danger: Danger
var _layers: Array[Node2D] = [] ## 외곽선 넷과, 그 위의 몸
var _shown := 0.0
var _turn := 0


func _init(player: Player, enemies: Array[Enemy], danger: Danger) -> void:
	_player = player
	_enemies = enemies
	_danger = danger
	show_behind_parent = true # 피해량 숫자는 이 위에 보인다.
	visible = false
	material = ShaderMaterial.new()
	material.shader = preload("res://scripts/game/clear_view.gdshader")
	for side: Vector2 in SIDES + [Vector2.ZERO]:
		var layer := Node2D.new()
		layer.position = side
		layer.use_parent_material = side != Vector2.ZERO
		add_child(layer)
		_layers.append(layer)


func step(delta: float) -> void:
	var seen := 0
	var covers := 0
	for enemy in _enemies:
		if enemy.is_thing or enemy.modulate.a < 0.5 or enemy.is_unseen():
			continue
		seen += 1
		if enemy.position.y > _player.position.y and enemy.position.y - enemy.height() < _player.position.y - 8.0 and absf(enemy.position.x - _player.position.x) < 18.0:
			covers += 1
	is_crowded = seen >= CROWD
	_danger.is_crowded = is_crowded
	_fade_mobs(delta)
	var wanted := (is_crowded or covers >= COVERS) and not _player.dead and _player.is_visible_in_tree()
	_shown = move_toward(_shown, 1.0 if wanted else 0.0, delta / SHOW_TIME)
	visible = _shown > 0.0
	if visible:
		_copy()


## 캐릭터의 몸이 차지하는 자리
func body_rect() -> Rect2:
	return Rect2(_player.position + Vector2(-12.0, -_player.hero.height()), Vector2(24.0, _player.hero.height()))


## 붉은 자리에 발이나 몸이 걸친 몹을 옅게 한다. 보스와 다른 사람은 그대로 둔다.
func _fade_mobs(delta: float) -> void:
	_turn = (_turn + 1) % TURNS
	for i in range(_turn, _enemies.size(), TURNS):
		var enemy := _enemies[i]
		if enemy.is_boss or enemy.is_thing or enemy is Rival:
			continue
		var gap := enemy.position.distance_to(_player.position)
		var is_over := is_crowded and gap < FAR and (_danger.threatens(enemy.position) or _danger.threatens(enemy.position - Vector2(0, enemy.height() * 0.5)))
		var depth := lerpf(FAINT, 1.0, smoothstep(NEAR, FAR, gap)) if is_over else 1.0
		for s in enemy.figure():
			s.self_modulate.a = move_toward(s.self_modulate.a, depth, delta * TURNS / FADE_TIME)


## 캐릭터의 겹들을 같은 자리에 한 번 더 그린다.
func _copy() -> void:
	get_parent().move_child(self, -1) # 연출보다 나중에 그린다.
	modulate.a = _shown * _player.hero.modulate.a
	var into := global_transform.affine_inverse()
	var parts: Array[Sprite2D] = []
	for node: Node in _player.hero.find_children("*", "Sprite2D", true, false):
		if node.texture and node.is_visible_in_tree():
			parts.append(node)
	for layer in _layers:
		for i in maxi(parts.size(), layer.get_child_count()):
			if i == layer.get_child_count():
				var fresh := Sprite2D.new()
				fresh.use_parent_material = layer.use_parent_material
				layer.add_child(fresh)
			var c: Sprite2D = layer.get_child(i)
			c.visible = i < parts.size()
			if c.visible:
				_match(c, parts[i], into)


static func _match(c: Sprite2D, s: Sprite2D, into: Transform2D) -> void:
	if c.texture != s.texture:
		c.texture = s.texture
	c.hframes = s.hframes
	c.vframes = s.vframes
	c.frame = s.frame
	c.offset = s.offset
	c.flip_h = s.flip_h
	c.flip_v = s.flip_v
	c.modulate = s.modulate
	c.self_modulate = s.self_modulate
	c.transform = into * s.global_transform
	if not c.use_parent_material:
		c.material = s.material
