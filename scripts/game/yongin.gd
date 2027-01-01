class_name Yongin
extends RefCounted
## 태독시의 용인::조감 테크로 쌓이는 상태들.
## 스킬과 연출은 YonginSkills가 맡는다.

signal noted(text: String)
signal braved ## 용기의 검날: 무적이 되었다.
signal drawn ## 벽력일섬이 나간다.

const ID := "yongin"
const LIGHT := Color("6e8a4e")
const AMBER := Color("ffc070") ## 카두세우스-레플리카의 빛
## 해로운 효과 가운데 시간이 흐르면 풀리는 것들. 압도적인 생존력과 밧줄 허리띠로 더 빨리 풀린다.
const HARMS: Array[String] = ["snared_left", "charmed_left", "boss_wet_left", "boss_trapped_left", "rusty_left", "tangled_left", "dimmed_left", "hazed_left", "stunned", "_crescendo_left"]
## 경이로운 위장: 보스 -> 그 보스에게서 얻을 수 있는 별. 다른 별이 없어도 혼자 듣는 패시브만 골랐다.
const TRAITS := {
	"queen": ["bastion", "simple", "bishop", "recovery", "stack", "fork", "leap", "castling", "fianchetto"],
	"yami": ["yami", "good_deeds", "true_heart", "galaxy", "crack"],
	"jogam": ["jogam", "watch", "elder", "refraction", "white_night"],
	"argia": ["argia", "despair", "black_army", "fury"],
	"eka": ["eka", "second_chance", "black_swan", "blue_star", "corpses", "old_lady", "sheep"],
	"gayeomae": ["gayeomae", "judgement", "red_thread", "comrade"],
	"ieum": ["ieum", "orchestra", "magic_bullet", "dont_touch", "lucky", "sacrifice"],
	"tanu": ["tough", "wyvern", "stubborn"],
	"taesun": ["sword_talent", "devotion"],
	"ruhen": ["wall"],
	"trent": ["no_guard"],
	"unru": ["undefined", "amita", "requiem", "heaven", "hyeonga"],
	"damyeon": ["starlight", "prophet", "meditate", "slap", "story", "beast"],
	"ruen": ["wave_mask", "false_father"],
	"valentina": ["foresight"],
	"matthias": ["mat_tattoo", "mat_payback", "mat_bro"],
	"pilhyeon": ["thrill", "desperate", "appearing", "song", "swift", "glimpse"],
	"seolui": ["amateur", "blister", "wrath", "breathing", "zealot", "forge"],
	"seonghyeon": ["insist", "impossible", "unyielding", "strongest", "hold_on"],
	"jinyeong": ["last_scruple", "star_break"],
	"yehyeon": ["yeh_talent", "evil_judge", "archangel", "just_heart", "mad_slayer", "mad_heart", "evil_slayer", "calamity_hunter", "endless_hunt"],
	"taehyeon": ["ideal_touched", "sturdy", "unbroken", "holding", "born_luck", "allure"],
	"rin": ["deceit", "arrogance", "sloth", "shatter_all", "silver_finale"],
	"rei": ["rei", "weak_spot", "scorn", "cold_hand", "perfect_cut"],
	"werna": ["field_doctor", "love_story", "fight_to_save", "regained", "frontline"],
	"ceres": ["choice_result", "last_shot"],
	"mable": ["mab_hermit", "mab_step"],
	"sila": ["sila_radiate", "sila_burst", "sila_token"],
	"riche": ["ric_relic", "ric_hustler", "ric_legend", "ric_kynee", "ric_branch"],
	"callisto": ["cal_maestro", "cal_audience"],
	"cheonhye": ["chh_ssabu", "chh_melee", "chh_wound", "chh_walk", "chh_gwisal", "chh_avatar", "chh_admiral", "chh_distort"],
	"timje": ["tj_many", "tj_die", "tj_residue", "tj_arts", "tj_crouch"],
	"anastasia": ["ana_visitor", "ana_trip", "ana_star"],
	"jagong": ["jg_sign", "jg_fan", "jg_natural", "jg_scholar", "jg_result", "jg_breath"],
	"jaro": ["jr_first", "jr_swift", "jr_break", "jr_hound"],
	"shinwoo": ["sw_stand", "sw_bloom", "sw_endless", "sw_guard", "sw_release", "sw_witness", "sw_fate"],
	"remiel": ["remi_shi", "remi_third", "remi_moon"],
	"luna": ["luna_prayer", "luna_mirror"],
	"sienaid": ["sie_vow", "sie_purity", "world_child"],
	"do": ["sie_vow", "sie_purity", "world_child"],
	"siren_yukino": ["srn_rapier", "srn_swan", "srn_song", "srn_ptsd", "srn_12002", "srn_eternal", "srn_secret"],
	"vector": ["false_savior", "serial_killer", "bluff", "cash_grab", "last_salvation"],
	"sisya": ["sis_aegir", "sis_van"],
	"dabi": ["hard_skin", "last_ember"],
}

