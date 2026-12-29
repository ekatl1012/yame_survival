class_name EmberPot
extends Node
## 100웨이브부터 웨이브를 마칠 때마다 붙일 불씨 규칙을 둘 중에서 고른다.
## 다인전에서는 모두가 투표하고 확정은 방장이 한다. 누구든 YAME DICE 1개로 둘을 다시 뽑는다.

signal changed ## 누가 투표했다.
signal dealt ## 다시 뽑았다.

var paths := [] ## 고르고 있는 규칙 둘. 저장한 판을 이어도 다시 뽑지 않는다.
var wishes := {} ## 번호 -> 투표한 순서
var done := 0 ## 이미 고른 웨이브

var _game: Game
var _number := 0
var _deal := 0 ## 몇 번째로 뽑은 둘인지. 늦게 온 투표와 다시 뽑기를 가려낸다.
var _screen: Control


func _init(game: Game) -> void:
	_game = game


func join(coop: Coop) -> void:
	coop.listen("ember_open", _on_open)
	coop.listen("ember_wish", _on_wish)
	coop.listen("ember_roll", _on_roll)
	coop.listen("ember_close", _on_close)


## 이 웨이브 앞에서 고르는지
func asks(number: int) -> bool:
	return Ember.has_no_cards(number - 1) and number != done


## 다인전에서는 방장만 부른다.
func open(number: int) -> void:
	_number = number
	if paths.is_empty():
		paths = Ember.draw(_is_dry())
	_show()


func _show() -> void:
	_deal += 1
	_game.keep_roads()
	if _game.coop:
		Party.now.tell("ember_open", [_number, paths, _deal])
	_on_open(1, [_number, paths, _deal])


func wish(index: int) -> void:
	if _game.coop:
		Party.now.tell("ember_wish", [index, _deal])
		_on_wish(Party.now.me(), [index, _deal])


## 내 YAME DICE 하나로 둘을 다시 뽑는다.
func reroll() -> void:
	if not is_instance_valid(_screen) or _game.coop and _game.coop.is_over or not SaveData.spend_dice():
		return
	if _game.coop and not _game.coop.is_host():
		Party.now.tell("ember_roll", [_deal], 1)
	else:
		_redraw()


func _redraw() -> void:
	paths = Ember.draw(_is_dry(), paths)
	_show()


## 아이템 등장 확률이 1% 아래인 사람이 있는지
func _is_dry() -> bool:
	var chance := _game.player.drop_chance()
	return (minf(chance, _game.coop.least_luck()) if _game.coop else chance) <= Ember.DRY + 0.0001


## 이 규칙으로 정한다.
func settle(index: int) -> void:
	if not is_instance_valid(_screen) or index < 0 or index >= paths.size() or _game.coop and (not _game.coop.is_host() or _game.coop.is_over):
		return
	if _game.coop:
		Party.now.tell("ember_close", [index])
	_on_close(1, [index])
	_game.keep_roads()
	_game.enter_wave(_number)


func forget(id: int) -> void:
	wishes.erase(id)
	changed.emit()


func _on_open(from: int, args: Array) -> void:
	if from != 1:
		return
	_number = args[0]
	paths = args[1]
	_deal = args[2]
	wishes.clear()
	if is_instance_valid(_screen):
		dealt.emit()
		return
	if _game.coop:
		_game.coop.is_waiting = false
	_screen = EmberPicker.new(self, _number)
	_game.open_screen(_screen)


func _on_wish(from: int, args: Array) -> void:
	if is_instance_valid(_screen) and Party.now.members.has(from) and args.size() == 2 and args[1] == _deal and args[0] is int and args[0] >= 0 and args[0] < paths.size():
		wishes[from] = args[0]
		changed.emit()


## 방장: 다른 사람이 주사위를 냈다. 둘이 한꺼번에 내면 낸 만큼 다시 뽑는다.
func _on_roll(from: int, _args: Array) -> void:
	if _game.coop.is_host() and Party.now.members.has(from) and is_instance_valid(_screen):
		_redraw()


func _on_close(from: int, args: Array) -> void:
	if from != 1 or not is_instance_valid(_screen):
		return
	Ember.add(paths[args[0]])
	done = _number
	paths = []
	# 이 화면을 먼저 치워야 다음 화면의 일시정지가 유지된다.
	_screen.get_parent().remove_child(_screen)
	_screen.queue_free()
	_screen = null


func save() -> Dictionary:
	return {"picks": Ember.picks.duplicate(), "done": done}


func restore(state: Dictionary) -> void:
	Ember.picks = state.get("picks", {}).duplicate()
	done = int(state.get("done", 0))
	paths = state.get("paths", paths)
