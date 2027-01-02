class_name BossDamyeon
extends OfficeBoss
## 이담연: 빛과 책갈피를 쓰는 올라운더. 순서도 박자도 정해져 있지 않고, 쓰려던 기술을 거두고 다른 기술을 쓰기도 한다.
## 책갈피로는 플레이어가 도감에 적은 보스들의 기술을 꺼내 쓴다.

signal closing(time: float) ## 만상서고의 티끌: 화면 가장자리가 time초에 걸쳐 어두워진다.
signal opened ## 안대를 벗고 눈을 떴다.
signal shaken(power: float)

const BLIND_SHEET := preload("res://assets/sprites/boss_damyeon_blind.png")
const UNVEIL_SHEET := preload("res://assets/sprites/boss_damyeon_unveil.png")
static var BLIND_MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_damyeon_blind.png")
static var SEEN_MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_damyeon.png")
const LIGHT := Color("ffe9a8")
const WALK := 88.0
const RAY_DRAWN := 400.0 ## 그림 속 빛광선의 길이
const RAY_WIDTH := 12.0
const FAN_LINE := 0.7 ## 체력이 이 비율 아래면 빛광선이 세 줄이 된다.
const FAN_GAP := 0.38
const RHYTHM := Vector2(0.25, 1.35) ## 다음 기술까지의 간격에 곱하는 값의 범위
const FEINT := 0.18 ## 쓰려던 기술을 거두고 다른 기술을 쓸 확률
const TRIAL_FEINT := 0.32
const BLINK := 0.35 ## 기술을 쓰기 전에 다른 자리로 옮길 확률
const TRAIL_TIME := 1.0 ## 고속이동이 지나간 자리가 다시 터질 때까지
const DASH_SPEED := 1500.0
const PAGE_GAP := 1.25 ## 책갈피의 장과 장 사이(초)
const MEDITATE := 3.0
const TRIAL_MEDITATE := 2.7 ## 시련에서는 시간이 hurry배로 빨리 간다.
const OPEN := 1.3 ## 명상하는 동안 받는 피해의 배수
const DUST_LINES: Array[float] = [0.4, 0.1] ## 만상서고의 티끌을 쓰는 체력의 비율
const DUST_TIME := 2.0
const DUST_DAMAGE := 0.4
const DUST_FACING := 0.3 ## 바라보는 쪽과 이담연이 있는 쪽이 이만큼 겹치면 보고 있는 것
const DUST_DIM := 5.0
const INFINITY_TIME := 8.0
const UNVEIL_FRAMES: Array[float] = [0.0, 0.4, 0.7, 1.1] ## 안대를 푸는 장면마다 시작하는 때(초). 마지막 장면에서 눈을 뜬다.
const UNVEIL_TIME := 2.2
const EYES := Vector2(2, -41) ## 발에서 눈까지
const CYCLE := 2.0 ## 아오와 아카가 번갈아 나오는 간격
const PULL := 74.0
const AKA_RADIUS := 78.0
const HEAL_EVERY := 15.0 ## 시련: 별빛을 모아 회복하는 간격
const HEAL_TIME := 3.6
const HEAL := 0.12 ## 끊지 못하면 되찾는 최대 체력의 비율
const HEAL_BREAK := 5 ## 이만큼 맞으면 끊긴다.

## 책갈피에 꽂을 수 있는 기술. 보스 -> [그림, 이름]
const PAGES := {
	"queen": ["split", "좌우로 갈라 내려찍기"], "yami": ["danji", "단지"], "jogam": ["ground", "땅다지기"], "argia": ["mud", "진창다지기"],
	"gayeomae": ["cloudcut", "구름베기"], "eka": ["grasp", "알고서도 붙잡는"], "ieum": ["crossing", "베어가르기"], "tanu": ["tanu_slam", "타누ㅡ내려찍기!"],
	"taesun": ["aid", "성검의 빛"], "ruhen": ["harden_up", "단단해지기"], "arganess": ["wheel", "운명의 수레바퀴"], "yukino": ["grip", "그림자의 권능"],
	"trent": ["resonance", "공명"], "unru": ["snail", "소망 :: 우렁각시"], "ruen": ["castle_fall", "카두세우스ㅡ낫"],
	"valentina": ["elefante", "세치오나투라 디 엘레판테"],
	"matthias": ["mat_stamp", "원한 스탬핑"],
	"pilhyeon": ["throw", "투척술"], "seolui": ["sakjal", "작살"], "seonghyeon": ["seong_slam", "이성현ㅡ내려찍기"], "jinyeong": ["jin_crescent", "검기 날리기"], "yehyeon": ["yeh_flame", "멸악의 불꽃"], "yehyeon_butcher": ["yeh_butcher", "광기의 도살"], "yehyeon_myeol": ["yeh_myeol", "멸(滅)"],
	"taehyeon": ["blood_rain", "혈마법ㅡ창의 비"], "rin": ["girders", "철골 낙하"], "rei": ["quirk_cut", "개성 절단"],
	"werna": ["firm_bandage", "단단한 붕대"], "ceres": ["fireworks", "불꽃놀이!"],
	"mable": ["mab_shred", "난도질"], "sila": ["sila_hyeol", "혈전"], "riche": ["ric_sweep", "휩쓸기"], "callisto": ["cal_rib", "간이 늑골"], "cheonhye": ["chh_fleet", "유령 함대"], "timje": ["tj_lance", "선혈의 창"], "anastasia": ["ana_heart", "심장 노리기"], "yongin": ["yj_thunder", "뇌전"], "sisya": ["sis_requiem", "진혼곡"], "eloise": ["el_fall", "낙화"], "shinwoo": ["sw_shots", "세 발의 총성"], "jagong": ["jg_plan", "전략 이행"], "jaro": ["jr_chuk", "척살"], "yoru": ["yo_end", "절명"], "remiel": ["remi_flash", "섬격"],
	"luna": ["luna_medusa", "메두사의 눈"],
	"vector": ["water_prison", "물의 감옥"], "dabi": ["dabi_spread", "번지는 불씨"],
	"sienaid": ["sie_seal", "신성 구현 - 봉인"], "do": ["do_wave", "전진패도::도[刀] 검기"],
	"siren_yukino": ["srn_sword", "마검식 - 파도"], "siren_yukino_requiem": ["srn_requiem", "고통의 레퀴엠"], "siren_yukino_strait": ["srn_strait", "절망의 해협"],
	"": ["telekinesis", "염력"], " ": ["kindle", "작은 불꽃"], "  ": ["sparks", "스파크"],
}

