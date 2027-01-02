class_name Crews
## 다인전의 팀 효과. 같은 묶음의 스킨을 입은 사람이 한 팀에 둘 이상이면, 그 사람들의 공격력이 한 명당 1%씩 오른다.
## 그 인물의 다른 스킨도 같은 인물로 친다. 여러 묶음에 드는 인물은 모두 더해 받는다.

const LEAST := 2
const GAIN := 0.01
const TWINS := {"rin_mask": "rin", "callisto_nohat": "callisto", "jagong_casual": "jagong", "jaro_casual": "jaro"} ## 같은 별로 함께 얻는 같은 인물의 다른 모습

## who에는 인물을 적는다. 다른 스킨의 id를 적으면 그 스킨만 친다(룩의 모습을 한 에카).
const LIST: Array[Dictionary] = [
	{"name": "계원의 1팀", "who": ["eloise", "ceres", "werna"]},
	{"name": "계원의 2팀", "who": ["sisya", "anastasia"]},
	{"name": "계원의 3팀", "who": ["mable", "sila", "timje"]},
	{"name": "충무로 그룹", "who": ["damyeon", "pilhyeon", "shinwoo", "jinyeong", "yongin", "seolui", "yehyeon"]},
	{"name": "테라기담1", "who": ["arganess", "tanu", "taesun", "yukino", "trent", "ruhen"]},
	{"name": "거미집", "who": ["ruen", "valentina", "matthias", "callisto", "yoru"]},
	{"name": "피스사무소", "who": ["ieum", "eka", "gayeomae", "argia", "jogam", "yami"]},
	{"name": "가치우의 제자", "who": ["gayeomae", "unru", "jaro", "jagong"]},
	{"name": "옛 동료", "who": ["siren_yukino", "sienaid"]},
	{"name": "파트너", "who": ["sienaid", "do"]},
	{"name": "세상에 죽음을", "who": ["rin", "vector", "dabi"]},
	{"name": "퀸의 기물", "who": ["sword", "spear", "hammer", "knight", "bishop", "rook", "eka_rook"]},
]


## 그 스킨의 인물
static func person(skin: String) -> String:
	var id := Skins.base(skin)
	return TWINS.get(id, id)


## 그 스킨이 묶음에 드는지
static func has(crew: Dictionary, skin: String) -> bool:
	return skin in crew.who or person(skin) in crew.who


## 한 팀이 입은 스킨들로 켜진 묶음과 그 인원수 [묶음, 수]
static func lit(skins: Array) -> Array[Array]:
	var list: Array[Array] = []
	for crew in LIST:
		var count := skins.filter(func(skin): return has(crew, skin)).size()
		if count >= LEAST:
			list.append([crew, count])
	return list


## mine을 입은 사람에게 오르는 공격력의 비율. skins에는 그 사람의 것도 들어 있다.
static func power(mine: String, skins: Array) -> float:
	var sum := 0
	for one in lit(skins):
		if has(one[0], mine):
			sum += one[1]
	return sum * GAIN
