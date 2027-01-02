class_name Items
## 아이템 등급과 드랍 목록.

## 낮은 등급부터. points는 추출했을 때 얻는 운명점의 [최소, 최대].
const GRADES: Array[Dictionary] = [
	{"name": "일반", "color": Color("5fbf5a"), "points": [1, 2]},
	{"name": "희귀", "color": Color("4f8ff0"), "points": [1, 3]},
	{"name": "고급", "color": Color("a566e8"), "points": [2, 5]},
	{"name": "신화", "color": Color("e5443a"), "points": [3, 7]},
	{"name": "전설", "color": Color("f2cf3c"), "points": [5, 9]},
	{"name": "특이", "color": Color("ffffff"), "points": [10, 12]},
]

## 강화 주사위의 [면의 수, 더하는 값]. 등급 순서대로
const ENHANCE_DICE: Array[Array] = [[2, 0], [3, 1], [4, 2], [5, 3], [6, 4], [10, 5]]

## 추출 주사위의 기울기. 0이면 모든 눈이 똑같이 나온다.
## 0.1이면 가장 작은 눈은 10% 더, 가장 큰 눈은 10% 덜 나온다.
const POINT_TILT := 0.1

const DROP_CHANCE := 0.01 ## 적 하나를 쓰러뜨렸을 때 아이템이 나올 확률. 여기에 카드와 별의 행운이 더해진다.
const GRADE_WEIGHTS: Array[float] = [60.0, 25.0, 10.0, 4.0, 0.997, 0.003] ## 나왔을 때의 등급 확률(%). 합계 100

## 보스는 희귀 이상을 반드시 떨어뜨린다. [10웨이브 확률(%), 10웨이브마다 오르는 양]
## 희귀는 나머지 전부. BOSS_MAX_STEP 단계(100웨이브)부터는 더 오르지 않는다.
const BOSS_WEIGHTS := {2: [25.0, 1.5], 3: [10.0, 2.0], 4: [1.99, 1.0], 5: [0.01, 0.11]}
const BOSS_MAX_STEP := 9
const BOSS_EXTRA_CHANCES: Array[float] = [0.25, 0.01] ## 하나씩 더 나올 확률. 서로 따로 굴린다.
const STEAL_WEIGHTS: Array[float] = [0.0, 0.0, 40.0, 30.0, 25.0, 5.0] ## 유물 도벽으로 보스를 쓰러뜨렸을 때. 확률은 게임 안에 알리지 않는다.
const HIDDEN_WEIGHTS := {4: 80.0, 5: 20.0} ## 보스전에서 받아들인 시련을 깼을 때: 전설, 특이

## 장착 칸. 순서대로 프로필 창에 나온다.
const SLOTS: Array[String] = ["head", "clothes", "shoes", "weapon", "accessory"]
const SLOT_NAMES := {"head": "머리", "clothes": "옷", "shoes": "신발", "weapon": "무기", "accessory": "장신구"}
const SLOT_ICONS := {
	"head": preload("res://assets/sprites/item_head.png"),
	"clothes": preload("res://assets/sprites/item_clothes.png"),
	"shoes": preload("res://assets/sprites/item_shoes.png"),
	"weapon": preload("res://assets/sprites/item_weapon.png"),
	"accessory": preload("res://assets/sprites/item_accessory.png"),
}

const ICONS := {
	"mab_daggers": preload("res://assets/ui/item_mab_daggers.png"),
	"mab_cloak": preload("res://assets/ui/item_mab_cloak.png"),
	"mab_glasses": preload("res://assets/ui/item_mab_glasses.png"),
	"mab_boots": preload("res://assets/ui/item_mab_boots.png"),
	"mab_strap": preload("res://assets/ui/item_mab_strap.png"),
	"mab_gloves": preload("res://assets/ui/item_mab_gloves.png"),
	"sila_bloodflow": preload("res://assets/ui/item_sila_bloodflow.png"),
	"sila_hakama": preload("res://assets/ui/item_sila_hakama.png"),
	"sila_horn": preload("res://assets/ui/item_sila_horn.png"),
	"sila_hydrangea": preload("res://assets/ui/item_sila_hydrangea.png"),
	"sila_scarf": preload("res://assets/ui/item_sila_scarf.png"),
	"sila_shoes": preload("res://assets/ui/item_sila_shoes.png"),
	"ric_hwatu": preload("res://assets/ui/item_ric_hwatu.png"),
	"ric_gloves": preload("res://assets/ui/item_ric_gloves.png"),
	"ric_fang": preload("res://assets/ui/item_ric_fang.png"),
	"ric_robe": preload("res://assets/ui/item_ric_robe.png"),
	"ric_key": preload("res://assets/ui/item_ric_key.png"),
	"cal_ticket": preload("res://assets/ui/item_cal_ticket.png"),
	"cal_hat": preload("res://assets/ui/item_cal_hat.png"),
	"cal_robe": preload("res://assets/ui/item_cal_robe.png"),
	"cal_tibia": preload("res://assets/ui/item_cal_tibia.png"),
	"cal_unfinished": preload("res://assets/ui/item_cal_unfinished.png"),
	"chh_cap": preload("res://assets/ui/item_chh_cap.png"),
	"chh_hoodie": preload("res://assets/ui/item_chh_hoodie.png"),
	"chh_gloves": preload("res://assets/ui/item_chh_gloves.png"),
	"chh_anchor": preload("res://assets/ui/item_chh_anchor.png"),
	"chh_tassel": preload("res://assets/ui/item_chh_tassel.png"),
	"tj_dagger": preload("res://assets/ui/item_tj_dagger.png"),
	"tj_tool": preload("res://assets/ui/item_tj_tool.png"),
	"tj_scar": preload("res://assets/ui/item_tj_scar.png"),
	"tj_chip": preload("res://assets/ui/item_tj_chip.png"),
	"tj_white": preload("res://assets/ui/item_tj_white.png"),
	"ana_bow": preload("res://assets/ui/item_ana_bow.png"),
	"ana_sword": preload("res://assets/ui/item_ana_sword.png"),
	"ana_boots": preload("res://assets/ui/item_ana_boots.png"),
	"ana_tune": preload("res://assets/ui/item_ana_tune.png"),
	"ana_cigar": preload("res://assets/ui/item_ana_cigar.png"),
	"ana_forge": preload("res://assets/ui/item_ana_forge.png"),
	"yj_teeth": preload("res://assets/ui/item_yj_teeth.png"),
	"yj_replica": preload("res://assets/ui/item_yj_replica.png"),
	"yj_cloth": preload("res://assets/ui/item_yj_cloth.png"),
	"yj_rope": preload("res://assets/ui/item_yj_rope.png"),
	"yj_shirt": preload("res://assets/ui/item_yj_shirt.png"),
	"sis_daggers": preload("res://assets/ui/item_sis_daggers.png"),
	"sis_compass": preload("res://assets/ui/item_sis_compass.png"),
	"sis_pin": preload("res://assets/ui/item_sis_pin.png"),
	"sis_boots": preload("res://assets/ui/item_sis_boots.png"),
	"sis_map": preload("res://assets/ui/item_sis_map.png"),
	"sis_shell": preload("res://assets/ui/item_sis_shell.png"),
	"sis_wrist": preload("res://assets/ui/item_sis_wrist.png"),
	"el_flute": preload("res://assets/ui/item_el_flute.png"),
	"el_string": preload("res://assets/ui/item_el_string.png"),
	"el_glow": preload("res://assets/ui/item_el_glow.png"),
	"el_wing": preload("res://assets/ui/item_el_wing.png"),
	"el_bag": preload("res://assets/ui/item_el_bag.png"),
	"el_bear": preload("res://assets/ui/item_el_bear.png"),
	"sw_unknown": preload("res://assets/ui/item_sw_unknown.png"),
	"sw_mystery": preload("res://assets/ui/item_sw_mystery.png"),
	"sw_crown": preload("res://assets/ui/item_sw_crown.png"),
	"sw_bracer": preload("res://assets/ui/item_sw_bracer.png"),
	"sw_clown": preload("res://assets/ui/item_sw_clown.png"),
	"sw_scope": preload("res://assets/ui/item_sw_scope.png"),
	"sw_pack": preload("res://assets/ui/item_sw_pack.png"),
	"jg_seongseon": preload("res://assets/ui/item_jg_seongseon.png"),
	"jg_rope": preload("res://assets/ui/item_jg_rope.png"),
	"jg_pauldron": preload("res://assets/ui/item_jg_pauldron.png"),
	"jg_guan": preload("res://assets/ui/item_jg_guan.png"),
	"jg_shoes": preload("res://assets/ui/item_jg_shoes.png"),
	"jr_map_sword": preload("res://assets/ui/item_jr_map_sword.png"),
	"jr_sheath": preload("res://assets/ui/item_jr_sheath.png"),
	"jr_hat": preload("res://assets/ui/item_jr_hat.png"),
	"jr_scarf": preload("res://assets/ui/item_jr_scarf.png"),
	"jr_sash": preload("res://assets/ui/item_jr_sash.png"),
	"yo_robe": preload("res://assets/ui/item_yo_robe.png"),
	"yo_veil": preload("res://assets/ui/item_yo_veil.png"),
	"yo_knot": preload("res://assets/ui/item_yo_knot.png"),
	"yo_tassel": preload("res://assets/ui/item_yo_tassel.png"),
	"remi_sword": preload("res://assets/ui/item_remi_sword.png"),
	"remi_shoes": preload("res://assets/ui/item_remi_shoes.png"),
	"remi_cape": preload("res://assets/ui/item_remi_cape.png"),
	"remi_pin": preload("res://assets/ui/item_remi_pin.png"),
	"remi_lolly": preload("res://assets/ui/item_remi_lolly.png"),
	"siren_necklace": preload("res://assets/ui/item_siren_necklace.png"),
	"aqua_sword": preload("res://assets/ui/item_aqua_sword.png"),
	"despair_rapier": preload("res://assets/ui/item_despair_rapier.png"),
	"flower_hairpin": preload("res://assets/ui/item_flower_hairpin.png"),
	"judge_sword": preload("res://assets/ui/item_judge_sword.png"),
	"slayer_sword": preload("res://assets/ui/item_slayer_sword.png"),
	"archangel_feather": preload("res://assets/ui/item_archangel_feather.png"),
	"red_lined_jacket": preload("res://assets/ui/item_red_lined_jacket.png"),
	"cross_chain": preload("res://assets/ui/item_cross_chain.png"),
	"red_tassel_pin": preload("res://assets/ui/item_red_tassel_pin.png"),
	"rail_boots": preload("res://assets/ui/item_rail_boots.png"),
	"gale_shoes": preload("res://assets/ui/item_gale_shoes.png"),
	"unbreakable_coat": preload("res://assets/ui/item_unbreakable_coat.png"),
	"white_tee": preload("res://assets/ui/item_white_tee.png"),
	"white_sneakers": preload("res://assets/ui/item_white_sneakers.png"),
	"star_shard": preload("res://assets/ui/item_star_shard.png"),
	"blue_star_ring": preload("res://assets/ui/item_blue_star_ring.png"),
	"star_breaker": preload("res://assets/ui/item_star_breaker.png"),
	"shard_sword": preload("res://assets/ui/item_shard_sword.png"),
	"cigar": preload("res://assets/ui/item_cigar.png"),
	"red_hat": preload("res://assets/ui/item_red_hat.png"),
	"palermo": preload("res://assets/ui/item_palermo.png"),
	"dim_foresight": preload("res://assets/ui/item_dim_foresight.png"),
	"shard_spear": preload("res://assets/ui/item_shard_spear.png"),
	"shard_hammer": preload("res://assets/ui/item_shard_hammer.png"),
	"shoes_n": preload("res://assets/ui/item_shoes_n.png"),
	"cape_b": preload("res://assets/ui/item_cape_b.png"),
	"hammer_r": preload("res://assets/ui/item_hammer_r.png"),
	"crown_q": preload("res://assets/ui/item_crown_q.png"),
	"crown_k": preload("res://assets/ui/item_crown_k.png"),
	"hell_ticket": preload("res://assets/ui/item_hell_ticket.png"),
	"hairpin": preload("res://assets/ui/item_hairpin.png"),
	"grudge_tattoo": preload("res://assets/ui/item_grudge_tattoo.png"),
	"bond_sword": preload("res://assets/ui/item_bond_sword.png"),
	"pocket_watch": preload("res://assets/ui/item_pocket_watch.png"),
	"patience_sword": preload("res://assets/ui/item_patience_sword.png"),
	"deer_antler": preload("res://assets/ui/item_deer_antler.png"),
	"steel_pipe": preload("res://assets/ui/item_steel_pipe.png"),
	"arts_amp": preload("res://assets/ui/item_arts_amp.png"),
	"lighthouse": preload("res://assets/ui/item_lighthouse.png"),
	"smoke_bomb": preload("res://assets/ui/item_smoke_bomb.png"),
	"resonance": preload("res://assets/ui/item_resonance.png"),
	"lich_thesis": preload("res://assets/ui/item_lich_thesis.png"),
	"white_staff": preload("res://assets/ui/item_white_staff.png"),
	"dainsleif": preload("res://assets/ui/item_dainsleif.png"),
	"flower_brooch": preload("res://assets/ui/item_flower_brooch.png"),
	"last_match": preload("res://assets/ui/item_last_match.png"),
	"jade_rings": preload("res://assets/ui/item_jade_rings.png"),
	"debut_shoes": preload("res://assets/ui/item_debut_shoes.png"),
	"jade_pin": preload("res://assets/ui/item_jade_pin.png"),
	"jade_tassel": preload("res://assets/ui/item_jade_tassel.png"),
	"jade_shawl": preload("res://assets/ui/item_jade_shawl.png"),
	"burnt_heart": preload("res://assets/ui/item_burnt_heart.png"),
	"heaven_blade": preload("res://assets/ui/item_heaven_blade.png"),
	"kynee_eye": preload("res://assets/ui/item_kynee_eye.png"),
	"matchbox": preload("res://assets/ui/item_matchbox.png"),
	"primer_book": preload("res://assets/ui/item_primer_book.png"),
	"clover": preload("res://assets/ui/item_clover.png"),
	"bookmark_red": preload("res://assets/ui/item_bookmark_red.png"),
	"silent_needle": preload("res://assets/ui/item_silent_needle.png"),
	"shock_vest": preload("res://assets/ui/item_shock_vest.png"),
	"endless_book": preload("res://assets/ui/item_endless_book.png"),
	"subspace_coat": preload("res://assets/ui/item_subspace_coat.png"),
	"holy_book": preload("res://assets/ui/item_holy_book.png"),
	"blindfold": preload("res://assets/ui/item_blindfold.png"),
	"whiskey": preload("res://assets/ui/item_whiskey.png"),
	"oracle_flower": preload("res://assets/ui/item_oracle_flower.png"),
	"iron_comic": preload("res://assets/ui/item_iron_comic.png"),
	"maestro_ring": preload("res://assets/ui/item_maestro_ring.png"),
	"wisdom_sword": preload("res://assets/ui/item_wisdom_sword.png"),
	"torn_primer": preload("res://assets/ui/item_torn_primer.png"),
	"messy_pin": preload("res://assets/ui/item_messy_pin.png"),
	"magazine": preload("res://assets/ui/item_magazine.png"),
	"flesh": preload("res://assets/ui/item_flesh.png"),
	"scabbard": preload("res://assets/ui/item_scabbard.png"),
	"kitchen_knife": preload("res://assets/ui/item_kitchen_knife.png"),
	"keen_dagger": preload("res://assets/ui/item_keen_dagger.png"),
	"four_clover": preload("res://assets/ui/item_four_clover.png"),
	"snake_skin": preload("res://assets/ui/item_snake_skin.png"),
	"forge_sword": preload("res://assets/ui/item_forge_sword.png"),
	"silver_pin": preload("res://assets/ui/item_silver_pin.png"),
	"dangga_pin": preload("res://assets/ui/item_dangga_pin.png"),
	"rice_ball": preload("res://assets/ui/item_rice_ball.png"),
	"kendo_robe": preload("res://assets/ui/item_kendo_robe.png"),
	"plum_sword": preload("res://assets/ui/item_plum_sword.png"),
	"dog_tag": preload("res://assets/ui/item_dog_tag.png"),
	"combat_boots": preload("res://assets/ui/item_combat_boots.png"),
	"dragon_horn": preload("res://assets/ui/item_dragon_horn.png"),
	"steel_sword": preload("res://assets/ui/item_steel_sword.png"),
	"couple_ring": preload("res://assets/ui/item_couple_ring.png"),
	"icarus_wings": preload("res://assets/ui/item_icarus_wings.png"),
	"blood_pack": preload("res://assets/ui/item_blood_pack.png"),
	"broken_fang": preload("res://assets/ui/item_broken_fang.png"),
	"black_boots": preload("res://assets/ui/item_black_boots.png"),
	"ruby_necklace": preload("res://assets/ui/item_ruby_necklace.png"),
	"epaulette_coat": preload("res://assets/ui/item_epaulette_coat.png"),
	"ideal_lance": preload("res://assets/ui/item_ideal_lance.png"),
	"thorn_helm": preload("res://assets/ui/item_thorn_helm.png"),
	"iron_powder": preload("res://assets/ui/item_iron_powder.png"),
	"iron_bead": preload("res://assets/ui/item_iron_bead.png"),
	"iron_chain": preload("res://assets/ui/item_iron_chain.png"),
	"silver_wire": preload("res://assets/ui/item_silver_wire.png"),
	"silver_cravat": preload("res://assets/ui/item_silver_cravat.png"),
	"silver_mask": preload("res://assets/ui/item_silver_mask.png"),
	"silver_shoes": preload("res://assets/ui/item_silver_shoes.png"),
	"villain_dress": preload("res://assets/ui/item_villain_dress.png"),
	"iron_lily": preload("res://assets/ui/item_iron_lily.png"),
	"newsboy_cap": preload("res://assets/ui/item_newsboy_cap.png"),
	"black_loafers": preload("res://assets/ui/item_black_loafers.png"),
	"dark_ribbon": preload("res://assets/ui/item_dark_ribbon.png"),
	"scalpel": preload("res://assets/ui/item_scalpel.png"),
	"surgeon_coat": preload("res://assets/ui/item_surgeon_coat.png"),
	"jet_blades": preload("res://assets/ui/item_jet_blades.png"),
	"piercing_eye": preload("res://assets/ui/item_piercing_eye.png"),
	"severed_quirk": preload("res://assets/ui/item_severed_quirk.png"),
	"death_whistle": preload("res://assets/ui/item_death_whistle.png"),
	"dread_coat": preload("res://assets/ui/item_dread_coat.png"),
	"freeshot_coat": preload("res://assets/ui/item_freeshot_coat.png"),
	"bandage_roll": preload("res://assets/ui/item_bandage_roll.png"),
	"praise_sticker": preload("res://assets/ui/item_praise_sticker.png"),
	"wool_clothes": preload("res://assets/ui/item_wool_clothes.png"),
	"medicine_bag": preload("res://assets/ui/item_medicine_bag.png"),
	"bell_choker": preload("res://assets/ui/item_bell_choker.png"),
	"fur_boots": preload("res://assets/ui/item_fur_boots.png"),
	"doctor_cap": preload("res://assets/ui/item_doctor_cap.png"),
	"kept_names": preload("res://assets/ui/item_kept_names.png"),
	"shining_shard": preload("res://assets/ui/item_shining_shard.png"),
	"cracker_box": preload("res://assets/ui/item_cracker_box.png"),
	"star_badge": preload("res://assets/ui/item_star_badge.png"),
	"holy_bullet": preload("res://assets/ui/item_holy_bullet.png"),
	"dream_pendant": preload("res://assets/ui/item_dream_pendant.png"),
	"platinum_guns": preload("res://assets/ui/item_platinum_guns.png"),
	"jelly_umbrella": preload("res://assets/ui/item_jelly_umbrella.png"),
	"blue_seed": preload("res://assets/ui/item_blue_seed.png"),
	"holy_pass": preload("res://assets/ui/item_holy_pass.png"),
	"sleep_mask": preload("res://assets/ui/item_sleep_mask.png"),
	"seal_lock": preload("res://assets/ui/item_seal_lock.png"),
	"puppet_doll": preload("res://assets/ui/item_puppet_doll.png"),
	"somania_proof": preload("res://assets/ui/item_somania_proof.png"),
	"hairal_proof": preload("res://assets/ui/item_hairal_proof.png"),
	"dragon_scale": preload("res://assets/ui/item_dragon_scale.png"),
	"white_hair": preload("res://assets/ui/item_white_hair.png"),
	"cuff_gloves": preload("res://assets/ui/item_cuff_gloves.png"),
	"leaf_earring": preload("res://assets/ui/item_leaf_earring.png"),
	"somania_rosary": preload("res://assets/ui/item_somania_rosary.png"),
	"somania_robe": preload("res://assets/ui/item_somania_robe.png"),
	"gungnir": preload("res://assets/ui/item_gungnir.png"),
	"do_sword": preload("res://assets/ui/item_do_sword.png"),
	"burn_cream": preload("res://assets/ui/item_burn_cream.png"),
	"buckle_boots": preload("res://assets/ui/item_buckle_boots.png"),
	"false_mask": preload("res://assets/ui/item_false_mask.png"),
	"leather_gloves": preload("res://assets/ui/item_leather_gloves.png"),
	"black_hoodie": preload("res://assets/ui/item_black_hoodie.png"),
	"water_demon": preload("res://assets/ui/item_water_demon.png"),
	"golden_circlet": preload("res://assets/ui/item_golden_circlet.png"),
	"billions": preload("res://assets/ui/item_billions.png"),
	"elf_boots": preload("res://assets/ui/item_elf_boots.png"),
	"wind_band": preload("res://assets/ui/item_wind_band.png"),
	"moon_cloak": preload("res://assets/ui/item_moon_cloak.png"),
	"elf_bow": preload("res://assets/ui/item_elf_bow.png"),
	"spirit_tear": preload("res://assets/ui/item_spirit_tear.png"),
	"high_circlet": preload("res://assets/ui/item_high_circlet.png"),
	"tree_seed": preload("res://assets/ui/item_tree_seed.png"),
	"mat_shades": preload("res://assets/ui/item_mat_shades.png"),
	"mat_chain": preload("res://assets/ui/item_mat_chain.png"),
	"mat_cape": preload("res://assets/ui/item_mat_cape.png"),
	"mat_ledger": preload("res://assets/ui/item_mat_ledger.png"),
	"mat_laevatein": preload("res://assets/ui/item_mat_laevatein.png"),
}

