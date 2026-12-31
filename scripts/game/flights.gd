class_name Flights
extends Node2D
## 스킬에서 날아가는 작은 것들(불씨, 구슬, 총알, 단도, 파편, 흑조, 쇳조각, 사슬, 실). 다인전에서 다른 사람이 쏜 것을 보이기만 한다. 피해는 쏜 사람이 셈한다.
## 쏠 때마다 Effects.launch()로 알리고, 받은 쪽은 take()로 같은 길을 따라 날린다. 그리는 것은 쏜 사람의 화면도 여기 것을 쓴다.

const KNIFE := preload("res://assets/sprites/knife_fly.png")
const SHARD := preload("res://assets/effects/luna_shard.png")
const SWAN := preload("res://assets/effects/srn_swan.png")
const SWAN_FRAMES := 8
const TRAIL := 8 ## 꼬리에 남는 자리의 수
const BEND_NEAR := 80.0 ## 꺾인 단도를 찾는 거리
const MOST := 160 ## 이보다 많으면 먼저 것부터 지운다.

var _game: Game
var _flying: Array[Dictionary] = [] ## {kind, at, 그 밖에 종류마다 쓰는 것}
var _passed := 0.0


func _init(game: Game) -> void:
	_game = game
	z_index = 1


func take(kind: String, from: Vector2, more: Array) -> void:
	match kind:
		"bolt": # [모습, 겨눈 몹이나 사람]
			if SkillCaster.LOOKS.has(more[0]) and is_instance_valid(more[1]):
				_flying.append({"kind": kind, "pos": from, "look": more[0], "target": more[1], "trail": [] as Array[Vector2]})
		"knife": # [방향, 거리, 진짜인지]
			_flying.append({"kind": kind, "at": from, "way": more[0], "left": more[1], "real": more[2]})
		"bend": # [방향, 거리]
			for one in _flying:
				if one.kind == "knife" and one.real and one.at.distance_to(from) <= BEND_NEAR:
					one.at = from
					one.way = more[0]
					one.left = more[1]
					break
		"shard", "swan": # [방향, 거리나 시간]
			_flying.append({"kind": kind, "at": from, "way": more[0], "left": more[1]})
		"iron": # [자리들, 부른 사람]
			for spot: Vector2 in more[0]:
				_flying.append({"kind": kind, "at": spot, "target": more[1]})
		"chain": # [닿은 곳, 포박대인지]
			_flying.append({"kind": kind, "from": from, "to": more[0], "left": RinSkills.CHAIN_TIME, "band": more.size() > 1 and more[1]})
		"trace": # [닿은 곳, 신성탄인지, 흑백인지, 리볼버의 총알인지]
			_flying.append({"kind": kind, "from": from, "to": more[0], "age": 0.0, "holy": more[1], "gray": more[2], "shot": more.size() > 3 and more[3]})
		"thread": # [닿은 곳, 총알인지]
			_flying.append({"kind": kind, "from": from, "to": more[0], "age": 0.0, "shot": more[1]})
		"field": # [남은 시간, 반지름, 검은 꽃밭인지]
			var field := FlowerField.new(more[1], more[0], more[2])
			field.is_told = true
			field.is_shown = true
			field.position = from
			_game.add_child(field)
	while _flying.size() > MOST:
		_flying.pop_front()


func _process(delta: float) -> void:
	if _flying.is_empty():
		return
	_passed += delta
	_flying = _flying.filter(_step.bind(delta))
	queue_redraw()


## 한 걸음 나아간다. 다 날아갔으면 false.
func _step(one: Dictionary, delta: float) -> bool:
	match one.kind:
		"bolt":
			if not _is_there(one.target):
				return false
			return not step_bolt(one, delta)
		"knife", "shard":
			var gone := minf((Balance.KNIFE_SPEED if one.kind == "knife" else Balance.MIRROR_SPEED) * delta, one.left)
			one.at += one.way * gone
			one.left -= gone
			var at: Vector2 = one.at
			if one.kind == "shard" and _game.enemies.any(func(enemy): return enemy.body().any(func(point): return point.distance_to(at) <= Balance.MIRROR_WIDTH + Enemy.RADIUS)):
				return false
			return one.left > 0.0
		"swan":
			one.at += one.way * Balance.SRN_SWAN_SPEED * delta
			one.left -= delta
			return one.left > 0.0
		"iron":
			if not _is_there(one.target):
				return false
			one.at = one.at.move_toward(one.target.position, Balance.RECALL_SPEED * delta)
			return one.at.distance_to(one.target.position) >= 2.0
		"chain":
			one.left -= delta
			return one.left > 0.0
	one.age += delta
	return one.age < (CeresSkills.trace_time(one) if one.kind == "trace" else WernaSkills.THREAD_TIME)


