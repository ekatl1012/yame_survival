class_name JinyeongSkills
extends SkillCaster
## 이진영의 Q/E/R 스킬과 파성.

const STAR := Color("b4bce6")
## 그림 속 길이와 반지름(px)
const IAI_DRAWN := 190.0
const BURST_DRAWN := 66.0
const SCAR_DRAWN := 192.0
const RIFT_DRAWN := 160.0
const SPACE_DRAWN := 220.0
const CRESCENT_TIME := 0.32

var _time_passed := 0.0


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	_player.jinyeong.noted.connect(func(text): game.note(text, STAR))
	_player.jinyeong.grown.connect(func(): _play("jin_shrink", _middle(), 0.0, 1.2))


## 스킨이 바꿔 끼운 그림이 있으면 그것으로 그린다.
func _play(sheet: String, at: Vector2, angle := 0.0, size := 1.0, gray := false, mirrored := false) -> void:
	super(_player.hero.fx(sheet), at, angle, size, gray, mirrored)


# --- 천살강기 ---

## 천살강기와 백청검법이 적에게 맞을 때마다 부른다. 5초마다 긴 검흔을 남겨 한 줄의 적을 모두 벤다.
func scar() -> void:
	if _player.jinyeong.scar_wait > 0.0:
		return
	_player.jinyeong.scar_wait = Balance.SCAR_EVERY
	var length := _range() * Balance.SCAR_REACH
	_play("jin_scar", _middle() + _player.facing * length / 2.0, _player.facing.angle(), length / SCAR_DRAWN)
	_game.shake(2.0)
	var power := _stats.skill_mult() * _player.power()
	for enemy in _in_front(length, Balance.SCAR_HALF):
		_extra(enemy, _stats.roll_damage("str", 1, Balance.SCAR_POWER) * power)


# --- 파성 ---

## SPACE 공격이 끝날 때마다 부른다.
func on_space() -> void:
	if _player.jinyeong.on_space():
		_burst()


## 파성: 별이 부서지며 둘레를 친다.
func _burst() -> void:
	var radius := _range() * Balance.STAR_BREAK_RADIUS
	_play("jin_burst", _player.position + Vector2(0, -12), 0.0, radius / BURST_DRAWN)
	_game.note("파성", STAR)
	_game.shake(3.0)
	var power := (1.0 + _player.inventory.effect("star_power")) * _stats.skill_mult() * _player.power()
	for enemy in _in_circle(_middle(), radius):
		_extra(enemy, _stats.roll_damage("str", 3) * power)


func _extra(enemy: Enemy, damage: float) -> void:
	if not _game.extra_hit(enemy, damage, STAR):
		_player.jinyeong.haunt(enemy)


# --- 필연쇄 ---

## 잔영이 남은 적을 벤다. 피할 수 없다.
func chain(enemy: Enemy) -> void:
	_play("jin_cut", enemy.position + Vector2(0, -enemy.height() / 2.0), randf() * TAU)
	_game.extra_hit(enemy, _stats.roll_damage("str+pro") * _stats.skill_mult() * _player.power(), STAR)


# --- 스킬 ---

## 발도: 길게 내달리며 지나간 적을 모두 벤다.
func _cast_jin_iai() -> void:
	var way := _player.facing
	var length := _range() * Balance.IAI_REACH * (1.0 if _is_copy else 1.0 + _player.inventory.effect("iai_reach"))
	var targets := _in_front(length, Balance.IAI_HALF)
	_play("jin_iai", _middle() + way * length / 2.0, way.angle(), length / IAI_DRAWN, false, way.x < 0.0)
	_player.dash(way * length, Balance.IAI_TIME)
	if not _is_copy:
		_player.jinyeong.draw_rest = Balance.IAI_REST
	_game.shake(2.0)
	for enemy in targets:
		_hit("jin_iai", enemy, _stats.roll_damage("agi"), Vector2.ZERO)


## 검기 날리기: 초승달 검기가 닿은 적을 모두 지나간다.
func _cast_jin_crescent() -> void:
	var length := _range() * Balance.JIN_CRESCENT_REACH
	_game.effects.fly(_player.hero.fx("jin_crescent"), _middle() + _player.facing * 14.0, _player.facing, length - 24.0, CRESCENT_TIME, COPY_TINT if _is_copy else Color.WHITE)
	_game.shake(2.0)
	for enemy in _in_front(length, Balance.JIN_CRESCENT_HALF):
		_hit("jin_crescent", enemy, _stats.roll_damage("str") * 0.5 + _stats.roll_damage("pro"), _player.facing * 120.0)


func _cast_jin_small() -> void:
	_player.jinyeong.shrink()
	_play("jin_shrink", _middle(), 0.0, 1.2)
	_game.note("소인화", STAR)