var pages: Array[String] = [] ## 이번에 쓸 책갈피. PAGES의 이름
var is_meditating := false
var infinity := 0.0 ## 무하한이 이어지는 시간

var _page := 0
var _icons: Array[Texture2D] = [] ## 머리 위에 띄울 책갈피 그림
var _rest := 0.0
var _pages_wait := 5.0
var _around := 1.0
var _turn_wait := 0.0
var _dusts := 0 ## 만상서고의 티끌을 쓴 횟수
var _gaze := {} ## 바라보고 있으면 플레이어의 발밑에 뜨는 붉은 자리
var _dust_left := 0.0
var _cycle := 0.0
var _unveil := -1.0 ## 안대를 푸는 동작이 흐른 시간(초). 음수면 하고 있지 않다.
var _is_pull := true
var _heal_wait := HEAL_EVERY * 0.5
var _heal_left := 0.0
var _heal_hits := 0
var _seen_sheet: Texture2D


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 92.0
	skill_interval = 1.7
	_skills = [_ray, _lightstep, _meteor, _branch, _ray]
	_seen_sheet = _sprite.texture
	_sprite.texture = BLIND_SHEET
	_set_motion(BLIND_MOVES, BossMotion.ROWS.damyeon)


func status() -> String:
	if infinity > 0.0:
		return "무하한 %d" % ceili(infinity)
	return "%d" % (pages.size() - _page) if _page < pages.size() else ""


func status_icon() -> String:
	return "page" if infinity <= 0.0 else ""


# --- 변칙 ---

## 박자가 정해져 있지 않다.
func _next_wait() -> float:
	return super() * randf_range(RHYTHM.x, RHYTHM.y)


func _use_skill() -> void:
	if infinity <= 0.0 and _pages_wait > 0.0 and (not trial or _heal_wait > 0.0):
		if randf() < BLINK:
			_blink()
		if randf() < (TRIAL_FEINT if trial else FEINT):
			_feint()
			return
	super()


## 플레이어 둘레의 다른 자리로 순식간에 옮긴다. 다치게 하지는 않는다.
func _blink() -> void:
	var inner := _area.grow(-34)
	var goal := (_player.position + Vector2.from_angle(randf() * TAU) * randf_range(70.0, 120.0)).clamp(inner.position, inner.end)
	_show_line("lightstep", position + CHEST, goal + CHEST, 148.0, true)
	position = goal


## 예고만 보여주고 거둔 뒤, 자리를 옮겨 곧바로 다른 기술을 쓴다.
func _feint() -> void:
	var tricks: Array[Callable] = [_ray, _branch, _meteor]
	tricks.pick_random().call()
	_later.clear()
	_after(randf_range(0.28, 0.45), func():
		danger.clear(self)
		noted.emit("페이크")
		_blink()
		super._use_skill())


## 옆으로 돌다가 갑자기 방향을 바꾼다.
func _walk(delta: float) -> bool:
	if _rest > 0.0:
		return false
	_turn_wait -= delta
	var inner := _area.grow(-30)
	if _turn_wait <= 0.0 or not inner.has_point(position):
		_turn_wait = randf_range(0.4, 1.5)
		_around = [-1.0, 1.0].pick_random()
		keep = randf_range(60.0, 125.0)
	var goal := _player.position + _player.position.direction_to(position).rotated(_around * 0.7) * keep
	position = position.move_toward(goal.clamp(inner.position, inner.end), WALK * stride() * delta)
	return true


func _passive_step(delta: float) -> void:
	_rest = maxf(_rest - delta, 0.0)
	if is_meditating and _rest <= 0.0:
		_motion.land()
	is_meditating = is_meditating and _rest > 0.0
	_pages_wait -= delta
	if trial and _heal_left <= 0.0:
		_heal_wait -= delta
	if _dust_left > 0.0:
		_step_dust(delta)
	if infinity > 0.0:
		_step_infinity(delta)
	if _heal_left > 0.0:
		_step_heal(delta)
	queue_redraw()


func _use_gimmick() -> bool:
	if infinity > 0.0:
		_wait = 0.1 # 아오와 아카가 이어지는 동안에는 다른 기술을 쓰지 않는다.
		return true
	if _dusts < DUST_LINES.size() and hp < max_hp * DUST_LINES[_dusts]:
		_dust()
		return true
	if trial and _heal_wait <= 0.0 and hp < max_hp * 0.9:
		_gather()
		return true
	if _pages_wait <= 0.0:
		_open_book()
		return true
	return false


func _hurry() -> float:
	return Trials.boss("hurry") if trial else 1.0


# --- 빛 ---

func _ray() -> void:
	noted.emit("빛광선")
	var shots := randi_range(2, 3) if trial else 1
	for i in shots:
		_after(i * 0.42, _shoot_ray.bind(0.7 if i == 0 else 0.62))


## 무대 끝까지 곧게 뻗는 빛. 체력이 줄면 부채꼴로 세 줄
func _shoot_ray(time: float) -> void:
	var from := position
	var way := _aim()
	_act("ray", time)
	for i in ([-1, 0, 1] if hp < max_hp * FAN_LINE else [0]):
		var ray := way.rotated(i * FAN_GAP)
		var to := _across(from, ray)[1]
		_warn(DangerShape.line(from, to, RAY_WIDTH), time, 1.8, _show_ray.bind(from, to))


func _show_ray(from: Vector2, to: Vector2) -> void:
	var size := maxf(from.distance_to(to) / RAY_DRAWN, 0.55)
	_effects.play("ray_long", from + CHEST * 0.5, from.angle_to_point(to), size)
	shaken.emit(2.0)


## 빛이 되어 플레이어를 꿰뚫고 지나간다. 지나간 길은 잠시 뒤 한 번 더 터진다.
func _lightstep() -> void:
	noted.emit("고속이동")
	for i in (randi_range(2, 3) if trial else 1):
		_after(i * (0.62 / tempo + 0.1), _streak)


