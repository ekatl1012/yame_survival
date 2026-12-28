class_name RemoteAlly
extends Summon
## 다인전에서 다른 사람이 부른 아군. 보내 온 모습을 그대로 보여주고, 맞은 것은 주인에게 넘긴다.

var id := 0

var _link: AllyLink
var _goal := Glide.new()
var _placed := Vector2.ZERO
var _is_moving := false
var _shown_stun := 0.0 ## 주인이 알고 있는 기절 시간


func _init(master: RemotePlayer, summon: String, new_id: int, look: Dictionary, link: AllyLink) -> void:
	super(master, summon)
	stats = RemoteStats.new()
	id = new_id
	_link = link
	hero.set_look(look.merged({"costume": ""}, true))
	hero.set_weapon(Techs.SUMMONS[kind].sheet)
	hero.set_gray()


static func row_of(ally: Summon, ally_id: int, is_walking: bool) -> Array:
	var bits := int(is_walking) | int(ally.stunned > 0.0) << 1 | int(ally._invincible > 0.0) << 2
	return [ally_id, ally.kind, ally.position, ally.facing, bits, ally.hp, ally.stats.max_hp()]


func owner_id() -> int:
	return (_master as RemotePlayer).id


func take_row(row: Array, is_new: bool, sent: int, late: float) -> void:
	_goal.hear(row[2], sent, late, RemotePlayer.JUMP, row[4] & 1 != 0)
	facing = row[3]
	_is_moving = row[4] & 1 != 0
	hero.set_tint(HURT_COLOR if row[4] & 4 else STUN_COLOR if row[4] & 2 else Color.WHITE)
	hp = row[5]
	(stats as RemoteStats).most = row[6]
	if is_new or position.distance_to(_goal.goal) > RemotePlayer.JUMP:
		position = _goal.goal
		_placed = position


func _process(delta: float) -> void:
	_invincible = maxf(_invincible - delta, 0.0)
	if dead:
		return
	var push := position - _placed
	if push.length() > 0.01: # 보스가 밀었다.
		_goal.goal += push
		_pass("shove", [push])
	if stunned > _shown_stun:
		_pass("stun", [stunned])
	stunned = maxf(stunned - delta, 0.0)
	_shown_stun = stunned
	position = position.lerp(_goal.ahead(RemotePlayer.FOLLOW), 1.0 - exp(-delta * RemotePlayer.FOLLOW))
	_placed = position
	hero.animate(facing, _is_moving, delta)


## 소환이 끝났다.
func leave() -> void:
	if not dead:
		dead = true
		_fade()


func _pass(method: String, args: Array) -> void:
	_link.pass_to(self, method, args)


func _pass_blow(method: String, amount: float, attacker: Enemy) -> bool:
	if dead or method == "take_damage" and _invincible > 0.0:
		return false
	if method == "take_damage":
		_invincible = Balance.HIT_INVINCIBLE_TIME
	_pass(method, [(_master as RemotePlayer)._weakened(amount, attacker), attacker])
	return true


func take_damage(amount: float, attacker: Enemy = null) -> bool:
	return _pass_blow("take_damage", amount, attacker)


func seep(amount: float, attacker: Enemy = null) -> bool:
	return _pass_blow("seep", amount, attacker)


func take_sure_damage(amount: float) -> void:
	if not dead:
		_pass("take_sure_damage", [amount])


func add_nerve(amount: float) -> void:
	_pass("add_nerve", [amount])


func heal(amount: float) -> void:
	_pass("heal", [amount])


func calm() -> void:
	stunned = 0.0
