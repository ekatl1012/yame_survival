class_name BookScreen
extends Control
## 펼친 책 모양의 창. 물려받은 쪽에서 left와 right 두 쪽을 채운다.

signal tab_picked(tab: String)

const BOOK := preload("res://assets/ui/paper_book.png")
const PAGE := Vector2(376, 500)
const TABS := {"profile": "프로필", "bag": "가방", "cards": "카드", "codex": "도감"}

var left := VBoxContainer.new()
var right := VBoxContainer.new()

var _book: TextureRect
var _tab := "" ## 지금 펼친 책갈피. 비어 있으면 책갈피를 두지 않는다.


func _ready() -> void:
	UiKit.cover(self, 0.3 if _tab != "" else 0.7)
	var book := UiKit.icon(BOOK)
	var size_now := BOOK.get_size() * UiKit.PX
	book.position = Vector2((1280 - size_now.x) / 2, (720 - size_now.y) / 2 + (52 if _tab != "" else 0)).round()
	add_child(book)
	left.position = Vector2(48, 40)
	right.position = Vector2(size_now.x - 48 - PAGE.x, 40)
	for page: VBoxContainer in [left, right]:
		page.custom_minimum_size = PAGE
		page.size = PAGE
		page.add_theme_constant_override("separation", 10)
		book.add_child(page)
	var close := UiKit.paper_button("X", queue_free, Vector2(38, 38))
	close.position = Vector2(size_now.x - 66, 24)
	close.tooltip_text = "닫기  Esc"
	book.add_child(close)
	if _tab != "":
		var tabs := bookmarks(_tab, tab_picked.emit)
		tabs.position = Vector2(size_now.x - 6, 40)
		book.add_child(tabs)
	_book = book
	_fill()


func _fill() -> void:
	pass


## 창 오른쪽에 세로로 꽂힌 책갈피. 누르면 pick(이름)을 부른다.
static func bookmarks(current: String, pick: Callable) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	for tab: String in TABS:
		var b := UiKit.paper_button(TABS[tab], pick.bind(tab), Vector2(92, 46))
		b.disabled = tab == current
		if b.disabled:
			b.add_theme_stylebox_override("disabled", UiKit.box(UiKit.GOLD, UiKit.INK, false, Vector2(7, 5), 2))
			b.add_theme_color_override("font_disabled_color", UiKit.INK)
		v.add_child(b)
	return v


## 책 왼쪽에 꽂는 갈래의 책갈피. 펼친 갈래는 금색이고 눌리지 않는다.
static func mark(text: String, is_open: bool, pick: Callable) -> Button:
	var b := UiKit.paper_button(text, pick, Vector2(118, 46))
	b.disabled = is_open
	if is_open:
		b.add_theme_stylebox_override("disabled", UiKit.box(UiKit.GOLD, UiKit.INK, false, Vector2(7, 5), 2))
		b.add_theme_color_override("font_disabled_color", UiKit.INK)
	return b


func _heading(page: VBoxContainer, text: String) -> void:
	page.add_child(UiKit.label(text, 32, UiKit.INK, UiKit.BOLD))
	var line := ColorRect.new()
	line.color = UiKit.FADED
	line.custom_minimum_size.y = UiKit.PX
	page.add_child(line)


## 쪽 너비에 맞춰 줄이 바뀌는 글
func _text(text: String, color := UiKit.INK, font: Font = UiKit.REGULAR) -> Label:
	var l := UiKit.label(SaveData.key_text(text), 24, color, font)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


## 넘치면 스크롤되는 세로 목록을 쪽에 넣는다.
func _scroll(page: VBoxContainer, content: Control) -> void:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)
	page.add_child(scroll)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or (_tab != "" and event.is_action_pressed("profile")):
		get_viewport().set_input_as_handled()
		queue_free()
