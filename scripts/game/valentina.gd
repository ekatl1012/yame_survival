class_name Valentina
extends RefCounted
## 도시 유람기 2의 발렌치나 테크로 플레이어에게 쌓이는 상태들: 예지안, 사냥 표식, 그리고 발렌치나의 아이템.
## 적을 때리고 표식을 옮기는 일은 ValentinaSkills가 한다.

signal noted(text: String)
signal foresaw ## 예지안으로 공격을 무효로 했다.

const ID := "valentina"

var foresight := 0 ## 예지안
var is_hunting := false ## 사라진 케이크: 이번 웨이브에 사냥 표식이 붙기 시작했는지

var _p: Player
var _has_staggered := false
var _hat_left := 0.0 ## 챙 넓은 붉은 모자로 빨라진 시간(초)
var _dim_left := 0.0 ## 불완전한 예지안으로 강해진 시간(초)


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	_hat_left = maxf(_hat_left - delta, 0.0)
	_dim_left = maxf(_dim_left - delta, 0.0)


func start_wave() -> void:
	foresight = int(_p.techs.passive("foresight") + _p.inventory.effect("foresight"))
	_has_staggered = false
	is_hunting = false


func finish_wave() -> void:
	is_hunting = false
	_hat_left = 0.0
	_dim_left = 0.0


# --- 예지안 ---

## 예지안을 하나 써서 이번 공격을 무효로 하는지. 흐트러진 동안에는 패시브가 봉인되어 막지 못한다.
func foresees() -> bool:
	if foresight <= 0 or _p.is_staggered():
		return false
	foresight -= 1
	if _p.inventory.effect("foresight_power") > 0.0:
		_dim_left = Balance.DIM_TIME
	foresaw.emit()
	return true


## 공격을 피하거나 무효로 할 때마다 부른다.
func on_avoid() -> void:
	if _p.inventory.effect("avoid_speed") > 0.0:
		_hat_left = Balance.HAT_TIME


# --- 스킬 ---

## 예지안이 0이고 이번 웨이브에 아직 쓰지 않았으면 처분을 쓸 수 있다.
func can_dispose() -> bool:
	return foresight <= 0 and _p.techs.has("disposal") and "disposal" not in _p.unru.used


## 엘레판테와 처분을 모두 열었으면 R은 때에 따라 둘 가운데 하나가 된다.
func active(star: Dictionary) -> Dictionary:
	if star.get("id", "") not in ["elefante", "disposal"]:
		return star
	if can_dispose():
		return _p.techs.star("disposal")
	return _p.techs.star("elefante") if _p.techs.has("elefante") else star


## 지금 그 스킬을 쓸 수 없는 까닭. 쓸 수 있으면 빈 문자열.
func cast_block(skill: String) -> String:
	return "예지안이 남아 있으면 쓸 수 없습니다" if skill == "disposal" and foresight > 0 else ""


# --- 흐트러짐 ---

## 흐트러지는 순간. 황금 티켓으로 바로 벗어나도 처음 흐트러진 것으로 센다.
func on_stagger() -> void:
	if not _has_staggered and _p.techs.has("cake"):
		is_hunting = true
		noted.emit("사라진 케이크")
	_has_staggered = true


# --- 붙는 값 ---

func speed() -> float:
	return _p.inventory.effect("avoid_speed") if _hat_left > 0.0 else 0.0


func power() -> float:
	return _p.inventory.effect("foresight_power") if _dim_left > 0.0 else 0.0


## 아이템이 가하는 피해를 늘리는 비율이 그 사람의 스킬에서 다르면, 모든 피해에 이미 곱한 값과의 차이
func gear_ratio(owner: String) -> float:
	return (1.0 + _p.inventory.effect("power", owner)) / (1.0 + _p.inventory.effect("power")) * (1.0 + _p.mat_gear.power(owner)) / (1.0 + _p.mat_gear.power())
