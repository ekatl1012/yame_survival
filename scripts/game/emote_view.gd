class_name EmoteView
extends CanvasLayer
## 머리 위의 이모지 말풍선과 ` 키로 여는 목록. 어둠과 HUD보다 위, 창보다 아래에 그린다.
## 보스를 만났을 때 스킨이 하는 말(BossTalk)도 같은 말풍선으로 띄운다.
## 다인전에서는 다른 사람의 것도 뜨고, 화면 밖에 있는 사람의 것은 그쪽을 가리키는 화살표 곁에 뜬다.

const PAPER := Color("e6cf9f")
const PAD := Vector2(12, 9)
const TEXT_SIZE := 24
const ICON_TIMES := 2
const ICON_GAP := 8.0
const TAIL := 12.0 ## 말풍선 꼬리의 길이
const TALK := -1
const TALK_WIDE := 400.0 ## 말이 이보다 길면 줄을 바꾼다.
const LINE_HIGH := 28.0
const MARGIN := 10.0 ## 화면 가장자리에서 떨어지는 거리
const LOCK := preload("res://assets/ui/lock.png")

var _game: Game
var _coop: Coop ## 다인전이 아니면 null
var _friends: FriendsView
var _bubbles := {} ## 번호 -> {slot, text, age, time}. 혼자면 번호는 0. slot이 TALK이면 그림 없이 말만 있다.
var _heard := {} ## 번호 -> 요즘 1초 동안 받은 시각들(밀리초)
var _wait := 0.0
var _drawn: Array[Rect2] = [] ## 이번에 그린 말풍선들
var _canvas := Node2D.new()
var _list: PanelContainer


func _init(game: Game) -> void:
	_game = game
	layer = 6


func _ready() -> void:
	_canvas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_canvas.draw.connect(_draw_bubbles)
	add_child(_canvas)


## 다인전의 소식을 받는다.
func join(coop: Coop, friends: FriendsView) -> void:
	_coop = coop
	_friends = friends
	coop.listen("emote", _on_heard)


func _process(delta: float) -> void:
	_wait = maxf(_wait - delta, 0.0)
	for id: int in _bubbles.keys():
		_bubbles[id].age += delta
		if _bubbles[id].age >= _bubbles[id].time or _who(id) == null:
			_bubbles.erase(id)
	if _list and not _can_speak():
		_close_list()
	_canvas.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not _can_speak():
		return
	if event.is_action_pressed("emotes"):
		get_viewport().set_input_as_handled()
		if _list:
			_close_list()
		else:
			_open_list()
		return
	var slot := Emotes.slot_of(event)
	if slot < 0:
		return
	get_viewport().set_input_as_handled()
	if Emotes.mine(slot) == "":
		_game.notice("커스터마이징에서 %s" % ("적을 수 있습니다" if SaveData.has_emote(slot) else "해금할 수 있습니다"))
	elif _wait <= 0.0:
		_say(slot)
		_close_list()


## 창이 떠 있지 않고, 살아 있거나 다인전에서 관전하는 중
func _can_speak() -> bool:
	if _game.has_screen():
		return false
	return not _coop.is_over if _coop else not _game.player.dead


func _say(slot: int) -> void:
	_wait = Balance.EMOTE_WAIT
	_show(Party.now.me() if _coop else 0, slot, Emotes.mine(slot))
	if _coop:
		Party.now.tell("emote", [slot, "" if Emotes.LIST.has(slot) else Emotes.mine(slot)])


func _show(id: int, slot: int, text: String) -> void:
	_bubbles[id] = {"slot": slot, "text": text, "age": 0.0, "time": Balance.EMOTE_TIME}


