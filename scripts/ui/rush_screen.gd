class_name RushScreen
extends Control
## 연속 보스전을 시작하는 화면. 만나게 될 보스는 얼굴이 보이고, 아직 못 잡아 본 보스는 그림자만 보인다.

const COLUMNS := 7
const LIST_HEIGHT := 400.0


func _ready() -> void:
	UiKit.cover(self, 0.92)
	var beaten := Rush.beaten()
	var v := UiKit.centered(self, 14)
	v.add_child(UiKit.title("연속 보스전", 36))
	v.add_child(UiKit.title("잡아 본 보스를 무작위 순서로 이어서 상대합니다. 뒤로 갈수록 강해집니다", 24, UiKit.MUTED))
	v.add_child(UiKit.title("만날 보스 %d   최고 기록 %d" % [beaten.size(), SaveData.best_rush], 24, UiKit.GOLD))
	var grid := HFlowContainer.new()
	grid.alignment = FlowContainer.ALIGNMENT_CENTER
	grid.custom_minimum_size.x = COLUMNS * 172
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	for theme: String in Waves.THEMES:
		for kind: String in Waves.THEMES[theme].bosses:
			grid.add_child(_card(kind, [theme, kind] in beaten))
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.custom_minimum_size = Vector2(grid.custom_minimum_size.x + 16, LIST_HEIGHT)
	scroll.add_child(grid)
	v.add_child(scroll)
	var back := UiKit.button("뒤로", queue_free, 240)
	var buttons := UiKit.row(16, [back])
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(buttons)
	var saved := _saved()
	var start := UiKit.button("새로 시작", _start.bind(false), 240, saved.is_empty())
	start.disabled = beaten.is_empty()
	buttons.add_child(start)
	if not saved.is_empty():
		buttons.add_child(UiKit.button("이어하기: %d번째 보스" % (Rush.index(saved.wave) + 1), _start.bind(true), 0, true))
		v.add_child(UiKit.title("새로 시작하면 하던 판은 사라집니다", 24, UiKit.MUTED))
	elif beaten.is_empty():
		v.add_child(UiKit.title("일반전에서 보스를 하나라도 잡으면 열립니다", 24, UiKit.MUTED))
	back.grab_focus()


func _saved() -> Dictionary:
	Waves.play = "rush"
	var data := RunSave.peek(false)
	Waves.play = ""
	return data


func _card(kind: String, is_open: bool) -> PanelContainer:
	var card := PanelContainer.new()
	var faces := UiKit.row(4, TrialScreen.faces({"bosses": kind}, is_open))
	faces.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(faces)
	return card


func _start(is_resuming: bool) -> void:
	Waves.trial = ""
	Waves.play = "rush"
	RunSave.is_resuming = is_resuming
	get_tree().change_scene_to_file("res://scenes/game.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		queue_free()
