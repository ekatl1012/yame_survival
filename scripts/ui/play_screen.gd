class_name PlayScreen
extends CenterContainer
## 혼자 할 놀이를 고르는 화면. 놀이 하나가 가운데에 뜨고 좌우로 넘겨 본다.

signal saves_asked ## 일반전의 저장 칸을 연다.
signal left

const IDS: Array[String] = ["plain", "trial", "rush", "dawn", "fork", "camp", "practice"]
const NAMES := {"plain": "일반전", "trial": "시련", "practice": "연습장"}
const TEXTS := {
	"plain": "웨이브를 넘기며 어디까지 갈 수 있는지 도전합니다.\n테마와 보스는 10웨이브마다 바뀝니다",
	"trial": "잡아 본 보스가 훨씬 강해져 기다립니다.\n쓰러뜨리면 영구 보상과 YAME DICE를 받습니다",
	"rush": "잡아 본 보스를 무작위 순서로 이어서 상대합니다.\n뒤로 갈수록 강해집니다",
	"practice": "허수아비로 피해를 재거나 잡아 본 보스와 바로 싸웁니다.\n업적, 기록, 보상은 남지 않습니다",
}
const WIDE := 760.0 ## 가운데의 폭
const SIDE := 150.0 ## 옆 놀이의 이름이 놓이는 폭
const ART := Vector2(190, 78) ## 그림의 크기(도트). 세 배로 그린다.
const TALL := 470.0 ## 놀이마다 글의 양이 달라도 화살표가 움직이지 않게 잡아 둔 높이

static var _index := 0 ## 마지막에 보던 놀이

var _wheel: ModeWheel


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_show()


func _show(slide := 0) -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var id := IDS[_index]
	var middle := VBoxContainer.new()
	middle.add_theme_constant_override("separation", 14)
	middle.alignment = BoxContainer.ALIGNMENT_CENTER
	middle.custom_minimum_size = Vector2(WIDE, TALL)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UiKit.box(UiKit.COAL, UiKit.GOLD, true, Vector2(6, 6)))
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	frame.add_child(ModeArt.new(id, ART, 3))
	middle.add_child(frame)
	middle.add_child(UiKit.title(_name(id), 48))
	var text := UiKit.label(TEXTS[id] if TEXTS.has(id) else Modes.text(id))
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	middle.add_child(text)
	middle.add_child(UiKit.title(_best(id), 24, UiKit.GOLD))
	var saved := _saved(id)
	middle.add_child(UiKit.title("새로 시작하면 하던 판은 사라집니다" if not saved.is_empty() else "", 24, UiKit.MUTED))
	_wheel = ModeWheel.new(IDS.map(_name), _index, middle, _is_top, true, SIDE)
	_wheel.turned.connect(_turn)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.add_child(UiKit.title("플레이", 36, UiKit.MUTED))
	v.add_child(_wheel)
	add_child(v)
	var buttons := UiKit.row(16, [UiKit.button("뒤로", left.emit, 220)])
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	var start := UiKit.button("새로 시작" if id in Modes.TEXTS and not saved.is_empty() else "시작", _start.bind(id), 260, saved.is_empty())
	buttons.add_child(start)
	if not saved.is_empty():
		var reach := int(saved.get("mode", {}).get("clock", 0.0)) if id == "dawn" else int(saved.wave)
		start = UiKit.button("이어하기: %s" % Modes.reach_text(id, reach), _go.bind(id, true), 0, true)
		buttons.add_child(start)
	v.add_child(buttons)
	start.grab_focus()
	if slide:
		middle.modulate.a = 0.0
		middle.create_tween().tween_property(middle, "modulate:a", 1.0, 0.15)


## 이 화면 위에 다른 창이 떠 있지 않은지
func _is_top() -> bool:
	var page := get_parent()
	return page.get_index() == page.get_parent().get_child_count() - 1


func _turn(index: int) -> void:
	_index = index
	_show(1)


func _name(id: String) -> String:
	return NAMES[id] if NAMES.has(id) else Modes.NAMES[id]


func _best(id: String) -> String:
	match id:
		"plain": return "최고 기록 WAVE %d" % SaveData.best_wave if SaveData.best_wave > 0 else "아직 기록이 없습니다"
		"trial": return "깬 시련 %d / %d" % [Trials.LIST.filter(func(trial): return SaveData.trial_clears(trial.id) > 0).size(), Trials.LIST.size()]
		"rush": return "최고 기록 %d번째 보스" % SaveData.best_rush if SaveData.best_rush > 0 else "아직 기록이 없습니다"
		"practice": return ""
	return Modes.best_text(id)


func _start(id: String) -> void:
	match id:
		"plain": saves_asked.emit()
		"trial": _open(TrialScreen.new())
		"rush": _open(RushScreen.new())
		"practice": _open(PracticeScreen.new())
		_: _go(id, false)


## 창은 메뉴의 화면 위에 띄운다.
func _open(screen: Control) -> void:
	get_parent().get_parent().add_child(screen)


## 하던 판. 이어하기를 이 화면에서 바로 하는 놀이만 살핀다.
func _saved(id: String) -> Dictionary:
	if id not in Modes.TEXTS:
		return {}
	Waves.play = id
	var data := RunSave.peek(false)
	Waves.play = ""
	return data


func _go(id: String, is_resuming: bool) -> void:
	Waves.trial = ""
	Waves.play = id
	RunSave.is_resuming = is_resuming
	get_tree().change_scene_to_file("res://scenes/game.tscn")
