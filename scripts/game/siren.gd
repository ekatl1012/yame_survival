class_name Siren
extends RefCounted
## 용살기담의 세이렌::유키노 테크로 쌓이는 상태들: 마검식의 순서, 신성 <절망>, 회귀, 소녀의 비밀. 보스 세이렌::유키노가 나에게 남긴 것도 여기 둔다.
## 적을 때리는 일은 SirenSkills가 한다.

signal noted(text: String)
signal unveiled ## 소녀의 첫 번째 비밀이 흐트러짐을 되돌렸다.

const ID := "siren_yukino"
const FORMS: Array[String] = ["srn_flow", "srn_cut", "srn_tide"] ## 흘려내기, 전방베기, 파도
const WATER := Color("6fc4ee")
const DESPAIR := Color("e07cd0")
const DESPAIR_ICON := preload("res://assets/ui/ill_despair.png")
const SWAN_ICON := preload("res://assets/ui/ill_swan.png")
const SONG_ICON := preload("res://assets/ui/ill_song.png")
const PTSD_ICON := preload("res://assets/ui/ill_ptsd.png")

var step_at := 0 ## 다음에 나갈 마검식의 순서
var flow_left := 0.0 ## 흘려내기로 공격을 피하는 동안
var holy := 0 ## 신성 - 절망
var free_left := 0.0 ## 소녀의 첫 번째 비밀로 MP를 쓰지 않는 시간
var has_secret := true ## 이번 웨이브에 아직 흐트러짐을 되돌릴 수 있다.
var is_fighting := false ## 필드에 적이 있는지. SirenSkills가 매 프레임 채운다.
var despair := 0 ## 보스가 내게 건 <절망>이 풀릴 때까지 남은 시간(초, 올림). 0이면 없다.
var despair_left := 0.0
var weak_left := 0.0 ## 보스의 흑조로 피해가 줄어든 시간
var lull_left := 0.0 ## 보스의 노래로 느려진 시간
var sink_left := 0.0 ## 보스의 해협으로 느려진 시간
var spear_left := 0.0 ## 보스의 청정투척창으로 느려진 시간

var _p: Player
var _form_left := 0.0
var _gained := 0 ## 이번 1초 동안 얻은 [신성 - 절망]
var _gain_left := 0.0
var _sip_left := 0.0 ## 이번 공격으로 영겁의 회귀자가 더 회복할 수 있는 양


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	flow_left = maxf(flow_left - delta, 0.0)
	free_left = maxf(free_left - delta, 0.0)
	weak_left = maxf(weak_left - delta, 0.0)
	lull_left = maxf(lull_left - delta, 0.0)
	sink_left = maxf(sink_left - delta, 0.0)
	spear_left = maxf(spear_left - delta, 0.0)
	despair_left = maxf(despair_left - delta, 0.0)
	despair = ceili(despair_left)
	_form_left -= delta
	if _form_left <= 0.0:
		step_at = 0
	_gain_left -= delta
	if _gain_left <= 0.0:
		_gained = 0
	if _p.passive("undefined") > 0.0:
		_heal_wounds()
	if is_draining():
		_p.lose_hp(minf(_p.stats.max_hp() * Balance.SRN_RETURN_DRAIN * delta, _p.hp - _p.stats.max_hp() * Balance.SRN_RETURN_LINE))


func start_wave() -> void:
	step_at = 0
	holy = Balance.SRN_HOLY_START
	has_secret = true
	_heal_wounds()


func finish_wave() -> void:
	flow_left = 0.0
	free_left = 0.0
	is_fighting = false
	_heal_wounds()


# --- 마검식 ---

## 이번에 나갈 SPACE 공격. 파도를 열지 않았으면 두 동작만 오간다.
func form(strike: String) -> String:
	return FORMS[step_at] if strike == FORMS[0] else strike


func next_form() -> void:
	step_at = (step_at + 1) % (3 if _p.techs.has("srn_wave") else 2)
	_form_left = Balance.SRN_FORM_TIME


## 흘려내는 동안의 공격을 피했는지
func flows() -> bool:
	return flow_left > 0.0


## 아쿠아 소드가 마검식에 곱하는 값
func sword_power(strike: String) -> float:
	return 1.0 + _p.inventory.effect("srn_sword_power") if strike in FORMS else 1.0


# --- 신성 <절망> ---

func is_holy() -> bool:
	return _p.passive("srn_holy") > 0.0


## 내 공격이 맞았다. 서로에게 [절망]이 새겨진다.
func on_hit(enemy: Enemy) -> void:
	if enemy.is_thing:
		return
	if _p.passive("srn_ptsd") > 0.0:
		enemy.ills.ptsd = Balance.SRN_PTSD_TIME
	if not is_holy():
		return
	engrave(enemy, 1 + (1 if randf() < _p.inventory.effect("srn_engrave") else 0))
	if _gain_left <= 0.0:
		_gain_left = 1.0
	if _gained < Balance.SRN_HOLY_RATE:
		_gained += 1
		holy = mini(holy + 1, Balance.SRN_HOLY_MAX)


