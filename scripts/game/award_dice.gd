class_name AwardDice
extends Node2D
## 타누 - [ 2026 TRPG 대상 ]의 공격에서 파편처럼 떨어져 구르는 주사위. 보이기만 하고 피해나 주운 물건과는 상관없다.
## 튀어 올랐다가 바닥에서 몇 번 튀고, 구르다가 아무 눈이나 위로 하고 멈춘 뒤 사라진다.

const SKIN := "tanu_award"
const SHEET := preload("res://assets/effects/award_dice.png")
const CELL := 12.0
const ROLLS := 16 ## 한 바퀴를 구르는 장면의 수. 그 뒤 여섯 칸은 멈춘 눈 1~6이다.
const TURN := 2.2 ## 구른 거리(px)마다 한 장면. 멀리 가면 빨리 돈다.
const GRAVITY := 520.0
const BOUNCE := 0.45 ## 튈 때마다 남는 힘
const DRAG := 2.6 ## 바닥에서 구르는 동안 느려지는 정도
const STILL := 14.0 ## 이보다 느리면 멈춘다.
const REST_TIME := 0.8
const FADE_TIME := 0.3
const MOST := 40 ## 이보다 많으면 먼저 것부터 지운다.

var _dice: Array[Dictionary] = [] ## {at: 바닥의 자리, high: 뜬 높이, rise: 오르는 빠르기, way: 바닥에서의 빠르기, rolled: 구른 거리, face: 멈출 눈, row: 색, rest: 멈춘 뒤 지난 시간(구르는 동안 -1)}

var _floor := Node2D.new() ## 바닥을 구르거나 멈춘 것은 캐릭터보다 아래에 그린다.


func _init() -> void:
	_floor.z_index = Effects.BEHIND
	_floor.draw.connect(func(): _draw_dice(_floor, true))
	add_child(_floor)


## at에서 way 쪽으로 흩뿌린다. spread는 흩어지는 각도(라디안, TAU면 사방). chance가 같으면 똑같이 구른다.
func spill(at: Vector2, way: Vector2, spread: float, count: int, chance: int) -> void:
	var luck := RandomNumberGenerator.new() # 전투의 주사위와 섞이지 않게 따로 굴린다.
	luck.seed = chance
	for i in count:
		var turn := spread * ((i + luck.randf_range(0.2, 0.8)) / count - 0.5)
		var flat := way.rotated(turn) * luck.randf_range(70.0, 135.0)
		_dice.append({"at": at, "high": luck.randf_range(8.0, 20.0), "rise": luck.randf_range(110.0, 190.0), "way": flat * Vector2(1.0, 0.7),
			"rolled": luck.randf_range(0.0, ROLLS * TURN), "face": luck.randi_range(0, 5), "row": i % 2, "rest": -1.0})
	while _dice.size() > MOST:
		_dice.pop_front()


func _process(delta: float) -> void:
	if _dice.is_empty():
		return
	for die in _dice:
		_step(die, delta)
	_dice = _dice.filter(func(die): return die.rest < REST_TIME + FADE_TIME)
	queue_redraw()
	_floor.queue_redraw()


func _step(die: Dictionary, delta: float) -> void:
	if die.rest >= 0.0:
		die.rest += delta
		return
	die.at += die.way * delta
	die.rolled += die.way.length() * delta
	die.rise -= GRAVITY * delta
	die.high += die.rise * delta
	if die.high > 0.0:
		return
	die.high = 0.0
	die.rise = -die.rise * BOUNCE if die.rise < -60.0 else 0.0
	die.way *= exp(-DRAG * delta) if die.rise == 0.0 else 0.8
	if die.rise == 0.0 and die.way.length() < STILL:
		die.rest = 0.0


func _draw() -> void:
	_draw_dice(self, false)


func _draw_dice(paper: Node2D, is_floor: bool) -> void:
	for die in _dice:
		if (die.high == 0.0 and die.rise == 0.0) != is_floor:
			continue
		var fade := clampf(1.0 - (die.rest - REST_TIME) / FADE_TIME, 0.0, 1.0)
		paper.draw_rect(Rect2((die.at + Vector2(-4, 1)).round(), Vector2(8, 2)), Color(0, 0, 0, 0.35 * fade))
		var frame := int(die.rolled / TURN) % ROLLS
		if die.way.x < 0.0: # 왼쪽으로 구르면 거꾸로 돈다.
			frame = ROLLS - 1 - frame
		var column: int = ROLLS + die.face if die.rest >= 0.0 else frame
		var at: Vector2 = (die.at + Vector2(-CELL / 2.0, -CELL + 3.0 - die.high)).round()
		paper.draw_texture_rect_region(SHEET, Rect2(at, Vector2.ONE * CELL), Rect2(column * CELL, die.row * CELL, CELL, CELL), Color(1, 1, 1, fade))