## 스탯을 올리지 않는 고급, 신화, 전설 아이템의 주 스탯. 스탯을 올리는 아이템은 그 스탯이 주 스탯이다.
const MAIN_STATS := {
	"cape_b": ["vit"], "hammer_r": ["str"], "crown_q": ["str"], "grudge_tattoo": ["vit"], "bond_sword": ["str"],
	"pocket_watch": ["pro"], "resonance": ["str", "pro"], "lich_thesis": ["mag"], "white_staff": ["mag"], "jr_sheath": ["agi"],
	"jg_rope": ["mag"], "debut_shoes": ["agi"], "jade_pin": ["pro"], "jade_shawl": ["agi"], "burnt_heart": ["str"],
	"sw_clown": ["str"], "chh_gloves": ["pro"], "silent_needle": ["mag"], "shock_vest": ["vit"], "holy_book": ["mag"],
	"death_whistle": ["agi"], "dread_coat": ["vit"], "red_lined_jacket": ["vit"], "icarus_wings": ["str"],
	"epaulette_coat": ["vit"], "villain_dress": ["vit"], "surgeon_coat": ["vit"], "black_hoodie": ["vit"], "cal_robe": ["vit"],
	"whiskey": ["str"], "oracle_flower": ["agi"], "iron_comic": ["str"], "maestro_ring": ["pro"], "wisdom_sword": ["pro"],
	"el_string": ["mag"], "el_glow": ["mag"], "el_bag": ["mag"], "ana_boots": ["agi"], "sis_boots": ["agi"],
	"sis_map": ["agi"], "tj_tool": ["vit"], "wool_clothes": ["vit"], "medicine_bag": ["vit"], "fur_boots": ["agi"],
	"mab_boots": ["agi"], "sila_hakama": ["vit"], "star_badge": ["vit"], "holy_bullet": ["agi"], "dream_pendant": ["agi"],
	"jelly_umbrella": ["agi"], "seal_lock": ["mag"], "puppet_doll": ["mag"], "somania_proof": ["mag"], "hairal_proof": ["mag"],
	"somania_rosary": ["mag"], "remi_cape": ["agi"], "remi_sword": ["agi"],
}
const MAIN_BY_SLOT := {"head": "mag", "clothes": "vit", "shoes": "agi", "weapon": "str", "accessory": "pro"} ## 위에 적지 않은 것

