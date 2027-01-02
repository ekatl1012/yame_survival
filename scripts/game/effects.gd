class_name Effects
extends Node2D
## 공격 궤적, 피해량 숫자, 아군의 이름과 체력.

const SLASH := preload("res://assets/sprites/slash.png")
const THRUST := preload("res://assets/sprites/thrust.png")
const THRUST_LENGTH := 132.0 ## 그림 속 찌르기의 길이(px)
const SLAM := preload("res://assets/sprites/slam.png")
const SLAM_RADIUS := 34.0 ## 그림 속 충격파의 반지름(px)
const SLASH_TIME := 0.18
const SLASH_RADIUS := 34.0 ## 그림 속 궤적의 반지름(px)
const NUMBER_TIME := 0.6
## 스킬마다 따로 그린 연출: [장면 수, 걸리는 시간(초)]. 그림은 assets/effects에 있고 오른쪽을 본다.
const BEHIND := -3 ## 캐릭터보다 아래, 바닥의 장식보다 위
const SHEETS := {
	"jr_zon": [8, 0.3], "jr_trail": [7, 0.32], "jr_sunbo": [8, 0.3], "jr_pyo": [10, 0.42], "jr_chuk": [9, 0.38], "jr_guard": [7, 0.3], "jr_howi": [9, 0.38], "jr_stance": [15, 1.5], "jr_cut": [7, 0.26], "jr_nun": [10, 0.45], "jr_unhae": [11, 0.55], "jr_cloud": [16, 1.4], "jr_hit": [6, 0.24], "jr_myo": [7, 0.28], "jr_burst": [7, 0.3],
	"jg_command": [8, 0.34], "jg_quick": [8, 0.3], "jg_read": [9, 0.4], "jg_plan": [14, 0.85], "jg_plan_burst": [9, 0.5], "jg_star": [18, 1.15], "jg_beam": [8, 0.45], "jg_thread": [7, 0.35], "jg_hush": [11, 0.55], "jg_scan": [12, 0.6], "jg_hit": [7, 0.28], "jg_order": [14, 0.8], "jg_seal": [10, 0.7], "jg_cell": [8, 0.42], "jg_w_command": [12, 0.8], "jg_w_quick": [12, 0.8], "jg_w_plan": [12, 0.8], "jg_w_star": [12, 0.8], "jg_w_hush": [12, 0.8], "jg_w_oh": [12, 0.8], "jg_w_read": [12, 0.8], 
	"step": [6, 0.32], "whack": [6, 0.28], "whip": [7, 0.36], "clock": [9, 0.45], "cloud": [6, 0.26], "gold": [6, 0.28],
	"breath": [7, 0.36], "danji": [10, 0.75], "mud": [7, 0.4], "grasp": [8, 0.45], "bond": [8, 0.45],
	"ground": [7, 0.45], "barrage": [8, 0.4], "harpoon": [5, 0.38], "curtain": [10, 0.7], "cloudcut": [9, 0.55], "crossing": [4, 0.4],
	"carry_hit": [6, 0.3], "finale": [10, 0.8], "rupture": [6, 0.3], "judgement": [8, 0.5], "salvation": [7, 0.45],
	"yap": [6, 0.28], "tanu_slam": [7, 0.4], "tanu_heart": [8, 0.48], "unpack1": [7, 0.42], "unpack2": [7, 0.42], "unpack3": [9, 0.6],
	"scent": [8, 0.5], "bullseye": [9, 0.6], "flame": [7, 0.36], "inferno": [8, 0.5], "wheel": [12, 0.75], "deathfire": [7, 0.4], "burst": [8, 0.5],
	"ram": [6, 0.32], "harden_up": [8, 0.6], "solid": [9, 0.7], "shard": [5, 0.25],
	"soul": [6, 0.34], "grip": [8, 0.6], "eclipse": [9, 0.6], "total_eclipse": [10, 0.75], "domain": [8, 0.5],
	"resonance": [7, 0.34], "sharpen": [7, 0.5], "accel": [6, 0.24], "accel_end": [7, 0.4], "grand": [10, 0.75],
	"holy": [6, 0.3], "aid": [8, 0.6], "help": [6, 0.32], "smoke": [9, 0.8], "holy_form": [9, 0.7], "manifest": [7, 0.36], "release": [10, 0.8], "dark": [6, 0.36],
	"galla": [6, 0.26], "heaven": [6, 0.3], "heaven_hit": [6, 0.26], "snail": [9, 0.6], "kynee": [8, 0.75], "glance": [7, 0.45], "monster": [9, 0.6], "syzygy": [10, 0.9], "existence": [10, 0.7],
	"ray": [7, 0.34], "lightstep": [7, 0.36], "voice": [9, 0.7], "meteor": [9, 0.5], "branch": [9, 0.6], "page": [6, 0.4],
	"telekinesis": [7, 0.4], "kindle": [7, 0.4], "sparks": [6, 0.32], "ray_long": [7, 0.34], "heal": [8, 0.6], "unveil": [8, 0.6], "blindfold_off": [10, 1.1], "tendril": [7, 0.36], "tendril_up": [8, 0.5], "claw": [6, 0.28], "dig": [7, 0.4], "ao": [8, 0.5], "aka": [8, 0.45],
	"wave_mask": [12, 1.0], "fork_spoon": [7, 0.32], "arm_axe": [10, 0.45], "arm_stiletto": [10, 0.45], "arm_bastard": [10, 0.5], "arm_maul": [10, 0.55], "arm_rapier": [10, 0.5], "arm_greatsword": [10, 0.5], "arm_chain": [10, 0.55], "arm_cone": [10, 0.5], "arm_scythe": [10, 0.55],
	"arm_axe_blue": [10, 0.45], "arm_stiletto_blue": [10, 0.45], "arm_bastard_blue": [10, 0.5], "arm_maul_blue": [10, 0.55], "arm_rapier_blue": [10, 0.5], "arm_greatsword_blue": [10, 0.5], "arm_chain_blue": [10, 0.55], "arm_cone_blue": [10, 0.5], "arm_scythe_blue": [10, 0.55],
	"arm_hit": [10, 0.45], "arm_hit_blue": [10, 0.45], "arm_hold_axe": [6, 0.24], "arm_hold_stiletto": [6, 0.24], "arm_hold_bastard": [6, 0.24], "arm_hold_maul": [6, 0.24], "arm_hold_rapier": [6, 0.24], "arm_hold_greatsword": [6, 0.24], "arm_hold_cone": [6, 0.24], "arm_hold_scythe": [6, 0.24],
	"web_stab": [6, 0.3], "web_slash": [6, 0.32], "whiskey": [8, 0.45], "star_cut": [7, 0.35],
	"val_colpi": [8, 0.34], "val_colpi2": [8, 0.34], "val_coniglio": [8, 0.36], "val_cervo": [9, 0.42], "val_elefante": [9, 0.44], "val_elefante_end": [9, 0.5], "val_disposal": [8, 0.32], "val_cross": [9, 0.55], "hunt_blast": [8, 0.45], "foresight_block": [8, 0.4],
	"knife": [7, 0.32], "knife_slash": [7, 0.3], "knife_stab": [7, 0.3], "shade_cut": [6, 0.26], "space_cut": [8, 0.4], "puff": [7, 0.4], "scare": [7, 0.42], "mind": [8, 0.5], "grasp_dark": [7, 0.4], "hat_slash": [7, 0.34], "static": [6, 0.36], "shadow_burst": [7, 0.4], "arayasaki": [9, 0.55],
	"yukhap": [6, 0.24], "yukhap_stab": [6, 0.24], "yukhap_cut": [7, 0.3], "scabbard": [6, 0.28], "sakjal": [8, 0.4], "taesan": [8, 0.6], "wolnyeo": [8, 0.5], "charge": [7, 0.5], "plunge": [9, 0.5],
	"plum_burst": [7, 0.42], "plum_thunder": [6, 0.32], "ice_bloom": [7, 0.5], "breathe_in": [8, 0.9], "breathe": [8, 0.7],
	"crush": [6, 0.3], "seong_slam": [7, 0.38], "steel_guard": [7, 0.5], "tremor": [7, 0.4], "dragon_claw": [7, 0.4], "suplex": [8, 0.42], "cqc": [8, 0.5], "heart": [8, 0.6],
	"iron_wire": [7, 0.3], "iron_dust": [8, 0.6], "iron_break": [6, 0.32], "iron_blast": [7, 0.4], "iron_spike": [6, 0.26], "iron_crush": [9, 0.6], "iron_girder": [8, 0.5], "iron_plate": [8, 0.42], "iron_lily": [9, 0.8], "iron_bead": [2, 0.2], "iron_shard": [2, 0.2], "iron_fake": [7, 0.45],
	"twin_blades": [6, 0.26], "body_cut": [7, 0.34], "func_block": [8, 0.5], "quirk_cut": [8, 0.42], "quirk_line": [7, 0.36], "rei_stab": [6, 0.28], "incision": [6, 0.3], "rei_sword": [1, 0.16],
	"hero_punch": [6, 0.26], "hero_slam": [7, 0.34], "blood_lance": [7, 0.3], "blood_sweep": [7, 0.32], "blood_dash": [6, 0.26], "blood_bite": [7, 0.36], "blood_spill": [6, 0.34], "blood_thorn": [8, 0.45], "blood_chain": [8, 0.45], "blood_spear": [8, 0.42], "blood_veil": [8, 0.5], "blood_burst": [7, 0.4], "blood_charge": [8, 0.45], "allure": [8, 0.7], "feather": [2, 0.35],
	"good_faith": [7, 0.42], "face_it": [7, 0.36], "bloom": [7, 0.5], "warm_wool": [8, 0.6], "firm_bandage": [8, 0.45], "stitch": [7, 0.4], "ayao_butt": [6, 0.28], "ayao_flop": [6, 0.34], "ink_splash": [7, 0.42],
	"bang": [6, 0.22], "bang_holy": [6, 0.26], "bang_hit": [6, 0.26], "bang_hit_holy": [7, 0.34], "pop_bang": [7, 0.36], "firework": [9, 0.6], "sparkle_bomb": [7, 0.38], "gun_bang": [6, 0.26], "gun_bang_holy": [6, 0.3], "gun_hit": [6, 0.28], "gun_hit_holy": [7, 0.36], "gun_pop": [7, 0.42], "gun_firework": [9, 0.6], "gun_bomb": [7, 0.4], "tentacle_sense": [8, 0.5], "tentacle_proof": [8, 0.5], "tentacle_descend": [8, 0.55],
	"bell_ring": [7, 0.45], "holy_beam": [8, 0.45], "wool_burst": [8, 0.45], "star_fall": [9, 0.5],
	"luna_dagger": [7, 0.3], "luna_dagger_free": [7, 0.3], "luna_beam": [8, 0.42], "luna_beam_free": [8, 0.42], "luna_medusa": [8, 0.5], "luna_medusa_free": [8, 0.5], "luna_gaze": [8, 0.5], "luna_gaze_free": [8, 0.5], "luna_chaos": [7, 0.34], "luna_unseal": [9, 0.6], "luna_bless": [6, 0.32], "luna_bless_free": [6, 0.32], "luna_shatter": [6, 0.34],
	"do_slash": [7, 0.32], "sie_slash": [7, 0.32], "do_wave": [8, 0.42], "do_appear": [8, 0.5], "sie_light": [7, 0.34], "sie_seal": [9, 0.6], "sie_guard": [8, 0.6], "sie_heal": [8, 0.6], "sie_field": [9, 0.7], "sie_gungnir": [8, 0.45], "sie_lance": [8, 0.5], "sie_breath": [8, 0.5], "sie_breath_gold": [8, 0.4], "sie_inferno": [9, 0.6], "sie_burn": [6, 0.32],
	"luna_burst": [8, 0.45], "luna_burst_free": [8, 0.5], "luna_medusa_wide": [8, 0.5], "luna_stare": [8, 0.5], "luna_taint": [8, 0.42], "luna_warp": [6, 0.3],
	"elf_slash": [6, 0.26], "elf_arrow": [6, 0.24], "elf_wind": [8, 0.45], "high_slash": [6, 0.26], "high_arrow": [6, 0.24], "high_wind": [8, 0.45], "elf_land": [5, 0.28], "elf_revive": [24, 1.7],
	"holy_poke": [6, 0.28], "holy_spear": [6, 0.3], "holy_cleave": [7, 0.36], "censer_smoke": [7, 0.45],
	"water_blade": [7, 0.32], "water_spear": [8, 0.42], "vector_muzzle": [5, 0.22], "vector_hit": [6, 0.28], "water_prison": [10, 2.0], "vector_ripper": [6, 0.26], "vector_dash": [5, 0.24], "steam": [8, 0.5],
	"dabi_toss": [8, 0.4], "dabi_spread": [7, 0.36], "dabi_catch": [6, 0.32], "dabi_run": [7, 0.42], "dabi_inferno": [9, 0.6], "dabi_unstable": [9, 0.55],
	"paleer_blade": [7, 0.32], "paleer_spear": [7, 0.36], "paleer_bubble": [7, 0.42], "paleer_slash": [6, 0.26], "paleer_splash": [7, 0.36], "paleer_steam": [8, 0.5], "paleer_fire": [8, 0.45],
	"jin_aura": [7, 0.3], "jin_baek": [7, 0.3], "jin_baek2": [7, 0.3], "jin_space_line": [6, Balance.SPACE_WIND], "jin_space": [10, 0.6], "jin_scar": [9, 0.6], "jin_iai": [7, 0.32], "jin_spin": [7, 0.36], "jin_crescent": [6, 0.32], "jin_cut": [7, 0.34], "jin_burst": [9, 0.55], "jin_call": [10, 0.7], "jin_rift": [14, Balance.WHEEL_TIME], "jin_rift_burst": [8, 0.45], "jin_trail": [8, 0.42], "jin_shrink": [9, 0.5], "jin_giant": [10, 0.65], "jin_turn": [7, 0.36],
	"yeh_sword": [7, 0.3], "yeh_stab": [7, 0.3], "yeh_flame": [8, 0.45], "yeh_blade": [9, 0.55], "yeh_rampage": [6, 0.26], "yeh_spin": [8, 0.4], "yeh_spin2": [8, 0.4], "yeh_dash": [8, 0.4], "yeh_pillar": [9, 0.5], "yeh_pillar_w": [9, 0.5], "yeh_judge": [10, 0.7], "yeh_rage": [10, 0.7], "yeh_advent": [10, 0.75], "yeh_execute": [7, 0.4],
	"mab_cut": [7, 0.3], "mab_cut2": [7, 0.3], "mab_stab": [6, 0.28], "mab_shred": [6, 0.24], "mab_nick": [6, 0.26], "mab_parry": [7, 0.36], "mab_rise": [7, 0.4], "mab_awe": [8, 0.55], "mab_grass": [6, 0.36], "mab_dodge": [7, 0.36],
	"sila_hwa": [8, 0.42], "sila_hwa_front": [8, 0.42], "sila_mist": [11, 0.6], "sila_hyeol": [9, 0.5], "sila_geom": [9, 0.55], "sila_gi": [7, 0.32], "sila_stage": [14, 1.0],
	"shi_slash": [6, 0.26], "shi_rush": [6, 0.26], "shi_arrow": [6, 0.24], "shi_veil": [7, 0.4],
	"dieci_jab": [6, 0.26], "dieci_thrust": [6, 0.26], "dieci_sweep": [7, 0.32], "dieci_rush": [6, 0.28], "dieci_slam": [7, 0.4], "dieci_quake": [7, 0.42], "dieci_ring": [7, 0.42], "dieci_relic": [10, 0.95], "dieci_open": [8, 0.45],
	"ric_smash": [6, 0.26], "ric_sweep": [8, 0.34], "ric_steal": [7, 0.34], "ric_pendant": [6, 0.3], "ric_knowledge": [8, 0.5],
	"cal_dissect": [6, 0.26], "cal_rib": [6, 0.26], "cal_cage": [8, 0.55], "cal_bathe": [8, 0.36], "cal_melody": [8, 0.55], "cal_closing": [8, 0.6],
	"chh_cut": [7, 0.3], "chh_cut2": [7, 0.3], "chh_song": [8, 0.5], "chh_sunsal": [7, 0.36], "chh_again": [7, 0.36], "chh_three": [8, 0.36], "chh_pacheon": [9, 0.55], "chh_sky": [10, 0.7], "chh_boom": [8, 0.42], "chh_shot": [4, 0.3],
	"tj_cut": [7, 0.3], "tj_cut2": [7, 0.3], "tj_cut3": [7, 0.3], "tj_magi": [7, 0.32], "tj_charge": [7, 0.3], "tj_gi": [8, 0.36], "tj_lance": [4, 0.2], "tj_shard": [8, 0.5], "tj_flow": [8, 0.45], "tj_echo": [7, 0.36], "tj_voice": [8, 0.7], "tj_ray": [7, 0.32], "tj_aura": [8, 0.8],
	"ana_bolt": [4, 0.12], "ana_loose": [6, 0.24], "ana_hit": [7, 0.26], "ana_cut_hit": [7, 0.28], "ana_heart_hit": [7, 0.34], "ana_glass": [7, 0.34], "ana_focus": [8, 0.5], "ana_duel": [7, 0.26],
	"yj_sword": [7, 0.3], "yj_thunder": [7, 0.34], "yj_breath": [9, 0.5], "yj_zero": [9, 0.6], "yj_iai": [8, 0.4], "yj_ember": [6, 0.6], "yj_ice": [8, 0.5], "yj_hit": [6, 0.26],
	"sis_cut": [6, 0.2], "sis_cut2": [6, 0.2], "sis_cross": [6, 0.24], "sis_hit": [6, 0.24], "sis_melody": [8, 0.5], "sis_spit": [8, 0.4], "sis_prelude": [6, 0.24], "sis_lunch": [6, 0.24], "sis_requiem": [6, 0.24],
	"el_bolt": [6, 0.26], "el_over": [8, 0.4], "el_form": [8, 0.5], "el_again": [10, 0.75], "el_fall": [9, 0.5], "el_maze": [8, 0.36], "el_weave": [10, 0.6], "el_shot": [4, 0.3], "el_shot2": [4, 0.3], "el_petal": [5, 0.3], "el_gem": [5, 0.3], "el_boom": [9, 0.55], "el_heal": [8, 0.5], "el_guard": [8, 0.5], "el_beam": [7, 0.4], "el_echo": [8, 0.45], "el_dust": [8, 0.6],
	"sw_band": [8, 0.44], "sw_band2": [8, 0.5], "sw_pierce": [6, 0.24], "sw_cleave": [7, 0.3], "sw_rend": [7, 0.32], "sw_space": [9, 0.5], "sw_mace": [7, 0.42], "sw_one": [8, 0.42], "sw_two": [9, 0.5], "sw_three": [10, 0.62], "sw_gather": [8, 0.5], "sw_flash": [4, 0.12], "sw_shots": [6, 0.24], "sw_burst": [4, 0.12], "sw_charge": [12, 1.5], "sw_hole": [7, 0.34], "sw_sun": [9, 0.7], "sw_thorn": [8, 0.5], "sw_thorn_wrap": [6, 0.6], "sw_bloom": [10, 0.8], "sw_release": [6, 0.3], "sw_boom": [6, 0.28], "sw_match": [8, 0.55],
	"yo_cut": [7, 0.36], "yo_cut2": [7, 0.36], "yo_three": [8, 0.42], "yo_three2": [8, 0.42], "yo_three3": [8, 0.42], "yo_void": [7, 0.34], "yo_void2": [7, 0.34], "yo_void3": [7, 0.34], "yo_void4": [7, 0.34], "yo_void5": [7, 0.34],
	"yo_end": [10, 0.55], "yo_slash": [7, 0.4], "yo_scar": [12, 1.5], "yo_slash2": [7, 0.4], "yo_scar2": [12, 1.5], "yo_rift": [12, 0.7], "yo_hit": [6, 0.28], "yo_petal": [10, 0.6], "yo_sheath": [4, 0.24], "yo_ray": [5, 0.32],
	"yo_blink": [22, 1.7], "yo_blink2": [22, 1.7], "yo_blink3": [22, 1.7], "yo_blink4": [22, 1.7], "yo_blink5": [22, 1.7], "yo_blink_araya": [22, 1.7], "yo_blink2_araya": [22, 1.7], "yo_blink3_araya": [22, 1.7], "yo_blink4_araya": [22, 1.7], "yo_blink5_araya": [22, 1.7],
	"remi_cut": [6, 0.24], "remi_harpoon": [6, 0.26], "remi_recall": [7, 0.34], "remi_flash": [8, 0.36], "remi_blood": [8, 0.42], "remi_family": [8, 0.42], "remi_die": [9, 0.6], "remi_border": [9, 0.6], "remi_exist": [10, 0.7], "remi_doom": [8, 0.8],
	"mat_come": [6, 0.26], "mat_spin": [8, 0.42], "mat_fun": [8, 0.42], "mat_stamp": [7, 0.43], "mat_unwrap1": [9, 0.55], "mat_unwrap2": [9, 0.6], "mat_unwrap3": [9, 0.65], "mat_dash": [8, 0.42], "mat_throw": [4, 0.24], "mat_sword": [4, 0.5], "mat_burn": [6, 0.32],
	"srn_flow": [7, 0.34], "srn_cut": [7, 0.3], "srn_tide": [9, 0.5], "srn_swan": [8, 0.6], "srn_feather": [7, 0.4], "srn_song": [10, 0.8], "srn_teleport": [9, 0.5], "srn_requiem": [9, 0.6], "srn_strait": [10, 0.7], "srn_rapier": [6, 0.24], "srn_spear": [8, 0.45], "srn_spear_float": [4, 0.6], "srn_veil": [8, 0.8], "srn_rise": [10, 0.75],
	"vigil_clock": [12, 0.6], "vigil_clock_top": [12, 0.6], "vigil_ground": [12, 0.65], "vigil_harpoon": [12, 0.6], "vigil_wing": [10, 0.42], "vigil_wing2": [10, 0.42], "vigil_staff": [10, 0.5],
	"pan_fun": [8, 0.42], "pan_unwrap2": [9, 0.6], "pan_unwrap3": [9, 0.65], "pan_dash": [8, 0.42], "pan_throw": [4, 0.24], "pan_sword": [4, 0.5],
	"rose_ring": [6, 0.24], "rose_stab": [6, 0.24], "rose_cut": [7, 0.3], "rose_swat": [6, 0.28], "rose_throw": [8, 0.4], "rose_dance": [8, 0.5], "rose_plunge": [9, 0.5], "rose_burst": [7, 0.42], "ring_slam": [7, 0.38],
	"baek_aura": [7, 0.3], "baek_sword": [7, 0.3], "baek_sword2": [7, 0.3], "baek_space_line": [6, Balance.SPACE_WIND], "baek_space": [10, 0.6], "baek_scar": [9, 0.6], "baek_iai": [7, 0.32], "baek_crescent": [6, 0.32], "baek_cut": [7, 0.34], "baek_burst": [9, 0.55], "baek_rift": [14, Balance.WHEEL_TIME], "baek_rift_burst": [8, 0.45], "baek_shrink": [9, 0.5], "baek_giant": [10, 0.65], "baek_slash": [7, 0.3],
	"contract_ao": [12, 0.5], "contract_aka": [12, 0.6], "wings_glory": [10, 0.6],
	"spark": [7, 0.4], "refraction": [7, 0.4], "train": [2, 0.45], "swan": [4, 0.5],
	"hell_lance": [7, 0.3], "hell_sweep": [7, 0.32], "hell_dash": [6, 0.26], "hell_bite": [7, 0.36], "hell_spill": [6, 0.34], "hell_thorn": [8, 0.45], "hell_chain": [8, 0.45], "hell_spear": [8, 0.42], "hell_veil": [8, 0.5], "hell_burst": [7, 0.4], "hell_charge": [8, 0.45], "hell_allure": [8, 0.7], "hell_feather": [2, 0.35],
	"yellow_kynee": [8, 0.75],
	"lon_flame": [7, 0.36], "lon_inferno": [8, 0.5], "lon_wheel": [12, 0.75], "lon_deathfire": [7, 0.4], "lon_burst": [8, 0.5],
	"prof_soul": [6, 0.34], "prof_grip": [8, 0.6], "prof_eclipse": [9, 0.6], "prof_total_eclipse": [10, 0.75], "prof_domain": [8, 0.5],
	"hell_whack": [6, 0.28], "hell_mud": [7, 0.4], "hell_ride": [2, 0.45],
	"nob_ram": [10, 0.45], "nob_harden": [10, 0.7], "nob_solid": [9, 0.7],
	"head_wire": [7, 0.3], "head_spike": [6, 0.26], "head_blast": [7, 0.4],
	"dsp_flurry": [7, 0.32], "dsp_cut": [7, 0.32], "dsp_thrust": [7, 0.34], "dsp_wave": [8, 0.42], "dsp_appear": [8, 0.5], "dsp_seal": [9, 0.6], "dsp_guard": [8, 0.6], "dsp_heal": [8, 0.6], "dsp_field": [9, 0.7], "dsp_gungnir": [8, 0.45], "dsp_breath": [8, 0.5], "dsp_sink": [9, 0.6], "dsp_whirl": [6, 0.32],
	"award_yap": [6, 0.28], "award_slam": [7, 0.4], "award_heart": [8, 0.48], "award_unpack1": [7, 0.42], "award_unpack2": [7, 0.42], "award_unpack3": [9, 0.6], "award_scent": [8, 0.5], "award_bullseye": [9, 0.6],
	"sheep_shot": [7, 0.42], "sheep_blast": [7, 0.36], "sheep_bloom": [7, 0.5], "sheep_wool": [8, 0.6], "sheep_tracer": [8, 0.45], "sheep_hit": [7, 0.4],
	"pos_cut": [7, 0.3], "pos_cut2": [7, 0.3], "pos_cut3": [7, 0.3], "pos_magi": [7, 0.32], "pos_charge": [7, 0.3], "pos_gi": [8, 0.36], "pos_lance": [4, 0.2], "pos_flow": [8, 0.45], "pos_shard": [8, 0.5], "pos_echo": [7, 0.36], "pos_aura": [8, 0.8],
	"jdg_sword": [7, 0.3], "jdg_stab": [7, 0.3], "jdg_flame": [8, 0.45], "jdg_blade": [9, 0.55], "jdg_pillar_w": [9, 0.5], "jdg_judge": [10, 0.7], "jdg_advent": [10, 0.75], "jdg_spin2": [8, 0.4],
	"yh_sword": [7, 0.3], "yh_iai": [8, 0.4], "yh_hit": [6, 0.26], "yh_ray": [7, 0.3], "yh_blink": [8, 0.34], "yh_leave": [8, 0.4],
	"acm_whip": [7, 0.34], "acm_hit": [7, 0.28],
}

