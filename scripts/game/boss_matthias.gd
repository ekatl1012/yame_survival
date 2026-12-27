class_name BossMatthias
extends OfficeBoss
## 마티아스: 맞을 때마다 원한 장부가 쌓여 더 아파지고 단단해진다. 기술을 쓸수록 레바테인의 봉인이 풀리고, 모두 풀리면 검을 던진 뒤 그리로 돌진한다.
## 불의의 시련에서는 맞으면 곧바로 되받아친다.

signal shaken(power: float)

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_matthias.png")
const SWORD := preload("res://assets/effects/mat_sword.png")
const SWORD_FRAMES := 4
const SWORD_FOOT := 26.0 ## 그림의 가운데에서 검이 꽂힌 바닥까지
const LEDGER := preload("res://assets/ui/count_mat_ledger.png")
const SEALS: Array[Texture2D] = [preload("res://assets/ui/count_mat_seal.png"), preload("res://assets/ui/count_mat_seal1.png"), preload("res://assets/ui/count_mat_seal2.png"), preload("res://assets/ui/count_mat_seal3.png")]
const TINT := Color(0.82, 0.7, 0.86) ## 빨간 자리와 내 검의 불꽃에 헷갈리지 않게 보랏빛으로 가라앉힌다.
const DRAWN := {"mat_come": 45.0, "mat_circle": 78.0, "mat_dash": 150.0} ## 그림 속 반지름이나 길이
const UNWRAPS: Array[String] = ["포장지 한 장 벗겨 볼까!", "하하, 한 장 더!!!", "여기 까지 벗기는 것도 오랜만이군!!!"]
const PIP := Vector2(5, 4)
const PIP_COLOR := Color("a878e0")
const PIP_OFF := Color("4a3c58")
const PIP_HOT := Color("ff9a3c") ## 봉인이 모두 풀렸을 때의 칸
const HEAD := -80.0 ## 봉인 칸을 그리는 높이

var ledger := 0 ## 원한 장부
var seal := Balance.MAT_BOSS_SEAL ## 남은 봉인
var opened := 0 ## 벗긴 포장의 수

var _fair_speed := BossValentina.FAIR_SPEED
var _ledger_wait := 0.0
var _bulls_wait := 0.0
var _is_bulls := false ## 불스아이군!!!을 쓰는 동안
var _rest := 0.0
var _grudge := false ## 시련: 맞아서 되받아칠 차례
var _grudge_wait := 0.0
var _grudge_at: Player ## 때린 사람
var _kept_wait := 0.0 ## 반격이 끼어들기 전에 다음 기술까지 남아 있던 시간
var _kept_chain := 0
var _is_back := false ## 이리 와라!!!를 앞뒤로 번갈아 벤다.
var _sword := Sprite2D.new() ## 꽂힌 레바테인


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	faction = "finger"
	keep = 60.0
	skill_interval = Balance.MAT_BOSS_INTERVAL
	max_hp *= Balance.MAT_BOSS_HP
	hp = max_hp
	if trial:
		seal = Balance.MAT_BOSS_SEAL_TRIAL
	_skills = [_come, _spin, _fun, _stamp]
	_set_motion(MOVES, BossMotion.ROWS.matthias)
	_motion.texture_changed.connect(_ready_sword)
	_fair_speed += BossValentina.FAIR_SPEED_STEP * maxi(wave - 10, 0)
	_sword.texture = SWORD
	_sword.hframes = SWORD_FRAMES
	_sword.offset.y = -SWORD_FOOT
	_sword.top_level = true
	_sword.visible = false
	add_child(_sword)


func status() -> String:
	return "%d  봉인 %d" % [ledger, seal] + ("  숨 고르기" if _rest > 0.0 else "")


func status_icon() -> String:
	return "mat_ledger"


## 돌진하는 동안에는 걷지 않는다.
func _walk(delta: float) -> bool:
	return super(delta) if _dash_speed <= 0.0 else false


func _ghost_color() -> Color:
	return Color(0.66, 0.45, 0.9)


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	_sword.frame = int(_time * 8.0) % SWORD_FRAMES
	queue_redraw()


