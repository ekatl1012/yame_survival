class_name FireButton
extends Button
## 메인 메뉴 구석의 모닥불 버튼. 누르면 모닥불 창이 뜨고, 손님이 남긴 YAME DICE를 받아 아래에 알린다.

const SHEET := preload("res://assets/sprites/campfire.png")
const CELL := Vector2(40, 44)
const SIZE := Vector2(190, 60)
const MARGIN := 24.0
const NEWS_WIDTH := 600.0
const CHECK := 5.0 ## 손님이 남긴 것이 있는지 살피는 간격(초)

var _news := UiKit.outlined(UiKit.label("", 24, UiKit.GOLD))


func _init() -> void:
	var picture := AtlasTexture.new()
	picture.atlas = SHEET
	picture.region = Rect2(Vector2.ZERO, CELL)
	icon = picture
	text = "모닥불"
	focus_mode = Control.FOCUS_NONE
	add_theme_font_size_override("font_size", 32)
	custom_minimum_size = SIZE
	position = Vector2(1280 - SIZE.x - MARGIN, MARGIN)
	_news.custom_minimum_size.x = NEWS_WIDTH
	_news.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_news.position = Vector2(SIZE.x - NEWS_WIDTH, SIZE.y + 10)
	add_child(_news)


func _ready() -> void:
	var timer := Timer.new()
	timer.wait_time = CHECK
	timer.autostart = true
	timer.timeout.connect(_collect)
	add_child(timer)
	DesktopFire.renew()
	DesktopFire.write_guests()
	_collect()


func _collect() -> void:
	var count := DesktopFire.collect()
	if count > 0:
		_news.text = "모닥불 손님이 YAME DICE %d개를 남겼습니다" % count