var player: Player ## 흐트러짐 남은 시간을 발밑에 보여줄 대상

var summons: Array[Summon] = [] ## 머리 위에 이름과 체력을 보여줄 아군

var enemies: Array[Enemy] = [] ## 머리 위에 상태 이상을 보여줄 적. Game과 같은 목록이다.

var mimic: Mimic ## 그린 연출을 지켜보는 것

signal drawn(method: String, args: Array) ## 그린 연출. 다인전에서 다른 사람에게도 보여준다.

var tells_numbers := false ## 보스가 움직이는 동안. 보스가 띄운 글자도 다른 사람에게 보여준다.
var is_echo := false ## 다른 사람이 그린 것을 옮겨 그리는 중

const PETAL := preload("res://assets/ui/petal.png")
const ROSE := preload("res://assets/ui/petal_rose.png") ## [ 신부 ]가 새긴 매화
const WATCHED := preload("res://assets/ui/ill_watched.png")
const EXPOSED := preload("res://assets/ui/ill_exposed.png")
const STAINED := {"light": preload("res://assets/ui/stain_light.png"), "dark": preload("res://assets/ui/stain_dark.png")}
const RADIANT := preload("res://assets/ui/ill_radiance.png")
const EVIL := preload("res://assets/ui/ill_evil.png")
const SNARED := preload("res://assets/ui/ill_snare.png")
const SOAKED := preload("res://assets/ui/ill_soaked.png")
const WEAKENED := preload("res://assets/ui/ill_frail.png")
const AFTERIMAGE := preload("res://assets/ui/ill_afterimage.png")
const UNHEAL := preload("res://assets/ui/ill_unheal.png")
const WET := preload("res://assets/ui/ill_wet.png")
const SCAR := preload("res://assets/effects/mab_scar.png") ## 다섯 장면. 마지막 장면이 남아 있는 모습
const JUDGED := preload("res://assets/ui/ill_yeh_sin.png")
const HUNTED := preload("res://assets/ui/ill_hunted.png")
const BLOCKED := preload("res://assets/ui/ill_blocked.png")
const PLANTED := preload("res://assets/ui/planted_egg.png")

