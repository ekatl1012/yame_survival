class_name WatchBar
extends CanvasLayer
## 다인전에서 쓰러져 관전하는 동안, 누구를 보고 있는지와 앞뒤 사람으로 넘기는 버튼을 보여준다.

var _coop: Coop
var _name := UiKit.title("", 32)
var _hint := UiKit.title("보스를 잡으면 다시 일어납니다", 24, UiKit.MUTED)
var _left := UiKit.button("◀", func(): _coop.turn(-1), 64)
var _right := UiKit.button("▶", func(): _coop.turn(1), 64)


func _init() -> void:
	layer = 5
	visible = false


func _ready() -> void:
	var root := Control.new()
	UiKit.cover(root)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	for b: Button in [_left, _right]:
		b.focus_mode = Control.FOCUS_NONE
	_name.custom_minimum_size.x = 320
	UiKit.outlined(_name)
	UiKit.outlined(_hint)
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	v.grow_horizontal = Control.GROW_DIRECTION_BOTH
	v.grow_vertical = Control.GROW_DIRECTION_BEGIN
	v.offset_bottom = -28
	v.add_child(UiKit.row(16, [_left, _name, _right]))
	v.add_child(_hint)
	root.add_child(v)


func show_for(coop: Coop) -> void:
	_coop = coop
	visible = coop != null and coop.is_watching() and not coop.is_over


func _process(_delta: float) -> void:
	if not visible:
		return
	var who := _coop.eye()
	if not who is RemotePlayer:
		visible = false
		return
	_name.text = "%s 관전 중" % Party.now.title(who.id)
	_hint.visible = not _coop.is_duel()
	if _coop.camp:
		_hint.text = _coop.camp.rise_hint()
	_name.add_theme_color_override("font_color", Party.now.color(who.id))
	for b: Button in [_left, _right]:
		b.visible = _coop.standing().size() > 1
