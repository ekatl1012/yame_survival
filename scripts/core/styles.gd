class_name Styles
extends RefCounted
## 커스터마이징의 머리, 눈, 옷, 체격. "basic"은 처음부터 있고, 나머지 머리, 눈, 옷은 YAME DICE 1개로 연다. 체격은 그냥 고른다.

const PRICE := 1
const BASIC := "basic"
const SHEETS := "res://assets/sprites/look/%s_%s.png" ## 갈래_이름. 한 칸은 54x60이고 가운데 36x42가 본래의 칸이다.
## 외형의 이름(SaveData.look) -> {종류: 이름}
const LIST := {
	"hair_style": {
		"basic": "기본", "bob": "단발 보브", "long": "긴 생머리", "pony": "포니테일", "twin": "양갈래", "braid": "땋은 머리", "part": "가르마",
		"back": "올백", "curl": "곱슬머리", "wolf": "울프컷", "hime": "히메컷", "bun": "똥머리", "veil": "한쪽 가린 머리",
	},
	"eye_style": {
		"basic": "기본", "round": "동글동글", "droop": "처진 눈", "sharp": "날카로운 눈", "lazy": "나른한 눈", "smile": "웃는 눈",
		"closed": "감은 눈", "lash": "긴 속눈썹", "odd": "오드아이",
	},
	"outfit": {
		"basic": "기본", "hoodie": "후드티", "vest": "셔츠와 조끼", "school": "교복", "hanbok": "한복", "coat": "롱코트", "overall": "멜빵바지",
		"dress": "원피스", "track": "체육복", "robe": "마법사 로브", "pajama": "잠옷",
	},
	"body": {"basic": "기본", "child": "아이", "slim": "마름", "big": "큼"},
}
const FREE := ["body"] ## YAME DICE 없이 고르는 갈래
const DYES := {
	"basic": "3f5f73", "hoodie": "d98a3a", "vest": "6a4634", "school": "2f3f6a", "hanbok": "c4586a", "coat": "a88a62", "overall": "4a6fa8",
	"dress": "e08aa0", "track": "c43f3f", "robe": "5a4590", "pajama": "9ab8dc",
} ## 색을 고르지 않은 옷의 색


## 모르는 이름이면 기본. 다른 사람이 보낸 모습과 오래된 저장도 이것으로 거른다.
static func pick(look: Dictionary, part: String) -> String:
	var id := str(look.get(part, BASIC))
	return id if LIST[part].has(id) else BASIC


## 그 그림이 없는 종류(짧은 머리의 늘어진 가닥 등)면 null
static func sheet(kind: String, id: String) -> Texture2D:
	var path := SHEETS % [kind, id]
	return load(path) if ResourceLoader.exists(path) else null
