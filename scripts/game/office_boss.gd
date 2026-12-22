class_name OfficeBoss
extends Boss
## 피스 사무소와 테라기담 1의 보스 공통: 정해진 간격으로 기술 하나를 쓰고, 체력이 절반 아래로 내려가면 흐트러졌다가 2막에 들어간다.

enum Pose { IDLE, WALK, READY, STRIKE, STAGGER }

const TITLES := {"yami": "야미", "argia": "아르지아", "eka": "에카", "jogam": "조감", "gayeomae": "가여매", "ieum": "이음",
	"ruhen": "뤼헨", "arganess": "아르가네스", "tanu": "타누", "taesun": "오태순", "yukino": "유키노", "trent": "트렌트", "unru": "공운루"}
const SHEETS := {
	"yami": preload("res://assets/sprites/boss_yami.png"), "argia": preload("res://assets/sprites/boss_argia.png"),
	"eka": preload("res://assets/sprites/boss_eka.png"), "jogam": preload("res://assets/sprites/boss_jogam.png"),
	"gayeomae": preload("res://assets/sprites/boss_gayeomae.png"), "ieum": preload("res://assets/sprites/boss_ieum.png"),
	"ruhen": preload("res://assets/sprites/boss_ruhen.png"), "arganess": preload("res://assets/sprites/boss_arganess.png"),
	"tanu": preload("res://assets/sprites/boss_tanu.png"), "taesun": preload("res://assets/sprites/boss_taesun.png"),
	"yukino": preload("res://assets/sprites/boss_yukino.png"), "trent": preload("res://assets/sprites/boss_trent.png"),
	"unru": preload("res://assets/sprites/boss_unru.png"),
}
const WALK_SPEED := 62.0
const STRIKE_TIME := 0.3
const CHEST := Vector2(0, -14)

var second := false ## 2막
var skill_interval := 2.0
var stagger_time := 5.0
var keep := 62.0 ## 플레이어와 이만큼 떨어져 선다.
var duo: Duo ## 함께 싸우는 사람들. Duo가 채운다.
var left_alone := false ## 짝이 먼저 쓰러졌다.
var in_gimmick := false ## 때가 되어 쓰는 큰 기술을 쓰는 중. 짝은 끝날 때까지 기다린다.
var stains: Stains ## 바닥에 남는 것들. Game이 채운다.

var _player: Player
var _effects: Effects
var _area: Rect2 ## 무대
var _skills: Array[Callable] = []
var _wait := 1.8 ## 다음 기술까지 남은 시간(초)
var _last := -1 ## 방금 쓴 기술. 두 번 이어서 쓰지 않는다.
var _busy := 0.0 ## 기술을 쓰느라 서 있는 시간(초)
var _stagger := 0.0
var _strike := 0.0
var _later: Array[Dictionary] = [] ## {left, call}
var _time := 0.0
var _dash_to := Vector2.ZERO
var _dash_speed := 0.0


static func create(kind: String, wave: int) -> OfficeBoss:
	match kind:
		"yami": return BossYami.new(kind, wave)
		"argia": return BossArgia.new(kind, wave)
		"eka": return BossEka.new(kind, wave)
		"jogam": return BossJogam.new(kind, wave)
		"gayeomae": return BossGayeomae.new(kind, wave)
		"ruhen": return BossRuhen.new(kind, wave)
		"arganess": return BossArganess.new(kind, wave)
		"tanu": return BossTanu.new(kind, wave)
		"taesun": return BossTaesun.new(kind, wave)
		"yukino": return BossYukino.new(kind, wave)
		"trent": return BossTrent.new(kind, wave)
		"unru": return BossUnru.new(kind, wave)
	return BossIeum.new(kind, wave)


func _init(kind: String, wave: int) -> void:
	super(wave, SHEETS[kind], Pose.size(), SHADOW)
	title = TITLES[kind]
	_sprite.offset = Vector2(0, 3 - _sprite.texture.get_height() / 2.0)


