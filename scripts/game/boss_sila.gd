class_name BossSila
extends OfficeBoss
## 실라: 혈흔을 쌓을수록 아프고 넓어지는 느린 광역. 열이 되면 혈염검으로 모두 태워 날염에 들고, 그동안 기염혈상을 쓴다. 날염이 끝나면 지쳐서 틈이 난다.
## 때때로 화면에 피를 튀겨 앞을 가린다.

signal shaken(power: float)
signal splashed(cover: float) ## 화면의 cover만큼을 피로 가린다.
signal called(thing: Enemy, at: Vector2) ## 붉은 수국을 무대에 놓는다.

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_sila.png")
static var FREE_MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_sila_free.png")
const FREE_SHEET := preload("res://assets/sprites/boss_sila_free.png")
const AURA := preload("res://assets/effects/sila_aura.png")
const STAGE := preload("res://assets/effects/sila_stage.png")
const POOL := preload("res://assets/effects/blood_splat5.png")
const DARK := Color(0.85, 0.4, 0.45) ## 내 실과 헷갈리지 않게 어둡게 물들인다.
const POOL_DRAWN := 46.0
const POOL_MIDDLE := Vector2(85, 55) ## 얼룩 그림에서 피가 고인 곳의 가운데

var blood := 0 ## 혈흔
var stain := 0 ## 시련: 사염
var _blood_wait := 0.0
var _dye := 0.0 ## 날염이 남은 시간
var _cuts_left := 0 ## 이번 날염에서 더 쓸 기염혈상
var _rest := 0.0 ## 날염이 끝나고 쉬는 동안. 더 아프게 맞는다.
var _shield := 0.0 ## 방사: 실의 보호막
var _shield_most := 1.0
var _healing := 0.0 ## 시련: 135번째 스테이지가 끊길 때까지 더 받을 수 있는 피해
var _splash_wait := Balance.VBOSS_SPLASH_EVERY * 0.5
var _flowers: Array = [] ## 피어 있는 붉은 수국
var _flower_waits: Array[Dictionary] = [] ## 다시 필 자리 {at, left}
var _flower_wait := 0.0
var _pools: Array[Dictionary] = [] ## 시련: 물든 바닥 {at, radius, left}
var _pool_waits := {} ## 밟고 있는 우리 편 -> 다음에 잃을 때까지
var _aura := Sprite2D.new()
var _weave := Sprite2D.new() ## 방사와 135번째 스테이지에서 몸을 감싸는 실
var _floor := Node2D.new()


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 74.0
	max_hp *= Balance.VBOSS_HP
	hp = max_hp
	_blood_wait = Balance.VBOSS_BLOOD_TIME
	_skills = [_hwa, _hyeol, _fan]
	for part: Array in [[_aura, AURA, 16, -1], [_weave, STAGE, 14, 1]]:
		part[0].texture = part[1]
		part[0].hframes = part[2]
		part[0].z_index = part[3]
		part[0].position = SilaSkills.BODY
		part[0].visible = false
		add_child(part[0])
	_set_motion(MOVES, BossMotion.ROWS.sila)
	_floor.top_level = true
	_floor.z_index = -5
	_floor.draw.connect(_draw_floor)
	add_child(_floor)


func status() -> String:
	if _rest > 0.0:
		return "지친 숨"
	if _shield > 0.0:
		return "실의 보호막 %d%%" % ceili(_shield / _shield_most * 100.0)
	if _healing > 0.0:
		return "135번째 스테이지"
	return ("날염 %d초" % ceili(_dye) if _dye > 0.0 else "혈흔 %d" % blood) + ("  사염 %d" % stain if trial else "")


func status_icon() -> String:
	return "sila_blood"


