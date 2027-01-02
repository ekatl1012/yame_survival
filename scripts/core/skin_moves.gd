class_name SkinMoves
extends RefCounted
## 스킨을 입고 그 인물의 스킬을 쓰면 나오는 동작. 보스의 동작 그림을 함께 쓰고, 몸집이 다른 스킨만 따로 그린다.

## 스킨 -> 동작 그림. 없으면 assets/sprites/move_<스킨>.png
const SHEETS := {
	"sword": "move_pawn_sword", "spear": "move_pawn_spear", "hammer": "move_pawn_hammer",
	"knight": "move_piece_knight", "bishop": "move_piece_bishop", "rook": "move_piece_rook",
	"damyeon": "move_damyeon_blind", "rei": "skin_move_rei",
}
## 스킨 -> {스킬(SPACE는 공격의 이름): 동작}. 동작이 하나면 그 이름만 적는다.
## gap은 여러 동작이 이어질 때 다음 동작까지의 시간(초). 없으면 한 번 쓸 때마다 다음 동작으로 바꿔 가며 쓴다.
## plain이면 그림에 그려진 빛줄기나 창 없이 자세만 쓴다. 스킬의 연출이 같은 것을 겨눈 쪽으로 그릴 때 쓴다.
## level이면 옆으로 뻗은 그림이라, 위나 아래를 보고 쓸 때만 plain처럼 자세만 쓴다.
## snap이면 이미 겨누고 있던 것이라 힘을 모으지 않고 곧바로 쏜다. aim이면 그만둘 때까지 겨눈 자세로 있는다.
## wind는 힘을 모으는 시간(초), hold는 누르고 있는 동안 그 자세를 이어 가는 스킬.
const LIST := {
	"sword": {"cleave": "cleave"},
	"spear": {"thrust": "thrust"},
	"hammer": {"slam": "slam"},
	"knight": {"lance": "lance", "travel": "travel"},
	"bishop": {"coward": "coward", "split": "split"},
	"rook": {"jab": "jab", "beat": "beat", "stone": "stone", "guard": "guard"},
	"yami": {"step": "step", "breath": {"moves": ["breath", "breath2"], "gap": Balance.HIT_GAP * 1.8}, "danji": "danji"},
	"argia": {"whack": {"moves": ["whack", "whack2"]}, "mud": {"moves": ["mud", "mud"], "gap": 0.3}},
	"eka": {"whip": {"moves": ["whip", "whip2"]}, "grasp": "grasp", "bond": "bond"},
	"jogam": {"clock": "slam", "ground": "stomp", "harpoon": {"moves": ["jab"], "wind": Balance.HARPOON_TIME}},
	"gayeomae": {"cloud": {"moves": ["cut", "cut2", "cut3"], "gap": Balance.HIT_GAP}, "curtain": "curtain", "cloudcut": "pierce"},
	"ieum": {"gold": "gold", "crossing": "crossing", "carry": "carry"},
	"tanu": {"yap": "yap", "tanu_slam": "slam", "tanu_heart": {"moves": ["slam", "pound"], "gap": 0.2}, "unpack1": "unseal", "unpack2": "unseal", "unpack3": "unseal", "scent": "yap", "bullseye": "bullseye"},
	"arganess": {"flame": {"moves": ["flame"], "hold": true}, "inferno": "inferno", "wheel": {"moves": ["wheel"], "wind": 0.6}, "deathfire": "pyre"},
	"ruhen": {"ram": "ram", "harden_up": "harden", "solid": "burst"},
	"yukino": {"soul": {"moves": ["souls", "souls2"]}, "grip": "shadow", "eclipse": "eclipse", "total_eclipse": "eclipse", "domain": "domain"},
	"taesun": {"holy": {"moves": ["cross", "cross2"]}, "manifest": {"moves": ["rain", "release"], "gap": Balance.HIT_GAP}, "aid": "aid", "smoke": "throw", "holy_form": "aid", "release": "release"},
	"trent": {"resonance": "resonance", "sharpen": "rondo2", "accel": {"moves": ["accel", "accel2", "accel", "accel2", "accel_end"], "gap": 0.13}, "grand": {"moves": ["rondo", "rondo2", "accel_end"], "gap": 0.18}},
	"unru": {"galla": {"moves": ["galla", "galla2", "galla3"]}, "snail": "snail", "kynee": "heaven", "glance": "copy", "monster": "snail", "syzygy": "bloom", "existence": "exist"},
	"damyeon": {"ray": "ray", "lightstep": "step", "voice": "rise", "meteor": "meteor", "branch": "branch", "bookmark": "page"},
	# 은혜와 레플리카는 고른 무기의 이름으로 나온다.
	"ruen": {"fork_spoon": {"moves": ["fork", "spoon"], "gap": 0.16}, "axe": "axe", "stiletto": "stiletto", "bastard": "bastard", "maul": "maul", "rapier": "rapier", "greatsword": "greatsword", "chain": "chain", "cone": "cone", "scythe": "scythe"},
	"valentina": {"colpi": {"moves": ["colpi", "colpi2"], "gap": Balance.HIT_GAP}, "coniglio": "coniglio", "cervo": {"moves": ["cervo", "cervo2", "cervo"], "gap": Balance.VALENTINA_GAP},
		"elefante": {"moves": ["elefante", "elefante2", "elefante", "elefante_end"], "gap": Balance.VALENTINA_GAP}, "disposal": {"moves": ["disposal", "disposal2", "disposal", "disposal2", "disposal"], "gap": Balance.DISPOSAL_GAP}},
	# 불스아이군은 던지기와, 다시 눌렀을 때의 돌진(mat_dash)으로 나뉜다.
	"matthias": {"mat_come": {"moves": ["come", "come2"]}, "mat_spin": "spin", "mat_fun": "fun", "mat_stamp": "stamp", "mat_unwrap1": "unwrap", "mat_unwrap2": "unwrap2", "mat_unwrap3": "unwrap3", "mat_bullseye": {"moves": ["throw"], "wind": Balance.MAT_THROW_WIND}, "mat_dash": "rush"},
	"pilhyeon": {"knife": "chop", "knife_slash": "slash", "knife_stab": "stab", "throw": "throw", "space_dagger": "dagger", "shade": "shade", "whisper": "whisper", "tale": "note", "arayasaki": "araya"},
	"seolui": {"yukhap": {"moves": ["yuk1", "yuk2", "yuk3"], "gap": Balance.HIT_GAP}, "scabbard": "scabbard", "sakjal": "sakjal", "taesan": "breath", "seolui_cqc": "petals",
		"wolnyeo": {"moves": ["dance", "dance2", "dance", "dance2", "dance"], "gap": Balance.WOLNYEO_EVERY}, "plunge": {"moves": ["plunge"], "wind": Balance.PLUNGE_CHARGE + 0.2}},
	"seonghyeon": {"crush": "crush", "seong_slam": "slam", "suplex": "suplex", "guard_up": "guard", "seong_cqc": "quake"},
	"jinyeong": {"jin_aura": "aura", "jin_baek": {"moves": ["fan", "crescent2"], "gap": Balance.HIT_GAP}, "jin_space": {"moves": ["burst"], "wind": Balance.SPACE_WIND}, "jin_iai": "iai", "jin_crescent": {"moves": ["crescent", "crescent2"]}, "jin_small": "shrink", "jin_giant": "call", "jin_true": "call", "jin_wheel": "wheel"},
	"yehyeon": {"yeh_sword": {"moves": ["cut", "stab"], "gap": Balance.HIT_GAP}, "yeh_flame": "flame", "yeh_verdict": "verdict", "yeh_judge_time": "time", "yeh_rampage": {"moves": ["rampage", "rampage2", "rampage", "rampage2"], "gap": Balance.YEH_RAMPAGE_GAP}, "yeh_butcher": "butcher", "yeh_slay_time": "rage", "yeh_myeol": "myeol", "yeh_sal": "sal", "yeh_advent": "advent"},
	"taehyeon": {"blood_lance": "stab", "blood_sweep": "sweep", "blood_bite": "bite", "blood_thorn": "thorn", "blood_chain": "chain", "blood_rain": {"moves": ["rain", "rain"], "gap": Balance.RAIN_GAP * 3.0}, "false_don": "charge", "blood_veil": "veil"},
	"rin": RIN,
	"rin_mask": RIN,
	"rei": {"twin_blades": {"moves": ["twin", "twin2"], "gap": Balance.HIT_GAP}, "body_cut": "body", "func_block": "block", "quirk_cut": "quirk"},
	"werna": {"good_faith": "bell", "bloom_field": "bloom", "warm_wool": "wool", "face_it": "guard", "firm_bandage": "wrap", "stitch": "stitch"},
	"ceres": {"bang": "bang", "holy_bang": "holy", "bang_bang": {"moves": ["pop", "pop"], "gap": 0.24}, "fireworks": {"moves": ["works", "works"], "gap": 0.36}, "bang_rapid": {"moves": ["rapid", "rapid2"]}},
	"mable": {"mab_split": {"moves": ["cut", "cut2"], "gap": Balance.HIT_GAP}, "mab_parry": "parry", "mab_shred": {"moves": ["shred", "shred2", "shred"], "gap": Balance.MAB_SHRED_ROUND}},
	"sila": {"sila_hwa": "hwa", "sila_hyeol": "hyeol", "sila_geom": "geom", "sila_gi": "gi", "sila_135": "stage"},
	"riche": {"ric_smash": "smash", "ric_sweep": "sweep", "ric_steal": "pendant2", "ric_pendant": {"moves": ["pendant", "pendant2"]}, "ric_knowledge": "knowledge"},
	"callisto": CALLISTO,
	"callisto_nohat": CALLISTO,
	"cheonhye": {"chh_sword": {"moves": ["cut", "cut2"], "gap": Balance.HIT_GAP}, "chh_song": "song", "chh_fleet": "fleet", "chh_sunsal": "dash", "chh_samgeom": {"moves": ["three", "three2", "three3"], "gap": Balance.CHH_THREE_GAP}, "chh_samyeon": {"moves": ["three", "three2", "sky"], "gap": Balance.CHH_THREE_GAP * 1.4}, "chh_pacheon": "pacheon"},
	"timje": {"tj_mak": {"moves": ["cut", "cut2", "cut3"], "gap": Balance.HIT_GAP}, "tj_magi": "arts", "tj_charge": {"moves": ["charge", "charge2"]}, "tj_gi": {"moves": ["burst", "burst2"]}, "tj_lance": "lance", "tj_flow": "guard", "tj_shard": "shard"},
	"anastasia": {"ana_shot": {"moves": ["shot"], "snap": true}, "ana_focus": {"moves": ["focus"], "wind": 0.45}, "ana_duel": {"moves": ["duel", "duel2"], "wind": 0.06, "gap": Balance.ANA_DUEL_TIMES[1]}, "ana_heart": {"moves": ["heart"], "snap": true},
		"ana_cover": "support", "ana_aim": {"moves": ["aim"], "aim": true}, "ana_heartaim": {"moves": ["heartaim"], "aim": true}, "ana_bash": {"moves": ["bash"], "wind": 0.04}, "ana_kick": {"moves": ["kick"], "wind": 0.04}},
	"yongin": {"yj_sword": {"moves": ["slash", "slash2"]}, "yj_thunder": "thunder", "yj_breath": "breath", "yj_zero": "zero", "yj_dash": "dash", "yj_iai": "iai", "yj_daze": "daze",
		"axe": "axe", "stiletto": "stiletto", "bastard": "bastard", "maul": "maul", "rapier": "rapier", "greatsword": "greatsword", "chain": "chain", "cone": "cone", "scythe": "scythe"},
	"sisya": {"sis_cross": {"moves": ["cut", "cut2", "cross"], "gap": Balance.HIT_GAP}, "sis_dance": {"moves": ["cut", "cut2", "cross"], "gap": Balance.HIT_GAP}, "sis_prelude": "prelude", "sis_lunch": "lunch", "sis_requiem": "requiem"},
	"eloise": {"el_bolt": "shot", "el_over": "over", "el_form": "form", "el_again": "merge", "el_fall": "fall", "el_maze": "maze", "el_weave": "weave"},
	"shinwoo": {"sw_sword": "pierce", "sw_pierce": "pierce", "sw_cleave": "cleave", "sw_rend": "rend", "sw_space": "space", "sw_mace": "mace", "sw_shots": "shots", "sw_burst": {"moves": ["burst"], "hold": true}, "sw_hole": {"moves": ["hole"], "wind": Balance.SW_HOLE_CHARGE}, "sw_thorn": "thorn", "sw_daze": "daze",
		"sw_blade": {"moves": ["one"], "wind": Balance.SW_BLADE_WIND[0]}, "sw_one": {"moves": ["one"], "wind": Balance.SW_BLADE_WIND[0]}, "sw_two": {"moves": ["two"], "wind": Balance.SW_BLADE_WIND[1]}, "sw_three": {"moves": ["three"], "wind": Balance.SW_BLADE_WIND[2]}},
	"jagong": JAGONG,
	"jagong_casual": JAGONG,
	"jaro": JARO,
	"jaro_casual": JARO,
	"yoru": YORU,
	"yoru_araya": YORU,
	"remiel": {"remi_cut": {"moves": ["cut", "cut2"]}, "remi_flash": {"moves": ["flash"], "level": true}, "remi_blood": "blood", "remi_family": {"moves": ["family"], "level": true}, "remi_harpoon": {"moves": ["harpoon"], "level": true}, "remi_border": "border", "remi_exist": "exist"},
	"luna": {"luna_dagger": "slash", "luna_beam": "beam", "luna_medusa": "medusa", "luna_unseal": "unlock", "luna_chaos": "stab", "luna_gaze": "gaze", "luna_mirror": "shards"},
	"sienaid": {"do_slash": "wave", "sie_light": {"moves": ["slash", "slash2"]}, "do_wave": "wave", "sie_seal": "seal", "sie_guard": "bless", "sie_heal": "heal", "do_call": "field", "do_return": "catch", "sie_gungnir": "gungnir", "sie_breath": "breath", "sie_inferno": "inferno"},
	"do": {"do_slash": "draw", "do_wave": "release", "do_call": "step", "do_return": "appear"},
	"siren_yukino": {"srn_flow": "flow", "srn_cut": "cut", "srn_tide": "tide", "srn_teleport": "teleport", "srn_requiem": "requiem", "srn_strait": "strait", "srn_spear": {"moves": ["spear", "spear2"]}},
	"vector": {"water_blade": "blade", "water_spear": "spear", "vector_shot": "shot", "water_prison": "prison", "vector_ripper": {"moves": ["ripper", "ripper2", "ripper", "ripper2", "ripper"], "gap": Balance.RIPPER_GAP}},
	"dabi": {"dabi_toss": "toss", "dabi_spread": "spread", "dabi_run": "run", "dabi_inferno": "inferno", "dabi_unstable": "unstable"},
}
const CALLISTO := {"cal_dissect": "dissect", "cal_rib": "rib", "cal_bathe": "bathe", "cal_melody": {"moves": ["melody", "melody2", "melody3"], "gap": 0.16}, "cal_closing": "closing"}
const SAME_ROWS := {"rin_mask": "rin", "callisto_nohat": "callisto", "jagong_casual": "jagong", "jaro_casual": "jaro", "yoru_araya": "yoru"} ## 겉모습만 다른 스킨 -> 동작의 줄을 함께 쓰는 스킨
const JAGONG := {"jg_command": "ji", "jg_quick": "quick", "jg_plan": "plan", "jg_star": "star", "jg_hush": "hush", "jg_oh": "oh", "jg_read": "read"}
const JARO := {"jr_zon": "zon", "jr_sunbo": "sunbo", "jr_pyo": "pyo", "jr_chuk": "chuk", "jr_howi": {"moves": ["howi"], "wind": Balance.JR_GUARD_TIME}, "jr_counter": "howi", "jr_nun": "nun", "jr_unhae": "unhae", "jr_unhae_e": "unhae"}
const YORU := {"yo_two": "iyeon", "yo_three": "samyeon", "yo_void": "muhyeong", "yo_end": "jeolmyeong", "yo_rift": "gonggan"}
const RIN := {"iron_wire": "web", "iron_dust": "dust", "barbed_wire": "barbed", "iron_beads": "beads", "chain_spike": "spike", "iron_recall": "recall", "crush_iron": {"moves": ["crush"], "wind": Balance.CRUSH_WAIT}, "girders": "girder", "silver_stage": "sweep"}


