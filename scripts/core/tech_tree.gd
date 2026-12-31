class_name TechTree
extends RefCounted
## 이번 판에서 연 테크와, 칸마다 골라 둔 스킬.

var strike := Techs.BASIC ## 골라 둔 SPACE 공격 (Techs.STRIKES)

var switches := 1 ## 이번 웨이브에 쓰던 스킬을 다른 것으로 바꿀 수 있는 횟수

var is_loose := false ## RP 모드: 쓰는 스킬을 횟수 없이 바꾼다.

var _opened := {} ## 별 id -> 별
var _chosen := {} ## 키 -> 그 키로 쓰는 별
var extra := {} ## 패시브 -> 별을 열지 않고 얻은 값. 경이로운 위장의 특성이고, Yongin이 채운다.
var _sums := {} ## 패시브 -> 연 별들의 합. 한 프레임에 수백 번 읽으므로 적어 둔다.
var _summed := 0 ## _sums를 적을 때 연 별의 수. 별은 늘기만 하므로 수가 같으면 그대로다.


func is_open(star: Dictionary) -> bool:
	return star.id == Techs.BASIC or _opened.has(star.id)


func has(id: String) -> bool:
	return _opened.has(id)


## 연 별의 id를 연 순서대로
func opened() -> Array:
	return _opened.keys()


func star(id: String) -> Dictionary:
	return _opened[id]


## 앞의 별을 모두 열어서 비용만 있으면 열 수 있는 상태
func is_reachable(star: Dictionary) -> bool:
	return star.has("cost") and not star.has("waits_for") and not is_open(star) and star.needs.all(func(id): return _opened.has(id))


## 쓰던 스킬이 있으면 그대로 두고, 빈 칸일 때만 새로 연 스킬을 넣는다.
func open(star: Dictionary) -> void:
	_opened[star.id] = star
	if is_free(star):
		choose(star)


func start_wave() -> void:
	switches = 1


## 바꾸는 횟수를 쓰지 않고 놓을 수 있는지: 빈 칸이거나 이미 쓰는 스킬
func is_free(star: Dictionary) -> bool:
	if star.has("space"):
		return strike in [Techs.BASIC, star.space]
	return skill_on(star.get("key", "")).is_empty() or is_chosen(star)


func can_switch(star: Dictionary) -> bool:
	return is_free(star) or switches > 0 or is_loose


## 쓰는 스킬을 바꾼다. 이번 웨이브에 이미 바꿨으면 그대로 두고 false.
func switch(star: Dictionary) -> bool:
	if not can_switch(star):
		return false
	if not is_free(star) and not is_loose:
		switches -= 1
	choose(star)
	return true


## 연 별의 스킬을 SPACE나 그 키로 쓰게 한다. 스킬이 없는 별이면 아무 일도 없다.
func choose(star: Dictionary) -> void:
	if star.has("space"):
		strike = star.space
	elif star.has("key"):
		_chosen[star.key] = _opened.get(star.get("follows", ""), star)


func is_chosen(star: Dictionary) -> bool:
	return strike == star.space if star.has("space") else skill_on(star.get("key", "")).get("id") == star.get("follows", star.id)


## 적어 둔 패시브의 합을 지운다. 연 별을 통째로 바꿀 때 부른다.
func forget_sums() -> void:
	_summed = 0
	_sums.clear()


## 연 별들의 패시브 값을 모두 더한다. 없으면 0.
func passive(effect: String) -> float:
	if _summed != _opened.size():
		_summed = _opened.size()
		_sums.clear()
	if not _sums.has(effect):
		var total: float = extra.get(effect, 0.0)
		for star: Dictionary in _opened.values():
			total += star.get("passive", {}).get(effect, 0.0)
		_sums[effect] = total
	return _sums[effect]


## 그 키로 쓰는 스킬의 별. 아직 열지 않았으면 빈 사전.
func skill_on(key: String) -> Dictionary:
	return _chosen.get(key, {})