static func engrave(enemy: Enemy, count: int) -> void:
	if not enemy.is_thing:
		enemy.ills.despair = mini(enemy.ills.despair + count, Balance.SRN_DESPAIR_MAX)


## 주는 피해가 늘어나는 비율
func power() -> float:
	return holy * Balance.SRN_HOLY_POWER if is_holy() else 0.0


## 맞은 피해에 마지막으로 곱하고 덜어 낸 값. 한 방의 한도를 넣은 뒤에 부른다.
func suffer(amount: float) -> float:
	amount *= 1.0 + power()
	var line := _p.stats.max_hp() * Balance.SRN_SECRET_LINE
	if amount > line and _p.passive("srn_secret") > 0.0:
		amount = line + (amount - line) * (1.0 - Balance.SRN_SECRET_CUT)
	return amount


# --- 회귀 ---

## 회귀자: 지금 체력이 새어 나가는지
func is_draining() -> bool:
	return is_fighting and not _p.dead and _p.passive("srn_return") > 0.0 and _p.hp > _p.stats.max_hp() * Balance.SRN_RETURN_LINE


func ready_sip() -> void:
	_sip_left = _p.stats.max_hp() * Balance.SRN_ETERNAL_CAP


## 영겁의 회귀자: 준 피해의 일부를 회복한다.
func sip(dealt: float) -> void:
	var amount := minf(dealt * _p.passive("srn_eternal"), _sip_left)
	if amount > 0.0:
		_sip_left -= amount
		_p.heal(amount)


# --- 청정투척창 ---

## 지금 부를 수 있는 창의 수
func spear_count() -> int:
	return Balance.SRN_SPEAR_COUNT if is_free() or _p.damyeon.blind_left > 0.0 or _p.mp >= _p.stats.max_mp() * Balance.SRN_SPEAR_COST_MORE else 1


func spear_mp() -> float:
	return _p.stats.max_mp() * (Balance.SRN_SPEAR_COST_MORE if spear_count() > 1 else Balance.SRN_SPEAR_COST)


# --- 소녀의 첫 번째 비밀 ---

func is_free() -> bool:
	return free_left > 0.0


## 웨이브의 첫 흐트러짐을 되돌렸는지
func undoes_stagger() -> bool:
	if not has_secret or _p.techs.passive("srn_secret") <= 0.0:
		return false
	has_secret = false
	free_left = Balance.SRN_SECRET_FREE + _p.inventory.effect("srn_free")
	_p.stagger_left = 0.0
	_p.heal(_p.stats.max_hp())
	noted.emit("소녀의 첫 번째 비밀")
	unveiled.emit()
	return true


# --- 보스가 남긴 것 ---

func _resists() -> bool:
	return _p.passive("undefined") > 0.0 or _p.werna.wards()


## <절망>: 다시 걸리면 처음부터 다시 센다.
func add_despair(time: float) -> void:
	if not _resists():
		despair_left = maxf(despair_left, time * _p.werna.harm_time())
		despair = ceili(despair_left)


## 최대 체력의 ratio만큼을 보호막과 피해 감소로 막을 수 없게 잃는다. only_despair면 <절망>이 있을 때만.
func grieve(ratio: float, only_despair: bool) -> void:
	if not only_despair or despair > 0:
		_p.take_sure_damage(_p.stats.max_hp() * ratio)


## 흑조: 내가 주는 피해가 줄어든다.
func weaken(time: float) -> void:
	if not _resists():
		weak_left = maxf(weak_left, time * _p.werna.harm_time())


## 잠의 노래: 느려진다.
func lull(time: float) -> void:
	if not _resists():
		lull_left = maxf(lull_left, time * _p.werna.harm_time())


## 절망의 해협: 물에 잠겨 느려진다.
func sink_down(time: float) -> void:
	if not _resists():
		sink_left = maxf(sink_left, time * _p.werna.harm_time())


## 청정투척창(3페이즈): 창에 꿰여 느려진다.
func pin(time: float) -> void:
	if not _resists():
		spear_left = maxf(spear_left, time * _p.werna.harm_time())


func _heal_wounds() -> void:
	despair = 0
	despair_left = 0.0
	spear_left = 0.0
	weak_left = 0.0
	lull_left = 0.0
	sink_left = 0.0


## 주는 피해에 곱하는 값
func hindered() -> float:
	return 1.0 - Balance.SRN_HINDER_POWER if weak_left > 0.0 else 1.0


## 이동속도에 곱하는 값
func drag() -> float:
	return (1.0 - Balance.SRN_HINDER_LULL if lull_left > 0.0 else 1.0) * (1.0 - Balance.SRN_HINDER_SINK if sink_left > 0.0 else 1.0) * (1.0 - Balance.SRN_HINDER_SPEAR if spear_left > 0.0 else 1.0)
