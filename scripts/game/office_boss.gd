class_name OfficeBoss
extends Boss
## 피스 사무소와 테라기담 1의 보스 공통: 정해진 간격으로 기술 하나를 쓰고, 체력이 절반 아래로 내려가면 흐트러졌다가 2막에 들어간다.

signal covered(args: Array) ## 구름으로 가렸다. 다인전에서 다른 화면에도 같은 구름을 띄운다.

signal shown(method: String, args: Array) ## 따로 만들어 그린 것. 다인전에서 다른 화면에서도 같은 것을 부른다.

enum Pose { IDLE, WALK, READY, STRIKE, STAGGER }

const TITLES := {"yami": "야미", "argia": "아르지아", "eka": "에카", "jogam": "조감", "gayeomae": "가여매", "ieum": "이음",
	"ruhen": "뤼헨", "arganess": "아르가네스", "tanu": "타누", "taesun": "오태순", "yukino": "유키노", "trent": "트렌트", "unru": "공운루", "damyeon": "이담연", "ruen": "뤼엔", "valentina": "발렌치나", "pilhyeon": "표필현", "seolui": "유설의", "seonghyeon": "이성현", "jinyeong": "이진영", "yehyeon": "이예현", "mable": "메이블", "taehyeon": "이태현", "rin": "시로가네 린", "rei": "키리사키 레이", "werna": "베르나 메이어", "ceres": "세레스",
	"luna": "루나", "vector": "벡터", "dabi": "다비", "sienaid": "시에나이드", "do": "도", "siren_yukino": "세이렌::유키노", "sila": "실라", "riche": "리케 옐바냐", "callisto": "칼리스토", "cheonhye": "이천혜", "timje": "팀제", "anastasia": "아냐스타샤 볼코바", "yongin": "용인::조감", "sisya": "시샤", "eloise": "엘로이즈 벨리에", "shinwoo": "한신우", "jagong": "자공", "jaro": "자로", "yoru": "시오미 요루", "remiel": "레밀 레미엘", "matthias": "마티아스"}
const SHEETS := {
	"yami": preload("res://assets/sprites/boss_yami.png"), "argia": preload("res://assets/sprites/boss_argia.png"),
	"eka": preload("res://assets/sprites/boss_eka.png"), "jogam": preload("res://assets/sprites/boss_jogam.png"),
	"gayeomae": preload("res://assets/sprites/boss_gayeomae.png"), "ieum": preload("res://assets/sprites/boss_ieum.png"),
	"ruhen": preload("res://assets/sprites/boss_ruhen.png"), "arganess": preload("res://assets/sprites/boss_arganess.png"),
	"tanu": preload("res://assets/sprites/boss_tanu.png"), "taesun": preload("res://assets/sprites/boss_taesun.png"),
	"yukino": preload("res://assets/sprites/boss_yukino.png"), "trent": preload("res://assets/sprites/boss_trent.png"),
	"unru": preload("res://assets/sprites/boss_unru.png"), "damyeon": preload("res://assets/sprites/boss_damyeon.png"),
	"ruen": preload("res://assets/sprites/boss_ruen.png"), "valentina": preload("res://assets/sprites/boss_valentina.png"), "pilhyeon": preload("res://assets/sprites/boss_pilhyeon.png"),
	"seolui": preload("res://assets/sprites/boss_seolui.png"), "seonghyeon": preload("res://assets/sprites/boss_seonghyeon.png"), "jinyeong": preload("res://assets/sprites/boss_jinyeong.png"), "yehyeon": preload("res://assets/sprites/boss_yehyeon.png"),
	"taehyeon": preload("res://assets/sprites/boss_taehyeon.png"),
	"rin": preload("res://assets/sprites/boss_rin.png"),
	"rei": preload("res://assets/sprites/boss_rei.png"),
	"werna": preload("res://assets/sprites/boss_werna.png"), "ceres": preload("res://assets/sprites/boss_ceres.png"),
	"mable": preload("res://assets/sprites/boss_mable.png"),
	"luna": preload("res://assets/sprites/boss_luna.png"),
	"vector": preload("res://assets/sprites/boss_vector.png"), "dabi": preload("res://assets/sprites/boss_dabi.png"),
	"sienaid": preload("res://assets/sprites/boss_sienaid.png"), "do": preload("res://assets/sprites/boss_do.png"),
	"siren_yukino": preload("res://assets/sprites/boss_siren_yukino.png"),
	"sila": preload("res://assets/sprites/boss_sila.png"),
	"riche": preload("res://assets/sprites/boss_riche.png"),
	"callisto": preload("res://assets/sprites/boss_callisto.png"),
	"cheonhye": preload("res://assets/sprites/boss_cheonhye.png"),
	"timje": preload("res://assets/sprites/boss_timje.png"),
	"anastasia": preload("res://assets/sprites/boss_anastasia.png"),
	"yongin": preload("res://assets/sprites/boss_yongin.png"),
	"sisya": preload("res://assets/sprites/boss_sisya.png"),
	"eloise": preload("res://assets/sprites/boss_eloise.png"),
	"shinwoo": preload("res://assets/sprites/boss_shinwoo.png"),
	"jagong": preload("res://assets/sprites/boss_jagong.png"),
	"jaro": preload("res://assets/sprites/boss_jaro.png"),
	"yoru": preload("res://assets/sprites/boss_yoru.png"),
	"remiel": preload("res://assets/sprites/boss_remiel.png"),
	"matthias": preload("res://assets/sprites/boss_matthias.png"),
}
const WALK_SPEED := 62.0
const STRIKE_TIME := 0.3
const GUARD_CHANCE := 0.3 ## 원호 방어와 원호 공격을 할 확률(시련)
const ASSIST_REST := 1.5 ## 원호 공격을 한 뒤 다시 할 수 있을 때까지(초)
const CHEST := Vector2(0, -14)
const GHOST_SPEED := 260.0 ## 이보다 빠르게 움직이면 잔상을 남긴다.
const GHOST_GAP := 0.03
const GHOST_TIME := 0.26

