class_name Damyeon
extends RefCounted
## 태독시의 이담연 테크와 그 아이템으로 플레이어에게 쌓이는 상태들: 책갈피, 이야기, 미래시, 명상, 안대.
## 피해와 속도에 붙는 값은 Player가 여기서 읽고, 적을 때리는 일은 신호를 받은 DamyeonSkills가 한다.

signal noted(text: String)
signal bookmarked ## 책갈피 셋을 모두 썼다.
signal unveiled(on: bool) ## 안대를 벗거나 다시 쓴다.

const PAGES := 3
const BASICS: Array[String] = ["telekinesis", "kindle", "sparks"] ## 빈 장에서 나가는 기초 마법
## 도감에 적힌 보스 -> 베낄 수 있는 스킬
const BOOK := {
	"queen": ["split", "guard", "beat", "travel", "stone"],
	"yami": ["breath", "danji"],
	"jogam": ["ground", "harpoon"],
	"argia": ["mud"],
	"gayeomae": ["curtain", "cloudcut"],
	"eka": ["grasp", "bond"],
	"ieum": ["crossing", "carry"],
	"tanu": ["tanu_slam", "tanu_heart"],
	"taesun": ["aid", "smoke"],
	"ruhen": ["harden_up"],
	"arganess": ["inferno", "wheel", "deathfire"],
	"yukino": ["grip"],
	"unru": ["snail", "kynee"],
	"ruen": ["wave_grace", "castle_grace", "castle_fall"],
	"valentina": ["coniglio", "cervo", "elefante"],
	"pilhyeon": ["throw", "space_dagger"],
	"seolui": ["scabbard", "sakjal", "wolnyeo"],
	"seonghyeon": ["seong_slam", "suplex"],
	"jinyeong": ["jin_crescent"],
	"yehyeon": ["yeh_flame", "yeh_butcher", "yeh_myeol"],
	"taehyeon": ["blood_thorn", "blood_chain", "blood_rain"],
	"rin": ["iron_beads", "iron_dust", "girders"],
	"rei": ["body_cut", "func_block", "quirk_cut"],
	"vector": ["water_spear", "vector_shot", "water_prison", "vector_ripper"],
	"dabi": ["dabi_spread", "dabi_run", "dabi_inferno"],
	"werna": ["bloom_field", "warm_wool", "firm_bandage", "stitch"],
	"ceres": ["bang_bang", "fireworks", "bang_rapid"],
	"mable": ["mab_parry", "mab_shred"],
	"sila": ["sila_hyeol", "sila_gi"],
	"riche": ["ric_sweep", "ric_knowledge"],
	"callisto": ["cal_bathe", "cal_melody"],
	"cheonhye": ["chh_song", "chh_fleet", "chh_pacheon"],
	"timje": ["tj_gi", "tj_lance"],
	"anastasia": ["ana_pierce", "ana_heart"],
	"yongin": ["yj_thunder", "yj_zero"],
	"sisya": ["sis_dance", "sis_requiem"],
	"eloise": ["el_weave", "el_fall"],
	"shinwoo": ["sw_shots", "sw_hole"],
	"jagong": ["jg_quick", "jg_plan"],
	"jaro": ["jr_sunbo", "jr_chuk"],
	"yoru": ["yo_three", "yo_end"],
	"remiel": ["remi_flash", "remi_family"],
	"matthias": ["mat_spin", "mat_fun"],
	"luna": ["luna_beam", "luna_medusa", "luna_gaze"],
	"sienaid": ["sie_seal", "sie_guard", "sie_heal", "sie_gungnir", "sie_breath"],
	"siren_yukino": ["srn_tide", "srn_teleport", "srn_requiem", "srn_strait", "srn_spear"],
}

var pages: Array[String] = ["", "", ""] ## 책갈피에 꽂은 스킬. 비어 있으면 기초 마법이 나간다.
var page := 0 ## 다음에 나갈 장
var turned := 0 ## 이번에 1부터 차례로 쓴 장의 수
var thoughts := 0 ## 이번 웨이브에 사고가속을 쓴 횟수
var story := 0 ## 잇고 이어 나아가는 이야기
var kills := {} ## 지혜의 왕: 종류 -> 쓰러뜨린 수
var blind_left := 0.0 ## 어떤 최강의 안대를 벗은 동안
var blind_used := false
var blocked := false ## 충격 방어구: 이번 웨이브에 죽을 피해를 막았다.

