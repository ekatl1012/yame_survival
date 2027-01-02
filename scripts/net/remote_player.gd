class_name RemotePlayer
extends Player
## 다인전에서 다른 사람이 움직이는 캐릭터. 보내 온 모습을 그대로 보여주고, 맞은 것은 그 사람에게 넘겨 스스로 계산하게 한다.

const FLAGS: Array[String] = ["moving", "hidden", "staggered", "small", "revealed", "slaying", "unveiled", "stunned", "leaping", "walking", "sword1", "sword2", "sword4", "worn", "aiming", "dear0", "dear1", "dear2"]
const FOLLOW := 14.0 ## 보내 온 자리로 따라붙는 빠르기
const JUMP := 160.0 ## 이보다 멀어지면 바로 옮긴다.

var id := 0
var view := 200.0 ## 그 사람의 시야
var pace := -1.0 ## 그 사람의 지금 이동속도
var flame := 0.0 ## 불줄기가 닿는 거리
var gear := [{}, []] ## 그 사람의 장비와 숨긴 칸
var pressed := {} ## 의식의 세계에서 방금 누른 방향키

var _coop: Coop
var _goal := Glide.new()
var _flags := 0
var _alpha := 1.0
var _placed := Vector2.ZERO ## 이쪽에서 마지막으로 놓은 자리. 여기서 벗어났으면 보스가 민 것이다.
var _pushes: Array[Array] = [] ## 그 사람이 아직 옮기지 못한, 보스가 민 거리 [순서, 거리]
var _hit_at := -1 ## 마지막으로 맞은 프레임
var _is_beside := false
var has_hero_sword := false ## “용사”의 검을 들고 있는지
var _techs_sheet := {"stars": [], "chosen": [], "strike": Techs.BASIC, "switches": 1}


func _init(new_id: int, coop: Coop) -> void:
	super()
	id = new_id
	_coop = coop
	stats = RemoteStats.new()
	rei = RemoteRei.new(self)
	mable = RemoteMable.new(self)
	sila = RemoteSila.new(self)
	siren = RemoteSiren.new(self)
	werna = RemoteWerna.new(self)
	bond = RemoteBond.new(self)
	riche = RemoteRiche.new(self)
	timje = RemoteTimje.new(self)
	anastasia = RemoteAnastasia.new(self)
	jagong = RemoteJagong.new(self)
	jaro_prey = RemoteJaroPrey.new(self)
	yoru_trace = RemoteYoruTrace.new(self)


func _ready() -> void:
	hero.set_look(Party.now.members[id].look)
	hero.ready_motion()


## 하는 중에 들어온 사람. 첫 소식이 올 때까지 그 자리에 세워 둔다.
func stand(at: Vector2) -> void:
	position = at
	_goal = Glide.new(at)


func has_flag(flag: String) -> bool:
	return _flags & 1 << FLAGS.find(flag) != 0


## 그 사람이 보내 온 것 [자리, 방향, 상태, 체력, 최대 체력, 투명도, 시야, 옮긴 밀림의 순서]
func take_state(state: Array, sent: int, late: float) -> void:
	_flags = state[2]
	_goal.hear(state[0], sent, late, JUMP, has_flag("moving"))
	_pushes = _pushes.filter(func(push): return push[0] > state[7])
	for push in _pushes:
		_goal.goal += push[1]
	facing = state[1]
	hp = state[3]
	(stats as RemoteStats).most = state[4]
	_alpha = state[5]
	view = state[6]
	if position.distance_to(_goal.goal) > JUMP:
		position = _goal.goal
		_placed = position
	hero.set_small(has_flag("small"))
	jinyeong.small_left = 1.0 if has_flag("small") else 0.0
	if is_revealed != has_flag("revealed"):
		is_revealed = has_flag("revealed")
	hero.set_slaying(has_flag("slaying"))
	hero.set_unveiled(has_flag("unveiled"))
	hero.set_sword(int(has_flag("sword1")) + 2 * int(has_flag("sword2")) + 4 * int(has_flag("sword4")))
	hero.set_worn(has_flag("worn"))
	hero.set_cracked(has_flag("staggered"))


