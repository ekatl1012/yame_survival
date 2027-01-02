class_name SkillCard
extends Button
## 스킬을 쓰는 장면이 그려진 카드. 위에 MP와 이름, 아래에 피해와 쿨타임이 있다.

const LOCK := preload("res://assets/ui/lock.png")
const SIZE := Vector2(258, 306)
const BAND := 42.0
## 카드 테두리와 이름 띠의 색
const COLORS := {
	"basic": Color("f59a34"), "cleave": Color("f2cf5c"), "thrust": Color("7cc4ea"), "slam": Color("ecae68"),
	"coward": Color("b58cf0"), "jab": Color("e0905a"), "lance": Color("7cc4ea"),
	"sword": Color("cac8d0"), "spear": Color("cac8d0"), "hammer": Color("cac8d0"),
	"split": Color("b58cf0"), "beat": Color("ff6a50"), "stone": Color("dcc496"), "guard": Color("7cc4ea"), "travel": Color("6cd8b8"),
	"step": Color("a98ae0"), "breath": Color("a98ae0"), "danji": Color("a98ae0"),
	"whack": Color("e5584a"), "mud": Color("e5584a"),
	"whip": Color("cfdbe8"), "grasp": Color("cfdbe8"), "bond": Color("cfdbe8"),
	"clock": Color("f0e4c4"), "ground": Color("f0e4c4"), "harpoon": Color("f0e4c4"),
	"cloud": Color("f2b8a8"), "curtain": Color("f2b8a8"), "cloudcut": Color("f2b8a8"),
	"gold": Color("f2c23c"), "crossing": Color("f2c23c"), "carry": Color("f2c23c"),
	"yap": Color("e0504a"), "tanu_slam": Color("e0504a"), "tanu_heart": Color("e0504a"), "unpack1": Color("e0504a"),
	"flame": Color("6c9cf4"), "inferno": Color("6c9cf4"), "wheel": Color("6c9cf4"), "deathfire": Color("6c9cf4"),
	"ram": Color("d0b484"), "harden_up": Color("d0b484"), "solid": Color("d0b484"),
	"soul": Color("a48cf0"), "grip": Color("a48cf0"), "eclipse": Color("a48cf0"), "domain": Color("a48cf0"),
	"resonance": Color("7cb4e8"), "sharpen": Color("7cb4e8"), "accel": Color("7cb4e8"), "grand": Color("7cb4e8"),
	"galla": Color("8fe6e0"), "snail": Color("8fe6e0"), "kynee": Color("8fe6e0"), "glance": Color("8fe6e0"), "monster": Color("8fe6e0"), "syzygy": Color("8fe6e0"), "existence": Color("d4dce2"),
	"ray": Color("f4d070"), "lightstep": Color("f4d070"), "voice": Color("f4d070"), "bookmark": Color("f4d070"), "meteor": Color("f4d070"), "branch": Color("f4d070"),
	"fork_spoon": Color("5cc8f4"), "wave_grace": Color("5cc8f4"), "castle_grace": Color("5cc8f4"), "castle_fall": Color("5cc8f4"), "replica": Color("5cc8f4"),
	"knife": Color("b8b4c4"), "throw": Color("b8b4c4"), "space_dagger": Color("b8b4c4"), "shade": Color("b8b4c4"), "whisper": Color("b8b4c4"), "tale": Color("b8b4c4"), "arayasaki": Color("b8b4c4"),
	"yukhap": Color("e8a4d0"), "scabbard": Color("e8a4d0"), "sakjal": Color("e8a4d0"), "taesan": Color("e8a4d0"), "wolnyeo": Color("e8a4d0"), "plunge": Color("8cc8ff"), "seolui_cqc": Color("e8a4d0"),
	"crush": Color("7fd8d0"), "seong_slam": Color("7fd8d0"), "guard_up": Color("7fd8d0"), "suplex": Color("7fd8d0"), "seong_cqc": Color("7fd8d0"),
	"jin_aura": Color("a8a8ec"), "jin_baek": Color("a8a8ec"), "jin_space": Color("a8a8ec"), "jin_iai": Color("a8a8ec"), "jin_crescent": Color("a8a8ec"), "jin_small": Color("a8a8ec"), "jin_giant": Color("a8a8ec"), "jin_true": Color("a8a8ec"), "jin_wheel": Color("a8a8ec"),
	"yeh_sword": Color("d8dcf0"), "yeh_flame": Color("d8dcf0"), "yeh_verdict": Color("d8dcf0"), "yeh_judge_time": Color("d8dcf0"), "yeh_rampage": Color("e82c40"), "yeh_butcher": Color("e82c40"), "yeh_slay_time": Color("e82c40"), "yeh_myeol": Color("f07a80"), "yeh_sal": Color("f07a80"), "yeh_advent": Color("f07a80"),
	"mab_split": Color("e4d49c"), "mab_parry": Color("e4d49c"), "mab_shred": Color("e4d49c"),
	"sila_hwa": Color("b01c26"), "sila_hyeol": Color("b01c26"), "sila_geom": Color("b01c26"), "sila_gi": Color("b01c26"), "sila_135": Color("b01c26"),
	"ric_smash": Color("e8b23c"), "ric_sweep": Color("e8b23c"), "ric_steal": Color("e8b23c"), "ric_pendant": Color("e8b23c"), "ric_knowledge": Color("e8b23c"),
	"cal_dissect": Color("d8303c"), "cal_rib": Color("d8303c"), "cal_bathe": Color("d8303c"), "cal_melody": Color("d8303c"), "cal_closing": Color("d8303c"),
	"chh_sword": Color("5c8ce0"), "chh_song": Color("5c8ce0"), "chh_fleet": Color("5c8ce0"), "chh_sunsal": Color("5c8ce0"), "chh_samgeom": Color("5c8ce0"), "chh_pacheon": Color("5c8ce0"), "chh_samyeon": Color("5c8ce0"),
	"tj_mak": Color("e8ecf4"), "tj_magi": Color("e8ecf4"), "tj_charge": Color("e8ecf4"), "tj_gi": Color("e8ecf4"), "tj_lance": Color("e8ecf4"), "tj_shard": Color("e8ecf4"), "tj_flow": Color("e8ecf4"),
	"ana_shot": Color("a01c28"), "ana_focus": Color("a01c28"), "ana_duel": Color("a01c28"), "ana_heart": Color("a01c28"),
	"yj_sword": Color("6e8a4e"), "yj_thunder": Color("6e8a4e"), "yj_breath": Color("6e8a4e"), "yj_zero": Color("6e8a4e"),
	"sis_cross": Color("7fa8e0"), "sis_dance": Color("7fa8e0"), "sis_prelude": Color("7fa8e0"), "sis_lunch": Color("7fa8e0"), "sis_requiem": Color("7fa8e0"),
	"el_bolt": Color("7078c8"), "el_over": Color("7078c8"), "el_form": Color("7078c8"), "el_again": Color("7078c8"), "el_fall": Color("7078c8"), "el_maze": Color("7078c8"), "el_weave": Color("7078c8"),
	"sw_sword": Color("8a2a2a"), "sw_pierce": Color("8a2a2a"), "sw_cleave": Color("8a2a2a"), "sw_rend": Color("8a2a2a"), "sw_space": Color("8a2a2a"), "sw_mace": Color("8a2a2a"), "sw_shots": Color("8a2a2a"), "sw_burst": Color("8a2a2a"), "sw_hole": Color("8a2a2a"), "sw_thorn": Color("8a2a2a"), "sw_blade": Color("8a2a2a"), "sw_one": Color("8a2a2a"), "sw_two": Color("8a2a2a"), "sw_three": Color("8a2a2a"),
	"jg_command": Color("a3121c"), "jg_quick": Color("a3121c"), "jg_plan": Color("a3121c"), "jg_star": Color("a3121c"), "jg_hush": Color("a3121c"), "jg_oh": Color("a3121c"), "jg_read": Color("a3121c"),
	"jr_zon": Color("f0e020"), "jr_sunbo": Color("f0e020"), "jr_pyo": Color("f0e020"), "jr_chuk": Color("f0e020"), "jr_howi": Color("f0e020"), "jr_nun": Color("f0e020"), "jr_unhae": Color("f0e020"), "jr_unhae_e": Color("f0e020"),
	"yo_two": Color("4a68d0"), "yo_three": Color("4a68d0"), "yo_void": Color("4a68d0"), "yo_end": Color("4a68d0"), "yo_rift": Color("4a68d0"),
	"remi_cut": Color("c4182c"), "remi_harpoon": Color("c4182c"), "remi_flash": Color("c4182c"), "remi_blood": Color("c4182c"), "remi_family": Color("c4182c"), "remi_border": Color("e4e2e6"), "remi_exist": Color("c4182c"),
	"mat_come": Color("9a5ce8"), "mat_spin": Color("9a5ce8"), "mat_fun": Color("9a5ce8"), "mat_stamp": Color("9a5ce8"), "mat_bullseye": Color("9a5ce8"), "mat_unwrap1": Color("f08a34"), "mat_unwrap2": Color("f08a34"), "mat_unwrap3": Color("f08a34"),
	"srn_sword": Color("bcb0f6"), "srn_teleport": Color("bcb0f6"), "srn_spear": Color("bcb0f6"), "srn_requiem": Color("c04cb0"), "srn_strait": Color("c04cb0"),
	"blood_lance": Color("b02848"), "blood_bite": Color("b02848"), "blood_thorn": Color("b02848"), "blood_chain": Color("b02848"), "blood_rain": Color("b02848"), "blood_veil": Color("b02848"), "false_don": Color("b02848"),
	"colpi": Color("f0b030"), "coniglio": Color("f0b030"), "cervo": Color("f0b030"), "elefante": Color("f0b030"), "disposal": Color("f0b030"),
	"iron_wire": Color("c4ccdc"), "iron_dust": Color("c4ccdc"), "barbed_wire": Color("c4ccdc"), "iron_beads": Color("c4ccdc"), "chain_spike": Color("c4ccdc"), "iron_recall": Color("c4ccdc"), "crush_iron": Color("c4ccdc"), "girders": Color("c4ccdc"), "silver_stage": Color("c4ccdc"),
	"twin_blades": Color("f4559c"), "body_cut": Color("f4559c"), "func_block": Color("f4559c"), "quirk_cut": Color("f4559c"),
	"holy": Color("b4e4ea"), "aid": Color("b4e4ea"), "smoke": Color("b4e4ea"), "holy_form": Color("b4e4ea"),
	"good_faith": Color("e8c060"), "face_it": Color("e8c060"), "bloom_field": Color("e8c060"), "warm_wool": Color("e8c060"), "firm_bandage": Color("e8c060"), "stitch": Color("e8c060"),
	"bang": Color("78b8f0"), "bang_bang": Color("78b8f0"), "fireworks": Color("78b8f0"), "bang_rapid": Color("78b8f0"),
	"luna_dagger": Color("f0ead8"), "luna_beam": Color("f0ead8"), "luna_medusa": Color("f0ead8"), "luna_gaze": Color("f0ead8"), "luna_unseal": Color("a8a8b4"), "luna_chaos": Color("a8a8b4"),
	"sie_seal": Color("a8d0e4"), "sie_guard": Color("a8d0e4"), "sie_heal": Color("a8d0e4"), "sie_gungnir": Color("a8d0e4"), "sie_breath": Color("a8d0e4"), "sie_inferno": Color("a8d0e4"), "sie_light": Color("a8d0e4"), "do_slash": Color("8c7cac"), "do_wave": Color("8c7cac"), "do_call": Color("8c7cac"),
	"water_blade": Color("6cb0ff"), "water_spear": Color("6cb0ff"), "vector_shot": Color("6cb0ff"), "water_prison": Color("6cb0ff"), "vector_ripper": Color("6cb0ff"),
	"dabi_toss": Color("5cb8ff"), "dabi_spread": Color("5cb8ff"), "dabi_run": Color("5cb8ff"), "dabi_inferno": Color("5cb8ff"),
	"unpack2": Color("e0504a"), "unpack3": Color("e0504a"), "scent": Color("e0504a"), "bullseye": Color("e0504a"),
	"total_eclipse": Color("a48cf0"),
	"release": Color("b4e4ea"),
	"telekinesis": Color("f4d070"), "kindle": Color("f4d070"), "sparks": Color("f4d070"),
}

