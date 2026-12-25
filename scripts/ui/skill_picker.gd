class_name SkillPicker
extends Control
## 한 칸에 놓을 스킬을 고르는 창. 카드를 좌우 화살표 키나 휠로 넘겨 보고 고른다.
## 멈춘 게임이나 프로필 창 위에 뜬다.

const STEP := 282.0 ## 카드 사이의 간격
const TEXT_WIDTH := 1160.0
const CARD_TOP := 176.0
const NAMES := {"skill_q": "Q", "skill_e": "E", "skill_r": "R", "attack": "SPACE"}

var _player: Player
var _key: String
var _cards: Array[SkillCard] = []
var _index := 0
var _scroll := 0.0 ## 화면 가운데에 있는 카드의 번호. _index를 부드럽게 따라간다.
var _text := UiKit.label("", 24)
var _use: Button
var _pages: Button ## 책갈피에 스킬을 꽂는 창을 연다.


func _init(player: Player, key: String) -> void:
	_player = player
	_key = key


func _ready() -> void:
	UiKit.cover(self, 0.85)
	_add_header()
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_place(_text, Rect2(0, 502, 1280, 148))
	_use = UiKit.button("고르기  Enter", _choose, 0, true)
	var close := UiKit.button(_close_text(), _close)
	_pages = UiKit.button("스킬 꽂기", func(): add_child(BookmarkPicker.new(_player)))
	var buttons := UiKit.row(16, [_use, _pages, close])
	for b: Button in [_use, _pages, close]:
		b.focus_mode = Control.FOCUS_NONE
	_place(buttons, Rect2(0, 654, 1280, 56))
	for side in [-1, 1]:
		var arrow := UiKit.button("<" if side < 0 else ">", _move.bind(side))
		arrow.focus_mode = Control.FOCUS_NONE
		arrow.z_index = 1
		_place(arrow, Rect2(24 if side < 0 else 1280 - 84, CARD_TOP + 120, 60, 66))
	_deal()


func _add_header() -> void:
	_place(UiKit.title("%s 스킬" % NAMES[_key], 48, UiKit.GOLD), Rect2(0, 72, 1280, 60))
	var left := UiKit.label("스킬 변경은 웨이브마다 한 번: %s" % ("지금 바꿀 수 있음" if _player.techs.switches > 0 else "다음 웨이브에 바꿀 수 있음"), 24, UiKit.MUTED)
	if _player.techs.is_loose:
		left.text = "스킬을 마음대로 바꿀 수 있음"
	left.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_place(left, Rect2(0, 132, 1280, 32))


## 그 칸의 카드들을 늘어놓는다.
func _deal() -> void:
	for card in _cards:
		card.queue_free()
	_cards.clear()
	_index = 0
	var stars := _stars()
	for i in stars.size():
		var card := _card(stars[i])
		card.pressed.connect(_on_card.bind(i))
		add_child(card)
		_cards.append(card)
		if _player.techs.is_chosen(stars[i]):
			_index = i
	_scroll = _index
	_move(0)
	_arrange()


## 쓸 수 있는 스킬을 앞에 모은다.
func _stars() -> Array[Dictionary]:
	var all := Techs.stars_for(_key)
	var stars := all.filter(_player.techs.is_open)
	stars.append_array(all.filter(func(star): return not _player.techs.is_open(star)))
	return stars


func _card(star: Dictionary) -> SkillCard:
	return SkillCard.new(_player, star)


func _close_text() -> String:
	return "닫기  Esc"


func _close() -> void:
	queue_free()


func _place(c: Control, rect: Rect2) -> void:
	c.position = rect.position
	c.size = rect.size
	add_child(c)


func _process(delta: float) -> void:
	_scroll = lerpf(_scroll, _index, minf(delta * 14.0, 1.0))
	_arrange()


## 가운데 카드만 밝고, 나머지는 어둡게 물러나 있다.
func _arrange() -> void:
	for i in _cards.size():
		var away := absf(i - _scroll)
		_cards[i].position = Vector2(640.0 - SkillCard.SIZE.x / 2.0 + (i - _scroll) * STEP, CARD_TOP + minf(away, 1.0) * 15.0).round()
		_cards[i].modulate = Color.WHITE.lerp(Color(0.42, 0.4, 0.42), minf(away, 1.0))


func _move(step: int) -> void:
	_index = clampi(_index + step, 0, _cards.size() - 1)
	var star := _cards[_index].star
	_text.text = "바라보는 방향을 벱니다. 흐트러지면 항상 이 공격이 나갑니다." if star.id == Techs.BASIC else UiKit.wrap(Techs.describe(star), TEXT_WIDTH)
	_use.disabled = not _player.techs.is_open(star) or not _player.techs.can_switch(star)
	_pages.visible = star.get("skill", "") == "bookmark" and _player.techs.is_open(star)
	if not _player.techs.is_open(star):
		_text.text += "\nTABLE에서 이 별을 열면 쓸 수 있습니다."


## 옆 카드를 누르면 그 카드로 넘어가고, 가운데 카드를 누르면 고른다.
func _on_card(i: int) -> void:
	if i == _index:
		_choose()
	else:
		_move(i - _index)


func _choose() -> void:
	var star := _cards[_index].star
	if _player.techs.is_open(star) and _player.techs.switch(star):
		queue_free()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_LEFT]:
			_move(-1)
		elif event.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_RIGHT]:
			_move(1)
		else:
			return
	elif event.is_action_pressed("move_left", true):
		_move(-1)
	elif event.is_action_pressed("move_right", true):
		_move(1)
	elif event.is_action_pressed("ui_accept"):
		_choose()
	elif event.is_action_pressed("pause") or event.is_action_pressed("profile"):
		_close()
	elif not event is InputEventKey:
		return
	get_viewport().set_input_as_handled()
