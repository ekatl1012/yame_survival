class_name StatScreen
extends Control
## 스탯 포인트 분배 창.

var _player: Player
var _points := UiKit.title("", 44, UiKit.GOLD)
var _rows := {}


func _init(player: Player) -> void:
	_player = player


func _ready() -> void:
	UiKit.cover(self, 0.82)
	var v := UiKit.centered(self)
	v.add_child(UiKit.row(20, [UiKit.title("스탯"), _points, UiKit.label("포인트 남음", 22, UiKit.MUTED, UiKit.BOLD)]))
	var panel := PanelContainer.new()
	v.add_child(panel)
	var grid := GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 22)
	grid.add_theme_constant_override("v_separation", 14)
	panel.add_child(grid)
	for stat in PlayerStats.ORDER:
		var gauge := Gauge.new(Vector2(220, 18), UiKit.GOLD)
		var value := UiKit.label("", 24, UiKit.CREAM, UiKit.BLACK)
		value.custom_minimum_size.x = 48
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var effect := UiKit.label("", 18, UiKit.MUTED)
		effect.custom_minimum_size.x = 290
		var one := UiKit.button("+1", _invest.bind(stat, 1), 76)
		var five := UiKit.button("+5", _invest.bind(stat, 5), 76)
		for c: Control in [UiKit.label(PlayerStats.NAMES[stat], 22, UiKit.CREAM, UiKit.BOLD), gauge, value, effect, one, five]:
			grid.add_child(c)
		_rows[stat] = {"gauge": gauge, "value": value, "effect": effect, "buttons": [one, five]}
	var close := UiKit.button("계속하기", queue_free, 240, true)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(close)
	_refresh()


func _invest(stat: String, amount: int) -> void:
	_player.change_stats(_player.stats.invest.bind(stat, amount))
	_refresh()


func _refresh() -> void:
	var s := _player.stats
	_points.text = str(s.points)
	var effects := {
		"vit": "최대 체력 %d" % roundi(s.max_hp()),
		"str": "기본 공격력 %.1f" % s.attack(),
		"agi": "이동속도 +%d%%, 시야 +%.1f%%" % [s.values.agi, s.values.agi * 0.5],
		"mag": "최대 MP %d" % roundi(s.max_mp()),
		"pro": "스킬 피해 +%.1f%%, 쿨타임 -%.1f%%" % [s.values.pro * 0.5, s.values.pro * 0.5],
	}
	for stat in _rows:
		var row: Dictionary = _rows[stat]
		row.value.text = str(s.values[stat])
		row.gauge.set_value(s.values[stat], PlayerStats.MAX_STAT)
		row.effect.text = effects[stat]
		for b: Button in row.buttons:
			b.disabled = s.points == 0 or s.values[stat] >= PlayerStats.MAX_STAT


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("stat_panel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		queue_free()
