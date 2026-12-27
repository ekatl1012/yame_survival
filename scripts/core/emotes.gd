class_name Emotes
## 숫자키로 머리 위에 띄우는 이모지. 9와 0은 YAME DICE로 연 뒤에 직접 적는다.

const LIST := {1: "Come!", 2: "Help!", 3: "Here!", 4: "Thanks", 5: "LoL", 6: "WoW", 7: "Follow me", 8: "Ok"}
const CUSTOM: Array[int] = [9, 0] ## 직접 적는 칸
const ORDER: Array[int] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 0]
const PRICE := 1
const LENGTH := 12
const SHEET := preload("res://assets/ui/emotes.png") ## ORDER의 차례대로 한 칸씩
const ICON := 12

static var _icons := {}


static func icon(slot: int) -> Texture2D:
	if not _icons.has(slot):
		var texture := AtlasTexture.new()
		texture.atlas = SHEET
		texture.region = Rect2(ORDER.find(slot) * ICON, 0, ICON, ICON)
		_icons[slot] = texture
	return _icons[slot]


## 내가 그 칸으로 띄울 말. 잠겼거나 아직 적지 않았으면 빈 문자열
static func mine(slot: int) -> String:
	return LIST.get(slot, SaveData.emotes.get(str(slot), ""))


## 줄바꿈과 글꼴에 없는 글자를 빼고 길이를 맞춘다. 남이 보낸 말도 이것으로 거른다.
static func filter(text: String) -> String:
	var kept := ""
	for letter in text.left(LENGTH * 8):
		if letter.unicode_at(0) >= 32 and UiKit.REGULAR.has_char(letter.unicode_at(0)):
			kept += letter
			if kept.length() == LENGTH:
				break
	return kept


static func clean(text: String) -> String:
	return filter(text.strip_edges()).strip_edges()


## 다른 사람이 보낸 [칸, 말]에서 보여 줄 말. 알 수 없는 것이면 빈 문자열
static func read(args: Array) -> String:
	if args.size() != 2 or not args[0] is int or args[0] not in ORDER:
		return ""
	if LIST.has(args[0]):
		return LIST[args[0]]
	return clean(args[1]) if args[1] is String else ""


## 누른 숫자키(숫자 패드도). 숫자키가 아니면 -1
static func slot_of(event: InputEvent) -> int:
	if event is InputEventKey and event.is_pressed() and not event.is_echo():
		for slot in ORDER:
			if event.physical_keycode in [KEY_0 + slot, KEY_KP_0 + slot]:
				return slot
	return -1
