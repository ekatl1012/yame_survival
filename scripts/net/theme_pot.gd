class_name ThemePot
extends Node
## 다인전에서 다음 테마를 고르기. 누구나 테마를 추천하고 YAME DICE를 낼 수 있고, 확정은 방장이 한다.

signal changed

var wishes := {} ## 번호 -> 추천한 테마
var payers: Array[int] = [] ## 주사위를 내겠다는 사람의 번호. 먼저 나선 사람의 것을 쓴다.

var _coop: Coop
var _game: Game
var _wave := 0
var _screen: Control


func _init(coop: Coop, game: Game) -> void:
	_coop = coop
	_game = game
	coop.listen("theme_open", _on_open)
	coop.listen("theme_wish", _on_wish)
	coop.listen("theme_close", _on_close)


## 이 웨이브 앞에서 물을지. 협력전은 추천만으로도 확률이 오르니 늘 묻고, 경쟁전은 아무도 주사위가 없으면 묻지 않는다.
func asks(number: int) -> bool:
	return Waves.trial == "" and Waves.play not in ["rush", "dawn", "fork"] and Waves.starts_block(number) and not _coop.is_last_duel(number) and (_coop.has_dice() or not is_versus())


func is_versus() -> bool:
	return _coop.is_duel()


## 방장: 모두에게 보여준다.
func open(number: int) -> void:
	Party.now.tell("theme_open", [number])
	_on_open(1, [number])


func wish(theme: String, is_paying: bool) -> void:
	var args := [theme, is_paying and SaveData.yame_dice > 0]
	Party.now.tell("theme_wish", args)
	_on_wish(Party.now.me(), args)


## 방장: 이 테마로 정한다. 비어 있으면 무작위로 간다.
func settle(theme: String) -> void:
	if not _coop.is_host() or not is_instance_valid(_screen) or _coop.is_over or theme and payers.is_empty():
		return
	var payer := payers[0] if theme else 0
	Party.now.tell("theme_close", [payer])
	_on_close(1, [payer])
	# 여럿이 다른 테마를 추천했으면 그중 하나의 확률만 오른다.
	var hopes := wishes.values().filter(func(hope): return Waves.THEMES.has(hope))
	_game.open_block(_wave, theme, hopes.pick_random() if hopes and not is_versus() else "")


func forget(id: int) -> void:
	wishes.erase(id)
	payers.erase(id)
	changed.emit()


func _on_open(from: int, args: Array) -> void:
	if from != 1:
		return
	_wave = args[0]
	wishes.clear()
	payers.clear()
	_coop.is_waiting = false
	_screen = PartyThemePicker.new(self)
	_game.open_screen(_screen)


func _on_wish(from: int, args: Array) -> void:
	if not is_instance_valid(_screen) or not Party.now.members.has(from) or args[0] != "" and not Waves.THEMES.has(args[0]):
		return
	wishes[from] = args[0]
	if args[1] != true:
		payers.erase(from)
	elif from not in payers:
		payers.append(from)
	changed.emit()


func _on_close(from: int, args: Array) -> void:
	if from != 1 or not is_instance_valid(_screen):
		return
	if args[0] == Party.now.me():
		SaveData.spend_dice()
	_screen.queue_free()
	_screen = null
