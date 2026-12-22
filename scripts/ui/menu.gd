class_name Menu
extends Node2D
## 메인 메뉴: 캐릭터 전적 보기 / 플레이 / 커스터마이징

const SCENE_ZOOM := 7.0
const LOGO := preload("res://assets/ui/logo_light.svg")
const PART_NAMES := {"hair": "머리색", "skin": "피부색", "eyes": "눈동자색"}

var _ui := Control.new()
var _page: Control
var _camp := Node2D.new()
var _hero := HeroSprite.new()


func _ready() -> void:
	# 밤의 들판에 모닥불을 피워 두고, 캐릭터가 곁에 서 있는다.
	var ground := Ground.new()
	ground.scale = Vector2.ONE * SCENE_ZOOM
	ground.modulate = Color(0.34, 0.3, 0.32)
	add_child(ground)
	_camp.position = Vector2(960, 590)
	add_child(_camp)
	_camp.add_child(Campfire.new(SCENE_ZOOM))
	_hero.scale = Vector2.ONE * SCENE_ZOOM
	_hero.position = Vector2(-190, 6)
	_camp.add_child(_hero)
	_hero.set_look(SaveData.look)
	var layer := CanvasLayer.new()
	add_child(layer)
	UiKit.cover(_ui)
	layer.add_child(_ui)
	_show_main()


func _process(delta: float) -> void:
	_hero.animate(Vector2.RIGHT, false, delta)


## 하위 화면에서는 배경을 어둡게 해서 내용이 잘 보이게 한다.
func _new_page(dim := 0.86) -> Control:
	if _page:
		_page.queue_free()
	_page = Control.new()
	_ui.add_child(_page)
	UiKit.cover(_page, dim)
	return _page


func _show_main() -> void:
	_hero.set_look(SaveData.look)
	var page := _new_page(0.0)
	var logo := UiKit.icon(LOGO, 0)
	logo.position = Vector2(84, 62)
	logo.size = Vector2(170, 264)
	page.add_child(logo)
	var name_top := UiKit.label("YAME", 118, UiKit.CREAM, UiKit.BLACK)
	name_top.position = Vector2(284, 92)
	page.add_child(name_top)
	var name_bottom := UiKit.label("SURVIVAL", 66, UiKit.GOLD, UiKit.BLACK)
	name_bottom.position = Vector2(288, 212)
	page.add_child(name_bottom)

	var v := VBoxContainer.new()
	v.position = Vector2(100, 376)
	v.add_theme_constant_override("separation", 16)
	page.add_child(v)
	var play := UiKit.button("플레이", func(): get_tree().change_scene_to_file("res://scenes/game.tscn"), 360, true)
	play.custom_minimum_size.y = 76
	play.add_theme_font_size_override("font_size", 32)
	play.add_theme_font_override("font", UiKit.BLACK)
	v.add_child(play)
	v.add_child(UiKit.button("캐릭터 전적 보기", _show_records, 360))
	v.add_child(UiKit.button("커스터마이징", _show_customize, 360))
	play.grab_focus()

	var version := UiKit.label("BETA " + Updater.current_version(), 16, UiKit.MUTED)
	version.position = Vector2(100, 672)
	page.add_child(version)


func _show_customize() -> void:
	var v := UiKit.centered(_new_page())
	v.add_child(UiKit.title("커스터마이징"))
	var panel := PanelContainer.new()
	v.add_child(panel)
	var view := HeroView.new(SaveData.look, 11)
	var turn := UiKit.button("돌려 보기", func():
		view.facing = {Vector2.DOWN: Vector2.RIGHT, Vector2.RIGHT: Vector2.UP, Vector2.UP: Vector2.LEFT, Vector2.LEFT: Vector2.DOWN}[view.facing], 200)
	turn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 16)
	left.add_child(view)
	left.add_child(turn)
	var colors := VBoxContainer.new()
	colors.alignment = BoxContainer.ALIGNMENT_CENTER
	colors.add_theme_constant_override("separation", 14)
	panel.add_child(UiKit.row(48, [left, colors]))
	for part in PART_NAMES:
		colors.add_child(UiKit.label(PART_NAMES[part], 22, UiKit.CREAM, UiKit.BOLD))
		var palette := GridContainer.new()
		palette.columns = 6
		palette.add_theme_constant_override("h_separation", 10)
		palette.add_theme_constant_override("v_separation", 8)
		colors.add_child(palette)
		var group := ButtonGroup.new()
		for color: String in SaveData.PALETTES[part]:
			palette.add_child(_swatch(part, color, group, view))
	var back := UiKit.button("완료", _show_main, 240, true)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(back)
	back.grab_focus()


func _swatch(part: String, color: String, group: ButtonGroup, view: HeroView) -> Button:
	var b := Button.new()
	b.toggle_mode = true
	b.button_group = group
	b.custom_minimum_size = Vector2(64, 40)
	b.button_pressed = SaveData.look[part] == color
	var fill := Color(color)
	b.add_theme_stylebox_override("normal", UiKit.box(fill, 9, UiKit.SLANT))
	b.add_theme_stylebox_override("hover", UiKit.box(fill.lightened(0.15), 9, UiKit.SLANT))
	for state in ["pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(state, UiKit.box(fill, 9, UiKit.SLANT, UiKit.GOLD, 5))
	b.pressed.connect(func():
		SaveData.set_look(part, color)
		view.hero.set_look(SaveData.look))
	return b


func _show_records() -> void:
	var v := UiKit.centered(_new_page())
	v.add_child(UiKit.title("캐릭터 전적"))
	var back := UiKit.button("뒤로", _show_main, 240)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if SaveData.records.is_empty():
		v.add_child(UiKit.title("아직 저장한 프로필이 없습니다", 24, UiKit.CREAM))
		v.add_child(UiKit.title("쓰러진 뒤 캐릭터 프로필에서 저장하면 여기에 모입니다", 20, UiKit.MUTED))
	else:
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size = Vector2(290, 400)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.follow_focus = true
		var margin := MarginContainer.new()
		margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for side in ["left", "right", "top", "bottom"]:
			margin.add_theme_constant_override("margin_" + side, 14)
		scroll.add_child(margin)
		var list := VBoxContainer.new()
		list.add_theme_constant_override("separation", 14)
		margin.add_child(list)
		var holder := VBoxContainer.new()
		holder.custom_minimum_size = Vector2(720, 400)
		v.add_child(UiKit.row(20, [scroll, holder]))
		var show_record := func(index: int):
			for old in holder.get_children():
				old.queue_free()
			holder.add_child(ProfilePanel.new(SaveData.records[index]))
		var group := ButtonGroup.new()
		for i in SaveData.records.size():
			var r: Dictionary = SaveData.records[i]
			var b := UiKit.button("WAVE %d   레벨 %d\n%s" % [int(r.get("wave", 1)), int(r.get("level", 1)), str(r.get("date", ""))], show_record.bind(i))
			b.add_theme_font_size_override("font_size", 18)
			b.toggle_mode = true
			b.button_group = group
			b.button_pressed = i == 0
			list.add_child(b)
		show_record.call(0)
	v.add_child(back)
	back.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_show_main()