## 박자를 느리게 그린 스킨. wind: 힘을 모으는 시간, hold: 휘두른 자세로 멈추는 시간, rest: 거두는 장면 하나의 시간(초)
## loop면 누르고 있는 동안 휘두르는 장면의 그 자리부터 끝까지를 되풀이한다.
## sways면 서 있거나 걸을 때도 동작 그림의 마지막 줄로 움직인다.
## 그림에만 쓰고, 피해가 들어가는 때와 쿨타임은 그대로다.
const PACES := {"yoru": {"sways": true}, "yoru_araya": {"sways": true}, "jaro": {"sways": true}, "jaro_casual": {"sways": true}, "jagong": {"sways": true}, "jagong_casual": {"sways": true}, "shinwoo": {"sways": true, "loop": 0}, "sisya": {"sways": true}, "anastasia": {"sways": true}, "ruen_marionette": {"wind": 0.34, "hold": 0.22, "rest": 0.09, "sways": true}, "valentina_fumo": {"sways": true}, "jogam_vigil": {"sways": true}, "matthias_peterpan": {"sways": true}, "trent_seaborn": {"sways": true}, "sila_knot": {"sways": true}, "ieum_end": {"sways": true}, "callisto_arcas": {"sways": true}, "damyeon_wings": {"sways": true}, "seolui_bride": {"sways": true}, "seonghyeon_groom": {"sways": true}, "jinyeong_baekcheong": {"sways": true}, "taehyeon_hell": {"sways": true}, "cheonhye_sea": {"sways": true}, "riche_yellow": {"sways": true}, "arganess_londinium": {"sways": true, "loop": 2}, "argia_hell": {"sways": true}, "yukino_prof": {"sways": true}, "ruhen_noble": {"hold": 0.2, "rest": 0.09, "sways": true}, "sword_free": {"sways": true}, "spear_free": {"sways": true}, "hammer_free": {"sways": true}, "knight_free": {"sways": true}, "bishop_free": {"sways": true}, "rook_free": {"sways": true}, "rin_ironhead": {"sways": true}, "sienaid_despair": {"sways": true}, "do_despair": {"sways": true}, "tanu_award": {"sways": true}, "werna_sheep": {"wind": 0.05, "sways": true}, "dabi_student": {"sways": true}, "timje_possess": {"sways": true}, "ceres_gunner": {"sways": true}, "yehyeon_judge": {"sways": true}, "yongin_hero": {"hold": 0.16, "sways": true}, "anastasia_commander": {"sways": true}}

