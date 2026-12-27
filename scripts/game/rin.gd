class_name Rin
extends RefCounted
## 나히아의 시로가네 린 테크로 쌓이는 상태들: 바닥에 남긴 쇳조각, 기만, 태만, 은백의 무대, 철 백합.
## 적을 때리는 일은 RinSkills가 한다.

signal bloomed ## 쇳조각을 많이 써서 철 백합이 핀다.
signal deceived ## 가짜가 공격을 대신 맞고 부서졌다.

const ID := "rin"
const STATS: Array[String] = ["pro", "agi", "str"]

var shards: Array[Dictionary] = [] ## 바닥의 쇳조각 {at, left, look}
var spent := 0 ## 철 백합이 피기까지 쓴 쇳조각
var stage_left := 0.0 ## 은백의 무대가 남은 시간

var _p: Player
var _deceit_wait := 0.0
var _still := 0.0 ## 가만히 있은 시간(초)
var _sloth_tick := 0.0
var _dog_hp := 1.0 ## 이번 웨이브 들개의 체력. 큰 몹을 가려낸다.


func _init(player: Player) -> void:
	_p = player


func step(delta: float, is_moving: bool) -> void:
	_deceit_wait = maxf(_deceit_wait - delta, 0.0)
	stage_left = maxf(stage_left - delta, 0.0)
	if stage_left <= 0.0: # 무대 위에서 도는 쇳조각은 사라지지 않는다.
		for shard in shards:
			shard.left -= delta
		shards = shards.filter(func(shard): return shard.left > 0.0)
	_still = 0.0 if is_moving else _still + delta
	if not is_idle():
		_sloth_tick = 0.0
		return
	_sloth_tick += delta
	if _sloth_tick >= 1.0:
		_sloth_tick -= 1.0
		drop(_p.position + Vector2.from_angle(randf() * TAU) * randf_range(6.0, 16.0))


func start_wave(wave: int) -> void:
	_dog_hp = Balance.dog_stats(wave).hp


func finish_wave() -> void:
	shards.clear()
	stage_left = 0.0


# --- 쇳조각 ---

func most() -> int:
	return Balance.SHARDS_MORE if _p.techs.passive("shard_heap") > 0.0 else Balance.SHARDS


## 쇳조각을 남긴다. 넘치면 가장 오래된 것부터 사라진다. 흐트러진 동안에는 생기지 않는다.
func drop(at: Vector2, count := 1) -> void:
	if _p.is_staggered():
		return
	for i in count:
		var spot := at + (Vector2.from_angle(TAU * i / count + randf()) * 13.0 if count > 1 else Vector2.ZERO)
		shards.append({"at": spot, "left": Balance.SHARD_TIME + _p.inventory.effect("shard_time"), "look": randi() % IronFloor.LOOKS})
	while shards.size() > most():
		shards.pop_front()


## 바닥의 쇳조각을 모두 거두어 자리들을 돌려준다.
func take() -> Array[Vector2]:
	var spots: Array[Vector2] = []
	for shard in shards:
		spots.append(shard.at)
	shards.clear()
	_spend(spots.size())
	return spots


func _spend(count: int) -> void:
	if _p.passive("iron_lily") <= 0.0:
		return
	spent += count
	var every := Balance.LILY_EVERY_OWNER if _p.inventory.effect("lily") > 0.0 else Balance.LILY_EVERY
	if spent >= every:
		spent -= every
		bloomed.emit()


# --- 붙는 값 ---

func guard() -> float:
	return _p.passive("iron_armor") + _p.inventory.effect("shard_guard") if shards.size() >= Balance.ARMOR_SHARDS else 0.0


func speed() -> float:
	return _p.passive("drifting_iron") * shards.size()


func power() -> float:
	return _p.passive("arrogance") if _p.hp >= _p.stats.max_hp() * Balance.ARROGANCE_LINE else 0.0


func power_against(enemy: Enemy) -> float:
	var ratio := _p.passive("silver_villain") if enemy.ill("rust") > 0.0 else 0.0
	if enemy.is_boss:
		ratio += _p.inventory.effect("boss_power")
	if enemy.is_boss or enemy.max_hp > _dog_hp * Balance.ABSORB_SMALL:
		ratio += _p.passive("shatter_all")
	return ratio


## SPACE 스킬의 쿨타임에 곱하는 값
func strike_rest() -> float:
	return 1.0 - Balance.SILVER_COOLDOWN if stage_left > 0.0 else 1.0


## 태만: 가만히 서 있는지
func is_idle() -> bool:
	return _p.passive("sloth") > 0.0 and _still >= Balance.SLOTH_DELAY - _p.inventory.effect("quick_sloth")


## 태만으로 늘어나는 MP 회복
func rest_mp() -> float:
	return _p.passive("sloth") if is_idle() else 0.0


## 기만: 쇠로 만든 가짜가 공격을 대신 맞는다.
func deceives() -> bool:
	if _deceit_wait > 0.0 or _p.passive("deceit") <= 0.0:
		return false
	_deceit_wait = Balance.DECEIT_EVERY - _p.inventory.effect("deceit")
	drop(_p.position, Balance.DECEIT_SHARDS)
	deceived.emit()
	return true