func _streak() -> void:
	var from := position
	var inner := _area.grow(-26)
	var to := (from + _aim() * (from.distance_to(_player.position) + 80.0)).clamp(inner.position, inner.end)
	_act("step", 0.5)
	_warn(DangerShape.line(from, to, 13.0), 0.5, 1.8, func():
		_dash_to = to
		_dash_speed = DASH_SPEED
		_show_line("lightstep", from + CHEST, to + CHEST, 148.0, true)
		_warn(DangerShape.line(from, to, 13.0), TRAIL_TIME, 1.8, func():
			var steps := maxi(int(from.distance_to(to) / 38.0), 1)
			for i in steps + 1:
				_effects.play("carry_hit", from.lerp(to, i / float(steps)), 0.0, 1.1)))


func _meteor() -> void:
	noted.emit("별똥별")
	_act("meteor", 0.9)
	var count := 12 if trial else 8
	for i in count:
		_after(i * 0.07, func():
			var inner := _area.grow(-10)
			var at := _player.position if i % 4 == 0 else (_player.position + Vector2.from_angle(randf() * TAU) * randf_range(34.0, 110.0)).clamp(inner.position, inner.end)
			_fall(at, 0.9))


func _fall(at: Vector2, time: float) -> void:
	_after((time * tempo - 0.24) / tempo, func(): _effects.play("meteor", at + Vector2(0, -34)))
	_warn_circle(at, 23.0, time, 1.8)


## 거대한 나무 도끼로 등 뒤만 빼고 크게 휩쓴다.
func _branch() -> void:
	noted.emit("지식나무의 가지")
	var at := position
	var way := _aim()
	var reach := 150.0 if not trial else 172.0
	_act("branch", 1.2)
	_warn(DangerShape.arc(at, way, reach, deg_to_rad(115)), 1.2, 3.6, func():
		_effects.play("branch", at + CHEST, way.angle(), reach / 116.0)
		shaken.emit(7.0))


# --- 책갈피 ---

## 플레이어가 도감에 적은 보스들의 기술에서 셋을 뽑는다. 모자라면 기초 마법으로 채운다.
func _open_book() -> void:
	noted.emit("책갈피")
	var known: Array[String] = []
	for boss: String in PAGES:
		if boss.strip_edges() != "" and SaveData.wins(_owner_of(boss)) > 0:
			known.append(boss)
	known.shuffle()
	pages = known.slice(0, 3)
	for basic: String in ["", " ", "  "]:
		if pages.size() < 3:
			pages.append(basic)
	pages.shuffle()
	_icons.assign(pages.map(func(page): return Techs.icon(PAGES[page][0])))
	_page = 0
	_pages_wait = randf_range(11.0, 16.0)
	_effects.play("page", position + Vector2(0, -36))
	_act("page", 0.7)
	_after(0.7, _turn_page)


## 그 책갈피의 보스. 이예현은 심판, 도살, 합쳐진 것이, 세이렌::유키노는 파도와 레퀴엠, 해협이 한 장씩 있다.
static func _owner_of(page: String) -> String:
	return "siren_yukino" if page.begins_with("siren_yukino") else page.get_slice("_", 0)


## 한 장을 쓰고 다음 장으로 넘긴다. 셋을 다 쓰면 명상한다.
func _turn_page() -> void:
	if _page >= pages.size():
		_meditate()
		return
	var page := pages[_page]
	_page += 1
	noted.emit(PAGES[page][1])
	_effects.play("page", position + Vector2(0, -36))
	_act("page", 0.85) # 펼친 책에서 한 장을 넘기면 그 기술이 나온다.
	_cast_page(page)
	_after(PAGE_GAP * randf_range(0.75, 1.2), _turn_page)


func _meditate() -> void:
	pages.clear()
	_page = 0
	_rest = TRIAL_MEDITATE if trial else MEDITATE
	_busy = maxf(_busy, _rest / _hurry())
	is_meditating = true
	_motion.wind("pray", _rest / _hurry())
	noted.emit("명상")


func resist(_is_magic: bool) -> float:
	return OPEN if is_meditating else 1.0


