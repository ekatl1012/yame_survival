class_name Embers
extends Node2D
## 불의 탄 마음: 장착한 캐릭터 둘레에 붉은 불티가 튄다. 원점은 발밑이고, 한 칸이 도트 한 개다.

const COLORS: Array[Color] = [Color("ff5a3c"), Color("e02a1c"), Color("ff8a4a"), Color("b81414")]
const HOT := Color("ffd9a0") ## 막 튀어나온 불티
const GAP := 0.04 ## 불티가 튀는 간격(초)
const LIFE := 0.7
const FALL := 70.0 ## 불티가 떨어지는 빠르기
const BODY := Vector2(11, 34) ## 불티가 튀어나오는 자리: 몸의 반 너비와 키

var _sparks: Array[Dictionary] = []
var _wait := 0.0
var _rng := RandomNumberGenerator.new()


func step(delta: float) -> void:
	if not visible:
		_sparks.clear()
		return
	_wait -= delta
	if _wait <= 0.0:
		_wait = GAP
		_spawn()
	for spark in _sparks:
		spark.age += delta
		spark.speed.y += FALL * delta
		spark.at += spark.speed * delta
	_sparks = _sparks.filter(func(spark: Dictionary) -> bool: return spark.age < spark.life)
	queue_redraw()


func _spawn() -> void:
	var side := 1.0 if _rng.randf() < 0.5 else -1.0
	_sparks.append({
		"at": Vector2(side * _rng.randf_range(BODY.x * 0.6, BODY.x), -_rng.randf_range(4.0, BODY.y)),
		"speed": Vector2(side * _rng.randf_range(8.0, 30.0), -_rng.randf_range(14.0, 42.0)),
		"age": 0.0, "life": LIFE * _rng.randf_range(0.6, 1.0), "size": 2.0 if _rng.randf() < 0.45 else 1.0,
		"color": COLORS[_rng.randi() % COLORS.size()],
	})


func _draw() -> void:
	for spark in _sparks:
		var done: float = spark.age / spark.life
		var color: Color = HOT if done < 0.15 else spark.color
		color.a = 1.0 if done < 0.7 else 0.6
		var size: float = spark.size if done < 0.6 else 1.0
		draw_rect(Rect2(spark.at.round(), Vector2(size, size)), color)