func setup(player: Player, effects: Effects, area: Rect2) -> void:
	_player = player
	_effects = effects
	_area = area
	position = Vector2(area.get_center().x, area.position.y + 70.0)


func step(delta: float, _alone: bool) -> void:
	var can_act := _tick(delta)
	_time += delta
	_strike = maxf(_strike - delta, 0.0)
	knockback = Vector2.ZERO
	if _stagger > 0.0:
		_stagger -= delta
		_sprite.frame = Pose.STAGGER
		_sprite.position.x = roundf(sin(_time * 40.0)) if _stagger > stagger_time - 0.4 else 0.0
		_sprite.modulate *= Color(1.0, 0.85, 0.5)
		if _stagger <= 0.0:
			_wait = 0.6
			_on_second()
		return
	if not can_act:
		return
	_run_later(delta)
	_passive_step(delta)
	_busy = maxf(_busy - delta, 0.0)
	if _dash_speed > 0.0:
		position = position.move_toward(_dash_to, _dash_speed * delta)
		if position == _dash_to:
			_dash_speed = 0.0
	var casting := is_casting()
	in_gimmick = in_gimmick and casting
	var walking := false
	if not casting and not _player.is_hidden():
		_wait -= delta * pace()
		if _wait <= 0.0 and duo and duo.holds(self):
			_wait = 0.1
		if _wait <= 0.0:
			_wait = skill_interval
			_use_skill()
		else:
			walking = _walk(delta)
	if absf(_player.position.x - position.x) > 3.0 and not casting:
		_sprite.flip_h = _player.position.x < position.x
	_sprite.frame = Pose.STRIKE if _strike > 0.0 else Pose.READY if casting else Pose.WALK if walking and fmod(_time, 0.4) < 0.2 else Pose.IDLE


## 플레이어와 알맞은 거리를 유지하며 걷는다. 움직였으면 true.
func _walk(delta: float) -> bool:
	var gap := _player.position - position
	var off := gap.length() - keep
	if absf(off) < 10.0:
		return false
	var at := position + gap.normalized() * signf(off) * WALK_SPEED * pace() * delta
	position = at.clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))
	return true


## 먼저 써야 할 기믹이 있으면 그것을, 없으면 방금 쓴 것과 다른 기술을 쓴다.
func _use_skill() -> void:
	if _use_gimmick():
		in_gimmick = true
		return
	var pick := randi() % _skills.size()
	if pick == _last:
		pick = (pick + 1) % _skills.size()
	_last = pick
	_skills[pick].call()


func is_casting() -> bool:
	return _busy > 0.0 or danger.left(self) > 0.0


## 흐트러지거나 기절하지 않아 움직일 수 있는지
func is_able() -> bool:
	return _stagger <= 0.0 and _stun <= 0.0


func is_winding() -> bool:
	return is_casting()


# --- 둘이 함께 싸울 때 ---

## 둘이 나오면 한 명 한 명은 약해지고 기술도 뜸해진다.
func pair_up() -> void:
	max_hp *= Duo.HP
	hp = max_hp
	damage *= Duo.DAMAGE
	skill_interval = Duo.INTERVAL
	stagger_time = Duo.STAGGER


## 첫 기술을 time초 늦춘다.
func delay(time: float) -> void:
	_wait += time


## 준비하던 것을 거두고 잠깐 쉰다.
func give_up() -> void:
	_stop()
	_wait = maxf(_wait, 1.0)


func has_joint() -> bool:
	return false


## 짝과 함께 합동기를 쓴다. 끝날 때까지 걸리는 시간(초)을 돌려준다.
func joint(_mate: OfficeBoss) -> float:
	return 0.0


func on_left_alone() -> void:
	left_alone = true


# --- 보스마다 채우는 부분 ---

## 때가 된 기믹을 쓰고 true를 돌려준다.
func _use_gimmick() -> bool:
	return false


## 서 있든 기술을 쓰든 매 프레임 부른다.
func _passive_step(_delta: float) -> void:
	pass


func _on_second() -> void:
	pass


## 공격이 떨어질 때마다 부른다.
func _on_land(_hit_player: bool) -> void:
	pass


