class_name Waves
## 웨이브마다 무엇이 나오는지. 배경과 몹은 그 10웨이브 묶음의 테마를 따라간다.

const DOG := "dog"
const PREDATOR := "predator_deep"
const BLOCK := 10 ## 보스가 나오는 간격

## 웨이브 끝자리별로 들개 몫을 어떤 몹에 몇 % 나눠 주는지
const CHESS_MIX := {
	1: {"sword": 100},
	2: {"sword": 60, "spear": 40},
	3: {"sword": 40, "spear": 30, "hammer": 30},
	4: {"sword": 35, "spear": 25, "hammer": 20, "knight": 20},
	5: {"sword": 25, "spear": 25, "hammer": 20, "knight": 30},
	6: {"sword": 25, "spear": 20, "hammer": 20, "knight": 20, "bishop": 15},
	7: {"sword": 20, "spear": 20, "hammer": 15, "knight": 20, "bishop": 25},
	8: {"sword": 20, "spear": 15, "hammer": 15, "knight": 15, "bishop": 20, "rook": 15},
	9: {"sword": 15, "spear": 15, "hammer": 15, "knight": 15, "bishop": 20, "rook": 20},
}

const SEABORN_MIX := {
	1: {"predator": 100},
	2: {"predator": 70, "spewer": 30},
	3: {"predator": 50, "spewer": 25, "founder": 25},
	4: {"predator": 40, "spewer": 25, "founder": 35},
	5: {"predator": 30, "spewer": 20, "founder": 25, "swirler": 25},
	6: {"predator": 25, "spewer": 20, "founder": 25, "swirler": 30},
	7: {"predator": 25, "spewer": 15, "founder": 20, "swirler": 15, "guide": 25},
	8: {"predator": 20, "spewer": 15, "founder": 15, "swirler": 15, "guide": 20, "reaper": 15},
	9: {"predator": 15, "spewer": 15, "founder": 15, "swirler": 15, "guide": 20, "reaper": 20},
}
## 이 웨이브까지의 시테러 비율(%). 심해, 부영양, 퇴행
const SEABORN_GRADES := {10: [100, 0, 0], 20: [70, 30, 0], INF: [40, 35, 25]}

const ALLEY_MIX := {
	1: {"rat": 100},
	2: {"rat": 65, "dart": 35},
	3: {"rat": 50, "dart": 25, "lamp": 25},
	4: {"rat": 35, "dart": 20, "lamp": 20, "jiangshi": 25},
	5: {"rat": 30, "dart": 20, "lamp": 20, "jiangshi": 30},
	6: {"rat": 25, "dart": 15, "lamp": 15, "jiangshi": 25, "lion": 20},
	7: {"rat": 20, "dart": 15, "lamp": 15, "jiangshi": 25, "lion": 25},
	8: {"rat": 20, "dart": 15, "lamp": 10, "jiangshi": 20, "lion": 20, "chief": 15},
	9: {"rat": 15, "dart": 15, "lamp": 10, "jiangshi": 20, "lion": 20, "chief": 20},
}

const RUIN_MIX := {
	1: {"pup": 100},
	2: {"pup": 70, "wolf": 30},
	3: {"pup": 60, "wolf": 40},
	4: {"pup": 55, "wolf": 45},
	5: {"pup": 50, "wolf": 50},
	6: {"pup": 45, "wolf": 55},
	7: {"pup": 40, "wolf": 60},
	8: {"pup": 25, "wolf": 30, "watcher": 45},
	9: {"pup": 20, "wolf": 35, "watcher": 45},
}

const WEB_MIX := {
	1: {"blade": 100},
	2: {"blade": 75, "legs": 25},
	3: {"blade": 65, "legs": 35},
	4: {"blade": 55, "legs": 45},
	5: {"blade": 45, "legs": 30, "arms": 25},
	6: {"blade": 40, "legs": 35, "arms": 25},
	7: {"blade": 35, "legs": 35, "arms": 30},
	8: {"blade": 30, "legs": 35, "arms": 35},
	9: {"blade": 25, "legs": 35, "arms": 40},
}

