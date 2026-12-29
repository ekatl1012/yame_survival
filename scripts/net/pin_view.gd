class_name PinView
extends Node2D
## 다인전에서 클릭한 자리에 뜨는 핀. 같은 팀에게 함께 보이고, 화면 밖이면 그쪽을 가리키는 화살촉으로 뜬다. 어둠 위에 그린다.

const TIP := 9.0 ## 화살촉의 길이
const DROP := 14.0 ## 핀이 내려오는 높이

var _coop: Coop
var _game: Game
var _pins := {} ## 번호 -> {at, age}. 한 사람에 하나
var _heard := {} ## 번호 -> 요즘 1초 동안 받은 시각들(밀리초)
var _wait := 0.0


func _init(coop: Coop, game: Game) -> void:
	_coop = coop
	_game = game
	coop.listen("pin", _on_heard)


func _process(delta: float) -> void:
	_wait = maxf(_wait - delta, 0.0)
	for id: int in _pins.keys():
		_pins[id].age += delta
		if _pins[id].age >= Balance.PIN_TIME or not Party.now.members.has(id):
			_pins.erase(id)
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or _wait > 0.0 or _coop.is_over or _game.has_screen():
		return
	var mates := _mates()
	if mates.is_empty():
		return
	get_viewport().set_input_as_handled()
	_wait = Balance.PIN_WAIT
	var at: Vector2 = _game.get_viewport().get_canvas_transform().affine_inverse() * event.position
	_put(Party.now.me(), at)
	for id: int in mates:
		Party.now.tell("pin", [at], id)


func _mates() -> Array:
	return Party.now.others().filter(func(id): return not Party.now.are_foes(Party.now.me(), id))


## 다른 사람이 찍었다. 믿지 않고 다시 거르고, 너무 많이 오면 버린다.
func _on_heard(from: int, args: Array) -> void:
	if args.size() != 1 or not args[0] is Vector2 or not args[0].is_finite() or from not in _mates():
		return
	var now := Time.get_ticks_msec()
	_heard[from] = _heard.get(from, []).filter(func(time): return now - time < 1000)
	if _heard[from].size() < Balance.PIN_MOST:
		_heard[from].append(now)
		_put(from, args[0])


func _put(id: int, at: Vector2) -> void:
	_pins[id] = {"at": at, "age": 0.0}


func pins() -> Dictionary:
	return _pins


func _draw() -> void:
	var center := _game.screen_center()
	var half := get_viewport_rect().size / 2.0 / Balance.BASE_ZOOM - Vector2.ONE * FriendsView.EDGE
	for id: int in _pins:
		var pin: Dictionary = _pins[id]
		var color := Color(Party.now.color(id), clampf((Balance.PIN_TIME - pin.age) / Balance.PIN_FADE, 0.0, 1.0))
		var gap: Vector2 = pin.at - center
		if absf(gap.x) > half.x + 20.0 or absf(gap.y) > half.y + 20.0:
			_draw_way(center + FriendsView._to_edge(gap, half), gap.angle(), color)
		else:
			_draw_pin(pin.at.round(), pin.age, color)


## 바닥에 퍼지는 고리와, 위에서 떨어져 꽂히는 핀
func _draw_pin(at: Vector2, age: float, color: Color) -> void:
	var dark := Color(UiKit.NIGHT, color.a)
	var beat := fmod(age, 1.0)
	var wide := roundf(4.0 + beat * 14.0)
	draw_set_transform(at, 0.0, Vector2(1.0, 0.5))
	draw_arc(Vector2.ZERO, wide, 0.0, TAU, 24, Color(color, color.a * (1.0 - beat)), 2.0)
	draw_set_transform(at + Vector2(0, -roundf(DROP * pow(maxf(1.0 - age / 0.18, 0.0), 2.0))))
	draw_colored_polygon(PackedVector2Array([Vector2(0, 2), Vector2(-7, -10), Vector2(-7, -17), Vector2(-4, -20), Vector2(4, -20), Vector2(7, -17), Vector2(7, -10)]), dark)
	draw_colored_polygon(PackedVector2Array([Vector2(0, -1), Vector2(-5, -10), Vector2(-5, -16), Vector2(-3, -18), Vector2(3, -18), Vector2(5, -16), Vector2(5, -10)]), color)
	draw_rect(Rect2(-2, -15, 4, 4), dark)
	draw_set_transform(Vector2.ZERO)


func _draw_way(at: Vector2, angle: float, color: Color) -> void:
	var beat := 1.0 + 0.2 * sin(Time.get_ticks_msec() / 110.0)
	draw_set_transform(at.round(), angle, Vector2.ONE * beat)
	draw_colored_polygon(PackedVector2Array([Vector2(TIP + 3, 0), Vector2(0, -9), Vector2(-9, 0), Vector2(0, 9)]), Color(UiKit.NIGHT, color.a))
	draw_colored_polygon(PackedVector2Array([Vector2(TIP, 0), Vector2(0, -6), Vector2(-6, 0), Vector2(0, 6)]), color)
	draw_set_transform(Vector2.ZERO)