func _cast_page(page: String) -> void:
	var at := _player.position
	var from := position
	var way := _aim()
	match page:
		"queen": # 플레이어가 선 칸의 가로줄과 세로줄
			for ray: Vector2 in [Vector2.RIGHT, Vector2.DOWN]:
				_cut(at, ray, 15.0, 0.9, 2.0, Color("b58cf0"))
		"yami":
			var ends := _across(at, way)
			_warn(DangerShape.line(ends[0], ends[1], 17.0), 1.1, 3.0, func():
				_effects.play("danji", at, 0.0, 1.5)
				_effects.line(ends[0], ends[0].direction_to(ends[1]), ends[0].distance_to(ends[1]), Color("f0e4ff")))
		"jogam":
			for i in 3:
				var inner := 16.0 + i * 40.0
				_after(i * 0.4, func(): _warn(DangerShape.ring(from, inner, inner + 28.0), 0.75, 2.0, func(): _effects.play("ground", from, 0.0, (inner + 28.0) / 78.0)))
		"luna": # 시선에 닿으면 잠깐 굳는다.
			_warn(DangerShape.arc(from, way, 120.0, deg_to_rad(38)), 0.95, 1.6, func(): _effects.play("luna_medusa", from + CHEST, way.angle()), func(fighter: Fighter):
				fighter.stunned = maxf(fighter.stunned, 0.8))
		"argia":
			_warn_circle(from.lerp(at, 0.7), 74.0, 0.95, 2.4, func(): _effects.play("mud", from.lerp(at, 0.7), 0.0, 74.0 / 78.0))
		"gayeomae":
			var ends := _across(at, Vector2.from_angle(randf() * PI))
			_warn(DangerShape.line(ends[0], ends[1], 24.0), 1.0, 2.8, func(): _show_line("cloudcut", ends[0], ends[1], 124.0))
		"eka":
			var to := from + way * 170.0
			_warn(DangerShape.line(from, to, 13.0), 0.8, 1.6, func(): _show_line("grasp", from, to, 138.0), func(fighter: Fighter):
				if fighter == _player:
					_player.dash(from + way * 34.0 - _player.position, 0.2))
		"ieum":
			for side in [-1.0, 1.0]:
				var ray := Vector2.from_angle(side * PI / 4.0)
				_warn(DangerShape.line(at - ray * 120.0, at + ray * 120.0, 13.0), 0.75, 2.0, func(): _effects.line(at - ray * 120.0, ray, 240.0, Color("f2c23c")))
		"tanu":
			_warn_circle(at, 42.0, 0.85, 2.4, func(): _effects.play("tanu_slam", at + Vector2(0, 6)))
		"taesun":
			recover(max_hp * 0.03)
			_effects.play("aid", from + Vector2(0, -24))
			_warn(DangerShape.arc(from, way, 100.0, deg_to_rad(40)), 0.8, 1.8, func(): _effects.play("holy", from + CHEST, way.angle(), 1.9))
		"ruhen":
			_effects.play("harden_up", from + CHEST)
			_warn(DangerShape.ring(from, 30.0, 96.0), 0.9, 2.2, func(): _effects.wave(from, 96.0, Color("e8d0a0")))
		"arganess": # 나온 숫자만큼 커진다.
			var face := randi_range(1, 4)
			noted.emit(str(face))
			_effects.play("wheel", from + Vector2(0, -56))
			var radius := 24.0 + face * 13.0
			_warn_circle(at, radius, 1.1, 1.0 + face * 0.5, func(): _effects.play("deathfire", at + Vector2(0, -6), 0.0, radius / 24.0))
		"yukino":
			for i in 3:
				_after(i * 0.3, func():
					var spot := _player.position
					_warn_circle(spot, 28.0, 0.9, 1.5, func(): _effects.play("grip", spot + Vector2(0, -8), 0.0, 1.4), func(fighter: Fighter):
						if fighter == _player:
							_player.snared_left = 1.5))
		"trent":
			_warn(DangerShape.arc(from, way, 96.0, deg_to_rad(78)), 0.8, 2.2, func(): _effects.play("resonance", from + CHEST, way.angle(), 1.85))
		"unru":
			_warn_circle(at, 36.0, 0.85, 2.0, func(): _effects.play("snail", at + Vector2(0, -8), 0.0, 0.8), func(fighter: Fighter):
				if fighter == _player:
					_player.snared_left = 2.0)
		"ruen":
			var reach: float = RuenArms.ARCS.scythe[0]
			_warn(DangerShape.arc(from, way, reach, deg_to_rad(RuenArms.ARCS.scythe[1])), 0.95, 2.6, func(): RuenArms.show(_effects, "scythe", from, way, 1.0, false))
		"valentina":
			for i in 3:
				var spot := from + way * BossValentina.ELEFANTE_STEP * (i + 0.5)
				var sheet := "val_elefante_end" if i == 2 else "val_elefante"
				_warn_circle(spot, 46.0, 0.95 + i * 0.25, 1.6, func(): _effects.play(sheet, spot, way.angle(), 46.0 / BossValentina.DRAWN.val_elefante, false, i % 2 == 1))
		"matthias": # 뛰어올라 내가 선 자리의 큰 원을 내려찍는다.
			var goal := at.clamp(_area.grow(-34).position, _area.grow(-34).end)
			_warn_circle(at, Balance.MAT_PAGE_RADIUS, 1.1, 2.6, func():
				_show_line("lightstep", position + CHEST, goal + CHEST, 148.0, true)
				position = goal
				_effects.play("mat_stamp", at, 0.0, Balance.MAT_PAGE_RADIUS / 78.0)
				shaken.emit(6.0))
		"pilhyeon":
			for i in 3:
				var ray := way.rotated((i - 1) * 0.3)
				_warn(DangerShape.line(from, from + ray * 190.0, 8.0), 0.85, 1.7, func(): _effects.line(from, ray, 190.0, Color("d8dce8")))
		"seolui": # 맞으면 끌려온다.
			var to := from + way * maxf(190.0, from.distance_to(at) + 30.0)
			_warn(DangerShape.line(from, to, 11.0), 0.85, 2.0, func(): _show_line("sakjal", from + CHEST, to + CHEST, 120.0), func(fighter: Fighter):
				if fighter == _player:
					_player.dash(from + way * 34.0 - _player.position, 0.2))
		"seonghyeon": # 같은 자리를 한 번 더 내려찍는다.
			for i in 2:
				_after(i * 0.45, func(): _warn_circle(at, 38.0 + i * 14.0, 0.85, 1.7, func(): _effects.play("seong_slam", at, 0.0, (38.0 + i * 14.0) / 44.0)))
		"jinyeong": # 둘을 날리고, 이어서 더 큰 하나를 날린다.
			for i in 3:
				var half := 24.0 if i == 2 else 13.0
				_after(i * 0.4, func():
					var start := position
					var ray := _aim()
					_warn(DangerShape.line(start, start + ray * 230.0, half), 0.8, 1.5, func(): _effects.fly("jin_crescent", start + CHEST * 0.5, ray, 210.0, 0.32, Color.WHITE, half / BossJinyeong.CRESCENT_DRAWN * 1.3)))
		"yehyeon": # 앞을 흰 불꽃으로 덮는다.
			_warn(DangerShape.arc(from, way, 135.0, deg_to_rad(42)), 0.95, 1.8, func(): _effects.play("yeh_flame", from + CHEST * 0.5, way.angle(), 135.0 / YehyeonSkills.FLAME_DRAWN, false, way.x < 0.0))
		"yehyeon_butcher":
			_warn_circle(from, 92.0, 1.0, 2.0, func(): _effects.play("yeh_spin", from + CHEST * 0.5, 0.0, 92.0 / YehyeonSkills.SPIN_DRAWN))
		"yehyeon_myeol": # 띠를 베고, 잠시 뒤 같은 띠에서 불꽃이 솟는다.
			var to := from + way * 220.0
			_warn(DangerShape.line(from, to, 18.0), 0.85, 1.6, func():
				_show_line("yeh_dash", from + CHEST * 0.5, to + CHEST * 0.5, YehyeonSkills.DASH_DRAWN, true)
				_warn(DangerShape.line(from, to, 18.0), 0.9, 1.6, func(): BossYehyeon.show_fire(_effects, from, to)))
		"sila": # 고리가 넓게 퍼진다. 바짝 붙으면 닿지 않는다.
			_warn(DangerShape.ring(from, Balance.VBOSS_HYEOL.x, Balance.VBOSS_HYEOL.y), 1.05, 1.7, func(): _effects.play("sila_hyeol", from, 0.0, Balance.VBOSS_HYEOL.y / SilaSkills.HYEOL_DRAWN, false, false, BossSila.DARK))
		"riche": # 넓은 반원을 쓸고, 한 박자 뒤 반대쪽을 쓴다.
			for i in 2:
				var side := way if i == 0 else -way
				_after(i * 0.55, func(): _warn(DangerShape.arc(from, side, 90.0, deg_to_rad(92)), 0.95, 1.6, func(): _effects.play("ric_sweep", from + CHEST * 0.5, side.angle(), 90.0 / RicheSkills.SWEEP_DRAWN, false, side.x < 0.0)))
		"callisto": # 간이 늑골: 발밑에서 갈비뼈가 솟고, 한 박자 뒤 옮겨 간 자리에서 한 번 더 솟는다.
			for i in 3:
				_after(i * 0.5, func():
					var spot := _player.position
					_warn_circle(spot, 34.0, 0.9, 1.4, func(): _effects.play("cal_cage", spot + CallistoSkills.CAGE, 0.0, 1.5)))
		"cheonhye": # 유령 함대: 가로줄 다섯에 포탄이 지나간다. 사이의 줄은 비어 있다.
			var side := 1.0 if way.x >= 0.0 else -1.0
			for i in 5:
				var row := _across(Vector2(_area.get_center().x, clampf(_player.position.y + (i - 2) * 52.0, _area.position.y + 8.0, _area.end.y - 8.0)), Vector2(side, 0))
				_warn(DangerShape.line(row[0], row[1], 13.0), 1.15, 1.6, func():
					_effects.fly("chh_shot", row[0] + CHEST * 0.5, Vector2(side, 0), row[0].distance_to(row[1]), 0.3))
		"timje": # 선혈의 창: 창 셋이 차례로 나를 겨눈다.
			for i in 3:
				_after(i * 0.45, func():
					var ray := _aim()
					_warn(DangerShape.line(from, from + ray * Balance.TBOSS_LANCE.x, 11.0), 1.0, 1.4, func(): _effects.fly("tj_lance", from + CHEST * 0.5, ray, Balance.TBOSS_LANCE.x, 0.22)))
		"anastasia": # 심장 노리기. 줄 둘이 나를 사이에 두고 벌어진다.
			for i in 2:
				var ray := way.rotated(deg_to_rad(Balance.ABOSS_HEART_SPREAD) * (i - 0.5))
				var end := from + ray * Balance.ABOSS_HEART.x
				_warn(DangerShape.line(from, end, Balance.ABOSS_HEART.y), 1.0, 1.7, func():
					_effects.line(from + CHEST, ray, Balance.ABOSS_HEART.x, Color("ffd0c0"))
					_effects.fly("ana_bolt", from + CHEST, ray, Balance.ABOSS_HEART.x, 0.12, Color.WHITE, 1.4)
					_effects.play("ana_loose", from + CHEST, ray.angle(), 1.2))
		"yongin": # 뇌전: 내 둘레에 번개 여섯이 안쪽부터 차례로 떨어진다.
			var spots := BossYongin.thunder_spots(at, way, Balance.YJ_BOSS_THUNDER_COUNT, _area)
			for i in spots.size():
				_after(i * Balance.YJ_BOSS_THUNDER.z, func():
					_warn_circle(spots[i], Balance.YJ_BOSS_THUNDER.x, 0.9, 1.3, func(): BossYongin.show_thunder(_effects, spots[i])))
		"sisya": # 진혼곡: 가는 줄 여섯이 차례로 나를 가로지른다.
			var turn := randf() * PI
			for i in 6:
				_after(i * 0.32, func():
					var ray := Vector2.from_angle(turn + PI * 0.62 * i)
					var spot := _player.position + ray.orthogonal() * (20.0 * (i % 2))
					var ends: Array[Vector2] = [spot - ray * 130.0, spot + ray * 130.0]
					_warn(DangerShape.line(ends[0], ends[1], 11.0), 0.95, 1.2, func(): _show_line("sis_requiem", ends[0] + CHEST * 0.5, ends[1] + CHEST * 0.5, BossSisya.LINE_DRAWN, true)))
		"eloise": # 낙화: 발밑에 빛줄기 셋이 차례로 떨어진다.
			for i in 3:
				_after(i * Balance.ELBOSS_FALL_GAP, func():
					var spot := _player.position
					_warn_circle(spot, Balance.ELBOSS_FALL_RADIUS, 0.95, 1.2, func(): BossEloise.show_beam(_effects, spot)))
		"shinwoo": # 세 발의 총성: 발밑을 노리는 작은 원 셋
			for i in 3:
				_after(i * 0.3, func():
					var spot := _player.position
					_warn_circle(spot, Balance.SWBOSS_SHOT_RADIUS, 0.85, 1.2, func():
						_effects.span("sw_burst", position + CHEST, spot)
						_effects.play("sw_shots", spot)))
		"jagong": # 전략 이행: 바둑판의 칸이 번갈아 두 번 터진다.
			var cell := Balance.JGBOSS_CELL
			var corner := _player.position - Vector2.ONE * cell * 1.5
			for turn in 2:
				var boxes: Array[Rect2] = []
				for spot in 9:
					if spot % 2 == turn:
						boxes.append(Rect2(corner + Vector2(spot % 3, spot / 3) * cell, Vector2.ONE * cell).grow(-1.0))
				_after(turn * 1.1, func():
					_warn(BossJagong._boxes(boxes), 1.0, 1.4, func():
						for box in boxes:
							_effects.play("jg_cell", box.get_center())))
		"jaro": # 척살: 긴 줄이 무대 끝까지 꿰뚫고, 한 박자 뒤 옮겨 간 쪽으로 한 번 더 꿰뚫는다.
			for i in 2:
				_after(i * 0.6, func():
					var start := position
					var end := _across(start, start.direction_to(_player.position))[1]
					_warn(DangerShape.line(start, end, Balance.JR_CHUK_HALF), 1.0, 1.7, func(): _show_line("jr_chuk", start + CHEST * 0.5, end + CHEST * 0.5, 196.0, true)))
		"yoru": # 절명: 긴 띠가 무대를 가르고, 잔상이 같은 자리를 한 번 더 벤다.
			var ends := _across(_player.position, way)
			for i in 2:
				_after(i * 1.05, func():
					_warn(DangerShape.line(ends[0], ends[1], Balance.YOBOSS_END), 1.0, 1.6, func(): _show_line("yo_end", ends[0] + CHEST * 0.5, ends[1] + CHEST * 0.5, BossYoru.END_DRAWN, true)))
		"remiel": # 긴 줄이 나를 가로지르고, 한 박자 뒤 다른 쪽에서 한 번 더 가로지른다.
			for i in 2:
				_after(i * 0.45, func():
					var ends := _across(_player.position, way.rotated(PI * 0.4 * i))
					_warn(DangerShape.line(ends[0], ends[1], Balance.REMI_FLASH_HALF), 0.85, 1.7, func(): _show_flash(ends[0] + CHEST * 0.5, ends[1] + CHEST * 0.5)))
		"mable": # 나를 지나는 긴 띠 셋을 차례로 벤다.
			for i in 3:
				_after(i * 0.38, func():
					var spot := _player.position
					var ray := Vector2.from_angle(way.angle() + PI * 0.62 * i) * 130.0
					_warn(DangerShape.line(spot - ray, spot + ray, 14.0), 0.95, 1.5, func(): _show_line("mab_shred", spot - ray + CHEST * 0.5, spot + ray + CHEST * 0.5, MableSkills.SHRED_DRAWN, true)))
		"rin": # 엇갈려 떨어지는 철골 세 개
			for i in 3:
				_after(i * 0.45, func():
					var spot := _player.position
					var ray := Vector2.from_angle(randf() * PI)
					_warn(DangerShape.line(spot - ray * 90.0, spot + ray * 90.0, 13.0), 1.0, 2.2, func(): _effects.play("iron_girder", spot, ray.angle())))
		"rei": # 두 줄이 X자로 가른다.
			var turn := randf_range(0.4, PI / 2.0 - 0.4)
			for ray: Vector2 in [Vector2.from_angle(turn), Vector2.from_angle(PI - turn)]:
				_warn(DangerShape.line(at - ray * 120.0, at + ray * 120.0, 15.0), 0.95, 2.2, func(): _effects.play("quirk_line", at, ray.angle(), 0.8))
		"taehyeon": # 그때그때 발밑을 노리는 창 네 자루
			for i in 4:
				_after(i * 0.4, func():
					var spot := _player.position
					_warn_circle(spot, 25.0, 0.85, 1.6, func(): _effects.play("blood_spear", spot + Vector2(0, -34))))
		"werna": # 맞으면 붕대에 감겨 느려진다.
			_warn(DangerShape.line(from, from + way * Balance.MEDIC_WRAP.x, Balance.MEDIC_WRAP.y), 0.85, 1.9, func(): _effects.play("firm_bandage", from + CHEST, way.angle(), Balance.MEDIC_WRAP.x / Balance.BANDAGE_DRAWN), func(fighter: Fighter):
				if fighter == _player:
					_player.tangled_left = Balance.MEDIC_WRAP_SLOW)
		"ceres": # 바깥의 넷이 차례로 터지고 가운데가 마지막에 터진다.
			var turn := randf() * TAU
			for i in 5:
				var spot := at + (Vector2.ZERO if i == 4 else Vector2.from_angle(turn + TAU * i / 4.0) * 62.0)
				_warn_circle(spot, 34.0, 0.9 + i * 0.25, 1.8, func(): _effects.play("firework", spot, 0.0, 34.0 / BossCeres.WORK_DRAWN))
		"vector": # 맞으면 물방울에 갇힌다.
			_warn_circle(at, Balance.VBOSS_PRISON_RADIUS, 1.0, 1.4, func(): _effects.play("paleer_bubble", at + Vector2(0, -8), 0.0, Balance.VBOSS_PRISON_RADIUS / BossVector.BUBBLE_DRAWN), func(fighter: Fighter):
				if fighter == _player:
					_player.trap(Balance.VBOSS_PRISON_HOLD))
		"dabi": # 터진 뒤 넷으로 갈라져 한 번 더 터진다.
			_warn_circle(at, Balance.DBOSS_SPREAD_RADIUS, 0.9, 2.0, func():
				_effects.play("paleer_fire", at, 0.0, Balance.DBOSS_SPREAD_RADIUS / BossDabi.BURST_DRAWN)
				for i in 4:
					var spot := at + Vector2.from_angle(PI / 4.0 + i * PI / 2.0) * Balance.DBOSS_SEED_FAR
					_warn_circle(spot, Balance.DBOSS_SEED_RADIUS, Balance.DBOSS_SEED_TIME, 1.6, func(): _effects.play("paleer_fire", spot, 0.0, Balance.DBOSS_SEED_RADIUS / BossDabi.BURST_DRAWN)))
		"sienaid": # 맞으면 가둬져 잠깐 걷지 못한다.
			_warn_circle(at, Balance.PRIEST_SEAL_RADIUS, 0.9, 1.9, func(): _effects.play("sie_seal", at, 0.0, Balance.PRIEST_SEAL_RADIUS / BossSienaid.SEAL_DRAWN), func(fighter: Fighter):
				if fighter == _player:
					_player.snared_left = 1.0)
		"do": # 가운데가 먼저, 양옆이 뒤따른다.
			for i in 3:
				var start := from + way.orthogonal() * (i - 1) * 32.0
				_warn(DangerShape.line(start, start + way * 260.0, 15.5), 0.85 + (0.0 if i == 1 else 0.5), 1.9, func(): _effects.play("do_wave", start + way * 130.0, way.angle(), 260.0 / BossSienaid.WAVE_DRAWN, false, way.x < 0.0))
		"siren_yukino": # 넓은 파도가 곧게 달려온다.
			_warn(DangerShape.line(from, from + way * Balance.SBOSS_TIDE.x, Balance.SBOSS_TIDE.y), 0.95, 1.7, func(): BossSiren.show_tide(_effects, from, way, Balance.SBOSS_TIDE))
		"siren_yukino_requiem": # 안쪽 원이 터진 뒤 바깥 고리가 터진다.
			var size := Balance.SBOSS_MOURN
			_warn_circle(at, size.x, 1.3, 1.6, func():
				BossSiren.show_requiem(_effects, at, size.x * 0.62, 6)
				_warn(DangerShape.ring(at, size.x, size.y), Balance.SBOSS_MOURN_NEXT, 1.6, func(): BossSiren.show_requiem(_effects, at, (size.x + size.y) / 2.0, 12)))
		"siren_yukino_strait": # 물길 두 줄만 빼고 모두 가라앉는다.
			var shape := DangerShape.between(_area, BossSiren.lanes_near(_area, at.x, 2))
			_warn(shape, Balance.SBOSS_STRAIT_TIME, 2.0, func(): BossSiren.show_strait(_effects, _area, shape))
		"":
			_warn_circle(at, 34.0, 0.7, 1.5, func(): _effects.play("telekinesis", at + Vector2(0, -8), 0.0, 1.2), func(fighter: Fighter):
				if fighter == _player:
					_player.dash(from.direction_to(at) * 70.0, 0.2))
		" ":
			for i in 3:
				var spot := at + way.rotated(PI / 2.0) * (i - 1) * 46.0
				_warn_circle(spot, 24.0, 0.8, 1.6, func(): _effects.play("kindle", spot + Vector2(0, -10), 0.0, 1.5))
		"  ":
			for i in 5:
				_after(i * 0.13, func():
					var spot := _player.position
					_warn_circle(spot, 17.0, 0.65, 1.3, func(): _effects.play("sparks", spot + Vector2(0, -12), 0.0, 1.2)))