var second := false ## 2막
var second_line := 0.5 ## 체력이 이 비율 아래로 내려가면 2막
var skill_interval := 2.0
var stagger_time := 5.0
var keep := 62.0 ## 플레이어와 이만큼 떨어져 선다.
var duo: Duo ## 함께 싸우는 사람들. Duo가 채운다.
var left_alone := false ## 짝이 먼저 쓰러졌다.
var in_gimmick := false ## 때가 되어 쓰는 큰 기술을 쓰는 중. 짝은 끝날 때까지 기다린다.
var stains: Stains ## 바닥에 남는 것들. Game이 채운다.

var trial := Trials.active() != "" ## 시련의 보스. 새 기술이 늘고, 예고가 짧고, 기술을 이어서 쓴다.
var _quick := 1.0 ## 보통 보스전에서 다음 기술까지 기다리는 시간이 주는 빠르기
var tempo := Trials.boss("tempo") if Trials.active() != "" else 1.0 ## 예고에서 공격까지 걸리는 시간의 배수

var _assist_wait := 0.0
var _chain := 0 ## 쉬지 않고 이어서 쓸 기술의 수
var _player: Player
var _effects: Effects
var _area: Rect2 ## 무대
var _skills: Array[Callable] = []
var _wait := 1.8 ## 다음 기술까지 남은 시간(초)
var _locked := "" ## 생성 절단으로 잠긴 기술
var _last := -1 ## 방금 쓴 기술. 두 번 이어서 쓰지 않는다.
var _busy := 0.0 ## 기술을 쓰느라 서 있는 시간(초)
var _stagger := 0.0
var _strike := 0.0
var _later: Array[Dictionary] = [] ## {left, call}
var _time := 0.0
var _dash_to := Vector2.ZERO
var _dash_speed := 0.0
var _rolled := 0.0 ## 방금 때린 공격에서 나온 피해
var _motion: BossMotion ## 이어지는 동작. 없으면 자세 그림 다섯 장으로만 움직인다.
var _ghost_wait := 0.0
var _was := Vector2.INF ## 지난 프레임의 자리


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
		"damyeon": return BossDamyeon.new(kind, wave)
		"ruen": return BossRuen.new(kind, wave)
		"valentina": return BossValentina.new(kind, wave)
		"pilhyeon": return BossPilhyeon.new(kind, wave)
		"seolui": return BossSeolui.new(kind, wave)
		"seonghyeon": return BossSeonghyeon.new(kind, wave)
		"jinyeong": return BossJinyeong.new(kind, wave)
		"yehyeon": return BossYehyeon.new(kind, wave)
		"mable": return BossMable.new(kind, wave)
		"taehyeon": return BossTaehyeon.new(kind, wave)
		"rin": return BossRin.new(kind, wave)
		"rei": return BossRei.new(kind, wave)
		"werna": return BossWerna.new(kind, wave)
		"ceres": return BossCeres.new(kind, wave)
		"luna": return BossLuna.new(kind, wave)
		"vector": return BossVector.new(kind, wave)
		"dabi": return BossDabi.new(kind, wave)
		"sienaid": return BossSienaid.new(kind, wave)
		"do": return BossDo.new(kind, wave)
		"siren_yukino": return BossSiren.new(kind, wave)
		"sila": return BossSila.new(kind, wave)
		"riche": return BossRiche.new(kind, wave)
		"callisto": return BossCallisto.new(kind, wave)
		"cheonhye": return BossCheonhye.new(kind, wave)
		"timje": return BossTimje.new(kind, wave)
		"anastasia": return BossAnastasia.new(kind, wave)
		"yongin": return BossYongin.new(kind, wave)
		"sisya": return BossSisya.new(kind, wave)
		"eloise": return BossEloise.new(kind, wave)
		"shinwoo": return BossShinwoo.new(kind, wave)
		"jagong": return BossJagong.new(kind, wave)
		"jaro": return BossJaro.new(kind, wave)
		"yoru": return BossYoru.new(kind, wave)
		"remiel": return BossRemiel.new(kind, wave)
		"matthias": return BossMatthias.new(kind, wave)
	return BossIeum.new(kind, wave)