## 테마(Waves.THEMES)마다 나오는 아이템. 등급마다 적어도 하나는 있어야 한다.
## effects는 {효과: [값, 주인(owner)의 스킬일 때 대신 쓰는 값]}이고 Inventory.effect()로 읽는다.
## elf는 엘프로 취급될 때(시에나이드의 별을 열었을 때) 더해지는 {효과: 값}이다.
const RESTING: Array[String] = ["hairal_proof"] ## 주인이 아직 없어 효과가 없는 물건. 그 인물이 나올 때까지 떨어지지 않는다.
const SHARED := {"tsa": ["kynee_eye"]} ## 테마 -> 다른 테마의 것이지만 여기서도 나오는 아이템
const THEMES := {
	"chess": [
		{"id": "shard_sword", "name": "파편::검.P", "slot": "accessory", "owner": "chess", "grade": 0, "effects": {"space_power": [0.05, 0.1]},
			"text": "SPACE 스킬 공격력 +5%\n체스 조각 스킬이면 대신 +10%"},
		{"id": "shard_spear", "name": "파편::창.P", "slot": "accessory", "owner": "chess", "grade": 0, "effects": {"space_cooldown": [0.05, 0.1]},
			"text": "SPACE 스킬 쿨타임 -5%\n체스 조각 스킬이면 대신 -10%"},
		{"id": "shard_hammer", "name": "파편::망치.P", "slot": "accessory", "owner": "chess", "grade": 0, "effects": {"space_stat": [0.05, 0.1]},
			"text": "SPACE 스킬의 계수가 되는 스탯을 5% 높게 계산\n체스 조각 스킬이면 대신 10%"},
		{"id": "shoes_n", "name": "신발.N", "slot": "shoes", "owner": "chess", "grade": 1, "effects": {"speed": [0.08, 0.08], "rush": [0.08, 0.16]},
			"text": "이동속도 +8%\nSPACE 스킬을 쓰면 1초간 +8% 더\n체스 조각 스킬이면 대신 +16%"},
		{"id": "cape_b", "name": "망토.B", "slot": "clothes", "owner": "chess", "grade": 2, "effects": {"skill_leech": [0.03, 0.06]},
			"text": "스킬로 입힌 피해의 3%만큼 체력 회복\n체스 조각 스킬이면 대신 6%"},
		{"id": "hammer_r", "name": "망치.R", "slot": "weapon", "owner": "chess", "grade": 3, "effects": {"space_power": [0.15, 0.3], "quake": [1.0, 1.0]},
			"text": "SPACE 스킬 공격력 +15%\n체스 조각 스킬이면 대신 +30%\n5번째 SPACE 스킬마다 둘레 3x3칸에도 같은 피해"},
		{"id": "crown_q", "name": "왕관.Q", "slot": "head", "owner": "chess", "grade": 4, "effects": {"key_power": [0.2, 0.4], "last_stand": [1.0, 1.0]},
			"text": "Q/E/R 스킬 공격력 +20%\n체스 조각 스킬이면 대신 +40%\n10웨이브마다 한 번, 체력이 0이 되면 1을 남기고 버티며\n시야 안의 모든 적에게 1d근력 x 10 피해"},
		{"id": "crown_k", "name": "왕관.K", "slot": "head", "owner": "chess", "grade": 5, "effects": {"space_power": [0.25, 0.5], "key_power": [0.25, 0.5], "summon": [1.0 / 3.0, 1.0 / 3.0], "guardian": [1.0, 1.0]},
			"text": "모든 스킬 공격력 +25%\n체스 조각 스킬이면 대신 +50%\n소환한 아군의 스탯이 1/3 대신 2/3\n죽을 피해를 받으면 소환한 아군 하나가 대신 쓰러짐"},
	],
	"office": [
		{"id": "hell_ticket", "name": "지옥행 티켓", "slot": "accessory", "owner": "argia", "grade": 0, "effects": {"ticket": [0.03, 0.03]},
			"text": "흐트러지는 순간 최대 체력의 3% 회복\n아르지아의 지옥행 급행 열차를 열었다면 대신 6%"},
		{"id": "hairpin", "name": "H사식 비녀", "slot": "head", "owner": "gayeomae", "grade": 1, "effects": {"bleed": [0.08, 0.16]},
			"text": "스킬에 맞은 적에게 출혈(8%)\n가여매의 스킬이면 대신 16%"},
		{"id": "grudge_tattoo", "name": "원한 문신", "slot": "clothes", "owner": "ieum", "grade": 2, "effects": {"guard": [0.05, 0.05], "grudge": [0.02, 0.04]},
			"text": "받는 피해 -5%\n피해를 받을 때마다 5초간 원한 1 획득(최대 5)\n1마다 스킬 피해 +2%, 이음의 스킬이면 대신 +4%"},
		{"id": "bond_sword", "name": "인연의 검", "slot": "weapon", "owner": "eka", "grade": 3, "effects": {"space_power": [0.15, 0.3], "long_whip": [1.0, 1.0]},
			"text": "SPACE 스킬 공격력 +15%\n에카의 스킬이면 대신 +30%\n5번째 SPACE 스킬마다 두 배로 길게 뻗어 맞은 적을 끌어당김"},
		{"id": "pocket_watch", "name": "회중시계", "slot": "accessory", "owner": "jogam", "grade": 4, "effects": {"cooldown": [0.12, 0.25], "slow_time": [1.0, 1.0]},
			"text": "모든 스킬 쿨타임 -12%\n조감의 스킬이면 대신 -25%\n빨간 영역 안에 서면 2초간 적이 절반 속도로 느려짐(20초에 한 번)"},
		{"id": "patience_sword", "name": "지괴성도ㅡ페이셰니아", "slot": "weapon", "owner": "yami", "grade": 5, "effects": {"space_power": [0.15, 0.3], "space_cooldown": [0.1, 0.1], "true_patience": [1.0, 1.0]},
			"text": "SPACE 스킬 쿨타임 -10%, 공격력 +15%\n야미의 스킬이면 공격력은 대신 +30%\n야미의 별 지괴성도ㅡ페이셰니아를 열면 진가가 깨어남:\n억누름이 1초에 2씩, 최대 10까지 쌓이고 1마다 이동속도 +2%\n억누름 10에서 쓴 SPACE 스킬은 사거리 3배"},
		{"id": "rail_boots", "name": "철도를 걷는 부츠", "slot": "shoes", "owner": "argia", "grade": 3, "raises": {"vit": 8}, "effects": {"speed": [0.08, 0.08], "rail": [1.0, 1.0]},
			"text": "체력 +8, 이동속도 +8%\n흐트러져도 이동속도가 절반으로 줄지 않음\n아르지아의 지옥행 급행 열차를 열었다면 티켓을 쓸 때\n바라보는 방향으로 열차가 달려 1d체력 x 쓴 티켓 수만큼 피해"},
		{"id": "gale_shoes", "name": "화이트나이트 공방제 가속신발", "slot": "shoes", "owner": "jogam", "grade": 5, "raises": {"agi": 15, "pro": 15}, "effects": {"gale": [0.05, 0.05], "gale_power": [0.15, 0.3]},
			"text": "민첩, 숙련 +15\n계속 움직이면 1초마다 이동속도 +5%(최대 +25%), 1초 넘게 멈추면 사라짐\n가속이 최대면 모든 스킬 공격력 +15%, 조감의 스킬이면 대신 +30%\n조감의 별 백야를 열면 진가가 깨어남:\n가속이 최대인 동안 신앙이 두 배로 빨리 줄고,\n강림한 동안에는 멈춰도 가속이 사라지지 않음"},
	],
	"terra": [
		{"id": "deer_antler", "name": "결연한 사슴의 뿔", "slot": "head", "owner": "ruhen", "grade": 0, "effects": {"horn": [0.01, 0.02]},
			"text": "SPACE 스킬이 맞으면 최대 체력의 1%만큼 방패 획득(5%까지)\n뤼헨의 스킬이면 대신 2%, 10%까지"},
		{"id": "steel_pipe", "name": "쇠파이프", "slot": "weapon", "owner": "tanu", "grade": 0, "effects": {"space_power": [0.04, 0.08], "seal_start": [1.0, 1.0]},
			"text": "SPACE 스킬 공격력 +4%\n타누의 스킬이면 대신 +8%\n웨이브를 피의 봉인 9로 시작"},
		{"id": "arts_amp", "name": "명흔 오리지늄 아츠 증폭기", "slot": "accessory", "owner": "arganess", "grade": 1, "effects": {"mag_dice": [0.05, 0.1], "slow_mp": [0.5, 0.5]},
			"text": "마력을 쓰는 스킬의 피해 주사위 값에 마력의 5%를 더함\n아르가네스의 스킬이면 대신 10%\nMP 자연 회복 절반"},
		{"id": "lighthouse", "name": "등대의 등불", "slot": "accessory", "owner": "arganess", "grade": 1, "effects": {"lantern": [0.005, 0.01]},
			"text": "시야 안의 적 하나마다 스킬 쿨타임 -0.5%(최대 5%)\n아르가네스의 스킬이면 대신 -1%(최대 10%)"},
		{"id": "smoke_bomb", "name": "연막탄", "slot": "accessory", "owner": "taesun", "grade": 1, "effects": {"bomb": [0.08, 0.16]},
			"text": "E 스킬을 쓰면 3초 동안 가하는 피해 +8%\n오태순의 스킬이면 대신 +16%, 연막이 7초 동안 이어짐\n성검을 열었다면 연막을 쓸 때 성광 3 획득"},
		{"id": "resonance", "name": "공명검", "slot": "weapon", "owner": "trent", "grade": 2, "effects": {"ring": [0.1, 0.2]},
			"text": "SPACE 스킬이 맞으면 0.5초 뒤 칼이 울려 준 피해의 10%를 한 번 더 줌\n트렌트의 스킬이면 대신 20%\n그때 크레센도가 3인 적은 둘레 3x3칸의 적에게도 울림"},
		{"id": "lich_thesis", "name": "리치의 논문", "slot": "accessory", "owner": "yukino", "grade": 3, "effects": {"key_power": [0.15, 0.3], "mana_kill": [2.0, 2.0], "thesis": [1.0, 1.0]},
			"text": "Q/E/R 스킬 공격력 +15%\n유키노의 스킬이면 대신 +30%\n스킬로 적을 쓰러뜨릴 때마다 MP 2 회복\n유키노의 영혼이 10으로 시작해 15까지 쌓임\n월식과 개기 월식에 드는 월광 -1"},
		{"id": "white_staff", "name": "고귀한 백색 스태프", "slot": "weapon", "owner": "arganess", "grade": 4, "effects": {"key_power": [0.2, 0.4], "blue_blast": [1.0, 1.0], "scorch_more": [0.0, 0.5]},
			"text": "Q/E/R 스킬 공격력 +20%\n아르가네스의 스킬이면 대신 +40%, 소각 손상 1.5배\n스킬로 쓰러뜨린 적이 푸른 불꽃으로 터져 둘레 3x3칸에 1d마력 피해\n소각 폭발이 시작되면 둘레 3x3칸의 적에게 소각 손상 30"},
		{"id": "dainsleif", "name": "마검ㅡ다인슬레이브", "slot": "weapon", "owner": "tanu", "grade": 5, "effects": {"space_power": [0.25, 0.5], "key_power": [0.25, 0.5], "skill_leech": [0.03, 0.06], "true_blade": [1.0, 1.0]},
			"text": "모든 스킬 공격력 +25%, 스킬로 입힌 피해의 3%만큼 체력 회복\n타누의 스킬이면 대신 +50%, 6%\n타누의 별 피어오르는 전투의 향기를 열면 진가가 깨어남:\n봉인이 2씩 줄고, 봉인을 풀 때마다 하나씩 더해짐\n1단계: 타누 스킬의 범위 +30%\n2단계: 자해로 잃은 체력의 5배를 맞은 적에게 확정 피해로 줌\n다인슬레이브: 적을 쓰러뜨릴 때마다 불스아이네요!!!!의 쿨타임 -1초,\n웨이브마다 한 번 죽을 피해를 받으면 체력 1로 5초 동안 버팀\n버티는 동안 적을 쓰러뜨리면 최대 체력의 30% 회복"},
		{"id": "unbreakable_coat", "name": "부숴지지 않는 옷", "slot": "clothes", "owner": "ruhen", "grade": 5, "raises": {"vit": 20}, "effects": {"guard": [0.08, 0.08], "unbreakable": [0.1, 0.2], "true_plate": [1.0, 1.0]},
			"text": "체력 +20\n받는 피해 -8%\n웨이브를 시작할 때 최대 체력의 10%만큼 방패 획득, 뤼헨의 별을 열면 대신 20%\n뤼헨의 별 무너져도 선 자리를 열면 진가가 깨어남:\n방패의 한도가 최대 체력의 45%로 늘어나고,\n웨이브마다 한 번 방패가 깨지는 순간 한도까지 다시 차며 3초 동안 흐트러지지 않음"},
	],
	"china": [
		{"id": "jr_map_sword", "name": "천구성도", "slot": "weapon", "owner": "jaro", "grade": 4, "raises": {"agi": 10}, "effects": {"space_power": [0.15, 0.15], "jr_map_sword": [0.3, 0.3]},
			"text": "민첩 +10\nSPACE 스킬 피해 +15%\n자로의 별 천구성도를 열면 진가가 깨어남:\n운해현현 피해 +30%, 쓰는 천구성도 10 → 7"},
		{"id": "jr_sheath", "name": "사슬 감은 검집", "slot": "accessory", "owner": "jaro", "grade": 3, "effects": {"jr_sheath": [0.15, 0.3]},
			"text": "터지는 파열 피해 +15%\n(자로의 스킬로 쌓은 파열이면 +30%)"},
		{"id": "jr_hat", "name": "찢어진 삿갓", "slot": "head", "owner": "jaro", "grade": 2, "raises": {"agi": 5}, "effects": {"jr_hat": [0.08, 0.08]},
			"text": "민첩 +5\n나보다 느린 적에게 받는 피해 -8%"},
		{"id": "jr_scarf", "name": "붕대 목도리", "slot": "clothes", "owner": "jaro", "grade": 1, "raises": {"vit": 4}, "effects": {"jr_scarf": [0.15, 0.15]},
			"text": "체력 +4\n맞은 뒤 2초 동안 이동속도 +15%"},
		{"id": "jr_sash", "name": "노란 허리끈", "slot": "accessory", "owner": "jaro", "grade": 0, "effects": {"speed": [0.03, 0.03]},
			"text": "이동속도 +3%"},
		{"id": "jg_seongseon", "name": "천기성선", "slot": "weapon", "owner": "jagong", "grade": 4, "raises": {"mag": 10}, "effects": {"space_power": [0.15, 0.15], "jg_seongseon": [0.5, 0.5]},
			"text": "마력 +10\nSPACE 스킬 피해 +15%\n자공의 별 천기성선을 열면 진가가 깨어남:\n지휘로 늘어나는 피해가 1.5배"},
		{"id": "jg_rope", "name": "붉은 밧줄 허리띠", "slot": "accessory", "owner": "jagong", "grade": 3, "effects": {"jg_rope": [0.12, 0.2]},
			"text": "스킬의 MP 소모 -12% (자공의 스킬이면 -20%)"},
		{"id": "jg_pauldron", "name": "검은 견갑", "slot": "clothes", "owner": "jagong", "grade": 2, "raises": {"vit": 5}, "effects": {"jg_pauldron": [0.06, 0.06]},
			"text": "체력 +5\n체력이 75% 이상이면 받는 피해 -6%"},
		{"id": "jg_guan", "name": "상투관", "slot": "head", "owner": "jagong", "grade": 1, "raises": {"pro": 4}, "effects": {},
			"text": "숙련 +4"},
		{"id": "jg_shoes", "name": "검은 가죽신", "slot": "shoes", "owner": "jagong", "grade": 0, "effects": {"speed": [0.03, 0.03]},
			"text": "이동속도 +3%"},
		{"id": "flower_brooch", "name": "42 :: 숭배자의 꽃 브로치", "slot": "accessory", "owner": "unru", "grade": 0, "effects": {"brooch": [0.1, 0.1]},
			"text": "소환된 아군이 주는 피해 +10%\n아군의 머리 위에 스탯이 보임"},
		{"id": "last_match", "name": "하나 뿐인 성냥개비", "slot": "accessory", "owner": "unru", "grade": 0, "effects": {"match": [1.0, 1.0]},
			"text": "흐트러질 때 바로 벗어남\n한 번 쓰면 이어져가는 성냥갑으로 바뀌고 효과가 사라짐"},
		{"id": "jade_rings", "name": "옥가락지 한 쌍", "slot": "accessory", "owner": "unru", "grade": 1, "effects": {"shared_heal": [0.5, 0.5]},
			"text": "내가 체력을 회복하면 소환된 아군도 그 절반만큼 회복"},
		{"id": "jade_tassel", "name": "천이성도의 검수", "slot": "accessory", "owner": "unru", "grade": 1, "effects": {"space_power": [0.1, 0.2], "tassel": [0.3, 0.3]},
			"text": "SPACE 스킬 공격력 +10%\n공운루의 스킬이면 대신 +20%\n무기 천이성도와 함께 장착하면 반격 간격이 1초에서 0.7초로 줄어듦"},
		{"id": "debut_shoes", "name": "42 :: 화려한 데뷔의 신발", "slot": "shoes", "owner": "unru", "grade": 2, "effects": {"heel": [0.25, 0.35]},
			"text": "스킬에 맞은 적의 이동속도 -25%(3초, 보스는 -10%)\n공운루의 스킬이면 대신 -35%(보스는 -15%)\n다른 느려짐과 더해지지 않고 가장 큰 것만 적용"},
		{"id": "jade_pin", "name": "운루의 비녀", "slot": "head", "owner": "unru", "grade": 2, "effects": {"key_cooldown": [0.08, 0.16]},
			"text": "Q/E/R 스킬 쿨타임 -8%\n공운루의 스킬이면 대신 -16%"},
		{"id": "jade_shawl", "name": "운루의 숄", "slot": "clothes", "owner": "unru", "grade": 3, "effects": {"speed": [0.1, 0.1], "shawl": [1.0, 1.0]},
			"text": "이동속도 +10%\n빨간 영역에서 벗어나 회피하면 1초 동안 이동속도 +30%, 받는 피해 -15%"},
		{"id": "burnt_heart", "name": "불의 탄 마음", "slot": "accessory", "owner": "unru", "grade": 3, "effects": {"ember": [0.1, 0.1]},
			"text": "준 피해의 10%만큼 화상(3초)"},
		{"id": "heaven_blade", "name": "천이성도", "slot": "weapon", "owner": "unru", "grade": 4, "raises": {"pro": 10}, "effects": {"space_power": [0.15, 0.15], "heaven_stack": [0.3, 0.3]},
			"text": "숙련 +10, SPACE 스킬 공격력 +15%\n공운루의 별 천이성도를 열면 진가가 깨어남:\n회피할 때마다 반격 피해가 1.3배씩 곱해짐(10번까지)\n피해를 받거나 웨이브가 끝나면 처음부터"},
		{"id": "kynee_eye", "name": "퀴네에", "slot": "head", "owner": "unru", "grade": 5, "raises": {"agi": 15, "pro": 15}, "effects": {"ambush": [3.0, 3.0]},
			"text": "민첩, 숙련 +15\n웨이브를 시작할 때 3초 동안 은신\n공운루나 리케의 별 퀴네에를 열면 진가가 깨어남:\n은신 중 회피할 때마다 은신이 0.8초 늘어나고,\n은신이 끝난 뒤 5초 안에 쓰는 첫 스킬의 피해가 2배씩 곱해짐(4번까지)"},
	],
	"taedok": [
		{"id": "sw_unknown", "name": "미지수의 검", "slot": "weapon", "owner": "shinwoo", "grade": 5, "raises": {"str": 15}, "effects": {"space_power": [0.2, 0.2], "sw_number": [1.0, 1.0]},
			"text": "근력 +15\nSPACE 스킬 피해 +20%\n가장 가까운 적의 머리 위에 1~20의 숫자가 뜨고, SPACE를 맞힐 때마다 1d6을 더함\n숫자와 꼭 맞으면 보통 적은 즉사, 보스는 8d근력\n넘으면 새 숫자로 바뀜"},
		{"id": "sw_mystery", "name": "미지의 검", "slot": "weapon", "owner": "shinwoo", "grade": 4, "raises": {"vit": -5, "mag": -5, "str": 15}, "effects": {"space_power": [0.15, 0.15], "sw_start": [5.0, 5.0]},
			"text": "체력 -5, 마력 -5, 근력 +15\nSPACE 스킬 피해 +15%\n한신우ㅡ혼돈이 웨이브마다 5에서 시작"},
		{"id": "sw_crown", "name": "가시관", "slot": "head", "owner": "shinwoo", "grade": 3, "raises": {"vit": -5, "mag": 7}, "effects": {"sw_crown": [0.02, 0.02]},
			"text": "체력 -5, 마력 +7\n맞을 때마다 아군 한 명의 체력 2% 회복\n아군이 없으면 내 체력 1% 회복 (1초에 한 번)"},
		{"id": "sw_bracer", "name": "전사의 완갑", "slot": "accessory", "owner": "shinwoo", "grade": 2, "raises": {"str": 3}, "effects": {"sw_bracer": [0.15, 0.15]},
			"text": "근력 +3\n15초마다 50% 확률로 전사의 표효\n둘레의 적이 4초 동안 15% 느려짐(보스 8%)"},
		{"id": "sw_clown", "name": "공포의 삐에로 분장", "slot": "clothes", "owner": "shinwoo", "grade": 2, "effects": {"sw_clown": [0.12, 0.12]},
			"text": "주는 피해 +12%\n맞으면 풀리고 10초 뒤에 돌아옴"},
		{"id": "sw_scope", "name": "갈릴레오 갈릴레이의 망원경", "slot": "accessory", "owner": "shinwoo", "grade": 1, "effects": {"sight": [0.05, 0.05], "sw_scope": [1.0, 1.0]},
			"text": "시야 +5%\n시야 밖의 적이 있는 쪽을 화면 가장자리에 표시"},
		{"id": "sw_pack", "name": "검은 백팩", "slot": "accessory", "owner": "shinwoo", "grade": 0, "effects": {"bag": [2.0, 2.0]},
			"text": "가방 2칸 증가"},
		{"id": "yj_teeth", "name": "용의 틀니", "slot": "accessory", "owner": "yongin", "grade": 4, "raises": {"mag": 10}, "effects": {"space_power": [0.1, 0.2], "key_power": [0.1, 0.2]},
			"text": "마력 +10\n스킬 피해 +10% (용인::조감의 스킬이면 +20%)"},
		{"id": "yj_replica", "name": "카두세우스-레플리카", "slot": "weapon", "owner": "yongin", "grade": 3, "raises": {"str": 8}, "effects": {"space_power": [0.1, 0.1], "yj_replica": [1.0, 1.0]},
			"text": "근력 +8\nSPACE 스킬 피해 +10%\n형태변환에서 랜스, 채찍, 낫이 나올 확률이 두 배"},
		{"id": "yj_cloth", "name": "기워 입은 붉은 천", "slot": "clothes", "owner": "yongin", "grade": 2, "raises": {"vit": 5}, "effects": {"yj_cloth": [0.08, 0.08]},
			"text": "체력 +5\n내 체력이 50% 이하일 때 받는 피해 -8%"},
		{"id": "yj_rope", "name": "밧줄 허리띠", "slot": "accessory", "owner": "yongin", "grade": 1, "raises": {"vit": 3}, "effects": {"yj_rope": [0.1, 0.1]},
			"text": "체력 +3\n해로운 효과의 시간 -10%"},
		{"id": "yj_shirt", "name": "해진 런닝셔츠", "slot": "clothes", "owner": "yongin", "grade": 0, "raises": {"vit": 3}, "effects": {},
			"text": "체력 +3"},
		{"id": "chh_cap", "name": "하얀 볼캡", "slot": "head", "owner": "cheonhye", "grade": 0, "effects": {"speed": [0.03, 0.03]},
			"text": "이동속도 +3%"},
		{"id": "chh_hoodie", "name": "남색 후드 집업", "slot": "clothes", "owner": "cheonhye", "grade": 1, "effects": {"guard": [0.04, 0.04], "chh_hood": [0.04, 0.04]},
			"text": "받는 피해 4% 감소\n바다 위에서는 8% 감소"},
		{"id": "chh_gloves", "name": "손가락 없는 장갑", "slot": "accessory", "owner": "cheonhye", "grade": 2, "effects": {"space_cooldown": [0.05, 0.1]},
			"text": "SPACE 스킬 쿨타임 -5%\n이천혜의 스킬이면 -10%"},
		{"id": "chh_anchor", "name": "열두 번째 배의 닻", "slot": "accessory", "owner": "cheonhye", "grade": 3, "raises": {"str": 8}, "effects": {"chh_anchor": [0.2, 0.2]},
			"text": "근력 +8\n유령 함대의 쿨타임 -20%"},
		{"id": "chh_tassel", "name": "붉은 술의 검", "slot": "weapon", "owner": "cheonhye", "grade": 4, "raises": {"str": 10}, "effects": {"space_power": [0.15, 0.15], "chh_storm": [2.0, 2.0]},
			"text": "근력 +10\nSPACE 스킬 공격력 +15%\n파천살-삼연의 폭풍이 2초 더 남음"},
		{"id": "primer_book", "name": "기초 마법서", "slot": "weapon", "owner": "damyeon", "grade": 0, "effects": {"primer": [0.2, 0.2]},
			"text": "SPACE 스킬이 맞으면 20% 확률로\n가장 가까운 적에게 1d마력 피해를 더 줌"},
		{"id": "clover", "name": "세잎클로버", "slot": "accessory", "owner": "damyeon", "grade": 0, "effects": {"clover": [1.0, 1.0]},
			"text": "흐트러지는 시간 1초 감소"},
		{"id": "bookmark_red", "name": "책갈피", "slot": "accessory", "owner": "damyeon", "grade": 1, "effects": {"cooldown": [0.05, 0.05], "bookmark": [0.1, 0.1]},
			"text": "스킬 쿨타임 -5%\n이담연의 책갈피로 베낀 스킬이 70% 대신 80%가 됨"},
		{"id": "silent_needle", "name": "침묵의 실과 바늘", "slot": "accessory", "owner": "damyeon", "grade": 2, "effects": {"guard": [0.05, 0.05], "needle": [1.0, 1.0]},
			"text": "받는 피해 5% 감소\n적 하나만 맞힌 공격은 피해 +20%\n셋 이상 맞힌 공격은 피해 -10%"},
		{"id": "shock_vest", "name": "충격 방어구", "slot": "clothes", "owner": "damyeon", "grade": 2, "effects": {"shock": [1.0, 1.0]},
			"text": "피해를 받을 때마다 MP 3 회복\n최대 체력의 10% 이상이면 6, 25% 이상이면 15\n웨이브마다 한 번, MP가 30 이상일 때 죽을 피해를 받으면\nMP를 1만 남기고 모두 써서 막음"},
		{"id": "endless_book", "name": "무한의 마법서", "slot": "weapon", "owner": "damyeon", "grade": 3, "raises": {"mag": 10}, "effects": {"space_power": [0.15, 0.15], "free_mass": [1.0, 1.0]},
			"text": "마력 +10\nSPACE 스킬 공격력 +15%\n이담연의 질량부여에 MP가 들지 않음"},
		{"id": "subspace_coat", "name": "SSS급 아공간 코트", "slot": "clothes", "owner": "damyeon", "grade": 3, "raises": {"vit": 5, "str": 5, "agi": 5, "mag": 8}, "effects": {"bag": [5.0, 5.0]},
			"text": "체력, 근력, 민첩 +5, 마력 +8\n가방 5칸 증가"},
		{"id": "holy_book", "name": "성스러운 빛의 마법서", "slot": "weapon", "owner": "damyeon", "grade": 4, "effects": {"mp_gain": [0.2, 0.2], "holy_star": [1.0, 1.0], "more_meteors": [0.0, 2.0]},
			"text": "MP 회복량 +20%\nQ/E/R 스킬을 쓸 때마다 가까운 적에게\n별똥별 하나가 떨어져 1d마력 x 1.5 피해\n이담연의 별똥별이 7발이 됨"},
		{"id": "blindfold", "name": "어떤 최강의 안대(레플리카)", "slot": "head", "owner": "damyeon", "grade": 5, "effects": {"max_mp": [0.3, 0.3], "blindfold": [0.5, 0.5]},
			"text": "최대 MP +30%, 시야 절반\n웨이브마다 한 번, 체력이 40% 아래로 내려가면 8초 동안 벗음\n육안: 시야 제한이 사라지고 스킬에 MP가 들지 않음\n무하한: 받는 피해 80% 감소\n아오와 아카: 2초마다 적을 끌어당겼다가 1d마력 x 2 피해로 밀쳐냄"},
		{"id": "kitchen_knife", "name": "식칼", "slot": "weapon", "owner": "pilhyeon", "grade": 0, "effects": {"space_power": [0.05, 0.15]},
			"text": "SPACE 스킬 공격력 +5%\n표필현의 스킬이면 +15%"},
		{"id": "keen_dagger", "name": "잘 벼려진 단도", "slot": "weapon", "owner": "pilhyeon", "grade": 1, "effects": {"q_power": [0.1, 0.1], "true_fakes": [0.0, 0.5]},
			"text": "Q 스킬 피해 +10%\n표필현의 투척술에서 환상의 피해가\n진짜의 1/4 대신 1/2이 됨"},
		{"id": "four_clover", "name": "네잎클로버", "slot": "accessory", "owner": "pilhyeon", "grade": 1, "effects": {"luck": [0.003, 0.003]},
			"text": "아이템 드랍 확률 +0.3%p"},
		{"id": "snake_skin", "name": "뱀의 허물", "slot": "accessory", "owner": "pilhyeon", "grade": 1, "effects": {"shed": [1.0, 1.0]},
			"text": "끼고 웨이브를 마칠 때마다 체력 스탯 +1\n(최대 10, 빼도 사라지지 않음)"},
		{"id": "death_whistle", "name": "데스 휘슬", "slot": "accessory", "owner": "pilhyeon", "grade": 2, "effects": {"whistle": [1.0, 1.0]},
			"text": "15초마다 울려 시야 안의 적을 2초 동안\n20% 느리게 하고(보스는 10%) 공포를 3 쌓음"},
		{"id": "dread_coat", "name": "공포스러운 어둠의 코트", "slot": "clothes", "owner": "pilhyeon", "grade": 3, "effects": {"guard": [0.08, 0.08], "dread_guard": [0.07, 0.07]},
			"text": "받는 피해 8% 감소\n공포가 쌓인 적에게 받는 피해는 7% 더 감소"},
		{"id": "freeshot_coat", "name": "마탄의 사수 코트", "slot": "clothes", "owner": "pilhyeon", "grade": 4, "raises": {"mag": 20, "vit": -10}, "effects": {"sure_shot": [1.0, 1.0], "freeshot": [1.0, 1.0]},
			"text": "마력 +20, 체력 -10\n필중: 웨이브마다 처음 쓰는 Q/E/R 스킬은\n빗나가지 않고 피해 주사위가 최댓값으로 나옴\n마탄: SPACE 스킬을 쓸 때 MP 5로 한 발을 더 쏴\n가장 가까운 적에게 1d마력 x 2 피해(웨이브마다 7발)\n일곱째 탄은 피해가 2배지만 최대 체력의 5%를 잃음"},
		{"id": "forge_sword", "name": "40년 전통 대장간의 기초 무기", "slot": "weapon", "owner": "seolui", "grade": 0, "effects": {"space_power": [0.05, 0.15]},
			"text": "SPACE 스킬 공격력 +5%\n유설의의 스킬이면 +15%"},
		{"id": "silver_pin", "name": "고급 은비녀", "slot": "head", "owner": "seolui", "grade": 2, "raises": {"str": 5}, "effects": {"stagger_guard": [0.1, 0.1]},
			"text": "근력 +5\n흐트러진 동안 받는 피해 10% 감소"},
		{"id": "dangga_pin", "name": "당가의 비녀(레플리카)", "slot": "head", "owner": "seolui", "grade": 3, "raises": {"str": 8}, "effects": {"poison_needle": [0.5, 0.5]},
			"text": "근력 +8\n3초마다 가장 가까운 적에게 독침이 날아가\n1d근력 x 0.5 피해를 주고 3초 동안 중독(준 피해의 30%)"},
		{"id": "rice_ball", "name": "편의점 삼각김밥", "slot": "accessory", "owner": "seolui", "grade": 0, "effects": {"rest": [0.02, 0.02]},
			"text": "웨이브 종료 회복량 +2%"},
		{"id": "kendo_robe", "name": "검도 도복", "slot": "clothes", "owner": "seolui", "grade": 1, "effects": {"guard": [0.05, 0.05], "reach": [0.0, 0.1]},
			"text": "받는 피해 5% 감소\n유설의의 스킬이면 범위 +10%"},
		{"id": "plum_sword", "name": "매화검", "slot": "weapon", "owner": "seolui", "grade": 4, "raises": {"str": 10}, "effects": {"space_power": [0.15, 0.15], "more_plum": [1.0, 1.0]},
			"text": "근력 +10\nSPACE 스킬 공격력 +15%\n매화가 3 대신 4까지 새겨짐"},
		{"id": "dog_tag", "name": "군번줄", "slot": "accessory", "owner": "seonghyeon", "grade": 0, "raises": {"vit": 3}, "effects": {},
			"text": "체력 +3"},
		{"id": "combat_boots", "name": "전투화", "slot": "shoes", "owner": "seonghyeon", "grade": 1, "effects": {"speed": [0.05, 0.05], "more_tremor": [1.0, 1.0]},
			"text": "이동속도 +5%\n이성현의 스킬이 진동을 1 더 쌓음"},
		{"id": "dragon_horn", "name": "어린 용의 뿔", "slot": "head", "owner": "seonghyeon", "grade": 3, "raises": {"vit": 8}, "effects": {"dragon_claw": [0.5, 0.5]},
			"text": "체력 +8\n자세가 무너질 때 나오는 용의 발톱 피해 +50%"},
		{"id": "steel_sword", "name": "순정강철 검", "slot": "weapon", "owner": "seonghyeon", "grade": 4, "raises": {"str": 10}, "effects": {"space_power": [0.15, 0.15], "quick_steel": [4.0, 4.0]},
			"text": "근력 +10\nSPACE 스킬 공격력 +15%\n이성현의 순정강철이 10초 대신 6초마다 막아 줌"},
		{"id": "couple_ring", "name": "커플링", "slot": "accessory", "owner": "seolui+seonghyeon", "grade": 4, "raises": {"vit": 10}, "effects": {"couple_ring": [0.2, 0.2]},
			"text": "체력 +10\n유설의와 이성현의 스킬을 번갈아 쓰면\n그 스킬의 피해 +20%"},
		{"id": "white_tee", "name": "흰 티셔츠", "slot": "clothes", "owner": "jinyeong", "grade": 0, "effects": {"guard": [0.02, 0.02]},
			"text": "받는 피해 2% 감소"},
		{"id": "white_sneakers", "name": "흰 운동화", "slot": "shoes", "owner": "jinyeong", "grade": 1, "effects": {"speed": [0.05, 0.05], "iai_reach": [0.2, 0.2]},
			"text": "이동속도 +5%\n이진영ㅡ발도가 20% 더 멀리 감"},
		{"id": "star_shard", "name": "별의 파편", "slot": "accessory", "owner": "jinyeong", "grade": 2, "raises": {"pro": 4}, "effects": {"star_power": [0.2, 0.2]},
			"text": "숙련 +4\n파성 피해 +20%"},
		{"id": "blue_star_ring", "name": "푸른 별의 반지", "slot": "accessory", "owner": "jinyeong", "grade": 3, "raises": {"agi": 8}, "effects": {"giant_more": [2.0, 2.0]},
			"text": "민첩 +8\n전인화가 10초 대신 12초 동안 이어짐"},
		{"id": "star_breaker", "name": "별 부수는 대검", "slot": "weapon", "owner": "jinyeong", "grade": 4, "raises": {"str": 10}, "effects": {"space_power": [0.15, 0.15], "quick_star": [1.0, 1.0]},
			"text": "근력 +10\nSPACE 스킬 공격력 +15%\n파성이 5번째 대신 4번째 SPACE마다 터짐"},
		{"id": "judge_sword", "name": "심판자의 검", "slot": "weapon", "owner": "yehyeon", "grade": 4, "raises": {"mag": 10}, "effects": {"key_power": [0.15, 0.3]},
			"text": "마력 +10\nQ, E, R 스킬 공격력 +15%(이예현의 스킬은 +30%)\n도살자의 검이 가방에 있으면 그 스킬 공격력 효과의 절반도 받음"},
		{"id": "slayer_sword", "name": "도살자의 검", "slot": "weapon", "owner": "yehyeon", "grade": 4, "raises": {"str": 10}, "effects": {"space_power": [0.15, 0.3]},
			"text": "근력 +10\nSPACE 스킬 공격력 +15%(이예현의 스킬은 +30%)\n심판자의 검이 가방에 있으면 그 스킬 공격력 효과의 절반도 받음"},
		{"id": "archangel_feather", "name": "대천사의 깃털", "slot": "accessory", "owner": "yehyeon", "grade": 3, "raises": {"vit": 8}, "effects": {"guard": [0.05, 0.05], "feather_shield": [1.0, 1.0]},
			"text": "체력 +8\n받는 피해 5% 감소\n대천사의 가호를 열었다면 웨이브마다 한 번, 체력이 50% 아래로 내려갈 때 최대 체력의 20%만큼 보호막(10초)"},
		{"id": "red_lined_jacket", "name": "붉은 안감의 검은 재킷", "slot": "clothes", "owner": "yehyeon", "grade": 2, "effects": {"guard": [0.05, 0.05], "red_lining": [0.1, 0.1]},
			"text": "받는 피해 5% 감소\n흐트러짐이 끝나면 5초 동안 주는 피해 +10%"},
		{"id": "cross_chain", "name": "십자가 사슬", "slot": "accessory", "owner": "yehyeon", "grade": 1, "raises": {"str": 3, "mag": 3}, "effects": {},
			"text": "근력 +3\n마력 +3"},
		{"id": "red_tassel_pin", "name": "붉은 술 머리핀", "slot": "head", "owner": "yehyeon", "grade": 0, "effects": {"low_power": [0.03, 0.03]},
			"text": "체력이 50% 아래면 주는 피해 +3%"},
	],
	"nahia": [
		{"id": "icarus_wings", "name": "이카로스의 날개", "slot": "accessory", "owner": "taehyeon", "grade": 4, "effects": {"speed": [0.08, 0.08], "feathers": [1.0, 1.0]},
			"text": "이동속도 +8%\nF: 깃털 12개를 사방에 흩뿌려\n1d(근력, 민첩, 마력 중 가장 높은 것) x 2 피해. 쿨타임 15초"},
		{"id": "blood_pack", "name": "혈액 팩", "slot": "accessory", "owner": "taehyeon", "grade": 0, "effects": {"rest": [0.02, 0.02]},
			"text": "웨이브 종료 회복량 +2%"},
		{"id": "broken_fang", "name": "부러진 송곳니", "slot": "weapon", "owner": "taehyeon", "grade": 0, "effects": {"space_power": [0.05, 0.15]},
			"text": "SPACE 스킬 공격력 +5%\n이태현의 스킬이면 +15%"},
		{"id": "black_boots", "name": "검은 가죽 부츠", "slot": "shoes", "owner": "taehyeon", "grade": 1, "effects": {"speed": [0.06, 0.06], "hurt_speed": [0.06, 0.06]},
			"text": "이동속도 +6%\n체력이 40% 아래면 +12%"},
		{"id": "ruby_necklace", "name": "붉은 보석 목걸이", "slot": "accessory", "owner": "taehyeon", "grade": 2, "raises": {"str": 5}, "effects": {"drink": [0.5, 0.5]},
			"text": "근력 +5\n흡혈귀와 흡혈의 회복 한도 +50%"},
		{"id": "epaulette_coat", "name": "금빛 견장 코트", "slot": "clothes", "owner": "taehyeon", "grade": 3, "effects": {"guard": [0.08, 0.08], "blood_cost": [0.2, 0.2]},
			"text": "받는 피해 8% 감소\n혈마법에 쓰는 체력 20% 감소"},
		{"id": "ideal_lance", "name": "이상을 쫓던 창", "slot": "weapon", "owner": "taehyeon", "grade": 4, "raises": {"str": 10}, "effects": {"space_power": [0.15, 0.15], "lance_bleed": [0.1, 0.1]},
			"text": "근력 +10\nSPACE 스킬 공격력 +15%\n혈창이 흘리게 하는 피 20% -> 30%"},
		{"id": "thorn_helm", "name": "금빛 가시 투구", "slot": "head", "owner": "taehyeon", "grade": 5, "raises": {"vit": 12, "str": 12, "agi": 12, "mag": 12, "pro": 12}, "effects": {"space_power": [0.1, 0.1], "key_power": [0.1, 0.1], "ideal_stage": [1.0, 1.0]},
			"text": "모든 스탯 +12\n모든 스킬 공격력 +10%\n이상을 쫓는의 단계 +1\n이미 마지막 단계면 찐돈 흉내의 쿨타임 5초 감소"},
		{"id": "iron_powder", "name": "쇳가루", "slot": "accessory", "owner": "rin", "grade": 0, "effects": {"powder": [0.05, 0.05]},
			"text": "SPACE 스킬에 맞은 적이\n2초 동안 5% 느려짐"},
		{"id": "iron_bead", "name": "쇠구슬", "slot": "weapon", "owner": "rin", "grade": 0, "effects": {"q_power": [0.05, 0.05], "more_beads": [1.0, 1.0]},
			"text": "Q 스킬 공격력 +5%\n린의 쇠구슬이면 한 개를 더 쏨"},
		{"id": "iron_chain", "name": "사슬", "slot": "accessory", "owner": "rin", "grade": 1, "effects": {"guard": [0.03, 0.03], "spike_through": [1.0, 1.0]},
			"text": "받는 피해 3% 감소\n린의 사슬촉이 뒤에 있는\n적 하나를 더 꿰뚫음"},
		{"id": "silver_wire", "name": "철사", "slot": "weapon", "owner": "rin", "grade": 2, "raises": {"pro": 5}, "effects": {"reach": [0.1, 0.2]},
			"text": "숙련 +5\nSPACE 스킬 범위 +10%\n린의 스킬이면 +20%"},
		{"id": "silver_cravat", "name": "은백의 크라바트", "slot": "accessory", "owner": "rin", "grade": 3, "raises": {"pro": 3, "agi": 3, "str": 3}, "effects": {"max_mp": [0.1, 0.1], "shard_time": [6.0, 6.0]},
			"text": "숙련, 민첩, 근력 +3\n최대 MP +10%\n쇳조각이 남는 시간 12초 -> 18초"},
		{"id": "silver_mask", "name": "은백의 가면", "slot": "head", "owner": "rin", "grade": 4, "raises": {"pro": 4, "agi": 4, "str": 4}, "effects": {"boss_power": [0.1, 0.1], "deceit": [6.0, 6.0]},
			"text": "숙련, 민첩, 근력 +4\n보스에게 주는 피해 +10%\n기만이 20초가 아니라 14초마다 일어남"},
		{"id": "silver_shoes", "name": "은장식 구두", "slot": "shoes", "owner": "rin", "grade": 1, "effects": {"speed": [0.06, 0.06], "quick_sloth": [0.5, 0.5]},
			"text": "이동속도 +6%\n태만이 0.5초 빨리 시작됨"},
		{"id": "villain_dress", "name": "악녀의 예복", "slot": "clothes", "owner": "rin", "grade": 2, "effects": {"max_hp": [0.08, 0.08], "shard_guard": [0.03, 0.03]},
			"text": "최대 체력 +8%\n쇳조각이 4개 이상이면\n받는 피해 3% 추가 감소"},
		{"id": "iron_lily", "name": "철 백합", "slot": "accessory", "owner": "rin", "grade": 5, "raises": {"vit": 12, "str": 12, "agi": 12, "mag": 12, "pro": 12}, "effects": {"space_power": [0.1, 0.1], "key_power": [0.1, 0.1], "lily": [1.0, 1.0]},
			"text": "모든 스탯 +12\n모든 스킬 공격력 +10%\n철 백합이 쇳조각 12개마다 피고\n회복이 4%로 늘어남"},
		{"id": "newsboy_cap", "name": "검은 헌팅캡", "slot": "head", "owner": "rei", "grade": 0, "effects": {"sight": [0.05, 0.05], "watch_time": [2.0, 2.0]},
			"text": "시야 +5%\n관찰이 2초 더 이어짐"},
		{"id": "black_loafers", "name": "검은 로퍼", "slot": "shoes", "owner": "rei", "grade": 0, "effects": {"speed": [0.04, 0.04], "scorn_speed": [0.03, 0.03]},
			"text": "이동속도 +4%\n체력이 50% 이상이면 +7%"},
		{"id": "dark_ribbon", "name": "검붉은 리본", "slot": "accessory", "owner": "rei", "grade": 1, "effects": {"max_mp": [0.08, 0.08], "scorn_cap": [0.005, 0.005]},
			"text": "최대 MP +8%\n약자 멸시로 회복하는 한도가\n최대 체력의 0.5% 늘어남"},
		{"id": "scalpel", "name": "수술용 메스", "slot": "weapon", "owner": "rei", "grade": 1, "effects": {"q_power": [0.07, 0.07], "body_cut_rest": [1.0, 1.0]},
			"text": "Q 스킬 공격력 +7%\n육체 절단의 쿨타임 -1초"},
		{"id": "surgeon_coat", "name": "집도의의 롱코트", "slot": "clothes", "owner": "rei", "grade": 2, "effects": {"max_hp": [0.08, 0.08], "scorn_guard": [0.03, 0.03]},
			"text": "최대 체력 +8%\n체력이 50% 이상이면\n받는 피해 3% 감소"},
		{"id": "jet_blades", "name": "칠흑의 쌍검", "slot": "weapon", "owner": "rei", "grade": 3, "raises": {"str": 5, "mag": 5}, "effects": {"reach": [0.1, 0.2]},
			"text": "근력, 마력 +5\nSPACE 스킬 범위 +10%\n쌍검술이면 +20%"},
		{"id": "piercing_eye", "name": "꿰뚫어 보는 눈", "slot": "accessory", "owner": "rei", "grade": 4, "raises": {"str": 8, "mag": 8}, "effects": {"cooldown": [0.1, 0.1], "watch_guard": [0.03, 0.03]},
			"text": "근력, 마력 +8\n모든 스킬 쿨타임 -10%\n관찰이 붙은 적에게 받는 피해가\n10%가 아니라 13% 줄어듦"},
		{"id": "severed_quirk", "name": "잘라낸 개성", "slot": "accessory", "owner": "rei", "grade": 5, "raises": {"vit": 12, "str": 12, "agi": 12, "mag": 12, "pro": 12}, "effects": {"space_power": [0.1, 0.1], "key_power": [0.1, 0.1], "cut_time": [2.0, 2.0]},
			"text": "모든 스탯 +12\n모든 스킬 공격력 +10%\n개성 절단의 효과가\n2초 더 이어짐(최대 12초)"},
		{"id": "burn_cream", "name": "화상 크림", "slot": "accessory", "owner": "dabi", "grade": 0, "effects": {"cream": [0.003, 0.003], "heat_less": [0.1, 0.1]},
			"text": "맞으면 최대 체력의 0.3% 회복\n(웨이브마다 15번까지)\n열기로 잃는 체력 10% 감소"},
		{"id": "buckle_boots", "name": "버클 워커", "slot": "shoes", "owner": "vector", "grade": 0, "effects": {"speed": [0.04, 0.04], "water_speed": [0.03, 0.03]},
			"text": "이동속도 +4%\n물이 3L 이상이면 +7%"},
		{"id": "false_mask", "name": "가면", "slot": "head", "owner": "vector", "grade": 1, "effects": {"start_guard": [0.2, 0.2]},
			"text": "웨이브가 시작되고 5초 동안\n받는 피해 20% 감소"},
		{"id": "leather_gloves", "name": "검은 가죽 장갑", "slot": "accessory", "owner": "vector", "grade": 1, "effects": {"q_power": [0.07, 0.12]},
			"text": "Q 스킬 공격력 +7%\n벡터의 스킬이면 +12%"},
		{"id": "black_hoodie", "name": "검은 후드 재킷", "slot": "clothes", "owner": "vector", "grade": 2, "effects": {"max_hp": [0.08, 0.08], "wet_guard": [0.03, 0.03]},
			"text": "최대 체력 +8%\n젖은 적에게 받는 피해 3% 감소"},
		{"id": "water_demon", "name": "물의 악마", "slot": "weapon", "owner": "vector", "grade": 3, "raises": {"str": 5, "mag": 5}, "effects": {"space_power": [0.1, 0.2]},
			"text": "근력, 마력 +5\nSPACE 스킬 공격력 +10%\n물의 칼날이면 +20%"},
		{"id": "golden_circlet", "name": "긴고아", "slot": "head", "owner": "dabi", "grade": 4, "raises": {"mag": 8, "agi": 8}, "effects": {"cooldown": [0.1, 0.1], "heat_half": [0.5, 0.5]},
			"text": "마력, 민첩 +8\n모든 스킬 쿨타임 -10%\n열기로 잃는 체력이 절반"},
		{"id": "billions", "name": "44억 5000만", "slot": "accessory", "owner": "dabi", "grade": 5, "raises": {"vit": 8, "str": 8, "agi": 8, "mag": 8, "pro": 8}, "effects": {"wave_fate": [1.0, 1.0]},
			"text": "모든 스탯 +8\n웨이브를 마칠 때마다 운명점 +1"},
	],
	"web": [
		{"id": "yo_robe", "name": "푸른 물이 든 백의", "slot": "clothes", "owner": "yoru", "grade": 3, "raises": {"mag": 5}, "effects": {"guard": [0.05, 0.05], "yo_robe": [0.0, 0.5]},
			"text": "마력 +5\n받는 피해 -5%\n시오미 요루의 스킬이면 부여하는 잔상 +50%"},
		{"id": "yo_veil", "name": "얼굴을 가린 면사", "slot": "head", "owner": "yoru", "grade": 2, "raises": {"mag": 4}, "effects": {"stagger_guard": [0.1, 0.1]},
			"text": "마력 +4\n흐트러진 동안 받는 피해 -10%"},
		{"id": "yo_knot", "name": "푸른 매듭", "slot": "accessory", "owner": "yoru", "grade": 1, "raises": {"mag": 4}, "effects": {"mp_cost": [0.03, 0.03]},
			"text": "마력 +4\nMP 소모 -3%"},
		{"id": "yo_tassel", "name": "칼자루의 술", "slot": "accessory", "owner": "yoru", "grade": 0, "raises": {"mag": 2}, "effects": {},
			"text": "마력 +2"},
		{"id": "cal_ticket", "name": "전시회 입장권", "slot": "accessory", "owner": "callisto", "grade": 0, "raises": {"pro": 2}, "effects": {},
			"text": "숙련 +2"},
		{"id": "cal_hat", "name": "구멍 뚫린 챙 모자", "slot": "head", "owner": "callisto", "grade": 1, "raises": {"pro": 4}, "effects": {"cal_hat": [1.0, 1.0]},
			"text": "숙련 +4\n조망이 1 늘어난 채 시작"},
		{"id": "cal_robe", "name": "마에스트로의 예복", "slot": "clothes", "owner": "callisto", "grade": 2, "effects": {"guard": [0.05, 0.05], "cal_robe": [0.03, 0.03]},
			"text": "받는 피해 -5%\n조망이 있는 동안에는 -8%"},
		{"id": "cal_tibia", "name": "작품명 티비아", "slot": "weapon", "owner": "callisto", "grade": 4, "raises": {"pro": 10}, "effects": {"space_power": [0.1, 0.2], "key_power": [0.1, 0.2], "bleed": [0.0, 0.1]},
			"text": "숙련 +10\n스킬 피해 +10%\n칼리스토의 스킬이면 +20%, 출혈 +10%p"},
		{"id": "cal_unfinished", "name": "미완성 걸작", "slot": "accessory", "owner": "callisto", "grade": 5, "raises": {"vit": 12, "str": 12, "agi": 12, "mag": 12, "pro": 12}, "effects": {"space_power": [0.1, 0.1], "key_power": [0.1, 0.1], "ally_power": [0.3, 0.3], "cal_crowd": [4.0, 4.0]},
			"text": "모든 스탯 +12\n모든 스킬 공격력 +10%\n소환된 아군의 피해 +30%\n칼리스토의 인형 한도 +4"},
		{"id": "torn_primer", "name": "찢어진 교본의 옷", "slot": "clothes", "owner": "", "grade": 1, "effects": {"lesson": [0.05, 0.05]},
			"text": "공격으로 적을 쓰러뜨리면 다음 스킬의 피해 +5%"},
		{"id": "messy_pin", "name": "부스스한 머리핀", "slot": "head", "owner": "", "grade": 1, "effects": {"speed": [0.05, 0.05]},
			"text": "이동속도 +5%"},
		{"id": "magazine", "name": "버려진 해결사 잡지", "slot": "accessory", "owner": "", "grade": 1, "effects": {"guard": [0.05, 0.05]},
			"text": "받는 피해 5% 감소"},
		{"id": "flesh", "name": "떨어져나간 살점", "slot": "accessory", "owner": "", "grade": 1, "effects": {"power": [0.05, 0.05]},
			"text": "가하는 피해 +5%"},
		{"id": "scabbard", "name": "누군가의 검집", "slot": "accessory", "owner": "", "grade": 1, "effects": {"cooldown": [0.05, 0.05]},
			"text": "스킬 쿨타임 -5%"},
		{"id": "whiskey", "name": "위스키 한 잔", "slot": "accessory", "owner": "valentina", "grade": 3, "effects": {"whiskey": [1.0, 1.0], "after_speed": [0.0, 0.3], "after_power": [0.0, 0.2]},
			"text": "공격으로 적을 쓰러뜨리면 그 자리의 3x3칸이 터져 1d근력 피해\n발렌치나의 스킬이면 쓴 뒤 10초 동안\n이동속도 +30%, 스킬 피해 +20%"},
		{"id": "cigar", "name": "피우던 시가", "slot": "accessory", "owner": "valentina", "grade": 0, "effects": {"power": [0.02, 0.04]},
			"text": "가하는 피해 +2%\n발렌치나의 스킬이면 +4%"},
		{"id": "red_hat", "name": "챙 넓은 붉은 모자", "slot": "head", "owner": "valentina", "grade": 2, "raises": {"pro": 4}, "effects": {"avoid_speed": [0.15, 0.15]},
			"text": "숙련 +4\n공격을 피하거나 무효로 한 뒤\n3초 동안 이동속도 +15%"},
		{"id": "palermo", "name": "팔레르모의 쌍검", "slot": "weapon", "owner": "valentina", "grade": 4, "raises": {"str": 8, "pro": 8}, "effects": {"space_power": [0.1, 0.2], "key_power": [0.1, 0.2]},
			"text": "근력, 숙련 +8\n스킬 피해 +10%\n발렌치나의 스킬이면 +20%"},
		{"id": "dim_foresight", "name": "불완전한 예지안", "slot": "accessory", "owner": "valentina", "grade": 5, "raises": {"vit": 12, "str": 12, "agi": 12, "mag": 12, "pro": 12}, "effects": {"space_power": [0.1, 0.1], "key_power": [0.1, 0.1], "foresight": [1.0, 1.0], "foresight_power": [0.2, 0.2]},
			"text": "모든 스탯 +12\n모든 스킬 공격력 +10%\n웨이브를 시작할 때 예지안 +1\n예지안이 공격을 막으면\n5초 동안 가하는 피해 +20%"},
		{"id": "oracle_flower", "name": "지령의 꽃", "slot": "accessory", "owner": "ruen", "grade": 3, "effects": {"sink": [1.0, 1.0], "cooldown": [0.0, 0.2], "reach": [0.0, 0.1]},
			"text": "공격이 침잠을 부여\n뤼엔의 스킬이면 쿨타임 -20%, 범위 +10%"},
		{"id": "iron_comic", "name": "철의 군세 시리즈 4번", "slot": "accessory", "owner": "matthias", "grade": 3, "effects": {"guard": [0.1, 0.1], "space_power": [0.0, 0.3], "key_power": [0.0, 0.3], "after_guard": [0.0, 0.2]},
			"text": "받는 피해 10% 감소\n마티아스의 스킬이면 가하는 피해 +30%\n쓴 뒤 10초 동안 받는 피해 20% 감소"},
		{"id": "maestro_ring", "name": "마에스트로의 반지", "slot": "accessory", "owner": "callisto", "grade": 3, "effects": {"power": [0.1, 0.1], "dice_plus": [0.0, 5.0]},
			"text": "가하는 피해 +10%\n칼리스토의 스킬이면 주사위의 최솟값과 최댓값 +5"},
		{"id": "wisdom_sword", "name": "지혜성도", "slot": "weapon", "owner": "yoru", "grade": 4, "raises": {"mag": 10}, "effects": {"cooldown": [0.1, 0.1], "echo": [0.0, 0.3]},
			"text": "마력 +10\n스킬 쿨타임 -10%\n시오미 요루의 스킬이면 맞은 적에게\n1초 뒤 준 피해의 30%만큼 추가 피해"},
		{"id": "mat_shades", "name": "검은 선글라스", "slot": "head", "owner": "matthias", "grade": 0, "raises": {"str": 2, "vit": 2}, "effects": {},
			"text": "근력, 체력 +2"},
		{"id": "mat_chain", "name": "다리에 감은 금사슬", "slot": "shoes", "owner": "matthias", "grade": 1, "raises": {"vit": 5}, "effects": {"stagger_guard": [0.1, 0.1]},
			"text": "체력 +5\n흐트러진 동안 받는 피해 -10%"},
		{"id": "mat_cape", "name": "보라색 털 망토", "slot": "clothes", "owner": "matthias", "grade": 2, "raises": {"vit": 5}, "effects": {"guard": [0.05, 0.05], "mat_cape": [0.05, 0.05]},
			"text": "체력 +5\n받는 피해 -5%\n체력이 절반 이하면 대신 -10%"},
		{"id": "mat_ledger", "name": "원한 장부", "slot": "accessory", "owner": "matthias", "grade": 4, "raises": {"str": 8, "vit": 8}, "effects": {"mat_grudge": [0.01, 0.02]},
			"text": "근력, 체력 +8\n맞을 때마다 그 웨이브 동안\n가하는 피해 +1%(최대 15%)\n마티아스의 스킬이면 대신 +2%(최대 30%)"},
		{"id": "mat_laevatein", "name": "마검ㅡ레바테인", "slot": "weapon", "owner": "matthias", "grade": 5, "raises": {"vit": 8, "str": 8, "agi": 8, "mag": 8, "pro": 8}, "effects": {"power": [0.6, 1.0], "mat_burn": [0.1, 0.1], "mat_open": [1.0, 1.0], "mat_doom": [0.01, 0.01]},
			"text": "모든 스탯 +8\n가하는 피해 +60%\n마티아스의 스킬이면 대신 +100%\n모든 공격이 피해의 10%만큼 화상\n유적 속 검의 봉인을 열었다면 봉인 7로 시작\n적이 있는 동안 나, 소환된 아군, 파티원 모두\n1초마다 최대 체력의 1%를 잃음"},
	],
	"garden": [
		{"id": "el_flute", "name": "엘로이즈의 플루트", "slot": "weapon", "owner": "eloise", "grade": 4, "raises": {"mag": 8, "pro": 8}, "effects": {"ally_power": [0.15, 0.15], "space_power": [0.1, 0.2], "key_power": [0.1, 0.2]},
			"text": "마력 +8, 숙련 +8\n소환된 아군이 주는 피해 +15%\n스킬 피해 +10% (엘로이즈의 스킬이면 +20%)"},
		{"id": "el_string", "name": "구속의 끈", "slot": "accessory", "owner": "eloise", "grade": 3, "effects": {"el_string": [0.5, 0.5], "ally_power": [0.2, 0.2]},
			"text": "소환하는 스킬의 MP 소모 -50%\n소환된 아군이 주는 피해 +20%"},
		{"id": "el_glow", "name": "푸른 휘광", "slot": "accessory", "owner": "eloise", "grade": 3, "effects": {"el_glow": [0.04, 0.04]},
			"text": "Q, E, R에 쓴 MP 10마다 그 스킬의 피해 +4%\n한 번에 MP를 30 이상 쓰면 MP 5 회복"},
		{"id": "el_wing", "name": "음속 날개의 초월석 \"Z\"", "slot": "shoes", "owner": "eloise", "grade": 2, "raises": {"agi": 5}, "effects": {"speed": [0.05, 0.05], "el_wing": [0.05, 0.05]},
			"text": "민첩 +5\n이동속도 +5%\n마력을 쓰는 공격의 피해 +5%"},
		{"id": "el_bag", "name": "축제 용품 가방", "slot": "accessory", "owner": "eloise", "grade": 2, "effects": {"el_bag": [1.0, 1.0]},
			"text": "웨이브마다 하나를 꺼냄\n꽃잎 돗자리: 5초마다 체력 0.5% 회복\n여름 폭죽: 준 피해의 5%만큼 소각\n단풍 부채: 이동속도 +8%\n눈꽃 생성기: 5초마다 맞힌 적이 3초 동안 20% 느려짐(보스 10%)"},
		{"id": "el_bear", "name": "곰돌이 인형", "slot": "accessory", "owner": "eloise", "grade": 1, "raises": {"vit": 3}, "effects": {"stagger_guard": [0.1, 0.1]},
			"text": "체력 +3\n흐트러진 동안 받는 피해 -10%"},
		{"id": "ana_bow", "name": "볼코바의 전투용 활", "slot": "weapon", "owner": "anastasia", "grade": 4, "raises": {"str": 8, "agi": 8}, "effects": {"space_power": [0.1, 0.2], "key_power": [0.1, 0.2], "ana_far": [0.1, 0.1]},
			"text": "근력 +8, 민첩 +8\n스킬 피해 +10% (아냐스타샤의 스킬이면 +20%)\n멀리 있는 적에게 주는 피해 +10%"},
		{"id": "ana_sword", "name": "“용사”의 검", "slot": "weapon", "owner": "anastasia", "grade": 3, "raises": {"str": 6}, "effects": {"ana_hero": [1.0, 1.0]},
			"text": "근력 +6\n싸우는 동안 용사의 숨결을 쌓음(1~19)\n10 이상이면 근력을 쓰는 공격의 피해 +10%, 19이면 10% 더\n19일 때 쓰러질 피해를 받으면 버티고 역전의 용사가 됨"},
		{"id": "ana_boots", "name": "볼코바의 굽 높은 부츠", "slot": "shoes", "owner": "anastasia", "grade": 2, "effects": {"speed": [0.06, 0.06], "ana_boots": [1.0, 1.0]},
			"text": "이동속도 +6%\n관통샷과 심장 노리기를 겨누는 동안 줄어드는 이동속도가 절반이 됨"},
		{"id": "ana_tune", "name": "음색의 기억", "slot": "accessory", "owner": "anastasia", "grade": 1, "effects": {"ana_tune": [1.0, 1.0]},
			"text": "10웨이브에 한 번, 추출 주사위가 가장 높은 눈으로 나옴"},
		{"id": "ana_cigar", "name": "볼코바의 시가", "slot": "accessory", "owner": "anastasia", "grade": 1, "raises": {"str": 3}, "effects": {"ana_calm": [0.15, 0.15]},
			"text": "근력 +3\n흐트러지는 시간 15% 감소"},
		{"id": "ana_forge", "name": "니엔의 1회용 단조 기계", "slot": "accessory", "owner": "anastasia", "grade": 0, "effects": {"ana_forge": [1.0, 1.0]},
			"text": "장착한 동안, 다음 아이템 강화 한 번이 강화 주사위를 쓰지 않음\n쓰면 사라짐"},
		{"id": "sis_daggers", "name": "시샤의 쌍단검", "slot": "weapon", "owner": "sisya", "grade": 4, "raises": {"agi": 8, "pro": 8}, "effects": {"space_power": [0.1, 0.2], "key_power": [0.1, 0.2]},
			"text": "민첩 +8, 숙련 +8\n스킬 피해 +10% (시샤의 스킬이면 +20%)"},
		{"id": "sis_compass", "name": "시샤의 나침반", "slot": "accessory", "owner": "sisya", "grade": 3, "raises": {"agi": 6}, "effects": {"boss_power": [0.1, 0.1]},
			"text": "민첩 +6\n보스에게 주는 피해 +10%"},
		{"id": "sis_pin", "name": "시샤의 머리핀", "slot": "head", "owner": "sisya", "grade": 2, "raises": {"pro": 5}, "effects": {"sis_pin": [3.0, 3.0]},
			"text": "숙련 +5\n웨이브를 시작할 때 악보 3을 얻음"},
		{"id": "sis_boots", "name": "시샤의 끈 부츠", "slot": "shoes", "owner": "sisya", "grade": 2, "effects": {"speed": [0.06, 0.06], "sis_boots": [0.04, 0.04]},
			"text": "이동속도 +6%\n빨라지는 선율이 있으면 +10%"},
		{"id": "sis_map", "name": "바다 지도", "slot": "accessory", "owner": "sisya", "grade": 2, "effects": {"sight": [0.1, 0.1], "sis_map": [0.1, 0.1]},
			"text": "시야 +10%\n웨이브의 첫 10초 동안 이동속도 +10%"},
		{"id": "sis_shell", "name": "소라 조개", "slot": "accessory", "owner": "sisya", "grade": 1, "effects": {"sis_shell": [2.0, 2.0]},
			"text": "5초마다 MP 2 회복"},
		{"id": "sis_wrist", "name": "시샤의 손목 장식", "slot": "accessory", "owner": "sisya", "grade": 0, "raises": {"agi": 3}, "effects": {},
			"text": "민첩 +3"},
		{"id": "tj_dagger", "name": "슈의 의식 단검", "slot": "weapon", "owner": "timje", "grade": 2, "raises": {"mag": 5}, "effects": {"tj_rite": [0.05, 0.05], "tj_first": [0.15, 0.15]},
			"text": "마력 +5\n근력을 쓰는 공격이 맞으면 1d마력 x 0.05의 추가 피해\n마력을 쓰는 스킬의 첫 타 피해 +15%"},
		{"id": "tj_tool", "name": "제단 설치용 오리지늄 가공 공구", "slot": "accessory", "owner": "timje", "grade": 2, "effects": {"ally_power": [0.12, 0.12], "guard": [0.05, 0.05], "tj_ally_guard": [0.05, 0.05]},
			"text": "소환된 아군이 주는 피해 +12%\n나와 소환된 아군이 받는 피해 -5%"},
		{"id": "tj_scar", "name": "초록 빛 돌의 광흔", "slot": "accessory", "owner": "timje", "grade": 1, "raises": {"mag": 7, "agi": -2}, "effects": {},
			"text": "마력 +7, 민첩 -2"},
		{"id": "tj_chip", "name": "가공된 오리지늄 파편", "slot": "accessory", "owner": "timje", "grade": 0, "raises": {"mag": 3}, "effects": {},
			"text": "마력 +3"},
		{"id": "tj_white", "name": "흰 빛의 돌", "slot": "accessory", "owner": "timje", "grade": 0, "effects": {},
			"text": "효과 없음"},
		{"id": "bandage_roll", "name": "붕대", "slot": "accessory", "owner": "werna", "grade": 0, "effects": {"rest": [0.02, 0.02], "bandage_more": [1.0, 1.0]},
			"text": "웨이브 종료 회복량 +2%\n베르나의 단단한 붕대가 감아 주는 붕대 +1"},
		{"id": "praise_sticker", "name": "칭찬 스티커", "slot": "accessory", "owner": "werna", "grade": 1, "effects": {"praise": [1.0, 1.0]},
			"text": "끼고 웨이브를 마칠 때마다\n다음 웨이브 동안 무작위 스탯 하나 +6"},
		{"id": "wool_clothes", "name": "양털", "slot": "clothes", "owner": "werna", "grade": 2, "effects": {"guard": [0.05, 0.05], "wool_time": [2.0, 2.0]},
			"text": "받는 피해 5% 감소\n베르나의 따스한 양털이 2초 더 이어짐"},
		{"id": "medicine_bag", "name": "약품 가방", "slot": "accessory", "owner": "werna", "grade": 3, "effects": {"heal_more": [0.15, 0.15], "kit": [0.1, 0.1]},
			"text": "받는 회복 +15%\n웨이브마다 한 번, 체력이 40% 아래로 내려가면\n최대 체력의 10% 회복"},
		{"id": "bell_choker", "name": "방울 초커", "slot": "accessory", "owner": "werna", "grade": 1, "effects": {"mp_gain": [0.08, 0.08], "bell_reach": [0.15, 0.15]},
			"text": "MP 회복량 +8%\n베르나의 믿는 선의의 범위 +15%"},
		{"id": "fur_boots", "name": "털 달린 통굽 부츠", "slot": "shoes", "owner": "werna", "grade": 2, "effects": {"speed": [0.06, 0.06], "cover_speed": [0.04, 0.04]},
			"text": "이동속도 +6%\n보호막이 있으면 +10%"},
		{"id": "doctor_cap", "name": "군의관의 제모", "slot": "head", "owner": "werna", "grade": 4, "raises": {"mag": 8, "vit": 8}, "effects": {"doctor_ease": [0.5, 0.5], "care": [0.15, 0.15]},
			"text": "마력, 체력 +8\n스킬로 주는 회복량 +15%\n베르나의 군의관으로 줄어드는 피해가 절반이 됨"},
		{"id": "kept_names", "name": "잊지 않은 이름들", "slot": "accessory", "owner": "werna", "grade": 5, "raises": {"vit": 8, "str": 8, "agi": 8, "mag": 8, "pro": 8}, "effects": {"names": [0.15, 0.15], "care": [0.0, 0.2]},
			"text": "모든 스탯 +8\n베르나의 스킬로 주는 회복량 +20%\n웨이브마다 한 번 죽을 피해를 받으면 체력 1로 3초 동안 버티고\n최대 체력의 15% 회복"},
		{"id": "mab_daggers", "name": "단검 두 자루", "slot": "weapon", "owner": "mable", "grade": 4, "raises": {"agi": 10}, "effects": {"space_power": [0.15, 0.3], "key_power": [0.0, 0.3]},
			"text": "민첩 +10\nSPACE 스킬 공격력 +15%\n메이블의 스킬이면 어느 칸이든 대신 +30%"},
		{"id": "mab_cloak", "name": "메이블의 망토", "slot": "clothes", "owner": "mable", "grade": 3, "raises": {"agi": 5}, "effects": {"mab_evade": [0.05, 0.05], "mab_cloak": [0.1, 0.1]},
			"text": "민첩 +5\n5% 확률로 공격을 회피\n은둔 생활을 열었다면 대신 자동 회피의 확률과 한도 +10%p"},
		{"id": "mab_glasses", "name": "동그란 안경", "slot": "head", "owner": "mable", "grade": 2, "raises": {"pro": 5}, "effects": {"scar_more": [2.0, 2.0]},
			"text": "숙련 +5\n메이블로 남긴 흉터가 2초 더 이어짐"},
		{"id": "mab_boots", "name": "끈 묶은 부츠", "slot": "shoes", "owner": "mable", "grade": 2, "effects": {"speed": [0.06, 0.06], "dodge_speed": [0.06, 0.06]},
			"text": "이동속도 +6%\n공격을 피한 뒤 2초 동안은 +12%"},
		{"id": "mab_strap", "name": "별 장식 어깨끈", "slot": "accessory", "owner": "mable", "grade": 1, "raises": {"agi": 3}, "effects": {"dodge_mp": [3.0, 3.0]},
			"text": "민첩 +3\n공격을 피하면 MP 3 회복(1초에 한 번)"},
		{"id": "mab_gloves", "name": "손가락 없는 장갑", "slot": "accessory", "owner": "mable", "grade": 0, "effects": {"space_power": [0.03, 0.03]},
			"text": "SPACE 스킬 공격력 +3%"},
		{"id": "sila_hydrangea", "name": "붉은 수국", "slot": "accessory", "owner": "sila", "grade": 4, "raises": {"mag": 12, "vit": 12}, "effects": {"sila_blood_more": [2.0, 2.0]},
			"text": "마력, 체력 +12\n혈흔의 한도가 12가 됨"},
		{"id": "sila_bloodflow", "name": "피의 흐름", "slot": "weapon", "owner": "sila", "grade": 3, "raises": {"mag": 6}, "effects": {"sila_first": [2.0, 2.0], "space_power": [0.0, 0.12], "key_power": [0.0, 0.12]},
			"text": "마력 +6\n실라의 스킬 피해 +12%\n웨이브를 시작할 때 혈흔 2"},
		{"id": "sila_horn", "name": "붉은 술 뿔장식", "slot": "head", "owner": "sila", "grade": 2, "raises": {"mag": 5}, "effects": {"sila_dye_more": [2.0, 2.0]},
			"text": "마력 +5\n날염이 2초 더 이어짐"},
		{"id": "sila_hakama", "name": "물든 하카마", "slot": "clothes", "owner": "sila", "grade": 2, "effects": {"guard": [0.05, 0.05], "sila_ease": [0.2, 0.2]},
			"text": "받는 피해 -5%\n실라의 스킬로 스스로 잃는 체력 -20%"},
		{"id": "sila_shoes", "name": "낡은 가죽신", "slot": "shoes", "owner": "sila", "grade": 1, "effects": {"speed": [0.04, 0.04], "sila_dye_speed": [0.04, 0.04]},
			"text": "이동속도 +4%\n날염 동안은 +8%"},
		{"id": "sila_scarf", "name": "미완성된 핏빛 목도리", "slot": "accessory", "owner": "sila", "grade": 0, "effects": {"rest": [0.02, 0.02]},
			"text": "웨이브 종료 회복량 +2%"},
		{"id": "shining_shard", "name": "빛나는 파편", "slot": "accessory", "owner": "ceres", "grade": 0, "effects": {"power": [0.02, 0.02], "mag_more": [0.0, 1.0]},
			"text": "가하는 피해 +2%\n세레스의 탄창 +1"},
		{"id": "cracker_box", "name": "반짝이는 폭죽 상자", "slot": "accessory", "owner": "ceres", "grade": 1, "effects": {"cracker": [0.25, 0.25]},
			"text": "공격이 맞으면 25% 확률로 시야 안의 무작위 적에게 폭죽이 날아가\n1d근력 x 0.3 피해를 주고 소각 손상 2를 쌓음(1초에 한 번)"},
		{"id": "star_badge", "name": "별 휘장", "slot": "clothes", "owner": "ceres", "grade": 2, "effects": {"guard": [0.04, 0.04], "weak_ease": [0.5, 0.5]},
			"text": "받는 피해 4% 감소\n세레스의 재장전 뒤에 걸리는 취약이 절반이 됨"},
		{"id": "holy_bullet", "name": "신성탄", "slot": "accessory", "owner": "ceres", "grade": 2, "effects": {"fifth_strike": [0.4, 0.4], "holy_sooner": [0.0, 1.0]},
			"text": "5번째 SPACE 스킬마다 피해 +40%\n세레스의 신성탄이 재장전 한 번만큼 일찍 돌아옴"},
		{"id": "dream_pendant", "name": "지난 꿈의 펜던트", "slot": "accessory", "owner": "ceres", "grade": 3, "effects": {"lone": [0.12, 0.12], "seaborn_guard": [0.1, 0.1]},
			"text": "시야 안의 적이 하나뿐이면 가하는 피해 +12%\n시테러에게 받는 피해 10% 감소"},
		{"id": "platinum_guns", "name": "백금 쌍권총", "slot": "weapon", "owner": "ceres", "grade": 3, "raises": {"str": 5, "agi": 5}, "effects": {"space_power": [0.1, 0.2]},
			"text": "근력, 민첩 +5\nSPACE 스킬 공격력 +10%\n세레스의 스킬이면 대신 +20%"},
		{"id": "jelly_umbrella", "name": "해파리 우산", "slot": "weapon", "owner": "ceres", "grade": 4, "effects": {"jelly": [0.5, 0.5]},
			"text": "SPACE 스킬이 맞으면 50% 확률로 촉수가 나와\n맞은 적을 모두 한 번 더 공격(2초에 한 번)\n피해는 가장 높은 스탯으로 정함\n지각 55%: 1d스탯 x 0.5 피해, 최대 체력의 0.5% 회복\n존재증명 35%: 1d스탯 x 0.6 피해, MP 5 회복\n세레스의 스킬이면 MP 대신 탄 1발\n강림ㅡ강명 10%: 1d스탯 x 2.5 피해"},
		{"id": "blue_seed", "name": "검푸른 씨앗", "slot": "accessory", "owner": "ceres", "grade": 5, "raises": {"vit": 12, "str": 12, "agi": 12, "mag": 12, "pro": 12}, "effects": {"space_power": [0.1, 0.1], "key_power": [0.1, 0.1], "seed_slow": [0.1, 0.1], "seed_seaborn": [0.25, 0.25], "seaborn_guard": [0.15, 0.15]},
			"text": "모든 스탯 +12\n모든 스킬 공격력 +10%\n시야 안의 적이 10% 느려짐(보스 제외)\n시테러는 대신 25% 느려지고, 나에게 주는 피해 15% 감소"},
	],
	"holy_land": [
		{"id": "holy_pass", "name": "성국 통행증", "slot": "accessory", "owner": "luna", "grade": 0, "raises": {"agi": 2}, "effects": {},
			"text": "민첩 +2"},
		{"id": "sleep_mask", "name": "누군가의 수면안대", "slot": "head", "owner": "luna", "grade": 1, "raises": {"mag": 4}, "effects": {"space_power": [0.0, 0.03], "key_power": [0.0, 0.03]},
			"text": "마력 +4\n루나의 스킬 피해 +3%"},
		{"id": "seal_lock", "name": "누군가의 봉인 자물쇠", "slot": "accessory", "owner": "luna", "grade": 2, "effects": {"attack_lock": [1.0, 1.0]},
			"text": "맞으면 때린 적이 3초(보스 1초) 동안\n새 공격을 시작하지 못함(8초에 한 번)"},
		{"id": "puppet_doll", "name": "꼭두각시 인형", "slot": "accessory", "owner": "luna", "grade": 2, "effects": {"puppet": [1.0, 1.0]},
			"text": "맞으면 때린 적이 4초 동안 아군이 됨(15초에 한 번)\n보스는 대신 0.5초 멈춤"},
		{"id": "somania_proof", "name": "소마니아 교단의 증표", "slot": "accessory", "owner": "somania", "grade": 3, "effects": {"space_power": [0.1, 0.2], "key_power": [0.1, 0.2]},
			"text": "모든 스킬 공격력 +10%\n소마니아 교단 계열 스킬이면 대신 +20%"},
		{"id": "hairal_proof", "name": "하이랄 교단의 증표", "slot": "accessory", "owner": "hairal", "grade": 3, "effects": {"space_power": [0.0, 0.2], "key_power": [0.0, 0.2]},
			"text": "하이랄 교단 계열 스킬 피해 +20%"},
		{"id": "dragon_scale", "name": "용의 비늘", "slot": "clothes", "owner": "luna", "grade": 4, "raises": {"vit": 15}, "effects": {"max_hp": [0.1, 0.1]},
			"text": "체력 +15\n최대 체력 +10%"},
		{"id": "white_hair", "name": "무언가의 하얀 털", "slot": "accessory", "owner": "luna", "grade": 5, "raises": {"mag": 50}, "effects": {"max_hp": [-0.4, -0.4]},
			"text": "마력 +50\n최대 체력 -40%"},
	],
	"elvenheim": [
		{"id": "cuff_gloves", "name": "신관의 반장갑", "slot": "accessory", "owner": "sienaid", "grade": 0, "raises": {"mag": 2}, "effects": {},
			"text": "마력 +2"},
		{"id": "leaf_earring", "name": "초록 잎 귀걸이", "slot": "accessory", "owner": "sienaid", "grade": 1, "raises": {"agi": 2}, "effects": {"heal_more": [0.05, 0.05]},
			"text": "민첩 +2\n받는 회복 +5%"},
		{"id": "somania_rosary", "name": "여신의 묵주", "slot": "accessory", "owner": "sienaid", "grade": 2, "effects": {"shield_more": [0.15, 0.15], "holy_start": [15.0, 15.0]},
			"text": "내가 얻는 보호막 +15%\n시에나이드는 웨이브를 시작할 때 신성력이 40보다 적으면 40으로 참"},
		{"id": "somania_robe", "name": "소마니아 신관복", "slot": "clothes", "owner": "sienaid", "grade": 3, "raises": {"vit": 8, "mag": 8}, "effects": {"robe_guard": [0.04, 0.04]},
			"text": "체력, 마력 +8씩\n받는 피해 -4%"},
		{"id": "gungnir", "name": "궁니르", "slot": "weapon", "owner": "sienaid", "grade": 4, "raises": {"mag": 15}, "effects": {"r_power": [0.12, 0.12], "spear_power": [0.13, 0.13]},
			"text": "마력 +15\nR 스킬 피해 +12%\n시에나이드의 궁니르는 대신 +25%"},
		{"id": "do_sword", "name": "마검 전진패도 - 도[刀]", "slot": "weapon", "owner": "sienaid", "grade": 5, "raises": {"vit": 15, "agi": 15}, "effects": {"do_stack": [1.0, 1.0]},
			"text": "체력, 민첩 +15씩\n최대 체력의 1%를 잃을 때마다 축적 +2(최대 99)\nSPACE 스킬이 (축적 / 2)%만큼 세지고, 맞히면 축적이 절반이 됨\n별 \"축적\"이 있으면 두 배로 빨리 쌓임"},
		{"id": "aqua_sword", "name": "아쿠아 소드", "slot": "weapon", "owner": "siren_yukino", "grade": 1, "raises": {"str": 3, "mag": 3}, "effects": {"srn_sword_power": [0.1, 0.1]},
			"text": "근력, 마력 +3씩\n아쿠아 소드류 마검식의 피해 +10%"},
		{"id": "siren_necklace", "name": "세이렌의 목걸이", "slot": "accessory", "owner": "siren_yukino", "grade": 2, "raises": {"mag": 6}, "effects": {"mp_gain": [0.1, 0.1], "song_reach": [0.2, 0.2]},
			"text": "마력 +6\nMP 회복 +10%\n잠의 노래의 범위 +20%"},
		{"id": "despair_rapier", "name": "<절망> 절망의 레이피어", "slot": "weapon", "owner": "siren_yukino", "grade": 3, "raises": {"str": 8, "mag": 8}, "effects": {"space_power": [0.1, 0.2], "srn_engrave": [0.2, 0.2]},
			"text": "근력, 마력 +8씩\nSPACE 스킬 공격력 +10%\n세이렌::유키노의 스킬이면 +20%\n별 \"신성 <절망>\"이 있으면 20% 확률로 [절망]을 1 더 새김"},
		{"id": "flower_hairpin", "name": "꽃 머리핀", "slot": "head", "owner": "siren_yukino", "grade": 4, "raises": {"str": 10, "mag": 10}, "effects": {"space_power": [0.1, 0.1], "key_power": [0.1, 0.1], "srn_free": [5.0, 5.0]},
			"text": "근력, 마력 +10씩\n모든 스킬 공격력 +10%\n별 \"소녀의 첫 번째 비밀\"의 MP를 쓰지 않는 시간이 15초가 됨"},
		{"id": "elf_boots", "name": "숲길 가죽신", "slot": "shoes", "owner": "elf", "grade": 0, "raises": {"agi": 2}, "effects": {}, "elf": {"speed": 0.05},
			"text": "민첩 +2\n엘프면 이동속도 +5%"},
		{"id": "wind_band", "name": "바람깃 머리띠", "slot": "head", "owner": "elf", "grade": 1, "raises": {"agi": 3, "pro": 2}, "effects": {}, "elf": {"cooldown": 0.04},
			"text": "민첩 +3, 숙련 +2\n엘프면 스킬 쿨타임 -4%"},
		{"id": "moon_cloak", "name": "달빛 망토", "slot": "clothes", "owner": "elf", "grade": 2, "raises": {"agi": 5, "mag": 5}, "effects": {}, "elf": {"evade": 0.05},
			"text": "민첩, 마력 +5씩\n엘프면 5% 확률로 공격을 피함"},
		{"id": "elf_bow", "name": "세계수 가지 활", "slot": "weapon", "owner": "elf", "grade": 3, "raises": {"agi": 9, "pro": 6}, "effects": {}, "elf": {"space_power": 0.2},
			"text": "민첩 +9, 숙련 +6\n엘프면 SPACE 스킬 공격력 +20%"},
		{"id": "spirit_tear", "name": "정령의 눈물", "slot": "accessory", "owner": "elf", "grade": 3, "raises": {"mag": 9, "pro": 6}, "effects": {}, "elf": {"key_power": 0.15, "mp_gain": 0.15},
			"text": "마력 +9, 숙련 +6\n엘프면 Q/E/R 스킬 공격력 +15%, MP 회복 +15%"},
		{"id": "high_circlet", "name": "하이엘프의 서클릿", "slot": "head", "owner": "elf", "grade": 4, "raises": {"agi": 10, "mag": 10, "pro": 10}, "effects": {}, "elf": {"space_power": 0.12, "key_power": 0.12, "cooldown": 0.06},
			"text": "민첩, 마력, 숙련 +10씩\n엘프면 모든 스킬 공격력 +12%, 쿨타임 -6%"},
		{"id": "tree_seed", "name": "세계수의 씨앗", "slot": "accessory", "owner": "elf", "grade": 5, "raises": {"agi": 18, "mag": 18, "pro": 18}, "effects": {}, "elf": {"space_power": 0.2, "key_power": 0.2, "rise_hp": 1.0},
			"text": "민첩, 마력, 숙련 +18씩\n엘프면 모든 스킬 공격력 +20%\n별 \"세계수의 자식\"으로 되살아날 때 체력을 모두 되찾음"},
	],
	"tsa": [
		{"id": "ric_hwatu", "name": "모서리가 닳은 화투", "slot": "accessory", "owner": "riche", "grade": 0, "effects": {"luck": [0.001, 0.001]},
			"text": "아이템 드랍율 +0.1%"},
		{"id": "ric_gloves", "name": "열쇠를 쥐는 흰 장갑", "slot": "accessory", "owner": "riche", "grade": 1, "effects": {"space_cooldown": [0.05, 0.1]},
			"text": "SPACE 스킬 쿨타임 -5%\n리케의 스킬이면 대신 -10%"},
		{"id": "ric_fang", "name": "웨어울프의 이빨", "slot": "weapon", "owner": "riche", "grade": 2, "raises": {"agi": 5}, "effects": {"power": [0.1, 0.1]},
			"text": "민첩 +5\n가하는 피해 +10%"},
		{"id": "ric_robe", "name": "디에치 협회 영대", "slot": "clothes", "owner": "riche", "grade": 3, "raises": {"pro": 10}, "effects": {"guard": [0.05, 0.05], "ric_robe": [0.05, 0.05]},
			"text": "숙련 +10\n받는 피해 -5%\n별 \"영대\"를 열면 근력이 숙련의 1/5 대신 1/4만큼 오름"},
		{"id": "ric_key", "name": "열쇠파 열쇠 펜던트", "slot": "accessory", "owner": "riche", "grade": 4, "raises": {"pro": 10}, "effects": {"cooldown": [0.1, 0.1], "ric_key": [0.5, 0.5]},
			"text": "숙련 +10\n모든 스킬 쿨타임 -10%\n열쇠파 펜던트로 잃는 숙련이 절반, 늘어나는 위력은 그대로"},
		{"id": "remi_lolly", "name": "붉은 막대사탕", "slot": "accessory", "owner": "remiel", "grade": 0, "effects": {"rest": [0.02, 0.02], "remi_candy": [3.0, 3.0]},
			"text": "웨이브 종료 회복량 +2%\n갈증이 13초 뒤에 생김(원래 10초)"},
		{"id": "remi_pin", "name": "X자 머리핀", "slot": "head", "owner": "remiel", "grade": 1, "raises": {"agi": 3, "pro": 3}, "effects": {},
			"text": "민첩, 숙련 +3"},
		{"id": "remi_cape", "name": "찢어진 검은 망토", "slot": "clothes", "owner": "remiel", "grade": 2, "effects": {"speed": [0.06, 0.06], "remi_bleed": [0.0, 1.0]},
			"text": "이동속도 +6%\n레미엘의 스킬이 남기는 출혈이 1초 더 이어지고\n그만큼 피해도 늘어남"},
		{"id": "remi_sword", "name": "시 협회의 일본도", "slot": "weapon", "owner": "remiel", "grade": 3, "effects": {"remi_katana": [1.0, 1.0]},
			"text": "민첩 주사위를 1d(민첩-15)+20으로 굴림\n민첩이 16보다 낮으면 언제나 21"},
		{"id": "remi_shoes", "name": "시지프 :: 르누아르제 특제 신발", "slot": "shoes", "owner": "remiel", "grade": 4, "raises": {"agi": 8, "vit": 8}, "effects": {"remi_veil": [0.03, 0.05]},
			"text": "민첩, 체력 +8\n주는 피해의 3%만큼 5초 동안 보호막을 얻음\n레미엘의 스킬이면 5%\n이렇게 얻는 보호막은 최대 체력의 5%까지"},
	],
}