## 섬격의 그림. 긴 줄에 맞춰 한 장을 늘이면 빨간 영역보다 굵어져서, 여러 장을 이어 차례로 그린다.
func _show_flash(from: Vector2, to: Vector2) -> void:
	var count := maxi(roundi(from.distance_to(to) / RemielSkills.FLASH_DRAWN), 1)
	for i in count:
		_after(i * 0.03, func(): _show_line("remi_flash", from.lerp(to, i / float(count)), from.lerp(to, (i + 1.0) / count), RemielSkills.FLASH_DRAWN, true))


# --- 만상서고의 티끌 ---

## 화면 가장자리부터 어두워지고, 다 어두워지는 순간 이담연을 바라보고 있으면 크게 다친다.
## 바라보는 동안에는 발밑이 붉어서 지금 보고 있는지 알 수 있다.
func _dust() -> void:
	_dusts += 1
	noted.emit("만상서고의 티끌")
	_dust_left = DUST_TIME
	_motion.wind("rise", DUST_TIME / _hurry())
	_busy = maxf(_busy, DUST_TIME + 0.1)
	closing.emit(DUST_TIME / _hurry())


func _is_watched() -> bool:
	return not _player.is_hidden() and _player.facing.normalized().dot(_player.position.direction_to(position)) > DUST_FACING