func _init(kind: String, wave: int) -> void:
	super(wave, SHEETS[kind], Pose.size(), SHADOW)
	_quick = Balance.boss_quick(wave)
	if Trials.active() == "":
		tempo = Balance.boss_tempo(wave)
	title = TITLES[kind]
	kind_id = kind
	_sprite.offset = Vector2(0, 3 - _sprite.texture.get_height() / 2.0)


func setup(player: Player, effects: Effects, area: Rect2) -> void:
	_player = player
	_effects = effects
	_area = area
	position = Vector2(area.get_center().x, area.position.y + 70.0)
	if trial:
		_skills.append_array(_trial_skills())


## 이어지는 동작을 쓴다. 보스의 _init에서 부른다.
func _set_motion(sheet: Texture2D, moves: Array) -> void:
	_motion = BossMotion.new(sheet, moves)
	add_child(_motion)
	_sprite.visible = false


## 어둠 위에 한 번 더 그릴 때에도 지금 보이는 그림을 쓴다.
func figure() -> Array[Sprite2D]:
	return [_motion] if _motion and _motion.visible else [_sprite]


## time초(배수를 곱하기 전) 뒤에 떨어질 공격의 동작을 시작한다.
func _act(move: String, time: float, is_plain := false) -> void:
	if _motion:
		_motion.wind(move, time * tempo, is_plain)


func step(delta: float, _alone: bool) -> void:
	var can_act := _tick(delta)
	_leave_ghost(delta)
	_time += delta
	_assist_wait -= delta
	_strike = maxf(_strike - delta, 0.0)
	knockback = Vector2.ZERO
	if _stagger > 0.0:
		_stagger -= delta
		_show_motion(false)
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
	_passive_step(delta * (Trials.boss("hurry") if trial else 1.0))
	_busy = maxf(_busy - delta, 0.0)
	if _dash_speed > 0.0:
		position = position.move_toward(_dash_to, _dash_speed * delta)
		if position == _dash_to:
			_dash_speed = 0.0
	var casting := is_casting()
	in_gimmick = in_gimmick and casting
	var walking := false
	if not casting and not _player.is_hidden():
		_wait -= delta * pace() * lag() * (1.0 if trial else _quick)
		if _wait <= 0.0 and (duo and duo.holds(self) or is_held("locked")):
			_wait = 0.1
		if _wait <= 0.0:
			if not is_held("no_core"):
				_wait = _next_wait()
				_use_skill()
			elif _use_gimmick(): # 핵심 절단: 체력에 따라 쓰는 기믹만 나온다.
				in_gimmick = true
				_wait = _next_wait()
			else:
				_wait = 0.1
		else:
			walking = _walk(delta)
	if absf(_player.position.x - position.x) > 3.0 and not casting and not (_motion and _motion.is_acting()):
		_sprite.flip_h = _player.position.x < position.x
	_sprite.frame = Pose.STRIKE if _strike > 0.0 else Pose.READY if casting else Pose.WALK if walking and fmod(_time, 0.4) < 0.2 else Pose.IDLE
	if _motion:
		_show_motion(true)
		_motion.step(delta, walking or _dash_speed > 0.0)