## 하나 뿐인 성냥개비를 쓰고 나면 남는 것. 아무 효과가 없다.
const MATCHBOX := {"id": "matchbox", "name": "이어져가는 성냥갑", "slot": "accessory", "effects": {}, "text": "성냥개비가 타 버리고 남은 성냥갑\n더는 효과가 없음"}


## 얻을 수 있는, 모든 테마의 아이템
static func all() -> Array:
	return every().filter(func(item): return item.id not in RESTING)


## id로 찾은 아이템. 없으면 빈 사전
static func find(id: String) -> Dictionary:
	for list: Array in THEMES.values():
		for item: Dictionary in list:
			if item.id == id:
				return item
	return {}


## 그 테마에서 나오는 것들. 다른 테마의 것이 함께 나오기도 한다.
static func _pool(theme: String) -> Array:
	return THEMES[theme] + SHARED.get(theme, []).map(find)


## 지금은 나오지 않는 것까지. 전에 얻은 물건을 찾을 때 쓴다.
static func every() -> Array:
	return THEMES.values().reduce(func(list, items): return list + items, [])


static func theme_of(id: String) -> String:
	for theme: String in THEMES:
		if THEMES[theme].any(func(item): return item.id == id):
			return theme
	return ""


static func roll(theme: String) -> Dictionary:
	return _make(theme, _pick_grade(with_trials(GRADE_WEIGHTS)))


