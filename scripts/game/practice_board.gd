class_name PracticeBoard
extends Control
## 연습장에서 1초당 피해를 보여주는 판. 처음 때린 때부터 센다.

const RECENT := 5.0 ## 요즘의 피해로 치는 시간(초)
const TICK := 0.25
const SKILLS := 4
const WIDE := 330.0

var _game: Game
var _panel := PanelContainer.new()
var _now := UiKit.label("", 32, UiKit.GOLD, UiKit.BOLD)
var _all := UiKit.label("", 24)
var _list := UiKit.label("", 24, UiKit.MUTED)
var _marks: Array[Vector2] = [] ## (때, 그때까지 준 피해)
var _began := -1.0 ## 처음 때린 때. 아직이면 음수
var _wait := 0.0


func _init(game: Game) -> void:
	_game = game


func _ready() -> void:
	UiKit.cover(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_theme_stylebox_override("panel", UiKit.box(Color(UiKit.COAL, 0.9), Color("6b5443"), true, Vector2(16, 10)))
	_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_panel.offset_right = -16
	_panel.offset_left = -16
	_panel.custom_minimum_size.x = WIDE
	add_child(_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	_panel.add_child(v)
	v.add_child(UiKit.label("1초당 피해 (최근 %d초)" % int(RECENT), 24, UiKit.MUTED))
	for line: Label in [_now, _all, _list]:
		v.add_child(line)
	var again := UiKit.button("다시 재기", clear)
	again.theme_type_variation = "SmallButton"
	again.add_theme_font_override("font", UiKit.REGULAR)
	again.add_theme_font_size_override("font_size", 24)
	again.custom_minimum_size.y = 38
	again.focus_mode = Control.FOCUS_NONE # SPACE로 눌리지 않게 한다.
	v.add_child(again)
	_show()


func clear() -> void:
	_game.tally.dealt.clear()
	_marks.clear()
	_began = -1.0
	_show()


func _process(delta: float) -> void:
	if get_tree().paused or not _game.is_fighting():
		return
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = TICK
	var sum := _game.tally.total()
	if _began < 0.0:
		if sum <= 0.0:
			return
		_began = _game.elapsed - TICK
		_marks.append(Vector2(_began, 0.0))
	_marks.append(Vector2(_game.elapsed, sum))
	while _marks.size() > 2 and _marks[1].x <= _game.elapsed - RECENT:
		_marks.remove_at(0)
	_show()


## 최근 RECENT초의 1초당 피해
func recent() -> float:
	if _marks.size() < 2:
		return 0.0
	return (_marks[-1].y - _marks[0].y) / maxf(_marks[-1].x - _marks[0].x, 1.0)


## 처음 때린 때부터의 1초당 피해
func average() -> float:
	return _game.tally.total() / maxf(_game.elapsed - _began, 1.0) if _began >= 0.0 else 0.0


func _show() -> void:
	_now.text = Tally.short(recent())
	_all.text = "평균 %s\n모두 %s (%d초)" % [Tally.short(average()), Tally.short(_game.tally.total()), roundi(_game.elapsed - _began) if _began >= 0.0 else 0]
	var lines := Tally.ranked(_game.tally.dealt).slice(0, SKILLS).map(func(one): return "%s %d%%" % [one[0], roundi(one[2] * 100.0)])
	_list.text = "\n".join(lines) if lines else "때리면 재기 시작합니다"
	_panel.reset_size()