func _passive_step(delta: float) -> void:
	_bulls_wait = maxf(_bulls_wait - delta, 0.0)
	if trial: # 시련에서 빨라지는 것은 불스아이가 돌아오는 때뿐이다.
		delta /= Trials.boss("hurry")
	_rest = maxf(_rest - delta, 0.0)
	_grudge_wait = maxf(_grudge_wait - delta, 0.0)


## 흐트러져 있어도 장부의 간격은 흐른다.
func _tick(delta: float) -> bool:
	_ledger_wait = maxf(_ledger_wait - delta, 0.0)
	return super(delta)


# --- 원한 장부 ---

func _against(_fighter: Fighter) -> float:
	return (1.0 + ledger * Balance.MAT_BOSS_LEDGER_EACH) * (1.0 + Balance.MAT_BOSS_UNWRAP_POWER[opened])


func reduce(amount: float) -> float:
	return super(amount) * (1.0 - minf(ledger * Balance.MAT_BOSS_LEDGER_EACH, Balance.MAT_BOSS_LEDGER_GUARD))


## 상태 이상과 딸린 피해는 lose()로 바로 들어와서 장부에 적히지 않는다.
func hit(amount: float, push: Vector2) -> bool:
	if super(amount, push):
		return true
	if _rest > 0.0:
		return false
	if _ledger_wait <= 0.0:
		_ledger_wait = Balance.MAT_BOSS_LEDGER_GAP
		ledger += 1
	if is_grudging():
		_grudge = true
		_grudge_at = _player
		_kept_wait = _wait
		_kept_chain = _chain
		_wait = 0.0 # 하던 기술이 끝나는 대로 되받아친다.
	return false


## 시련: 맞으면 되받아칠 준비가 되어 있는지. 머리 위의 장부가 빛난다.
func is_grudging() -> bool:
	return trial and not _grudge and _grudge_wait <= 0.0 and _rest <= 0.0 and not _is_bulls and is_able()


# --- 봉인 ---

## 공격 기술을 쓸 때마다 하나씩 풀린다.
func _loosen() -> void:
	seal = maxi(seal - 1, 0)


func lose(amount: float) -> bool:
	var was_second := second
	var is_down := super(amount)
	if second and not was_second and not is_down: # 치기 어림: 남은 봉인이 한 번에 풀린다.
		seal = 0
	return is_down


func _on_second() -> void:
	noted.emit("치기 어림")
	skill_interval *= Balance.MAT_BOSS_SECOND


func _use_gimmick() -> bool:
	if _grudge:
		_pay_back()
		return true
	for i in [2, 1, 0]: # 한 번에 여러 겹이 풀렸으면 마지막 것만 쓴다.
		if opened <= i and seal <= Balance.MAT_BOSS_UNWRAP_AT[i]:
			_unwrap(i)
			return true
	if seal <= 0 and _bulls_wait <= 0.0:
		_bullseye()
		return true
	return false


## 포장지 한 장 벗겨 볼까!, 하하, 한 장 더!!!, 여기 까지 벗기는 것도 오랜만이군!!!: 봉인이 터지며 둘레를 날린다. 단계마다 넓어진다.
func _unwrap(turn: int) -> void:
	noted.emit(UNWRAPS[turn])
	opened = turn + 1
	if turn == 2: # 곧바로 불스아이군!!!이 이어진다.
		_bulls_wait = 0.0
		_wait = 0.4
	var at := position
	var radius := Balance.MAT_BOSS_UNWRAP_RADIUS[turn]
	var time := _fair(radius - Enemy.BODY_GAP, Balance.MAT_BOSS_UNWRAP_TIME)
	var move: String = ["unwrap", "unwrap2", "unwrap3"][turn]
	_act(move, time)
	_carry(opened)
	_blow_circle(at, radius, time, Balance.MAT_BOSS_UNWRAP_RATIO[turn], func():
		_effects.play("mat_unwrap%d" % (turn + 1), at, 0.0, radius / DRAWN.mat_circle, false, false, TINT)
		shaken.emit(4.0 + turn))


