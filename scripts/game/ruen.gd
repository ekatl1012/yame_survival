class_name Ruen
extends RefCounted
## 도시 유람기 2의 뤼엔 테크로 플레이어에게 쌓이는 상태들: 대행 헤르메스, 거짓된 아비, 그리고 거미집 아이템.

signal noted(text: String)

const AFTER: Array[String] = ["after_speed", "after_power", "after_guard"] ## 스킬을 쓴 뒤 잠깐 붙는 아이템의 효과

var hermes := 0 ## 대행 [헤르메스]
var is_father := false ## 거짓된 아비가 이번 웨이브 동안 붙어 있는지
var is_blue := false ## [Furioso-Replica]를 쓴 뒤에는 웨이브가 끝날 때까지 푸른빛이 섞인다.
var is_taught := false ## 찢어진 교본의 옷: 다음 스킬이 강해진다.

var _p: Player
var _has_counted := false ## 이번 스킬로 이미 대행 헤르메스를 얻었는지
var _has_staggered := false
var _after := {} ## 효과 -> 값
var _after_left := 0.0


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	_after_left = maxf(_after_left - delta, 0.0)


func start_wave() -> void:
	_has_staggered = false
	is_father = false


func finish_wave() -> void:
	is_father = false
	is_blue = false
	_after_left = 0.0


## Q/E/R 스킬이 나가기 직전에 부른다.
func on_cast(skill: String) -> void:
	_has_counted = skill == "replica"


## 스킬을 쓰고 나서 부른다. SPACE 스킬도 센다.
func on_used(owner: String) -> void:
	var gains := {}
	for effect in AFTER:
		var value := _p.inventory.effect(effect, owner)
		if value > 0.0:
			gains[effect] = value
	if not gains.is_empty():
		_after = gains
		_after_left = Balance.AFTER_TIME


## 교본의 옷이 다음 스킬에 곱하는 값. 읽으면 사라진다.
func take_lesson() -> float:
	if not is_taught:
		return 1.0
	is_taught = false
	return 1.0 + _p.inventory.effect("lesson")


## Q/E/R 스킬이 맞으면 대행 헤르메스를 얻는다. 여럿을 맞혀도 스킬 한 번에 한 번
func on_skill_hit(skill: String) -> void:
	if _has_counted or _p.passive("hermes") <= 0.0 or not Techs.SKILLS.has(skill):
		return
	_has_counted = true
	add_hermes(2 if skill == "castle_fall" and randf() < Balance.HERMES_MORE else 1)


func add_hermes(amount: int) -> void:
	if hermes >= RuenArms.HERMES_MAX:
		return
	hermes = mini(hermes + amount, RuenArms.HERMES_MAX)
	noted.emit("대행 [헤르메스] %d" % hermes)


## 대행 헤르메스가 다 차면 R이 [Furioso-Replica]로 바뀐다.
func active(star: Dictionary) -> Dictionary:
	if star.get("id", "") == "castle_fall" and hermes >= RuenArms.HERMES_MAX and _p.techs.has("replica"):
		return _p.techs.star("replica")
	return star


func spend_hermes() -> void:
	hermes = 0
	is_blue = true


## 흐트러지는 순간. 파도치는 가면으로 바로 벗어나면 true
func on_stagger() -> bool:
	if not _has_staggered and _p.techs.has("false_father"):
		is_father = true
		noted.emit("거짓된 아비")
	_has_staggered = true
	return _p.techs.has("wave_mask")


# --- 붙는 값 ---

func guard() -> float:
	return (Balance.FATHER_GUARD if is_father else 0.0) + _after_of("after_guard")


func power() -> float:
	return (1.0 + (Balance.FATHER_POWER if is_father else 0.0)) * (1.0 + _p.inventory.effect("power")) * (1.0 + _p.mat_gear.power())


## 스킬 피해가 늘어나는 비율
func skill_power() -> float:
	return _after_of("after_power")


func speed() -> float:
	return _after_of("after_speed")


func _after_of(effect: String) -> float:
	return _after.get(effect, 0.0) if _after_left > 0.0 else 0.0