const LONDINIUM := "arganess_londinium"
const CIGAR := "deathfire_cigar" ## [ 런더니움 전쟁 영웅 ]이 죽음에서 타오르는 불꽃을 쓸 때 가끔 하는 동작. 시가를 꺼내 물고, 터지는 불꽃으로 불을 붙이고, 다 쓰면 던진다.
const CIGAR_CHANCE := 0.3
const JET_MOVES := {"moves": ["flame"], "hold": true, "up": "flame_up", "down": "flame_down"} ## [ 런더니움 전쟁 영웅 ]의 플레임. 위나 아래로 뿜을 때는 스태프도 그쪽을 겨눈다.
const SHEEP := "werna_sheep"
## [ 검은 양 ]은 총을 쏜다. 위나 아래를 보고 쏘면 총도 그쪽을 겨누고, 피와 살을 꿰매낸은 세 발을 잇따라 쏜다.
const SHOTS := {"good_faith": {"moves": ["bell"], "up": "bell_up", "down": "bell_down"}, "firm_bandage": {"moves": ["wrap"], "up": "wrap_up", "down": "wrap_down"}, "stitch": {"moves": ["stitch", "stitch2", "stitch3"], "gap": 0.14}}
const CIGAR_MOVES := {"moves": ["cigar", "cigar2", "cigar3"], "wind": 0.22, "gap": 0.52}
const DESPAIR := "sienaid_despair"
const DESPAIR_MOVES := {"moves": ["flurry"]} ## [ 절망 ]의 시에나이드는 베지 않고 레이피어로 잇따라 찌른다.
const HERO := "yongin_hero"
## [ 역전의 용사 ]의 벽력일섬은 떠난 자리에 발도 자세만 남기고 사라졌다가, 멈춘 곳에 나타나 검을 검집에 넣는다. 뇌전은 번개가 되어 튀는 동안 선 자리에 흐릿하게만 남는다.
const HERO_MOVES := {"yj_iai": {"moves": ["iai"], "times": [1.2]}, "yj_thunder": {"moves": ["thunder"], "hold": true}}
const RIDER := "argia_hell"
const RIDE := "hell_train" ## [ 지옥락 ]이 지옥행 급행 열차로 티켓을 쓸 때 하는 동작. 등 뒤에서 나온 새 열차가 몸을 감은 열차를 들이받아 부수고 그 자리를 차지한다.
const RIDE_MOVES := {"moves": ["ride", "ride2"], "times": [0.72, 0.85]}