func _cast_jin_giant() -> void:
	_player.jinyeong.enlarge()
	_play("jin_giant", _player.position + Vector2(0, -40))
	_game.note("전인화", STAR)
	_game.shake(4.0)


func _cast_jin_true() -> void:
	_player.jinyeong.enlarge_true()
	_play("jin_burst", _player.position + Vector2(0, -12), 0.0, 1.4)
	_play("jin_giant", _player.position + Vector2(0, -40), 0.0, 1.3)
	_game.note("전인화-진", STAR)
	_game.shake(6.0)


## 백청검 제 4초 - 청륜: 둘레에 놓은 네 검흔이 잠시 뒤 한꺼번에 터진다. 여러 검흔에 닿아도 한 번만 맞는다.
## 전인화-진이면 더 넓고, 놓자마자 터진다.
func _cast_jin_wheel() -> void:
	_player.jinyeong.has_wheeled = true
	_player.jinyeong.vanish_left = Balance.WHEEL_TIME
	var sides := _stats.die("str+pro+agi") # 터지기 전에 전인화가 끝나도 놓을 때의 스탯으로 친다.
	var center := _middle()
	var is_true := _player.jinyeong.has_all()
	var size := Balance.TRUE_WHEEL if is_true else 1.0
	var length := _range() * Balance.WHEEL_LENGTH * size
	var rifts: Array[Dictionary] = []
	for i in 4:
		var way := Vector2.from_angle(PI / 4.0 + i * PI / 2.0)
		var line := way.orthogonal().rotated(0.25)
		rifts.append({"at": center + way * _range() * Balance.WHEEL_FAR * size, "line": line})
		if not is_true:
			_play("jin_rift", rifts[i].at, line.angle(), length / RIFT_DRAWN)
	if not is_true and not await _wait(Balance.WHEEL_TIME):
		return
	for rift in rifts:
		_play("jin_rift_burst", rift.at, rift.line.angle(), length / RIFT_DRAWN)
	_game.shake(7.0)
	for enemy in _game.targets_in(func(at: Vector2):
			return rifts.any(func(rift): return _game.in_line(at - rift.at + rift.line * length / 2.0, rift.line, length, Balance.WHEEL_HALF * size))):
		_hit("jin_wheel", enemy, _stats.throw_damage(3, sides), center.direction_to(enemy.position) * 160.0)


## 공간참: 겨눈 자리의 공간을 통째로 가른다. 피해 감소를 무시하고, 맞은 적은 한동안 덜 회복한다.
func _cast_jin_space() -> void:
	var way := _player.facing
	var length := _range() * Balance.SPACE_REACH
	var sides := _stats.die("str+pro+agi")
	_play("jin_space_line", _middle() + way * length / 2.0, way.angle(), length / SPACE_DRAWN)
	if not await _wait(Balance.SPACE_WIND):
		return
	var from := _middle()
	_play("jin_space", from + way * length / 2.0, way.angle(), length / SPACE_DRAWN)
	_game.note("공간참", STAR)
	_game.shake(8.0)
	for enemy in _game.targets_in(func(at: Vector2): return _game.in_line(at - from, way, length, Balance.SPACE_HALF)):
		if not is_instance_valid(enemy):
			continue
		enemy.ills.unheal = maxf(enemy.ills.unheal, _time(Balance.UNHEAL_TIME))
		_hit("jin_space", enemy, _stats.throw_damage(Balance.SPACE_DICE, sides), way * 140.0, {"pierce": true})


# --- 발밑의 별빛 ---

func _process(delta: float) -> void:
	super(delta)
	_time_passed += delta
	if not _is_copy:
		queue_redraw()


func _draw() -> void:
	super()
	if _is_copy or not _player.jinyeong.is_small() or _player.dead:
		return
	draw_ring(self, _player.position, _time_passed, 9.0 if not _player.jinyeong.is_giant() else 15.0, _player.jinyeong.is_giant())


## 작아진 몸이 어디 있는지 보이도록 발밑에 도는 별빛. 보스도 함께 쓴다.
static func draw_ring(canvas: CanvasItem, at: Vector2, time: float, radius: float, is_giant: bool) -> void:
	for i in 40:
		var spot := at + Vector2.from_angle(TAU * i / 40.0) * Vector2(radius, radius * 0.45)
		canvas.draw_rect(Rect2(spot.round(), Vector2.ONE), Color(STAR, 0.8))
	for i in 5 if is_giant else 3:
		var spot := (at + Vector2.from_angle(time * 2.2 + TAU * i / (5.0 if is_giant else 3.0)) * Vector2(radius, radius * 0.45)).round()
		canvas.draw_rect(Rect2(spot - Vector2(2, 0), Vector2(5, 1)), Color("eef0fc"))
		canvas.draw_rect(Rect2(spot - Vector2(0, 2), Vector2(1, 5)), Color("eef0fc"))
