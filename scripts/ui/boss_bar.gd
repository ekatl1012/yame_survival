class_name BossBar
extends Control
## 보스 한 명의 이름, 체력 막대, 기믹의 상태.

var _icons: Dictionary ## Boss.status_icon()의 이름 -> 그림
var _icon_id := ""
var _title := UiKit.outlined(UiKit.label("", 24))
var _hp := Gauge.new(Vector2(100, 18), Color("b8323a"), true)
var _icon := TextureRect.new()
var _status := UiKit.outlined(UiKit.label("", 24, UiKit.CREAM, UiKit.BOLD))


func _init(icons: Dictionary) -> void:
	_icons = icons
	_icon = UiKit.icon(icons.values()[0], 2)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title.position.y = 4
	add_child(_title)
	_hp.position = Vector2(0, 34)
	add_child(_hp)
	var row := UiKit.row(6, [_icon, _status])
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
	var icon := "" if staggered or _status.text == "" else boss.status_icon()
	_icon.visible = icon != ""
	if icon != _icon_id and icon != "":
		_icon.texture = UiKit.scaled(_icons[icon], 2)
	_icon_id = icon
