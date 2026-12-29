class_name EmberCard
extends PanelContainer
## 쌓인 불씨 규칙을 보여 주는 카드. 새로 붙은 것은 크게, 전부터 있던 것은 작게 적는다.

const WIDE := 300.0
const SHOWN := 5.0 ## 싸우는 동안 떠 있는 시간(초)
const SLIDE := 0.25


func _init(fresh: Array) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", UiKit.box(UiKit.COAL, UiKit.EMBER, true, Vector2(16, 12)))
	custom_minimum_size.x = WIDE
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 6)
	add_child(v)
	var all := Ember.counts()
	v.add_child(UiKit.title("불씨 %d" % all.values().reduce(func(sum, count): return sum + count, 0), 32, UiKit.EMBER))
	for id: String in fresh:
		v.add_child(UiKit.title(Ember.TEXTS[id], 32, UiKit.CREAM))
	for id: String in all:
		if id not in fresh or all[id] > 1:
			var line := UiKit.label(Ember.now_text(id), 24, UiKit.MUTED)
			line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			v.add_child(line)


## 화면 오른쪽에서 들어왔다가 잠시 뒤에 나간다.
func pass_by(at: Vector2) -> void:
	position = Vector2(1280, at.y)
	var tween := create_tween()
	tween.tween_property(self, "position:x", at.x, SLIDE).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_interval(SHOWN)
	tween.tween_property(self, "position:x", 1280.0, SLIDE).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_callback(queue_free)
