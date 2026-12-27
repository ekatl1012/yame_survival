class_name PersonPicker
extends Control
## RP 모드를 시작할 때 인물을 고르는 화면. 고른 뒤에는 모두 고를 때까지 기다리고, 첫 웨이브가 열리면 닫힌다.

const LOCK_TIME := 0.4 ## 방에서 누르던 손이 바로 카드를 고르지 않게 잠깐 기다린다.
const KEYS: Array[String] = ["attack", "skill_q", "skill_e", "skill_r"]

var _game: Game
var _player: Player
var _techs: Array[Dictionary] = [] ## 고를 인물이 있는 테크
var _tech := 0
var _tabs: Array[Button] = []
var _cards: Array[PersonCard] = []
var _index := 0
var _scroll := 0.0 ## 화면 가운데에 있는 카드의 번호. _index를 부드럽게 따라간다.
var _choosing := Control.new()
var _skills := HFlowContainer.new()
var _use: Button
const FEW := 4 ## 함께하는 사람이 이보다 많으면 작은 칸으로 보여 준다.

var _friends := GridContainer.new()
var _count := UiKit.label("", 24, UiKit.MUTED)
var _seen: Array = [] ## 지금 그려 놓은, 사람들이 고른 인물
var _is_ready := false
var _is_waiting := false


func _init(game: Game) -> void:
	_game = game
	_player = game.player


func _ready() -> void:
	UiKit.cover(self, 0.94)
	_techs.assign(Techs.LIST.filter(func(tech): return not RolePlay.people_of(tech).is_empty()))
	_choosing.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_choosing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_choosing)
	_place(UiKit.title("이번 판의 인물을 고르세요", 48, UiKit.GOLD), Rect2(0, 28, 1280, 60))
	var row := UiKit.row(8)
	for i in _techs.size():
		var tab := UiKit.button(_techs[i].name, _show_tech.bind(i), 0)
		tab.add_theme_font_size_override("font_size", 24) # 테크가 많아도 한 줄에 들어간다.
		tab.clip_text = true
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.size_flags_stretch_ratio = _techs[i].name.length() + 5 # 이름이 긴 테크는 그만큼 넓게
		tab.focus_mode = Control.FOCUS_NONE
		tab.custom_minimum_size.y = 48
		_tabs.append(tab)
		row.add_child(tab)
	_place(row, Rect2(16, 104, 1248, 48))
	_skills.alignment = FlowContainer.ALIGNMENT_CENTER
	_skills.add_theme_constant_override("h_separation", 26)
	_skills.add_theme_constant_override("v_separation", 8)
	_place(_skills, Rect2(60, 496, 1160, 150))
	_use = UiKit.button("고르기  Enter", _choose, 0, true)
	var menu := UiKit.button("메뉴  Esc", _game.open_pause)
	for b: Button in [_use, menu]:
		b.focus_mode = Control.FOCUS_NONE
	_place(UiKit.row(16, [_use, menu]), Rect2(0, 654, 1280, 56))
	for side in [-1, 1]:
		var arrow := UiKit.button("<" if side < 0 else ">", _move.bind(side))
		arrow.focus_mode = Control.FOCUS_NONE
		arrow.z_index = 1
		_place(arrow, Rect2(24 if side < 0 else 1280 - 84, SkillPicker.CARD_TOP + 120, 60, 66))
	_count.position = Vector2(28, 668)
	add_child(_count)
	_show_tech(0)
	_show_friends()
	get_tree().create_timer(LOCK_TIME).timeout.connect(func(): _is_ready = true)


func _place(c: Control, rect: Rect2) -> void:
	c.position = rect.position
	c.size = rect.size
	_choosing.add_child(c)


# --- 고르기 ---

func _show_tech(index: int, is_last := false) -> void:
	_tech = index
	for i in _tabs.size():
		_tabs[i].theme_type_variation = "PrimaryButton" if i == _tech else ""
	for card in _cards:
		card.queue_free()
	_cards.clear()
	for id in RolePlay.people_of(_techs[_tech]):
		var card := PersonCard.new(id, Skins.LIST[id].name, "별 %d개" % RolePlay.stars_of(id).size(), RolePlay.color(id))
		card.pressed.connect(_on_card.bind(_cards.size()))
		_choosing.add_child(card)
		_cards.append(card)
	_index = _cards.size() - 1 if is_last else 0
	_scroll = _index
	_arrange()
	_describe()


## 끝에서 더 넘기면 옆 테크로 이어진다.
func _move(step: int) -> void:
	if _index + step >= 0 and _index + step < _cards.size():
		_index += step
		_describe()
	else:
		_show_tech(posmod(_tech + step, _techs.size()), step < 0)


## 그 인물의 공격과 스킬을 칸의 순서대로 늘어놓는다.
func _describe() -> void:
	for old in _skills.get_children():
		_skills.remove_child(old)
		old.queue_free()
	var stars := RolePlay.skills_of(_cards[_index].id)
	for key: String in KEYS:
		for star in stars:
			if ("attack" if star.has("space") else star.key) == key:
				var info := Techs.skill_info(star)
				var one := UiKit.row(8, [UiKit.action_cap(key), UiKit.icon(Techs.icon(info.picture), 2), UiKit.label(info.name)])
				one.mouse_filter = Control.MOUSE_FILTER_PASS
				one.tooltip_text = UiKit.wrap(SaveData.key_text(Techs.describe(star)), 620.0)
				_skills.add_child(one)


