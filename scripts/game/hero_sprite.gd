class_name HeroSprite
extends Node2D
## 겹친 도트(몸, 피부, 머리, 눈, 장비, 흐트러짐 균열)로 그리는 캐릭터. 원점은 발밑.

const LAYERS: Array[String] = [
	"base", "dye", "bare", "skin", "skull", "face", "lash", "eyes", "eyes2", "hair",
	"clothes", "lock_line", "locks", "shoes", "accessory", "head", "weapon", "glow", "ringing", "cracks",
]
const HEAD_LAYERS := ["skull", "face", "lash", "eyes", "eyes2", "hair", "lock_line", "locks", "head"] ## 체격이 달라도 머리와 함께 통째로 움직이는 겹
const HAND_LAYERS := ["weapon", "glow", "ringing"] ## 손을 따라 움직이는 겹
const TONES := {"skin": ["skin", "bare", "face"], "hair": ["hair", "locks"], "eyes": ["eyes"], "eyes2": ["eyes2"]} ## 고른 색 -> 그 색으로 물드는 겹
const TEXTURES := {
	"skin": preload("res://assets/sprites/look/hands.png"),
	"clothes": preload("res://assets/sprites/hero_clothes.png"),
	"shoes": preload("res://assets/sprites/hero_shoes.png"),
	"accessory": preload("res://assets/sprites/hero_accessory.png"),
	"head": preload("res://assets/sprites/hero_head.png"),
	"weapon": preload("res://assets/sprites/hero_weapon.png"),
	"glow": preload("res://assets/sprites/worn_patience_glow.png"),
	"ringing": preload("res://assets/sprites/worn_resonance_lit.png"),
	"cracks": preload("res://assets/sprites/hero_cracks.png"),
}
## 따로 그린 모습이 있는 아이템. 없는 아이템은 칸마다 같은 그림을 등급 색으로 물들인다.
## 모두 들고 있으면 메모리를 많이 써서 경로만 적고, 입을 때 불러온다.
## 캐릭터보다 큰 그림은 둘레의 여백이 고르게 늘어나 있어 자리를 따로 맞추지 않는다.
const WORN := {
	"mab_daggers": "res://assets/sprites/worn_mab_daggers.png",
	"mab_cloak": "res://assets/sprites/worn_mab_cloak.png",
	"mab_glasses": "res://assets/sprites/worn_mab_glasses.png",
	"mab_boots": "res://assets/sprites/worn_mab_boots.png",
	"mab_strap": "res://assets/sprites/worn_mab_strap.png",
	"mab_gloves": "res://assets/sprites/worn_mab_gloves.png",
	"sila_bloodflow": "res://assets/sprites/worn_sila_bloodflow.png",
	"sila_hakama": "res://assets/sprites/worn_sila_hakama.png",
	"sila_horn": "res://assets/sprites/worn_sila_horn.png",
	"sila_hydrangea": "res://assets/sprites/worn_sila_hydrangea.png",
	"sila_scarf": "res://assets/sprites/worn_sila_scarf.png",
	"sila_shoes": "res://assets/sprites/worn_sila_shoes.png",
	"ric_hwatu": "res://assets/sprites/worn_ric_hwatu.png",
	"ric_gloves": "res://assets/sprites/worn_ric_gloves.png",
	"ric_fang": "res://assets/sprites/worn_ric_fang.png",
	"ric_robe": "res://assets/sprites/worn_ric_robe.png",
	"ric_key": "res://assets/sprites/worn_ric_key.png",
	"cal_ticket": "res://assets/sprites/worn_cal_ticket.png",
	"cal_hat": "res://assets/sprites/worn_cal_hat.png",
	"cal_robe": "res://assets/sprites/worn_cal_robe.png",
	"cal_tibia": "res://assets/sprites/worn_cal_tibia.png",
	"cal_unfinished": "res://assets/sprites/worn_cal_unfinished.png",
	"chh_cap": "res://assets/sprites/worn_chh_cap.png",
	"chh_hoodie": "res://assets/sprites/worn_chh_hoodie.png",
	"chh_gloves": "res://assets/sprites/worn_chh_gloves.png",
	"chh_anchor": "res://assets/sprites/worn_chh_anchor.png",
	"chh_tassel": "res://assets/sprites/worn_chh_tassel.png",
	"tj_dagger": "res://assets/sprites/worn_tj_dagger.png",
	"tj_tool": "res://assets/sprites/worn_tj_tool.png",
	"tj_scar": "res://assets/sprites/worn_tj_scar.png",
	"tj_chip": "res://assets/sprites/worn_tj_chip.png",
	"tj_white": "res://assets/sprites/worn_tj_white.png",
	"ana_bow": "res://assets/sprites/worn_ana_bow.png",
	"ana_sword": "res://assets/sprites/worn_ana_sword.png",
	"ana_boots": "res://assets/sprites/worn_ana_boots.png",
	"ana_tune": "res://assets/sprites/worn_ana_tune.png",
	"ana_cigar": "res://assets/sprites/worn_ana_cigar.png",
	"ana_forge": "res://assets/sprites/worn_ana_forge.png",
	"yj_teeth": "res://assets/sprites/worn_yj_teeth.png",
	"yj_replica": "res://assets/sprites/worn_yj_replica.png",
	"yj_cloth": "res://assets/sprites/worn_yj_cloth.png",
	"yj_rope": "res://assets/sprites/worn_yj_rope.png",
	"yj_shirt": "res://assets/sprites/worn_yj_shirt.png",
	"sis_daggers": "res://assets/sprites/worn_sis_daggers.png",
	"sis_compass": "res://assets/sprites/worn_sis_compass.png",
	"sis_pin": "res://assets/sprites/worn_sis_pin.png",
	"sis_boots": "res://assets/sprites/worn_sis_boots.png",
	"sis_map": "res://assets/sprites/worn_sis_map.png",
	"sis_shell": "res://assets/sprites/worn_sis_shell.png",
	"sis_wrist": "res://assets/sprites/worn_sis_wrist.png",
	"el_flute": "res://assets/sprites/worn_el_flute.png",
	"el_string": "res://assets/sprites/worn_el_string.png",
	"el_glow": "res://assets/sprites/worn_el_glow.png",
	"el_wing": "res://assets/sprites/worn_el_wing.png",
	"el_bag": "res://assets/sprites/worn_el_bag.png",
	"el_bear": "res://assets/sprites/worn_el_bear.png",
	"sw_unknown": "res://assets/sprites/worn_sw_unknown.png",
	"sw_mystery": "res://assets/sprites/worn_sw_mystery.png",
	"sw_crown": "res://assets/sprites/worn_sw_crown.png",
	"sw_bracer": "res://assets/sprites/worn_sw_bracer.png",
	"sw_clown": "res://assets/sprites/worn_sw_clown.png",
	"sw_scope": "res://assets/sprites/worn_sw_scope.png",
	"sw_pack": "res://assets/sprites/worn_sw_pack.png",
	"jg_seongseon": "res://assets/sprites/worn_jg_seongseon.png",
	"jg_rope": "res://assets/sprites/worn_jg_rope.png",
	"jg_pauldron": "res://assets/sprites/worn_jg_pauldron.png",
	"jg_guan": "res://assets/sprites/worn_jg_guan.png",
	"jg_shoes": "res://assets/sprites/worn_jg_shoes.png",
	"jr_map_sword": "res://assets/sprites/worn_jr_map_sword.png",
	"jr_sheath": "res://assets/sprites/worn_jr_sheath.png",
	"jr_hat": "res://assets/sprites/worn_jr_hat.png",
	"jr_scarf": "res://assets/sprites/worn_jr_scarf.png",
	"jr_sash": "res://assets/sprites/worn_jr_sash.png",
	"yo_robe": "res://assets/sprites/worn_yo_robe.png",
	"yo_veil": "res://assets/sprites/worn_yo_veil.png",
	"yo_knot": "res://assets/sprites/worn_yo_knot.png",
	"yo_tassel": "res://assets/sprites/worn_yo_tassel.png",
	"remi_sword": "res://assets/sprites/worn_remi_sword.png",
	"remi_shoes": "res://assets/sprites/worn_remi_shoes.png",
	"remi_cape": "res://assets/sprites/worn_remi_cape.png",
	"remi_pin": "res://assets/sprites/worn_remi_pin.png",
	"remi_lolly": "res://assets/sprites/worn_remi_lolly.png",
	"siren_necklace": "res://assets/sprites/worn_siren_necklace.png",
	"aqua_sword": "res://assets/sprites/worn_aqua_sword.png",
	"despair_rapier": "res://assets/sprites/worn_despair_rapier.png",
	"flower_hairpin": "res://assets/sprites/worn_flower_hairpin.png",
	"judge_sword": "res://assets/sprites/worn_judge_sword.png",
	"slayer_sword": "res://assets/sprites/worn_slayer_sword.png",
	"archangel_feather": "res://assets/sprites/worn_archangel_feather.png",
	"red_lined_jacket": "res://assets/sprites/worn_red_lined_jacket.png",
	"cross_chain": "res://assets/sprites/worn_cross_chain.png",
	"red_tassel_pin": "res://assets/sprites/worn_red_tassel_pin.png",
	"white_tee": "res://assets/sprites/worn_white_tee.png",
	"white_sneakers": "res://assets/sprites/worn_white_sneakers.png",
	"star_shard": "res://assets/sprites/worn_star_shard.png",
	"blue_star_ring": "res://assets/sprites/worn_blue_star_ring.png",
	"star_breaker": "res://assets/sprites/worn_star_breaker.png",
	"shard_sword": "res://assets/sprites/worn_shard_sword.png",
	"shard_spear": "res://assets/sprites/worn_shard_spear.png",
	"shard_hammer": "res://assets/sprites/worn_shard_hammer.png",
	"rail_boots": "res://assets/sprites/worn_rail_boots.png",
	"gale_shoes": "res://assets/sprites/worn_gale_shoes.png",
	"unbreakable_coat": "res://assets/sprites/worn_unbreakable_coat.png",
	"shoes_n": "res://assets/sprites/worn_shoes_n.png",
	"cape_b": "res://assets/sprites/worn_cape_b.png",
	"hammer_r": "res://assets/sprites/worn_hammer_r.png",
	"crown_q": "res://assets/sprites/worn_crown_q.png",
	"crown_k": "res://assets/sprites/worn_crown_k.png",
	"hairpin": "res://assets/sprites/worn_hairpin.png",
	"pocket_watch": "res://assets/sprites/worn_pocket_watch.png",
	"bond_sword": "res://assets/sprites/worn_bond_sword.png",
	"patience_sword": "res://assets/sprites/worn_patience_sword.png",
	"grudge_tattoo": "res://assets/sprites/worn_grudge_tattoo.png",
	"hell_ticket": "res://assets/sprites/worn_hell_ticket.png",
	"deer_antler": "res://assets/sprites/worn_deer_antler.png",
	"steel_pipe": "res://assets/sprites/worn_steel_pipe.png",
	"arts_amp": "res://assets/sprites/worn_arts_amp.png",
	"lighthouse": "res://assets/sprites/worn_lighthouse.png",
	"smoke_bomb": "res://assets/sprites/worn_smoke_bomb.png",
	"resonance": "res://assets/sprites/worn_resonance.png",
	"lich_thesis": "res://assets/sprites/worn_lich_thesis.png",
	"white_staff": "res://assets/sprites/worn_white_staff.png",
	"dainsleif": "res://assets/sprites/worn_dainsleif_0.png",
	"flower_brooch": "res://assets/sprites/worn_flower_brooch.png",
	"last_match": "res://assets/sprites/worn_last_match.png",
	"jade_rings": "res://assets/sprites/worn_jade_rings.png",
	"debut_shoes": "res://assets/sprites/worn_debut_shoes.png",
	"jade_pin": "res://assets/sprites/worn_jade_pin.png",
	"jade_tassel": "res://assets/sprites/worn_jade_tassel.png",
	"jade_shawl": "res://assets/sprites/worn_jade_shawl.png",
	"heaven_blade": "res://assets/sprites/worn_heaven_blade.png",
	"matchbox": "res://assets/sprites/worn_matchbox.png",
	"primer_book": "res://assets/sprites/worn_primer_book.png",
	"clover": "res://assets/sprites/worn_clover.png",
	"bookmark_red": "res://assets/sprites/worn_bookmark_red.png",
	"silent_needle": "res://assets/sprites/worn_silent_needle.png",
	"shock_vest": "res://assets/sprites/worn_shock_vest.png",
	"endless_book": "res://assets/sprites/worn_endless_book.png",
	"subspace_coat": "res://assets/sprites/worn_subspace_coat.png",
	"holy_book": "res://assets/sprites/worn_holy_book.png",
	"blindfold": "res://assets/sprites/worn_blindfold.png",
	"whiskey": "res://assets/sprites/worn_whiskey.png",
	"cigar": "res://assets/sprites/worn_cigar.png",
	"red_hat": "res://assets/sprites/worn_red_hat.png",
	"palermo": "res://assets/sprites/worn_palermo.png",
	"dim_foresight": "res://assets/sprites/worn_dim_foresight.png",
	"oracle_flower": "res://assets/sprites/worn_oracle_flower.png",
	"iron_comic": "res://assets/sprites/worn_iron_comic.png",
	"maestro_ring": "res://assets/sprites/worn_maestro_ring.png",
	"wisdom_sword": "res://assets/sprites/worn_wisdom_sword.png",
	"torn_primer": "res://assets/sprites/worn_torn_primer.png",
	"messy_pin": "res://assets/sprites/worn_messy_pin.png",
	"magazine": "res://assets/sprites/worn_magazine.png",
	"flesh": "res://assets/sprites/worn_flesh.png",
	"scabbard": "res://assets/sprites/worn_scabbard.png",
	"kitchen_knife": "res://assets/sprites/worn_kitchen_knife.png",
	"keen_dagger": "res://assets/sprites/worn_keen_dagger.png",
	"four_clover": "res://assets/sprites/worn_four_clover.png",
	"snake_skin": "res://assets/sprites/worn_snake_skin.png",
	"forge_sword": "res://assets/sprites/worn_forge_sword.png",
	"silver_pin": "res://assets/sprites/worn_silver_pin.png",
	"dangga_pin": "res://assets/sprites/worn_dangga_pin.png",
	"rice_ball": "res://assets/sprites/worn_rice_ball.png",
	"kendo_robe": "res://assets/sprites/worn_kendo_robe.png",
	"plum_sword": "res://assets/sprites/worn_plum_sword.png",
	"dog_tag": "res://assets/sprites/worn_dog_tag.png",
	"combat_boots": "res://assets/sprites/worn_combat_boots.png",
	"dragon_horn": "res://assets/sprites/worn_dragon_horn.png",
	"steel_sword": "res://assets/sprites/worn_steel_sword.png",
	"couple_ring": "res://assets/sprites/worn_couple_ring.png",
	"icarus_wings": "res://assets/sprites/worn_icarus_wings.png",
	"blood_pack": "res://assets/sprites/worn_blood_pack.png",
	"broken_fang": "res://assets/sprites/worn_broken_fang.png",
	"black_boots": "res://assets/sprites/worn_black_boots.png",
	"ruby_necklace": "res://assets/sprites/worn_ruby_necklace.png",
	"epaulette_coat": "res://assets/sprites/worn_epaulette_coat.png",
	"ideal_lance": "res://assets/sprites/worn_ideal_lance.png",
	"thorn_helm": "res://assets/sprites/worn_thorn_helm.png",
	"iron_powder": "res://assets/sprites/worn_iron_powder.png",
	"iron_bead": "res://assets/sprites/worn_iron_bead.png",
	"iron_chain": "res://assets/sprites/worn_iron_chain.png",
	"silver_wire": "res://assets/sprites/worn_silver_wire.png",
	"silver_cravat": "res://assets/sprites/worn_silver_cravat.png",
	"silver_mask": "res://assets/sprites/worn_silver_mask.png",
	"silver_shoes": "res://assets/sprites/worn_silver_shoes.png",
	"villain_dress": "res://assets/sprites/worn_villain_dress.png",
	"iron_lily": "res://assets/sprites/worn_iron_lily.png",
	"newsboy_cap": "res://assets/sprites/worn_newsboy_cap.png",
	"black_loafers": "res://assets/sprites/worn_black_loafers.png",
	"dark_ribbon": "res://assets/sprites/worn_dark_ribbon.png",
	"scalpel": "res://assets/sprites/worn_scalpel.png",
	"surgeon_coat": "res://assets/sprites/worn_surgeon_coat.png",
	"jet_blades": "res://assets/sprites/worn_jet_blades.png",
	"piercing_eye": "res://assets/sprites/worn_piercing_eye.png",
	"severed_quirk": "res://assets/sprites/worn_severed_quirk.png",
	"death_whistle": "res://assets/sprites/worn_death_whistle.png",
	"dread_coat": "res://assets/sprites/worn_dread_coat.png",
	"freeshot_coat": "res://assets/sprites/worn_freeshot_coat.png",
	"bandage_roll": "res://assets/sprites/worn_bandage_roll.png",
	"praise_sticker": "res://assets/sprites/worn_praise_sticker.png",
	"wool_clothes": "res://assets/sprites/worn_wool_clothes.png",
	"medicine_bag": "res://assets/sprites/worn_medicine_bag.png",
	"bell_choker": "res://assets/sprites/worn_bell_choker.png",
	"fur_boots": "res://assets/sprites/worn_fur_boots.png",
	"doctor_cap": "res://assets/sprites/worn_doctor_cap.png",
	"kept_names": "res://assets/sprites/worn_kept_names.png",
	"shining_shard": "res://assets/sprites/worn_shining_shard.png",
	"cracker_box": "res://assets/sprites/worn_cracker_box.png",
	"star_badge": "res://assets/sprites/worn_star_badge.png",
	"holy_bullet": "res://assets/sprites/worn_holy_bullet.png",
	"dream_pendant": "res://assets/sprites/worn_dream_pendant.png",
	"platinum_guns": "res://assets/sprites/worn_platinum_guns.png",
	"jelly_umbrella": "res://assets/sprites/worn_jelly_umbrella.png",
	"blue_seed": "res://assets/sprites/worn_blue_seed.png",
	"holy_pass": "res://assets/sprites/worn_holy_pass.png",
	"sleep_mask": "res://assets/sprites/worn_sleep_mask.png",
	"seal_lock": "res://assets/sprites/worn_seal_lock.png",
	"puppet_doll": "res://assets/sprites/worn_puppet_doll.png",
	"somania_proof": "res://assets/sprites/worn_somania_proof.png",
	"hairal_proof": "res://assets/sprites/worn_hairal_proof.png",
	"dragon_scale": "res://assets/sprites/worn_dragon_scale.png",
	"white_hair": "res://assets/sprites/worn_white_hair.png",
	"cuff_gloves": "res://assets/sprites/worn_cuff_gloves.png",
	"leaf_earring": "res://assets/sprites/worn_leaf_earring.png",
	"somania_rosary": "res://assets/sprites/worn_somania_rosary.png",
	"somania_robe": "res://assets/sprites/worn_somania_robe.png",
	"gungnir": "res://assets/sprites/worn_gungnir.png",
	"do_sword": "res://assets/sprites/worn_do_sword.png",
	"burn_cream": "res://assets/sprites/worn_burn_cream.png",
	"buckle_boots": "res://assets/sprites/worn_buckle_boots.png",
	"false_mask": "res://assets/sprites/worn_false_mask.png",
	"leather_gloves": "res://assets/sprites/worn_leather_gloves.png",
	"black_hoodie": "res://assets/sprites/worn_black_hoodie.png",
	"water_demon": "res://assets/sprites/worn_water_demon.png",
	"golden_circlet": "res://assets/sprites/worn_golden_circlet.png",
	"billions": "res://assets/sprites/worn_billions.png",
	"elf_boots": "res://assets/sprites/worn_elf_boots.png",
	"wind_band": "res://assets/sprites/worn_wind_band.png",
	"moon_cloak": "res://assets/sprites/worn_moon_cloak.png",
	"elf_bow": "res://assets/sprites/worn_elf_bow.png",
	"spirit_tear": "res://assets/sprites/worn_spirit_tear.png",
	"high_circlet": "res://assets/sprites/worn_high_circlet.png",
	"tree_seed": "res://assets/sprites/worn_tree_seed.png",
	"mat_shades": "res://assets/sprites/worn_mat_shades.png",
	"mat_chain": "res://assets/sprites/worn_mat_chain.png",
	"mat_cape": "res://assets/sprites/worn_mat_cape.png",
	"mat_ledger": "res://assets/sprites/worn_mat_ledger.png",
	"mat_laevatein": "res://assets/sprites/worn_mat_laevatein.png",
}
## 마검ㅡ다인슬레이브: 봉인이 풀릴 때마다 겉이 벗겨진다.
const PEELED: Array[String] = [
	"res://assets/sprites/worn_dainsleif_0.png",
	"res://assets/sprites/worn_dainsleif_1.png",
	"res://assets/sprites/worn_dainsleif_2.png",
	"res://assets/sprites/worn_dainsleif_3.png",
]
const BARE := "bare" ## 웃옷을 벗은 몸
const HAT_ROOM := Rect2i(14, 0, 8, 4) ## 앞모습의 이 자리를 덮는 머리 장비는 모자로 보고, 위로 솟은 머리를 숨긴다.
const TATTOO := "grudge_tattoo"
const BOAST := "boast:" ## posed로 자랑하기를 알릴 때 아이템의 id 앞에 붙인다.
const TROPHY_HEIGHT := -62.0 ## 자랑하는 아이템의 높이
const HOP_HEIGHT := 12.0 ## 특이 아이템을 자랑하며 뛰는 높이
const HOP_TIME := 0.4 ## 한 번 뛰는 시간
const EYE := "kynee_eye" ## 퀴네에는 쓰지 않고, 머리 뒤에 눈이 떠다닌다.
const EYE_SHEET := preload("res://assets/sprites/worn_kynee_eye.png")
const EYE_HEIGHT := 42.0 ## 발에서 눈까지
const EMBER := "burnt_heart" ## 불의 탄 마음은 들지 않고, 둘레에 붉은 불티가 튄다.
const TASSEL := "jade_tassel" ## 검수는 무기가 있으면 무기에 매달린다.
const FACE := preload("res://assets/sprites/look/face.png") ## 새 머리들의 얼굴. 이마까지 드러난다.
const ROW_DOWN := 0
const ROW_SIDE := 1
const ROW_UP := 2