const CALM_NUMBERS := 10 ## 피해량 숫자가 이보다 많이 떠 있으면 같은 적의 것을 더해서 보여준다.
const MOST_NUMBERS := 16 ## 한꺼번에 띄우는 피해량 숫자의 수. 넘으면 작은 것부터 거둔다.
const SUM_TIME := 0.3 ## 뜬 지 이만큼(초)이 안 된 숫자에만 더한다.
const RAPIER_LIFT := Vector2(0, -16) ## 시에나이드와 도의 [ 절망 ]이 무기를 뻗는 높이
const VEILED := 0.3 ## 붐빌 때 내 캐릭터를 덮는 숫자의 짙기

var clear_view: ClearView
var _numbers: Array[Dictionary] = []
var _busy := false ## 지난 프레임에 그린 것이 있다. 마지막에 한 번 지워야 한다.


func _init() -> void:
	z_index = 2


## turn은 여러 번 베는 스킬에서 몇 번째 베기인지
func strike(kind: String, origin: Vector2, direction: Vector2, reach: float, gray := false, turn := 0) -> void:
	var data: Dictionary = Techs.STRIKES[kind]
	var size := reach / Balance.ATTACK_RANGE # 그림은 data.reach까지 넣은 크기로 그려져 있다.
	reach *= data.reach
	if data.has("sheets"): # 베기마다 그림이 따로 있다.
		var each: String = data.sheets[turn % data.sheets.size()]
		play(each if gray else player.hero.fx(each), origin, direction.angle(), size, gray, direction.x < 0.0)
		return
	if SHEETS.has(kind):
		var at := origin + direction * reach * Balance.SLAM_FORWARD if data.shape == "circle" else origin
		var angle := 0.0 if data.shape == "circle" else direction.angle()
		var sheet := player.luna.sheet(kind)
		if not gray and player.hero.fx(sheet) != sheet: # 커서 몸을 가리므로 뒤에 그린다.
			sheet = player.hero.fx(sheet)
			if sheet in ["dsp_flurry", "dsp_thrust", "dsp_cut"]: # 무기를 든 손의 높이에 맞춘다.
				at += RAPIER_LIFT
			if kind.begins_with("yukhap") or sheet in ["hell_whack", "award_yap", "dsp_flurry", "dsp_thrust", "dsp_cut", "pos_magi"] or kind == "jin_aura" or kind in Taehyeon.FORMS: # 몸을 가리지 않아 그대로 앞에 그린다.
				play(sheet, at, angle, size, false, turn % 2 == 1 if kind in Taehyeon.FORMS else kind in ["jin_aura", "do_slash"] and direction.x < 0.0)
				return
			if sheet.begins_with("sheep_"): # 총구의 불꽃은 몸의 앞에 그린다.
				play(sheet, at + SkinMoves.barrel(direction), angle, size, false, direction.x < 0.0)
				return
			if sheet == "nob_ram": # 던진 시종은 앞에서 날아간다. 왼쪽으로 던져도 거꾸로 서지 않게 뒤집는다.
				play(sheet, at, angle, size, false, direction.x < 0.0)
				return
			play_behind(sheet, at, size, false, Color.WHITE, angle)
			if SHEETS.has(sheet + "_top"): # 몸의 앞에 겹쳐 그리는 몫
				play(sheet + "_top", at, angle, size)
			return
		play(sheet, at, angle, size, gray, turn % 2 == 1 or kind in ["luna_dagger", "do_slash", "water_blade", "jin_aura", "remi_harpoon", "mat_come", "cal_dissect"] and direction.x < 0.0)
		return
	match data.shape:
		"line":
			line(origin, direction, reach * Balance.THRUST_REACH, data.color, gray)
		"circle":
			wave(origin + direction * reach * Balance.SLAM_FORWARD, reach * Balance.SLAM_RADIUS, data.color, gray)
		_:
			slash(origin, direction, reach, data.color, gray)


