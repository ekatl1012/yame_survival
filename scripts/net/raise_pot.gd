class_name RaisePot
extends CanvasLayer
## 협력전에서 쓰러진 동료를 운명점으로 일으킨다. 웨이브 사이에 살아 있는 사람들이 낼 만큼 적어 두고, 모두 합쳐 값이 차면 방장이 일으킨다.
## 운명점은 그때 빠지므로, 값이 차지 않거나 보스를 잡아 먼저 일어나면 아무도 쓰지 않는다.

const TOP := 8.0

var _coop: Coop
var _game: Game
var _hopes := {} ## 쓰러진 사람의 번호 -> {낸 사람의 번호: 운명점}
var _panel := PanelContainer.new()
var _line := UiKit.row(16)
var _drawn := [] ## 지금 그려 둔 것. 바뀔 때만 다시 그린다.


func _init(coop: Coop, game: Game) -> void:
	_coop = coop
	_game = game
	layer = 11 # 카드를 고르는 화면 위에도 보인다.
	coop.listen("raise_hope", _on_hope)
	coop.listen("raised", _on_raised)


func _ready() -> void:
	var root := Control.new()
	UiKit.cover(root)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_panel.add_theme_stylebox_override("panel", UiKit.box(Color(UiKit.COAL, 0.95), UiKit.GOLD, true, Vector2(14, 6)))
	_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.offset_top = -TOP
	_panel.offset_bottom = -TOP
	_panel.visible = false
	_panel.add_child(_line)
	root.add_child(_panel)


static func cost(wave: int) -> int:
	return int(Balance.RAISE_COST.x + Balance.RAISE_COST.y * (wave / 10))


## 웨이브와 웨이브 사이인지
func is_open() -> bool:
	return not _coop.is_over and Waves.play != "traitor" and _game.wave > 0 and not _game.is_fighting() and (Waves.trial == "" or _game.wave < Trials.LAST)


func fallen() -> Array:
	return Party.now.members.keys().filter(func(id): var who := _coop.person(id); return who != null and who.dead)


func gathered(id: int) -> int:
	return _hopes.get(id, {}).values().reduce(func(sum, part): return sum + part, 0)


## 내가 적어 둔 운명점. of가 0이면 모두 합친 것
func pledged(of := 0) -> int:
	return _hopes.keys().filter(func(id): return of in [0, id]).reduce(func(sum, id): return sum + _hopes[id].get(Party.now.me(), 0), 0)


## 낼 운명점을 고친다. 가진 것과 모자란 것보다 많이 적지 않는다.
func pledge(id: int, amount: int) -> void:
	var mine := pledged(id)
	var spare := _game.player.inventory.fate_points - pledged() + mine
	amount = clampi(amount, 0, mini(spare, cost(_game.wave) - gathered(id) + mine))
	if amount == mine or _game.player.dead:
		return
	Party.now.tell("raise_hope", [id, amount])
	_on_hope(Party.now.me(), [id, amount])


## 새로 들어온 사람에게 내가 적어 둔 것을 알린다.
func show_to(id: int) -> void:
	for down: int in _hopes:
		if pledged(down) > 0:
			Party.now.tell("raise_hope", [down, pledged(down)], id)


func forget(id: int) -> void:
	_hopes.erase(id)
	for parts: Dictionary in _hopes.values():
		parts.erase(id)


func _on_hope(from: int, args: Array) -> void:
	if args.size() != 2 or not args[0] is int or not args[1] is int or args[1] < 0 or not Party.now.members.has(from) or not Party.now.members.has(args[0]):
		return
	if not _hopes.has(args[0]):
		_hopes[args[0]] = {}
	_hopes[args[0]][from] = args[1]


## bill: 낸 사람의 번호 -> 빠지는 운명점
func _on_raised(from: int, args: Array) -> void:
	if from != 1 or args.size() != 2 or not args[1] is Dictionary:
		return
	var id: int = args[0]
	_hopes.erase(id)
	var bag := _game.player.inventory
	bag.fate_points = maxi(bag.fate_points - int(args[1].get(Party.now.me(), 0)), 0)
	if id == Party.now.me():
		if _game.player.dead:
			_game.revive()
			Party.now.tell("risen")
	elif _coop.others.has(id) and _coop.others[id].dead:
		_coop.others[id].rise()
		_game.watch(_coop.eye())
	_game.notice("모두의 운명점으로 %s 님이 일어났습니다" % Party.now.title(id))
	bag.changed.emit() # 바뀐 캐릭터를 다시 저장하게 한다.


func _process(_delta: float) -> void:
	var down := fallen()
	for id: int in _hopes.keys():
		if id not in down: # 보스를 잡아 먼저 일어났다.
			_hopes.erase(id)
	if not is_open() or down.is_empty():
		_panel.visible = false
		_drawn = []
		return
	if pledged() > _game.player.inventory.fate_points: # 적어 둔 뒤에 별을 열었다.
		for id: int in _hopes.keys():
			pledge(id, 0)
	if _coop.is_host():
		for id: int in down:
			if gathered(id) >= cost(_game.wave):
				var bill: Dictionary = _hopes[id].duplicate()
				Party.now.tell("raised", [id, bill])
				_on_raised(1, [id, bill])
				return
	var now := [down, _hopes.duplicate(true), _game.player.inventory.fate_points, _game.player.dead]
	if now != _drawn:
		_drawn = now
		_show(down)
	_panel.visible = true


## 카드 화면의 아래쪽 빈 곳에 들어가게 납작하게 놓는다.
func _show(down: Array) -> void:
	for old in _line.get_children():
		_line.remove_child(old)
		old.queue_free()
	var price := cost(_game.wave)
	_line.add_child(UiKit.label("운명점으로 일으키기" if _game.player.dead else "운명점으로 일으키기 (가진 것 %d)" % (_game.player.inventory.fate_points - pledged()), 24, UiKit.MUTED))
	var grid := GridContainer.new()
	grid.columns = 1 if down.size() == 1 else 2
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 4)
	_line.add_child(grid)
	for id: int in down:
		var who := UiKit.label(Party.now.title(id), 24, Party.now.color(id))
		who.custom_minimum_size.x = 110
		who.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		var count := UiKit.label("%d / %d" % [gathered(id), price], 24, UiKit.GOLD)
		count.custom_minimum_size.x = 76
		var line := UiKit.row(6, [who, count])
		if not _game.player.dead:
			line.add_child(_button("-1", pledged(id) > 0, func(): pledge(id, pledged(id) - 1)))
			line.add_child(_button("+1", _can_add(id), func(): pledge(id, pledged(id) + 1)))
			line.add_child(_button("채우기", _can_add(id), func(): pledge(id, price)))
		grid.add_child(line)
	_panel.reset_size()


func _can_add(id: int) -> bool:
	return gathered(id) < cost(_game.wave) and pledged() < _game.player.inventory.fate_points


func _button(text: String, is_on: bool, to_do: Callable) -> Button:
	var b := UiKit.button(text, to_do)
	b.theme_type_variation = "SmallButton"
	b.add_theme_font_override("font", UiKit.REGULAR)
	b.add_theme_font_size_override("font_size", 24)
	b.custom_minimum_size.y = 38
	b.focus_mode = Control.FOCUS_NONE # 카드를 고르던 키로 눌리지 않게 한다.
	b.disabled = not is_on
	return b