var mana := 0
var most := 0 ## 최대 마나
var mana_wait := 0.0
var edge_left := 0.0 ## 용기의 검날
var has_edged := false ## 아래 셋은 이번 웨이브에 이미 일어났는지
var has_turned := false
var has_fainted := false
var turned := "" ## 역전의 한방이 실린 공격의 이름
var iai_left := 0.0 ## 벽력일섬으로 달리는 동안
var sense_wait := 0.0 ## 육감이 다시 피할 수 있을 때까지
var dash_wait := 0.0
var dash_left := 0.0
var vigor_left := 0.0 ## 기세
var eaten := {} ## 경이로운 위장: 이번 판에서 잡아 본 적의 종류
var eat_guard := 0
var eat_power := 0
var traits: Array = [] ## 보스에게서 얻은 별의 id

var _p: Player
var _told := 0 ## TechTree에 옮겨 적은 특성의 수


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	if _told != traits.size() or _told > 0 and _p.techs.extra.is_empty(): # 이어 할 때는 TechTree가 비어 있다.
		_digest()
	_step_harm(delta)
	edge_left = maxf(edge_left - delta, 0.0)
	sense_wait = maxf(sense_wait - delta, 0.0)
	dash_wait = maxf(dash_wait - delta, 0.0)
	dash_left = maxf(dash_left - delta, 0.0)
	if edge_left > 0.0 and fmod(edge_left, 0.3) < 0.15:
		_p.hero.set_tint(AMBER)
	if iai_left > 0.0:
		iai_left -= delta
		if iai_left <= 0.0:
			iai_left = 0.0
			_p.faint()
	if vigor_left > 0.0:
		vigor_left -= delta
		if vigor_left <= 0.0:
			_lift(-_p.techs.passive("yj_vigor"))
	if mana < most and _p.techs.passive("yj_mana") > 0.0:
		mana_wait -= delta
		if mana_wait <= 0.0:
			mana_wait = Balance.YJ_MANA_EVERY
			mana += 1
	else:
		mana_wait = Balance.YJ_MANA_EVERY


func start_wave() -> void:
	has_edged = false
	has_turned = false
	has_fainted = false
	turned = ""
	edge_left = 0.0
	iai_left = 0.0
	mana = most
	if _p.techs.passive("yj_vigor") > 0.0:
		if vigor_left <= 0.0:
			_lift(_p.techs.passive("yj_vigor"))
		vigor_left = Balance.YJ_VIGOR_TIME


func finish_wave() -> void:
	vigor_left = 0.0 # 잠시 오른 스탯은 Player가 함께 지운다.
	edge_left = 0.0
	iai_left = 0.0
	turned = ""


func _lift(amount: float) -> void:
	_p.change_stats(func():
		for stat in PlayerStats.ORDER:
			_p.stats.add_boost(stat, amount))