## 그 상대에게 주는 피해의 배수
func _against(_fighter: Fighter) -> float:
	return 1.0


# --- 공격 ---

func _aim() -> Vector2:
	var way := position.direction_to(_player.position)
	return way if way != Vector2.ZERO else Vector2.DOWN


## 모양을 예고하고, 때가 되면 1d(공격력 x ratio)만큼 피해를 준다.
## show는 떨어지는 순간의 연출, after는 맞은 우리 편마다 부르는 것.
func _warn(shape: DangerShape, time: float, ratio: float, show := Callable(), after := Callable()) -> void:
	danger.warn_shape(self, shape, time, _strike_down.bind(ratio, show, after))


func _warn_circle(center: Vector2, radius: float, time: float, ratio: float, show := Callable(), after := Callable()) -> void:
	danger.warn_circle(self, center, radius, time, _strike_down.bind(ratio, show, after))


func _strike_down(fighters: Array[Fighter], ratio: float, show: Callable, after: Callable) -> void:
	_strike = STRIKE_TIME
	if show.is_valid():
		show.call()
	var hit_player := false
	for fighter in fighters:
		if fighter.take_damage(Piece.dice(1, damage * ratio * _against(fighter)), self):
			hit_player = hit_player or fighter == _player
			if after.is_valid():
				after.call(fighter)
	_on_land(hit_player)


## time초 뒤에 부른다. 흐트러지면 취소된다.
func _after(time: float, action: Callable) -> void:
	if time <= 0.0:
		action.call()
		return
	_later.append({"left": time, "call": action})
	_busy = maxf(_busy, time)


func _run_later(delta: float) -> void:
	for item in _later:
		item.left -= delta
	for item in _later.filter(func(entry): return entry.left <= 0.0):
		_later.erase(item)
		item.call.call()


func _dash(to: Vector2, speed_per_second: float) -> void:
	_dash_to = to.clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))
	_dash_speed = speed_per_second


## 무대를 가로지르며 at을 지나는 way 방향 줄의 양 끝
func _across(at: Vector2, way: Vector2) -> Array[Vector2]:
	var ends: Array[Vector2] = []
	for sign_of_way in [-1.0, 1.0]:
		var ray: Vector2 = way * sign_of_way
		var reach := INF
		for axis in 2:
			if absf(ray[axis]) > 0.001:
				var wall := _area.end[axis] if ray[axis] > 0.0 else _area.position[axis]
				reach = minf(reach, (wall - at[axis]) / ray[axis])
		ends.append(at + ray * maxf(reach, 0.0))
	return ends


## 두 점 사이에 연출을 길이에 맞춰 놓는다. drawn은 그림 속 길이.
func _show_line(sheet: String, from: Vector2, to: Vector2, drawn: float, centered := false) -> void:
	_effects.play(sheet, from.lerp(to, 0.5) if centered else from, from.angle_to_point(to), from.distance_to(to) / drawn)


# --- 몸 ---

func body() -> Array[Vector2]:
	return [position + Vector2(0, -7), position + Vector2(0, -24)]


func stagger_left() -> float:
	return _stagger


func hit(amount: float, _push: Vector2) -> bool:
	return super(amount, Vector2.ZERO)


func lose(amount: float) -> bool:
	var is_down := super(amount)
	if not is_down and not second and hp < max_hp * 0.5:
		second = true
		_stagger = stagger_time
		_stop()
		if duo:
			duo.break_joint(self)
		noted.emit("흐트러짐")
	return is_down


func stun(time: float) -> void:
	if _stagger <= 0.0:
		_stun = maxf(_stun, time)
		_stop()
		if duo:
			duo.break_joint(self)


func fall() -> void:
	_stop()
	_leave()


## 준비하던 것을 모두 거둔다.
func _stop() -> void:
	danger.clear(self)
	_later.clear()
	_busy = 0.0
	_dash_speed = 0.0


## 무대에 남긴 것을 치운다.
func _leave() -> void:
	pass