func _is_there(target: Variant) -> bool:
	return is_instance_valid(target) and (not target is Enemy or target in _game.enemies)


func _draw() -> void:
	for one in _flying:
		match one.kind:
			"bolt": draw_bolt(self, one)
			"knife": draw_knife(self, one)
			"shard": draw_shard(self, one)
			"swan": draw_swan(self, one, _passed)
			"iron": draw_iron(self, one)
			"chain": IronFloor.draw_chain(self, one.from, one.to, one.band)
			"trace": CeresSkills.draw_trace(self, one)
			"thread": WernaSkills.draw_thread(self, one)


# --- 쏜 사람의 화면도 함께 쓰는 것 ---

## 겨눈 쪽으로 나아간다. 닿았으면 true.
static func step_bolt(bolt: Dictionary, delta: float) -> bool:
	var goal: Vector2 = bolt.target.position + Vector2(0, -9)
	bolt.trail.push_front(bolt.pos)
	if bolt.trail.size() > TRAIL:
		bolt.trail.pop_back()
	bolt.pos = bolt.pos.move_toward(goal, Balance.BOLT_SPEED * delta)
	return bolt.pos.distance_to(goal) < 4.0


static func draw_bolt(on: CanvasItem, bolt: Dictionary) -> void:
	var look: Dictionary = SkillCaster.LOOKS[bolt.look]
	for i in range(bolt.trail.size() - 1, -1, -1):
		var side := roundf(maxf(look.size - i * 0.6, 1.0))
		on.draw_rect(Rect2((bolt.trail[i] - Vector2.ONE * side / 2.0).round(), Vector2.ONE * side), look.tail if i % 2 == 0 else look.tail2)
	on.draw_rect(Rect2((bolt.pos - Vector2(2, 2)).round(), Vector2(4, 4)), look.head)


static func draw_knife(on: CanvasItem, knife: Dictionary) -> void:
	on.draw_set_transform(knife.at.round(), knife.way.angle())
	on.draw_texture(KNIFE, -KNIFE.get_size() / 2.0, Color.WHITE if knife.real else Color(0.6, 0.6, 0.75, 0.5))
	on.draw_set_transform(Vector2.ZERO)


static func draw_shard(on: CanvasItem, shard: Dictionary) -> void:
	on.draw_set_transform(shard.at.round(), shard.way.angle())
	on.draw_texture(SHARD, -SHARD.get_size() / 2.0)
	on.draw_set_transform(Vector2.ZERO)


static func draw_swan(on: CanvasItem, swan: Dictionary, time: float) -> void:
	on.draw_set_transform(swan.at.round(), 0.0, Vector2(-1.0 if swan.way.x < 0.0 else 1.0, 1.0))
	on.draw_texture_rect_region(SWAN, Rect2(-12, -12, 24, 24), Rect2(int(time * 12.0) % SWAN_FRAMES * 24, 0, 24, 24), Color(1, 1, 1, clampf(swan.left * 3.0, 0.0, 1.0)))
	on.draw_set_transform(Vector2.ZERO)


static func draw_iron(on: CanvasItem, shard: Dictionary) -> void:
	on.draw_rect(Rect2(shard.at.round() - Vector2(4, 4), Vector2(8, 8)), IronFloor.RIM)
	on.draw_rect(Rect2(shard.at.round() - Vector2(3, 3), Vector2(6, 6)), IronFloor.WIRE)
	on.draw_rect(Rect2(shard.at.round() - Vector2(2, 2), Vector2(3, 3)), IronFloor.LIGHT)