## 등에 멘 레바테인의 모습을 바꾼다. 포장을 벗기는 동작은 어느 그림에서나 같아서 시작할 때 바꿔도 이어진다.
func _carry(stage: int) -> void:
	var form: Dictionary = HeroSprite.MATTHIAS_SWORDS[stage]
	_sprite.texture = form.sheet
	_motion.texture = MoveSheets.take(form.moves)


## 지금 멘 검과 다음에 멜 검의 그림만 들고 있는다. 다 풀린 검(3)과 던져서 등에 없는 모습(4)은 번갈아 쓴다.
func _ready_sword() -> void:
	var paths := HeroSprite.MATTHIAS_SWORDS.map(func(form): return form.moves)
	var stage := mini(paths.find(_motion.texture.resource_path), paths.size() - 2)
	MoveSheets.swap(paths, paths.slice(stage, stage + 2))


# --- 예고 ---

## 빨간 자리에서 way_out만큼 걸어 나올 시간보다 예고가 짧지 않게 한다. 시련에서는 봐주지 않는다.
func _fair(way_out: float, time: float) -> float:
	return time if trial else maxf(time, (BossValentina.NOTICE + way_out / _fair_speed) / tempo)


## 모양을 예고하고 때린다. 봉인이 모두 풀렸으면 준 피해의 일부만큼 화상을 입힌다.
func _blow(shape: DangerShape, time: float, ratio: float, show: Callable) -> void:
	_warn(shape, time, ratio, show, _scorch)


func _blow_circle(center: Vector2, radius: float, time: float, ratio: float, show: Callable) -> void:
	_warn_circle(center, radius, time, ratio, show, _scorch)


## 플레이어의 화상은 이웃 보스의 출혈처럼 조금씩 체력을 깎는다. 그 공격과 합쳐 한 번에 깎는 한도를 넘지 않는다.
func _scorch(fighter: Fighter) -> void:
	if opened < 3 or fighter is not Player:
		return
	fighter.add_bleed(fighter.beside_blow(_rolled * force() * Balance.MAT_BOSS_BURN), Balance.MAT_BOSS_BURN_TIME)
	_effects.play("mat_burn", fighter.position + CHEST, 0.0, 1.0, false, false, TINT)


func _face(way: Vector2) -> void:
	if absf(way.x) > 0.05:
		_sprite.flip_h = way.x < 0.0


## 무대 안에서, 줄을 벗어나지 않고 멈출 자리
func _stay_in(from: Vector2, to: Vector2) -> Vector2:
	var inner := Rect2(_area.position + Vector2(20, 30), _area.size - Vector2(40, 38))
	for i in 40:
		var at := to.lerp(from, i / 40.0)
		if inner.has_point(at):
			return at
	return from


# --- 기술 ---

func _come() -> void:
	noted.emit("이리 와라!!!")
	_come_in(Balance.MAT_BOSS_COME_LENGTH.y, _fair(Balance.MAT_BOSS_COME_WIDTH, Balance.MAT_BOSS_COME_TIME))


## 이리 와라!!!: 짧은 직선으로 파고들어 내려친다.
func _come_in(most: float, time: float) -> void:
	_loosen()
	_dash_speed = 0.0
	var from := position
	var way := _aim()
	var length := clampf(from.distance_to(_player.position) + 26.0, Balance.MAT_BOSS_COME_LENGTH.x, most)
	var to := from + way * length
	var move := "come2" if _is_back else "come"
	_is_back = not _is_back
	_face(way)
	_act(move, time)
	_blow(DangerShape.line(from, to, Balance.MAT_BOSS_COME_WIDTH), time, Balance.MAT_BOSS_COME_RATIO, func():
		_dash(_stay_in(from, to - way * 34.0), Balance.MAT_BOSS_COME_SPEED)
		_effects.play("mat_come", to - way * DRAWN.mat_come, way.angle(), 1.0, false, way.x < 0.0, TINT)
		shaken.emit(2.0))


