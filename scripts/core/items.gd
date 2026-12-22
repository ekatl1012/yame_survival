class_name Items
## 아이템 등급과 드랍 목록.

## 낮은 등급부터. points는 추출했을 때 얻는 강화 포인트.
const GRADES: Array[Dictionary] = [
	{"name": "일반", "color": Color("5fbf5a"), "points": 1},
	{"name": "희귀", "color": Color("4f8ff0"), "points": 2},
	{"name": "고급", "color": Color("a566e8"), "points": 3},
	{"name": "신화", "color": Color("e5443a"), "points": 5},
	{"name": "전설", "color": Color("f2cf3c"), "points": 8},
	{"name": "특이", "color": Color("ffffff"), "points": 12},
]

const DROP_CHANCE := 0.01 ## 적 하나를 쓰러뜨렸을 때 아이템이 나올 확률
const GRADE_WEIGHTS: Array[float] = [60.0, 25.0, 10.0, 4.0, 0.997, 0.003] ## 나왔을 때의 등급 확률(%). 합계 100

## 보스는 희귀 이상 1개를 반드시 떨어뜨린다. [10웨이브 확률(%), 10웨이브마다 오르는 양]
## 희귀는 나머지 전부. BOSS_MAX_STEP 단계(100웨이브)부터는 더 오르지 않는다.
const BOSS_WEIGHTS := {2: [25.0, 1.5], 3: [10.0, 2.0], 4: [1.99, 1.0], 5: [0.01, 0.11]}
const BOSS_MAX_STEP := 9

## 임시 목록. 테마 보스 아이템이 정해지면 바꾼다.
const LIST: Array[String] = ["임시 아이템"]


static func roll() -> Dictionary:
	return {"name": LIST.pick_random(), "grade": _pick_grade(GRADE_WEIGHTS)}


## 보스를 처치했을 때 나오는 아이템. 보스를 추가할 때 부른다.
static func roll_boss(wave: int) -> Dictionary:
	return {"name": LIST.pick_random(), "grade": _pick_grade(boss_weights(wave))}


static func boss_weights(wave: int) -> Array[float]:
	var step := clampi(int(wave / 10.0) - 1, 0, BOSS_MAX_STEP)
	var weights: Array[float] = [0.0, 100.0, 0.0, 0.0, 0.0, 0.0]
	for grade: int in BOSS_WEIGHTS:
		weights[grade] = BOSS_WEIGHTS[grade][0] + BOSS_WEIGHTS[grade][1] * step
		weights[1] -= weights[grade]
	return weights


static func _pick_grade(weights: Array[float]) -> int:
	var total := 0.0
	for weight in weights:
		total += weight
	var pick := randf() * total
	for grade in weights.size():
		pick -= weights[grade]
		if pick < 0.0:
			return grade
	return weights.find(weights.max()) # 소수점 오차로 끝까지 온 경우


static func color(item: Dictionary) -> Color:
	return GRADES[item.grade].color


static func points(item: Dictionary) -> int:
	return GRADES[item.grade].points