## 보스를 만났다. 할 말이 있는 스킨을 입은 사람마다 띄운다. 모두의 화면에서 따로 부르므로 보낼 것은 없다.
func meet(boss: String) -> void:
	var ids: Array = [Party.now.me()] + _coop.others.keys() if _coop else [0]
	for id: int in ids:
		var who := _who(id)
		if not is_instance_valid(who) or who.dead:
			continue
		var text := BossTalk.line(who.hero.own_costume(), boss)
		if text != "":
			_bubbles[id] = {"slot": TALK, "text": _wrap(text), "age": 0.0, "time": Balance.TALK_TIME + Balance.TALK_LETTER * text.length()}


static func _wide(text: String) -> float:
	return UiKit.REGULAR.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE).x


## TALK_WIDE를 넘으면 줄을 바꾸되, 끝줄만 짧지 않게 줄의 길이를 비슷하게 맞춘다.
static func _wrap(text: String) -> String:
	var most := UiKit.wrap(text, TALK_WIDE).count("\n")
	var width := _wide(text) / (most + 1)
	while UiKit.wrap(text, width).count("\n") > most:
		width += 8.0
	return UiKit.wrap(text, width)


## 다른 사람이 보냈다. 믿지 않고 다시 거르고, 너무 많이 오면 버린다.
func _on_heard(from: int, args: Array) -> void:
	if not _coop.others.has(from):
		return
	var now := Time.get_ticks_msec()
	var times: Array = _heard.get(from, []).filter(func(time): return now - time < 1000)
	_heard[from] = times
	if times.size() >= Balance.EMOTE_MOST:
		return
	times.append(now)
	var text := Emotes.read(args)
	if text != "":
		_show(from, args[0], text)


func _who(id: int) -> Player:
	return _coop.person(id) if _coop else _game.player


# --- 말풍선 ---

func _draw_bubbles() -> void:
	_drawn.clear()
	var to_screen := _game.get_viewport().get_canvas_transform()
	for id: int in _bubbles:
		var who := _who(id)
		if not is_instance_valid(who) or _game.player.riche.is_dark and not who.visible: # 리케의 야바위 동안 숨은 사람
			continue
		if _coop and _friends.arrows.has(id): # 화살표와 그 이름표를 가리지 않게 화면 안쪽으로 비켜 띄운다.
			var label: Vector2 = to_screen * (_friends.arrows[id] as Vector2)
			var is_high := label.y < _canvas.get_viewport_rect().size.y / 2.0
			_draw_bubble(_bubbles[id], label + Vector2(0, 14 if is_high else -30), is_high)
		else:
			var head := who.position + Vector2(0, -8.0 - who.hero.height())
			if Waves.play == "tail" and not _canvas.get_viewport_rect().has_point(to_screen * head): # 화면 밖에 있는 사람의 자리가 드러나지 않게 한다.
				continue
			_draw_bubble(_bubbles[id], to_screen * (head - Vector2(0, _game.honor_height(id))) + Vector2(0, -40 if _coop else 12), false) # 다인전에는 이름과 체력이 있다.