func slash(origin: Vector2, direction: Vector2, reach: float, color: Color, gray := false) -> void:
	_tell("slash", [origin, direction, reach, color, gray])
	var s := _sprite(SLASH, origin, color)
	s.rotation = direction.angle()
	s.scale = Vector2.ONE * reach / SLASH_RADIUS
	_play(s, gray)


## 다인전에서 양쪽이 저마다 그릴 연출. 다른 사람에게는 보내지 않는다.
func draw_apart(action: Callable) -> void:
	var before := is_echo
	is_echo = true
	action.call()
	is_echo = before


## 나에게는 따로 큰 연출이 보일 때, 다른 사람에게만 보여줄 연출
func show_others(sheet: String, at: Vector2) -> void:
	_tell("play", [sheet, at, 0.0, 1.0, false, false, Color.WHITE])


func _tell(method: String, args: Array) -> void:
	if not is_echo:
		drawn.emit(method, args)


var _pictures := {} ## 요즘 쓴 연출의 그림. 이름 -> 그림. 먼저 쓴 것이 앞에 있다.
const PICTURES_MOST := 24
const PICTURE_SIZE := 262144 ## 이보다 도트가 많은 큰 연출(펼쳐서 1MB)은 들고 있지 않는다.


## 날아가는 작은 것(Flights)을 쏘았다. 내 것은 쏜 스킬이 그리므로 다른 사람에게만 알린다.
func launch(kind: String, from: Vector2, more: Array) -> void:
	if Party.now and not is_echo: # 혼자 할 때는 알릴 사람이 없다.
		_tell("launch", [kind, from, Parcel.pack(more)])


