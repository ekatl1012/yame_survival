class_name TrialOffer
extends Control
## 보통 플레이의 보스전에서 가끔 뜨는, 그 보스의 시련에 도전할지 묻는 경고 화면. 가장자리가 붉게 맥박 친다.

signal answered(is_taken: bool)

const WARN := preload("res://assets/ui/offer_warn.png")
const LEAVE := preload("res://assets/ui/offer_leave.png")
const ENTER := preload("res://assets/ui/offer_enter.png")
const RED := Color("f03428")
const DEEP := Color("b8281e")
const PANEL := Vector2(900, 440)
const GLOW_STEP := 10.0 ## 붉은 빛은 이 굵기의 띠를 겹쳐 도트처럼 보이게 한다.
const GLOW_BANDS := 9
const BUTTON := Vector2(220, 64)
const FACE_PX := 11 ## 뒤에 비치는 얼굴의 도트 하나의 크기
const FACE_COLOR := Color(1.0, 0.5, 0.42, 0.15)
const QUEEN_FACE := Rect2(32, 38, 36, 36)

var _trial: Dictionary
var _is_mine := true ## 내가 정하는지. 다인전에서는 방장이 정한다.
var _glow := Control.new()
var _clock := 0.0


func _init(trial: Dictionary, is_mine := true) -> void:
	_trial = trial
	_is_mine = is_mine


func _ready() -> void:
	UiKit.cover(self, 0.9)
	_glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glow.draw.connect(_draw_glow)
	add_child(_glow)
	var v := UiKit.centered(self)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = PANEL
	panel.add_theme_stylebox_override("panel", UiKit.box(Color("140c0a"), Color("4a2a20"), true, Vector2(28, 28)))
	panel.clip_contents = true
	v.add_child(panel)
	panel.add_child(_faces())
	var words := VBoxContainer.new()
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", 16)
	panel.add_child(words)
	words.add_child(_line())
	words.add_child(UiKit.row(28, [_sign(), UiKit.title(_trial.name, 48, RED), _sign()]))
	words.add_child(_line())
	words.add_child(_gap(12))
	for grade: int in Items.hidden_grades(_trial.theme):
		words.add_child(_prize(grade))
	words.add_child(_gap(20))
	var leave := _button("이탈", LEAVE, false)
	if _is_mine:
		words.add_child(UiKit.row(24, [leave, _button("입장", ENTER, true)]))
	else:
		words.add_child(UiKit.title("방장이 정하는 중", 36))
	var note := UiKit.label("*이탈 시 정상 보스전으로 진행됩니다.", 24, DEEP)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.add_child(note)
	if not _is_mine:
		leave.queue_free()
		return
	leave.grab_focus() # 누르던 키로 덜컥 도전하지 않게 한다.


func _process(delta: float) -> void:
	_clock += delta
	_glow.queue_redraw()


func _draw_glow() -> void:
	var beat := 0.75 + 0.25 * sin(_clock * 3.0)
	for i in GLOW_BANDS:
		var fade := 1.0 - i / float(GLOW_BANDS)
		var rect := Rect2(Vector2.ZERO, size).grow(-GLOW_STEP * (i + 0.5))
		_glow.draw_rect(rect, Color(RED, 0.75 * fade * fade * beat), false, GLOW_STEP)


## 글자 뒤에 아주 옅게 비치는 보스의 얼굴. 누가 나올지 귀띔한다.
func _faces() -> Control:
	var faces := UiKit.row(60)
	faces.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for id: String in _trial.bosses.split("+"):
		faces.add_child(UiKit.icon(_queen_face() if id == "queen" else Skins.face(id), FACE_PX, FACE_COLOR))
	return faces


func _queen_face() -> AtlasTexture:
	var face := AtlasTexture.new()
	face.atlas = preload("res://assets/sprites/queen.png")
	face.region = QUEEN_FACE
	return face


func _sign() -> TextureRect:
	return UiKit.icon(WARN, 3, RED)


func _line() -> ColorRect:
	var line := ColorRect.new()
	line.color = Color(RED, 0.45)
	line.custom_minimum_size.y = 3
	return line


func _gap(height: float) -> Control:
	var gap := Control.new()
	gap.custom_minimum_size.y = height
	return gap


## 그 등급이 나올 확률과, 나올 수 있는 아이템의 이름들
func _prize(grade: int) -> HBoxContainer:
	var chance := UiKit.label("* 클리어 시 %d%% 확률로" % Items.hidden_chance(_trial.theme, grade), 24, RED)
	chance.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var items: Array = Items.THEMES[_trial.theme].filter(func(item): return item.grade == grade)
	var names := HFlowContainer.new() # 이름 한가운데에서 줄이 바뀌지 않게 하나씩 놓는다.
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.add_theme_constant_override("h_separation", 0)
	for i in items.size():
		names.add_child(UiKit.label(items[i].name + (", " if i < items.size() - 1 else ""), 24, Items.GRADES[grade].color))
	if items.size() > 1:
		names.add_child(UiKit.label(" 중 하나", 24, RED))
	var row := UiKit.row(12, [chance, names])
	row.alignment = BoxContainer.ALIGNMENT_BEGIN
	return row


func _button(text: String, texture: Texture2D, is_taken: bool) -> Button:
	var b := UiKit.button(text, _answer.bind(is_taken), 0, is_taken)
	b.custom_minimum_size = BUTTON
	b.icon = UiKit.scaled(texture, UiKit.PX)
	b.add_theme_constant_override("h_separation", 14)
	return b


func _answer(is_taken: bool) -> void:
	tree_exited.connect(func(): answered.emit(is_taken))
	queue_free()