const NAHIA_MIX := {
	1: {"rush": 100},
	2: {"rush": 70, "flyer": 30},
	3: {"rush": 55, "flyer": 25, "brute": 20},
	4: {"rush": 40, "flyer": 25, "brute": 35},
	5: {"rush": 40, "flyer": 25, "brute": 35},
	6: {"rush": 40, "flyer": 25, "brute": 35},
	7: {"rush": 25, "flyer": 20, "brute": 25, "regen": 30},
	8: {"rush": 25, "flyer": 20, "brute": 25, "regen": 30},
	9: {"rush": 25, "flyer": 20, "brute": 25, "regen": 30},
}

const GARDEN_MIX := {
	1: {"ayao": 100},
	2: {"ayao": 70, "hopper": 30},
	3: {"ayao": 55, "hopper": 25, "inky": 20},
	4: {"ayao": 40, "hopper": 25, "inky": 15, "curled": 20},
	5: {"ayao": 35, "hopper": 25, "inky": 15, "curled": 25},
	6: {"ayao": 35, "hopper": 25, "inky": 15, "curled": 25},
	7: {"ayao": 25, "hopper": 20, "inky": 15, "curled": 20, "giant": 20},
	8: {"ayao": 25, "hopper": 20, "inky": 15, "curled": 20, "giant": 20},
	9: {"ayao": 20, "hopper": 20, "inky": 15, "curled": 20, "giant": 25},
}

const HOLY_MIX := {
	1: {"pilgrim": 100},
	2: {"pilgrim": 70, "censer": 30},
	3: {"pilgrim": 55, "censer": 25, "lancer": 20},
	4: {"pilgrim": 40, "censer": 20, "lancer": 20, "bellman": 20},
	5: {"pilgrim": 35, "censer": 20, "lancer": 20, "bellman": 25},
	6: {"pilgrim": 35, "censer": 20, "lancer": 20, "bellman": 25},
	7: {"pilgrim": 25, "censer": 15, "lancer": 15, "bellman": 20, "templar": 25},
	8: {"pilgrim": 25, "censer": 15, "lancer": 15, "bellman": 20, "templar": 25},
	9: {"pilgrim": 20, "censer": 15, "lancer": 15, "bellman": 20, "templar": 30},
}
const ELF_MIX := {
	1: {"elf_blade": 100},
	2: {"elf_blade": 65, "elf_archer": 35},
	3: {"elf_blade": 45, "elf_archer": 30, "elf_spirit": 25},
	4: {"elf_blade": 35, "elf_archer": 25, "elf_spirit": 20, "high_blade": 20},
	5: {"elf_blade": 30, "elf_archer": 20, "elf_spirit": 20, "high_blade": 30},
	6: {"elf_blade": 25, "elf_archer": 20, "elf_spirit": 15, "high_blade": 20, "high_archer": 20},
	7: {"elf_blade": 20, "elf_archer": 15, "elf_spirit": 15, "high_blade": 25, "high_archer": 25},
	8: {"elf_blade": 20, "elf_archer": 10, "elf_spirit": 10, "high_blade": 20, "high_archer": 20, "high_spirit": 20},
	9: {"elf_blade": 15, "elf_archer": 10, "elf_spirit": 10, "high_blade": 20, "high_archer": 20, "high_spirit": 25},
}
const SHI_MIX := {
	1: {"shi_5": 100},
	2: {"shi_5": 65, "shi_4": 35},
	3: {"shi_5": 55, "shi_4": 45},
	4: {"shi_5": 40, "shi_4": 30, "shi_3": 30},
	5: {"shi_5": 35, "shi_4": 35, "shi_3": 30},
	6: {"shi_5": 30, "shi_4": 35, "shi_3": 35},
	7: {"shi_5": 25, "shi_4": 25, "shi_3": 25, "shi_2": 25},
	8: {"shi_5": 20, "shi_4": 25, "shi_3": 25, "shi_2": 30},
	9: {"shi_5": 15, "shi_4": 25, "shi_3": 25, "shi_2": 35},
}
const DIECI_MIX := { ## 과마다의 몫. 주먹파와 열쇠파는 번갈아 나온다.
	1: {"dieci_6": 100},
	2: {"dieci_6": 65, "dieci_5": 35},
	3: {"dieci_6": 45, "dieci_5": 30, "dieci_4": 25},
	4: {"dieci_6": 35, "dieci_5": 30, "dieci_4": 35},
	5: {"dieci_6": 30, "dieci_5": 20, "dieci_4": 25, "dieci_3": 25},
	6: {"dieci_6": 25, "dieci_5": 20, "dieci_4": 25, "dieci_3": 30},
	7: {"dieci_6": 20, "dieci_5": 15, "dieci_4": 20, "dieci_3": 20, "dieci_2": 25},
	8: {"dieci_6": 15, "dieci_5": 15, "dieci_4": 20, "dieci_3": 20, "dieci_2": 30},
	9: {"dieci_6": 10, "dieci_5": 15, "dieci_4": 20, "dieci_3": 20, "dieci_2": 35},
}
const RARE := {"watcher": Balance.WATCHERS_MAX, "regen": Balance.REGENS_MAX, "giant": Balance.GIANTS_MAX, "templar": Balance.TEMPLARS_MAX, "shi_2": Balance.SHI_2_MAX, "dieci_2": Balance.DIECI_2_MAX} ## 한 웨이브에 이 수까지만 나오는 몹
## 테마마다 몹 하나가 차지하는 들개 몫이 적힌 표와, 남는 몫을 채우는 몹
const SHARES := {
	"china": [Balance.ALLEY, "rat"],
	"taedok": [Balance.RUIN, "pup"],
	"web": [Balance.WEB, "blade"],
	"nahia": [Balance.NAHIA, "rush"],
	"garden": [Balance.GARDEN, "ayao"],
	"holy_land": [Balance.HOLY, "pilgrim"],
	"elvenheim": [Balance.ELF, "elf_blade"],
	"tsa": [Balance.SHI, "shi_5"],
}
## 같은 테마라도 이 보스가 나올 묶음에는 다른 몹이 나온다. mix와 share는 위의 표들과 같다.
const FOLLOWERS := {
	"riche": {"mix": DIECI_MIX, "share": [Balance.DIECI, "dieci_6"]},
}