static func state_of(player: Player) -> Array:
	var now := {
		"moving": player.is_moving, "hidden": player.is_hidden(), "staggered": player.is_staggered(), "small": player.jinyeong.is_small(),
		"revealed": player.is_revealed, "slaying": player.hero.is_slaying(), "unveiled": player.hero.is_unveiled(), "stunned": player.stunned > 0.0, "leaping": player.is_leaping(), "walking": player.is_walking() and not is_busy,
		"sword1": player.hero.sword() & 1 != 0, "sword2": player.hero.sword() & 2 != 0, "sword4": player.hero.sword() & 4 != 0, "worn": player.hero.is_worn(), "aiming": player.anastasia.heat >= 0.0, "dear0": player.sisya.met[0], "dear1": player.sisya.met[1], "dear2": player.sisya.met[2],
	}
	var flags := 0
	for i in FLAGS.size():
		if now[FLAGS[i]]:
			flags |= 1 << i
	return [player.position, player.facing, flags, player.hp, player.stats.max_hp(), player.hero.modulate.a, player.sight(), 0]


## 그 사람의 별과 스킬, 스탯. 바뀐 것만 온다.
func take_sheet(sheet: Dictionary) -> void:
	if sheet.has("stars") or sheet.has("chosen") or sheet.has("strike") or sheet.has("switches"):
		for key in ["stars", "chosen", "strike", "switches"]:
			_techs_sheet[key] = sheet.get(key, _techs_sheet[key])
		techs._chosen.clear()
		RunSave._restore_techs(techs, _techs_sheet)
	var most := stats as RemoteStats
	most.totals = sheet.get("totals", most.totals)
	most.most_mp = sheet.get("most_mp", most.most_mp)
	most.speed = sheet.get("speed", most.speed)
	pace = sheet.get("pace", pace)
	flame = sheet.get("flame", flame)
	has_hero_sword = sheet.get("hero_sword", has_hero_sword)
	last_key = sheet.get("last_key", last_key)
	is_flaming = sheet.get("is_flaming", is_flaming)


func _process(delta: float) -> void:
	if dead:
		return
	position = position.lerp(_goal.ahead(FOLLOW), 1.0 - exp(-delta * FOLLOW))
	_placed = position
	_invincible = maxf(_invincible - delta, 0.0)
	hero.set_tint(HURT_COLOR if _invincible > 0.0 else STUN_COLOR if has_flag("stunned") else Color.WHITE)
	hero.modulate.a = _alpha
	hero.set_faint(_alpha if _alpha <= Balance.SIS_GONE_ALPHA else 1.0)
	hero.set_veiled(has_flag("hidden"))
	hero.animate(facing, has_flag("moving"), delta)


## 경쟁전: 내 공격에 맞은 것을 붉게 보여 준다.
func wince() -> void:
	_invincible = maxf(_invincible, 0.12)


func fall() -> void:
	if dead:
		return
	hp = 0.0
	dead = true
	hero.set_tint(Color(0.6, 0.55, 0.6))
	hero.rotation = PI / 2
	hero.stop_motion()


func rise() -> void:
	dead = false
	hp = stats.max_hp() * Balance.REVIVE_HP
	hero.rotation = 0.0


# --- 보스가 민 자리 ---

## 이쪽에서 놓은 뒤에 보스나 몹이 옮긴 거리. 부르면 비운다.
func take_push() -> Vector2:
	var push := position - _placed
	_placed = position
	_goal.goal += push
	return push


## 그 사람이 옮겼다고 알릴 때까지, 보내 온 자리에 더해 둔다.
func wait_push(seq: int, push: Vector2) -> void:
	_pushes.append([seq, push])


# --- 그 사람에게 넘기는 것들 ---

func _pass(method: String, args: Array = [], marks := {}) -> void:
	if _is_beside or method in Condition.AFTER and is_just_hit():
		marks.after = true
	if _is_beside:
		_is_beside = false
		marks.beside = true
	_coop.pass_to(self, method, args, marks)