const GRAY := preload("res://scripts/game/gray.gdshader")

const SKIN := preload("res://scripts/game/skin.gdshader")
const BARE_RUEN := {"sheet": preload("res://assets/sprites/boss_ruen_bare.png"), "moves": "res://assets/sprites/move_ruen_bare.png"} ## 가면을 벗은 뤼엔
const FREE_LUNA := {"sheet": preload("res://assets/sprites/boss_luna_free.png"), "moves": "res://assets/sprites/move_luna_free.png"} ## 자물쇠를 푼 루나
const FREE_SILA := {"sheet": preload("res://assets/sprites/boss_sila_free.png"), "moves": "res://assets/sprites/move_sila_free.png"} ## 날염에 들어 붉은 실의 검을 든 실라
const FREE_KNOT := {"sheet": preload("res://assets/sprites/boss_sila_knot_free.png"), "moves": "res://assets/sprites/move_sila_knot_free.png"} ## 날염에 든 [ 푸른 생쪽매듭 ]
const BARE_SIENAID := {"sheet": preload("res://assets/sprites/boss_sienaid_bare.png"), "moves": "res://assets/sprites/move_sienaid_bare.png"} ## 도를 내보내 빈손인 시에나이드
const SMALL_JINYEONG := {"sheet": preload("res://assets/sprites/boss_jinyeong_s.png"), "moves": "res://assets/sprites/move_jinyeong_s.png"} ## 소인화한 이진영
const SMALL_BAEKCHEONG := {"sheet": preload("res://assets/sprites/boss_jinyeong_baekcheong_s.png"), "moves": "res://assets/sprites/move_jinyeong_baekcheong_s.png"} ## 소인화해 머리가 백청색으로 길어지고 온몸이 빛나는 [ 백청문주 ]
const SLAY_YEHYEON := {"sheet": preload("res://assets/sprites/boss_yehyeon_s.png"), "moves": "res://assets/sprites/move_yehyeon_s.png"} ## 도살의 시간이나 강림 동안의 이예현
const SLAY_JUDGE := {"sheet": preload("res://assets/sprites/boss_yehyeon_judge_s.png"), "moves": "res://assets/sprites/move_yehyeon_judge_s.png"} ## 도살의 시간이나 강림 동안 갑옷과 날개가 검게 그을린 [ 광기의 심판자 ]
const MATTHIAS_SWORDS: Array[Dictionary] = [ ## 마티아스의 레바테인: 봉인, 1단계, 2단계, 다 풀린 모습, 던져서 등에 없는 모습
	{"sheet": preload("res://assets/sprites/boss_matthias.png"), "moves": "res://assets/sprites/move_matthias.png"},
	{"sheet": preload("res://assets/sprites/boss_matthias_s1.png"), "moves": "res://assets/sprites/move_matthias_s1.png"},
	{"sheet": preload("res://assets/sprites/boss_matthias_s2.png"), "moves": "res://assets/sprites/move_matthias_s2.png"},
	{"sheet": preload("res://assets/sprites/boss_matthias_s3.png"), "moves": "res://assets/sprites/move_matthias_s3.png"},
	{"sheet": preload("res://assets/sprites/boss_matthias_s4.png"), "moves": "res://assets/sprites/move_matthias_s4.png"},
]
const OPEN_WINGS := {"sheet": preload("res://assets/sprites/boss_damyeon_wings_open.png"), "moves": "res://assets/sprites/move_damyeon_wings_open.png"} ## 눈을 가린 날개를 펼친 이담연
const OPENING := {"moves": ["unveil"], "wind": 0.4} ## 눈을 가린 날개가 펼쳐지는 동작
const OTHER_FORMS := {"damyeon_wings": OPEN_WINGS, "ruen": BARE_RUEN, "luna": FREE_LUNA, "sila": FREE_SILA, "sila_knot": FREE_KNOT, "sienaid": BARE_SIENAID, "jinyeong": SMALL_JINYEONG, "jinyeong_baekcheong": SMALL_BAEKCHEONG, "yehyeon": SLAY_YEHYEON, "yehyeon_judge": SLAY_JUDGE} ## 싸우다 바뀌는 모습
const HELL_FORMS := { ## [ 영원불멸의 지옥도(진) ]의 다른 모습. w: 30웨이브를 넘긴 모습, s: 이진영의 소인화로 작아진 모습
	"w": {"sheet": preload("res://assets/sprites/boss_taehyeon_hell_w.png"), "moves": "res://assets/sprites/move_taehyeon_hell_w.png"},
	"s": {"sheet": preload("res://assets/sprites/boss_taehyeon_hell_s.png"), "moves": "res://assets/sprites/move_taehyeon_hell_s.png"},
	"ws": {"sheet": preload("res://assets/sprites/boss_taehyeon_hell_ws.png"), "moves": "res://assets/sprites/move_taehyeon_hell_ws.png"},
}
signal posed(skill: String) ## 자세를 바꿨다. 다인전에서 다른 사람에게 알린다. 그냥 공격이면 "", 멈췄으면 "-"

