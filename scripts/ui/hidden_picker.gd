class_name HiddenPicker
extends Control
## 보스전에 들어가기 전에 뜨는 화면. YAME DICE를 써서 히든 시련이 나올 확률을 높인다. 쓰지 않아도 된다.

signal answered(dice: int) ## 쓴 YAME DICE의 수

const STEP := Vector2(76, 76)

var _dice := 0
var _most := mini(SaveData.yame_dice, Trials.DICE_MOST)
var _slots: Array[TextureRect] = []
var _chance := UiKit.title("", 72, UiKit.GOLD)
var _less := _step_button("-", -1)
var _more := _step_button("+", 1)
var _go := UiKit.button("", _answer, 420, true)


func _ready() -> void:
	UiKit.cover(self, 0.9)
	var v := UiKit.centered(self, 24)
	v.add_child(UiKit.title("히든 시련이 나올 확률", 48))
	v.add_child(_chance)
	var slots := UiKit.row(6)
	for i in Trials.DICE_MOST:
		_slots.append(UiKit.icon(UiKit.YAME_DICE, 2))
		slots.add_child(_slots[i])
	v.add_child(UiKit.row(24, [_less, slots, _more]))
	v.add_child(UiKit.title("1개마다 +%d%%, 최대 %d개  (가진 YAME DICE %d개)" % [roundi(Trials.DICE_CHANCE * 100.0), Trials.DICE_MOST, SaveData.yame_dice], 24, UiKit.MUTED))
	_go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(_go)
	_change(0)
	_go.grab_focus()


func _step_button(text: String, step: int) -> Button:
	var b := UiKit.button(text, _change.bind(step))
	b.custom_minimum_size = STEP
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.focus_mode = Control.FOCUS_NONE
	return b


func _change(step: int) -> void:
	_dice = clampi(_dice + step, 0, _most)
	_less.disabled = _dice == 0
	_more.disabled = _dice == _most
	_chance.text = "%d%%" % roundi(Trials.hidden_chance(_dice) * 100.0)
	for i in _slots.size():
		_slots[i].modulate = Color.WHITE if i < _dice else Color(0.3, 0.3, 0.3)
	_go.text = "%d개 쓰고 보스전으로" % _dice if _dice > 0 else "그냥 보스전으로"


func _unhandled_key_input(event: InputEvent) -> void:
	for action: String in ["move_left", "move_right"]:
		if event.is_action_pressed(action, true):
			get_viewport().set_input_as_handled()
			_change(1 if action == "move_right" else -1)


func _answer() -> void:
	if not SaveData.spend_dice(_dice):
		return
	# 이 화면을 먼저 닫아야 다음 화면의 일시정지가 유지된다.
	get_parent().remove_child(self)
	queue_free()
	answered.emit(_dice)
