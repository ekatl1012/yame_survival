class_name UnruCopies
extends RefCounted
## 그림은 동작마다 한 장(그 동작 한 줄과 걷기, 서기 한 줄)이고, 베낀 공격에 필요한 장만 불러온다.
## 공운루가 베낀 공격을 되돌려 쓸 때의 동작. 몸짓은 그 공격의 주인을 그대로 따라 한다.
## 그림은 주인끼리 묶어 열두 장으로 나누고, 베낀 공격에 필요한 장만 불러온다.

const PATH := "res://assets/sprites/unru_copy/%s.png"
## 베낀 동작의 이름. 한 묶음은 처음에 함께 그린 것들이다.
const SHEETS: Array[Array] = [
	["chess_sword", "chess_spear", "chess_lance", "chess_hammer", "chess_bishop", "chess_split", "chess_rook", "chess_stone",
		"yami_step", "yami_breath", "yami_danji", "argia_whack", "argia_mud", "eka_whip", "eka_grasp", "eka_bond",
		"jogam_slam", "jogam_stomp", "jogam_jab"],
	["gayeomae_cut", "gayeomae_cut2", "gayeomae_cut3", "gayeomae_curtain", "gayeomae_cage", "ieum_gold", "ieum_crossing", "ieum_carry",
		"tanu_yap", "tanu_slam", "tanu_bullseye", "tanu_unseal", "arganess_flame", "arganess_inferno", "arganess_wheel", "arganess_pyre",
		"yukino_souls", "yukino_shadow", "yukino_eclipse", "yukino_domain"],
	["ruhen_ram", "ruhen_quake", "taesun_cross", "taesun_cross2", "taesun_release", "taesun_throw", "trent_resonance", "trent_accel",
		"trent_accel2", "trent_end", "ruen_axe", "ruen_maul", "ruen_greatsword", "ruen_scythe", "ruen_rapier", "ruen_cone",
		"ruen_chain", "valentina_colpi", "valentina_colpi2", "valentina_coniglio", "valentina_elefante", "valentina_disposal", "valentina_cervo"],
	["damyeon_ray", "damyeon_step", "damyeon_meteor", "damyeon_page", "pilhyeon_chop", "pilhyeon_stab", "pilhyeon_throw", "pilhyeon_whisper",
		"pilhyeon_araya", "seolui_yuk1", "seolui_yuk2", "seolui_yuk3", "seolui_sakjal", "seolui_scab", "seolui_dance", "seolui_plunge",
		"seonghyeon_crush", "seonghyeon_slam", "seonghyeon_suplex", "seonghyeon_guard"],
	["taehyeon_stab", "taehyeon_sweep", "taehyeon_bite", "taehyeon_thorn", "taehyeon_chain", "taehyeon_rain", "taehyeon_charge", "rin_web",
		"rin_barbed", "rin_spike", "rin_girder", "rei_twin", "rei_twin2", "rei_body", "rei_quirk", "werna_bell",
		"werna_wool", "werna_stitch", "werna_guard", "ceres_bang", "ceres_pop", "ceres_rapid"],
	["luna_slash", "luna_beam", "luna_medusa", "luna_unlock", "luna_stab", "luna_gaze", "vector_blade", "vector_spear",
		"vector_shot", "vector_prison", "vector_ripper", "vector_ripper2", "dabi_toss", "dabi_spread", "dabi_run", "dabi_inferno"],
	["sienaid_slash", "sienaid_slash2", "sienaid_seal", "sienaid_bless", "sienaid_heal", "sienaid_field", "sienaid_gungnir", "sienaid_breath",
		"sienaid_judge", "do_draw", "do_release", "jinyeong_iai", "jinyeong_crescent", "jinyeong_crescent2", "jinyeong_shrink", "jinyeong_call",
		"jinyeong_wheel"],
	["yehyeon_cut", "yehyeon_stab", "yehyeon_flame", "yehyeon_verdict", "yehyeon_time", "yehyeon_rampage", "yehyeon_rampage2", "yehyeon_butcher",
		"yehyeon_rage", "yehyeon_advent", "yehyeon_myeol", "yehyeon_sal"],
	["mable_cut", "mable_cut2", "mable_parry", "mable_shred", "mable_shred2"],
	["siren_flow", "siren_cut", "siren_tide", "siren_teleport", "siren_requiem", "siren_strait", "siren_spear"],
	["jinyeong_aura"],
	["sila_hwa", "sila_hyeol", "sila_geom", "sila_gi", "sila_stage"],
	["remiel_cut", "remiel_cut2", "remiel_flash", "remiel_blood", "remiel_family", "remiel_harpoon"],
	["matthias_come", "matthias_spin", "matthias_fun", "matthias_stamp", "matthias_throw"],
	["riche_smash", "riche_sweep", "riche_pendant", "riche_pendant2", "riche_knowledge"],
	["callisto_dissect", "callisto_rib", "callisto_bathe", "callisto_melody", "callisto_melody2", "callisto_melody3", "callisto_closing"],
	["cheonhye_cut", "cheonhye_cut2", "cheonhye_song", "cheonhye_fleet", "cheonhye_dash", "cheonhye_three", "cheonhye_three2", "cheonhye_three3", "cheonhye_pacheon", "cheonhye_sky"],
	["timje_cut", "timje_cut2", "timje_cut3", "timje_arts", "timje_charge", "timje_charge2", "timje_burst", "timje_burst2", "timje_lance", "timje_guard", "timje_shard"],
	["anastasia_shot", "anastasia_focus", "anastasia_duel", "anastasia_duel2", "anastasia_heart"],
	["yongin_slash", "yongin_slash2", "yongin_thunder", "yongin_breath", "yongin_zero"],
	["sisya_cut", "sisya_cut2", "sisya_cross", "sisya_prelude", "sisya_lunch", "sisya_requiem"],
	["eloise_shot", "eloise_over", "eloise_form", "eloise_merge", "eloise_fall", "eloise_maze", "eloise_weave"],
	["shinwoo_pierce", "shinwoo_cleave", "shinwoo_rend", "shinwoo_space", "shinwoo_mace", "shinwoo_shots", "shinwoo_burst", "shinwoo_hole", "shinwoo_thorn", "shinwoo_one", "shinwoo_two", "shinwoo_three"],
	["jagong_ji", "jagong_quick", "jagong_plan", "jagong_star", "jagong_hush", "jagong_oh", "jagong_read"],
	["jaro_zon", "jaro_sunbo", "jaro_pyo", "jaro_chuk", "jaro_howi", "jaro_nun", "jaro_unhae"],
	["yoru_iyeon", "yoru_samyeon", "yoru_muhyeong", "yoru_jeolmyeong", "yoru_gonggan"],
]
## 공격의 id -> 동작들. 여러 번 때리는 공격은 때릴 때마다 다음 동작으로 넘어간다.
const MOVES := {
	"basic": ["chess_sword"], "cleave": ["chess_sword"], "thrust": ["chess_spear"], "slam": ["chess_hammer"], "coward": ["chess_bishop"], "split": ["chess_split"],
	"jab": ["chess_rook"], "beat": ["chess_rook", "chess_stone"], "stone": ["chess_stone"], "guard": ["chess_stone"], "lance": ["chess_lance"], "travel": ["chess_lance"],
	"step": ["yami_step"], "breath": ["yami_breath"], "danji": ["yami_danji"],
	"whack": ["argia_whack"], "mud": ["argia_mud"],
	"whip": ["eka_whip"], "grasp": ["eka_grasp"], "bond": ["eka_bond"],
	"clock": ["jogam_slam"], "ground": ["jogam_stomp"], "harpoon": ["jogam_jab"],
	"cloud": ["gayeomae_cut", "gayeomae_cut2", "gayeomae_cut3"], "curtain": ["gayeomae_curtain"], "cloudcut": ["gayeomae_cage", "gayeomae_cut2", "gayeomae_cut3"],
	"gold": ["ieum_gold"], "crossing": ["ieum_crossing"], "carry": ["ieum_carry"],
	"yap": ["tanu_yap"], "tanu_slam": ["tanu_slam"], "tanu_heart": ["tanu_slam"], "bullseye": ["tanu_bullseye"],
	"unpack1": ["tanu_unseal"], "unpack2": ["tanu_unseal"], "unpack3": ["tanu_unseal"], "scent": ["tanu_unseal"],
	"flame": ["arganess_flame"], "inferno": ["arganess_inferno"], "wheel": ["arganess_wheel"], "deathfire": ["arganess_pyre"],
	"ram": ["ruhen_ram"], "harden_up": ["ruhen_quake"], "solid": ["ruhen_quake"],
	"soul": ["yukino_souls"], "grip": ["yukino_shadow"], "eclipse": ["yukino_eclipse"], "total_eclipse": ["yukino_eclipse"], "domain": ["yukino_domain"],
	"holy": ["taesun_cross"], "manifest": ["taesun_cross", "taesun_cross2"], "aid": ["taesun_cross2"], "smoke": ["taesun_throw"], "holy_form": ["taesun_release"], "release": ["taesun_release"],
	"resonance": ["trent_resonance"], "sharpen": ["trent_accel"], "accel": ["trent_accel", "trent_accel2"], "grand": ["trent_accel", "trent_accel2", "trent_accel", "trent_end"],
	"galla": ["galla", "galla2"], "snail": ["snail"], "monster": ["bloom"], "syzygy": ["bloom"], "existence": ["exist"], "kynee": ["copy"], "glance": ["copy"],
	"fork_spoon": ["ruen_rapier"], "wave_grace": ["ruen_axe", "ruen_rapier", "ruen_greatsword"], "castle_grace": ["ruen_rapier", "ruen_maul", "ruen_greatsword"],
	"castle_fall": ["ruen_cone", "ruen_chain", "ruen_scythe"], "replica": ["ruen_axe", "ruen_maul", "ruen_greatsword", "ruen_scythe"],
	"colpi": ["valentina_colpi", "valentina_colpi2"], "coniglio": ["valentina_coniglio"], "cervo": ["valentina_cervo"], "elefante": ["valentina_elefante"], "disposal": ["valentina_disposal"],
	"ray": ["damyeon_ray"], "telekinesis": ["damyeon_ray"], "kindle": ["damyeon_page"], "sparks": ["damyeon_page"], "lightstep": ["damyeon_step"],
	"voice": ["damyeon_page"], "bookmark": ["damyeon_page"], "meteor": ["damyeon_meteor"], "branch": ["damyeon_meteor"],
	"knife": ["pilhyeon_chop"], "knife_slash": ["pilhyeon_chop"], "knife_stab": ["pilhyeon_stab"], "throw": ["pilhyeon_throw"], "space_dagger": ["pilhyeon_throw"],
	"shade": ["pilhyeon_araya"], "whisper": ["pilhyeon_whisper"], "tale": ["pilhyeon_whisper"], "arayasaki": ["pilhyeon_araya"],
	"yukhap": ["seolui_yuk1", "seolui_yuk2", "seolui_yuk3"], "yukhap_stab": ["seolui_yuk2"], "yukhap_cut": ["seolui_yuk3"], "scabbard": ["seolui_scab"], "sakjal": ["seolui_sakjal"],
	"taesan": ["seolui_scab"], "wolnyeo": ["seolui_dance"], "plunge": ["seolui_plunge"], "seolui_cqc": ["seolui_scab", "seolui_yuk2"],
	"crush": ["seonghyeon_crush"], "seong_slam": ["seonghyeon_slam"], "guard_up": ["seonghyeon_guard"], "suplex": ["seonghyeon_suplex"], "seong_cqc": ["seonghyeon_suplex", "seonghyeon_slam"],
	"jin_aura": ["jinyeong_aura"], "jin_baek": ["jinyeong_crescent", "jinyeong_crescent2"], "jin_space": ["jinyeong_wheel"], "jin_iai": ["jinyeong_iai"], "jin_crescent": ["jinyeong_crescent", "jinyeong_crescent2"], "jin_small": ["jinyeong_shrink"], "jin_giant": ["jinyeong_call"], "jin_true": ["jinyeong_call"], "jin_wheel": ["jinyeong_wheel"],
	"yeh_sword": ["yehyeon_cut"], "yeh_stab": ["yehyeon_stab"], "yeh_flame": ["yehyeon_flame"], "yeh_verdict": ["yehyeon_verdict"], "yeh_judge_time": ["yehyeon_time"],
	"yeh_rampage": ["yehyeon_rampage", "yehyeon_rampage2"], "yeh_butcher": ["yehyeon_butcher"], "yeh_slay_time": ["yehyeon_rage"],
	"yeh_myeol": ["yehyeon_myeol"], "yeh_sal": ["yehyeon_sal"], "yeh_advent": ["yehyeon_advent"],
	"mab_split": ["mable_cut", "mable_cut2"], "mab_parry": ["mable_parry"], "mab_shred": ["mable_shred", "mable_shred2"],
	"srn_flow": ["siren_flow"], "srn_cut": ["siren_cut"], "srn_tide": ["siren_tide"], "srn_teleport": ["siren_teleport"], "srn_requiem": ["siren_requiem"], "srn_strait": ["siren_strait"], "srn_spear": ["siren_spear"],
	"sila_hwa": ["sila_hwa"], "sila_hyeol": ["sila_hyeol"], "sila_geom": ["sila_geom"], "sila_gi": ["sila_gi"], "sila_135": ["sila_stage"],
	"ric_smash": ["riche_smash"], "ric_sweep": ["riche_sweep"], "ric_steal": ["riche_sweep"], "ric_pendant": ["riche_pendant", "riche_pendant2"], "ric_knowledge": ["riche_knowledge"],
	"cal_dissect": ["callisto_dissect"], "cal_rib": ["callisto_rib"], "cal_bathe": ["callisto_bathe"], "cal_melody": ["callisto_melody", "callisto_melody2", "callisto_melody3"], "cal_closing": ["callisto_closing"],
	"chh_sword": ["cheonhye_cut", "cheonhye_cut2"], "chh_song": ["cheonhye_song"], "chh_fleet": ["cheonhye_fleet"], "chh_sunsal": ["cheonhye_dash"], "chh_samgeom": ["cheonhye_three", "cheonhye_three2", "cheonhye_three3"], "chh_samyeon": ["cheonhye_three", "cheonhye_three2", "cheonhye_sky"], "chh_pacheon": ["cheonhye_pacheon"],
	"tj_mak": ["timje_cut", "timje_cut2", "timje_cut3"], "tj_magi": ["timje_arts"], "tj_charge": ["timje_charge", "timje_charge2"], "tj_gi": ["timje_burst", "timje_burst2"], "tj_lance": ["timje_lance"], "tj_flow": ["timje_guard"], "tj_shard": ["timje_shard"],
	"ana_shot": ["anastasia_shot"], "ana_focus": ["anastasia_focus"], "ana_duel": ["anastasia_duel", "anastasia_duel2"], "ana_heart": ["anastasia_heart"],
	"yj_sword": ["yongin_slash", "yongin_slash2"], "yj_thunder": ["yongin_thunder"], "yj_breath": ["yongin_breath"], "yj_zero": ["yongin_zero"],
	"sis_cross": ["sisya_cut", "sisya_cut2", "sisya_cross"], "sis_dance": ["sisya_cut", "sisya_cut2", "sisya_cross"], "sis_prelude": ["sisya_prelude"], "sis_lunch": ["sisya_lunch"], "sis_requiem": ["sisya_requiem"],
	"el_bolt": ["eloise_shot"], "el_over": ["eloise_over"], "el_form": ["eloise_form"], "el_again": ["eloise_merge"], "el_fall": ["eloise_fall"], "el_maze": ["eloise_maze"], "el_weave": ["eloise_weave"],
	"sw_sword": ["shinwoo_pierce"], "sw_pierce": ["shinwoo_pierce"], "sw_cleave": ["shinwoo_cleave"], "sw_rend": ["shinwoo_rend"], "sw_space": ["shinwoo_space"], "sw_mace": ["shinwoo_mace"], "sw_shots": ["shinwoo_shots"], "sw_burst": ["shinwoo_burst"], "sw_hole": ["shinwoo_hole"], "sw_thorn": ["shinwoo_thorn"], "sw_blade": ["shinwoo_one"], "sw_one": ["shinwoo_one"], "sw_two": ["shinwoo_two"], "sw_three": ["shinwoo_three"],
	"jg_command": ["jagong_ji"], "jg_quick": ["jagong_quick"], "jg_plan": ["jagong_plan"], "jg_star": ["jagong_star"], "jg_hush": ["jagong_hush"], "jg_oh": ["jagong_oh"], "jg_read": ["jagong_read"],
	"jr_zon": ["jaro_zon"], "jr_sunbo": ["jaro_sunbo"], "jr_pyo": ["jaro_pyo"], "jr_chuk": ["jaro_chuk"], "jr_howi": ["jaro_howi"], "jr_nun": ["jaro_nun"], "jr_unhae": ["jaro_unhae"], "jr_unhae_e": ["jaro_unhae"],
	"yo_two": ["yoru_iyeon"], "yo_three": ["yoru_samyeon"], "yo_void": ["yoru_muhyeong"], "yo_end": ["yoru_jeolmyeong"], "yo_rift": ["yoru_gonggan"],
	"remi_cut": ["remiel_cut", "remiel_cut2"], "remi_flash": ["remiel_flash"], "remi_blood": ["remiel_blood"], "remi_family": ["remiel_family"], "remi_harpoon": ["remiel_harpoon"],
	"mat_come": ["matthias_come"], "mat_spin": ["matthias_spin"], "mat_fun": ["matthias_fun"], "mat_stamp": ["matthias_stamp"], "mat_bullseye": ["matthias_throw"],
	"blood_lance": ["taehyeon_stab"], "blood_sweep": ["taehyeon_sweep"], "blood_bite": ["taehyeon_bite"], "blood_thorn": ["taehyeon_thorn"], "blood_chain": ["taehyeon_chain"],
	"blood_rain": ["taehyeon_rain"], "false_don": ["taehyeon_charge"], "blood_veil": ["taehyeon_rain"],
	"iron_wire": ["rin_web"], "iron_dust": ["rin_web"], "barbed_wire": ["rin_barbed"], "iron_beads": ["rin_spike"], "chain_spike": ["rin_spike"], "iron_recall": ["rin_barbed"],
	"crush_iron": ["rin_girder"], "girders": ["rin_girder"], "silver_stage": ["rin_web"],
	"twin_blades": ["rei_twin", "rei_twin2"], "body_cut": ["rei_body"], "func_block": ["rei_quirk"], "quirk_cut": ["rei_quirk"],
	"good_faith": ["werna_bell"], "bloom_field": ["werna_wool"], "warm_wool": ["werna_wool"], "face_it": ["werna_guard"], "firm_bandage": ["werna_guard"], "stitch": ["werna_stitch"],
	"bang": ["ceres_bang"], "bang_bang": ["ceres_pop"], "fireworks": ["ceres_pop"], "bang_rapid": ["ceres_rapid"],
	"luna_dagger": ["luna_slash"], "luna_beam": ["luna_beam"], "luna_medusa": ["luna_medusa"], "luna_unseal": ["luna_unlock"], "luna_chaos": ["luna_stab"], "luna_gaze": ["luna_gaze"],
	"do_slash": ["do_draw"], "sie_light": ["sienaid_slash", "sienaid_slash2"], "do_wave": ["do_release"], "do_call": ["sienaid_field"], "sie_seal": ["sienaid_seal"], "sie_guard": ["sienaid_bless"], "sie_heal": ["sienaid_heal"],
	"sie_gungnir": ["sienaid_gungnir"], "sie_breath": ["sienaid_breath"], "sie_inferno": ["sienaid_judge"],
	"water_blade": ["vector_blade"], "water_spear": ["vector_spear"], "vector_shot": ["vector_shot"], "water_prison": ["vector_prison"], "vector_ripper": ["vector_ripper", "vector_ripper2"],
	"dabi_toss": ["dabi_toss"], "dabi_spread": ["dabi_spread"], "dabi_run": ["dabi_run"], "dabi_inferno": ["dabi_inferno"],
}


## 그 공격을 따라 하는 동작들. 모르는 공격이면 베낀 자세 하나로 대신한다.
static func of(id: String) -> Array:
	return MOVES.get(id, ["copy"])


## 베낀 동작인지. 공운루의 본래 그림에 있는 동작이면 false
static func has(move: String) -> bool:
	return SHEETS.any(func(moves: Array): return move in moves)


static func path(move: String) -> String:
	return PATH % move