const FINGERS: Array[String] = ["ruen", "valentina", "matthias", "callisto", "yoru"] ## 거미집의 다섯 손가락: 검지, 엄지, 중지, 약지, 소지
## 10웨이브마다 하나가 정해진다. bosses 가운데 하나가 10의 배수 웨이브에 나온다(+로 이은 것은 둘이 함께). 테마의 아이템은 Items.THEMES에 있다.
const THEMES := {
	"chess": {"name": "체스 조각", "ground": "res://assets/sprites/chessboard.png", "mix": CHESS_MIX, "bosses": ["queen"]},
	"office": {"name": "피스 사무소", "ground": "res://assets/sprites/city.png", "mix": CHESS_MIX,
		"bosses": ["eka+ieum", "jogam+yami", "argia+gayeomae"]},
	"terra": {"name": "테라기담 1", "ground": "res://assets/sprites/shore.png", "mix": SEABORN_MIX,
		"bosses": ["ruhen+arganess", "tanu+taesun", "yukino+trent"]},
	"china": {"name": "홍원", "ground": "res://assets/sprites/china.png", "mix": ALLEY_MIX, "bosses": ["unru", "jaro+jagong"]},
	"taedok": {"name": "태독시", "ground": "res://assets/sprites/seoul.png", "mix": RUIN_MIX, "bosses": ["damyeon", "pilhyeon", "seolui+seonghyeon", "jinyeong", "yehyeon", "cheonhye", "yongin", "shinwoo"]},
	"web": {"name": "거미집", "ground": "res://assets/sprites/web.png", "mix": WEB_MIX, "bosses": ["ruen", "valentina", "matthias", "callisto", "yoru"]},
	"nahia": {"name": "나히아", "ground": "res://assets/sprites/tokyo.png", "mix": NAHIA_MIX, "bosses": ["taehyeon", "rin", "rei", "vector+dabi"]},
	"garden": {"name": "계원", "ground": "res://assets/sprites/garden.png", "mix": GARDEN_MIX, "bosses": ["werna+ceres", "mable", "sila", "timje", "anastasia", "sisya", "eloise"]},
	"holy_land": {"name": "성국", "ground": "res://assets/sprites/holy_land.png", "mix": HOLY_MIX, "bosses": ["luna"]},
	"elvenheim": {"name": "엘븐하임", "ground": "res://assets/sprites/elven.png", "mix": ELF_MIX, "bosses": ["sienaid+do", "siren_yukino"]},
	"tsa": {"name": "T사", "ground": "res://assets/sprites/tsa.png", "mix": SHI_MIX, "bosses": ["remiel", "riche"]},
}