const SMALL_SIZE := 0.4 ## 소인화한 다른 모습의 크기
const SKIN_CRACKS := preload("res://assets/sprites/skin_cracks.png")
const SKIN_FOOT := 3.0 ## 스킨 그림의 바닥에서 발까지의 도트 수
const CELL_HEIGHT := 42.0
const WIDEST := 360.0 ## 화면(UI)에서 본래 스킨 한 칸이 이보다 넓어지지 않는다.
const USUAL := 60.0 ## 보통 인물의 키(도트). 이보다 큰 인물도 화면(UI)에서 이만큼의 인물보다 덜 키우지 않는다.
const DRAW_TIME := 0.08 ## 스킬의 동작이 곧바로 떨어지기 전에 무기를 당기는 시간(초)
const AIM_TIME := 2.0 ## 시위를 끝까지 당기는 시간(초)
const AIM_FULL := 13 ## 끝까지 당긴 장면. 그 뒤의 두 장면은 떨림
const SNAP_FRAMES := 2 ## 휘두르는 장면 가운데 아직 시위를 쥐고 있는 장면의 수
const SMOKE_TIME := 2.6 ## 시가를 빼고 후 내뿜은 뒤 다시 무는 시간
const STRIKE_TIME := 0.22 ## 스킨이 공격한 자세로 서 있는 시간(초)