## [ 검은 양 ]이 든 총의 자리. 몸의 가운데에서 잰다. 이펙트가 총구에서 나가게 옮길 때 쓴다.
static func barrel(way: Vector2) -> Vector2:
	if absf(way.y) > absf(way.x) + 0.01:
		return Vector2(13, -30) if way.y < 0.0 else Vector2(13, 0)
	return Vector2(0, -17)


const GUNNER := "ceres_gunner"
const COMMANDER := "anastasia_commander"
## [ 전장 사령관 ]은 일대일 결투 때 활로 후려치지 않고 권총을 두 번 쏜다. 위나 아래를 보고 쏘면 총도 그쪽을 겨눈다.
const PISTOL := {"moves": ["duel", "duel2"], "ups": ["duel_up", "duel2_up"], "downs": ["duel_down", "duel2_down"], "wind": 0.06, "gap": Balance.ANA_DUEL_TIMES[1]}
const FANNING := {"moves": ["rapid", "rapid2"], "wind": 0.0} ## [ 서부 총잡이 ]는 잇따라 쏠 때 총을 다시 당기지 않고 겨눈 채로 반동만 받는다.


## [ 서부 총잡이 ]가 뻗은 리볼버의 총구. 발에서 잰다. side는 왼쪽이면 -1, is_second면 번갈아 쏘는 다른 쪽 총
static func muzzle(way: Vector2, side: float, is_second := false) -> Vector2:
	if absf(way.x) > 0.35:
		side = signf(way.x)
	if is_second:
		return Vector2(side * 28.0, -35.0)
	if absf(way.y) > absf(way.x) + 0.01:
		return Vector2(side * 30.0, -54.0 if way.y < 0.0 else -34.0)
	return Vector2(side * 36.0, -39.0)


