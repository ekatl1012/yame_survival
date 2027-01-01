class_name YehyeonLooks
extends Node2D
## 이예현이 두른 불길: 심판의 시간은 발밑의 흰 불꽃, 도살의 시간은 진홍 불꽃, 강림은 등 뒤의 불꽃 날개. 보스도 함께 쓴다.

const WINGS := "res://assets/effects/yeh_wings.png"
const WHITE := "res://assets/effects/yeh_aura_w.png"
const JUDGE_FIRE := "res://assets/effects/jdg_aura_w.png" ## [ 광기의 심판자 ]의 발밑 불꽃
const RED := "res://assets/effects/yeh_aura_r.png"
const WING_FRAMES := 12
const AURA_FRAMES := 8
const SHOULDER := Vector2(72, 80) ## 날개 그림에서 발이 놓이는 곳
const FOOT := Vector2(28, 33)

var is_behind := true ## 등이 보이는 쪽을 볼 때는 날개가 몸을 덮는다.

var costume := "" ## 입고 있는 스킨. [ 광기의 심판자 ]는 등에 제 날개가 있어 불꽃 날개를 겹치지 않는다.

var _time := 0.0
var _wings := _part(WING_FRAMES, SHOULDER)
var _white := _part(AURA_FRAMES, FOOT)
var _red := _part(AURA_FRAMES, FOOT)


func _init() -> void:
	z_index = Effects.BEHIND
	for part in [_wings, _white, _red]:
		add_child(part)


func _part(frames: int, foot: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.hframes = frames
	s.centered = false
	s.offset = -foot
	s.visible = false
	return s


func show_state(delta: float, is_judging: bool, is_slaying: bool, has_wings: bool) -> void:
	_time += delta
	_white.visible = is_judging
	_red.visible = is_slaying or has_wings
	_wings.visible = has_wings and costume != Yehyeon.JUDGE
	for part: Array in [[_white, WHITE], [_red, RED], [_wings, WINGS]]: # 처음 두를 때 불러온다.
		if part[0].visible and not part[0].texture:
			part[0].texture = load(part[1])
	if _white.visible:
		_white.texture = load(JUDGE_FIRE if costume == Yehyeon.JUDGE else WHITE)
	_wings.z_index = 0 if is_behind else -Effects.BEHIND
	_wings.frame = int(_time * 12.0) % WING_FRAMES
	_white.frame = int(_time * 10.0) % AURA_FRAMES
	_red.frame = int(_time * 10.0) % AURA_FRAMES
