class_name MableSkills
extends SkillCaster
## 메이블의 Q와 R 스킬. 공격을 흘려 넘기고 뒤로 빠져나가거나, 가까운 적들 사이를 오가며 난도질한다.

const SHRED_DRAWN := 120.0 ## 그림 속 길이(px)
const FOOT := Vector2(28, 46) ## 두른 빛의 그림에서 발이 놓이는 곳
const GLOW := preload("res://assets/effects/mab_glow.png")
const GLOW_FRAMES := 8

var _glow: Sprite2D ## 단검을 세우고 있는 동안 발밑을 감도는 빛
var _time_passed := 0.0


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	_player.mable.noted.connect(func(text): game.note(text, Mable.GOLD))
	_player.mable.dodged.connect(func(): game.effects.play("mab_dodge", _player.position + Vector2(0, -12), 0.0, 1.0))
	_player.mable.slipped.connect(_slip_behind)
	_glow = make_glow()
	add_child(_glow)


## 망토 자락의 금빛. 보스도 함께 쓴다.
static func make_glow() -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = GLOW
	s.hframes = GLOW_FRAMES
	s.centered = false
	s.offset = -FOOT
	s.z_index = Effects.BEHIND
	s.visible = false
	return s


func _process(delta: float) -> void:
	super(delta)
	if _is_copy:
		return
	_time_passed += delta
	_glow.visible = _player.mable.parry_left > 0.0 and not _player.dead
	_glow.position = _player.position
	_glow.frame = int(_time_passed * 10.0) % GLOW_FRAMES


# --- 흘려 넘기기 ---

func _cast_mab_parry() -> void:
	_player.mable.parry_left = _time(Balance.MAB_PARRY_TIME)
	_play("mab_parry", _middle())


## 때린 적의 뒤로 빠져나간다.
func _slip_behind(attacker: Enemy) -> void:
	var from := _player.position
	_game.effects.play("mab_parry", from + Vector2(0, -9))
	_game.note("흘려 넘기기", Mable.GOLD)
	if not is_instance_valid(attacker):
		return
	var way := from.direction_to(attacker.position)
	if way == Vector2.ZERO:
		way = _player.facing
	_player.position = _game.to_land(attacker.position + way * Balance.MAB_PARRY_BEHIND)
	_player.facing = Vector2.from_angle(snappedf((-way).angle(), PI / 4))


# --- 난도질 ---

## 가장 가까운 적과 그 둘레의 적 사이를 오가며 세 바퀴 벤다. 도중에 쓰러진 적은 건너뛴다.
func _cast_mab_shred() -> void:
	var first := _nearest(_seen().filter(func(enemy): return not enemy.is_thing))
	if first == null:
		return
	var power := 1.0 if _is_copy else _player.mable.ready_blow("mab_shred")
	var reach := Balance.MAB_SHRED_AROUND * (1.0 if _is_copy else _player.mable.blow_reach)
	var others: Array[Enemy] = _in_circle(first.position, reach).filter(func(enemy): return enemy != first and not enemy.is_thing)
	others.sort_custom(func(a, b): return a.position.distance_squared_to(first.position) < b.position.distance_squared_to(first.position))
	var targets: Array[Enemy] = [first]
	targets.append_array(others.slice(0, Balance.MAB_SHRED_MORE))
	var rounds: int = Balance.MAB_SHRED.size()
	_player.office.untouchable = maxf(_player.office.untouchable, Balance.MAB_SHRED_ROUND * rounds + 0.1)
	for turn in rounds:
		for i in targets.size():
			if is_instance_valid(targets[i]) and targets[i] in _game.enemies:
				_shred(targets[i], Balance.MAB_SHRED[turn] * power * (1.0 if i == 0 else Balance.MAB_SHRED_SIDE))
			if not await _wait(Balance.MAB_SHRED_ROUND / targets.size()):
				return


## 적을 스쳐 지나가며 한 번 벤다.
func _shred(enemy: Enemy, power: float) -> void:
	var from := _player.position
	var way := from.direction_to(enemy.position)
	if way == Vector2.ZERO:
		way = _player.facing
	var to := enemy.position + way * Balance.MAB_SHRED_PAST
	_player.dash(to - from, 0.05)
	_play("mab_shred", from.lerp(to, 0.5) + Vector2(0, -9), way.angle(), maxf(from.distance_to(to), 40.0) / SHRED_DRAWN)
	_play("mab_nick", enemy.position + Vector2(0, -12), randf() * TAU)
	if enemy.hp <= enemy.max_hp * 0.5:
		power *= 1.0 + Balance.MAB_SHRED_LOW
	_game.aimed = 1
	if not _hit("mab_shred", enemy, _stats.roll_damage("agi") * power, way * 20.0):
		_player.mable.renew(enemy, _time(Balance.MAB_SCAR_TIME))
	_game.shake(1.0)
