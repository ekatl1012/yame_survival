class_name PotPicker
extends Control
## 다인전에서 보스전 앞에 뜨는 화면. 각자 YAME DICE를 원하는 만큼 내고, 방장이 확정한다. 누가 몇 개 냈는지와 합친 확률이 바로 보인다.

const LOCK_TIME := 0.4 ## 앞의 창에서 누르던 손이 바로 정하지 않게 잠깐 기다린다.
const STEP := Vector2(76, 76)
const NAME_WIDTH := 260
const DARK := Color(0.3, 0.3, 0.3)

var _pot: TrialPot
var _dice := 0
var _clock := 0.0
var _slots: Array[TextureRect] = []
var _chance := UiKit.title("", 72, UiKit.GOLD)
var _people := GridContainer.new()
var _less := _step_button("-", -1)
var _more := _step_button("+", 1)
var _go := UiKit.button("", _answer, 420, true)


func _init(pot: TrialPot) -> void:
	_pot = pot


func _ready() -> void:
	UiKit.cover(self, 0.9)
	var v := UiKit.centered(self, 18)
	v.add_child(UiKit.title("히든 시련이 나올 확률", 48))
	v.add_child(_chance)
	var slots := UiKit.row(6)
	for i in Trials.DICE_MOST:
		_slots.append(UiKit.icon(UiKit.YAME_DICE, 2))
		slots.add_child(_slots[i])
	v.add_child(UiKit.row(24, [_less, slots, _more]))
	v.add_child(UiKit.title("1개마다 +%d%%, 모두 합쳐 최대 %d개  (가진 YAME DICE %d개)" % [roundi(Trials.DICE_CHANCE * 100.0), Trials.DICE_MOST, SaveData.yame_dice], 24, UiKit.MUTED))
	_people.columns = 1 if Party.now.size() <= 4 else 2
	_people.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_people.add_theme_constant_override("v_separation", 6)
	v.add_child(_people)
	_go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_go.focus_mode = Control.FOCUS_NONE
	v.add_child(_go)
	_pot.changed.connect(_refresh)
	_refresh()


func _process(delta: float) -> void:
	_clock += delta


func _step_button(text: String, step: int) -> Button:
	var b := UiKit.button(text, _change.bind(step))
	b.custom_minimum_size = STEP
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.focus_mode = Control.FOCUS_NONE
	return b


func _is_done() -> bool:
	return _pot.done.has(Party.now.me())


## 남이 낸 것까지 합쳐 한도를 넘지 않는 만큼만 올린다.
func _most() -> int:
	return mini(SaveData.yame_dice, maxi(Trials.DICE_MOST - _pot.total() + _dice, _dice))


func _change(step: int) -> void:
	var dice := clampi(_dice + step, 0, _most())
	if _is_done() or dice == _dice:
		return
	_dice = dice
	_pot.give(_dice, false)


func _refresh() -> void:
	var is_done := _is_done()
	_less.disabled = is_done or _dice == 0
	_more.disabled = is_done or _dice >= _most()
	_chance.text = "%d%%" % roundi(_pot.chance() * 100.0)
	var colors: Array[Color] = []
	for old in _people.get_children():
		_people.remove_child(old)
		old.queue_free()
	for id: int in Party.now.members:
		var dice: int = _pot.given.get(id, 0)
		for i in dice:
			colors.append(Party.now.color(id))
		_people.add_child(_line(id, dice))
	for i in _slots.size(): # 낸 사람의 색으로 물들인다.
		_slots[i].modulate = Color.WHITE.lerp(colors[i], 0.45) if i < colors.size() else DARK
	_go.disabled = is_done
	if Party.now.is_host:
		_go.text = "모두 %d개로 확정  Enter" % mini(_pot.total(), Trials.DICE_MOST)
	else:
		_go.text = "방장의 확정을 기다리는 중" if is_done else ("%d개 내기  Enter" % _dice if _dice > 0 else "내지 않기  Enter")


func _line(id: int, dice: int) -> Control:
	var who := UiKit.label(Party.now.title(id), 24, Party.now.color(id))
	who.custom_minimum_size.x = NAME_WIDTH
	who.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	who.clip_text = true
	var note := UiKit.label("%d개  %s" % [dice, "정함" if _pot.done.has(id) else "고르는 중"], 24, UiKit.CREAM if _pot.done.has(id) else UiKit.MUTED)
	note.custom_minimum_size.x = NAME_WIDTH
	return UiKit.row(16, [who, note])


func _unhandled_key_input(event: InputEvent) -> void:
	if get_index() != get_parent().get_child_count() - 1: # 다른 창이 위에 떠 있다.
		return
	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_answer()
	for action: String in ["move_left", "move_right"]:
		if event.is_action_pressed(action, true):
			get_viewport().set_input_as_handled()
			_change(1 if action == "move_right" else -1)


func _answer() -> void:
	if _clock >= LOCK_TIME and not _is_done():
		_pot.give(_dice, true)
