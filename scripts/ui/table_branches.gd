class_name TableBranches
extends RefCounted
## 한 테크의 별들을 TABLE의 단계별 화면으로 나눈다. 별마다 놓이는 화면은 하나뿐이다.
## 큰 별이나 인물의 첫 별은 "들어가는 별"이라 그 별의 화면이 따로 있고, 한 인물의 별은 나누지 않는다.

var root := "" ## 테크의 첫 별
var stars := {} ## 별 id -> 별

var _parents := {} ## 별 id -> 바로 앞의 별 id. 첫 별은 ""
var _own := {} ## 들어가는 별 id -> 그 화면에서 바로 새기는 별들
var _doors := {} ## 들어가는 별 id -> 그 화면에서 다시 들어가는 별들
var _ups := {} ## 들어가는 별 id -> 그 별이 놓인 화면의 들어가는 별 id


func _init(list: Array) -> void:
	for star: Dictionary in list:
		stars[star.id] = star
	for id: String in stars:
		var before := links(id)
		_parents[id] = before[0] if not before.is_empty() else ""
		if before.is_empty() and root == "":
			root = id
	for id: String in stars:
		if _is_door(id):
			_own[id] = []
			_doors[id] = []
	for id: String in stars:
		if id == root:
			_ups[id] = ""
		elif is_door(id):
			_ups[id] = _home(_parents[id])
			_doors[_ups[id]].append(id)
		else:
			_own[_home(id)].append(id)


## 빛줄기로 이어지는 앞의 별들
func links(id: String) -> Array:
	var star: Dictionary = stars[id]
	return star.get("near", star.get("of", star.get("needs", []))).filter(func(before): return stars.has(before))


func is_door(id: String) -> bool:
	return _own.has(id)


func _is_door(id: String) -> bool:
	if _parents[id] == "":
		return true
	var person := Crests.of(stars[id])
	if person >= 0 and person == Crests.of(stars[_parents[id]]):
		return false
	return stars[id].get("big", false) or person >= 0 and Crests.LIST[person].id == id


func parent(id: String) -> String:
	return _parents[id]


func _home(id: String) -> String:
	while not is_door(id):
		id = _parents[id]
	return id


func own(door: String) -> Array:
	return _own[door]


func doors(door: String) -> Array:
	return _doors[door]


## 그 별과 그 아래의 별 모두
func inside(door: String) -> Array:
	var all: Array = [door] + _own[door]
	for next: String in _doors[door]:
		all.append_array(inside(next))
	return all


## 들어가는 별 하나로만 이어지는 화면은 건너뛴다.
func _is_passed(door: String) -> bool:
	return _own[door].is_empty() and _doors[door].size() == 1


## door로 들어가면 나오는 화면의 줄기. 갈래가 하나뿐이면 이어서 보여 주므로 여러 별일 수 있고, 마지막이 그 화면의 주인이다.
func chain(door: String) -> Array[String]:
	var line: Array[String] = [door]
	while _is_passed(line[-1]):
		line.append(_doors[line[-1]][0])
	return line


## 한 단계 앞의 화면. 테크의 첫 화면이면 ""
func up(door: String) -> String:
	var before: String = _ups[door]
	while before != "" and _is_passed(before):
		before = _ups[before]
	return before


## 그 별이 놓인 화면
func page_of(id: String) -> String:
	var door := _home(id)
	while _ups[door] != "" and _is_passed(_ups[door]):
		door = _ups[door]
	return door


## 그 별까지 새기려면 더 새겨야 하는 별들을 새기는 차례대로. 새길 수 없는 별이 끼어 있으면 비어 있다.
func path(id: String, techs: TechTree) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	if not stars[id].has("of"):
		_add_path(id, techs, list)
	return list


func _add_path(id: String, techs: TechTree, list: Array[Dictionary]) -> bool:
	if not stars.has(id):
		return false
	var star: Dictionary = stars[id]
	if techs.is_open(star) or star in list:
		return true
	if not star.has("cost") or star.has("waits_for") or not star.needs.all(func(need): return _add_path(need, techs, list)):
		list.clear()
		return false
	list.append(star)
	return true
