class_name ThemePicker
extends Control
## 새 테마로 들어가기 전에 뜨는 화면. YAME DICE를 하나 써서 테마를 정하거나, 쓰지 않고 무작위로 간다. 고르고 무작위로 가면 그 테마의 확률이 오른다.

signal answered(theme: String, leaning: String) ## 정한 테마(무작위로 가면 비어 있다)와, 확률을 올린 테마

const COLUMNS := 5
const HINT := "고르기만 해도 그 테마가 나올 확률이 %d%% 오릅니다"
const CARD := Vector2(220, 142)
const VIEW := Vector2(100, 42) ## 카드에 보여줄 바닥 그림의 크기

var _card_size := CARD
var _view := VIEW
var _picked := ""
var _cards := {} ## 테마 -> 카드 버튼
var _random: Button
var _go: Button
var _hint: Label


func _ready() -> void:
	UiKit.cover(self, 0.9)
	var v := UiKit.centered(self, 14)
	v.add_child(UiKit.title("다음 테마를 고를까요?", 36))
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	v.add_child(grid)
	for theme: String in Waves.THEMES:
		_cards[theme] = _card(theme)
		grid.add_child(_cards[theme])
	_go = UiKit.dice_button("이 테마로 가기", func(): _answer(_picked))
	_go.disabled = true
	var random := UiKit.button("무작위로 가기", func(): _answer(""), 260, true)
	v.add_child(UiKit.row(20, [random, _go]))
	_random = random
	_hint = UiKit.title(_hint_for(""), 24, UiKit.MUTED)
	v.add_child(_hint)
	random.grab_focus()


func _card(theme: String) -> Button:
	var b := UiKit.button("", _pick.bind(theme))
	b.custom_minimum_size = _card_size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("hover", UiKit.box(UiKit.ASH, UiKit.GOLD))
	b.add_theme_stylebox_override("pressed", UiKit.box(UiKit.NIGHT, UiKit.EMBER, false))
	_frame(b, false)
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var view := AtlasTexture.new()
	view.atlas = load(Waves.THEMES[theme].ground)
	view.region = Rect2((view.atlas.get_size() - _view) / 2.0, _view)
	v.add_child(UiKit.icon(view, 2))
	v.add_child(UiKit.title(Waves.THEMES[theme].name, 24))
	return b


func _frame(b: Button, is_picked: bool) -> void:
	b.add_theme_stylebox_override("normal", UiKit.box(UiKit.ASH, UiKit.GOLD) if is_picked else UiKit.panel_box())


func _pick(theme: String) -> void:
	if _picked:
		_frame(_cards[_picked], false)
	_picked = theme
	_frame(_cards[theme], true)
	_go.disabled = _is_short()
	_random.text = "확률만 올리기"
	_hint.text = _hint_for(theme)


func _hint_for(theme: String) -> String:
	return HINT % roundi(Waves.lean(theme) * 100.0)


func _is_short() -> bool:
	return SaveData.yame_dice <= 0


func _answer(theme: String) -> void:
	if theme and not SaveData.spend_dice():
		return
	# 이 화면을 먼저 닫아야 다음 화면의 일시정지가 유지된다.
	get_parent().remove_child(self)
	queue_free()
	answered.emit(theme, "" if theme else _picked)