static var _hats := {} ## 머리 장비의 그림 -> 모자인지

var _own := "" ## 본래 입은 스킨
var _last_move := "" ## 가장 최근에 시작한 동작
var _lent := "" ## 백야상주를 따르는 동안 빌린 사도의 모습(Skins.LENT)
var costume := "" ## 입은 스킨. 기본 모습이면 빈 문자열

var _sprites := {}
var _sheets := {} ## 겹 -> 체격에 맞추기 전의 그림
var _style := {"hair_style": Styles.BASIC, "eye_style": Styles.BASIC, "outfit": Styles.BASIC, "body": Styles.BASIC}
var _dye := "" ## 고른 옷 색. 고르지 않았으면 빈 문자열
var _layers := Node2D.new()
var _skin := Sprite2D.new()
var _strike_left := 0.0
const DAZE_TIME := 0.9 ## 자로가 검을 꽂고 기대기까지(초)
const DAZE_LOOP := 0.5 ## 눈이 한 바퀴 도는 시간(초)
const DAZE_FIRST := 12 ## 그때부터 되풀이하는 장면
var _is_cracked := false
var _daze_left := 0.0
var _motion: BossMotion ## 스킨이 자기 스킬을 쓸 때의 동작. 처음 쓸 때 만든다.
var _aim := "" ## 겨누고 있는 동작의 이름
var _aim_time := 0.0
var _frozen := 0.0 ## 멈칫하는 시간
var _quiet := 0.0 ## 가만히 서 있은 시간
var _smoke_at := 6.0 ## 이만큼 가만히 있으면 연기를 내뿜는다.
var _boast_left := 0.0
var _trophy: Sprite2D ## 자랑하는 아이템
var _is_hopping := false ## 특이 아이템을 자랑할 때
var _kept: Array[Texture2D] = [] ## 모습이 바뀔 때 멈칫하지 않게 들고 있는 두 모습의 동작 그림
var _moves_left: Array[Dictionary] = [] ## 이어서 휘두를 동작들. {move, wait}
var _sways := false ## 서 있거나 걸을 때도 움직이는 스킨인지. 먹이나 연기가 바람에 날린다.
var _is_upright := false ## 위나 아래를 보고 있는지
var _is_down := false ## 아래를 보고 있는지
var _turn := 0 ## 번갈아 쓰는 동작의 차례
var _time := 0.0
var _eye := Sprite2D.new()
var _yellow: YellowEye ## [ 특색 노란 열쇠 ]의 퀴네에
var _is_veiled := false ## 은신하고 있는지
var _embers := Embers.new()
var _tassel := HangingTassel.new()
var _drift := 0.0
var _is_revealed := false ## 스킨이 가리고 있던 얼굴을 드러냈는지
var _is_slaying := false ## 도살의 시간이나 강림 동안인지
var _swords := {} ## 마티아스가 들고 있는 검의 동작 그림. 경로 -> 그림. 뒤에서 불러오는 중이면 null
var _sword := 0 ## 마티아스가 멘 레바테인의 모습. MATTHIAS_SWORDS의 차례
var _is_small := false ## 소인화로 작아져 있는지
var _is_worn := false ## 웨이브를 많이 넘겨 피폐해졌는지. [ 영원불멸의 지옥도(진) ]만 모습이 바뀐다.
var _is_bare := false
var _is_eye_worn := false ## 아이템 퀴네에를 쓰고 있는지
var _is_unveiled := false ## 어떤 최강의 안대를 벗고 있는지


func _init() -> void:
	_eye.texture = EYE_SHEET
	_eye.hframes = 4
	_eye.visible = false
	add_child(_eye)
	add_child(_layers)
	_skin.visible = false
	add_child(_skin)
	for layer in LAYERS:
		var s := Sprite2D.new()
		s.hframes = 4
		s.vframes = 3
		s.offset = Vector2(0, -20)
		_layers.add_child(s)
		_sprites[layer] = s
		_put(layer, TEXTURES.get(layer))
	_layers.add_child(_tassel)
	_embers.visible = false
	add_child(_embers)
	set_cracked(false)
	set_glow(0.0)
	set_ringing(false)
	set_equipment({})
	set_look({})


func set_look(look: Dictionary) -> void:
	for part: String in TONES:
		var tone := Color.from_string(str(look.get(part, "")), Color(SaveData.DEFAULT_LOOK[part]))
		for layer: String in TONES[part]:
			_sprites[layer].modulate = tone
	for part: String in _style:
		_style[part] = Styles.pick(look, part)
	_dye = str(look.get("dye", ""))
	if _is_bare:
		_sprites.clothes.modulate = _sprites.skin.modulate
	for layer in LAYERS: # 체격이 바뀌었을 수 있다.
		_put(layer, _sheets[layer])
	_dress()
	_own = str(look.get("costume", ""))
	_wear(_lent if _lent else _own)


## 잠깐 바뀐 모습(사도)이 아니라 입고 있는 스킨
func own_costume() -> String:
	return _own