## 보스를 처치했을 때 나오는 아이템들. 1개는 반드시, 나머지는 확률로 더 나온다.
## 보스전에서 받아들인 시련을 깼으면 그 1개가 HIDDEN_WEIGHTS대로 나온다.
static func roll_boss(theme: String, wave: int, is_hidden := false, is_stolen := false) -> Array[Dictionary]:
	var usual := STEAL_WEIGHTS if is_stolen else with_trials(boss_weights(wave))
	var weights := _hidden_weights(theme) if is_hidden else usual
	var items: Array[Dictionary] = [_make(theme, _pick_grade(weights))]
	for chance in BOSS_EXTRA_CHANCES:
		if randf() < chance:
			items.append(_make(theme, _pick_grade(usual)))
	return items


## 고급 이상의 아이템 하나. 그 테마에 있는 등급에서만 고른다.
static func roll_fine(theme: String) -> Dictionary:
	var weights: Array[float] = [0.0, 0.0, 70.0, 22.0, 7.5, 0.5]
	var grades := _pool(theme).filter(func(item): return item.id not in RESTING).map(func(item): return item.grade)
	for grade in weights.size():
		if grade not in grades:
			weights[grade] = 0.0
	return _make(theme, _pick_grade(weights))


static func _make(theme: String, grade: int) -> Dictionary:
	return _pool(theme).filter(func(item): return item.grade == _kept_grade(theme, grade) and item.id not in RESTING).pick_random().duplicate()


