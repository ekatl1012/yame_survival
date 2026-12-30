class_name RinSkills
extends SkillCaster
## 시로가네 린의 철제 조작. 바닥에 남긴 쇳조각을 잇고, 날리고, 뭉치고, 돌린다.

const IRON := Color("c4ccdc")
const CHAIN_TIME := 0.24

var _floor := IronFloor.new()
var _wires_left := 0.0
var _wire_tick := 0.0
var _flying: Array[Dictionary] = [] ## 회수로 날아오는 쇳조각 {at, seen}
var _recall_hits := {} ## 적 -> 이번 회수에 맞은 횟수
var _chains: Array[Dictionary] = [] ## {from, to, left}
var _is_staging := false
var _stage_tick := 0.0


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	add_child(_floor)
	if is_copy:
		return
	_player.rin.bloomed.connect(_bloom)
	_player.rin.deceived.connect(func():
		game.note("기만", IRON)
		game.effects.play("iron_fake", _middle() + Vector2(0, -8)))


## 입은 스킨의 연출로 바꿔 띄운다.
func _play(sheet: String, at: Vector2, angle := 0.0, size := 1.0, gray := false, mirrored := false) -> void:
	super(sheet if _is_copy else _player.hero.fx(sheet), at, angle, size, gray, mirrored)


## 철제 조작과 쇳가루(아이템): SPACE 스킬 한 번에 한 번만 부른다.
func on_space_hit(targets: Array[Enemy]) -> void:
	if _player.passive("iron_control") > 0.0:
		_player.rin.drop(targets[0].position)
	var powder := _player.inventory.effect("powder")
	if powder > 0.0:
		for enemy in targets:
			enemy.ills.powder_slow = powder
			enemy.ills.powder = Balance.POWDER_TIME


func _process(delta: float) -> void:
	super(delta)
	_step_clouds(delta)
	if _is_copy:
		return
	_step_wires(delta)
	_step_recall(delta)
	_step_stage(delta)
	_floor.shards = _player.rin.shards
	if not _chains.is_empty():
		for chain in _chains:
			chain.left -= delta
		_chains = _chains.filter(func(chain): return chain.left > 0.0)
		queue_redraw()


func _draw() -> void:
	super()
	for chain in _chains:
		IronFloor.draw_chain(self, chain.from, chain.to, chain.band)
	for shard in _flying:
		Flights.draw_iron(self, shard)


## 때릴 만한 적이 있으면 가장 가까운 적의 자리, 없으면 바라보는 앞
func _spot(ahead: float) -> Vector2:
	var enemy := _nearest(_real())
	return enemy.position if enemy else _player.position + _player.facing * ahead


func _real() -> Array[Enemy]:
	return _seen().filter(func(enemy): return not enemy.is_thing)


# --- 망 ---

func _cast_iron_dust() -> void:
	var at := _spot(60.0)
	_floor.clouds.append({"at": at, "radius": Balance.DUST_RADIUS * _player.seolui.reach(), "left": _time(Balance.DUST_TIME), "tick": 0.0})
	_play("iron_dust", at + Vector2(0, -6))


func _step_clouds(delta: float) -> void:
	for cloud in _floor.clouds:
		cloud.left -= delta
		cloud.tick -= delta
		if cloud.tick > 0.0 or cloud.left <= 0.0:
			continue
		cloud.tick += 1.0
		for enemy in _in_circle(cloud.at, cloud.radius):
			if not _hit("iron_dust", enemy, _stats.roll_damage("pro") * 0.6, Vector2.ZERO):
				enemy.ills.rust = _time(Balance.DUST_STICK)
	_floor.clouds = _floor.clouds.filter(func(cloud): return cloud.left > 0.0)


## 쇳조각들을 둘레를 따라 잇고, 하나 건너서도 이어 그물로 만든다.
func _cast_barbed_wire() -> void:
	var rin := _player.rin
	var lack := Balance.WIRE_MIN - rin.shards.size()
	if lack > 0:
		var center := _spot(50.0)
		for i in lack:
			rin.drop(center + Vector2.from_angle(TAU * i / lack + randf()) * 46.0)
	var spots: Array[Vector2] = []
	for shard in rin.shards:
		spots.append(shard.at)
	_floor.wires = weave(spots)
	_wires_left = Balance.WIRE_TIME
	_wire_tick = 0.0
	for spot in spots:
		_play("iron_break", spot + Vector2(0, -4))


## 점들을 둘레로 잇고, 넷이 넘으면 마주 보는 점끼리도 잇는다.
static func weave(spots: Array[Vector2]) -> Array[PackedVector2Array]:
	var lines: Array[PackedVector2Array] = []
	if spots.size() < 2:
		return lines
	var middle := Vector2.ZERO
	for spot in spots:
		middle += spot / spots.size()
	var order := spots.duplicate()
	order.sort_custom(func(a, b): return (a - middle).angle() < (b - middle).angle())
	for i in order.size():
		lines.append(PackedVector2Array([order[i], order[(i + 1) % order.size()]]))
	if order.size() > 3:
		for i in order.size() / 2:
			lines.append(PackedVector2Array([order[i], order[i + order.size() / 2]]))
	return lines


