class_name Hud
extends CanvasLayer

const LOCK := preload("res://assets/ui/lock.png")
const PAUSE := preload("res://assets/ui/pause.png")
const STATS := preload("res://assets/ui/stats.png")
const SKULL := preload("res://assets/sprites/skull.png")
const HAMMER := preload("res://assets/ui/hammer.png")
const BAG := preload("res://assets/ui/bag.png")
const SLASH := preload("res://assets/ui/slash.png")

var _game: Game
var _root := Control.new()
var _level := UiKit.outlined(UiKit.label("", 36, UiKit.CREAM, UiKit.BOLD))
var _hp := Gauge.new(Vector2(300, 24), UiKit.HP, true)
var _mp := Gauge.new(Vector2(240, 18), UiKit.MP)
var _xp := Gauge.new(Vector2(240, 9), UiKit.GOLD)
var _hp_text := UiKit.outlined(UiKit.label("", 20))
var _mp_text := UiKit.outlined(UiKit.label("", 20))
var _wave := UiKit.outlined(UiKit.title("", 34))
var _left := UiKit.outlined(UiKit.label("", 24, UiKit.CREAM, UiKit.BOLD))
var _clock := UiKit.outlined(UiKit.label("", 24, UiKit.CREAM, UiKit.BOLD))
var _enhance := UiKit.outlined(UiKit.label("0", 24, UiKit.CREAM, UiKit.BOLD))
var _toasts := VBoxContainer.new()
var _stat_button: Button
var _banner := UiKit.outlined(UiKit.title("", 84, UiKit.GOLD))
var _banner_sub := UiKit.outlined(UiKit.title("", 26))
var _notice := UiKit.outlined(UiKit.title("", 24, UiKit.GOLD))
var _banner_tween: Tween
var _notice_tween: Tween


func setup(game: Game) -> void:
	_game = game
	UiKit.cover(_root)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	# 왼쪽 위: 레벨, 강화 포인트, 체력, MP, 경험치
	# 강화 포인트는 평소에 숫자만 보이고 마우스를 올리면 이름이 나온다.
	var enhance := UiKit.row(8, [UiKit.icon(HAMMER, 2, UiKit.GOLD), _enhance])
	enhance.mouse_filter = Control.MOUSE_FILTER_STOP
	enhance.tooltip_text = "강화 포인트"
	var top := UiKit.row(24, [_level, enhance])
	top.alignment = BoxContainer.ALIGNMENT_BEGIN
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(top, Rect2(32, 18, 300, 38))
	_hp.marks = Balance.STAGGER_HP_LINES # 체력이 이 선 아래로 내려가면 흐트러진다.
	_place(_hp, Rect2(33, 66, 300, 24))
	_place(_mp, Rect2(33, 99, 240, 18))
	_place(_xp, Rect2(33, 126, 240, 9))
	_place(_hp_text, Rect2(346, 66, 200, 24))
	_place(_mp_text, Rect2(286, 96, 200, 24))

	# 가운데 위: 웨이브
	_place(_wave, Rect2(440, 16, 400, 42))
	var gap := Control.new()
	gap.custom_minimum_size.x = 16
	var skull := UiKit.icon(SKULL, 2)
	var info := UiKit.row(8, [skull, _left, gap, _clock])
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(info, Rect2(440, 56, 400, 38))

	# 오른쪽 위: 작은 아이콘 버튼. 이름과 단축키는 마우스를 올리면 나온다.
	_stat_button = _hud_button(STATS, "스탯  C", _game.open_stats)
	var buttons := UiKit.row(8, [
		_hud_button(BAG, "가방  I", _game.open_bag),
		_stat_button,
		_hud_button(PAUSE, "일시정지  Esc", _game.open_pause),
	])
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(buttons, Rect2(1052, 20, 200, 38))
	_toasts.alignment = BoxContainer.ALIGNMENT_BEGIN
	_toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toasts.add_theme_constant_override("separation", 8)
	_place(_toasts, Rect2(912, 76, 340, 300))

	# 가운데 아래: 스킬 칸
	for i in 4:
		_slot(["Q", "E", "R", "Space"][i], Vector2(503 + i * 72, 632), i < 3)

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
	_mp_text.text = "%d / %d" % [floori(p.mp), roundi(s.max_mp())]
	_wave.text = "WAVE %d" % _game.wave
	_left.text = str(_game.to_spawn + _game.enemies.size())
	_clock.text = UiKit.clock(int(_game.elapsed))
	_enhance.text = str(p.inventory.enhance_points)
	var ready := s.can_invest()
	_stat_button.text = "+%d" % s.points if ready else ""
	_stat_button.icon = null if ready else UiKit.scaled(STATS, 2)
	_stat_button.theme_type_variation = "SmallPrimaryButton" if ready else "SmallButton"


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


## 아이템을 얻었을 때 오른쪽에 잠깐 알린다.
func item_toast(item: Dictionary) -> void:
	var toast := PanelContainer.new()
	toast.size_flags_horizontal = Control.SIZE_SHRINK_END
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast.add_theme_stylebox_override("panel", ItemLabel.background(item))
	toast.add_child(ItemLabel.new(item))
	_toasts.add_child(toast)
	var tween := toast.create_tween()
	tween.tween_property(toast, "modulate:a", 0.0, 0.3).set_delay(2.5)
	tween.tween_callback(toast.queue_free)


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


func _hud_button(icon: Texture2D, hint: String, action: Callable) -> Button:
	var b := UiKit.button("", func(): action.call())
	b.theme_type_variation = "SmallButton"
	b.icon = UiKit.scaled(icon, 2)
	b.tooltip_text = hint
	b.focus_mode = Control.FOCUS_NONE
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size = Vector2(38, 38)
	b.add_theme_font_override("font", UiKit.SMALL)
	b.add_theme_font_size_override("font_size", 20)
	return b


func _slot(key: String, at: Vector2, locked: bool) -> void:
	var slot := Panel.new()
	slot.add_theme_stylebox_override("panel", UiKit.box(UiKit.COAL if locked else UiKit.GOLD))
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(slot, Rect2(at, Vector2(60, 60)))
	var icon := UiKit.icon(LOCK if locked else SLASH, 2, Color("8a7a66") if locked else UiKit.NIGHT)
	_place(icon, Rect2(at + Vector2(0, -4), Vector2(60, 60)))
	var holder := CenterContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(UiKit.keycap(key))
	_place(holder, Rect2(at + Vector2(-10, 48), Vector2(80, 28)))