static var hidden := "" ## 보통 플레이의 보스전에서 받아들인 시련. 그 싸움이 끝나면 비운다.
static var play := "" ## 따로 정한 놀이: rush(연속 보스전), practice(연습장), dawn(새벽까지), fork(갈림길), camp(모닥불 지키기), traitor(모닥불의 배신자), siege(점령전), tag(술래잡기). 보통은 비어 있다.
static var trial := "" ## 도전하는 시련(Trials.LIST의 id). 보통 플레이에서는 비어 있다.


## 모닥불을 지키는 놀이인지
static func has_fire(name := play) -> bool:
	return name in ["camp", "traitor"]


## 최고 웨이브, 업적, 도감에 남는 판인지. 모닥불의 배신자와 연습장은 남기지 않는다.
static func is_counted() -> bool:
	return play not in ["traitor", "practice"]


static func is_boss(wave: int) -> bool:
	if Practice.is_on():
		return Practice.boss != ""
	return wave % BLOCK == 0 or play == "rush"


## 새 묶음이 시작되는 웨이브(1, 11, 21...)
static func starts_block(wave: int) -> bool:
	return wave % BLOCK == 1


## YAME DICE를 내지 않고 고르기만 한 테마가 나올 확률에 더하는 몫. 업적 "가치우의 분노"의 보상은 홍원에만, "SAIKAI"의 보상은 거미집에만 붙는다.
static func lean(theme: String) -> float:
	return Balance.LEAN_CHANCE + (Feats.gift(theme + "_lean") / 100.0 if Feats.REWARDS.has(theme + "_lean") else 0.0)


## 보스가 아직 없는 테마는 나오지 않는다.
## leaning: YAME DICE를 내지 않고 고르기만 한 테마. 나올 확률이 LEAN_CHANCE만큼 오른다.
## has_ryoshu: 료슈의 스킨을 입은 사람이 있다. 무엇을 골랐든 거미집이 나올 확률이 RYOSHU_WEB만큼 오른다.
static func pick_theme(leaning := "", has_ryoshu := false) -> String:
	if play == "tag":
		return Balance.TAG_THEMES.pick_random()
	var themes := THEMES.keys().filter(func(theme): return not THEMES[theme].bosses.is_empty())
	var sway := lean(leaning) * themes.size() / (themes.size() - 1.0) if leaning in themes else 0.0 # 빗나가도 무작위로 나올 수 있으니 그만큼 더한다.
	if has_ryoshu:
		var usual := (1.0 - sway) / themes.size() + (sway if leaning == "web" else 0.0)
		if randf() < Balance.RYOSHU_WEB / (1.0 - usual):
			return "web"
	if randf() < sway:
		return leaning
	return themes.pick_random()


## 보통 웨이브의 끝에 끼어들 보스. 잡아 본 보스 가운데서 고르고, 이번 묶음의 보스와 판이 따로 필요한 퀸은 빠진다. 끼어들지 않으면 빈 문자열
static func pick_intruder(wave: int, own: String) -> String:
	if wave < Balance.INTRUDE_WAVE or is_boss(wave) or trial != "" or play != "" or randf() >= Balance.INTRUDE_CHANCE:
		return ""
	var list := Rush.beaten().map(func(pair): return pair[1]).filter(func(kind): return kind not in ["queen", own])
	return list.pick_random() if list else ""