## 이 정도로 쓰러지지 말라고!!: 검을 돌려 둘레를 벤다.
func _spin() -> void:
	noted.emit("이 정도로 쓰러지지 말라고!!")
	_loosen()
	var at := position
	var radius := Balance.MAT_BOSS_SPIN_RADIUS
	var time := _fair(radius - Enemy.BODY_GAP, Balance.MAT_BOSS_SPIN_TIME)
	_face(_aim())
	_act("spin", time)
	_blow_circle(at, radius, time, Balance.MAT_BOSS_SPIN_RATIO, func():
		_effects.play("mat_spin", at, 0.0, radius / DRAWN.mat_circle, false, false, TINT)
		shaken.emit(3.0))


## 재밌군!!!!: 불붙은 검으로 앞쪽 반원을 크게 휘두른다. 등 뒤는 안전하다.
func _fun() -> void:
	noted.emit("재밌군!!!!")
	_loosen()
	var at := position
	var way := _aim()
	var radius := Balance.MAT_BOSS_FUN_RADIUS
	var time := _fair(radius / 2.0, Balance.MAT_BOSS_FUN_TIME)
	_face(way)
	_act("fun", time)
	_blow(DangerShape.arc(at, way, radius, PI / 2.0), time, Balance.MAT_BOSS_FUN_RATIO, func():
		_effects.play("mat_fun", at, way.angle(), radius / DRAWN.mat_circle, false, way.x < 0.0, TINT)
		shaken.emit(3.0))


func _stamp() -> void:
	noted.emit("원한 스탬핑")
	_stamp_down(Balance.MAT_BOSS_STAMP_RADIUS, _fair(Balance.MAT_BOSS_STAMP_RADIUS + 4.0, Balance.MAT_BOSS_STAMP_TIME))


## 원한 스탬핑: 플레이어가 선 자리로 뛰어올라 내려찍는다.
func _stamp_down(radius: float, time: float) -> void:
	_loosen()
	_dash_speed = 0.0
	var way := _aim()
	var at := _player.position
	var land := _stay_in(position, at - way * Balance.MAT_BOSS_STAMP_SHORT)
	_face(way)
	_act("stamp", time)
	_after(time - Balance.MAT_BOSS_STAMP_FLY, func(): _dash(land, maxf(position.distance_to(land), 1.0) / Balance.MAT_BOSS_STAMP_FLY))
	_blow_circle(at, radius, time, Balance.MAT_BOSS_STAMP_RATIO, func():
		_effects.play("mat_stamp", at, 0.0, radius / DRAWN.mat_circle, false, false, TINT)
		shaken.emit(5.0))


# --- 불스아이군!!! ---

func _bullseye() -> void:
	_is_bulls = true
	_bulls_wait = Balance.MAT_BOSS_BULLS_EVERY
	_throw(1 if trial else 0)


## 검을 무대 끝까지 던진다. more는 돌진한 뒤 다시 던질 횟수.
func _throw(more: int) -> void:
	noted.emit("불스아이군!!!")
	_dash_speed = 0.0
	var from := position
	var way := _aim()
	var to := _stay_in(from, _across(from, way)[1])
	var time := _fair(Balance.MAT_BOSS_BULLS_WIDTH, Balance.MAT_BOSS_BULLS_TIME)
	var flight := from.distance_to(to) / Balance.MAT_BOSS_BULLS_SPEED
	_face(way)
	_act("throw", time)
	_blow(DangerShape.line(from, to, Balance.MAT_BOSS_BULLS_WIDTH), time, Balance.MAT_BOSS_BULLS_RATIO, func():
		_effects.fly("mat_throw", from + CHEST * 0.5, way, from.distance_to(to), maxf(flight, 0.05), TINT)
		shaken.emit(2.0)
		_after(maxf(flight, 0.05) / tempo, _rush.bind(to, more)))


## 꽂힌 검까지 굵은 줄을 그으며 돌진해 검을 뽑는다.
func _rush(to: Vector2, more: int) -> void:
	_sword.position = to
	_sword.visible = true
	_carry(4)
	shaken.emit(3.0)
	var from := position
	var way := from.direction_to(to) if from != to else _aim()
	var time := _fair(Balance.MAT_BOSS_RUSH_WIDTH, Balance.MAT_BOSS_RUSH_TIME)
	_face(way)
	_act("rush", time)
	_blow(DangerShape.line(from, to, Balance.MAT_BOSS_RUSH_WIDTH), time, Balance.MAT_BOSS_RUSH_RATIO, func():
		var length := from.distance_to(to)
		var count := maxi(roundi(length / DRAWN.mat_dash), 1)
		for i in count: # 긴 줄은 그림을 이어 붙인다.
			_effects.play("mat_dash", from.lerp(to, (i + 0.5) / count), way.angle(), length / count / DRAWN.mat_dash, false, way.x < 0.0, TINT)
		_dash(to, Balance.MAT_BOSS_RUSH_SPEED)
		shaken.emit(5.0)
		_after(length / Balance.MAT_BOSS_RUSH_SPEED + 0.05, _pull_out.bind(more)))