## 백야상주를 입은 사람을 따르는 동안에는 자기 스킨 대신 사도의 모습이 된다. 겉모습만 바뀐다.
func follow(id: String) -> void:
	if id == _lent:
		return
	_lent = id
	_wear(_lent if _lent else _own)
	if not costume.is_empty():
		ready_motion()


func lent() -> String:
	return _lent


## 사도의 모습이어도, 본래 입은 스킨
func skin() -> String:
	return _own


## 스킨 그림을 뒤집어 왼쪽을 보고 있는지
func is_flipped() -> bool:
	return _skin.flip_h


func last_move() -> String:
	return _last_move


## 입은 스킨에 맞는 연출의 그림
func fx(sheet: String) -> String:
	return Skins.find(costume).get("fx", {}).get(sheet, sheet)


## 겹의 그림을 체격에 맞춰 바꾼다. 그림이 없으면 null
func _put(layer: String, sheet: Texture2D) -> void:
	_sheets[layer] = sheet
	var kind := BodyShape.Kind.HEAD if layer in HEAD_LAYERS else BodyShape.Kind.HAND if layer in HAND_LAYERS else BodyShape.Kind.BODY
	var s: Sprite2D = _sprites[layer]
	s.texture = BodyShape.fit(sheet, _style.body, kind)
	_tell_height(s)


## 고른 머리, 눈, 옷을 입힌다. 옷 장비를 입으면 고른 옷은 가려지고, 긴 머리는 그 위로 흘러내린다.
func _dress() -> void:
	var hair: String = _style.hair_style
	var eye: String = _style.eye_style
	var is_geared: bool = _sprites.clothes.visible
	var outfit: String = BARE if _is_bare else Styles.BASIC if is_geared else _style.outfit
	var top := hair
	if _sprites.head.visible and _is_hat(_sheets.head) and Styles.sheet("hair", hair + "_hat"):
		top += "_hat"
	var drawn := {
		"base": Styles.sheet("body", outfit), "dye": Styles.sheet("dye", outfit), "bare": Styles.sheet("bare", outfit),
		"skull": Styles.sheet("head", top), "hair": Styles.sheet("hair", top), "face": Styles.sheet("face", hair) if hair == Styles.BASIC else FACE,
		"lash": Styles.sheet("lash", eye), "eyes": Styles.sheet("iris", eye), "eyes2": Styles.sheet("iris2", eye),
		"lock_line": Styles.sheet("lockline", hair), "locks": Styles.sheet("locks", hair),
	}
	for layer: String in drawn:
		_sprites[layer].visible = drawn[layer] != null
		_put(layer, drawn[layer])
	var plain := Color(Styles.DYES.get(outfit, "ffffff"))
	_sprites.dye.modulate = plain if is_geared else Color.from_string(_dye, plain)


static func _is_hat(sheet: Texture2D) -> bool:
	if not _hats.has(sheet):
		var image := sheet.get_image()
		var corner := (Vector2i(image.get_width() / 4, image.get_height() / 3) - BodyShape.CELL) / 2
		var dots := 0
		for y in range(HAT_ROOM.position.y, HAT_ROOM.end.y):
			for x in range(HAT_ROOM.position.x, HAT_ROOM.end.x):
				dots += int(image.get_pixelv(corner + Vector2i(x, y)).a > 0.5)
		_hats[sheet] = dots * 2 >= HAT_ROOM.get_area()
	return _hats[sheet]


## 스킨을 입으면 그림이 통째로 바뀌고, 장비는 보이지 않는다.
func _wear(id: String) -> void:
	costume = id if not Skins.find(id).is_empty() else ""
	_aim = ""
	_frozen = 0.0
	_moves_left.clear()
	_kept.clear()
	_drop_swords()
	if _motion:
		_motion.queue_free()
		_motion = null
	_layers.visible = costume.is_empty()
	_skin.visible = not _layers.visible
	_call_eye()
	_fit()
	if costume.is_empty():
		return
	_skin.texture = Skins.find(costume).sheet
	_skin.hframes = Skins.find(costume).frames
	_skin.offset = Vector2(0, SKIN_FOOT - _skin.texture.get_height() / 2.0)
	_skin.material = _skin_material(_skin, SKIN_FOOT)
	_sways = Skins.LENT.has(costume) or SkinMoves.PACES.get(costume, {}).get("sways", false)
	set_revealed(_is_revealed)
	_fit()


## foot은 그림의 바닥에서 발까지의 도트 수
func _skin_material(s: Sprite2D, foot: float) -> ShaderMaterial:
	var made := ShaderMaterial.new()
	made.shader = SKIN
	made.set_shader_parameter("frames", s.hframes)
	made.set_shader_parameter("rows", s.vframes)
	made.set_shader_parameter("lift", foot - SKIN_FOOT)
	made.set_shader_parameter("cracks", SKIN_CRACKS)
	made.set_shader_parameter("threads", Skins.base(costume) == Sila.ID or Skins.find(costume).has("threads"))
	made.set_shader_parameter("inky", costume == "ruen_marionette")
	made.set_shader_parameter("wisps", Skins.find(costume).has("wisps"))
	return made


## 화면(UI)에서 zoom배로 그린다. 스킨은 키가 크고 무기가 길어서 같은 자리에 들어가도록 덜 키운다.
## 날개나 큰 무기로 칸이 넓어진 업적 스킨도 본래 스킨과 같은 배율이라, 사람의 크기가 플레이할 때처럼 같다.
func set_zoom(zoom: float) -> void:
	if costume.is_empty():
		scale = Vector2.ONE * zoom
		return
	var usual := Skins.base(costume)
	var wide: float = Skins.find(usual).sheet.get_width() / float(Skins.find(usual).frames)
	var times := maxf(floorf(zoom * CELL_HEIGHT / Skins.height(usual)), floorf(zoom * CELL_HEIGHT / USUAL))
	scale = Vector2.ONE * maxf(minf(times, floorf(WIDEST / wide)), 1.0)


## 서 있는 스킨이 차지하는 자리(도트). 원점은 발밑이고, 보는 쪽에 맞춰 뒤집는다.
func drawn() -> Rect2:
	var rect := Skins.drawn(costume)
	return Rect2(-rect.end.x, rect.position.y, rect.size.x, rect.size.y) if _skin.flip_h else rect


## 발에서 머리까지의 높이
func height() -> float:
	return 39.0 + BodyShape.grow(_style.body) if costume.is_empty() else float(Skins.height(costume))


## 모든 겹을 한 셰이더로 그린다.
func set_shader(shader: Shader) -> void:
	for s: Sprite2D in _sprites.values() + [_skin]:
		s.material = ShaderMaterial.new()
		s.material.shader = shader
		s.material.set_shader_parameter("rows", s.vframes)
		_tell_height(s)


func _tell_height(s: Sprite2D) -> void:
	if s.material and s.texture:
		s.material.set_shader_parameter("tall", s.texture.get_height() / float(s.vframes))


## 공격한 자세를 잠깐 보여준다. 기본 모습에는 그런 그림이 없다.
func strike() -> void:
	var is_new := _strike_left < STRIKE_TIME * 0.5
	_aim = ""
	if is_new:
		posed.emit("")
	_strike_left = STRIKE_TIME
	if is_new and not SkinMoves.always(costume).is_empty():
		_perform(SkinMoves.always(costume), false)


## 바라보는 쪽. 왼쪽이면 -1
func side() -> float:
	return -1.0 if _skin.flip_h else 1.0


## 지금 하는 동작의 이름. 하지 않으면 빈 문자열
func move_name() -> String:
	return _motion.move_name() if _motion else ""


## 입은 스킨의 인물이 쓰던 스킬이면 그 동작을 한다. 했으면 true. SPACE는 공격의 이름을 준다.
## is_quick이거나 앞의 동작이 아직 이어지고 있으면, 박자가 느린 스킨도 곧바로 휘두른다.
func act(skill: String, is_quick := false) -> bool:
	var data := SkinMoves.find(costume, skill)
	if data.is_empty():
		if costume == Baekcheong.ID: # 동작은 없어도 백청색 검기가 더해진다.
			posed.emit(skill)
		elif not SkinMoves.always(costume).is_empty():
			posed.emit(skill)
			if _strike_left < STRIKE_TIME: # 방금 strike()로 시작한 동작이면 그대로 이어 간다.
				_perform(SkinMoves.always(costume), is_quick)
		return false
	posed.emit(skill)
	if data.has("aim"):
		_take_aim(data.moves[0])
		return true
	if data.has("snap"):
		_aim = ""
	_perform(data, is_quick)
	return true


