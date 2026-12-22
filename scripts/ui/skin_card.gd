class_name SkinCard
extends CenterContainer
## 테크를 끝까지 열어 스킨을 얻었을 때 잠깐 뜨는 알림

const HOLD := 2.6


func _init(id: String) -> void:
	var panel := PanelContainer.new()
	add_child(panel)
	var text := VBoxContainer.new()
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	text.add_child(UiKit.label("스킨을 얻었습니다: %s" % Skins.LIST[id].name, 32, UiKit.GOLD, UiKit.BOLD))
	text.add_child(UiKit.label("메뉴의 커스터마이징에서 입을 수 있습니다", 24, UiKit.CREAM))
	panel.add_child(UiKit.row(24, [UiKit.icon(Skins.face(id), 3), text]))
	# 아래에 깔린 별을 가리킬 수 있게 한다.
	for part: Control in [self] + find_children("*", "Control", true, false):
		part.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	offset_bottom = -380.0 # 화면 위쪽 절반의 가운데
	modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.3)
	tween.tween_property(self, "modulate:a", 0.0, 0.5).set_delay(HOLD)
	tween.tween_callback(queue_free)
