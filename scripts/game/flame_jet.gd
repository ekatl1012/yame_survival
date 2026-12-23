class_name FlameJet
extends Node2D
## 아르가네스 - 플레임: 누르고 있는 동안 끊기지 않고 뿜어 나오는 푸른 불줄기. 불티 하나하나가 앞으로 날아가며 퍼지고 식는다.

const PER_SECOND := 300.0
const LIFE := 0.34 ## 불티가 끝까지 날아가는 시간(초)
const SPREAD := 0.11 ## 좌우로 벌어지는 각도(라디안)
const COLORS: Array[Color] = [Color("ffffff"), Color("bfe8ff"), Color("6cc4ff"), Color("2f7cf0"), Color("1c3fae"), Color("14205c")]
const SIZES: Array[int] = [4, 6, 8, 8, 6, 3]
const MUZZLE := Vector2(0, -9) ## 발에서 불이 나오는 곳까지

var _player: Player
var _sparks: Array[Dictionary] = [] ## {pos, speed, age, life, size}
var _due := 0.0


func _init(player: Player) -> void:
	_player = player
	z_index = 1


func _process(delta: float) -> void:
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
	var length := _player.flame_length()
	var way := _player.facing.rotated(randfn(0.0, SPREAD))
	var life := LIFE * randf_range(0.75, 1.1)
	_sparks.append({"pos": _player.position + MUZZLE + _player.facing * 9.0 + _player.facing.orthogonal() * randf_range(-2, 2), "speed": way * length / LIFE * randf_range(0.95, 1.2), "age": 0.0, "life": life, "size": randf_range(0.8, 1.25)})


## 식은 불티를 먼저, 뜨거운 불티를 위에 그린다.
func _draw() -> void:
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