var _p: Player
var _rage_left := 0.0
var _story_last := ""
var _story_left := 0.0
var _foresee_wait := 0.0
var _still := 0.0 ## 가만히 있은 시간(초)
var _meditate_wait := 0.0
var _cooldown := 1.0 ## 방금 쓴 책갈피의 쿨타임(초)


func _init(player: Player) -> void:
	_p = player


func step(delta: float, is_moving: bool) -> void:
	_rage_left = maxf(_rage_left - delta, 0.0)
	_foresee_wait = maxf(_foresee_wait - delta, 0.0)
	_meditate_wait = maxf(_meditate_wait - delta, 0.0)
	_story_left -= delta
	if _story_left <= 0.0:
		story = 0
	_still = 0.0 if is_moving else _still + delta
	if _p.passive("meditate") > 0.0 and _still >= Balance.MEDITATE_TIME and _meditate_wait <= 0.0:
		_still = 0.0
		_meditate_wait = Balance.MEDITATE_WAIT
		_p.restore_mp(_p.passive("meditate"))
		noted.emit("명상")
	if blind_left > 0.0:
		blind_left = maxf(blind_left - delta, 0.0)
		if blind_left <= 0.0:
			unveiled.emit(false)
	elif not blind_used and _p.inventory.effect("blindfold") > 0.0 and _p.hp < _p.stats.max_hp() * Balance.BLINDFOLD_LINE:
		blind_used = true
		blind_left = Balance.BLINDFOLD_TIME
		unveiled.emit(true)


func start_wave() -> void:
	page = 0
	turned = 0
	thoughts = 0
	blind_used = false
	blocked = false
	_rage_left = Balance.RAGE_TIME


func finish_wave() -> void:
	story = 0
	_story_last = ""
	if blind_left > 0.0: # 다시 쓰지 않으면 다음 웨이브에도 벗은 모습으로 남는다.
		blind_left = 0.0
		unveiled.emit(false)


# --- 붙는 값 ---

## 격노 함께: 웨이브가 시작된 뒤 잠깐 동안 주고받는 피해가 늘어나는 비율
func rage() -> float:
	return _p.passive("rage") if _rage_left > 0.0 else 0.0


## 그 적에게만 붙는 추가 피해의 비율
func power_against(enemy: Enemy) -> float:
	var total := Balance.FORETOLD_POWER if enemy.ill("foretold") > 0.0 else 0.0
	if _p.passive("king") > 0.0 and _knows(enemy):
		total += Balance.KING_POWER
	return total


func _knows(enemy: Enemy) -> bool:
	if enemy.is_boss:
		return SaveData.wins(enemy.kind_id) > 0
	return kills.get(_kind(enemy), 0) >= Balance.KING_KILLS


## 시테러는 단계가 달라도 같은 계열이면 같은 종류로 친다.
func _kind(enemy: Enemy) -> String:
	return enemy.kind_id.get_slice("_", 0)


func on_kill(enemy: Enemy) -> void:
	if _p.techs.passive("king") <= 0.0 or enemy.is_boss or enemy.is_thing:
		return
	var kind := _kind(enemy)
	kills[kind] = kills.get(kind, 0) + 1
	if kills[kind] == Balance.KING_KILLS:
		noted.emit("이해했다")


## 이야기로 늘어나는 스킬 피해의 배수
func story_power() -> float:
	return 1.0 + story * _p.passive("story")


## 스킬이 적을 맞혔다. 앞과 다른 스킬이면 이야기가 이어진다.
func on_skill_hit(skill: String) -> void:
	if _p.passive("story") <= 0.0 or skill == _story_last:
		return
	_story_last = skill
	_story_left = Balance.STORY_TIME
	story = mini(story + 1, Balance.STORY_MAX)


func on_stagger_end() -> void:
	if _p.techs.passive("story") > 0.0:
		story = Balance.STORY_MAX
		_story_left = Balance.STORY_TIME


## 스킬을 쓰면 명상이 끊긴다.
func on_cast() -> void:
	_still = 0.0


## 흐트러지는 시간. 흐트러지는 순간에 정해지므로 패시브가 봉인되어도 줄어든다.
func stagger_time() -> float:
	var time := Balance.SLAP_TIME if _p.techs.passive("slap") > 0.0 else Balance.STAGGER_TIME
	return maxf(time - _p.inventory.effect("clover"), 0.5)


## 미래시: 때가 되었으면 이번 공격을 피한다. 과거시로 그 적의 빈틈도 읽는다.
func foresees(attacker: Enemy) -> bool:
	if _p.passive("prophet") <= 0.0 or _foresee_wait > 0.0:
		return false
	_foresee_wait = Balance.FORESEE_WAIT
	attacker.ills.foretold = Balance.FORETOLD_TIME
	noted.emit("미래시")
	return true


