class_name Hud
extends CanvasLayer

const LOCK := preload("res://assets/ui/lock.svg")
const PAUSE := preload("res://assets/ui/pause.svg")
const STATS := preload("res://assets/ui/stats.svg")
const SKULL := preload("res://assets/sprites/skull.png")
const HAMMER := preload("res://assets/ui/hammer.svg")
const SLASH := preload("res://assets/ui/slash.svg")

var _game: Game
var _root := Control.new()
var _level := UiKit.outlined(UiKit.label("", 32, UiKit.CREAM, UiKit.BLACK))
var _hp := Gauge.new(Vector2(300, 26), UiKit.HP, true)
var _mp := Gauge.new(Vector2(240, 16), UiKit.MP)
var _xp := Gauge.new(Vector2(240, 10), UiKit.GOLD)
var _hp_text := UiKit.outlined(UiKit.label("", 18, UiKit.CREAM, UiKit.BLACK), 4)
var _mp_text := UiKit.outlined(UiKit.label("", 16, UiKit.CREAM, UiKit.BOLD), 4)
var _wave := UiKit.outlined(UiKit.title("", 34), 10)
var _left := UiKit.outlined(UiKit.label("", 26, UiKit.CREAM, UiKit.BLACK))
var _clock := UiKit.outlined(UiKit.label("", 22, UiKit.CREAM, UiKit.BOLD))
var _stat_button: Button
var _pause_button: Button
var _banner := UiKit.outlined(UiKit.title("", 84, UiKit.GOLD), 20)
var _banner_sub := UiKit.outlined(UiKit.title("", 26), 10)
var _notice := UiKit.outlined(UiKit.title("", 24, UiKit.GOLD), 10)
var _banner_tween: Tween
var _notice_tween: Tween


func setup(game: Game) -> void:
	_game = game
	UiKit.cover(_root)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	# 왼쪽 위: 레벨, 강화 포인트, 체력, MP, 경험치
	# 강화 포인트는 평소에 숫자만 보이고 마우스를 올리면 이름이 나온다.
	var enhance := UiKit.row(8, [UiKit.icon(HAMMER, 26, UiKit.GOLD), UiKit.outlined(UiKit.label("0", 24, UiKit.CREAM, UiKit.BLACK))])
	enhance.mouse_filter = Control.MOUSE_FILTER_STOP
	enhance.tooltip_text = "강화 포인트"
	var top := UiKit.row(24, [_level, enhance])
	top.alignment = BoxContainer.ALIGNMENT_BEGIN
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(top, Rect2(32, 18, 300, 38))
	_hp.marks = Balance.STAGGER_HP_LINES # 체력이 이 선 아래로 내려가면 흐트러진다.
	_place(_hp, Rect2(34, 64, 300, 26))
	_place(_mp, Rect2(30, 99, 240, 16))
	_place(_xp, Rect2(27, 124, 240, 10))
	_hp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_mp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_place(_hp_text, Rect2(38, 65, 284, 24))
	_place(_mp_text, Rect2(34, 96, 224, 22))

	# 가운데 위: 웨이브
	_place(_wave, Rect2(440, 16, 400, 42))
	var gap := Control.new()
	gap.custom_minimum_size.x = 16
	var skull := UiKit.icon(SKULL, 36)
	skull.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var info := UiKit.row(8, [skull, _left, gap, _clock])
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(info, Rect2(440, 56, 400, 38))

	# 오른쪽 위: 버튼
	_stat_button = _hud_button("스탯", STATS, "C", _game.open_stats)
	_pause_button = _hud_button("", PAUSE, "Esc", _game.open_pause)
	var buttons := UiKit.row(20, [_stat_button, _pause_button])
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(buttons, Rect2(820, 24, 432, 56))

	# 가운데 아래: 스킬 칸
	for i in 4:
		_slot(["Q", "E", "R", "Space"][i], Vector2(462 + i * 92, 610), i < 3)

	_place(_banner, Rect2(0, 108, 1280, 104))
	_place(_banner_sub, Rect2(0, 210, 1280, 34))
	_place(_notice, Rect2(0, 562, 1280, 32))


func _process(_delta: float) -> void:
	var p := _game.player
	var s := p.stats
	_level.text = "Lv.%d" % s.level
	_xp.set_value(s.xp, Balance.xp_to_next(s.level))
	_hp.set_value(p.hp, s.max_hp())
	_mp.set_value(p.mp, s.max_mp())
	_hp_text.text = "%d / %d" % [ceili(p.hp), roundi(s.max_hp())]
	_mp_text.text = "MP %d" % floori(p.mp)
	_wave.text = "WAVE %d" % _game.wave
	_left.text = str(_game.to_spawn + _game.enemies.size())
	_clock.text = UiKit.clock(int(_game.elapsed))
	var ready := s.can_invest()
	_stat_button.text = "스탯 +%d" % s.points if ready else "스탯"
	_stat_button.theme_type_variation = "PrimaryButton" if ready else ""


func banner(text: String, sub := "") -> void:
	_banner.text = text
	_banner_sub.text = sub
	if _banner_tween:
		_banner_tween.kill()
	_banner_tween = _fade([_banner, _banner_sub], 1.0)


func notice(text: String) -> void:
	_notice.text = text
	if _notice_tween:
		_notice_tween.kill()
	_notice_tween = _fade([_notice], 1.6)


func _fade(labels: Array, hold: float) -> Tween:
	var tween := create_tween().set_parallel()
	for l: Label in labels:
		l.modulate.a = 1.0
		tween.tween_property(l, "modulate:a", 0.0, 0.3).set_delay(hold)
	return tween


func _place(c: Control, rect: Rect2) -> void:
	c.position = rect.position
	c.size = rect.size
	_root.add_child(c)


## 버튼 아래쪽에 단축키 이름표를 붙인다.
func _hud_button(text: String, icon: Texture2D, key: String, action: Callable) -> Button:
	var b := UiKit.button(text, func(): action.call())
	b.icon = icon
	b.focus_mode = Control.FOCUS_NONE
	var cap := UiKit.keycap(key)
	b.add_child(cap)
	cap.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE)
	cap.position.y += 14
	return b


func _slot(key: String, at: Vector2, locked: bool) -> void:
	var die := DieFace.new(76)
	die.fill = Color(UiKit.COAL, 0.92) if locked else UiKit.GOLD
	_place(die, Rect2(at, Vector2(76, 76)))
	var icon := UiKit.icon(LOCK if locked else SLASH, 34, Color(UiKit.MUTED, 0.7) if locked else UiKit.NIGHT)
	_place(icon, Rect2(at + Vector2(21, 17), Vector2(34, 34)))
	var holder := CenterContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(UiKit.keycap(key))
	_place(holder, Rect2(at + Vector2(0, 62), Vector2(76, 26)))