func _step_wires(delta: float) -> void:
	if _wires_left <= 0.0:
		return
	_wires_left -= delta
	if _wires_left <= 0.0:
		_floor.wires.clear()
		return
	var caught := _game.targets_in(func(at: Vector2): return _floor.wires.any(func(wire): return Geometry2D.get_closest_point_to_segment(at + Vector2(0, 7), wire[0], wire[1]).distance_to(at + Vector2(0, 7)) <= Balance.WIRE_HALF + Enemy.RADIUS))
	for enemy in caught:
		_slow(enemy, Balance.WIRE_SLOW, 0.3)
	_wire_tick -= delta
	if _wire_tick > 0.0:
		return
	_wire_tick += 1.0
	for enemy in caught: # 줄이 겹친 자리에서도 한 번만 다친다.
		_hit("barbed_wire", enemy, _stats.roll_damage("pro") * 0.9, Vector2.ZERO)


func _slow(enemy: Enemy, ratio: float, time: float) -> void:
	enemy.ills.heel_slow = maxf(ratio, enemy.ills.heel_slow if enemy.ills.heel > 0.0 else 0.0)
	enemy.ills.heel = maxf(enemy.ills.heel, time)


# --- 빠른 단일기 ---

func _cast_iron_beads() -> void:
	var target := _nearest(_real())
	var count := Balance.BEADS + (0 if _is_copy else int(_player.inventory.effect("more_beads")))
	var has_left := [_is_copy] # 쇳조각은 한 번만 남긴다.
	for i in count:
		if i > 0 and not await _wait(Balance.BEAD_GAP):
			return
		if not is_instance_valid(target) or target not in _game.enemies:
			target = _nearest(_real())
			if target == null:
				return
		_shoot("bead", target, func(enemy: Enemy, way: Vector2):
			_play("iron_break", enemy.position + Vector2(0, -10))
			if not has_left[0]:
				has_left[0] = true
				_player.rin.drop(enemy.position, Balance.BEAD_SHARDS)
			_hit("iron_beads", enemy, _stats.roll_damage("agi") * 0.6, way * 50.0))


func _cast_chain_spike() -> void:
	var target: Enemy = null
	for enemy in _real():
		if target == null or enemy.hp > target.hp:
			target = enemy
	if target == null:
		return
	var way := _player.position.direction_to(target.position)
	var caught: Array[Enemy] = [target]
	if _player.inventory.effect("spike_through") > 0.0:
		var behind := _nearest(_real().filter(func(other): return other != target and _game.in_line(other.position - target.position, way, 120.0, 16.0)))
		if behind:
			caught.append(behind)
	var end: Vector2 = caught[-1].position + Vector2(0, -10)
	var is_band := not _is_copy and _player.hero.skin() == "rin_ironhead" # 사슬 대신 포박대를 뻗는다.
	var from := _player.position + Vector2(clampf(end.x - _player.position.x, -46.0, 46.0), -35) if is_band else _middle() # 포박대는 뻗은 손에서 나간다.
	_chains.append({"from": from, "to": end, "left": CHAIN_TIME, "band": is_band})
	_game.effects.launch("chain", from, [end, is_band])
	_play("iron_spike", end, way.angle())
	for enemy in caught:
		if _hit("chain_spike", enemy, _stats.roll_damage("agi") * 3.0, Vector2.ZERO):
			continue
		if enemy.is_boss:
			_slow(enemy, Balance.SPIKE_SLOW, Balance.SPIKE_SLOW_TIME)
		else:
			enemy.stun(Balance.SPIKE_HOLD)


func _cast_iron_recall() -> void:
	_recall_hits.clear()
	var spots: Array = _player.rin.take()
	for spot in spots:
		_flying.append({"at": spot, "seen": {}})
	if not spots.is_empty():
		_game.effects.launch("iron", _player.position, [spots, _player])


func _step_recall(delta: float) -> void:
	if _flying.is_empty():
		return
	for shard in _flying.duplicate():
		var from: Vector2 = shard.at
		shard.at = from.move_toward(_player.position, Balance.RECALL_SPEED * delta)
		for enemy in _game.targets_in(func(at: Vector2): return Geometry2D.get_closest_point_to_segment(at, from, shard.at).distance_to(at) <= Balance.RECALL_HALF + Enemy.RADIUS):
			if shard.seen.has(enemy) or _recall_hits.get(enemy, 0) >= Balance.RECALL_HITS:
				continue
			shard.seen[enemy] = true
			_recall_hits[enemy] = _recall_hits.get(enemy, 0) + 1
			_play("iron_break", enemy.position + Vector2(0, -10))
			_hit("iron_recall", enemy, _stats.roll_damage("agi") * 0.8, from.direction_to(shard.at) * 40.0)
		if shard.at.distance_to(_player.position) < 2.0:
			_flying.erase(shard)
	queue_redraw()


