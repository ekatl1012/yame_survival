class_name FlameJet
extends Node2D
## 아르가네스 - 플레임: 누르고 있는 동안 끊기지 않고 뿜어 나오는 푸른 불줄기. 불티 하나하나가 앞으로 날아가며 퍼지고 식는다.

const PER_SECOND := 640.0
const LIFE := 0.34 ## 불티가 끝까지 날아가는 시간(초)
const SPREAD := 0.14 ## 좌우로 벌어지는 각도(라디안)
const COLORS: Array[Color] = [Color("ffffff"), Color("bfe8ff"), Color("6cc4ff"), Color("2f7cf0"), Color("1c3fae"), Color("14205c")]
const SIZES: Array[int] = [4, 6, 8, 8, 6, 3]
## [ 런더니움 전쟁 영웅 ]의 검푸른 불. 바깥부터 차례로 [색, 불티 크기의 몇 배, 이만큼 식을 때까지, 줄기의 가운데에서 이만큼 안쪽까지]
const DARK: Array[Array] = [[Color("05060f"), 1.5, 1.0, 9.0], [Color("0b1238"), 1.05, 0.95, 9.0], [Color("14297e"), 0.8, 0.8, 1.0], [Color("2450d8"), 0.55, 0.62, 0.75], [Color("5a9cff"), 0.32, 0.45, 0.5], [Color("d4f0ff"), 0.16, 0.25, 0.3]]
## 스태프의 끝: 옆으로 내질렀을 때, 위로 들었을 때, 아래로 겨눴을 때. SkinMoves.JET_MOVES의 그림과 맞춘다.
const STAFF_TIP := Vector2(50, -31)
const TIP_UP := Vector2(22, -61)
const TIP_DOWN := Vector2(19, 4)
const MUZZLE := Vector2(0, -9) ## 발에서 불이 나오는 곳까지

var _player: Player
var _sparks: Array[Dictionary] = [] ## {pos, speed, age, life, size}
var _due := 0.0


func _init(player: Player) -> void:
	_player = player
	z_index = 1


func _process(delta: float) -> void:
	if not is_instance_valid(_player): # 다인전에서 나간 사람
		queue_free()
		return
	for spark in _sparks:
		spark.age += delta
		spark.pos += spark.speed * delta
		spark.speed *= 1.0 - 1.1 * delta
	_sparks = _sparks.filter(func(spark): return spark.age < spark.life)
	if _player.is_flaming and not _player.dead:
		_due += delta * PER_SECOND
		while _due >= 1.0:
			_due -= 1.0
			_spit()
	if not _sparks.is_empty() or visible:
		visible = not _sparks.is_empty()
		queue_redraw()


func _spit() -> void:
	if _is_dark():
		_spit_dark()
		return
	var length := _player.flame_length()
	var way := _player.facing.rotated(randfn(0.0, SPREAD))
	var life := LIFE * randf_range(0.75, 1.1)
	_sparks.append({"pos": _player.position + MUZZLE + _player.facing * 9.0 + _player.facing.orthogonal() * randf_range(-8, 8), "speed": way * length / LIFE * randf_range(0.95, 1.2), "age": 0.0, "life": life, "size": randf_range(0.8, 1.25)})


## 식은 불티를 먼저, 뜨거운 불티를 위에 그린다.
func _draw() -> void:
	if _is_dark():
		_draw_dark()
		return
	for step in range(COLORS.size() - 1, -1, -1):
		for spark in _sparks:
			var t: float = spark.age / spark.life
			if int(t * COLORS.size()) != step:
				continue
			var size := roundf(SIZES[step] * spark.size)
			var at: Vector2 = (spark.pos - Vector2.ONE * size / 2.0).round()
			# 모서리를 깎은 네모 둘로 둥근 도트 덩어리를 만든다.
			draw_rect(Rect2(at + Vector2(1, 0), Vector2(size - 2.0, size)), COLORS[step])
			draw_rect(Rect2(at + Vector2(0, 1), Vector2(size, size - 2.0)), COLORS[step])


func _is_dark() -> bool:
	return _player.hero.skin() == SkinMoves.LONDINIUM


## 불은 스태프의 끝 한 곳에서만 나와 본래 불줄기의 끝으로 모인다. 두 곳에서 나오면 두 갈래로 보인다. 불이 닿는 자리는 본래와 같다.
func _spit_dark() -> void:
	var facing := _player.facing
	var tip := STAFF_TIP
	if absf(facing.y) > absf(facing.x) + 0.01: # HeroSprite.animate()가 위아래를 가르는 것과 같다.
		tip = TIP_DOWN if facing.y > 0.0 else TIP_UP
	if _player.hero.is_flipped():
		tip.x *= -1.0
	var off := randfn(0.0, 0.5)
	var start := _player.position + tip + facing.orthogonal() * off * 2.0
	var goal := _player.position + MUZZLE + facing * 9.0 + facing.rotated(off * 0.26) * _player.flame_length() * randf_range(0.95, 1.2)
	var life := LIFE * randf_range(0.75, 1.1)
	_sparks.append({"pos": start, "speed": (goal - start) / LIFE, "age": 0.0, "life": life, "size": randf_range(6.0, 11.0), "off": minf(absf(off), 1.0)})


## 새까만 겉불을 모두 깔고, 그 안쪽에 푸른 속불을 겹친다. 불티마다 날아가는 쪽으로 가시가 돋는다.
func _draw_dark() -> void:
	for layer in DARK:
		for spark in _sparks:
			var t: float = spark.age / spark.life
			if t > layer[2] or spark.get("off", 0.0) > layer[3]:
				continue
			var size: float = spark.size * layer[1] * (0.55 + 0.9 * sin(minf(t * 1.25 + 0.1, 1.0) * PI))
			var way: Vector2 = spark.speed.normalized()
			for i in 4: # 앞으로 갈수록 가늘어지는 네모 넷
				var side := maxf(roundf(size * (1.0 - i * 0.27)), 1.0)
				draw_rect(Rect2((spark.pos + way * size * 0.5 * i - Vector2.ONE * side / 2.0).round(), Vector2.ONE * side), layer[0])