## 그 보스가 나오는 테마
static func theme_of(boss: String) -> String:
	for theme: String in THEMES:
		if boss in THEMES[theme].bosses:
			return theme
	return ""


## caught: 이번 판에 쓰러뜨린 보스들. 거미집에서는 다섯 손가락을 한 번씩 다 쓰러뜨리기 전까지 쓰러뜨린 손가락이 다시 나오지 않는다.
static func pick_boss(theme: String, caught: Array = []) -> String:
	var left := FINGERS.filter(func(kind): return kind not in caught) if theme == "web" else []
	return (left if left else THEMES[theme].bosses).pick_random()


## 그 웨이브에 나올 몹의 종류를 나오는 순서대로. 남는 몫은 들개로 채운다. boss는 그 묶음의 끝에 나올 보스
static func roster(theme: String, wave: int, boss := "") -> Array[String]:
	var kinds: Array[String] = []
	if is_boss(wave):
		return kinds
	if theme == "terra":
		kinds = _seaborn(wave)
	elif FOLLOWERS.has(boss):
		kinds = _pieces(FOLLOWERS[boss].mix[wave % BLOCK], Balance.enemy_count(wave), FOLLOWERS[boss].share)
		if FOLLOWERS[boss].share[0] == Balance.DIECI:
			kinds = _dieci(kinds)
	else:
		kinds = _pieces(THEMES[theme].mix[wave % BLOCK], Balance.enemy_count(wave), SHARES.get(theme, [Balance.PIECES, DOG]))
	kinds.shuffle()
	return kinds


## 남는 몫은 그 테마의 가장 흔한 몹으로 채운다. 드문 몹(RARE)은 뒤로 가도 정해진 수까지만 나온다.
static func _pieces(mix: Dictionary, dogs: int, share: Array) -> Array[String]:
	var kinds: Array[String] = []
	var left := dogs
	for kind: String in mix:
		var worth: int = share[0][kind].worth
		var count := maxi(int(dogs * mix[kind] / 100.0 / worth + (0.5 if kind in Balance.RUIN else 0.0)), 1)
		if RARE.has(kind):
			count = mini(count, RARE[kind])
		left -= count * worth
		for i in count:
			kinds.append(kind)
	for i in maxi(left, 0):
		kinds.append(share[1])
	return kinds


## 과마다 주먹파와 열쇠파를 번갈아 정한다. 어느 쪽이 먼저인지는 무작위
static func _dieci(sections: Array[String]) -> Array[String]:
	var kinds: Array[String] = []
	var turns := {}
	for section in sections:
		turns[section] = turns.get(section, randi() % 2) + 1
		kinds.append("%s_%s" % [section, Balance.DIECI_WAYS[turns[section] % 2]])
	return kinds


## 계열마다 제 몫을 다 쓸 때까지 한 마리씩 단계를 뽑는다. 남는 몫은 심해의 포식자로 채운다.
static func _seaborn(wave: int) -> Array[String]:
	var kinds: Array[String] = []
	var mix: Dictionary = SEABORN_MIX[wave % BLOCK]
	var dogs := Balance.enemy_count(wave)
	var left := dogs
	for family: String in mix:
		var share: float = dogs * mix[family] / 100.0
		while true:
			var grade := _grade(wave)
			var worth: int = Balance.SEABORN[family][grade].worth
			share -= worth
			if share < 0.0 and family in kinds.map(func(kind): return kind.get_slice("_", 0)):
				break
			left -= worth
			kinds.append("%s_%s" % [family, Seaborn.GRADES[grade]])
	for i in maxi(left, 0):
		kinds.append(PREDATOR)
	return kinds


static func _grade(wave: int) -> int:
	var roll := randf() * 100.0
	for last in SEABORN_GRADES:
		if wave <= last:
			for grade in 3:
				roll -= SEABORN_GRADES[last][grade]
				if roll < 0.0:
					return grade
	return 0
