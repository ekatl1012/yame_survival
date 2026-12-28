class_name Callisto
extends RefCounted
## 도시 유람기 2의 칼리스토 테크로 쌓이는 상태들: 조망, 생체 재료, 세워 둔 미술품.
## 스킬과 연출, 자동 인형은 CallistoSkills가 맡는다.

signal noted(text: String)
signal called(kinds: Array) ## 자동 인형을 부른다. 거미집 몹의 종류들(blade, legs, arms)

const ID := "callisto"
const LIGHT := Color("d8303c")

var view := 0 ## 조망
var flesh := 0 ## 생체 재료
var has_art := false ## 설치 미술 제 1호가 서 있는지
var art_at := Vector2.ZERO

var _fade := Balance.CAL_VIEW_EVERY ## 조망이 저절로 줄어들 때까지(초)
var _hurt_wait := 0.0
var _art_wait := 0.0
var _has_staggered := false
var _is_fresh := false ## 이번 공격이 아직 아무도 맞히지 않았다.
var _p: Player


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	_hurt_wait = maxf(_hurt_wait - delta, 0.0)
	if view > 0:
		_fade -= delta
		if _fade <= 0.0:
			_fade += Balance.CAL_VIEW_EVERY
			_lose_view(1)
	if has_art:
		_art_wait -= delta
		if _art_wait <= 0.0:
			_art_wait += Balance.CAL_ART_EVERY
			called.emit(["blade"])


func on_open(star: Dictionary) -> void:
	if star.get("passive", {}).has("cal_view"):
		_open_view()


func start_wave() -> void:
	_has_staggered = false
	has_art = false
	_open_view()


func finish_wave() -> void:
	has_art = false


# --- 조망 ---

func _open_view() -> void:
	var most := _p.techs.passive("cal_view")
	view = roundi(most + _p.inventory.effect("cal_hat")) if most > 0.0 else 0
	_fade = Balance.CAL_VIEW_EVERY


func _lose_view(amount: int) -> void:
	if view <= 0:
		return
	view = maxi(view - amount, 0)
	if view == 0 and _p.techs.has("cal_closing"):
		_p.reset_cooldown("cal_closing")
		noted.emit("폐장 시간")


func has_view() -> bool:
	return view > 0 and _p.passive("cal_view") > 0.0


## 적에게 맞았다.
func on_attacked(attacker: Enemy) -> void:
	if attacker and _hurt_wait <= 0.0:
		_hurt_wait = Balance.CAL_VIEW_HURT
		_lose_view(1)


## 티비아의 멜로디와 폐장 시간은 한 칸을 함께 쓴다. 조망이 0이면 폐장 시간이 나간다.
func active(star: Dictionary) -> Dictionary:
	if star.get("id", "") not in ["cal_melody", "cal_closing"]:
		return star
	if view == 0 and _p.techs.has("cal_closing"):
		return _p.techs.star("cal_closing")
	return _p.techs.star("cal_melody") if _p.techs.has("cal_melody") else star


## 지금 그 스킬을 쓸 수 없는 까닭. 쓸 수 있으면 빈 문자열.
func cast_block(skill: String) -> String:
	return "조망이 0이어야 합니다 (지금 %d)" % view if skill == "cal_closing" and view > 0 else ""


# --- 생체 재료 ---

## 공격이나 스킬을 한 번 쓸 때마다 부른다.
func ready() -> void:
	_is_fresh = true
	_lose_view(1)


## 티비아: 공격 한 번이 누구든 맞히면 하나를 얻는다.
func on_hit() -> void:
	if _is_fresh and _p.passive("cal_tibia") > 0.0:
		_is_fresh = false
		flesh = mini(flesh + 1, Balance.CAL_FLESH_MAX)


## 자신의 피와 살로 완성해가는 걸작: 칼리스토의 스킬에 쓴 MP의 일부를 돌려받는다.
func on_spent(owner: String, mp: float) -> void:
	var ratio := _p.passive("cal_master")
	if ratio <= 0.0 or mp <= 0.0 or flesh < 1 or ID not in owner.split("+"):
		return
	flesh -= 1
	_p.mp = minf(_p.mp + _p.mp_cost(mp) * ratio, _p.stats.max_mp())


## 시체로 완성해가는 작품: 칼리스토의 스킬로 쓰러뜨렸다.
func on_kill(owner: String) -> void:
	var chance := _p.passive("cal_corpse")
	if chance <= 0.0 or ID not in owner.split("+") or flesh < Balance.CAL_CORPSE_COST or randf() >= chance:
		return
	flesh -= Balance.CAL_CORPSE_COST
	called.emit([["blade", "blade", "blade"], ["legs"], ["arms"]].pick_random())


# --- 흐트러질 때 ---

## 흐트러지는 순간. 마에스트로로 바로 벗어나면 true
func on_stagger() -> bool:
	if not _has_staggered and _p.techs.has("cal_audience"):
		noted.emit("관객에게 추태를 보일 순 없겠죠.")
		_lose_view(Balance.CAL_AUDIENCE_VIEW)
		var kinds := []
		kinds.resize(Balance.CAL_AUDIENCE_DOLLS)
		kinds.fill("arms")
		called.emit(kinds)
	_has_staggered = true
	return _p.techs.has("cal_maestro")


# --- 설치 미술 제 1호 ---

func raise_art(at: Vector2) -> void:
	if _p.passive("cal_art") <= 0.0:
		return
	if not has_art:
		_art_wait = Balance.CAL_ART_EVERY
	has_art = true
	art_at = at


# --- 붙는 값 ---

func guard() -> float:
	return Balance.CAL_VIEW_GUARD + _p.inventory.effect("cal_robe") if has_view() else 0.0


## 미술품이 시야 안에 있으면 칼리스토의 스킬이 세진다.
func skill_power(owner: String) -> float:
	if not has_art or ID not in owner.split("+") or art_at.distance_to(_p.position) > _p.sight():
		return 1.0
	return 1.0 + _p.passive("cal_art")


## 소환된 아군이 주는 피해가 늘어나는 비율. 누가 부른 아군이든 같다.
func ally_power() -> float:
	return _p.inventory.effect("ally_power") + Trials.bonus("ally_power") / 100.0


## 한 번에 세울 수 있는 인형의 수
func crowd() -> int:
	return Balance.CAL_DOLLS_MAX + roundi(_p.inventory.effect("cal_crowd"))
