class_name BossIeum
extends OfficeBoss
## 이음: 악장이 넘어갈 때마다 무대 전체에 정해진 무늬로 공격이 떨어진다.

const MOVEMENT_INTERVAL := 8.0
const MOVEMENT_INTERVAL_SECOND := 6.0
const AIM_TIME := 1.0
const LANE := 48.0
const SAFE_RADIUS := 34.0
const SAFE_REACH := 80.0

var _movement := 0
var _movement_wait := MOVEMENT_INTERVAL
var _aiming := 0.0
var _sight_line := Node2D.new()


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	_skills = [_gold, _crossing, _bullet, _carry]
	_sight_line.top_level = true
	_sight_line.z_index = 1
	_sight_line.draw.connect(_draw_aim)
	add_child(_sight_line)


func status() -> String:
	return "%d악장" % _movement if _movement > 0 else ""


func status_icon() -> String:
	return "movement"


func _passive_step(delta: float) -> void:
	_movement_wait -= delta
	if _aiming > 0.0:
		_aiming -= delta
		_busy = 0.1
		if _aiming <= 0.0:
			_fire()
	_sight_line.queue_redraw()


func _use_gimmick() -> bool:
	if _movement_wait > 0.0:
		return false
	_movement_wait = MOVEMENT_INTERVAL_SECOND if second else MOVEMENT_INTERVAL
	_movement = _movement % 4 + 1
	noted.emit("%d악장" % _movement if _movement < 4 else "피날레")
	match _movement:
		1: _stripes(Vector2.RIGHT)
		2: _stripes(Vector2.DOWN)
		3: _circles()
		4: _finale()
	return true


## 한 줄 걸러 한 줄씩 붉어지고, 이어서 나머지 줄이 붉어진다. step_way는 줄이 늘어서는 방향.
func _stripes(step_way: Vector2) -> void:
	var along := step_way.orthogonal().abs()
	for turn in 2:
		_after(turn * 1.0, func():
			for i in range(turn, int(_area.size.x / LANE), 2):
				var from := _area.position + step_way * (i + 0.5) * LANE
				var to := from + along * _area.size.x
				_warn(DangerShape.line(from, to, LANE / 2.0), 1.0, 2.0,
						func(): _effects.line(from, along, _area.size.x, Color("f2c23c"))))


func _circles() -> void:
	for turn in 2:
		_after(turn * 1.0, func():
			for y in 4:
				for x in 4:
					if (x + y) % 2 != turn:
						continue
					var at := _area.position + (Vector2(x, y) + Vector2(0.5, 0.5)) * _area.size / 4.0
					_warn_circle(at, 46.0, 1.0, 2.0, func(): _effects.wave(at, 46.0, Color("f2c23c"))))


func _finale() -> void:
	var inner := _area.grow(-SAFE_RADIUS)
	var safe := (_player.position + Vector2.from_angle(randf() * TAU) * randf_range(40.0, SAFE_REACH)).clamp(inner.position, inner.end)
	_warn(DangerShape.outside(_area, safe, SAFE_RADIUS), 2.5, 5.0, func(): _effects.play("finale", _area.get_center(), 0.0, 1.5))


func _gold() -> void:
	var way := _aim()
	_warn(DangerShape.arc(position, way, 90.0, deg_to_rad(56)), 0.5, 2.0, func(): _effects.play("gold", position + CHEST, way.angle(), 1.9))


func _crossing() -> void:
	var from := position
	var way := _aim()
	var at := from + way * maxf(from.distance_to(_player.position), 60.0)
	for side in [-1.0, 1.0]:
		var ray: Vector2 = way.rotated(side * PI / 4)
		_warn(DangerShape.line(at - ray * 120.0, at + ray * 120.0, 13.0), 0.7, 2.0,
				func(): _effects.fly("crossing", at - ray * 120.0, ray, 240.0, 0.3))


func _bullet() -> void:
	_aiming = AIM_TIME


func _fire() -> void:
	var from := position + _aim() * 10.0
	var to := _across(from, _aim())[1]
	_warn(DangerShape.line(from, to, 8.0), 0.6, 3.0, func():
		_effects.line(from, from.direction_to(to), from.distance_to(to), Color("ffe08a"))
		_effects.play("carry_hit", to))


func _carry() -> void:
	var turn := randf() * TAU
	for i in 3:
		var at := _player.position + Vector2.from_angle(turn + TAU * i / 3.0) * 34.0
		_warn_circle(at, 32.0, 0.9, 2.5, func(): _effects.play("carry_hit", at, 0.0, 1.6))


func _stop() -> void:
	super()
	_aiming = 0.0
	_sight_line.queue_redraw()


func _draw_aim() -> void:
	if _aiming <= 0.0:
		return
	var from := position + CHEST
	var to := _player.position + Vector2(0, -9)
	var count := int(from.distance_to(to) / 6.0)
	for i in count:
		_sight_line.draw_rect(Rect2(from.lerp(to, i / float(count)).round(), Vector2(2, 2) if i % 2 else Vector2.ONE), Color("f2cf5c"))
