class_name CodexScreen
extends BookScreen
## 도감: 책 왼쪽의 책갈피로 갈래를 넘기고, 왼쪽 쪽에서 고르면 오른쪽 쪽에 설명이 펼쳐진다.
## 마주한 적이 있는 것만 적힌다. 보스의 기믹은 쓰러뜨려야 보인다. 조작과 패치노트는 처음부터 보인다.

const CHAPTERS := {"controls": "조작", "mob": "몹", "boss": "보스", "item": "아이템", "ill": "상태 이상", "patch": "패치노트"}
const PORTRAIT := Vector2(112, 88)
const CELL := 66

static var _chapter := "controls" ## 마지막으로 펼친 갈래

var _notes: VBoxContainer
var _marks := VBoxContainer.new()


## in_profile이면 프로필 창의 책갈피를 붙인다.
func _init(in_profile := false) -> void:
	_tab = "codex" if in_profile else ""


func _fill() -> void:
	_marks.add_theme_constant_override("separation", 8)
	_marks.position = Vector2(-112, 40)
	_book.add_child(_marks)
	_turn(_chapter)


## 갈래를 펼친다.
func _turn(chapter: String) -> void:
	_chapter = chapter
	for page: Control in [left, right, _marks]:
		for old in page.get_children():
			page.remove_child(old)
			old.queue_free()
	for id: String in CHAPTERS:
		_marks.add_child(mark(CHAPTERS[id], id == chapter, _turn.bind(id)))
	left.add_theme_constant_override("separation", 10)
	if chapter == "controls":
		TutorialScreen.write(self)
		return
	_heading(left, CHAPTERS[chapter])
	_notes = VBoxContainer.new()
	_notes.add_theme_constant_override("separation", 8)
	match chapter:
		"mob": _list(Codex.MOBS, 3, "마주한 몹", "몹을 만나면 여기에 적힙니다", _entry, _open_mob)
		"boss": _list(Codex.BOSSES, 3, "마주한 보스", "보스를 만나면 여기에 적힙니다", _entry, _open)
		"item": _list(Items.all(), 5, "발견한 아이템", "아이템을 발견하면 여기에 적힙니다", _item_entry, _open_item)
		"ill": _list(Codex.ILLS + Codex.POWERS, 1, "겪은 상태 이상", "전투에서 겪은 상태 이상이 여기에 적힙니다", _ill_entry, _open_ill)
		"patch": _list(PatchNotes.LIST, 1, "지금까지의 버전", "", _patch_entry, _open_patch)
	_scroll(right, _notes)


## 마주한 것만 늘어놓고 첫 번째 것을 펼친다. entry(항목, 묶음)는 버튼을 만들고 open(항목)은 오른쪽 쪽을 채운다.
func _list(all: Array, columns: int, title: String, empty: String, entry: Callable, open: Callable) -> void:
	var met := all.filter(func(one): return _chapter == "patch" or SaveData.has_met(_chapter, one.id))
	left.add_child(UiKit.label("%s %d" % [title, met.size()], 24, UiKit.FADED))
	if met.is_empty():
		_notes.add_child(_text(empty, UiKit.FADED))
		return
	var grid := GridContainer.new()
	grid.columns = columns
	grid.add_theme_constant_override("h_separation", 10 if columns < 5 else 6)
	grid.add_theme_constant_override("v_separation", 10 if columns < 5 else 6)
	_scroll(left, grid)
	var group := ButtonGroup.new()
	for one: Dictionary in met:
		var b: Button = entry.call(one)
		b.focus_mode = Control.FOCUS_NONE
		b.toggle_mode = true
		b.button_group = group
		b.pressed.connect(_show.bind(one, open))
		grid.add_child(b)
	grid.get_child(0).button_pressed = true
	_show(met[0], open)


func _show(one: Dictionary, open: Callable) -> void:
	for old in _notes.get_children():
		_notes.remove_child(old)
		old.queue_free()
	open.call(one)


