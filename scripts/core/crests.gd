class_name Crests
## 인물마다 정해 둔 상징 색과 오너먼트. TABLE의 별빛과 별 설명 창이 쓴다.

const SHEET := "res://assets/ui/crests.png"
const SIZE := 34 ## 오너먼트 한 칸의 도트 수
const FRAMES := 16
const FPS := 6.0
const SHARED := [Color("dfe6ff")] ## 여럿이 함께 쓰는 별의 빛
## 오너먼트 그림에 왼쪽부터 놓인 순서. id는 그 인물의 첫 별이고, 색은 셋까지 쓴다.
const LIST: Array[Dictionary] = [
	{"id": "brainwashed", "name": "폰", "colors": [Color("f0ede4")]},
	{"id": "knight", "name": "나이트", "colors": [Color("6cd8b8"), Color("7cc4ea")]},
	{"id": "bishop", "name": "비숍", "colors": [Color("b58cf0")]},
	{"id": "rook", "name": "룩", "colors": [Color("e0905a"), Color("ff6a50"), Color("dcc496")]},
	{"id": "yami", "name": "야미", "colors": [Color("8a5cff")]},
	{"id": "argia", "name": "아르지아", "colors": [Color("9298b0"), Color("d8343a")]},
	{"id": "eka", "name": "에카", "colors": [Color("8fc4ff")]},
	{"id": "jogam", "name": "조감", "colors": [Color("9c6438")]},
	{"id": "gayeomae", "name": "가여매", "colors": [Color("c42c46")]},
	{"id": "ieum", "name": "이음", "colors": [Color("f2c23c")]},
	{"id": "unru", "name": "공운루", "colors": [Color("8fe6e0")]},
	{"id": "ruen", "name": "뤼엔", "colors": [Color("4c8cff")]},
	{"id": "valentina", "name": "발렌치나", "colors": [Color("82123a")]},
	{"id": "tanu", "name": "타누", "colors": [Color("dc143c")]},
	{"id": "arganess", "name": "아르가네스", "colors": [Color("3f6bff")]},
	{"id": "ruhen", "name": "뤼헨", "colors": [Color("d0b484")]},
	{"id": "yukino", "name": "유키노", "colors": [Color("a66cff")]},
	{"id": "taesun", "name": "오태순", "colors": [Color("e8fff6")]},
	{"id": "trent", "name": "트렌트", "colors": [Color("4cc8e8")]},
	{"id": "werna", "name": "베르나 메이어", "colors": [Color("e8c060")]},
	{"id": "ceres", "name": "세레스", "colors": [Color("78b8f0"), Color("f4f6ff"), Color("f4d060")]},
	{"id": "mable", "name": "메이블", "colors": [Color("f5f5dc")]},
	{"id": "sila", "name": "실라", "colors": [Color("e8203c")]},
	{"id": "luna", "name": "루나", "colors": [Color("f6de9c"), Color("8e90ac")]},
	{"id": "sienaid", "name": "시에나이드", "colors": [Color("7ccbea")]},
	{"id": "do_slash", "name": "도[刀]", "colors": [Color("4c4264")]},
	{"id": "siren_yukino", "name": "세이렌::유키노", "colors": [Color("d070e8"), Color("a8a0ff")]},
	{"id": "damyeon", "name": "이담연", "colors": [Color("f4d070")]},
	{"id": "pilhyeon", "name": "표필현", "colors": [Color("9c98ac")]},
	{"id": "seolui", "name": "유설의", "colors": [Color("f59cd0")]},
	{"id": "seonghyeon", "name": "이성현", "colors": [Color("5cd8c8")]},
	{"id": "jinyeong", "name": "이진영", "colors": [Color("8088ff")]},
	{"id": "yehyeon", "name": "이예현", "colors": [Color("f03848"), Color("e4e8fa")]},
	{"id": "taehyeon", "name": "이태현", "colors": [Color("c42a50")]},
	{"id": "rin", "name": "시로가네 린", "colors": [Color("c4ccdc")]},
	{"id": "rei", "name": "키리사키 레이", "colors": [Color("f4559c"), Color("f6d84a")]},
	{"id": "vector", "name": "벡터", "colors": [Color("0eb4fc")]},
	{"id": "dabi", "name": "다비", "colors": [Color("6a62ff")]},
	{"id": "remiel", "name": "레밀 레미엘", "colors": [Color("e01c34")]},
	{"id": "matthias", "name": "마티아스", "colors": [Color("9a5ce8")]},
	{"id": "riche", "name": "리케 옐바냐", "colors": [Color("e8b23c")]},
	{"id": "callisto", "name": "칼리스토", "colors": [Color("d8303c")]},
	{"id": "cheonhye", "name": "이천혜", "colors": [Color("5c8ce0")]},
	{"id": "timje", "name": "팀제", "colors": [Color("e8ecf4")]},
	{"id": "anastasia", "name": "아냐스타샤 볼코바", "colors": [Color("a01c28")]},
	{"id": "yongin", "name": "용인::조감", "colors": [Color("6e8a4e")]},
	{"id": "sisya", "name": "시샤", "colors": [Color("7fa8e0")]},
	{"id": "eloise", "name": "엘로이즈 벨리에", "colors": [Color("7078c8")]},
	{"id": "shinwoo", "name": "한신우", "colors": [Color("8a2a2a")]},
	{"id": "jagong", "name": "자공", "colors": [Color("a3121c")]},
	{"id": "jaro", "name": "자로", "colors": [Color("f0e020")]},
	{"id": "yoru", "name": "시오미 요루", "colors": [Color("4a68d0")]},
]

static var _owners := {} ## 별의 id: LIST에서의 순서. 함께 쓰는 별은 -1


## 가방을 인물순으로 놓을 때의 차례. 두 사람의 것("a+b")은 앞사람을 따르고, 여기에 없는 사람과 주인 없는 것은 뒤로 간다.
static func rank(owner: String) -> int:
	var ids := ["chess"] + LIST.map(func(person): return person.id) + ["elf"]
	var at := ids.find(owner.get_slice("+", 0))
	return at if at >= 0 else ids.size() + (1 if owner == "" else 0)


## 별의 주인이 LIST의 몇 번째인지. 함께 쓰는 별은 -1. 이어진 별을 거슬러 올라가 처음 만나는 인물이 주인이다.
static func of(star: Dictionary) -> int:
	if _owners.is_empty():
		for tech in Techs.LIST:
			for each: Dictionary in tech.stars + tech.get("blends", []):
				_find(each, tech.stars)
	return _owners.get(star.get("id", ""), -1)


static func _find(star: Dictionary, stars: Array) -> int:
	if _owners.has(star.id):
		return _owners[star.id]
	var found := LIST.find_custom(func(person): return person.id == star.id)
	if found < 0:
		for id: String in star.get("needs", star.get("of", [])):
			for parent: Dictionary in stars:
				if parent.id == id and found < 0:
					found = _find(parent, stars)
	_owners[star.id] = found
	return found


static func colors(person: int) -> Array:
	return LIST[person].colors if person >= 0 else SHARED


## 상징 색이 어두우면 글자로 쓸 때만 밝힌다.
static func readable(color: Color) -> Color:
	var bright := color
	var more := 0.0
	while bright.get_luminance() < 0.45 and more < 0.9:
		more += 0.05
		bright = color.lerp(Color.WHITE, more)
	return bright


## 오너먼트를 그린 자리. time에 따라 움직인다.
static func region(person: int, time: float) -> Rect2:
	return Rect2(person * SIZE, int(time * FPS) % FRAMES * SIZE, SIZE, SIZE)