func is_low() -> bool:
	return _p.hp <= _p.stats.max_hp() * Balance.YJ_LOW


## 용기의 검날, 벽력일섬, 충왕으로 다치지 않는 동안
func is_safe() -> bool:
	return edge_left > 0.0 or iai_left > 0.0 or dash_left > 0.0


# --- 해로운 효과 ---

## 해로운 효과가 이어지는 시간의 배수
func harm_time() -> float:
	return harm_force() * (1.0 - _p.inventory.effect("yj_rope"))


## 해로운 효과의 세기의 배수
func harm_force() -> float:
	return Balance.YJ_SURVIVE_HARM if _p.passive("yj_survive") > 0.0 else 1.0


## 느려지거나 시야가 줄어드는 배수를 덜 심하게 한다.
func ease(mult: float) -> float:
	return 1.0 - (1.0 - mult) * harm_force()


func _step_harm(delta: float) -> void:
	var time := harm_time()
	if time >= 1.0:
		return
	var more := delta * (1.0 / time - 1.0)
	for harm in HARMS:
		var left: float = _p.get(harm)
		if left > 0.0:
			_p.set(harm, maxf(left - more, 0.0))


# --- 싸움 ---

## 육감
func dodges() -> bool:
	var every := _p.passive("yj_sense")
	if every <= 0.0 or sense_wait > 0.0:
		return false
	sense_wait = every
	noted.emit("육감")
	return true


func guard() -> float:
	return eat_guard * Balance.YJ_EAT_GUARD + (_p.inventory.effect("yj_cloth") if is_low() else 0.0)


func power() -> float:
	return eat_power * Balance.YJ_EAT_POWER + (Trials.bonus("yj_courage") / 100.0 if is_low() else 0.0)


## 겁쟁이의 두 별과 역전의 한방. 서로 곱하지 않고 더한다.
func power_against(enemy: Enemy, blow: Dictionary) -> float:
	var sum := _p.techs.passive("yj_edge") if edge_left > 0.0 else 0.0
	if enemy.hp > _p.hp:
		sum += _p.passive("yj_coward")
	if turned != "" and blow.get("from", "") == turned:
		sum += _p.passive("yj_turn")
	return sum


## 공격이나 스킬을 새로 쓰기 시작했다.
func ready(from: String) -> void:
	if turned == from:
		turned = ""


## 역전의 한방: 빗나가면 쓰지 않는다.
func on_blow(from: String) -> void:
	if has_turned or from in ["", "yj_iai"] or not is_low() or _p.passive("yj_turn") <= 0.0:
		return
	has_turned = true
	turned = from
	_p.mp = minf(_p.mp, 1.0)
	noted.emit("역전의 한방")


## 체력을 잃은 뒤마다 부른다.
func on_lost() -> void:
	if _p.dead or _p.hp <= 0.0:
		return
	# 흐트러져 패시브가 봉인된 동안에도 일어난다. 40%에서 이미 흐트러지므로, 봉인을 따르면 30%의 기절이 거의 일어나지 않는다.
	if not has_edged and is_low() and _p.techs.passive("yj_edge") > 0.0:
		has_edged = true
		edge_left = Balance.YJ_EDGE_TIME
		noted.emit("용기의 검날")
		braved.emit()
	if not has_fainted and _p.hp <= _p.stats.max_hp() * Balance.YJ_FAINT_LINE and _p.techs.passive("yj_faint") > 0.0:
		has_fainted = true
		if _p.techs.passive("yj_avatar") > 0.0:
			iai_left = Balance.YJ_IAI_TIME
			drawn.emit()
		else:
			_p.faint()


