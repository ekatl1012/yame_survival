class_name MoveSheets
## 보스의 큰 동작 그림(assets/sprites/move_*.png). 한 장을 펼치면 14~43MB라서 전부 들고 있지 않고, 이번 테마의 보스 것만 불러 둔다.

const PATH := "res://assets/sprites/move_%s.png"
## 싸우다 모습이 바뀌는 보스가 더 쓰는 그림
const MORE := {
	"damyeon": ["damyeon_blind"], "ruen": ["ruen_bare"], "rin": ["rin_mask"], "luna": ["luna_free", "luna_eye"], "sila": ["sila_free"],
	"sienaid": ["sienaid_bare"], "werna": ["barheit"], "jinyeong": ["jinyeong_s"], "yehyeon": ["yehyeon_s"],
	"matthias": ["matthias_s1", "matthias_s2", "matthias_s3", "matthias_s4"],
}

static var _sheets := {} ## 경로 -> 그림. 뒤에서 불러오는 중이면 null


## boss_kind의 보스들이 쓸 그림을 뒤에서 불러오고, 다른 그림은 놓아준다. 빈 문자열이면 모두 놓아준다.
static func prepare(boss_kind: String) -> void:
	var needed: Array[String] = []
	for id in boss_kind.split("+", false):
		for sheet: String in [id] + MORE.get(id, []):
			needed.append(PATH % sheet)
	for path: String in _sheets.keys():
		if path not in needed:
			take(path) # 불러오는 중이던 것은 받아야 놓을 수 있다.
			_sheets.erase(path)
	needed.map(ask)


## 곧 쓸 그림을 뒤에서 불러온다.
static func ask(path: String) -> void:
	if not _sheets.has(path) and ResourceLoader.exists(path) and ResourceLoader.load_threaded_request(path) == OK:
		_sheets[path] = null


## 그림을 준다. 불러 두지 않았으면 지금 불러온다.
static func take(path: String) -> Texture2D:
	if _sheets.get(path) == null:
		_sheets[path] = ResourceLoader.load_threaded_get(path) if _sheets.has(path) else load(path)
	return _sheets[path]
