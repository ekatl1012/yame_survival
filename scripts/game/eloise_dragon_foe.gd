class_name EloiseDragonFoe
extends Enemy
## 보스 엘로이즈가 부른 것. form은 곁에서 싸우는 드래고네트, rite는 재합성 의식의 드래고네트, drake는 드레이크.
## 드래고네트는 에코 보이스로 밀어내고, 드레이크는 폭음파와 응전으로 공격한다.

signal played(sheet: String, at: Vector2, angle: float, size: float)
signal shaken(power: float)

enum Act { NONE, ECHO, BOOM, RUSH, DASH, GUARD }
const ROW := {Act.ECHO: 0, Act.BOOM: 0, Act.RUSH: 1, Act.DASH: 1, Act.GUARD: 2}
const ECHO_DRAWN := 60.0
const DASH_TIME := 0.22

var master: BossEloise
var kind := "form"
var look := "dragonet"

var _act := Act.NONE
var _passed := 0.0
var _long := 1.0 ## 지금 동작이 닿기까지의 시간
var _wait := 1.0
var _time := randf() * 3.0
var _rushes := 0 ## 이어서 남은 응전
var _to := Vector2.ZERO
var _from := Vector2.ZERO
var _last := Act.RUSH


## master는 방장만 안다. 다른 화면에서는 체력과 모습을 방장이 알려 준다.
func _init(new_kind: String, boss: BossEloise = null) -> void:
	kind = new_kind
	look = "drake" if kind == "drake" else "dragonet"
	master = boss
	var share: float = {"form": Balance.ELBOSS_THIRD, "rite": Balance.ELBOSS_RITE_HP, "drake": Balance.ELBOSS_DRAKE_HP}[kind]
	var power := 1.0 if kind == "drake" else Balance.ELBOSS_THIRD
	super({"hp": boss.max_hp * share if boss else 1.0, "damage": boss.damage * power if boss else 0.0, "speed": 0.0, "xp": 0}, EloiseDragon.SHEETS[look], EloiseDragon.COLUMNS)
	EloiseDragon.dress(_sprite, look)
	if kind == "drake":
		get_child(0).scale = Vector2.ONE * 2.6
	is_thing = true
	is_spawn = true
	on_board = true
	always_seen = true
	is_huge = kind == "drake"


func height() -> float:
	return 112.0 if kind == "drake" else 44.0


## 드레이크는 몸이 커서 목과 꼬리까지 맞는다.
func body() -> Array[Vector2]:
	if kind == "drake":
		return [position + Vector2(0, -8), position + Vector2(-28, -16), position + Vector2(28, -16), position + Vector2(0, -44), position + Vector2(14 if not _sprite.flip_h else -14, -68)]
	return [position + Vector2(0, -7), position + Vector2(0, -24)]


func hit(amount: float, _push: Vector2) -> bool:
	return super(amount, Vector2.ZERO)


func _draw() -> void:
	EloiseDragon.draw_bar(self, look, hp / max_hp, UiKit.HP)


func chase(target: Fighter, delta: float) -> void:
	knockback = Vector2.ZERO
	queue_redraw()
	if not is_instance_valid(master) or master.hp <= 0.0:
		gone = true
		return
	_time += delta
	if not _tick(delta):
		_halt()
		return
	if master.is_maze(): # 보석 날개의 미로가 펼쳐진 동안 멈춘다.
		danger.clear(self)
		_halt()
		_sprite.frame = EloiseDragon.rest_frame(look, _time, false)
		return
	_wait = maxf(_wait - delta * pace(), 0.0)
	if _act != Act.NONE:
		_step_act(delta)
		return
	var gap := target.position - position
	EloiseDragon.face(_sprite, look, gap.x)
	var is_moving := false
	if kind != "rite":
		var keep := 92.0 if kind == "drake" else 62.0
		if gap.length() > keep:
			is_moving = true
			position = master._inside(position + gap.normalized() * (Balance.ELBOSS_DRAKE_SPEED if kind == "drake" else Balance.ELBOSS_DRAGONET_SPEED) * pace() * delta)
	_sprite.frame = EloiseDragon.rest_frame(look, _time, is_moving)
	if _wait > 0.0:
		return
	if kind != "drake":
		if gap.length() <= Balance.ELBOSS_ECHO.x:
			_echo(gap.normalized())
	elif _last == Act.RUSH:
		_boom(target)
	else:
		_rushes = 3
		_rush(target)