func _step_dust(delta: float) -> void:
	_dust_left -= delta
	_busy = maxf(_busy, 0.1)
	var watched := _is_watched()
	if not watched and not _gaze.is_empty():
		_close_eye()
	elif watched:
		if _gaze.is_empty():
			_gaze = danger.add_moving_circle(_player.position, 20.0)
		_gaze.center = _player.position
	if _dust_left > 0.0:
		return
	_close_eye()
	_strike = STRIKE_TIME
	_motion.land()
	if watched:
		blow_weight = Balance.BLOW_HEAVY
		_player.take_damage(_player.stats.max_hp() * DUST_DAMAGE, self)
		_player.dimmed_left = DUST_DIM


func _close_eye() -> void:
	if not _gaze.is_empty():
		danger.remove_moving(_gaze)
		_gaze = {}


# --- 안대를 벗은 뒤 ---

## 안대를 벗으면 무하한에 싸여 잠깐 아무 피해도 받지 않는다.
func _on_second() -> void:
	infinity = INFINITY_TIME
	_cycle = 0.4
	_is_pull = true
	skill_interval = 1.35
	_unveil = 0.0
	_busy = UNVEIL_TIME
	_sprite.texture = UNVEIL_SHEET
	_motion.wind("unveil", UNVEIL_FRAMES[-1])