func stride() -> float:
	return super() * Balance.VBOSS_SPEED


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	var depth := 1.0 if _dye > 0.0 else blood / float(Balance.VBOSS_BLOOD_MAX) * 0.7
	_aura.visible = depth > 0.0 and stagger_left() <= 0.0
	_aura.self_modulate.a = depth
	_aura.frame = int(_time * 11.0) % 16
	_weave.visible = (_shield > 0.0 or _healing > 0.0) and stagger_left() <= 0.0
	_weave.frame = 4 + int(_time * 10.0) % 5
	_weave.self_modulate = DARK if _shield > 0.0 else Color.WHITE
	_step_pools(delta)
	_floor.queue_redraw()


func _passive_step(delta: float) -> void:
	_splash_wait -= delta
	if trial: # 시련에서 빨라지는 것은 기믹이 돌아오는 때뿐이다.
		delta /= Trials.boss("hurry")
	_step_flowers(delta)
	_rest = maxf(_rest - delta, 0.0)
	if _dye > 0.0:
		_dye = maxf(_dye - delta, 0.0)
		if _dye <= 0.0 and not is_casting():
			_end_dye()
		elif _dye <= 0.0:
			_dye = 0.01 # 하던 기술은 마친다.
		return
	_blood_wait -= delta
	if _blood_wait <= 0.0:
		_blood_wait += Balance.VBOSS_BLOOD_TIME
		_add_blood(1)


# --- 혈흔과 날염 ---

func _add_blood(count: int) -> void:
	if _dye <= 0.0:
		blood = clampi(blood + count, 0, Balance.VBOSS_BLOOD_MAX)


## 혈흔으로 늘어난 크기
func _wide(size: float) -> float:
	return size * (1.0 + blood * Balance.VBOSS_BLOOD_EACH)


func _against(_fighter: Fighter) -> float:
	return 1.0 + blood * Balance.VBOSS_BLOOD_EACH


## 실을 뽑느라 스스로 체력을 잃는다. 이것으로는 쓰러지지도 흐트러지지도 않는다.
func _spend(ratio: float) -> void:
	var floor_hp := max_hp * (0.02 if second else second_line)
	hp = maxf(hp - max_hp * ratio, minf(hp, floor_hp))


func reduce(amount: float) -> float:
	return super(amount) * (1.0 + (Balance.VBOSS_REST_TAKEN if _rest > 0.0 else 0.0))


func _use_gimmick() -> bool:
	if trial and stain >= Balance.VBOSS_STAIN_MAX and _dye <= 0.0:
		_stage()
	elif _splash_wait <= 0.0:
		_raise_hand()
	elif _dye > 0.0 and _cuts_left > 0:
		_gi()
	elif blood >= Balance.VBOSS_BLOOD_MAX:
		_geom()
	else:
		return false
	return true


## 혈염검: 앞을 넓게 가르고 날염에 든다. 끝나면 혈흔이 모두 사라진다.
func _geom() -> void:
	noted.emit("혈염검")
	_act("geom", Balance.VBOSS_GEOM_TIME)
	var from := position
	var way := _aim()
	var radius := _wide(Balance.VBOSS_GEOM.x)
	_warn(DangerShape.arc(from, way, radius, deg_to_rad(Balance.VBOSS_GEOM.y)), Balance.VBOSS_GEOM_TIME, Balance.VBOSS_GEOM_POWER, func():
		_effects.play("sila_gi", from + CHEST * 0.5, way.angle(), radius / SilaSkills.GI_DRAWN, false, way.x < 0.0, DARK)
		_effects.play("sila_geom", from + CHEST)
		shaken.emit(5.0)
		_dye_up.call_deferred())


func _dye_up() -> void:
	if stagger_left() > 0.0:
		return
	noted.emit("날염")
	blood = 0
	_dye = Balance.VBOSS_DYE_TIME
	_cuts_left = 2 if trial else 1
	_wear(true)


## 날염이 끝나면 지쳐서 멈춰 선다.
func _end_dye() -> void:
	_dye = 0.0
	_cuts_left = 0
	_blood_wait = Balance.VBOSS_BLOOD_TIME
	_wear(false)
	noted.emit("지친 숨")
	_rest = Balance.VBOSS_REST_TIME
	_busy = maxf(_busy, Balance.VBOSS_REST_TIME)