func _halt() -> void:
	_act = Act.NONE
	_rushes = 0
	_wait = maxf(_wait, 0.6)


func _begin(act: Act, time: float) -> void:
	_act = act
	_passed = 0.0
	_long = time


func _step_act(delta: float) -> void:
	_passed += delta
	if _act == Act.DASH:
		position = _from.lerp(_to, minf(_passed / _long, 1.0))
		_sprite.frame = EloiseDragon.COLUMNS + 5 + int(_time * 18.0) % 8
		if _passed >= _long:
			if _rushes > 0:
				_rush(master._player)
			else:
				_act = Act.NONE
				_wait = Balance.ELBOSS_DRAKE_EVERY * master.tempo
		return
	if _act == Act.RUSH:
		_sprite.frame = EloiseDragon.COLUMNS + mini(int(_passed / _long * 5.0), 4)
		return
	_sprite.frame = EloiseDragon.act_frame(ROW[_act], _passed, _long)
	if _passed >= _long + 0.4:
		_act = Act.NONE


func _strike(fighters: Array[Fighter], power: float, after := Callable()) -> void:
	for fighter in fighters:
		if fighter.take_damage(Piece.dice(1, damage * heft(power)), self) and after.is_valid():
			after.call(fighter)


# --- 기술 ---

## 에코 보이스: 좁은 부채꼴. 맞으면 밀려난다.
func _echo(way: Vector2) -> void:
	var time := Balance.ELBOSS_ECHO_TIME * master.tempo
	var at := position
	_wait = Balance.ELBOSS_ECHO_EVERY * master.tempo
	_begin(Act.ECHO, time)
	danger.warn_shape(self, DangerShape.arc(at, way, Balance.ELBOSS_ECHO.x, deg_to_rad(Balance.ELBOSS_ECHO.y)), time, func(fighters: Array[Fighter]):
		played.emit("el_echo", at + Vector2(0, -12), way.angle(), Balance.ELBOSS_ECHO.x / ECHO_DRAWN)
		_strike(fighters, Balance.ELBOSS_ECHO_POWER, func(fighter: Fighter):
			if fighter is Player:
				fighter.dash(way * Balance.ELBOSS_ECHO_PUSH, 0.18)))


## 폭음파: 밝은 안전지대만 빼고 무대 전체
func _boom(target: Fighter) -> void:
	_last = Act.BOOM
	var time := Balance.ELBOSS_BOOM_TIME * master.tempo
	var spots := master.open_safe(target)
	master.noted.emit("폭음파")
	_begin(Act.BOOM, time)
	_wait = time + Balance.ELBOSS_DRAKE_EVERY * master.tempo
	danger.warn_shape(self, DangerShape.spared(master._area, spots, Balance.ELBOSS_BOOM_SAFE), time, func(fighters: Array[Fighter]):
		played.emit("el_boom", position + Vector2(0, -40), 0.0, 2.2)
		for at in master.scattered(spots):
			played.emit("el_boom", at, 0.0, 0.6)
		shaken.emit(9.0)
		_strike(fighters, Balance.ELBOSS_BOOM_POWER))


func is_booming() -> bool:
	return _act == Act.BOOM and danger.left(self) > 0.0


## 응전: 넓은 줄을 세 번 이어서 내달린다.
func _rush(target: Fighter) -> void:
	_last = Act.RUSH
	if _rushes == 3:
		master.noted.emit("응전")
	_rushes -= 1
	var time := Balance.ELBOSS_RUSH_TIME * master.tempo
	var way := position.direction_to(target.position)
	if way == Vector2.ZERO:
		way = Vector2.DOWN
	_from = position
	_to = master._inside(master._across(position, way)[1])
	EloiseDragon.face(_sprite, look, way.x * 10.0)
	_begin(Act.RUSH, time)
	danger.warn_shape(self, DangerShape.line(_from, _to, Balance.ELBOSS_RUSH_HALF), time, func(fighters: Array[Fighter]):
		shaken.emit(5.0)
		_strike(fighters, Balance.ELBOSS_RUSH_POWER)
		_begin(Act.DASH, DASH_TIME))


## 수호: 엘로이즈를 감싼다.
func guard() -> void:
	_begin(Act.GUARD, 0.6)
	_wait = 1.4


func stun(time: float) -> void:
	super(time)
	_halt()