var _award_dice: AwardDice ## 처음 떨어질 때 만든다.


## 공격에서 주사위가 떨어져 구른다. 다인전에서는 모두의 화면에서 똑같이 구른다.
func spill_dice(at: Vector2, way: Vector2, spread: float, count: int, chance: int) -> void:
	_tell("spill_dice", [at, way, spread, count, chance])
	if _award_dice == null:
		_award_dice = AwardDice.new()
		_award_dice.show_behind_parent = true # 피해량 숫자보다 아래
		add_child(_award_dice)
	_award_dice.spill(at, way, spread, count, chance)


## 연출의 그림. 때릴 때마다 파일에서 다시 읽지 않게 요즘 쓴 것은 들고 있는다.
func _picture(sheet: String) -> Texture2D:
	var picture: Texture2D = _pictures.get(sheet)
	if picture == null:
		picture = load("res://assets/effects/%s.png" % sheet)
		if picture.get_width() * picture.get_height() > PICTURE_SIZE:
			return picture
		if _pictures.size() >= PICTURES_MOST:
			_pictures.erase(_pictures.keys()[0])
	else:
		_pictures.erase(sheet)
	_pictures[sheet] = picture
	return picture


## 스킬마다 따로 그린 연출. angle은 도는 각도, mirrored는 위아래를 뒤집어 반대로 벤 것처럼 보이게 한다.
func play(sheet: String, at: Vector2, angle := 0.0, size := 1.0, gray := false, mirrored := false, tint := Color.WHITE) -> void:
	_tell("play", [sheet, at, angle, size, gray, mirrored, tint])
	var data: Array = SHEETS[sheet]
	var s := _sprite(_picture(sheet), at, tint, data[0])
	s.rotation = angle
	s.scale = Vector2.ONE * size
	s.flip_v = mirrored
	_play(s, gray, data[1])


## 스킬의 연출 위에 덧붙이는 꾸밈. 공운루가 베끼는 연출(Mimic)에는 섞이지 않는다.
func adorn(sheet: String, at: Vector2, angle: float, mirrored: bool) -> void:
	_tell("play", [sheet, at, angle, 1.0, false, mirrored, Color.WHITE])
	draw_apart(play.bind(sheet, at, angle, 1.0, false, mirrored))


## 캐릭터의 뒤에 그리는 연출
## is_reversed면 거꾸로 되감는다.
func play_behind(sheet: String, at: Vector2, size := 1.0, is_reversed := false, tint := Color.WHITE, angle := 0.0, mirrored := false) -> void:
	_tell("play_behind", [sheet, at, size, is_reversed, tint, angle, mirrored])
	var data: Array = SHEETS[sheet]
	var s := _sprite(_picture(sheet), at, tint, data[0])
	s.scale = Vector2.ONE * size
	s.rotation = angle
	s.flip_v = mirrored
	s.z_index = BEHIND
	if not is_reversed:
		_play(s, false, data[1])
		return
	add_child(s)
	s.frame = s.hframes - 1
	var tween := s.create_tween()
	tween.tween_property(s, "frame", 0, data[1])
	tween.tween_callback(s.queue_free)


