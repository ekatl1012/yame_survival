class_name TrialScreen
extends Control
## 시련을 고르는 화면. 아직 쓰러뜨리지 못한 보스의 시련은 그림자만 보이고 고를 수 없다.

signal picked(id: String) ## 다인전의 방에서 시련을 골랐다. 이 신호를 받는 곳이 있으면 바로 시작하지 않는다.

const CARD := Vector2(236, 230)
const COLUMNS := 5
const GAP := 12
const LIST_HEIGHT := 516.0 ## 두 줄이 다 보이고 셋째 줄이 조금 걸친다.
const FACE := Vector2(88, 68)


var _grid := HFlowContainer.new()
var _tiers: Array[Button] = []
var _note := UiKit.title("", 24, UiKit.MUTED)


func _ready() -> void:
	UiKit.cover(self, 0.92)
	var v := UiKit.centered(self, 12)
	var top := UiKit.row(10, [UiKit.title("시련", 36), UiKit.icon(UiKit.YAME_DICE, 1), UiKit.title("%d개" % SaveData.yame_dice, 24, UiKit.GOLD)])
	for at in range(1, Trials.TIERS + 1):
		var b := UiKit.button("%d단계" % at, _pick_tier.bind(at), 110)
		b.custom_minimum_size.y = 44
		b.add_theme_font_size_override("font_size", 24)
		_tiers.append(b)
		top.add_child(b)
	v.add_child(top)
	v.add_child(_note)
	var grid := _grid
	grid.alignment = FlowContainer.ALIGNMENT_CENTER
	grid.custom_minimum_size.x = COLUMNS * CARD.x + (COLUMNS - 1) * GAP
	grid.add_theme_constant_override("h_separation", GAP)
	grid.add_theme_constant_override("v_separation", GAP)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.custom_minimum_size = Vector2(grid.custom_minimum_size.x + 16, LIST_HEIGHT)
	scroll.add_child(grid)
	v.add_child(scroll)
	_pick_tier(Trials.tier)
	var back := UiKit.button("뒤로", queue_free, 240)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var saved := RunSave.peek(true) if picked.get_connections().is_empty() else {}
	if saved.is_empty():
		v.add_child(back)
	else:
		var resume := UiKit.button("이어하기: %s WAVE %d" % [Trials.title(Trials.find(saved.trial), int(saved.get("tier", 1))), saved.wave], func():
			RunSave.is_resuming = true
			_start(saved.trial), 0, true)
		v.add_child(UiKit.row(16, [back, resume]))
		v.add_child(UiKit.title("새로 도전하면 하던 시련은 사라집니다", 24, UiKit.MUTED))
	back.grab_focus()


## 고른 단계로 카드를 새로 놓는다.
func _pick_tier(at: int) -> void:
	Trials.tier = at
	for i in _tiers.size():
		_tiers[i].theme_type_variation = "PrimaryButton" if i == at - 1 else ""
	_note.text = "보스를 깰 때마다 영구 보상과 YAME DICE 1개. 잠긴 시련은 그 보스를 잡으면 열림" if at == 1 else "%d단계는 더 어렵지만 깨면 %d번 깬 것으로 치고 YAME DICE도 %d개. %d단계를 깨면 열림" % [at, at, at, at - 1]
	for old in _grid.get_children():
		_grid.remove_child(old)
		old.queue_free()
	for trial in Trials.LIST:
		_grid.add_child(_card(trial))


func _card(trial: Dictionary) -> Button:
	var is_open := Trials.is_open(trial, Trials.tier)
	var is_met := Trials.is_open(trial)
	var b := UiKit.button("", _start.bind(trial.id))
	b.custom_minimum_size = CARD
	b.disabled = not is_open
	b.add_theme_stylebox_override("normal", UiKit.panel_box())
	b.add_theme_stylebox_override("disabled", UiKit.panel_box())
	b.add_theme_stylebox_override("hover", UiKit.box(UiKit.ASH, UiKit.GOLD))
	b.add_theme_stylebox_override("pressed", UiKit.box(UiKit.NIGHT, UiKit.EMBER, false))
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 5)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 3)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	v.add_child(UiKit.title(trial.name, 32, UiKit.CREAM if is_open else UiKit.MUTED))
	var shown := UiKit.row(8, faces(trial, is_met))
	shown.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(shown)
	v.add_child(_text(Trials.reward_text(trial), UiKit.GOLD if is_open else UiKit.MUTED))
	var state := "%d번 깸" % SaveData.trial_clears(trial.id) if is_open else "잠김" if not is_met else "%d단계를 깨면 열림" % (Trials.tier - 1)
	v.add_child(_text("%s / %s" % [state, Trials.most_text(trial)] if is_open or not is_met else state, UiKit.MUTED))
	for child: Control in v.get_children() + shown.get_children():
		child.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b


## 그 시련에 나오는 보스들의 얼굴
static func faces(trial: Dictionary, is_open := true) -> Array:
	var list := []
	for boss: Dictionary in Codex.BOSSES:
		if boss.id in trial.bosses.split("+"):
			var face := TextureRect.new()
			face.texture = CodexScreen.portrait(boss)
			face.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			face.custom_minimum_size = FACE
			face.clip_contents = true
			face.modulate = Color.WHITE if is_open else Color(0.0, 0.0, 0.0, 0.7)
			list.append(face)
	return list


func _text(text: String, color: Color) -> Label:
	var l := UiKit.label(text, 24, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _start(id: String) -> void:
	if not picked.get_connections().is_empty():
		picked.emit(id)
		queue_free()
		return
	Waves.trial = id
	Waves.play = ""
	get_tree().change_scene_to_file("res://scenes/game.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		queue_free()