## 안대를 풀어 내리고, 던져 버리며 금빛 눈을 뜬다.
func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	if _unveil < 0.0:
		return
	var before := _unveil
	_unveil += delta
	var opens: float = UNVEIL_FRAMES[-1]
	var side := -1.0 if _sprite.flip_h else 1.0
	if before < opens and _unveil >= opens:
		noted.emit("육안")
		_motion.texture = SEEN_MOVES
		_motion.strike("unveil")
		_effects.play("unveil", position + EYES * Vector2(side, 1.0))
		opened.emit()
	if _unveil >= UNVEIL_TIME:
		_unveil = -1.0
		_sprite.texture = _seen_sheet
		_effects.play("blindfold_off", position + Vector2(-32.0 * side, -18.0))
		return
	_sprite.frame = UNVEIL_FRAMES.filter(func(at): return at <= _unveil).size() - 1


func _step_infinity(delta: float) -> void:
	if _unveil >= 0.0:
		return
	infinity = maxf(infinity - delta, 0.0)
	_cycle -= delta
	if _cycle > 0.0 or infinity < 1.2:
		return
	_cycle = CYCLE / 2.0
	if _is_pull:
		_pull()
	else:
		_push()
	_is_pull = not _is_pull


## 아오: 푸른 점으로 끌어당긴다. 다치지는 않는다.
func _pull() -> void:
	noted.emit("아오")
	var center := position
	_effects.play("ao", center + CHEST)
	_act("ao", 0.55)
	_warn_circle(center, 150.0, 0.55, 0.4, func(): _effects.play("ao", center + CHEST, 0.0, 1.4), func(fighter: Fighter):
		if fighter == _player:
			var gap := center - _player.position
			_player.dash(gap.limit_length(minf(PULL, maxf(gap.length() - 26.0, 0.0))), 0.22))