func _show_motion(on: bool) -> void:
	if not _motion:
		return
	_sprite.visible = not on
	_motion.visible = on
	_motion.modulate = _sprite.modulate
	_motion.flip_h = _sprite.flip_h
	if not on:
		_motion.stop()


## 빠르게 움직인 자리에 잔상을 남긴다.
func _leave_ghost(delta: float) -> void:
	var speed := position.distance_to(_was) / maxf(delta, 0.001) if _was.is_finite() else 0.0
	_was = position
	_ghost_wait -= delta
	if speed < GHOST_SPEED or _ghost_wait > 0.0 or not visible:
		return
	_ghost_wait = GHOST_GAP
	var from: Sprite2D = _motion if _motion and _motion.visible else _sprite
	var ghost := Sprite2D.new()
	for key in ["texture", "hframes", "vframes", "frame", "offset", "flip_h"]:
		ghost.set(key, from.get(key))
	ghost.top_level = true
	ghost.position = position
	ghost.z_index = -1
	ghost.modulate = Color(_ghost_color(), 0.55)
	add_child(ghost)
	var tween := ghost.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, GHOST_TIME)
	tween.tween_callback(ghost.queue_free)


func _ghost_color() -> Color:
	return Color(0.7, 0.75, 0.95)


## 다음 기술까지의 간격. 시련에서는 몇 번, 2막에는 더 이어서 쓴 뒤에야 쉰다.
func _next_wait() -> float:
	if not trial:
		return skill_interval
	if _chain > 0:
		_chain -= 1
		return Trials.CHAIN_WAIT
	_chain = randi_range(1, int(Trials.boss("chain"))) + (1 if second else 0)
	return skill_interval * Trials.boss("interval")


## 걷는 빠르기의 배수. 시련이 아닌 곳의 보스는 조금 더 빨리 걷는다.
func stride() -> float:
	return pace() * (1.0 if trial else Balance.BOSS_STRIDE)


## 플레이어와 알맞은 거리를 유지하며 걷는다. 움직였으면 true.
func _walk(delta: float) -> bool:
	var gap := _player.position - position
	var off := gap.length() - keep
	if absf(off) < 10.0:
		return false
	var at := position + gap.normalized() * signf(off) * WALK_SPEED * stride() * delta
	position = at.clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))
	return true


## 먼저 써야 할 기믹이 있으면 그것을, 없으면 방금 쓴 것과 다른 기술을 쓴다.
func _use_skill() -> void:
	if _use_gimmick():
		in_gimmick = true
		return
	var pick := randi() % _skills.size()
	while _skills.size() > 1 and (pick == _last or _skills.size() > 2 and is_locked(_skills[pick].get_method())):
		pick = (pick + 1) % _skills.size()
	_last = pick
	_skills[pick].call()


## 생성 절단: 기술 하나가 잠긴다.
func lock_skill() -> void:
	_locked = _skill_names().pick_random()


func is_locked(skill: String) -> bool:
	return is_held("no_make") and skill == _locked


func _skill_names() -> Array:
	return _skills.map(func(skill): return String(skill.get_method()))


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


## 합동기를 쓰는 간격(초)
func joint_interval() -> float:
	return Duo.JOINT_INTERVAL


## 짝과 함께 합동기를 쓴다. 끝날 때까지 걸리는 시간(초)을 돌려준다.
func joint(_mate: OfficeBoss) -> float:
	return 0.0


## 원호 방어: 짝이 맞은 공격을 대신 맞는다. 맞고 쓰러질 만큼 다쳤으면 나서지 못한다. 막았으면 true.
func guard(mate: OfficeBoss, amount: float) -> bool:
	if not _can_help(mate) or amount >= hp or randf() >= GUARD_CHANCE:
		return false
	noted.emit("원호 방어")
	_effects.play("harden_up", mate.position + CHEST)
	hit(amount, Vector2.ZERO)
	return true


## 원호 공격: 짝을 도와 하던 일과 상관없이 한 번 더 공격한다.
func assist(mate: OfficeBoss) -> void:
	if not _can_help(mate) or _assist_wait > 0.0 or _player.is_hidden() or randf() >= GUARD_CHANCE:
		return
	_assist_wait = ASSIST_REST
	noted.emit("원호 공격")
	_assist_strike()


## 원호 공격의 내용
func _assist_strike() -> void:
	pass


func _can_help(mate: OfficeBoss) -> bool:
	return trial and is_able() and mate.is_able()


func on_left_alone() -> void:
	left_alone = true


# --- 다인전 ---

## 한 사람에게 걸어 둔 것이 있어 지금은 노리는 사람을 바꾸지 않는지
func is_tied() -> bool:
	return false