func _choose_style(b: Button, fill: Color) -> void:
	UiKit.style_cell(b, fill)
	for state in ["pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(state, UiKit.box(fill, UiKit.GOLD, false, Vector2.ZERO, 4))


# --- 몹과 보스 ---

func _entry(boss: Dictionary) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(PORTRAIT.x, PORTRAIT.y + 40)
	_choose_style(b, UiKit.PAPER_SLOT)
	var face := TextureRect.new()
	face.texture = portrait(boss)
	face.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.size = PORTRAIT
	face.position.y = 4
	b.add_child(face)
	var called: String = boss.get("short", boss.name)
	var name_label := UiKit.label(called, 24, UiKit.INK)
	# 칸보다 긴 이름은 마지막 띄어쓰기에서 두 줄로 나눈다.
	if called.contains(" ") and UiKit.REGULAR.get_string_size(called, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x > PORTRAIT.x:
		name_label.text = " ".join(called.split(" ").slice(0, -1)) + "\n" + called.get_slice(" ", called.count(" "))
		b.custom_minimum_size.y += 28
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.position = Vector2(0, PORTRAIT.y + 6)
	name_label.size = Vector2(PORTRAIT.x, 30)
	b.add_child(name_label)
	return b


## 첫 장면에서 그림이 있는 부분만 잘라 두 배로 키운다.
static func portrait(boss: Dictionary) -> ImageTexture:
	var image: Image = boss.sheet.get_image()
	var wide := int(image.get_width() / float(boss.frames))
	image = image.get_region(Rect2i(0, 0, wide, image.get_height()))
	image = image.get_region(image.get_used_rect())
	# 얼굴이 보이도록 위쪽을 칸에 맞춰 자른다.
	var part := Vector2i(PORTRAIT / 2.0)
	var from := maxi(int((image.get_width() - part.x) / 2.0), 0)
	image = image.get_region(Rect2i(from, 0, mini(part.x, image.get_width()), mini(part.y, image.get_height())))
	image.resize(image.get_width() * 2, image.get_height() * 2, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(image)


func _open(boss: Dictionary) -> void:
	var wins := SaveData.wins(boss.id)
	_notes.add_child(UiKit.label(boss.name, 32, UiKit.INK, UiKit.BOLD))
	_notes.add_child(_text("%s 테마, 쓰러뜨린 횟수 %d" % [Waves.THEMES[boss.theme].name, wins], UiKit.FADED))
	if wins == 0:
		_notes.add_child(_text("쓰러뜨리면 기믹이 적힙니다"))
		return
	for way: Array in [["solo", "혼자"], ["party", "다인전"]]:
		var best := SaveData.best_time(boss.id, way[0])
		if best:
			var skin: String = best.get("skin", "")
			_notes.add_child(_text("가장 빠른 처치 (%s): %.1f초, WAVE %d, %s" % [way[1], best.time, best.wave, Skins.LIST[skin].name if Skins.LIST.has(skin) else "스킨 없음"], UiKit.FADED))
	if boss.has("mate"):
		_notes.add_child(_text("함께 나오는 사람: %s" % boss.mate, UiKit.INK, UiKit.BOLD))
		_notes.add_child(_text(boss.get("together", "둘이 번갈아 기술을 씁니다. 한 명이 쓰러져도 남은 한 명과 싸움이 이어지고, 둘 다 쓰러져야 웨이브가 끝납니다.")))
	for note: Array in boss.notes:
		_notes.add_child(_text(note[0], UiKit.INK, UiKit.BOLD))
		_notes.add_child(_text(note[1]))


func _open_mob(mob: Dictionary) -> void:
	_notes.add_child(UiKit.label(mob.name, 32, UiKit.INK, UiKit.BOLD))
	_notes.add_child(_text("%s 테마" % mob.theme, UiKit.FADED))
	for note: Array in mob.notes:
		_notes.add_child(_text(note[0], UiKit.INK, UiKit.BOLD))
		_notes.add_child(_text(note[1]))
	for grade: String in Codex.GRADES:
		var kind := "%s_%s" % [mob.id, grade]
		if not SaveData.has_met("mob", kind):
			continue
		var face := TextureRect.new()
		face.texture = portrait({"sheet": Seaborn.SHEETS[kind], "frames": mob.frames})
		face.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		face.custom_minimum_size = PORTRAIT
		var words := VBoxContainer.new()
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(_text(Codex.GRADES[grade][0], UiKit.INK, UiKit.BOLD))
		words.add_child(_text(Codex.GRADES[grade][1]))
		_notes.add_child(UiKit.row(12, [face, words]))


# --- 아이템 ---

func _item_entry(item: Dictionary) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(CELL, CELL)
	_choose_style(b, Items.fill(item))
	UiKit.cell_icon(b, Items.icon(item), Items.tint(item))
	return b


func _open_item(item: Dictionary) -> void:
	_notes.add_child(_text(item.name, UiKit.INK, UiKit.BOLD))
	_notes.add_child(_text(Items.GRADES[item.grade].name, UiKit.FADED))
	_notes.add_child(_text("%s, %s 테마" % [Items.SLOT_NAMES[item.slot], Waves.THEMES[Items.theme_of(item.id)].name], UiKit.FADED))
	_notes.add_child(_text(Items.full_text(item)))


# --- 상태 이상 ---

func _ill_entry(ill: Dictionary) -> Button:
	var b := Button.new()
	b.custom_minimum_size.y = 42
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_choose_style(b, UiKit.PAPER_SLOT)
	var line := UiKit.row(12, [UiKit.icon(ill.icon, 2), UiKit.label(ill.name, 24, UiKit.INK)])
	line.alignment = BoxContainer.ALIGNMENT_BEGIN
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 10)
	b.add_child(line)
	return b


## 몹의 머리 위에 뜨는 것과 같은 색의 점
func _dot(ill: Dictionary) -> ColorRect:
	var edge := ColorRect.new()
	edge.color = UiKit.NIGHT
	edge.custom_minimum_size = Vector2(18, 18)
	edge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dot := ColorRect.new()
	dot.color = ill.color
	dot.position = Vector2(3, 3)
	dot.size = Vector2(12, 12)
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edge.add_child(dot)
	return edge


func _open_ill(ill: Dictionary) -> void:
	var title := UiKit.label(ill.name, 32, UiKit.INK, UiKit.BOLD)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_notes.add_child(UiKit.row(14, [UiKit.icon(ill.icon, 5), title]))
	_notes.add_child(_text(("쌓이는 쪽: %s" if ill in Codex.POWERS else "걸리는 쪽: %s") % ill.on, UiKit.FADED))
	_notes.add_child(_text(ill.text))
	if ill.has("color"):
		_notes.add_child(UiKit.row(10, [_dot(ill), _text("적의 머리 위에 뜨는 점", UiKit.FADED)]))


# --- 패치노트 ---

func _patch_entry(patch: Dictionary) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(PAGE.x - 20, 40)
	_choose_style(b, UiKit.PAPER_SLOT)
	var words := UiKit.label("v%s  %s" % [patch.version, patch.title], 24, UiKit.INK)
	words.position = Vector2(12, 6)
	b.add_child(words)
	return b


func _open_patch(patch: Dictionary) -> void:
	_notes.add_child(UiKit.label("v" + patch.version, 32, UiKit.INK, UiKit.BOLD))
	_notes.add_child(_text(patch.date + ("  지금 버전" if patch.version == Updater.current_version() else ""), UiKit.FADED))
	_notes.add_child(_text(patch.title, UiKit.INK, UiKit.BOLD))
	for note: String in patch.notes:
		_notes.add_child(_text("- " + note))
