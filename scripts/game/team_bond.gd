class_name TeamBond
extends RefCounted
## 다인전에서 같은 팀 사람끼리 나누는 것: 받는 피해 감소, 가하는 피해 증가, 위험할 때 대신 맞기.
## 회복과 보호막은 Player의 heal()과 raise_shield()로 건너간다.

signal noted(text: String)

const NOTE_REST := 2.0 ## 대신 맞았다는 글을 다시 띄울 때까지(초)

var wool_left := 0.0 ## 다른 사람의 따스한 양털
var aid_left := 0.0 ## 다른 사람의 성검의 빛ㅡ아군
var bless_left := 0.0 ## 다른 사람의 여신의 축복
var domain_left := 0.0 ## 다른 사람의 감춰진 달의 이면
var escort_left := 0.0 ## 다른 사람의 초속호위
var escort_by := 0 ## 그 사람의 번호

var _p: Player
var _note_wait := 0.0


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	wool_left = maxf(wool_left - delta, 0.0)
	aid_left = maxf(aid_left - delta, 0.0)
	bless_left = maxf(bless_left - delta, 0.0)
	domain_left = maxf(domain_left - delta, 0.0)
	escort_left = maxf(escort_left - delta, 0.0)
	_note_wait = maxf(_note_wait - delta, 0.0)


func start_wave() -> void:
	wool_left = 0.0
	aid_left = 0.0
	bless_left = 0.0
	domain_left = 0.0
	escort_left = 0.0


# --- 받기. RemoteBond가 그 사람에게 넘긴다 ---

func take_wool(time: float) -> void:
	wool_left = maxf(wool_left, time)


func take_aid(time: float) -> void:
	aid_left = maxf(aid_left, time)


func take_bless(time: float) -> void:
	bless_left = maxf(bless_left, time)


## 스스로 그리고 다같이 피어내는 신념
func take_together(time: float) -> void:
	_p.shinwoo.rise(time)


## 자공의 지휘
func take_command(order: Dictionary) -> void:
	_p.jagong.obey(order)


## 자로의 초속호위가 다음 공격 하나를 막아 준다. 0이면 거두었다는 뜻이다.
func take_escort(time: float, by: float) -> void:
	if time > 0.0:
		escort_left = minf(time, Balance.JR_GUARD_TIME)
		escort_by = int(by)
	elif int(by) == escort_by:
		escort_left = 0.0


## 내 초속호위가 팀원이 맞을 공격을 막았다.
func take_parry(_by: float) -> void:
	if _p.jaro.guard_left > 0.0:
		_p.jaro.parry()


## 0이면 끝났다는 뜻이다.
func take_domain(time: float) -> void:
	domain_left = time


## 같은 팀 사람의 피해를 대신 맞는다. 그 사람이 이미 줄인 피해라서 다시 줄이지 않고, 보호막과 방패로만 막는다. 다른 사람에게 다시 넘기지도 않는다.
func take_over(amount: float) -> void:
	_tell("대신 맞기")
	var blocked := minf(_p.shield, amount)
	_p.shield -= blocked
	blocked += _p.office.block(amount - blocked)
	blocked += _p.terra.block(amount - blocked, null)
	if amount > blocked:
		_p.take_sure_damage(amount - blocked)


## 기억할 마음으로 대신 맞는다. 쓰러지거나 흐트러지지 않는다.
func take_share(amount: float) -> void:
	_tell("기억할 마음")
	_p.lose_hp(amount)


# --- 넘기기 ---

## 초속호위가 나를 지키고 있으면 그 공격을 막게 하고 true
func is_escorted() -> bool:
	if escort_left <= 0.0:
		return false
	escort_left = 0.0
	for friend in _p.friends:
		if friend is RemotePlayer and friend.id == escort_by and not friend.dead:
			friend.bond.take_parry(float(Party.now.me()))
			_tell("초속호위")
			return true
	return false


## 흐트러졌거나 체력이 30% 이하인지. 이때만 같은 팀 사람이 대신 맞는다.
func is_in_danger() -> bool:
	return _p.is_staggered() or _p.hp <= _p.stats.max_hp() * Balance.BOND_LINE


## 위험하면 같은 팀 사람에게 피해를 넘기고, 내가 받을 피해를 돌려준다.
func hand_over(amount: float) -> float:
	if amount <= 0.0 or _p.friends.is_empty() or not is_in_danger():
		return amount
	var protector := _best("protect") # 모두를 지키고자 하기에: 전부
	if protector:
		protector.bond.take_over(amount * (1.0 - protector.passive("protect")))
		return 0.0
	var guardian := _best("blessing") # 부숴지지 않는 방패의 가호: 절반
	if guardian:
		var half := amount * guardian.passive("blessing")
		guardian.bond.take_over(half)
		amount -= half
	var healer := _best("memory_heart")
	if healer:
		var part := amount * healer.werna.share()
		healer.bond.take_share(part)
		amount -= part
	return amount


## 그 별을 연 사람 가운데 체력 비율이 가장 높은 사람. 없으면 null
func _best(effect: String) -> Player:
	var best: Player = null
	for friend in _p.friends:
		if not friend.dead and friend.passive(effect) > 0.0 and (best == null or friend.hp / friend.stats.max_hp() > best.hp / best.stats.max_hp()):
			best = friend
	return best


func _tell(text: String) -> void:
	if _note_wait <= 0.0:
		_note_wait = NOTE_REST
		noted.emit(text)


# --- 붙는 값 ---

## 내 양털이 이미 있으면 겹치지 않는다.
func guard() -> float:
	return Balance.WOOL_GUARD if wool_left > 0.0 and _p.werna.wool_left <= 0.0 else 0.0


## 이름이 같은 효과는 겹치지 않는다.
func power() -> float:
	return (Balance.AID_POWER if aid_left > 0.0 else 0.0) + (Balance.DOMAIN_ALLY_POWER if domain_left > 0.0 else 0.0) \
			+ (Balance.SIE_BLESS_POWER if bless_left > 0.0 and _p.sienaid.bless_left <= 0.0 else 0.0)


## 지금의 피해 증가가 바뀔 때까지 남은 시간. 여럿이면 가장 먼저 끝나는 것
func power_left() -> float:
	var left := INF
	for time: float in [aid_left, domain_left, 0.0 if _p.sienaid.bless_left > 0.0 else bless_left]:
		if time > 0.0:
			left = minf(left, time)
	return left if left < INF else 0.0
