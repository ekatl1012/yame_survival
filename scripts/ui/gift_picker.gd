class_name GiftPicker
extends SkillPicker
## 시련을 시작할 때 들고 갈 스킬 하나를 고르는 화면. 이어진 별을 열지 않았어도, 운명점이 없어도 고를 수 있다.

signal left_trial ## 고르지 않고 메뉴로 돌아간다.

const LACKING: Array[String] = ["eclipse", "accel", "holy_form", "grand", "sie_inferno", "water_prison", "sharpen", "arayasaki", "iron_recall"] ## 다른 별로 쌓는 수치나 다른 스킬이 있어야 계속 쓸 수 있는 스킬
const BARRED: Array[String] = ["disposal"] ## 들고 갈 수 없는 스킬. 처분은 예지안을 모두 잃어야 쓰는데, 예지안 없이 고르면 처음부터 쓸 수 있게 된다.
const KEYS: Array[String] = ["attack", "skill_q", "skill_e", "skill_r"]

var _tabs := {} ## 키 -> 버튼


func _init(player: Player) -> void:
	super(player, KEYS[0])


func _add_header() -> void:
	_place(UiKit.title("들고 갈 스킬을 하나 고르세요", 48, UiKit.GOLD), Rect2(0, 28, 1280, 60))
	var row := UiKit.row(12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for key in KEYS:
		var tab := UiKit.button(SaveData.key_name(key).to_upper(), _show_key.bind(key), 150)
		tab.focus_mode = Control.FOCUS_NONE
		tab.custom_minimum_size.y = 48
		_tabs[key] = tab
		row.add_child(tab)
	_place(row, Rect2(0, 104, 1280, 48))
	_paint_tabs()


func _paint_tabs() -> void:
	for key in KEYS:
		_tabs[key].theme_type_variation = "PrimaryButton" if key == _key else ""


func _show_key(key: String) -> void:
	_key = key
	_paint_tabs()
	_deal()


func _stars() -> Array[Dictionary]:
	return Techs.stars_for(_key).filter(func(star): return star.id != Techs.BASIC and star.id not in BARRED)


func _card(star: Dictionary) -> SkillCard:
	var card := SkillCard.new(_player, star, true)
	if star.id in LACKING:
		card.add_note("다른 별도 필요")
	return card


func _move(step: int) -> void:
	_index = clampi(_index + step, 0, _cards.size() - 1)
	_text.text = UiKit.wrap(SaveData.key_text(Techs.describe(_cards[_index].star)), TEXT_WIDTH)


func _choose() -> void:
	_player.gain_tech(_cards[_index].star)
	queue_free()


func _close_text() -> String:
	return "메뉴로  Esc"


func _close() -> void:
	left_trial.emit()


## Q, E, R과 위아래 키로 칸을 넘긴다.
func _input(event: InputEvent) -> void:
	for key in KEYS.slice(1):
		if event.is_action_pressed(key):
			_show_key(key)
			get_viewport().set_input_as_handled()
			return
	for way in ["move_up", "move_down"]:
		if event.is_action_pressed(way):
			_show_key(KEYS[posmod(KEYS.find(_key) + (1 if way == "move_down" else -1), KEYS.size())])
			get_viewport().set_input_as_handled()
			return
	super(event)
