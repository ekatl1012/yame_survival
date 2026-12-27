class_name WaitBar
extends CanvasLayer
## 다인전에서 카드나 스킬을 다 고르고 다른 사람을 기다리는 동안, 누가 아직 고르고 있는지 보여준다.

const TOP := 96.0 ## 웨이브 수와 시간 아래, 사람보다 위
const DELAY := 0.5 ## 이보다 짧게 기다리면 뜨지 않는다.

var _coop: Coop
var _held := 0.0 ## 기다린 시간
var _panel := PanelContainer.new()
var _title := UiKit.title("", 24)
var _names := GridContainer.new()
var _shown: Array = [] ## 지금 적혀 있는 사람들의 번호


func _init(coop: Coop) -> void:
	_coop = coop
	layer = 5


func _ready() -> void:
	var root := Control.new()
	UiKit.cover(root)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_panel.add_theme_stylebox_override("panel", UiKit.box(Color(UiKit.COAL, 0.9), UiKit.NIGHT, true, Vector2(24, 12)))
	_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_panel.offset_top = TOP
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.visible = false
	root.add_child(_panel)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(v)
	v.add_child(_title)
	_names.columns = 4 # 이름이 길어도 화면을 넘지 않는다.
	_names.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_names.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_names.add_theme_constant_override("h_separation", 16)
	v.add_child(_names)


func _process(delta: float) -> void:
	var text := _coop.waiting_text()
	_held = _held + delta if text != "" else 0.0
	_panel.visible = _held > DELAY
	if text == "":
		return
	_title.text = text
	var ids := _coop.choosing()
	if ids == _shown:
		return
	_shown = ids
	for old in _names.get_children():
		_names.remove_child(old)
		old.queue_free()
	for id: int in ids:
		_names.add_child(UiKit.title(Party.now.title(id), 24, Party.now.color(id)))
	_names.visible = not ids.is_empty()
	_panel.reset_size()