## 날염 동안에는 붉은 실의 검을 든다.
func _wear(is_free: bool) -> void:
	_sprite.texture = FREE_SHEET if is_free else SHEETS.sila
	_motion.texture = FREE_MOVES if is_free else MOVES


# --- 기술 ---

## 혈화: 원 셋이 발밑, 그 너머, 그 앞에서 차례로 조인다.
func _hwa() -> void:
	noted.emit("혈화")
	_act("hwa", Balance.VBOSS_HWA_TIME)
	_spend(Balance.VBOSS_HWA_COST)
	_add_blood(1)
	var middle := _player.position
	var way := _aim()
	var radius := _wide(Balance.VBOSS_HWA_RADIUS)
	for i in 3:
		var at := _inside(middle + way * [0.0, 1.0, -1.0][i] * Balance.VBOSS_HWA_STEP)
		_warn_circle(at, radius, Balance.VBOSS_HWA_TIME + i * Balance.VBOSS_HWA_NEXT, Balance.VBOSS_HWA_POWER, func():
			var size := radius / SilaSkills.HWA_DRAWN
			_effects.play("sila_hwa", at - way * 34.0 * size, way.angle(), size, false, way.x < 0.0, DARK)
			shaken.emit(1.5)
			_pool(at, radius * 0.8))


## 혈전: 바깥 고리가 넓게 퍼진다. 바짝 붙으면 닿지 않는다.
func _hyeol() -> void:
	noted.emit("혈전")
	_act("hyeol", Balance.VBOSS_HYEOL_TIME)
	_spend(Balance.VBOSS_HYEOL_COST)
	_add_blood(2)
	var at := position
	var most := _wide(Balance.VBOSS_HYEOL.y)
	_warn(DangerShape.ring(at, Balance.VBOSS_HYEOL.x, most), Balance.VBOSS_HYEOL_TIME, Balance.VBOSS_HYEOL_POWER, func():
		_effects.play("sila_hyeol", at, 0.0, most / SilaSkills.HYEOL_DRAWN, false, false, DARK)
		shaken.emit(3.0)
		var turn := randf() * TAU
		for i in 5:
			_pool(at + Vector2.from_angle(turn + TAU * i / 5.0) * most * 0.7, 22.0))


## 방사: 실을 둘러 보호막을 세우고 힘을 모은다. 보호막을 깨면 끊기고, 두면 이쪽 절반을 모두 가른다.
func _fan() -> void:
	noted.emit("방사")
	_act("hyeol", Balance.VBOSS_FAN_TIME)
	_shield_most = max_hp * Balance.VBOSS_FAN_SHIELD
	_shield = _shield_most
	var from := position
	var way := _aim()
	_warn(DangerShape.traced([half_of(_area, from, way)] as Array[PackedVector2Array], from), Balance.VBOSS_FAN_TIME, Balance.VBOSS_FAN_POWER, func():
		_shield = 0.0
		for i in 3:
			_effects.play("sila_gi", from + CHEST * 0.5, way.angle() + (i - 1) * 0.7, 1.3 + i * 0.35, false, i % 2 == 1, DARK)
		shaken.emit(6.0))


## rect에서 at을 지나는 금의 way 쪽 절반
static func half_of(rect: Rect2, at: Vector2, way: Vector2) -> PackedVector2Array:
	var far := rect.size.length() * 2.0
	var side := way.orthogonal() * far
	var box := PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)])
	var cut := Geometry2D.intersect_polygons(box, PackedVector2Array([at - side, at + side, at + side + way * far, at - side + way * far]))
	return cut[0] if not cut.is_empty() else box


func _break_shield() -> void:
	_shield = 0.0
	blood = maxi(blood - Balance.VBOSS_FAN_LOSS, 0)
	noted.emit("실이 끊어졌다")
	_effects.play("sila_geom", position + CHEST)
	shaken.emit(4.0)
	stun(Balance.VBOSS_FAN_STOP)