## 쏘거나 그만둘 때까지 겨눈다. 그사이 다른 스킬을 쓰면 그 동작을 한 뒤에 다시 겨눈다.
func _take_aim(move: String) -> void:
	_end_boast()
	ready_motion()
	_moves_left.clear()
	_motion.stop()
	_aim = move
	_aim_time = 0.0


## 지금 그 동작을 하고 있는지
func is_doing(move: String) -> bool:
	return _motion != null and _motion.move_name() == move


## 하고 있는 동작이 없을 때에만 거드는 동작을 한다.
func assist(skill: String) -> void:
	if not SkinMoves.find(costume, skill).is_empty() and not (_motion and _motion.is_acting() and _motion.move_name() != "smoke") and _aim.is_empty():
		act(skill)


## 멈칫: 그동안 동작이 멈춘다.
func freeze(time: float) -> void:
	_frozen = maxf(_frozen, time)


func _perform(data: Dictionary, is_quick: bool) -> void:
	if _motion and _moves_left.any(func(one: Dictionary): return one.has("time")): # 열차가 바뀌는 동안에는 다른 동작이 끊지 않는다.
		return
	_end_boast()
	ready_motion()
	_moves_left.clear()
	_motion.flip_h = _skin.flip_h
	if Skins.base(costume) == Shinwoo.ID: # 마지막에 꺼낸 무기를 들고 걷는다.
		_motion.rest_move = "" if data.moves[0] == "mace" else "sword"
	if data.has("hold"):
		_motion.hold(data.get("down" if _is_down else "up", data.moves[0]) if _is_upright else data.moves[0])
		return
	if data.has("snap"):
		_last_move = data.moves[0]
		_motion.strike(_last_move)
		_motion.skip(SNAP_FRAMES) # 멈칫하는 동안 이미 놓은 자세가 보인다.
		_show_motion()
		return
	if data.has("times"): # 그림 한 줄씩을 통째로 이어서 보여 준다.
		_motion.play(data.moves[0], data.times[0])
		for i in range(1, data.moves.size()):
			_moves_left.append({"move": data.moves[i], "wait": data.times[i - 1], "time": data.times[i]})
		_moves_left.append({"move": "", "wait": data.times[-1], "time": 0.0})
		_show_motion()
		return
	var moves: Array = data.get("downs" if _is_down else "ups", data.moves) if _is_upright else data.moves ## 위나 아래를 볼 때의 줄이 따로 있으면 그것
	var first := 0
	if not data.has("gap"):
		first = _turn % data.moves.size()
		_turn += 1
	_last_move = data.get("down" if _is_down else "up", moves[first]) if _is_upright else moves[first]
	var pace: float = DRAW_TIME if is_quick or _motion.is_acting() else SkinMoves.PACES.get(costume, {}).get("wind", DRAW_TIME)
	var wind: float = data.get("wind", pace)
	_motion.wind(_last_move, wind)
	_moves_left.append({"move": _last_move, "wait": wind, "plain": data.has("plain") or data.has("level") and _is_upright})
	if data.has("gap"):
		for i in range(1, data.moves.size()):
			_moves_left.append({"move": moves[i], "wait": data.gap})
	_show_motion()


## 리케 스킨: 귀한 아이템을 얻으면 머리 위에 띄우고 자랑한다. 움직이거나 공격하면 끝난다.
func boast(id: String) -> void:
	if Skins.base(costume) != Riche.ID or not Items.ICONS.has(id):
		return
	ready_motion()
	posed.emit(BOAST + id)
	_moves_left.clear()
	_motion.flip_h = _skin.flip_h
	_motion.play("boast", 1.0, 6, true)
	_boast_left = Balance.RIC_BOAST
	_is_hopping = Items.find(id).get("grade", 0) == 5 # 특이는 폴짝폴짝 뛴다.
	if _trophy == null:
		_trophy = Sprite2D.new()
		_trophy.position = Vector2(0, TROPHY_HEIGHT)
		add_child(_trophy)
	_trophy.texture = Items.ICONS[id]
	_trophy.visible = true
	_show_motion()


func _end_boast() -> void:
	_boast_left = 0.0
	_is_hopping = false
	_hop(0.0)
	if _trophy:
		_trophy.visible = false


## 그림자는 땅에 두고 몸과 자랑하는 아이템만 띄운다.
func _hop(height: float) -> void:
	if _motion:
		_motion.position.y = -height * _motion.scale.y
	if _trophy:
		_trophy.position.y = TROPHY_HEIGHT - height * (_motion.scale.y if _motion else 1.0)


## 동작 그림을 미리 불러 둔다. 싸우는 중에 처음 부르면 잠깐 멈칫할 수 있다.
func ready_motion() -> void:
	if _motion or not SkinMoves.LIST.has(Skins.base(costume)) and SkinMoves.always(costume).is_empty():
		return
	_motion = BossMotion.new(SkinMoves.sheet(costume), SkinMoves.rows(costume))
	var pace: Dictionary = SkinMoves.PACES.get(costume, {})
	_motion.hold_time = pace.get("hold", BossMotion.HOLD)
	_motion.rest_step = pace.get("rest", BossMotion.REST_STEP)
	_motion.loop = pace.get("loop", -1)
	if OTHER_FORMS.has(costume):
		_kept = [_motion.texture, load(OTHER_FORMS[costume].moves)]
	if Skins.base(costume) == Shinwoo.ID:
		_motion.stalls = Shinwoo.STALLS
	_motion.material = _skin_material(_motion, _motion.foot)
	if costume == ArayaForms.ID:
		_motion.forms = ArayaForms.new()
	_motion.visible = false
	add_child(_motion)
	set_revealed(_is_revealed)
	_fit()
	if Skins.base(costume) == Matthias.ID:
		_swords[_sword_path(0)] = _motion.texture
		_hold_swords()


## 뤼엔은 가면을 벗고, 공운루는 앞머리에 가린 눈이 보이고, 루나는 자물쇠를 풀고, 실라는 붉은 실의 검을 들고, 시에나이드는 검을 내려놓는다. 다른 스킨은 그대로다.
func set_revealed(on: bool) -> void:
	_is_revealed = on
	if costume == "ruen":
		_skin.texture = BARE_RUEN.sheet if on else Skins.LIST.ruen.sheet
		if _motion:
			_motion.texture = load(BARE_RUEN.moves) if on else SkinMoves.sheet("ruen")
	elif costume == Luna.ID:
		_skin.texture = FREE_LUNA.sheet if on else Skins.LIST.luna.sheet
		if _motion:
			_motion.texture = load(FREE_LUNA.moves) if on else SkinMoves.sheet(Luna.ID)
	elif Skins.base(costume) == Sila.ID:
		_skin.texture = OTHER_FORMS[costume].sheet if on else Skins.LIST[costume].sheet
		if _motion:
			_motion.texture = load(OTHER_FORMS[costume].moves) if on else SkinMoves.sheet(costume)
	elif costume == "damyeon_wings":
		_spread_wings()
	elif costume == Sienaid.ID:
		_skin.texture = BARE_SIENAID.sheet if on else Skins.LIST.sienaid.sheet
		if _motion:
			_motion.texture = load(BARE_SIENAID.moves) if on else SkinMoves.sheet(Sienaid.ID)
	elif costume == "unru": # [ 진실의 연 ]은 개화해도 눈을 뜨지 않는다.
		for s: Sprite2D in [_skin, _motion]:
			if s and s.material:
				s.material.set_shader_parameter("eyes_open", on)


## 소인화: 몸이 작아진다. 이진영은 작아진 모습을 따로 그렸고, 다른 모습은 그대로 줄인다.
func set_small(on: bool) -> void:
	if on != _is_small:
		_is_small = on
		_fit()


## 마티아스의 레바테인: 봉인이 풀린 만큼 다른 검을 멘다. 그림의 칸이 같아 동작 중에 바꿔도 이어진다.
func set_sword(stage: int) -> void:
	if stage != _sword:
		_sword = stage
		_fit()
		_hold_swords()
	if null in _swords.values():
		_receive_swords()


## 그 단계의 검을 멘 동작 그림
func _sword_path(stage: int) -> String:
	return MATTHIAS_SWORDS[stage].moves if costume == Matthias.ID else _peterpan("move", stage)