func _pull_out(more: int) -> void:
	_sword.visible = false
	_carry(opened)
	if more > 0:
		_throw(more - 1)
		return
	noted.emit("숨 고르기")
	_is_bulls = false
	_rest = Balance.MAT_BOSS_REST
	_busy = maxf(_busy, Balance.MAT_BOSS_REST)


# --- 불의의 시련 ---

## 원한 갚기: 때린 사람에게 곧바로 되받아친다. 봉인이 모두 풀렸으면 원한 스탬핑을 쓴다.
func _pay_back() -> void:
	noted.emit("원한 갚기")
	_grudge = false
	_grudge_wait = Balance.MAT_BOSS_GRUDGE_EVERY
	_wait = maxf(_kept_wait, 0.4)
	_chain = _kept_chain
	if is_instance_valid(_grudge_at) and not _grudge_at.dead:
		_player = _grudge_at
	var time := Balance.MAT_BOSS_GRUDGE_TIME / tempo
	if seal <= 0:
		_stamp_down(Balance.MAT_BOSS_GRUDGE_RADIUS, time)
	else:
		_come_in(Balance.MAT_BOSS_GRUDGE_REACH, time)


# --- 정리 ---

func _stop() -> void:
	super()
	_is_bulls = false
	_grudge = false
	_rest = 0.0
	_sword.visible = false
	_carry(opened)


# --- 머리 위 ---

## 남은 봉인의 칸과, 그 위에 원한 장부와 쌓인 수. 시련에서는 되받아칠 준비가 되면 장부가 빛난다.
func _draw() -> void:
	var count := Balance.MAT_BOSS_SEAL
	var width := count * (PIP.x + 1.0) - 1.0
	var icon := SEALS[opened]
	var at := Vector2(-roundf(width / 2.0) + icon.get_width() / 2.0, HEAD).round()
	draw_texture(icon, at + Vector2(-icon.get_width() - 2.0, roundf((PIP.y - icon.get_height()) / 2.0)))
	draw_rect(Rect2(at - Vector2.ONE, Vector2(width, PIP.y) + Vector2.ONE * 2.0), Color("0c0a10"))
	for i in count:
		draw_rect(Rect2(at + Vector2(i * (PIP.x + 1.0), 0), PIP), PIP_COLOR if i < seal else PIP_HOT if seal <= 0 else PIP_OFF)
	var top := Vector2(-16, HEAD - 8.0 - LEDGER.get_height())
	if is_grudging():
		var glow := 0.55 + 0.45 * sin(_time * 7.0)
		var middle := top + LEDGER.get_size() / 2.0
		draw_circle(middle, 12.0 + glow * 2.0, Color(1.0, 0.75, 0.3, 0.25 + 0.2 * glow))
		draw_circle(middle, 9.0, Color(1.0, 0.86, 0.5, 0.35 + 0.3 * glow))
	draw_texture(LEDGER, top)
	draw_set_transform(top + Vector2(LEDGER.get_width() + 2.0, LEDGER.get_height() - 2.0), 0.0, Vector2.ONE / Balance.BASE_ZOOM)
	draw_string_outline(UiKit.BOLD, Vector2.ZERO, str(ledger), HORIZONTAL_ALIGNMENT_LEFT, -1, 32, 12, UiKit.NIGHT)
	draw_string(UiKit.BOLD, Vector2.ZERO, str(ledger), HORIZONTAL_ALIGNMENT_LEFT, -1, 32, UiKit.CREAM)
	draw_set_transform(Vector2.ZERO)