## 기본 공격과 다른 인물의 스킬까지, 무엇을 하든 번갈아 하는 동작
const ALWAYS := {"jogam_vigil": {"moves": ["wing", "wing2", "staff"]}}
const LENT := {"moves": ["stab", "stab2"]} ## 사도(Skins.LENT)는 무엇을 하든 이것이다.


## 그 스킨이 그 스킬을 쓸 때의 동작. 자기 스킬이 아니면 비어 있다.
static func find(costume: String, skill: String) -> Dictionary:
	if skill == RIDE:
		return RIDE_MOVES if costume == RIDER else {}
	if costume == HERO and HERO_MOVES.has(skill):
		return HERO_MOVES[skill]
	if costume == DESPAIR and skill == "do_slash":
		return DESPAIR_MOVES
	if costume == LONDINIUM and skill == "flame":
		return JET_MOVES
	if costume == COMMANDER and skill == "ana_duel":
		return PISTOL
	if costume == GUNNER and skill == "bang_rapid":
		return FANNING
	if costume == SHEEP and SHOTS.has(skill):
		return SHOTS[skill]
	if skill == CIGAR:
		return CIGAR_MOVES if costume == LONDINIUM else find(costume, "deathfire")
	var entry: Variant = LIST.get(Skins.base(costume), {}).get(skill, {})
	return {"moves": [entry]} if entry is String else entry


## 스킬을 쓸 때 할 동작의 이름. 다인전에서는 이 이름을 보내므로 모두에게 같은 동작이 보인다.
static func pick(costume: String, skill: String) -> String:
	if skill == Techs.BASIC and Skins.base(costume) == Anastasia.ID: # 술병으로 깨거나 걷어찬다.
		return ["ana_bash", "ana_kick"].pick_random()
	return CIGAR if costume == LONDINIUM and skill == "deathfire" and randf() < CIGAR_CHANCE else skill


static func always(costume: String) -> Dictionary:
	return LENT if Skins.LENT.has(costume) else ALWAYS.get(costume, {})


static func sheet(costume: String) -> Texture2D:
	return load("res://assets/sprites/%s.png" % SHEETS.get(costume, "move_" + costume))


## 그림의 줄 순서대로 적은 동작의 이름
static func rows(costume: String) -> Array:
	if BossMotion.ROWS.has(costume):
		return BossMotion.ROWS[costume]
	if Skins.LENT.has(costume):
		return BossMotion.ROWS.vigil_follower
	return BossMotion.ROWS[SAME_ROWS.get(costume, Skins.base(costume))]