## 아카: 붉은 점이 터지며 밀쳐낸다.
func _push() -> void:
	noted.emit("아카")
	var center := position
	_act("aka", 0.8)
	_warn_circle(center, AKA_RADIUS, 0.8, 2.4, func():
		_effects.play("aka", center + CHEST, 0.0, AKA_RADIUS / 74.0)
		shaken.emit(5.0), func(fighter: Fighter):
			if fighter == _player:
				_player.dash(center.direction_to(_player.position) * 60.0, 0.18))


func dodges() -> bool:
	return infinity > 0.0


func hit(amount: float, push: Vector2) -> bool:
	if infinity > 0.0:
		return false
	if _heal_left > 0.0:
		_heal_hits += 1
		if _heal_hits >= HEAL_BREAK:
			_heal_left = 0.0
			_busy = 0.0
			noted.emit("끊겼다")
			stun(1.5)
	return super(amount, push)


func lose(amount: float) -> bool:
	if infinity > 0.0:
		return false
	var is_down := super(amount)
	if trial and _stagger > 0.0: # 시련에서는 흐트러지는 순간 털어 내고 안대를 벗는다.
		_stagger = 0.0
		_on_second()
	return is_down


# --- 시련 ---

func _trial_skills() -> Array[Callable]:
	return [_barrage, _echoes, _spiral]


## 별빛을 모아 회복한다. 여러 번 맞히면 끊긴다.
func _gather() -> void:
	noted.emit("별빛을 모은다")
	_heal_left = HEAL_TIME
	_motion.wind("rise", HEAL_TIME / _hurry())
	_heal_hits = 0
	_heal_wait = HEAL_EVERY
	_effects.play("heal", position + Vector2(0, -26), 0.0, 1.3)


func _step_heal(delta: float) -> void:
	var before := _heal_left
	_heal_left = maxf(_heal_left - delta, 0.0)
	_busy = maxf(_busy, 0.1)
	recover(max_hp * HEAL * delta / HEAL_TIME)
	if _heal_left <= 0.0:
		_motion.land()
	if int(before / 0.4) != int(_heal_left / 0.4):
		_effects.play("heal", position + Vector2(0, -26), 0.0, 1.3)


## 자리를 옮기며 빛광선을 다섯 번 잇달아 쏜다. 박자가 매번 다르다.
func _barrage() -> void:
	noted.emit("빛광선ㅡ연사")
	var at := 0.0
	for i in 5:
		_after(at, func():
			_blink()
			_shoot_ray(0.72))
		at += randf_range(0.35, 0.85)


## 빛으로 만든 분신 셋과 함께 사방에서 한꺼번에 쏜다.
func _echoes() -> void:
	noted.emit("잔상")
	var turn := randf() * TAU
	for i in 4:
		var inner := _area.grow(-24)
		var from := (_player.position + Vector2.from_angle(turn + TAU * i / 4.0) * 118.0).clamp(inner.position, inner.end)
		if i == 0:
			position = from
		else:
			_show_ghost(from)
		_effects.play("voice", from + CHEST, 0.0, 0.22)
		if i == 0:
			_act("ray", 0.85)
		_after(i * 0.16, func():
			var to := _across(from, from.direction_to(_player.position))[1]
			_warn(DangerShape.line(from, to, RAY_WIDTH), 0.85, 2.0, _show_ray.bind(from, to)))


## 잠깐 서 있다 사라지는 빛의 분신
func _show_ghost(at: Vector2) -> void:
	shown.emit("_show_ghost", [at])
	var ghost := Sprite2D.new()
	ghost.texture = _sprite.texture
	ghost.hframes = _sprite.hframes
	ghost.frame = Pose.READY
	ghost.offset = _sprite.offset
	ghost.flip_h = _player.position.x < at.x
	ghost.top_level = true
	ghost.position = at
	ghost.modulate = Color(2.2, 1.9, 1.2, 0.0)
	add_child(ghost)
	var tween := ghost.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.75, 0.15)
	tween.tween_interval(0.75)
	tween.tween_property(ghost, "modulate:a", 0.0, 0.25)
	tween.tween_callback(ghost.queue_free)


## 별똥별이 나선을 그리며 안에서 밖으로, 또는 밖에서 안으로 떨어진다.
func _spiral() -> void:
	noted.emit("별의 나선")
	_act("meteor", 0.9)
	var middle := _player.position
	var turn := randf() * TAU
	var inward := randf() < 0.5
	var side: float = [-1.0, 1.0].pick_random()
	for i in 18:
		_after(i * 0.08, func():
			var far := (17 - i if inward else i) * 7.0
			var at := middle + Vector2.from_angle(turn + side * i * 0.72) * far
			if _area.has_point(at):
				_fall(at, 0.9))


# --- 몸 ---

func _stop() -> void:
	super()
	_dust_left = 0.0
	_heal_left = 0.0
	_rest = 0.0
	is_meditating = false
	pages.clear()
	_page = 0
	_close_eye()


## 머리 위의 책갈피 세 장, 둘레의 무하한, 명상하는 빛
func _draw() -> void:
	for i in pages.size():
		var at := Vector2(-39 + i * 27, -112).round()
		var is_used := i < _page
		draw_rect(Rect2(at - Vector2.ONE, Vector2(26, 26)), LIGHT if i == _page else Color("3a2c22"))
		draw_texture(_icons[i], at, Color(0.3, 0.28, 0.3) if is_used else Color.WHITE)
	if infinity > 0.0:
		for i in 48:
			var turn := TAU * i / 48.0 + _time * 0.8
			var wide := 30.0 + sin(_time * 3.0 + i) * 1.5
			draw_rect(Rect2((Vector2(0, -26) + Vector2.from_angle(turn) * Vector2(wide, wide * 1.15)).round(), Vector2.ONE * (2.0 if i % 4 == 0 else 1.0)), Color("9fd8ff") if i % 3 else Color.WHITE)
	if is_meditating:
		for i in 12:
			var up := fposmod(_time * 16.0 + i * 5.3, 46.0)
			draw_rect(Rect2(Vector2(sin(i * 2.4) * 20.0, -up).round(), Vector2.ONE * 2.0), Color(LIGHT, 1.0 - up / 46.0))