## 베낀 연출(Mimic.draw)을 from에서 turn 방향으로 되풀이한다.
func echo(look: Dictionary, from: Vector2, turn: float, shader: Shader) -> void:
	_tell("echo", [Parcel.pack(look), from, turn, Parcel.pack(shader)])
	var s := _sprite(look.texture, from + look.at.rotated(turn), Color.WHITE, look.frames)
	s.offset = look.offset
	s.scale = look.scale
	s.flip_v = look.flip
	s.rotation = 0.0 if is_nan(look.turn) else turn + look.turn
	s.material = ShaderMaterial.new()
	s.material.shader = shader
	_play(s, false, look.time)


## 앞으로 날아가는 연출
func fly(sheet: String, from: Vector2, direction: Vector2, length: float, time: float, tint := Color.WHITE, size := 1.0) -> void:
	_tell("fly", [sheet, from, direction, length, time, tint, size])
	var data: Array = SHEETS[sheet]
	var s := _sprite(_picture(sheet), from, tint, data[0])
	s.rotation = direction.angle()
	s.scale = Vector2.ONE * size
	s.flip_v = direction.x < 0.0 # 왼쪽으로 날아가도 뒤집혀 보이지 않게 한다.
	_play(s, false, time)
	s.create_tween().tween_property(s, "position", from + direction * length, time)


## 두 자리를 잇는 빛줄기. 굵기는 그대로 두고 길이만 늘인다.
func span(sheet: String, from: Vector2, to: Vector2) -> void:
	_tell("span", [sheet, from, to])
	var data: Array = SHEETS[sheet]
	var s := _sprite(_picture(sheet), (from + to) / 2.0, Color.WHITE, data[0])
	s.rotation = from.angle_to_point(to)
	s.scale = Vector2(maxf(from.distance_to(to), 1.0) * data[0] / s.texture.get_width(), 1.0)
	_play(s, false, data[1])


## 앞으로 길게 찌르는 궤적
func line(origin: Vector2, direction: Vector2, length: float, color := Color.WHITE, gray := false) -> void:
	_tell("line", [origin, direction, length, color, gray])
	var s := _sprite(THRUST, origin, color)
	s.offset.x = THRUST.get_width() / 8.0 # 그림의 왼쪽 끝이 캐릭터에 오게 한다.
	s.rotation = direction.angle()
	s.scale = Vector2(length / THRUST_LENGTH, 1.0)
	_play(s, gray)


## 둥글게 퍼지는 충격파
func wave(center: Vector2, radius: float, color := Color.WHITE, gray := false) -> void:
	_tell("wave", [center, radius, color, gray])
	var s := _sprite(SLAM, center, color)
	s.scale = Vector2.ONE * radius / SLAM_RADIUS
	_play(s, gray)


func _sprite(texture: Texture2D, at: Vector2, color: Color, frames := 4) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = texture
	s.hframes = frames
	s.position = at
	s.modulate = color
	s.show_behind_parent = true # 피해량 숫자가 항상 궤적 위에 보이게 한다.
	return s


func _play(s: Sprite2D, gray: bool, time := SLASH_TIME) -> void:
	if not is_echo:
		mimic.draw(s, time)
	if gray:
		s.material = ShaderMaterial.new()
		s.material.shader = HeroSprite.GRAY
	add_child(s)
	var tween := s.create_tween()
	tween.tween_property(s, "frame", s.hframes - 1, time)
	tween.tween_callback(s.queue_free)


## 유리가 깨지듯 조각이 흩어진다.
func shatter(at: Vector2) -> void:
	_tell("shatter", [at])
	var glass := CPUParticles2D.new()
	glass.position = at
	glass.texture = preload("res://assets/sprites/glass.png")
	glass.amount = 36
	glass.lifetime = 0.9
	glass.one_shot = true
	glass.explosiveness = 1.0
	glass.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	glass.emission_rect_extents = Vector2(70, 24)
	glass.spread = 180.0
	glass.initial_velocity_min = 60.0
	glass.initial_velocity_max = 170.0
	glass.gravity = Vector2(0, 380)
	glass.angular_velocity_min = -500.0
	glass.angular_velocity_max = 500.0
	glass.scale_amount_min = 1.0
	glass.scale_amount_max = 2.0
	glass.finished.connect(glass.queue_free)
	add_child(glass)
	glass.emitting = true


## 적이 받은 피해량. 붐비면 같은 적의 것은 더하고, 큰 것만 남긴다.
func damage(enemy: Enemy, offset: Vector2, amount: float, color: Color, font_size := 32) -> void:
	var at := enemy.position + offset
	if tells_numbers:
		_tell("number", [at, Tally.short(amount), color, NUMBER_TIME, font_size])
	var shown := _numbers.filter(func(n): return n.has("amount"))
	if shown.size() >= CALM_NUMBERS:
		for n: Dictionary in shown:
			if n.who == enemy.get_instance_id() and n.age < SUM_TIME:
				if amount > n.amount:
					n.color = color
				n.size = maxi(n.size, font_size)
				n.amount += amount
				n.text = Tally.short(n.amount)
				return
	if shown.size() >= MOST_NUMBERS:
		var least: Dictionary = shown.reduce(func(a, b): return a if a.amount <= b.amount else b)
		if amount <= least.amount:
			return
		_numbers.erase(least)
	_numbers.append({"pos": at, "text": Tally.short(amount), "color": color, "age": 0.0, "time": NUMBER_TIME, "size": font_size, "who": enemy.get_instance_id(), "amount": amount})


func number(at: Vector2, text: String, color: Color, time := NUMBER_TIME, font_size := 32) -> void:
	if tells_numbers:
		_tell("number", [at, text, color, time, font_size])
	_numbers.append({"pos": at, "text": text, "color": color, "age": 0.0, "time": time, "size": font_size})


func _process(delta: float) -> void:
	var busy := not _numbers.is_empty() or not summons.is_empty() or _counting() or _guarding() > 0.0 or not enemies.is_empty()
	if not busy and not _busy:
		return
	_busy = busy
	for n in _numbers:
		n.age += delta
	_numbers = _numbers.filter(func(n): return n.age < n.time)
	queue_redraw()


## 보호막과 방패가 더 막을 수 있는 피해
func _guarding() -> float:
	return player.shield + player.office.despair_shield + player.terra.plate


## 흐트러짐 남은 시간을 보여줄 때
func _counting() -> bool:
	return player.is_staggered() and not player.dead


func _draw() -> void:
	if _guarding() > 0.0:
		_draw_shield()
	for enemy in enemies:
		_draw_ills(enemy)
	for enemy in enemies:
		if enemy is RuinMob and enemy.kind == "watcher":
			_draw_watcher(enemy)
	for ally in summons:
		_draw_ally(ally)
	_draw_wounds()
	var body := clear_view.body_rect().grow(4.0) if clear_view and clear_view.is_crowded else Rect2()
	for n in _numbers:
		var t: float = n.age / n.time
		var pop := 1.0 + 0.5 * maxf(1.0 - t * 6.0, 0.0)
		var at: Vector2 = n.pos + Vector2(0, -18.0 - 14.0 * t)
		_draw_text(at, n.text, n.size, n.color, pop, VEILED if n.has("amount") and body.has_point(at) else 1.0)
	if _counting():
		_draw_text(player.position + Vector2(0, 13), "MP %d" % ceili(player.mp) if player.luna.is_holding else "%.1f" % player.stagger_left, 24, UiKit.GOLD)