## 동작 그림은 한 장을 펼치면 15MB가 넘어서, 지금 검과 다음에 멜 검의 것만 들고 있는다. 던지는 것(4)은 다 풀린 검(3)뿐이라 둘은 번갈아 쓴다.
func _hold_swords() -> void:
	if _motion == null or Skins.base(costume) != Matthias.ID:
		return
	var needed := [_sword_path(_sword), _sword_path(3 if _sword == 4 else _sword + 1)]
	for path: String in _swords.keys():
		if path not in needed and _swords[path] != null: # 불러오는 중이면 받은 뒤에 놓는다.
			_swords.erase(path)
	for path: String in needed:
		if not _swords.has(path):
			_swords[path] = null if ResourceLoader.load_threaded_request(path) == OK else load(path)
	if _swords[needed[0]] != null:
		_motion.texture = _swords[needed[0]]


## 뒤에서 불러온 것을 받는다. 지금 검이면 바로 바꿔 멘다.
func _receive_swords() -> void:
	for path: String in _swords.keys():
		if _swords[path] == null and ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_swords[path] = ResourceLoader.load_threaded_get(path)
			if _swords[path] == null:
				_swords[path] = load(path)
	if null not in _swords.values():
		_hold_swords()


## 들고 있던 검의 그림을 모두 놓는다. 불러오는 중이던 것은 받아야 놓을 수 있다.
func _drop_swords() -> void:
	for path: String in _swords:
		if _swords[path] == null:
			ResourceLoader.load_threaded_get(path)
	_swords.clear()


func _exit_tree() -> void:
	_drop_swords()


## [ 피터팬 신드롬 ]의 봉인 단계별 그림. 그 단계를 따로 그리지 않았으면 처음 모습 그대로다.
static func _peterpan(kind: String, stage: int) -> String:
	var path := "res://assets/sprites/%s_%s" % [kind, Matthias.PETERPAN]
	var own := "%s_s%d.png" % [path, stage]
	return own if ResourceLoader.exists(own) else path + ".png"


func sword() -> int:
	return _sword


func _fit() -> void:
	var is_drawn := Skins.base(costume) == Jinyeong.ID or costume == Taehyeon.HELL
	var size := Vector2.ONE * (SMALL_SIZE if _is_small and not is_drawn else 1.0)
	for part: Node2D in [_layers, _skin, _motion, _eye, _yellow, _embers]:
		if part:
			part.scale = size
	if costume == Taehyeon.HELL:
		_skin.texture = Skins.LIST[costume].sheet if _hell_form().is_empty() else HELL_FORMS[_hell_form()].sheet
		if _motion:
			_kept = [_hell_moves(_is_worn, false), _hell_moves(_is_worn, true)]
			_motion.texture = _kept[int(_is_small)]
	elif is_drawn:
		_skin.texture = OTHER_FORMS[costume].sheet if _is_small else Skins.LIST[costume].sheet
		if _motion:
			_motion.texture = load(OTHER_FORMS[costume].moves) if _is_small else SkinMoves.sheet(costume)
	elif costume == Matthias.ID:
		_skin.texture = MATTHIAS_SWORDS[_sword].sheet
	elif costume == Matthias.PETERPAN:
		_skin.texture = load(_peterpan("boss", _sword))
	elif Skins.base(costume) == Yehyeon.ID:
		_skin.texture = OTHER_FORMS[costume].sheet if _is_slaying else Skins.LIST[costume].sheet
		if _motion:
			_motion.texture = load(OTHER_FORMS[costume].moves) if _is_slaying else SkinMoves.sheet(costume)


func _hell_form() -> String:
	return ("w" if _is_worn else "") + ("s" if _is_small else "")


static func _hell_moves(worn: bool, small: bool) -> Texture2D:
	var form := ("w" if worn else "") + ("s" if small else "")
	return SkinMoves.sheet(Taehyeon.HELL) if form.is_empty() else load(HELL_FORMS[form].moves)


## 30웨이브를 넘겼는지. [ 영원불멸의 지옥도(진) ]의 모습이 피폐해진다.
func set_worn(on: bool) -> void:
	if on != _is_worn:
		_is_worn = on
		_fit()


func is_worn() -> bool:
	return _is_worn


## 도살의 시간과 강림: 이예현의 눈빛과 칼날이 진홍색이 된다.
func set_slaying(on: bool) -> void:
	if on != _is_slaying:
		_is_slaying = on
		_fit()


func stop_motion() -> void:
	_end_boast()
	_aim = ""
	posed.emit("-")
	if _motion:
		_moves_left.clear()
		_motion.stop()
		_show_motion()


func _step_motion(delta: float, moving: bool) -> void:
	_frozen -= delta
	if _frozen > 0.0:
		return
	_step_smoke(delta, moving)
	if _boast_left > 0.0:
		_boast_left -= delta
		_trophy.offset.y = roundf(sin(_boast_left * 5.0) * 1.5)
		if _is_hopping:
			_hop(roundf(absf(sin((Balance.RIC_BOAST - _boast_left) * PI / HOP_TIME)) * HOP_HEIGHT))
		if moving or _boast_left <= 0.0:
			stop_motion()
	if _sways:
		ready_motion()
		if not _motion.is_acting():
			_motion.flip_h = _skin.flip_h
	elif not _motion or not _motion.is_acting():
		return
	if not _moves_left.is_empty():
		_moves_left[0].wait -= delta
		if _moves_left[0].wait <= 0.0:
			var late: float = _moves_left[0].wait
			var next: Dictionary = _moves_left.pop_front()
			if next.move.is_empty():
				_motion.stop()
			elif next.has("time"):
				_motion.play(next.move, next.time)
			else:
				_motion.strike(next.move, next.get("plain", false))
			if not _moves_left.is_empty():
				_moves_left[0].wait += late
	if Crews.person(costume) in [Jaro.ID, Yoru.ID]:
		_step_daze(delta, moving)
	_aim_time += delta
	if not _aim.is_empty() and not _motion.is_acting():
		_hold_aim(moving)
		return
	if _motion.forms:
		_motion.forms.is_busy = _strike_left > 0.0 or _is_cracked
	_motion.step(delta, moving)
	if _motion.forms: # 그냥 공격하는 자세도 지금 모습으로
		_skin.texture = _motion.forms.pose()
	_show_motion()


## 자로와 요루는 흐트러지면 검을 땅에 꽂고 기댄다. 움직이면 다시 들고 걷는다. 자로의 [ 사복 ]은 그동안 눈이 빙글빙글 돈다.
func _step_daze(delta: float, moving: bool) -> void:
	var is_dazed := _motion.move_name() == "daze"
	if not _is_cracked or moving:
		if is_dazed:
			_motion.stop()
		return
	_daze_left -= delta
	if not is_dazed and not _motion.is_acting():
		_daze_left = DAZE_TIME
		_motion.play("daze", DAZE_TIME)
	elif is_dazed and _daze_left <= 0.0:
		_daze_left = DAZE_LOOP
		_motion.play("daze", DAZE_LOOP, DAZE_FIRST)


## 오래 겨눌수록 활이 더 휘고 시위가 길게 당겨진다. 끝까지 당기면 팔이 떨린다.
func _hold_aim(moving: bool) -> void:
	var column := roundi(minf(_aim_time / AIM_TIME, 1.0) * AIM_FULL)
	if column >= AIM_FULL:
		column = AIM_FULL + 1 + int(_aim_time * 11.0) % 2
	_motion.flip_h = _skin.flip_h
	_motion.frame_coords = Vector2i(column, _motion.moves.find(_aim))
	_motion.visible = true
	_skin.visible = false


## 아냐스타샤는 가만히 서 있으면 가끔 시가를 빼고 연기를 내뿜은 뒤 다시 문다.
func _step_smoke(delta: float, moving: bool) -> void:
	if Skins.base(costume) != Anastasia.ID:
		return
	var is_smoking := _motion != null and _motion.move_name() == "smoke"
	if moving or not _aim.is_empty() or _strike_left > 0.0:
		_quiet = 0.0
		if is_smoking:
			_motion.stop()
		return
	if _motion and _motion.is_acting():
		_quiet = 0.0 if not is_smoking else _quiet
		if is_smoking and _quiet >= SMOKE_TIME:
			_motion.stop()
			_quiet = 0.0
		elif is_smoking:
			_quiet += delta
		return
	_quiet += delta
	if _quiet >= _smoke_at:
		_quiet = 0.0
		_smoke_at = randf_range(6.0, 14.0)
		ready_motion()
		_motion.flip_h = _skin.flip_h
		_motion.play("smoke", SMOKE_TIME)