func _on_card(i: int) -> void:
	if i == _index:
		_choose()
	else:
		_index = i
		_describe()


func _choose() -> void:
	if not _is_ready or _is_waiting:
		return
	_is_waiting = true
	var id := _cards[_index].id
	var blessed := RolePlay.become(_player, id)
	_choosing.visible = false
	_wait_together()
	if blessed.is_empty():
		_game.coop.arrive()
	for person in blessed: # 여신의 축복까지 골라야 준비가 끝난다.
		var favor := FavorPicker.new(_player, person)
		favor.tree_exited.connect(func():
			if is_inside_tree():
				_game.coop.arrive())
		add_child(favor)


# --- 기다리기 ---

func _wait_together() -> void:
	_count.visible = false
	var v := UiKit.centered(self, 30)
	v.add_child(UiKit.title("모두 고르면 시작합니다", 48, UiKit.GOLD))
	var is_many := Party.now.size() > FEW
	_friends.columns = FEW
	_friends.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for way in ["h_separation", "v_separation"]:
		_friends.add_theme_constant_override(way, 14 if is_many else 24)
	v.add_child(_friends)
	_seen = []


func _show_friends() -> void:
	var picks := Party.now.members.keys().map(func(id): return [id, RolePlay.pick_of(id)])
	if picks == _seen:
		return
	_seen = picks
	_count.text = "고른 사람 %d / %d" % [picks.filter(func(pick): return pick[1] != "").size(), picks.size()]
	if not _is_waiting:
		return
	for old in _friends.get_children():
		_friends.remove_child(old)
		old.queue_free()
	for pick: Array in picks:
		if picks.size() > FEW:
			_friends.add_child(_low_card(pick))
			continue
		var card := PersonCard.new(pick[1], Party.now.title(pick[0]), Skins.LIST[pick[1]].name if pick[1] else "고르는 중", Party.now.color(pick[0]))
		card.disabled = true
		_friends.add_child(card)


## 사람이 많을 때: 고른 인물과 이름만 담은 낮은 칸
func _low_card(pick: Array) -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(290, 124)
	panel.add_theme_stylebox_override("panel", UiKit.box(UiKit.NIGHT, Party.now.color(pick[0]), false, Vector2(10, 8)))
	var figure: Control = UiKit.icon(RolePlay.stand(pick[1]), 2) if pick[1] else UiKit.title("...", 48, Party.now.color(pick[0]))
	figure.custom_minimum_size = Vector2(100, 104)
	if figure is TextureRect: # 긴 무기는 칸에서 잘린다.
		figure.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		figure.clip_contents = true
	var words := VBoxContainer.new()
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for line: Array in [[Party.now.title(pick[0]), Party.now.color(pick[0])], [Skins.LIST[pick[1]].name if pick[1] else "고르는 중", UiKit.CREAM]]:
		var l := UiKit.label(line[0], 24, line[1])
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		words.add_child(l)
	panel.add_child(UiKit.row(10, [figure, words]))
	return panel


func _process(delta: float) -> void:
	if _game.wave > 0: # 시작했다. 고르는 동안 흐른 시간은 세지 않는다.
		_game.elapsed = 0.0
		queue_free()
		set_process(false)
		return
	_show_friends()
	if _is_waiting:
		visible = get_index() == get_parent().get_child_count() - 1 # 방장이 테마를 고르는 창에 자리를 비켜 준다.
		return
	_scroll = lerpf(_scroll, _index, minf(delta * 14.0, 1.0))
	_arrange()


## 가운데 카드만 밝고, 나머지는 어둡게 물러나 있다.
func _arrange() -> void:
	for i in _cards.size():
		var away := minf(absf(i - _scroll), 1.0)
		_cards[i].position = Vector2(640.0 - SkillCard.SIZE.x / 2.0 + (i - _scroll) * SkillPicker.STEP, SkillPicker.CARD_TOP + away * 15.0).round()
		_cards[i].modulate = Color.WHITE.lerp(Color(0.42, 0.4, 0.42), away)


func _input(event: InputEvent) -> void:
	if get_index() != get_parent().get_child_count() - 1: # 일시정지 창이 위에 떠 있다.
		return
	if event.is_action_pressed("pause"):
		_game.open_pause()
	elif _is_waiting:
		return
	elif event is InputEventMouseButton and event.pressed:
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
	elif event.is_action_pressed("move_up") or event.is_action_pressed("skill_q"):
		_show_tech(posmod(_tech - 1, _techs.size()))
	elif event.is_action_pressed("move_down") or event.is_action_pressed("skill_e"):
		_show_tech(posmod(_tech + 1, _techs.size()))
	elif event.is_action_pressed("ui_accept"):
		_choose()
	elif not event is InputEventKey:
		return
	get_viewport().set_input_as_handled()
