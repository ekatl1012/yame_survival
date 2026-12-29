class_name PracticeScreen
extends Control
## 연습장을 여는 화면. 허수아비나 잡아 본 보스, 그 세기, 내 성장을 고른다.

const COLUMNS := 7
const LIST := Vector2(COLUMNS * 172 + 16, 330)

var _cards := {} ## 상대 -> 카드 버튼. 허수아비는 "one"과 "five"
var _wave := UiKit.title("", 32, UiKit.GOLD)
var _less: Button
var _more: Button
var _full: Button
var _grown: Button
var _go: Button
var _again: Button


func _ready() -> void:
	UiKit.cover(self, 0.92)
	var v := UiKit.centered(self, 12)
	v.add_child(UiKit.title("연습장", 36))
	v.add_child(UiKit.title("업적, 도감, 기록, 보상은 하나도 남지 않습니다", 24, UiKit.MUTED))
	var grid := HFlowContainer.new()
	grid.alignment = FlowContainer.ALIGNMENT_CENTER
	grid.custom_minimum_size.x = LIST.x - 16
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	_add(grid, "one", [_scarecrow(), UiKit.title("허수아비", 24)])
	_add(grid, "five", [_scarecrow(), UiKit.title("허수아비 다섯", 24)])
	for pair: Array in Rush.beaten():
		_add(grid, pair[1], TrialScreen.faces({"bosses": pair[1]}))
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = LIST
	scroll.add_child(grid)
	v.add_child(scroll)
	_less = UiKit.button("-%d" % Practice.STEP, _step.bind(-1), 90)
	_more = UiKit.button("+%d" % Practice.STEP, _step.bind(1), 90)
	_wave.custom_minimum_size.x = 340
	v.add_child(UiKit.row(12, [_less, _wave, _more]))
	_full = UiKit.button("별과 스탯 모두 찍기", _grow.bind(true), 330)
	_grown = UiKit.button("그 웨이브까지 온 만큼", _grow.bind(false), 330)
	v.add_child(UiKit.row(12, [_full, _grown]))
	_go = UiKit.button("새로 찍고 시작", _start.bind(false), 270, true)
	_again = UiKit.button("지난번 성장 그대로", _start.bind(true), 300, true)
	v.add_child(UiKit.row(16, [UiKit.button("뒤로", queue_free, 200), _go, _again]))
	_refresh()
	_go.grab_focus()


static func _scarecrow() -> TextureRect:
	var picture := UiKit.icon(Dummy.SHEET, 2)
	picture.custom_minimum_size = TrialScreen.FACE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	return picture


func _add(grid: Control, id: String, inside: Array) -> void:
	var b := UiKit.button("", _pick.bind(id))
	var v := VBoxContainer.new() if id in ["one", "five"] else HBoxContainer.new() as BoxContainer
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for part: Control in inside:
		part.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(part)
	b.add_child(v)
	b.custom_minimum_size = Vector2(210 if id == "five" or inside.size() > 1 and id != "one" else 160, 116)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("hover", UiKit.box(UiKit.ASH, UiKit.GOLD))
	b.add_theme_stylebox_override("pressed", UiKit.box(UiKit.NIGHT, UiKit.EMBER, false))
	_cards[id] = b
	grid.add_child(b)


func _picked() -> String:
	return Practice.boss if Practice.boss else "five" if Practice.is_crowd else "one"


func _pick(id: String) -> void:
	Practice.boss = "" if id in ["one", "five"] else id
	Practice.is_crowd = id == "five"
	_refresh()


func _step(way: int) -> void:
	Practice.wave = clampi(Practice.wave + way * Practice.STEP, Practice.WAVES.x, Practice.WAVES.y)
	_refresh()


func _grow(is_full: bool) -> void:
	Practice.is_full = is_full
	_refresh()


func _refresh() -> void:
	if not _cards.has(_picked()): # 다른 기록으로 바뀌어 잡아 보지 않은 보스가 됐다.
		Practice.boss = ""
	for id: String in _cards:
		_cards[id].add_theme_stylebox_override("normal", UiKit.box(UiKit.ASH, UiKit.GOLD) if id == _picked() else UiKit.panel_box())
	_wave.text = "WAVE %d의 %s" % [Practice.wave, "세기" if Practice.boss else "보스 체력"]
	_less.disabled = Practice.wave <= Practice.WAVES.x
	_more.disabled = Practice.wave >= Practice.WAVES.y
	_full.theme_type_variation = "PrimaryButton" if Practice.is_full else ""
	_grown.theme_type_variation = "" if Practice.is_full else "PrimaryButton"
	_again.visible = Practice.can_continue()


func _start(is_same: bool) -> void:
	if not is_same:
		Practice.kept = {}
	Waves.trial = ""
	Waves.play = Practice.PLAY
	RunSave.is_resuming = false
	get_tree().change_scene_to_file("res://scenes/game.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		queue_free()
