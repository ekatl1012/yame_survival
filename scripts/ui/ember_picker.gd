class_name EmberPicker
extends RoadPicker
## 100웨이브부터 붙일 불씨 규칙을 고르는 화면. 고른 규칙은 판이 끝날 때까지 쌓인다.

const SMALL := Vector2(340, 250)

var _dice: Button


func _ready() -> void:
	super()
	_road.dealt.connect(_deal)


func _add_head(v: VBoxContainer) -> void:
	v.add_child(UiKit.title("불씨를 하나 고르세요", 48))
	v.add_child(UiKit.title("WAVE %d부터 끝까지 이어지고, 고를 때마다 쌓입니다" % _number, 24, UiKit.MUTED))


func _add_foot(v: VBoxContainer) -> void:
	_dice = UiKit.dice_button("다시 뽑기", _road.reroll)
	_dice.focus_mode = Control.FOCUS_NONE
	_dice.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UiKit.count_dice(_dice)
	v.add_child(_dice)
	_dice.disabled = SaveData.yame_dice <= 0


func _card_size() -> Vector2:
	return SMALL


func _fill(v: VBoxContainer, id: Variant) -> void:
	v.add_child(UiKit.title(Ember.TEXTS[id], 32, UiKit.EMBER))
	var now := UiKit.label("지금: " + Ember.now_text(id) if Ember.count(id) > 0 else "처음 붙는 규칙", 24, UiKit.MUTED)
	now.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(now)


func _confirm_text() -> String:
	return "이 규칙으로 확정"


## 다시 뽑은 둘을 놓는다.
func _deal() -> void:
	_clock = 0.0
	_lay_cards()
	UiKit.count_dice(_dice)
	_dice.disabled = SaveData.yame_dice <= 0