func _show_motion() -> void:
	_motion.visible = _motion.is_acting() or _sways and _strike_left <= 0.0
	_skin.visible = not _motion.visible


## equipment는 {칸: 아이템}. hidden에 든 칸은 장착했어도 그리지 않는다.
func set_equipment(equipment: Dictionary, hidden: Array = []) -> void:
	for slot in Items.SLOTS:
		var worn: bool = equipment.has(slot) and slot not in hidden
		_sprites[slot].visible = worn
		if not worn:
			continue
		var id: String = equipment[slot].get("id", "")
		if WORN.has(id):
			_put(slot, load(WORN[id]))
			_sprites[slot].modulate = Color.WHITE
		else:
			_put(slot, TEXTURES[slot])
			_sprites[slot].modulate = Items.color(equipment[slot])
	_eye.visible = equipment.has("head") and "head" not in hidden and equipment.head.get("id", "") == EYE
	if _eye.visible:
		_sprites.head.visible = false
	elif _is_unveiled:
		_sprites.head.visible = false
	_eye.position.y = -_eye_height()
	_is_eye_worn = _eye.visible
	_eye.visible = _is_eye_worn and _yellow == null
	var trinket: String = equipment.accessory.get("id", "") if _sprites.accessory.visible else ""
	_embers.visible = trinket == EMBER
	_tassel.visible = trinket == TASSEL and _sprites.weapon.visible
	if _embers.visible or _tassel.visible:
		_sprites.accessory.visible = false
	# 원한 문신: 웃옷 대신 피부색 맨몸과 문신을 그린다.
	_is_bare = equipment.has("clothes") and "clothes" not in hidden and equipment.clothes.get("id", "") == TATTOO
	if _is_bare:
		_sprites.clothes.modulate = _sprites.skin.modulate
	_dress()


## 지괴성도ㅡ페이셰니아: 억누름이 쌓일수록 칼집 틈의 보랏빛이 밝아진다. power는 0~1.
func set_glow(power: float) -> void:
	_sprites.glow.visible = power > 0.0 and _sprites.weapon.visible
	_sprites.glow.modulate.a = power


## 공명검이 울릴 때 칼에 난 금이 밝아진다.
func set_ringing(on: bool) -> void:
	_sprites.ringing.visible = on and _sprites.weapon.visible and _sheets.weapon.resource_path == WORN.resonance


## 풀린 봉인의 단계만큼 마검ㅡ다인슬레이브의 겉을 벗긴다.
func set_peel(stage: int) -> void:
	if _sheets.weapon.resource_path in PEELED:
		_put("weapon", load(PEELED[stage]))


func _spread_wings() -> void:
	_skin.texture = OPEN_WINGS.sheet if _is_unveiled else Skins.LIST.damyeon_wings.sheet
	if _motion:
		_motion.texture = load(OPEN_WINGS.moves) if _is_unveiled else SkinMoves.sheet("damyeon_wings")


## 어떤 최강의 안대를 벗으면 머리의 장비가 보이지 않는다. [ 눈을 가린 날개 ]는 눈의 날개를 펼친다.
func set_unveiled(on: bool) -> void:
	if costume == "damyeon_wings" and on != _is_unveiled:
		_is_unveiled = on
		_spread_wings()
		if on:
			_perform(OPENING, false)
	_is_unveiled = on
	_sprites.head.visible = not on and _sheets.head.resource_path == WORN.blindfold


## 소환된 아군이 드는 무기. 그림의 색을 그대로 쓴다.
func set_weapon(sheet: Texture2D) -> void:
	_put("weapon", sheet)
	_sprites.weapon.modulate = Color.WHITE
	_sprites.weapon.visible = true


## 지금 보이는 겹들. 아래에 깔리는 것부터
func parts() -> Array:
	if costume.is_empty():
		return _sprites.values().filter(func(s: Sprite2D): return s.texture)
	return [_motion] if _motion and _motion.visible else [_skin]


## 색을 빼고 흑백으로 그린다.
func set_gray() -> void:
	set_shader(GRAY)


## 흐트러졌을 때 몸에 노란 균열을 보여준다.
func set_cracked(on: bool) -> void:
	_is_cracked = on
	_sprites.cracks.visible = on
	for s: Sprite2D in [_skin, _motion]:
		if s and s.material and not costume.is_empty():
			s.material.set_shader_parameter("cracked", on)


## 몸이 거의 사라지는 동안(진혼곡) 외곽선도 몸만큼 흐리게 한다.
func set_faint(value: float) -> void:
	for s: Sprite2D in [_skin, _motion]:
		if s and s.material and not costume.is_empty():
			s.material.set_shader_parameter("faint", value)


## 균열은 물들이지 않아 맞는 동안에도 노란색으로 보인다.
func set_tint(color: Color) -> void:
	_skin.self_modulate = color
	if _motion:
		_motion.self_modulate = color
	for layer: String in _sprites:
		if layer != "cracks":
			_sprites[layer].self_modulate = color
	_tassel.self_modulate = color


func animate(facing: Vector2, moving: bool, delta: float, rate := 8.0) -> void:
	_float_eye(delta)
	_embers.step(delta)
	_time = _time + delta * rate if moving else 0.0
	var row := ROW_SIDE
	if absf(facing.y) > absf(facing.x) + 0.01:
		row = ROW_DOWN if facing.y > 0 else ROW_UP
	_is_upright = row != ROW_SIDE
	_is_down = row == ROW_DOWN
	for s: Sprite2D in _sprites.values():
		s.frame_coords = Vector2i(int(_time) % 4, row)
		s.flip_h = row == ROW_SIDE and facing.x < 0
	if _tassel.visible:
		_tassel.follow(_sprites.weapon, _sheets.weapon == HangingTassel.BOND)
	_strike_left = maxf(_strike_left - delta, 0.0)
	if not costume.is_empty():
		_animate_skin(facing, moving)
		if _yellow and _motion:
			_motion.rest_move = "shut" if _is_veiled else ""
		_step_motion(delta, moving)
		if _yellow:
			_yellow.step(delta, _is_veiled or _has_shut_eyes(), _skin.flip_h, _is_veiled)


## [ 특색 노란 열쇠 ]의 곁에는 늘 퀴네에가 떠 있다. 아이템 퀴네에의 눈은 그동안 보이지 않는다.
func _call_eye() -> void:
	if costume == YellowEye.ID and _yellow == null:
		_yellow = YellowEye.new()
		add_child(_yellow)
		move_child(_yellow, 0)
	elif costume != YellowEye.ID and _yellow:
		_yellow.queue_free()
		_yellow = null
	_eye.visible = _is_eye_worn and _yellow == null


## 지금 보이는 장면에서 리케가 눈을 감고 있는지
func _has_shut_eyes() -> bool:
	var move := _motion.move_name() if _motion else ""
	return move != "" and move not in YellowEye.OPEN_FACED and _motion.frame_coords.x >= YellowEye.SHUT_FACE.x and _motion.frame_coords.x <= YellowEye.SHUT_FACE.y


## 은신: [ 특색 노란 열쇠 ]는 숨어 있는 동안 리케가 눈을 감고 퀴네에가 눈을 뜬다.
func set_veiled(on: bool) -> void:
	_is_veiled = on


func _eye_height() -> float:
	return EYE_HEIGHT + BodyShape.grow(_style.body)


## 천천히 오르내리며 떠다닌다.
func _float_eye(delta: float) -> void:
	_drift += delta
	_eye.frame = int(_drift * 2.5) % _eye.hframes
	_eye.position = Vector2(roundf(sin(_drift * 0.9) * 2.0), -_eye_height() + roundf(sin(_drift * 1.7) * 2.5))


## 사람은 오른쪽, 체스 기물과 "left"인 스킨은 왼쪽을 보는 그림이다. 위나 아래를 볼 때는 보던 쪽을 그대로 본다.
func _animate_skin(facing: Vector2, moving: bool) -> void:
	var is_person := _skin.hframes == Skins.PEOPLE
	var is_step := moving and int(_time) % 2 == 1
	if absf(facing.x) > 0.01:
		_skin.flip_h = (facing.x < 0) == (is_person and not Skins.LIST.get(costume, {}).has("left"))
	_skin.frame = 0
	if _strike_left > 0.0:
		_skin.frame = 3 if is_person else 2
	elif is_step and is_person:
		_skin.frame = 1
	_skin.position.y = -1.0 if is_step and not is_person else 0.0


func is_slaying() -> bool:
	return _is_slaying


func is_unveiled() -> bool:
	return _is_unveiled