## 방금 맞았는지. 지금 거는 것은 그 공격에 딸려 온 것이다. 몹은 game보다 나중에 움직이므로, 모아 보낼 때는 앞 프레임까지 본다.
func is_just_hit(frames := 0) -> bool:
	return _hit_at >= 0 and Engine.get_process_frames() - _hit_at <= frames


## 그 사람과 같은 팀이 약하게 만든 만큼은 그 사람이 스스로 셈한다. 다른 팀이 건 것만 곱해 보낸다.
func _weakened(amount: float, attacker: Enemy) -> float:
	return amount * attacker.outer_force(id) if attacker else amount


func _pass_blow(method: String, amount: float, attacker: Enemy) -> void:
	_hit_at = Engine.get_process_frames()
	_pass(method, [_weakened(amount, attacker), attacker], {"blow": Condition.trait_of(attacker)} if attacker else {})


func take_damage(amount: float, attacker: Enemy = null) -> bool:
	if dead or _invincible > 0.0:
		return false
	if not (attacker and attacker.relentless) and (has_flag("leaping") or is_hidden()):
		return false
	_invincible = Balance.HIT_INVINCIBLE_TIME
	_pass_blow("take_damage", amount, attacker)
	hp = maxf(hp - amount, 1.0) # 곧 그 사람의 계산으로 바뀐다.
	return true


func seep(amount: float, attacker: Enemy = null) -> bool:
	if dead or is_hidden():
		return false
	_pass_blow("seep", amount, attacker)
	return true


func take_sure_damage(amount: float) -> void:
	if not dead:
		_pass("take_sure_damage", [amount])


## 바로 뒤에 부를 출혈이나 심판이 이 공격에 딸린 것임을 적어 둔다. 한도는 그 사람 쪽에서 셈한다.
func beside_blow(amount: float) -> float:
	_is_beside = true
	return amount


func blink(way: Vector2) -> void:
	_pass("blink", [way])


func dash(way: Vector2, time: float, is_flight := false) -> void:
	_pass("dash", [way, time, is_flight])


func add_nerve(amount: float) -> void:
	_pass("add_nerve", [amount])


func add_bleed(amount: float, time: float) -> void:
	_pass("add_bleed", [amount, time])


func add_radiance() -> void:
	_pass("add_radiance")


func add_crescendo(amount: int) -> void:
	_pass("add_crescendo", [amount])


func lose_mp(amount: float) -> void:
	_pass("lose_mp", [amount])


func stagger() -> void:
	_pass("stagger")


func stain(tone: String) -> void:
	_pass("stain", [tone])


func ink() -> void:
	_pass("ink")


func drench(time: float) -> void:
	_pass("drench", [time])


func trap(time: float) -> void:
	_pass("trap", [time])


func cage(time: float) -> void:
	_pass("cage", [time])


func charm(who: Node2D, time: float) -> void:
	_pass("charm", [who, time])


## 내가 준 회복은 내 몫으로 적는다. 넘치는 만큼은 빼고 센다.
func heal(amount: float) -> void:
	if not dead:
		_coop.credit_heal(minf(amount * Ember.heal(), maxf(stats.max_hp() - hp, 0.0)))
		pass_heal(amount)


## 보스의 자리처럼 내가 준 것이 아닌 회복
func pass_heal(amount: float) -> void:
	if not dead:
		_pass("heal", [amount])


func raise_shield(amount: float, time: float) -> void:
	if not dead:
		_pass("raise_shield", [amount, time])


func heal_all(_ratio: float) -> void:
	pass


func calm() -> void:
	pass


# --- 상태 ---

func is_hidden() -> bool:
	return has_flag("hidden")


func is_staggered() -> bool:
	return has_flag("staggered")


func sight() -> float:
	return view


func move_speed() -> float:
	return pace if pace >= 0.0 else stats.move_speed()


func flame_length() -> float:
	return flame


func is_walking() -> bool:
	return has_flag("walking")


func has_pressed(key: String) -> bool:
	return pressed.has(key)
