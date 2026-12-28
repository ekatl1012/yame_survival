class_name Rival
extends Enemy
## 경쟁전의 마지막 웨이브에서 적 팀 한 사람을 맡는 상대. 모습은 RemotePlayer가 그리고, 이것은 그 자리를 따라다니며 모든 스킬에 몹처럼 맞는다.
## 체력은 보스만큼 부풀려 두어 스킬의 피해와 비율이 보스를 때릴 때와 같게 나오고, 그 사람에게 닿을 때 power만큼 줄어든다.

var remote: Fighter
var power := Balance.duel_power(Duel.scale()) ## 보스에게 줄 피해를 사람에게 줄 피해로 바꾸는 배수

var _hits := 0.0 ## 아직 알리지 않은, 때린 피해
var _drops := 0.0 ## 아직 알리지 않은, 출혈처럼 스며드는 피해
var _shock := 0.0 ## 아직 알리지 않은 기절
var _stun_rest := 0.0 ## 다시 기절시킬 수 있을 때까지
var _told_pace := 1.0


func _init(who: Fighter) -> void:
	super({"hp": 1.0, "damage": 1.0, "speed": Balance.BASE_MOVE_SPEED, "xp": 0}, SHADOW, 1)
	remote = who
	speed = Balance.BASE_MOVE_SPEED
	is_boss = true # 처형이나 "몹이면 바로" 하는 효과가 보스를 때릴 때처럼 약해진다.
	is_spawn = true
	kind_id = "rival"
	danger = Danger.new()
	for part: CanvasItem in get_children():
		part.visible = false
	follow()


## 그 사람의 자리와 체력을 따라간다.
func follow() -> void:
	position = remote.position
	knockback = Vector2.ZERO
	max_hp = remote.stats.max_hp() / power
	hp = clampf(remote.hp / power - _hits - _drops, 1.0, max_hp)
	blow_cap = remote.stats.max_hp() * Balance.DUEL_BLOW_CAP


func step(delta: float) -> void:
	_stun_rest = maxf(_stun_rest - delta, 0.0)
	_tick(delta)
	follow()


## 그동안 준 것들 [때린 피해, 스며든 피해, 기절, 빠르기]. 알릴 것이 없으면 비어 있다.
func take_news() -> Array:
	var now := snappedf(maxf(pace(), Balance.DUEL_PACE_MIN), 0.05)
	if _hits <= 0.0 and _drops <= 0.0 and _shock <= 0.0 and now == _told_pace:
		return []
	var news := [_hits, _drops, _shock, now]
	_hits = 0.0
	_drops = 0.0
	_shock = 0.0
	_told_pace = now
	return news


func hit(amount: float, _push: Vector2) -> bool:
	flash()
	_wince()
	_hits += maxf(amount, 0.0)
	return _weaken(amount)


func _wince() -> void:
	(remote as RemotePlayer).wince()


func lose(amount: float) -> bool:
	_drops += maxf(amount, 0.0)
	return _weaken(amount)


## 쓰러졌는지는 그 사람이 스스로 알린다.
func _weaken(amount: float) -> bool:
	hp = maxf(hp - amount, 1.0)
	return false


func stun(time: float) -> void:
	if _stun_rest > 0.0 or time <= 0.0:
		return
	time = minf(time, Balance.DUEL_STUN_MAX)
	_shock = time
	_stun_rest = time + Balance.DUEL_STUN_REST
	super(time)


func dodges() -> bool:
	var person := remote as RemotePlayer
	return person.is_hidden() or person.has_flag("leaping")


func height() -> float:
	return remote.hero.height()


func figure() -> Array[Sprite2D]:
	var list: Array[Sprite2D] = []
	list.assign(remote.hero.parts())
	return list