# --- 무거운 범위기 ---

func _cast_crush_iron() -> void:
	var at := _spot(60.0)
	var spots := _player.rin.take()
	for spot in spots:
		_game.effects.fly("iron_shard", spot + Vector2(0, -6), spot.direction_to(at), spot.distance_to(at), Balance.CRUSH_WAIT * 0.5)
	_play("iron_crush", at + Vector2(0, -34))
	if not await _wait(Balance.CRUSH_WAIT):
		return
	var radius := Balance.CRUSH_RADIUS * _player.seolui.reach()
	_play("iron_blast", at, 0.0, radius / 60.0)
	_game.shake(5.0)
	for enemy in _in_circle(at, radius):
		_hit("crush_iron", enemy, _stats.roll_damage("str") * 2.4 * (1.0 + spots.size() * Balance.CRUSH_SHARD), at.direction_to(enemy.position) * 180.0)


func _cast_girders() -> void:
	var power := 1.0 if _is_copy else 1.0 + _player.rin.take().size() * Balance.GIRDER_SHARD
	var chosen: Array[Enemy] = []
	for i in Balance.GIRDERS:
		if i > 0 and not await _wait(Balance.GIRDER_GAP):
			return
		var seen := _real()
		var fresh := seen.filter(func(enemy): return enemy not in chosen) # 되도록 저마다 다른 적을 노린다.
		var pool := fresh if not fresh.is_empty() else seen
		var at := _player.position + Vector2.from_angle(randf() * TAU) * _player.sight() * 0.5
		if not pool.is_empty():
			var target: Enemy = pool.pick_random()
			chosen.append(target)
			at = target.position
		_play("iron_girder", at, randf_range(-0.5, 0.5), 0.5) # 그림의 길이를 피해 범위에 맞춘다.
		_game.shake(3.0)
		for enemy in _in_circle(at, Balance.GIRDER_RADIUS * _player.seolui.reach()):
			_hit("girders", enemy, _stats.roll_damage("str") * 2.7 * power, at.direction_to(enemy.position) * 140.0)


# --- 은백의 무대 ---

func _cast_silver_stage() -> void:
	_player.rin.stage_left = Balance.SILVER_TIME
	_is_staging = true
	_stage_tick = 0.0
	_play("iron_blast", _middle(), 0.0, 0.7)


func _step_stage(delta: float) -> void:
	if not _is_staging:
		return
	var rin := _player.rin
	if rin.stage_left <= 0.0:
		_is_staging = false
		_end_stage()
		return
	var count := rin.shards.size()
	for i in count:
		var goal := _player.position + Vector2.from_angle(_game.elapsed * 3.2 + TAU * i / count) * Balance.SILVER_RADIUS * Vector2(1.0, 0.85)
		rin.shards[i].at = rin.shards[i].at.move_toward(goal, 420.0 * delta)
	_stage_tick -= delta
	if _stage_tick > 0.0:
		return
	_stage_tick += Balance.SILVER_TICK
	for enemy in _game.targets_in(func(at: Vector2): return rin.shards.any(func(shard): return shard.at.distance_to(at + Vector2(0, 7)) <= Balance.SILVER_TOUCH + Enemy.RADIUS)):
		_hit("silver_stage", enemy, _stats.roll_damage("pro") * 0.35, Vector2.ZERO)


func _end_stage() -> void:
	if _player.dead:
		return
	for spot in _player.rin.take():
		_play("iron_blast", spot, 0.0, Balance.SILVER_BLAST / 60.0)
		for enemy in _in_circle(spot, Balance.SILVER_BLAST):
			_hit("silver_stage", enemy, _stats.roll_damage("str") * 0.45, spot.direction_to(enemy.position) * 60.0)
	_game.shake(4.0)


# --- 철 백합 ---

func _bloom() -> void:
	var is_owned := _player.inventory.effect("lily") > 0.0
	var best := Rin.STATS[0]
	for stat in Rin.STATS:
		if _player.stats.total(stat) > _player.stats.total(best):
			best = stat
	_play("iron_lily", _player.position + Vector2(0, -6))
	_player.heal(_player.stats.max_hp() * (Balance.LILY_HEAL_OWNER if is_owned else Balance.LILY_HEAL))
	for enemy in _in_circle(_player.position, Balance.LILY_RADIUS):
		_strike_extra(enemy, _player.stats.roll_damage(best) * Balance.LILY_POWER * _player.stats.skill_mult())
