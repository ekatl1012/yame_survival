class_name BossMotion
extends Sprite2D
## 보스의 이어지는 동작. 예고하는 동안 천천히 힘을 모으고, 공격이 떨어지는 순간 한 번에 휘두른 뒤 자세를 거둔다.
## 그림(assets/sprites/move_<보스>.png)은 한 줄이 동작 하나이고, 마지막 줄은 걷기 6장면과 서서 숨쉬기 8장면이다.

const COLUMNS := 16
const WIND := 7 ## 준비하는 장면의 수
const HIT := 6 ## 휘두르는 장면의 수. 나머지는 거두는 장면
const HIT_STEP := 0.042 ## 휘두르는 장면 하나의 시간(초)
const HOLD := 0.1 ## 휘두른 자세로 멈춰 있는 시간(초)
const REST_STEP := 0.055
const DRAW_PART := 0.45 ## 예고의 이만큼 안에 무기를 꺼내고, 남은 시간에 힘을 모은다.
const DRAW_FRAMES := 4
const WALK_FRAMES := 6
const WALK_STEP := 0.085
const BREATH_FRAMES := 8
const BREATH_STEP := 0.16
const FOOT := 20.0 ## 그림의 바닥에서 발까지의 도트 수

enum Stage { NONE, WIND, HIT, REST }

var moves: Array[String] = [] ## 그림의 줄 순서대로 적은 동작의 이름

var _stage := Stage.NONE
var _row := 0
var _time := 0.0
var _wind := 1.0 ## 힘을 모으는 시간(초)
var _idle := 0.0


func _init(sheet: Texture2D, names: Array[String]) -> void:
	moves = names
	hframes = COLUMNS
	vframes = names.size() + 1
	texture = sheet
	offset = Vector2(0, FOOT - sheet.get_height() / float(vframes) / 2.0)


## 동작을 준비한다. time초 뒤에 land()가 불린다.
func wind(move: String, time: float) -> void:
	_row = moves.find(move)
	_stage = Stage.WIND
	_time = 0.0
	_wind = maxf(time, 0.05)


## 준비한 동작과 상관없이 곧바로 그 동작으로 휘두른다. 여러 번 이어 베거나 다른 공격이 끼어들 때 쓴다.
func strike(move: String) -> void:
	_row = moves.find(move)
	_stage = Stage.HIT
	_time = 0.0


## 공격이 떨어졌다.
func land() -> void:
	if _stage != Stage.NONE:
		_stage = Stage.HIT
		_time = 0.0


func stop() -> void:
	_stage = Stage.NONE


func is_acting() -> bool:
	return _stage != Stage.NONE


func step(delta: float, is_walking: bool) -> void:
	_time += delta
	_idle += delta
	var column := 0
	match _stage:
		Stage.WIND:
			var part := _time / _wind
			if part < DRAW_PART:
				column = int(part / DRAW_PART * DRAW_FRAMES)
			else:
				column = mini(DRAW_FRAMES + int((part - DRAW_PART) / (1.0 - DRAW_PART) * (WIND - DRAW_FRAMES)), WIND - 1)
		Stage.HIT:
			column = WIND + mini(int(_time / HIT_STEP), HIT - 1)
			if _time >= HIT * HIT_STEP + HOLD:
				_stage = Stage.REST
				_time = 0.0
		Stage.REST:
			column = WIND + HIT + int(_time / REST_STEP)
			if column >= COLUMNS:
				_stage = Stage.NONE
	if _stage == Stage.NONE:
		_row = moves.size()
		column = int(_idle / WALK_STEP) % WALK_FRAMES if is_walking else WALK_FRAMES + int(_idle / BREATH_STEP) % BREATH_FRAMES
	frame_coords = Vector2i(column, _row)
