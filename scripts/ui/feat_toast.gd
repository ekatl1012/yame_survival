class_name FeatToast
extends CanvasLayer
## 업적을 이루면 오른쪽 위에 잠깐 뜨는 알림: 아이콘, 업적명, 과제 내용.
## SaveData 아래에 살아서 화면이 바뀌거나 게임이 멈춰도 이어진다.

const MARGIN := 16.0
const SLIDE_TIME := 0.35
const STAY_TIME := 4.0
const TEXT_WIDTH := 360.0

var _waiting: Array[Dictionary] = [] ## 앞의 알림이 끝나기를 기다리는 업적
var _card: Control


func _init() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS


func push(feat: Dictionary) -> void:
	_waiting.append(feat)
	if _card == null:
		_next()


func _next() -> void:
	if _waiting.is_empty():
		_card = null
		return
	_card = card(_waiting.pop_front())
	add_child(_card)
	var wide := _card.get_combined_minimum_size().x
	var edge := get_viewport().get_visible_rect().size.x
	_card.position = Vector2(edge, MARGIN)
	var tween := create_tween().set_ignore_time_scale()
	tween.tween_property(_card, "position:x", edge - wide - MARGIN, SLIDE_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_interval(STAY_TIME)
	tween.tween_property(_card, "position:x", edge, SLIDE_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_callback(func():
		_card.queue_free()
		_next())


## 업적 하나. 알림과 업적 탭이 함께 쓴다. 이루지 못했으면 흐리게 그린다.
static func card(feat: Dictionary, done := true, width := TEXT_WIDTH) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.theme = UiKit.theme()
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", UiKit.box(UiKit.COAL, UiKit.GOLD if done else UiKit.ASH, true, Vector2(16, 12)))
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 4)
	words.custom_minimum_size.x = width
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_child(UiKit.label(UiKit.wrap(Feats.title(feat), width), 24, UiKit.GOLD if done else UiKit.MUTED))
	words.add_child(UiKit.label(UiKit.wrap(feat.task if done or SaveData.knows_feat(feat) else "???", width), 24, UiKit.CREAM if done else UiKit.MUTED))
	var line := UiKit.row(14, [FeatIcon.new(feat, done), words])
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(line)
	return panel