## 그 테마에서 grade보다 높은 가장 가까운 등급의 아이템. 없으면 빈 사전
static func better(theme: String, grade: int) -> Dictionary:
	var higher := _pool(theme).map(func(item): return item.grade).filter(func(kept): return kept > grade)
	return {} if higher.is_empty() else _make(theme, higher.min())


## 그 등급의 아이템이 없는 테마에서는 가장 가까운 아래 등급이, 아래에도 없으면 가장 낮은 등급이 대신 나온다.
static func _kept_grade(theme: String, grade: int) -> int:
	var grades: Array = _pool(theme).map(func(item): return item.grade)
	var lower := grades.filter(func(kept): return kept <= grade)
	return grades.min() if lower.is_empty() else lower.max()


## 받아들인 시련을 깼을 때 줄 수 있는 등급들
static func hidden_grades(theme: String) -> Array:
	return HIDDEN_WEIGHTS.keys().filter(func(grade): return _pool(theme).any(func(item): return item.grade == grade))


## 받아들인 시련을 깼을 때 그 등급이 나올 확률(%)
static func hidden_chance(theme: String, grade: int) -> int:
	var sum := 0.0
	for kept: int in hidden_grades(theme):
		sum += HIDDEN_WEIGHTS[kept]
	return roundi(HIDDEN_WEIGHTS[grade] / sum * 100.0)


