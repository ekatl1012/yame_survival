class_name TrialPot
extends Node
## 다인전의 히든 시련. 보스전 앞에서 각자 원하는 만큼 낸 YAME DICE를 합쳐 모두가 같은 확률을 쓴다. 확정은 방장이 한다.
## 방장이 먼저 온 순서로 세고, 한도를 넘게 나중에 낸 것은 돌려준다. 저장에서는 셈이 끝난 뒤 쓴 만큼만 빠진다.

signal changed

var given := {} ## 번호 -> 지금 내놓은 수
var done := {} ## 다 정한 사람의 번호

var _coop: Coop
var _game: Game
var _wave := 0
var _is_open := false
var _line: Array[int] = [] ## 방장: 주사위가 하나씩 온 순서대로, 낸 사람의 번호
var _trial := "" ## 물을 시련
var _taken := "" ## 받아들인 시련
var _screen: Control


func _init(coop: Coop, game: Game) -> void:
	_coop = coop
	_game = game
	coop.listen("pot_open", _on_open)
	coop.listen("pot", _on_pot)
	coop.listen("pot_close", _on_close)
	coop.listen("pot_answer", _on_answer)
	coop.listen("pot_again", func(from: int, args: Array):
		if from == 1:
			_taken = args[0])


## 이 웨이브 앞에서 물을지. 그 보스의 시련이 없으면 묻지 않는다. 경쟁전의 마지막 웨이브에는 보스가 없다.
func asks(number: int, theme: String, bosses: String) -> bool:
	if Waves.trial != "" or Waves.play in ["rush", "camp", "dawn", "fork"] or not Waves.is_boss(number) or _coop.is_last_duel(number):
		return false
	return Trials.hidden_for(theme, bosses) != ""


## 방장: 모두에게 묻기 시작한다. 방장이 확정하면 그 웨이브를 연다. 아무도 낼 것이 없으면 바로 굴린다.
func open(number: int, trial: String) -> void:
	_line.clear()
	Party.now.tell("pot_open", [number, trial])
	_on_open(1, [number, trial])
	if not _coop.has_dice():
		give(0, true)


## 받아들인 시련을 한 번만 꺼낸다. 없으면 빈 문자열
func take() -> String:
	var trial := _taken
	_taken = ""
	return trial


## 방장: 이어 한 판에서 전에 받아들인 시련을 다시 묻지 않고 쓴다.
func bring_back(trial: String) -> void:
	Party.now.tell("pot_again", [trial])
	_taken = trial


func total() -> int:
	return given.values().reduce(func(sum, count): return sum + count, 0)


func chance() -> float:
	return Trials.hidden_chance(mini(total(), Trials.DICE_MOST))


func give(dice: int, is_done: bool) -> void:
	Party.now.tell("pot", [dice, is_done])
	_on_pot(Party.now.me(), [dice, is_done])


## 나간 사람이 낸 것은 세지 않는다.
func forget(id: int) -> void:
	given.erase(id)
	done.erase(id)
	_line = _line.filter(func(one): return one != id)
	changed.emit()


func _on_open(from: int, args: Array) -> void:
	if from != 1 or Trials.find(args[1]).is_empty():
		return
	_wave = args[0]
	_trial = args[1]
	_taken = ""
	given.clear()
	done.clear()
	_is_open = true
	_coop.is_waiting = false
	_show(PotPicker.new(self))
	if SaveData.yame_dice <= 0 and not _coop.is_host(): # 낼 것이 없는 사람은 기다리지 않는다.
		give(0, true)


func _on_pot(from: int, args: Array) -> void:
	if not _is_open or done.has(from) or not Party.now.members.has(from) or not args[0] is int:
		return
	var dice := clampi(args[0], 0, Trials.DICE_MOST)
	for i in dice - int(given.get(from, 0)):
		_line.append(from)
	for i in int(given.get(from, 0)) - dice:
		_line.remove_at(_line.rfind(from))
	given[from] = dice
	if args[1] == true:
		done[from] = true
	changed.emit()
	_check()


## 방장: 내가 확정하면 다른 사람을 기다리지 않고 한 번만 굴린다.
func _check() -> void:
	if not _is_open or not _coop.is_host() or _coop.is_over or not done.has(Party.now.me()):
		return
	var used := {}
	for id in _line.slice(0, Trials.DICE_MOST):
		used[id] = used.get(id, 0) + 1
	var is_offered := randf() < Trials.hidden_chance(mini(_line.size(), Trials.DICE_MOST))
	Party.now.tell("pot_close", [used, is_offered])
	_on_close(1, [used, is_offered])


func _on_close(from: int, args: Array) -> void:
	if from != 1 or not _is_open:
		return
	_is_open = false
	var mine: int = given.get(Party.now.me(), 0)
	var used := clampi(args[0].get(Party.now.me(), 0), 0, mine)
	SaveData.spend_dice(used)
	if used < mine:
		_game.notice("YAME DICE %d개를 돌려받았습니다" % (mine - used))
	if args[1]:
		var offer := TrialOffer.new(Trials.find(_trial), _coop.is_host())
		offer.answered.connect(_answer)
		_show(offer)
	else:
		_hide()
		if _coop.is_host():
			_game.open_boss(_wave)


## 방장이 받을지 정했다.
func _answer(is_taken: bool) -> void:
	if not is_inside_tree() or _coop.is_over:
		return
	Party.now.tell("pot_answer", [is_taken])
	_on_answer(1, [is_taken])
	_game.open_boss(_wave)


func _on_answer(from: int, args: Array) -> void:
	if from != 1:
		return
	_taken = _trial if args[0] == true else ""
	_hide()


## 새 화면을 먼저 열고 앞의 것을 닫는다.
func _show(screen: Control) -> void:
	var old := _screen
	_screen = screen
	_game.open_screen(screen)
	if is_instance_valid(old):
		old.queue_free()


func _hide() -> void:
	if is_instance_valid(_screen):
		_screen.queue_free()
	_screen = null
