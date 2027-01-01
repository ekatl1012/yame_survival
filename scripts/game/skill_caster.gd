class_name SkillCaster
extends Node2D
## Q/E/R 스킬을 쓰는 것들의 바탕: 범위 안의 적 찾기와 날아가는 것들. 스킬마다 _cast_이름()을 만든다.

const COPY_TINT := Color(1.0, 0.86, 0.62)
const EXTRA_COLOR := Color("d8b8f0") ## 추가 피해 숫자의 색
## 날아가는 것의 색: 앞, 뒤따르는 불빛 둘. size는 꼬리의 굵기
const LOOKS := {
	"carry": {"head": Color("fff0b8"), "tail": Color("1a1014"), "tail2": Color("e8b23c"), "size": 5.0},
	"bullet": {"head": Color("ffffff"), "tail": Color("f2cf5c"), "tail2": Color("2a1c20"), "size": 3.0},
	"deathfire": {"head": Color("ffffff"), "tail": Color("8cd8ff"), "tail2": Color("2868e8"), "size": 7.0},
	"lon_deathfire": {"head": Color("d4f0ff"), "tail": Color("0b1238"), "tail2": Color("2450d8"), "size": 7.0},
	"plate": {"head": Color("f8ecd0"), "tail": Color("c8a878"), "tail2": Color("6a5238"), "size": 4.0},
	"nob_plate": {"head": Color("fff8dc"), "tail": Color("f0c850"), "tail2": Color("1f7a4c"), "size": 5.0},
	"wisp": {"head": Color("ffffff"), "tail": Color("8fe6e0"), "tail2": Color("2a8088"), "size": 4.0},
	"starlight": {"head": Color("ffffff"), "tail": Color("ffe9a8"), "tail2": Color("d8a840"), "size": 3.0},
	"ember": {"head": Color("f2fbff"), "tail": Color("6cc0ff"), "tail2": Color("2050d0"), "size": 6.0},
	"kindle": {"head": Color("fff6c0"), "tail": Color("ffb040"), "tail2": Color("e0503a"), "size": 5.0},
	"freeshot": {"head": Color("ffffff"), "tail": Color("5c6cd8"), "tail2": Color("101430"), "size": 5.0},
	"needle": {"head": Color("e8ffd0"), "tail": Color("5c9c4c"), "tail2": Color("16201a"), "size": 2.0},
	"bead": {"head": Color("ffffff"), "tail": Color("9aa4b8"), "tail2": Color("3a4054"), "size": 4.0},
	"sparkle": {"head": Color("ffffff"), "tail": Color("ffe28a"), "tail2": Color("c8902c"), "size": 4.0},
	"sw_bullet": {"head": Color("ffffff"), "tail": Color("ffc860"), "tail2": Color("3a1a14"), "size": 3.0},
	"sw_missile": {"head": Color("ffe9c0"), "tail": Color("e0503a"), "tail2": Color("54424a"), "size": 4.0},
	"jg_wind": {"head": Color("ffd8c8"), "tail": Color("b0161f"), "tail2": Color("5e0a12"), "size": 6.0},
	"el_breath": {"head": Color("ffffff"), "tail": Color("b9a8f0"), "tail2": Color("4a4ea8"), "size": 5.0},
	"light": {"head": Color("ffffff"), "tail": Color("ffe08a"), "tail2": Color("e0403c"), "size": 4.0},
}

var _game: Game
var _player: Player
var _stats: PlayerStats ## 주사위를 굴릴 스탯
var _is_copy := false ## 이담연이 책갈피로 베낀 스킬. 원래 주인의 별과 아이템은 붙지 않는다.
var _bolts: Array[Dictionary] = [] ## 날아가는 것들. {pos, target, look, trail, land}


func _init(game: Game, is_copy := false) -> void:
	_game = game
	_player = game.player
	_is_copy = is_copy
	_stats = CopyStats.new(_player.stats) if is_copy else _player.stats
	z_index = 1