## tip은 꼬리의 끝. is_below면 꼬리 아래에 매달린다.
func _draw_bubble(bubble: Dictionary, tip: Vector2, is_below: bool) -> void:
	var icon: Texture2D = null if bubble.slot == TALK else UiKit.scaled(Emotes.icon(bubble.slot), ICON_TIMES)
	var lines: PackedStringArray = bubble.text.split("\n")
	var words := 0.0
	for line in lines:
		words = maxf(words, _wide(line))
	var wide := Vector2((icon.get_width() + ICON_GAP if icon else 0.0) + words, ICON_TIMES * Emotes.ICON + (lines.size() - 1) * LINE_HIGH) + PAD * 2.0 + Vector2(0, UiKit.PX)
	var view := _canvas.get_viewport_rect().size
	var from := tip + Vector2(-wide.x / 2.0, TAIL if is_below else -TAIL - wide.y)
	from = from.clamp(Vector2.ONE * MARGIN, view - wide - Vector2.ONE * MARGIN).round()
	for other in _drawn: # 겹치면 가까운 쪽 옆으로 비킨다.
		if Rect2(from, wide).grow(4.0).intersects(other):
			var is_left := from.x + wide.x / 2.0 < other.get_center().x and other.position.x - wide.x - 6.0 >= MARGIN
			from.x = other.position.x - wide.x - 6.0 if is_left or other.end.x + 6.0 + wide.x > view.x - MARGIN else other.end.x + 6.0
	_drawn.append(Rect2(from, wide))
	var foot := Vector2(clampf(tip.x, from.x + 24.0, from.x + wide.x - 24.0), from.y if is_below else from.y + wide.y).round()
	_canvas.draw_set_transform(foot, 0.0, Vector2.ONE * _scale(bubble.age, bubble.time))
	var at := from - foot
	_canvas.draw_style_box(UiKit.box(PAPER, UiKit.INK), Rect2(at, wide))
	_draw_tail(-1.0 if is_below else 1.0)
	if icon:
		_canvas.draw_texture(icon, (at + PAD).round())
	for i in lines.size():
		var left := icon.get_width() + ICON_GAP if icon else (words - _wide(lines[i])) / 2.0
		_canvas.draw_string(UiKit.REGULAR, (at + PAD + Vector2(left, 21 + i * LINE_HIGH)).round(), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE, UiKit.INK)
	_canvas.draw_set_transform(Vector2.ZERO)


## 말풍선 밑변 한가운데(0, 0)에서 뻗는 도트 꼬리
func _draw_tail(way: float) -> void:
	var px := float(UiKit.PX)
	for i in range(-1, 4):
		var half := (3 - i) * px
		var y := i * px * way - (px if way < 0.0 else 0.0)
		if i >= 0:
			_canvas.draw_rect(Rect2(-half - px, y, half * 2.0 + px * 2.0, px), UiKit.INK)
		if half > 0.0:
			_canvas.draw_rect(Rect2(-half, y, half * 2.0, px), PAPER.darkened(0.3) if i < 0 and way > 0.0 else PAPER)


## 살짝 튀며 나타나고, 끝에는 작아지며 사라진다.
static func _scale(age: float, time: float) -> float:
	var part := clampf(age / Balance.EMOTE_POP, 0.0, 1.0)
	if part < 1.0:
		return lerpf(0.4, 1.15, part / 0.6) if part < 0.6 else lerpf(1.15, 1.0, (part - 0.6) / 0.4)
	return clampf((time - age) / Balance.EMOTE_FADE, 0.0, 1.0)


# --- 목록 ---

func _open_list() -> void:
	_list = PanelContainer.new()
	_list.theme = UiKit.theme()
	_list.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_list.add_theme_stylebox_override("panel", UiKit.box(Color(UiKit.COAL, 0.85), Color("6b5443"), true, Vector2(14, 12)))
	var lines := VBoxContainer.new()
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_theme_constant_override("separation", 4)
	for slot in Emotes.ORDER:
		var text := Emotes.mine(slot)
		var is_open: bool = Emotes.LIST.has(slot) or SaveData.has_emote(slot)
		var words := UiKit.label(text if text else "커스터마이징에서 적기" if is_open else "커스터마이징에서 해금", 24, UiKit.CREAM if text else UiKit.MUTED)
		var picture := UiKit.icon(Emotes.icon(slot), 2) if is_open else UiKit.icon(LOCK, 1)
		picture.custom_minimum_size = Vector2.ONE * Emotes.ICON * 2
		var line := UiKit.row(8, [UiKit.keycap(str(slot)), picture, words])
		line.alignment = BoxContainer.ALIGNMENT_BEGIN
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lines.add_child(line)
	_list.add_child(lines)
	add_child(_list)
	_list.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_list.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_list.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_list.offset_right = -16
	_list.offset_bottom = -16


func _close_list() -> void:
	if _list:
		_list.queue_free()
		_list = null
