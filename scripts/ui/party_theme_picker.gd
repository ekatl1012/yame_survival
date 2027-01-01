class_name PartyThemePicker
extends ThemePicker
## 다인전의 테마 고르기. 누가 어디를 추천하고 누가 YAME DICE를 내는지 모두에게 보이고, 방장이 확정한다.

const CHIP := Vector2(18, 10)
const LOCK_TIME := 0.4 ## 앞의 창에서 누르던 손이 바로 정하지 않게 잠깐 기다린다.
const LINE_WIDTH := 480

var _pot: ThemePot
var _is_paying := false
var _clock := 0.0
var _chips := {} ## 테마 -> 추천한 사람의 색을 놓는 줄
var _people := GridContainer.new()
var _pay: Button


func _init(pot: ThemePot) -> void:
	_pot = pot
	_card_size.y = 134.0 # 테마가 세 줄이고 사람이 여덟이어도 아래의 버튼까지 들어간다.
	_view.y = 40.0


func _ready() -> void:
	UiKit.cover(self, 0.9)
	var v := UiKit.centered(self, 14)
	_hint = UiKit.title("다음 테마를 고를까요?", 36)
	v.add_child(_hint)
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	v.add_child(grid)
	for theme: String in Waves.THEMES:
		_cards[theme] = _card(theme)
		grid.add_child(_cards[theme])
		_chips[theme] = UiKit.row(4)
		_chips[theme].position = Vector2(10, 10)
		_chips[theme].mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cards[theme].add_child(_chips[theme])
	_people.columns = 2
	_people.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(_people)
	_pay = UiKit.button("", _toggle_pay, 330)
	var buttons := UiKit.row(16, [_pay])
	if Party.now.is_host:
		_random = UiKit.button("무작위로 가기", func(): _settle(""), 260)
		_go = UiKit.button("이 테마로 확정", func(): _settle(_picked), 300, true)
		buttons.add_child(_random)
		buttons.add_child(_go)
	else:
		buttons.add_child(UiKit.title("확정은 방장이 합니다", 24, UiKit.MUTED))
	for b in buttons.get_children():
		b.focus_mode = Control.FOCUS_NONE
	v.add_child(buttons)
	_pot.changed.connect(_refresh)
	_refresh()


func _process(delta: float) -> void:
	_clock += delta


func _pick(theme: String) -> void:
	if _picked:
		_frame(_cards[_picked], false)
	_picked = theme
	_frame(_cards[theme], true)
	_pot.wish(_picked, _is_paying)


func _toggle_pay() -> void:
	_is_paying = not _is_paying and SaveData.yame_dice > 0
	_pot.wish(_picked, _is_paying)


func _settle(theme: String) -> void:
	if _clock >= LOCK_TIME:
		_pot.settle(theme)


func _refresh() -> void:
	for theme: String in _chips:
		for old in _chips[theme].get_children():
			old.queue_free()
	for old in _people.get_children():
		_people.remove_child(old)
		old.queue_free()
	for id: int in Party.now.members:
		var theme: String = _pot.wishes.get(id, "")
		if theme:
			var chip := ColorRect.new()
			chip.color = Party.now.color(id)
			chip.custom_minimum_size = CHIP
			_chips[theme].add_child(chip)
		var is_payer: bool = not _pot.payers.is_empty() and _pot.payers[0] == id
		var text := "%s  %s%s" % [Party.now.title(id), Waves.THEMES[theme].name if theme else "고르는 중", "  (다이스 냄)" if is_payer else ""]
		var line := UiKit.label(text, 24, Party.now.color(id))
		line.custom_minimum_size.x = LINE_WIDTH
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		line.clip_text = true
		_people.add_child(line)
	if not _pot.is_versus(): # 확률은 방장의 것으로 정하므로, 업적의 몫은 방장에게만 보인다.
		_hint.text = "추천만 해도 그 테마의 확률이 %d%% 오릅니다" % roundi((Waves.lean(_picked) if Party.now.is_host else Balance.LEAN_CHANCE) * 100.0)
	_pay.disabled = SaveData.yame_dice <= 0
	_pay.text = "다이스 도로 넣기" if _is_paying else "YAME DICE 1개 내기 (%d개)" % SaveData.yame_dice
	if Party.now.is_host:
		_go.disabled = _picked == "" or _pot.payers.is_empty()