func cast(skill: String) -> void:
	if _is_copy:
		(_stats as CopyStats).ratio = _player.damyeon.copy_ratio()
	_player.hero.act(SkinMoves.pick(_player.hero.costume, skill))
	var before := _game.tally.casting
	_game.tally.casting = Tally.title_of(skill)
	call("_cast_" + skill)
	_game.tally.casting = before


## 스킬로 때린다. dice는 굴린 주사위의 합. 쓰러뜨렸으면 true.
func _hit(skill: String, enemy: Enemy, dice: float, push: Vector2, extra := {}) -> bool:
	if _is_copy:
		return _game.copy_hit(skill, enemy, dice * _player.damyeon.copy_ratio(), push, extra)
	return _game.skill_hit(skill, enemy, dice, push, extra)


## 베낀 스킬의 연출은 옅은 세피아색으로 물든다.
func _play(sheet: String, at: Vector2, angle := 0.0, size := 1.0, gray := false, mirrored := false) -> void:
	_game.effects.play(sheet, at, angle, size, gray, mirrored, COPY_TINT if _is_copy else Color.WHITE)


## 스킬이 거는 효과의 지속 시간
func _time(time: float) -> float:
	return time * _player.damyeon.copy_ratio() if _is_copy else time


## 멈춰 있던 시간만큼 기다린다. 그사이 판이 끝났으면 false.
func _wait(time: float) -> bool:
	var move := _game.mimic.current()
	await _game.get_tree().create_timer(time, false).timeout
	_game.mimic.resume(move)
	return is_inside_tree() and not _player.dead


func _middle() -> Vector2:
	return _player.position + Vector2(0, -9)


func _range() -> float:
	return _stats.attack_range() * _player.seolui.reach()


func _in_circle(center: Vector2, radius: float) -> Array[Enemy]:
	return _game.targets_in(func(at: Vector2): return at.distance_to(center) <= radius + Enemy.RADIUS)


func _in_front(length: float, half_width: float) -> Array[Enemy]:
	var origin := _middle()
	var direction := _player.facing
	return _game.targets_in(func(at: Vector2): return _game.in_line(at - origin, direction, length, half_width))


func _seen() -> Array[Enemy]:
	var far := _player.sight() + Enemy.RADIUS
	return _game.targets_in(func(at: Vector2): return at.distance_to(_player.position) <= far, false)


func _nearest(list: Array[Enemy]) -> Enemy:
	var nearest: Enemy = null
	_game.aimed = 1
	for enemy in list:
		if nearest == null or enemy.position.distance_to(_player.position) < nearest.position.distance_to(_player.position):
			nearest = enemy
	return nearest


# --- 날아가는 것 ---

func _shoot(look: String, target: Node2D, land: Callable, from := _middle()) -> void:
	_bolts.append({"pos": from, "target": target, "look": look, "trail": [] as Array[Vector2], "land": land})
	_game.effects.launch("bolt", from, [look, target])


func _process(delta: float) -> void:
	if _bolts.is_empty():
		return
	for bolt in _bolts.duplicate():
		if not is_instance_valid(bolt.target) or bolt.target is Enemy and bolt.target not in _game.enemies:
			_bolts.erase(bolt)
			continue
		var goal: Vector2 = bolt.target.position + Vector2(0, -9)
		var way: Vector2 = bolt.pos.direction_to(goal)
		if Flights.step_bolt(bolt, delta):
			_bolts.erase(bolt)
			_game.aimed = 1
			bolt.land.call(bolt.target, way)
	queue_redraw()


func _draw() -> void:
	for bolt in _bolts:
		Flights.draw_bolt(self, bolt)


## 스킬이 아닌 추가 피해
func _strike_extra(enemy: Enemy, damage: float) -> void:
	_game.extra_hit(enemy, damage * _player.power(), EXTRA_COLOR)