## 노리던 사람이 쓰러졌다. 그 사람에게 걸어 둔 것을 거둔다.
func let_go() -> void:
	pass


## 받는 쪽: 사람을 가두거나 밀어내는 것은 저마다 스스로 셈한다.
func hold(_me: Player, _delta: float) -> void:
	pass


# --- 보스마다 채우는 부분 ---

## 시련에서만 더 쓰는 기술들
func _trial_skills() -> Array[Callable]:
	return []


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
	danger.warn_shape(self, shape, time * tempo, _strike_down.bind(ratio, show, after))


func _warn_circle(center: Vector2, radius: float, time: float, ratio: float, show := Callable(), after := Callable()) -> void:
	danger.warn_circle(self, center, radius, time * tempo, _strike_down.bind(ratio, show, after))


func _strike_down(fighters: Array[Fighter], ratio: float, show: Callable, after: Callable) -> void:
	_strike = STRIKE_TIME
	if _motion:
		_motion.land()
	if show.is_valid():
		show.call()
	var hit_player := false
	for fighter in fighters:
		var target := _player
		if fighter is Player: # 다인전에서는 맞은 사람마다 그 사람을 노린 것처럼 한다.
			_player = fighter
		_rolled = Piece.dice(1, damage * heft(ratio) * _against(fighter))
		if fighter.take_damage(_rolled, self):
			hit_player = hit_player or fighter == target
			if after.is_valid():
				after.call(fighter)
		_player = target
	_on_land(hit_player)


## time초 뒤에 부른다. 흐트러지면 취소된다.
func _after(time: float, action: Callable) -> void:
	if time <= 0.0:
		action.call()
		return
	_later.append({"left": time * tempo, "call": action})
	_busy = maxf(_busy, time * tempo)


func _run_later(delta: float) -> void:
	for item in _later:
		item.left -= delta
	for item in _later.filter(func(entry): return entry.left <= 0.0):
		_later.erase(item)
		item.call.call()


func _dash(to: Vector2, speed_per_second: float) -> void:
	_dash_to = to.clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))
	_dash_speed = speed_per_second / tempo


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


## 플레이어를 지나 무대를 가로지르는 줄. 단순한 빛줄기로 보여준다.
func _cut(at: Vector2, way: Vector2, half_width: float, time: float, ratio: float, color: Color) -> void:
	var ends := _across(at, way)
	_warn(DangerShape.line(ends[0], ends[1], half_width), time, ratio,
			func(): _effects.line(ends[0], ends[0].direction_to(ends[1]), ends[0].distance_to(ends[1]), color))


## 두 점 사이에 연출을 길이에 맞춰 놓는다. drawn은 그림 속 길이.
func _show_line(sheet: String, from: Vector2, to: Vector2, drawn: float, centered := false) -> void:
	_effects.play(sheet, from.lerp(to, 0.5) if centered else from, from.angle_to_point(to), from.distance_to(to) / drawn)


## 연기나 구름이 at의 둘레를 가린다. 그 밑의 붉은 영역도 함께 가려진다.
func _cover(at: Vector2, count: int, reach: Vector2, time: float, tint := Color.WHITE) -> void:
	covered.emit([at, count, reach, time, tint])
	for i in count:
		var puff := Sprite2D.new()
		puff.texture = preload("res://assets/sprites/cloud_puff.png")
		puff.top_level = true
		puff.z_index = 3
		puff.position = at + Vector2.from_angle(TAU * i / count) * randf_range(reach.x, reach.y)
		puff.modulate = Color(tint, 0.0)
		add_child(puff)
		var tween := puff.create_tween()
		tween.tween_property(puff, "modulate:a", 0.95, 0.3)
		tween.parallel().tween_property(puff, "position:x", puff.position.x + randf_range(-18, 18), time)
		tween.tween_property(puff, "modulate:a", 0.0, 0.4)
		tween.tween_callback(puff.queue_free)


# --- 몸 ---

func body() -> Array[Vector2]:
	return [position + Vector2(0, -7), position + Vector2(0, -24)]


func stagger_left() -> float:
	return _stagger


func hit(amount: float, _push: Vector2) -> bool:
	return super(amount, Vector2.ZERO)


func lose(amount: float) -> bool:
	var is_down := super(amount)
	if not is_down and not second and hp < max_hp * second_line:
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
	if _motion:
		_motion.stop()


## 무대에 남긴 것을 치운다.
func _leave() -> void:
	pass