## 방어: 캐릭터를 감싼 보호막과 남은 양
func _draw_shield() -> void:
	draw_set_transform(Vector2.ZERO)
	var center := player.position.round() + Vector2(0, -11)
	draw_ward(self, center)
	_draw_text(center + Vector2(0, -21), Tally.short(ceilf(_guarding())), 24, Color("9fd0f0"))


## 캐릭터를 감싼 보호막의 고리
static func draw_ward(on: CanvasItem, center: Vector2) -> void:
	for i in 40:
		var at := center + Vector2.from_angle(TAU * i / 40.0) * Vector2(15, 18)
		on.draw_rect(Rect2(at.round(), Vector2(1, 1) * (2.0 if i % 5 == 0 else 1.0)), Color("9fd0f0"))


## 상태 이상: 적의 머리 위에 색이 다른 작은 점으로 보여준다. 죄와 매혹은 쌓인 수만큼 점이 늘어난다.
func _draw_ills(enemy: Enemy) -> void:
	if enemy.modulate.a < 0.5 or enemy.is_unseen():
		return
	var ills := enemy.ills
	var team := enemy.shared # 같은 팀이 건 것도 내 공격에 뜻이 있으므로 함께 보여준다.
	var dots: Array[Color] = []
	if ills.bleed + team.bleed > 0.0:
		dots.append(Color("e5443a"))
	if ills.spore > 0.0:
		dots.append(Color("b8d070"))
	if ills.rupture > 0.0:
		dots.append(Color("a874e0"))
	if ills.sink + team.sink > 0.0:
		dots.append(Color("4f8ff0"))
	if ills.slime + team.slime > 0.0:
		dots.append(Color("ff9ac8"))
	for i in ills.charm:
		dots.append(Color("f2cf3c"))
	for i in ills.sin:
		dots.append(Color("ffffff"))
	if ills.poison > 0.0:
		dots.append(SeoluiSkills.POISON_COLOR)
	if ills.collapse + team.collapse > 0.0:
		dots.append(SeonghyeonSkills.STEEL)
	if ills.rust + team.rust > 0.0:
		dots.append(Color("aab2c4"))
	if ills.hushed + team.hushed > 0.0:
		dots.append(Color("ffe08a"))
	if ills.heavy > 0.0:
		dots.append(Color("b89a5a"))
	if ills.foretold + team.foretold > 0.0:
		dots.append(Color("d0b0ff"))
	if ills.bind + team.bind > 0:
		dots.append(Color("8a6cf0"))
	for i in maxi(ills.crescendo, team.crescendo):
		dots.append(Color("7cd0ff"))
	for i in maxi(ills.decrescendo, team.decrescendo):
		dots.append(Color("2c5ca8"))
	if ills.fear + team.fear > 0: # 공포는 쌓인 만큼 숫자로
		_draw_text(enemy.position + Vector2(9, -enemy.height() + 1.0), str(maxi(ills.fear, team.fear)), 24, PilhyeonSkills.DREAD_COLOR)
	if ills.tremor > 0:
		_draw_text(enemy.position + Vector2(-9, -enemy.height() + 1.0), str(ills.tremor), 24, SeonghyeonSkills.STEEL)
	if ills.scorch + team.scorch > 0:
		_draw_text(enemy.position + Vector2(0, -enemy.height() - 9.0), str(maxi(ills.scorch, team.scorch)), 24, TerraSkills.FIRE_COLOR if ills.burst <= 0.0 else Color("ffffff"))
	if ills.radiance > 0:
		var side := enemy.position + Vector2(-12, -enemy.height() - 9.0)
		draw_set_transform(Vector2.ZERO)
		draw_texture(RADIANT, (side + Vector2(-9, -7)).round())
		_draw_text(side + Vector2(3, 0), str(ills.radiance), 24, Ceres.RADIANCE)
	if ills.evil + team.evil > 0:
		var side := enemy.position + Vector2(11, -enemy.height() - 9.0)
		draw_set_transform(Vector2.ZERO)
		draw_texture(EVIL, (side + Vector2(-16, -10)).round())
		_draw_text(side + Vector2(5, 0), str(maxi(ills.evil, team.evil)), 24, Color("e88878"))
	if ills.yeh_sin > 0:
		var side := enemy.position + Vector2(-12, -enemy.height() - 21.0)
		draw_set_transform(Vector2.ZERO)
		draw_texture(JUDGED, (side + Vector2(-9, -7)).round())
		_draw_text(side + Vector2(4, 0), str(ills.yeh_sin), 24, Color("ff9484"))
	if ills.despair > 0:
		var side := enemy.position + Vector2(11, -enemy.height() - 21.0)
		draw_set_transform(Vector2.ZERO)
		draw_texture(Siren.DESPAIR_ICON, (side + Vector2(-9, -7)).round())
		_draw_text(side + Vector2(6, 0), str(ills.despair), 24, Siren.DESPAIR)
	if ills.scar + team.scar > 0.0: # 메이블의 흉터: 몸에 그어진 짧은 금빛 칼자국
		draw_set_transform(Vector2.ZERO)
		var middle := (enemy.position + Vector2(0, -enemy.height() * 0.45)).round()
		draw_texture_rect_region(SCAR, Rect2(middle - Vector2(12, 12), Vector2(24, 24)), Rect2(96, 0, 24, 24))
	if player.passive("king") > 0.0 and not SaveData.hides_hp and not enemy.is_thing:
		_draw_text(enemy.position + Vector2(0, 11), Tally.short(maxf(ceilf(enemy.hp), 1.0)), 24, Color("ffe9a8"))
	draw_set_transform(Vector2.ZERO)
	var top := enemy.position + Vector2(0, -enemy.height() - 15.0)
	var icons: Array[Texture2D] = [] # 레이가 남긴 것은 작은 그림으로
	if ills.hunted > 0:
		icons.append(HUNTED)
	if ills.wet + team.wet > 0.0:
		icons.append(WET)
	if ills.tj_ghost:
		icons.append(Timje.GHOST_ICON)
	if ills.tj_frail + team.tj_frail > 0.0:
		icons.append(Timje.FRAIL_ICON)
	if ills.sis_mark + team.sis_mark > 0.0:
		icons.append(Sisya.MARK_ICON)
	var results := maxi(ills.jg_result, team.jg_result)
	if results > 0:
		icons.append(Jagong.RESULT_ICON)
	elif ills.jg_gauge > 0:
		icons.append(Jagong.GAUGE_ICON)
	if ills.jr_swift > 0:
		icons.append(Jaro.SWIFT_ICON)
	if ills.jr_break > 0:
		icons.append(Jaro.BREAK_ICON)
	if ills.ana_frail + team.ana_frail > 0.0:
		icons.append(Anastasia.FRAIL_ICON)
	if ills.crumble + team.crumble > 0:
		icons.append(Remiel.CRUMBLE_ICON)
	if enemy == player.remiel.hooked:
		icons.append(Remiel.HOOK_ICON)
	if ills.afterimage > 0.0:
		icons.append(AFTERIMAGE)
	if ills.unheal + team.unheal > 0.0:
		icons.append(UNHEAL)
	if ills.swan or team.swan:
		icons.append(Siren.SWAN_ICON)
	if ills.song > 0.0:
		icons.append(Siren.SONG_ICON)
	if ills.ptsd > 0.0:
		icons.append(Siren.PTSD_ICON)
	if ills.watched + team.watched > 0.0:
		icons.append(WATCHED)
	if ills.exposed + team.exposed > 0.0:
		icons.append(EXPOSED)
	if ills.blocked + team.blocked > 0.0:
		icons.append(BLOCKED)
	for kind in ills.cuts():
		icons.append(Rei.CUT_ICONS[kind])
	_draw_icons(top - Vector2(0, 10.0 if ills.plum > 0 else 0.0), icons)
	if ills.yo_trace > 0: # 시오미 요루의 잔상
		var side := enemy.position + Vector2(0, -enemy.height() - (28.0 if icons or ills.plum > 0 or ills.scorch + team.scorch > 0 else 16.0))
		draw_set_transform(Vector2.ZERO)
		draw_texture(Yoru.TRACE_ICON, (side + Vector2(-9 - 2 * str(ills.yo_trace).length(), -8)).round())
		_draw_text(side + Vector2(5, 0), str(ills.yo_trace), 24, Yoru.DEEP if Yoru.is_deep(enemy) else Yoru.TRACE)
	for i in ills.plum: # 매화는 꽃잎으로
		draw_texture(ROSE if player.hero.costume == "seolui_bride" else PETAL, (enemy.position + Vector2((i - ills.plum / 2.0) * 9.0, -enemy.height() - 16.0)).round())
	var at := (enemy.position + Vector2(-2.5 * dots.size(), -enemy.height() - 6.0)).round()
	for i in dots.size():
		draw_rect(Rect2(at + Vector2(i * 5, 0), Vector2(5, 5)), UiKit.NIGHT)
		draw_rect(Rect2(at + Vector2(i * 5 + 1, 1), Vector2(3, 3)), dots[i])


