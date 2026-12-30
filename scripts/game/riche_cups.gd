class_name RicheCups
extends Node2D
## 보스 리케의 열쇠 구멍 야바위: 화면이 검어지고 열쇠 구멍들이 뒤섞인다. 어둠과 구멍은 저마다 자기 화면에서 그린다.

const SHADE := preload("res://scripts/game/riche_cups.gdshader")
const HOLE := preload("res://assets/effects/ric_keyhole.png")
const KEY := preload("res://assets/ui/ric_real_key.png")
const RED := Color("c43a2e")
const FOLLOW := 30.0
const LIT := 24.0 ## 내 둘레에 비치는 자리의 반지름
const MOST := 8

var _boss: BossRiche
var _player: Player
var _coop: Coop ## 혼자면 null
var _unseen: Array = [] ## 어둠 동안 숨긴 다른 사람과 그 소환수
var _holes: Array = []
var _dark := 0.0
var _shade := Node2D.new()
var _top := Node2D.new()


func _init(boss: BossRiche, player: Player, coop: Coop = null) -> void:
	_boss = boss
	_player = player
	_coop = coop
	_shade.material = ShaderMaterial.new()
	_shade.material.shader = SHADE
	_shade.draw.connect(_draw_shade)
	_top.draw.connect(_draw_top)
	add_child(_shade)
	add_child(_top)
	visible = false


func _process(delta: float) -> void:
	if not is_instance_valid(_boss):
		_player.riche.is_dark = false
		_show_others()
		queue_free()
		return
	var is_on := _boss.phase != BossRiche.Cups.NONE and not _boss.holes.is_empty()
	_player.riche.is_dark = is_on
	if is_on:
		_hide_others()
	else:
		_show_others()
	_dark = move_toward(_dark, 1.0 if is_on else 0.0, delta * 5.0)
	visible = _dark > 0.0
	if not visible:
		_holes.clear()
		return
	if is_on:
		if _holes.size() != _boss.holes.size():
			_holes = _boss.holes.duplicate()
		for i in _holes.size():
			_holes[i] = _holes[i].lerp(_boss.holes[i], 1.0 - exp(-delta * FOLLOW))
	var spots := PackedVector2Array()
	var me := _eye()
	if not me.dead:
		spots.append(me.position + Vector2(0, -12))
	var paint: ShaderMaterial = _shade.material
	paint.set_shader_parameter("count", spots.size())
	spots.resize(MOST)
	paint.set_shader_parameter("people", spots)
	paint.set_shader_parameter("lit", LIT)
	_shade.queue_redraw()
	_top.queue_redraw()


## 이 화면의 주인. 쓰러져 관전하는 중이면 보고 있는 사람
func _eye() -> Player:
	return _coop.eye() if _coop else _player


## 다인전에서는 저마다 자기 화면에 자기만 보인다.
func _hide_others() -> void:
	if _coop == null:
		return
	var eye := _eye()
	if eye in _unseen: # 관전하는 사람이 바뀌었다.
		_show_others()
	for other: RemotePlayer in _coop.others.values():
		if other != eye:
			for one: Node2D in [other] + other.allies:
				if is_instance_valid(one) and one.visible:
					one.visible = false
					_unseen.append(one)


## 내가 숨긴 것만 되돌린다. 다른 까닭으로 숨은 사람은 그대로 둔다.
func _show_others() -> void:
	for one in _unseen:
		if is_instance_valid(one):
			one.visible = true
	_unseen.clear()


## 고를 때가 되면 어둠이 점점 붉어진다. 다 붉어지면 공격이 떨어진다.
func _draw_shade() -> void:
	var color := Color.BLACK
	if _boss.phase == BossRiche.Cups.PICK:
		color = Color.BLACK.lerp(RED, 0.15 + 0.5 * (1.0 - clampf(_boss.phase_left / _boss.phase_total, 0.0, 1.0)))
	_shade.draw_rect(Rect2(_player.position - Vector2(1500, 1500), Vector2(3000, 3000)), Color(color, _dark))


func _draw_top() -> void:
	var phase := _boss.phase
	if phase == BossRiche.Cups.NONE:
		return
	for i in _holes.size():
		var at: Vector2 = _holes[i].round()
		var is_real: bool = i == _boss.real
		var is_shown := is_real and phase in [BossRiche.Cups.SHOW, BossRiche.Cups.OPEN]
		_disc(at, Balance.RIC_BOSS_CUP_RADIUS, Color(Riche.LIGHT, 0.7))
		_disc(at, Balance.RIC_BOSS_CUP_RADIUS - 2.0, Color("3a2a12") if is_shown else Color("17120c"))
		_top.draw_texture(HOLE, (at - HOLE.get_size() / 2.0).round())
		if is_shown:
			# 처음에는 구멍 위에 떠 있다가 마지막에 안으로 들어간다.
			var high := 26.0 * clampf(_boss.phase_left / 0.35, 0.0, 1.0) if phase == BossRiche.Cups.SHOW else 0.0
			_top.draw_texture_rect(ItemDrops.GLOW, Rect2(at - Vector2(20, 20 + high), Vector2(40, 40)), false, Color(Riche.LIGHT, 0.8))
			_top.draw_texture(KEY, (at - KEY.get_size() / 2.0 - Vector2(0, high)).round())
	var text := "열쇠가 든 구멍을 지켜보세요" if phase == BossRiche.Cups.SHOW else "열쇠가 든 구멍 안으로!" if phase == BossRiche.Cups.PICK else ""
	if text != "":
		var wide := UiKit.BOLD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		_top.draw_set_transform((_boss.middle + Vector2(-wide / 4.0, 3)).round(), 0.0, Vector2(0.5, 0.5))
		_top.draw_string_outline(UiKit.BOLD, Vector2.ZERO, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 6, UiKit.NIGHT)
		_top.draw_string(UiKit.BOLD, Vector2.ZERO, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Riche.LIGHT)
		_top.draw_set_transform(Vector2.ZERO)


## 도트로 끊어 그린 원
func _disc(at: Vector2, radius: float, color: Color) -> void:
	for y in range(-int(radius), int(radius) + 1):
		var half := floorf(sqrt(maxf(radius * radius - y * y, 0.0)))
		_top.draw_rect(Rect2(at + Vector2(-half, y), Vector2(half * 2.0 + 1.0, 1)), color)