static func _hidden_weights(theme: String) -> Array[float]:
	var weights: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	for grade: int in hidden_grades(theme):
		weights[grade] = HIDDEN_WEIGHTS[grade]
	return weights


static func boss_weights(wave: int) -> Array[float]:
	var step := clampi(int(wave / 10.0) - 1, 0, BOSS_MAX_STEP)
	var weights: Array[float] = [0.0, 100.0, 0.0, 0.0, 0.0, 0.0]
	for grade: int in BOSS_WEIGHTS:
		weights[grade] = BOSS_WEIGHTS[grade][0] + BOSS_WEIGHTS[grade][1] * step
		weights[1] -= weights[grade]
	return weights


## 시련의 보상으로 높은 등급의 확률을 올리고, 그만큼 낮은 등급부터 줄인다.
static func with_trials(weights: Array[float]) -> Array[float]:
	var raised: Array[float] = weights.duplicate()
	for grade in range(GRADES.size() - 1, 0, -1):
		var left := Trials.bonus("grade_%d" % grade)
		for low in grade:
			var part := minf(left, raised[low])
			raised[low] -= part
			raised[grade] += part
			left -= part
	return raised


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


static func title(item: Dictionary) -> String:
	return "%s (%s)" % [full_name(item), GRADES[item.grade].name]