## 기염혈상: 네 구역 가운데 셋을 네 번 이어 가른다. 비는 구역은 한 칸씩 돌아간다. 시련의 두 번째는 거꾸로 돈다.
func _gi() -> void:
	noted.emit("기염혈상")
	var turn := 1 if _cuts_left != 1 or not trial else -1
	_cuts_left -= 1
	var at := position
	var gap := _player.position - at
	var first := posmod((3 if gap.y < 0.0 else 0) if gap.x >= 0.0 else (2 if gap.y < 0.0 else 1), 4)
	var time := maxf(Balance.VBOSS_GI_TIME, Balance.VBOSS_GI_LEAST / tempo)
	_act("gi", time + Balance.VBOSS_GI_FIRST)
	for i in 4:
		var lane := quarter_of(_area, at, posmod(first + turn * i, 4))
		var outline: Array[PackedVector2Array] = [_corners(_area), _corners(lane)]
		var wind := time + (Balance.VBOSS_GI_FIRST if i == 0 else 0.0)
		_after(0.0 if i == 0 else Balance.VBOSS_GI_FIRST + i * time, func(): _warn(DangerShape.traced(outline, at), wind, Balance.VBOSS_GI_POWER, func(): _show_cut(at, lane.get_center(), i)))


func _show_cut(at: Vector2, safe: Vector2, turn: int) -> void:
	_motion.strike("gi")
	var away := (at - safe).angle()
	for i in 3:
		_effects.play("sila_gi", at + CHEST * 0.5, away + (i - 1) * PI / 2.0 * 0.95, 1.5, false, turn % 2 == 1, DARK)
	shaken.emit(4.0)


## at을 가운데로 나눈 네 구역. 0은 오른쪽 아래이고 시계 방향으로 센다.
static func quarter_of(rect: Rect2, at: Vector2, index: int) -> Rect2:
	var left := index in [1, 2]
	var up := index in [2, 3]
	var from := Vector2(rect.position.x if left else at.x, rect.position.y if up else at.y)
	var to := Vector2(at.x if left else rect.end.x, at.y if up else rect.end.y)
	return Rect2(from, to - from)


static func _corners(rect: Rect2) -> PackedVector2Array:
	return PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)])


func _inside(at: Vector2) -> Vector2:
	return at.clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))


# --- 튀는 피 ---

## 손을 들어 올린 뒤 화면에 피를 튀긴다. 다치지는 않는다.
func _raise_hand() -> void:
	noted.emit("튀는 피")
	_splash_wait = Balance.VBOSS_SPLASH_EVERY
	_act("geom", Balance.VBOSS_SPLASH_RAISE)
	_after(Balance.VBOSS_SPLASH_RAISE / tempo, func():
		_motion.land()
		splashed.emit(Balance.VBOSS_SPLASH_COVER_TRIAL if trial else Balance.VBOSS_SPLASH_COVER))


# --- 붉은 수국 ---

func _on_second() -> void:
	noted.emit("붉은 수국")
	_wait = 1.0
	_flower_wait = Balance.VBOSS_BLOOD_TIME
	for at in _homes():
		_plant(at)


func _plant(at: Vector2) -> void:
	var flower := RedLily.new()
	flower.set_meta("home", at)
	_flowers.append(flower)
	called.emit(flower, at)


func _step_flowers(delta: float) -> void:
	for flower: Variant in _flowers.duplicate():
		if not is_instance_valid(flower) or flower.hp <= 0.0 or flower.gone:
			_flowers.erase(flower)
	if not second or stagger_left() > 0.0:
		return
	for corner in _homes():
		if not _flowers.any(func(flower): return flower.get_meta("home") == corner) and not _flower_waits.any(func(spot): return spot.at == corner):
			_flower_waits.append({"at": corner, "left": Balance.VBOSS_LILY_BACK})
	for spot in _flower_waits.duplicate():
		spot.left -= delta
		if spot.left <= 0.0:
			_flower_waits.erase(spot)
			_plant(spot.at)
	_flower_wait -= delta
	if _flower_wait <= 0.0:
		_flower_wait += Balance.VBOSS_BLOOD_TIME
		if _flowers.any(func(flower): return flower.position.distance_to(position) <= Balance.VBOSS_LILY_NEAR):
			_add_blood(Balance.VBOSS_LILY_BLOOD)