## 이번에 휘두를 무기(RuenArms의 이름). 형태변환이 없으면 빈 글
func take_arm() -> String:
	if _p.passive("yj_shift") <= 0.0:
		return ""
	var share: Array = Balance.YJ_SHIFT_SHARE.duplicate()
	if _p.inventory.effect("yj_replica") > 0.0:
		share[2] *= 2.0
		share[0] = 1.0 - share[1] - share[2]
	var roll := randf()
	for i in share.size():
		roll -= share[i]
		if roll < 0.0 or i == share.size() - 1:
			return Balance.YJ_SHIFT_ODDS[i].pick_random()
	return ""


static func arm_power(arm: String) -> float:
	for i in Balance.YJ_SHIFT_ODDS.size():
		if arm in Balance.YJ_SHIFT_ODDS[i]:
			return Balance.YJ_SHIFT_POWER[i]
	return 1.0


# --- 마나하트 ---

func can_buy() -> bool:
	return most < Balance.YJ_MANA_MOST and _p.stats.points >= Balance.YJ_MANA_COST and _p.techs.passive("yj_mana") > 0.0


## 스탯 포인트로 최대 마나를 1 찍는다. 그만큼 마력이 영구히 오른다.
func buy() -> void:
	if not can_buy():
		return
	_p.stats.points -= Balance.YJ_MANA_COST
	most += 1
	mana += 1
	_p.change_stats(_p.stats.raise.bind("mag", Balance.YJ_MANA_MAG))


## 스킬이 마나를 1 쓴다. 썼으면 true
func spend() -> bool:
	if mana <= 0 or _p.passive("yj_mana") <= 0.0:
		return false
	mana -= 1
	return true


# --- 경이로운 위장 ---

func on_kill(enemy: Enemy) -> void:
	if enemy.kind_id == "" or eaten.has(enemy.kind_id) or _p.techs.passive("yj_stomach") <= 0.0:
		return
	eaten[enemy.kind_id] = true
	_grow()


func _grow() -> void:
	match randi() % 3:
		0:
			var stat: String = PlayerStats.ORDER.pick_random()
			_p.change_stats(_p.stats.raise.bind(stat, Balance.YJ_EAT_STAT))
			noted.emit("위장: %s +%d" % [PlayerStats.NAMES[stat], Balance.YJ_EAT_STAT])
		1:
			eat_guard += 1
			noted.emit("위장: 받는 피해 -0.5%")
		2:
			eat_power += 1
			noted.emit("위장: 주는 피해 +1%")


## kinds는 보스의 이름. 둘이면 +로 이어져 있다.
func on_boss(kinds: String) -> void:
	if _p.techs.passive("yj_stomach") <= 0.0:
		return
	for kind in kinds.split("+"):
		var left: Array = TRAITS.get(kind, []).filter(func(id): return id not in traits and not _p.techs.has(id) and not _star(id).is_empty())
		if left.is_empty():
			_grow()
			continue
		var star := _star(left.pick_random())
		traits.append(star.id)
		_digest()
		for stat: String in star.get("gain", {}):
			_p.change_stats(_p.stats.raise.bind(stat, star.gain[stat]))
		for effect: String in star.get("bonus", {}):
			_p.change_stats(func(): _p.stats.bonus[effect] += star.bonus[effect])
		noted.emit("특성: " + star.name)


## 얻은 특성의 이름들
func trait_names() -> Array:
	return traits.map(func(id): return _star(id).get("name", id))


## 얻은 특성의 패시브를 TechTree에 옮겨 적는다. 별을 연 것으로 치지는 않는다.
func _digest() -> void:
	var extra := {}
	for id: String in traits:
		var passives: Dictionary = _star(id).get("passive", {})
		for effect: String in passives:
			extra[effect] = extra.get(effect, 0.0) + passives[effect]
	_told = traits.size()
	_p.techs.extra = extra
	_p.techs.forget_sums()
	_p.sum_stats()


static func _star(id: String) -> Dictionary:
	for tech: Dictionary in Techs.LIST:
		for star: Dictionary in tech.stars:
			if star.id == id:
				return star
	return {}