func _draw_icons(top: Vector2, icons: Array[Texture2D]) -> void:
	var width := -1.0
	for icon in icons:
		width += icon.get_width() + 1.0
	var at := (top - Vector2(width / 2.0, 4.5)).round()
	for icon in icons:
		draw_texture(icon, at - Vector2(0, maxf(icon.get_height() - 9.0, 0.0))) # 큰 그림은 위로 자란다.
		at.x += icon.get_width() + 1.0


## 보스 레이가 나에게 건 것, 아야오에게서 묻은 명암, 감고 있는 붕대
func _draw_wounds() -> void:
	draw_set_transform(Vector2.ZERO)
	var rei := player.rei
	var icons: Array[Texture2D] = []
	if rei.exposed_left > 0.0:
		icons.append(EXPOSED)
	if rei.blocked_left > 0.0:
		icons.append(BLOCKED)
	if rei.cut_left > 0.0:
		icons.append(Rei.CUT_ICONS[rei.cut])
	if player.ceres.weak_left > 0.0:
		icons.append(WEAKENED)
	if player.boss_wet_left > 0.0:
		icons.append(SOAKED)
	if player.stained_left > 0.0:
		icons.append(STAINED[player.stained])
	for i in player.mable.scars:
		icons.append(Mable.SCAR_ICON)
	if player.timje.shock_left > 0.0:
		icons.append(Timje.SHOCK_ICON)
	if player.anastasia.frail_left > 0.0:
		icons.append(Anastasia.FRAIL_ICON)
	if player.siren.weak_left > 0.0:
		icons.append(Siren.SWAN_ICON)
	if player.siren.lull_left > 0.0:
		icons.append(Siren.SONG_ICON)
	if player.siren.spear_left > 0.0:
		icons.append(SNARED)
	if player.siren.despair > 0:
		var at := player.position + Vector2(0, -50)
		draw_texture(Siren.DESPAIR_ICON, (at + Vector2(-10, -7)).round())
		_draw_text(at + Vector2(6, 0), str(player.siren.despair), 24, Siren.DESPAIR)
		draw_set_transform(Vector2.ZERO)
	for i in player.werna.bandage:
		icons.append(Werna.BANDAGE_ICON)
	_draw_icons(player.position + Vector2(0, -36), icons)


## 어둠파수꾼: 머리 위의 큰 체력바와, 몸에 심긴 알이 깨어날 때까지 남은 시간
func _draw_watcher(enemy: RuinMob) -> void:
	draw_set_transform(Vector2.ZERO)
	var at := (enemy.position + Vector2(-26, -enemy.height() - 2.0)).round()
	draw_rect(Rect2(at, Vector2(52, 6)), UiKit.NIGHT)
	draw_rect(Rect2(at + Vector2(1, 1), Vector2(50, 4)), Color("3a2030"))
	draw_rect(Rect2(at + Vector2(1, 1), Vector2(ceilf(50.0 * clampf(enemy.hp / enemy.max_hp, 0.0, 1.0)), 4)), UiKit.HP)
	if enemy.host:
		var top := enemy.host.position.round() + Vector2(0, -62)
		draw_texture(PLANTED, top + Vector2(-15, -9))
		_draw_text(top + Vector2(8, 3), "%d" % ceili(enemy.egg_left), 32, Color("c8bcff"))


func _draw_ally(ally: Summon) -> void:
	var at := ally.name_spot()
	_draw_text(at, ally.title, 24, Color("cfe0ff"))
	if player.inventory.effect("brooch") > 0.0:
		_draw_text(at + Vector2(0, -9), " ".join(PlayerStats.ORDER.map(func(stat): return "%s%d" % [PlayerStats.NAMES[stat].left(1), int(ally.stats.total(stat))])), 24, UiKit.CREAM)
	draw_set_transform(Vector2.ZERO) # 글자를 그리며 바뀐 좌표를 되돌린다.
	draw_rect(Rect2(at + Vector2(-9, 2), Vector2(18, 3)), UiKit.NIGHT)
	draw_rect(Rect2(at + Vector2(-8, 3), Vector2(ceilf(16.0 * ally.hp / ally.stats.max_hp()), 1)), UiKit.HP)
	var guard := ally.shield + ally.plate + ally.cover
	if guard > 0.0:
		draw_rect(Rect2(at + Vector2(-9, 5), Vector2(ceilf(minf(guard / ally.stats.max_hp(), 1.0) * 18.0), 1)), Color("9fd0f0"))
	if ally.nerve > 0.0:
		draw_rect(Rect2(at + Vector2(-8, 4), Vector2(ceilf(16.0 * ally.nerve / Balance.NERVE_MAX), 1)), Color("4f86ff"))


var _lines := {} ## 글자의 크기와 글 -> 짜 놓은 줄. 같은 글자를 프레임마다 다시 짜지 않는다.
const LINES_MOST := 300


## 카메라가 확대하므로 글자는 크게 그린 뒤 줄여서 선명하게 한다.
func _draw_text(at: Vector2, text: String, font_size: int, color: Color, pop := 1.0, depth := 1.0) -> void:
	var font := UiKit.BOLD if font_size >= 32 else UiKit.REGULAR
	var key := "%d %s" % [font_size, text]
	var line: TextLine = _lines.get(key)
	if line == null:
		if _lines.size() >= LINES_MOST:
			_lines.clear()
		line = TextLine.new()
		line.width = 800
		line.alignment = HORIZONTAL_ALIGNMENT_CENTER
		line.add_string(text, font, font_size)
		_lines[key] = line
	draw_set_transform(at, 0.0, Vector2.ONE * pop / Balance.BASE_ZOOM)
	var corner := Vector2(-400, -line.get_line_ascent())
	line.draw_outline(get_canvas_item(), corner, 12, Color(UiKit.NIGHT, depth))
	line.draw(get_canvas_item(), corner, Color(color, color.a * depth))