## 수국이 피는 자리들
func _homes() -> Array[Vector2]:
	var middle := _area.get_center() + Vector2(0, 12)
	var reach := Vector2(minf(_area.size.x * 0.3, 190.0), minf(_area.size.y * 0.28, 110.0))
	var list: Array[Vector2] = []
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)].slice(0, Balance.VBOSS_LILIES):
		list.append(_inside(middle + corner * reach))
	return list


# --- 해방의 시련 ---

## 물든 바닥: 혈화와 혈전이 지나간 자리가 한동안 붉게 남는다.
func _pool(at: Vector2, radius: float) -> void:
	if trial:
		_pools.append({"at": at.round(), "radius": radius, "left": Balance.VBOSS_POOL_TIME})


## 밟고 있으면 1초마다 체력을 잃고 실라의 사염이 쌓인다.
func _step_pools(delta: float) -> void:
	if _pools.is_empty():
		_pool_waits.clear()
		return
	for pool in _pools:
		pool.left -= delta
	_pools = _pools.filter(func(pool): return pool.left > 0.0)
	for fighter: Fighter in _player.company():
		if fighter.dead or not _pools.any(func(pool): return ((fighter.position - pool.at) * Vector2(1.0, 1.6)).length() <= pool.radius):
			_pool_waits.erase(fighter)
			continue
		_pool_waits[fighter] = _pool_waits.get(fighter, Stains.FIRST_TICK) - delta
		if _pool_waits[fighter] > 0.0:
			continue
		_pool_waits[fighter] = 1.0
		if fighter.seep(fighter.stats.max_hp() * Balance.VBOSS_POOL_LOSS):
			stain = mini(stain + 1, Balance.VBOSS_STAIN_MAX)


func _draw_floor() -> void:
	for pool in _pools:
		var size: Vector2 = POOL.get_size() * pool.radius / POOL_DRAWN
		var middle: Vector2 = POOL_MIDDLE * pool.radius / POOL_DRAWN
		_floor.draw_set_transform(pool.at - Vector2(middle.x, middle.y * 0.62), 0.0, Vector2(1.0, 0.62))
		_floor.draw_texture_rect(POOL, Rect2(Vector2.ZERO, size), false, Color(1, 1, 1, 0.8 * clampf(pool.left, 0.0, 1.0)))
	_floor.draw_set_transform(Vector2.ZERO)


## 135번째 스테이지: 잠깐 멈춰 체력을 되찾는다. 그사이 많이 맞으면 끊긴다.
func _stage() -> void:
	noted.emit("135번째 스테이지")
	stain = 0
	_healing = max_hp * Balance.VBOSS_STAGE_BREAK
	_motion.play("stage", Balance.VBOSS_STAGE_TIME)
	_after(Balance.VBOSS_STAGE_TIME / tempo, func():
		_healing = 0.0
		_motion.stop()
		hp = minf(hp + max_hp * Balance.VBOSS_STAGE_HEAL, max_hp))


# --- 맞을 때와 정리 ---

func lose(amount: float) -> bool:
	if _shield > 0.0:
		var blocked := minf(_shield, amount)
		_shield -= blocked
		amount -= blocked
		if _shield <= 0.0:
			_break_shield()
	if _healing > 0.0 and amount > 0.0:
		_healing -= amount
		if _healing <= 0.0:
			noted.emit("끊김")
			_healing = 0.0
			_stop()
	return super(amount)


func _stop() -> void:
	super()
	_shield = 0.0
	_healing = 0.0
	_rest = 0.0
	if _stagger > 0.0 and _dye > 0.0: # 흐트러지면 날염도 풀린다.
		_dye = 0.0
		_cuts_left = 0
		_wear(false)


func _leave() -> void:
	_pools.clear()
	for flower: Variant in _flowers:
		if is_instance_valid(flower):
			flower.gone = true
	_flowers.clear()
