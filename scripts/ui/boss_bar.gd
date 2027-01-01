class_name BossBar
extends Control
## 보스 한 명의 이름, 체력 막대, 기믹의 상태.

const PIP := Vector2(22, 14) ## 칸 하나의 너비(틈까지)와 높이

var _icons: Dictionary ## Boss.status_icon()의 이름 -> 그림
var _icon_id := ""
var _title := UiKit.outlined(UiKit.label("", 24))
var _hp := Gauge.new(Vector2(100, 18), Color("b8323a"), true)
var _icon := TextureRect.new()
var _pips := Control.new() ## 갈증처럼 칸으로 세는 것
var _count := Vector2i.ZERO
var _pip_color := Color("c81e34")
var _status := UiKit.outlined(UiKit.label("", 24, UiKit.CREAM, UiKit.BOLD))


func _init(icons: Dictionary) -> void:
	_icons = icons
	_icon = UiKit.icon(icons.values()[0], 2)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title.position.y = 4
	add_child(_title)
	_hp.position = Vector2(0, 34)
	add_child(_hp)
	_pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pips.draw.connect(_draw_pips)
	var row := UiKit.row(6, [_icon, _pips, _status])
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.position = Vector2(0, 58)
	add_child(row)


func show_boss(boss: Boss, width: float) -> void:
	_title.text = boss.title
	_hp.custom_minimum_size.x = width
	_hp.paint(boss.bar_color)
	_hp.set_value(boss.hp, boss.max_hp)
	var staggered := boss.stagger_left() > 0.0
	_status.text = "흐트러짐 %.1f" % boss.stagger_left() if staggered else boss.status()
	var count := Vector2i.ZERO if staggered else boss.pips()
	_pip_color = boss.pip_color()
	if count != _count:
		_count = count
		_pips.queue_redraw()
	_pips.visible = count.y > 0
	_pips.custom_minimum_size = Vector2(count.y * PIP.x, 30)
	var icon := "" if staggered or _status.text == "" and count.y == 0 else boss.status_icon()
	_icon.visible = icon != ""
	if icon != _icon_id and icon != "":
		_icon.texture = UiKit.scaled(_icons[icon], 2)
	_icon_id = icon


func _draw_pips() -> void:
	for i in _count.y:
		var box := Rect2(i * PIP.x, 8, PIP.x - 4, PIP.y)
		_pips.draw_rect(box, UiKit.INK)
		_pips.draw_rect(box.grow(-2), _pip_color if i < _count.x else Color("3a2228"))
		if i < _count.x:
			_pips.draw_rect(Rect2(box.position + Vector2(2, 2), Vector2(box.size.x - 4, 2)), _pip_color.lightened(0.28))