## 강화했으면 이름 뒤에 횟수를 붙인다. "신발.N +3"
static func full_name(item: Dictionary) -> String:
	var count := enhance_count(item)
	return item.name + (" +%d" % count if count > 0 else "")


## 지금까지 강화한 횟수. 찬 칸에 다시 넣은 것도 센다.
static func enhance_count(item: Dictionary) -> int:
	return int(item.get("enhances", 0))


## 아이템 칸의 배경색
static func fill(item: Dictionary) -> Color:
	return UiKit.NIGHT.lerp(color(item), 0.35)


static func icon(item: Dictionary) -> Texture2D:
	return ICONS.get(item.get("id", ""), SLOT_ICONS[item.slot])


static func color(item: Dictionary) -> Color:
	return GRADES[item.grade].color


## 그림에 입히는 색. 따로 그린 그림은 제 색을 그대로 쓴다.
static func tint(item: Dictionary) -> Color:
	return Color.WHITE if ICONS.has(item.get("id", "")) else color(item)


static func point_range(item: Dictionary) -> Array:
	var points: Array = GRADES[item.grade].points
	return [maxi(points[0], Trials.other_low(points[1])), points[1]]


## 강화 주사위를 끼울 수 있는 칸의 수
static func socket_count(item: Dictionary) -> int:
	return item.grade + 1


## 끼운 강화들. [{grade, stat, value}]이고 빈 칸은 빈 사전. 강화한 적이 없으면 모두 빈 칸
static func sockets(item: Dictionary) -> Array:
	if item.has("sockets"):
		return item.sockets
	var empty := []
	empty.resize(socket_count(item))
	empty.fill({})
	return empty


## 강화로 오른 스탯. 스탯 -> 값
static func enhanced(item: Dictionary) -> Dictionary:
	var gains := {}
	for socket: Dictionary in sockets(item):
		if not socket.is_empty():
			gains[socket.stat] = gains.get(socket.stat, 0) + socket.value
	return gains


## "체력 +5, 민첩 +3". 강화하지 않았으면 빈 글
static func enhanced_text(item: Dictionary) -> String:
	var gains := enhanced(item)
	return ", ".join(PlayerStats.ORDER.filter(func(stat): return gains.has(stat)).map(func(stat): return "%s +%d" % [PlayerStats.NAMES[stat], gains[stat]]))


# --- 등급 보너스: 고급은 주 스탯 +n, 신화와 전설은 주 스탯 +n%, 특이는 웨이브를 따라 커지는 모든 스탯 +n% ---

static func main_stats(item: Dictionary) -> Array:
	var raises: Dictionary = item.get("raises", {})
	var mine := PlayerStats.ORDER.filter(func(stat): return raises.get(stat, 0) > 0)
	return mine if mine else MAIN_STATS.get(item.get("id", ""), [MAIN_BY_SLOT[item.slot]])


## 고급 아이템이 더 올리는 스탯. 스탯 -> 값
static func lift_flat(item: Dictionary) -> Dictionary:
	var gains := {}
	if item.grade == 2:
		var mine := main_stats(item)
		for stat: String in mine:
			gains[stat] = ceili(Balance.LIFT_FINE / float(mine.size()))
	return gains


## 신화부터 오르는 스탯의 비율. 스탯 -> 비율
static func lift_ratio(item: Dictionary, wave: int) -> Dictionary:
	var gains := {}
	if item.grade == 5:
		for stat in PlayerStats.ORDER:
			gains[stat] = unique_ratio(wave)
	elif Balance.LIFT_RATIO.has(item.grade):
		for stat: String in main_stats(item):
			gains[stat] = Balance.LIFT_RATIO[item.grade]
	return gains


static func unique_ratio(wave: int) -> float:
	var steps := maxi(wave - Balance.LIFT_UNIQUE_WAVE, 0) / Balance.LIFT_UNIQUE_EVERY
	return minf(Balance.LIFT_UNIQUE + steps * Balance.LIFT_UNIQUE_STEP, Balance.LIFT_UNIQUE_MAX)


## 등급 보너스의 설명. 없는 등급이면 빈 글
static func lift_text(item: Dictionary) -> String:
	if item.grade == 5:
		return "등급 보너스: 모든 스탯 +%d%%\n%d웨이브 뒤로 %d웨이브마다 +%d%%p(최대 +%d%%)" % [roundi(Balance.LIFT_UNIQUE * 100.0), Balance.LIFT_UNIQUE_WAVE, Balance.LIFT_UNIQUE_EVERY, roundi(Balance.LIFT_UNIQUE_STEP * 100.0), roundi(Balance.LIFT_UNIQUE_MAX * 100.0)]
	var flat := lift_flat(item)
	var gains := flat if flat else lift_ratio(item, 0)
	if gains.is_empty():
		return ""
	var names := ", ".join(gains.keys().map(func(stat): return PlayerStats.NAMES[stat]))
	return "등급 보너스: %s +%s" % [names, str(gains.values()[0]) if flat else "%d%%" % roundi(gains.values()[0] * 100.0)]


## 아이템의 효과와 등급 보너스
static func full_text(item: Dictionary) -> String:
	var lift := lift_text(item)
	return item.get("text", "") + ("\n" + lift if lift else "")


## 효과 설명과 강화
static func describe(item: Dictionary) -> String:
	var gains := enhanced_text(item)
	var text: String = full_text(item) + ("\n강화 %d번: " % enhance_count(item) + gains if gains else "")
	var fused := fused_lines(item)
	return text + ("\n합성 %d번: " % fuse_count(item) + ", ".join(fused) if fused else "")


# --- 합성. fused는 붙은 카드 id -> 횟수, faces는 운명 굴리기로 스탯마다 나온 눈의 합, offered는 등급 -> 그 등급을 바쳐 합성한 횟수 ---

## 이 등급의 아이템을 다음에 몇 개 바쳐야 하는지. 바칠 때마다 두 배가 된다.
static func fuse_cost(item: Dictionary, grade: int) -> int:
	return 1 << int(item.get("offered", {}).get(grade, 0))


static func fuse_count(item: Dictionary) -> int:
	return item.get("fused", {}).values().reduce(func(sum, count): return sum + count, 0)


## 강화나 합성을 한 아이템인지. 바치거나 추출하면 함께 사라진다.
static func is_worked(item: Dictionary) -> bool:
	return item.has("sockets") or item.has("fused")


## 추출하거나 바치거나 던지지 못하게 잠근 아이템인지
static func is_locked(item: Dictionary) -> bool:
	return item.get("locked", false)


## 합성으로 붙은 효과를 한 줄씩
static func fused_lines(item: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	var fused: Dictionary = item.get("fused", {})
	for card in Cards.LIST: # 붙은 순서와 상관없이 늘 같은 차례로 적는다.
		if fused.has(card.id) and not card.has("roll"):
			lines.append(Cards.fuse_text(card.id, fused[card.id]))
	var faces: Dictionary = item.get("faces", {})
	for stat in PlayerStats.ORDER:
		if faces.has(stat):
			lines.append("%s +%.1f" % [PlayerStats.NAMES[stat], faces[stat] * Balance.FUSE_RATIO])
	return lines


static func enhance_range(grade: int) -> Array[int]:
	var sides: int = ENHANCE_DICE[grade][0]
	return [Trials.other_low(sides) + ENHANCE_DICE[grade][1], sides + ENHANCE_DICE[grade][1]]


static func roll_enhance(grade: int) -> int:
	var bounds := enhance_range(grade)
	return randi_range(bounds[0], bounds[1])


## 추출 주사위를 굴려 얻을 운명점을 정한다.
static func roll_points(item: Dictionary) -> int:
	var low: int = point_range(item)[0]
	var high: int = point_range(item)[1]
	var pick := randf() * (high - low + 1)
	for value in range(low, high):
		pick -= 1.0 + POINT_TILT * (low + high - 2 * value) / float(high - low)
		if pick < 0.0:
			return value
	return high