var star: Dictionary


## is_offer면 아직 열지 않은 스킬도 고를 수 있는 것으로 밝게 그린다.
func _init(player: Player, new_star: Dictionary, is_offer := false) -> void:
	star = new_star
	var info := Techs.skill_info(star)
	var open := is_offer or player.techs.is_open(star)
	var color: Color = COLORS[info.picture]
	custom_minimum_size = SIZE
	size = SIZE
	focus_mode = Control.FOCUS_NONE
	for state in ["normal", "hover", "pressed", "disabled"]:
		add_theme_stylebox_override(state, UiKit.box(UiKit.NIGHT, color, false, Vector2.ZERO))

	var band := ColorRect.new()
	band.color = color
	_put(band, Rect2(9, 12, SIZE.x - 18, BAND - 6))
	var wide := UiKit.REGULAR.get_string_size(info.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	var name_label := UiKit.label(info.name, 24, UiKit.NIGHT)
	if wide > SIZE.x - 24: # 긴 이름은 띠에 들어가게 줄인다.
		name_label.add_theme_font_override("font", UiKit.BOLD)
		name_label.add_theme_font_size_override("font_size", 16)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.clip_text = true
	_put(name_label, Rect2(12, 12, SIZE.x - 24, BAND - 6))

	var picture := UiKit.icon(Techs.art(info.picture), 3, Color.WHITE if open else Color(0.3, 0.28, 0.3))
	_put(picture, Rect2((SIZE.x - 192) / 2, 54, 192, 144))
	if not open:
		_put(UiKit.icon(LOCK, 4, UiKit.CREAM), Rect2((SIZE.x - 192) / 2, 54, 192, 144))

	var lines: Array[String] = []
	if star.has("space"):
		var bounds := player.stats.strike_range(star.space)
		lines.append("피해 %s~%s" % [Tally.short(maxf(bounds[0], 1.0)), Tally.short(bounds[1])])
		lines.append("쿨타임 %s초" % _short(Balance.STRIKE_COOLDOWN[star.space]))
	elif star.has("skill"):
		lines.append(info.get("card_cost", "MP %s" % _short(info.mp)))
		lines.append(info.get("card_again", Techs.rest(info)))
	else:
		lines.append("MP %s" % _short(info.mp))
		lines.append("웨이브마다 한 번")
	for i in lines.size():
		var line := UiKit.label(lines[i], 24, color if i == 0 else UiKit.CREAM)
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_put(line, Rect2(12, 206 + i * 32, SIZE.x - 24, 30))
	if player.techs.is_chosen(star):
		add_note("사용 중")


## 카드 맨 아래의 한 줄
func add_note(text: String) -> void:
	var note := UiKit.label(text, 24, UiKit.GOLD)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_put(note, Rect2(12, 268, SIZE.x - 24, 30))


func _put(c: Control, rect: Rect2) -> void:
	c.position = rect.position
	c.custom_minimum_size = rect.size
	c.size = rect.size
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)


static func _short(value: float) -> String:
	return String.num(value, 1).trim_suffix(".0")