## 침묵의 실과 바늘: 한 번에 맞힌 적의 수에 따라 곱하는 값
func needle(targets: int) -> float:
	if _p.inventory.effect("needle") <= 0.0:
		return 1.0
	return 1.2 if targets == 1 else 0.9 if targets >= 3 else 1.0


func sight() -> float:
	if blind_left > 0.0:
		return 6.0 # 화면 전체
	return 1.0 - _p.inventory.effect("blindfold")


## 받는 피해가 줄어드는 비율. 무하한은 피해 감소의 상한과 따로 곱한다.
func infinity() -> float:
	return Balance.INFINITY_GUARD if blind_left > 0.0 else 0.0


## 충격 방어구: 맞은 만큼 MP를 되찾는다. amount는 막기 전의 피해
func absorb(amount: float) -> void:
	if _p.inventory.effect("shock") <= 0.0 or _p.is_staggered():
		return
	var part := amount / _p.stats.max_hp()
	_p.mp = minf(_p.mp + (15.0 if part >= 0.25 else 6.0 if part >= 0.1 else 3.0), _p.stats.max_mp())


## 충격 방어구: 웨이브마다 한 번, MP를 모두 써서 죽을 피해를 막는다.
func endure() -> bool:
	if _p.inventory.effect("shock") <= 0.0 or blocked or _p.mp < Balance.SHOCK_MP:
		return false
	blocked = true
	_p.mp = 1.0
	noted.emit("충격 방어구")
	return true


# --- 책갈피 ---

## 도감에 적어서 베낄 수 있는 스킬인지
static func is_known(skill: String) -> bool:
	return SaveData.wins(owner_of(skill)) > 0


static func owner_of(skill: String) -> String:
	for boss: String in BOOK:
		if skill in BOOK[boss]:
			return boss
	return ""


## 그 장에서 나가는 스킬
func skill_at(index: int) -> String:
	return pages[index] if pages[index] != "" else BASICS[index]


func current() -> String:
	return skill_at(page)


## 스킬을 장에 꽂는다. 쓰던 것을 바꾸려면 이번 웨이브의 스킬 변경을 써야 한다. 못 꽂으면 false.
func put(index: int, skill: String) -> bool:
	if skill == pages[index] or skill != "" and (skill in pages or not is_known(skill)):
		return false
	if pages[index] != "":
		if _p.techs.switches <= 0:
			return false
		_p.techs.switches -= 1
	pages[index] = skill
	return true


## 베낀 스킬이 내는 피해와 효과의 비율. 기초 마법은 줄지 않는다.
func copy_ratio() -> float:
	return Balance.COPY_RATIO + _p.inventory.effect("bookmark")


## R에 놓이는 스킬은 격이 높아서 베끼면 후폭풍이 있다.
func has_backlash(skill: String) -> bool:
	return Techs.key_of(skill) == "skill_r"


func mp() -> float:
	return copy_mp(current())


## 베낀 스킬에 드는 MP. 세레스의 스킬은 탄 대신, 시에나이드의 스킬은 신성력 대신 MP를 쓴다.
static func copy_mp(skill: String) -> float:
	var info: Dictionary = Techs.SKILLS[skill]
	return info.mp + info.get("ammo", 0) * Balance.COPY_BULLET_MP + info.get("holy", 0) * Balance.COPY_HOLY_MP


func cooldown() -> float:
	return _cooldown


## 이제 쓰는 스킬의 쿨타임으로 정한다. 베낀 스킬은 절반, 기초 마법은 그대로
func set_cooldown(skill: String) -> void:
	_cooldown = Techs.SKILLS[skill].cooldown * (1.0 if skill in BASICS else 0.5)


## 사고가속을 쓸 수 있는 횟수
func thought_limit() -> int:
	return mini(int(_p.stats.total("str") / Balance.THOUGHT_STEP), Balance.THOUGHT_MAX)


## 쿨타임 중에도 책갈피를 쓸 수 있는지
func can_hurry() -> bool:
	return _p.passive("hurry") > 0.0 and thoughts < thought_limit()


func hurry() -> void:
	thoughts += 1
	_p.lose_hp(_p.stats.max_hp() * Balance.THOUGHT_COST)
	noted.emit("사고가속")


## 쓴 장을 넘긴다.
func turn_page() -> void:
	page = (page + 1) % PAGES
	turned += 1
	if turned >= PAGES:
		turned = 0
		if _p.passive("dust") > 0.0:
			bookmarked.emit()
