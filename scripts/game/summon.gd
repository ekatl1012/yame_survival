class_name Summon
extends Fighter
## 소환된 아군. 플레이어 스탯의 1/3을 가지고 플레이어의 입력대로 함께 움직인다.

const FADE_TIME := 0.8
const APART := {"sword": Vector2(-36, 0), "spear": Vector2(36, 0), "hammer": Vector2(0, -12)} ## 사도의 모습일 때 벌려 그리는 거리

var kind: String
var title: String

var plate := 0.0 ## 부숴지지 않는 방패로 받은 방패
var shield := 0.0 ## 성검의 빛으로 받은 보호막
var cover := 0.0 ## 베르나의 스킬로 받은 보호막
var cover_left := 0.0
var aid_left := 0.0 ## 성검의 빛으로 강해진 시간(초)

var _master: Player


func _init(master: Player, summon: String) -> void:
	super()
	_master = master
	kind = summon
	var data: Dictionary = Techs.SUMMONS[kind]
	title = SaveData.ally_name(data.name)
	for stat in PlayerStats.ORDER:
		stats.values[stat] = master.stats.base(stat) * (Techs.SUMMON_STAT_RATIO + master.inventory.effect("summon"))
	hp = stats.max_hp()
	facing = master.facing
	position = master.position + data.offset
	hero.set_look(SaveData.look.merged({"costume": ""}, true)) # 스킨은 플레이어만 입는다.
	hero.set_weapon(data.sheet)
	hero.set_gray()
	died.connect(_fade)


## 백야상주를 따르는 사도(Vigil)의 모습이 된다. 몸집이 커서 주인을 가리지 않게 뒤에 벌려 그린다. 실제로 서 있는 자리는 그대로이다.
func follow(id: String) -> void:
	if id == hero.lent():
		return
	hero.follow(id)
	z_index = -1 if id else 0
	for child: Node2D in get_children():
		child.position = apart()


func apart() -> Vector2:
	return APART.get(kind, Vector2.ZERO) if hero.lent() else Vector2.ZERO


## 이름을 적을 자리
func name_spot() -> Vector2:
	return position.round() + apart() + Vector2(0, -68 if hero.lent() else -31)


## 진형과 박자가 흩어지지 않도록 플레이어와 같은 속도로 움직이고 같은 쿨타임으로 공격한다.
func _process(delta: float) -> void:
	if not dead and not _master.dead:
		if _master.dash_velocity != Vector2.ZERO: # 돌진과 도약도 함께 움직인다.
			rush_to(position + _master.dash_velocity * delta)
		act(delta, _master.move_speed(), _master.strike_interval())
	aid_left = maxf(aid_left - delta, 0.0)
	if aid_left <= 0.0:
		shield = 0.0
	cover_left = maxf(cover_left - delta, 0.0)
	if cover_left <= 0.0:
		cover = 0.0


## 모두를 지키고자 하기에: 플레이어가 대신 맞는다.
func take_damage(amount: float, attacker: Enemy = null) -> bool:
	if dead or _invincible > 0.0:
		return false
	_master.terra.on_attacked(attacker)
	_master.anastasia.on_ally_struck(attacker)
	var protect := _master.passive("protect")
	if protect > 0.0:
		_invincible = Balance.HIT_INVINCIBLE_TIME
		_master.take_damage(amount * (1.0 - protect), attacker)
		return true
	_master.sienaid.on_attacked(attacker)
	if self == _master.terra.blessed: # 가호: 플레이어가 나누어 맞는다.
		var share := amount * _master.passive("blessing")
		amount -= share
		if share > 0.0:
			_master.take_damage(share, attacker)
	var taken := amount * _master.werna.share() # 기억할 마음
	if taken > 0.0:
		amount -= taken
		_master.lose_hp(taken)
	return super(_absorb(amount * (1.0 - _master.werna.ally_guard()) * (1.0 - _master.sila.ally_guard()) * (1.0 - _master.inventory.effect("tj_ally_guard")), attacker), attacker)


## 보호막을 얻는다. 이미 있으면 큰 쪽을 남긴다.
func raise_cover(amount: float, time: float) -> void:
	cover = maxf(cover, amount)
	cover_left = maxf(cover_left, time)


## 보호막과 방패로 막고 남은 피해
func _absorb(amount: float, attacker: Enemy) -> float:
	var blocked := minf(shield, amount)
	shield -= blocked
	amount -= blocked
	blocked = minf(cover, amount)
	cover -= blocked
	amount -= blocked
	if plate <= 0.0:
		return amount
	blocked = minf(plate, amount)
	plate -= blocked
	if plate <= 0.0 and attacker:
		_master.terra.plate_broken.emit(attacker)
	return amount - blocked


func _lose(amount: float) -> void:
	super(amount)
	_master.office.add_revenge()


func _fade() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, FADE_TIME)
	tween.tween_callback(queue_free)
