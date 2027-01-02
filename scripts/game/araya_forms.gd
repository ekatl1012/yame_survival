class_name ArayaForms
extends RefCounted
## [ 아라야 ]의 몸에 섞여 나오는 모습들: 교복, 코트, 흰 옷(기본 요루), 아이. 글리치와 함께 튀었다가 아라야로 돌아온다.
## 겉모습만 바뀐다. 그림은 모두 아라야 시트와 칸과 줄이 같아 같은 장면을 그대로 이어서 보여 준다.
## 아이는 싸우지 않는다. 걷거나 서 있을 때에만 나오고, 동작이 시작되면 곧바로 사라진다.

const ID := "yoru_araya"
const MAIN := "yoru_araya"
const CHILD := "yoru_child"
const OTHERS: Array[String] = ["yoru_school", "yoru_coat", "yoru", CHILD]
const MAIN_TIME := 1.0 ## 아라야로 있는 시간(초)
const OTHER_TIME := 0.5
const GLITCH_TIME := 0.21
const GLITCH_STEP := 0.07 ## 띠가 다시 섞이는 간격(초)
const SHEET := "res://assets/sprites/move_%s.png"
const POSES := {
	"yoru_araya": preload("res://assets/sprites/boss_yoru_araya.png"), "yoru": preload("res://assets/sprites/boss_yoru.png"),
	"yoru_school": preload("res://assets/sprites/boss_yoru_school.png"), "yoru_coat": preload("res://assets/sprites/boss_yoru_coat.png"), "yoru_child": preload("res://assets/sprites/boss_yoru_child.png"),
} ## 서 있는 그림
const SHADER := preload("res://scripts/game/araya_glitch.gdshader")

static var _sheets := {} ## 모습 -> 동작 그림. 뒤에서 불러오는 중이면 null. 이 모습을 쓰는 동안에만 들고 있는다.
static var _users := 0

var is_busy := false ## 동작 말고도 싸우는 자세를 하고 있는지. 아이가 나오지 않는다.
var form := MAIN ## 지금 모습

var _to := "" ## 바뀌어 가는 모습. 글리치가 끼어 있을 때에만 있다.
var _left := MAIN_TIME
var _last := "" ## 바로 앞에 나온 다른 모습
var _seed := 0.0


func _init() -> void:
	if _users == 0:
		for id in [MAIN] + OTHERS:
			_sheets[id] = null if ResourceLoader.load_threaded_request(SHEET % id) == OK else load(SHEET % id)
	_users += 1
	_left = randf_range(0.5, 1.0) * MAIN_TIME # 여럿이 한꺼번에 튀지 않게


func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	_users -= 1
	if _users == 0:
		for id: String in _sheets:
			if _sheets[id] == null: # 불러오는 중이던 것은 받아야 놓을 수 있다.
				ResourceLoader.load_threaded_get(SHEET % id)
		_sheets.clear()


## 서 있는 그림
func pose() -> Texture2D:
	return POSES[form]


## 아이라면 곧바로 싸울 수 있는 모습이 된다.
func grow_up() -> void:
	if form != CHILD and _to != CHILD:
		return
	form = _pick(false) if form == CHILD else form
	_to = MAIN if form != MAIN else ""
	_left = GLITCH_TIME if _to else MAIN_TIME


## 시간을 흘리고 지금 모습을 입힌다. BossMotion이 장면을 정한 바로 뒤에 부른다.
func step(delta: float, motion: BossMotion) -> void:
	if not _is_ready():
		return
	if is_busy or motion.is_acting():
		grow_up()
	_left -= delta
	if _left <= 0.0:
		if _to:
			form = _to
			_to = ""
			_left = MAIN_TIME if form == MAIN else OTHER_TIME
		else:
			_to = MAIN if form != MAIN else _pick(not is_busy and not motion.is_acting())
			_left = GLITCH_TIME
	if motion.texture != _sheets[form]:
		motion.texture = _sheets[form]
	dress(motion, _sheets[form], _sheets[_to] if _to else null, int(_left / GLITCH_STEP))


## motion의 재질에 글리치를 켜거나 끈다. to가 null이면 끈다.
static func dress(motion: BossMotion, from: Texture2D, to: Texture2D, turn: int) -> void:
	var shade := motion.material as ShaderMaterial
	if shade == null:
		return
	shade.set_shader_parameter("glitch", 1.0 if to else 0.0)
	if to:
		shade.set_shader_parameter("glitch_from", from)
		shade.set_shader_parameter("glitch_to", to)
		shade.set_shader_parameter("glitch_seed", float(turn) + motion.get_instance_id() % 97)


## 보스의 동작 그림에 쓸 재질
static func make_material(motion: BossMotion) -> ShaderMaterial:
	var made := ShaderMaterial.new()
	made.shader = SHADER
	made.set_shader_parameter("frames", motion.hframes)
	made.set_shader_parameter("rows", motion.vframes)
	return made


## 이 그림이 섞여 나오는 모습들 가운데 하나인지
static func has_sheet(sheet: Texture2D) -> bool:
	return sheet != null and ([MAIN] + OTHERS).any(func(id): return sheet.resource_path == SHEET % id)


func _pick(with_child: bool) -> String:
	var list := OTHERS.filter(func(id): return id != _last and (with_child or id != CHILD))
	_last = list.pick_random()
	return _last


## 그림을 다 불러왔는지. 그 전에는 아라야로 있는다.
static func _is_ready() -> bool:
	for id: String in _sheets:
		if _sheets[id] == null:
			if ResourceLoader.load_threaded_get_status(SHEET % id) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				return false
			_sheets[id] = ResourceLoader.load_threaded_get(SHEET % id)
	return not _sheets.is_empty()
