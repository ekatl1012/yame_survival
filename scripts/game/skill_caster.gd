class_name SkillCaster
extends Node2D
## Q/E/R 스킬을 쓰는 것들의 바탕: 범위 안의 적 찾기와 날아가는 것들. 스킬마다 _cast_이름()을 만든다.

const EXTRA_COLOR := Color("d8b8f0") ## 추가 피해 숫자의 색
## 날아가는 것의 색: 앞, 뒤따르는 불빛 둘. size는 꼬리의 굵기
const LOOKS := {
	"carry": {"head": Color("fff0b8"), "tail": Color("1a1014"), "tail2": Color("e8b23c"), "size": 5.0},
	"bullet": {"head": Color("ffffff"), "tail": Color("f2cf5c"), "tail2": Color("2a1c20"), "size": 3.0},
	"deathfire": {"head": Color("ffffff"), "tail": Color("8cd8ff"), "tail2": Color("2868e8"), "size": 7.0},
	"plate": {"head": Color("f8ecd0"), "tail": Color("c8a878"), "tail2": Color("6a5238"), "size": 4.0},
	"wisp": {"head": Color("ffffff"), "tail": Color("8fe6e0"), "tail2": Color("2a8088"), "size": 4.0},
	"light": {"head": Color("ffffff"), "tail": Color("ffe08a"), "tail2": Color("e0403c"), "size": 4.0},
}

var _game: Game
var _player: Player
var _bolts: Array[Dictionary] = [] ## 날아가는 것들. {pos, target, look, trail, land}


func _init(game: Game) -> void:
	_game = game
	_player = game.player
	z_index = 1


func cast(skill: String) -> void:
	call("_cast_" + skill)


## 멈춰 있던 시간만큼 기다린다. 그사이 판이 끝났으면 false.
func _wait(time: float) -> bool:
	var move := _game.mimic.current()
	await _game.get_tree().create_timer(time, false).timeout
	_game.mimic.resume(move)
	return is_inside_tree() and not _player.dead


func _middle() -> Vector2:
	return _player.position + Vector2(0, -9)


func _range() -> float:
	return _player.stats.attack_range()


func _in_circle(center: Vector2, radius: float) -> Array[Enemy]:
	return _game.targets_in(func(at: Vector2): return at.distance_to(center) <= radius + Enemy.RADIUS)


func _in_front(length: float, half_width: float) -> Array[Enemy]:
	var origin := _middle()
	var direction := _player.facing
	return _game.targets_in(func(at: Vector2): return _game.in_line(at - origin, direction, length, half_width))


func _seen() -> Array[Enemy]:
	return _game.targets_in(func(at: Vector2): return at.distance_to(_player.position) <= _player.sight() + Enemy.RADIUS, false)


func _nearest(list: Array[Enemy]) -> Enemy:
	var nearest: Enemy = null
	for enemy in list:
		if nearest == null or enemy.position.distance_to(_player.position) < nearest.position.distance_to(_player.position):
			nearest = enemy
	return nearest


# --- 날아가는 것 ---

func _shoot(look: String, target: Node2D, land: Callable, from := _middle()) -> void:
	_bolts.append({"pos": from, "target": target, "look": look, "trail": [] as Array[Vector2], "land": land})


func _process(delta: float) -> void:
	if _bolts.is_empty():
		return
	for bolt in _bolts.duplicate():
		if not is_instance_valid(bolt.target) or bolt.target is Enemy and bolt.target not in _game.enemies:
			_bolts.erase(bolt)
			continue
		var goal: Vector2 = bolt.target.position + Vector2(0, -9)
		var way: Vector2 = bolt.pos.direction_to(goal)
		bolt.trail.push_front(bolt.pos)
		if bolt.trail.size() > 8:
			bolt.trail.pop_back()
		bolt.pos = bolt.pos.move_toward(goal, Balance.BOLT_SPEED * delta)
		if bolt.pos.distance_to(goal) < 4.0:
			_bolts.erase(bolt)
			bolt.land.call(bolt.target, way)
	queue_redraw()


func _draw() -> void:
	for bolt in _bolts:
		var look: Dictionary = LOOKS[bolt.look]
		for i in range(bolt.trail.size() - 1, -1, -1):
			var side := roundf(maxf(look.size - i * 0.6, 1.0))
			draw_rect(Rect2((bolt.trail[i] - Vector2.ONE * side / 2.0).round(), Vector2.ONE * side), look.tail if i % 2 == 0 else look.tail2)
		draw_rect(Rect2((bolt.pos - Vector2(2, 2)).round(), Vector2(4, 4)), look.head)


## 스킬이 아닌 추가 피해
func _strike_extra(enemy: Enemy, damage: float) -> void:
	_game.extra_hit(enemy, damage * _player.power(), EXTRA_COLOR)
