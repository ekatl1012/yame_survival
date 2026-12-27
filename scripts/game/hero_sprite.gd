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
## 캐릭터보다 큰 그림은 둘레의 여백이 고르게 늘어나 있어 자리를 따로 맞추지 않는다.
const WORN := {
	"mab_daggers": preload("res://assets/sprites/worn_mab_daggers.png"),
	"mab_cloak": preload("res://assets/sprites/worn_mab_cloak.png"),
	"mab_glasses": preload("res://assets/sprites/worn_mab_glasses.png"),
	"mab_boots": preload("res://assets/sprites/worn_mab_boots.png"),
	"mab_strap": preload("res://assets/sprites/worn_mab_strap.png"),
	"mab_gloves": preload("res://assets/sprites/worn_mab_gloves.png"),
	"sila_bloodflow": preload("res://assets/sprites/worn_sila_bloodflow.png"),
	"sila_hakama": preload("res://assets/sprites/worn_sila_hakama.png"),
	"sila_horn": preload("res://assets/sprites/worn_sila_horn.png"),
	"sila_hydrangea": preload("res://assets/sprites/worn_sila_hydrangea.png"),
	"sila_scarf": preload("res://assets/sprites/worn_sila_scarf.png"),
	"sila_shoes": preload("res://assets/sprites/worn_sila_shoes.png"),
	"remi_sword": preload("res://assets/sprites/worn_remi_sword.png"),
	"remi_shoes": preload("res://assets/sprites/worn_remi_shoes.png"),
	"remi_cape": preload("res://assets/sprites/worn_remi_cape.png"),
	"remi_pin": preload("res://assets/sprites/worn_remi_pin.png"),
	"remi_lolly": preload("res://assets/sprites/worn_remi_lolly.png"),
	"siren_necklace": preload("res://assets/sprites/worn_siren_necklace.png"),
	"aqua_sword": preload("res://assets/sprites/worn_aqua_sword.png"),
	"despair_rapier": preload("res://assets/sprites/worn_despair_rapier.png"),
	"flower_hairpin": preload("res://assets/sprites/worn_flower_hairpin.png"),
	"judge_sword": preload("res://assets/sprites/worn_judge_sword.png"),
	"slayer_sword": preload("res://assets/sprites/worn_slayer_sword.png"),
	"archangel_feather": preload("res://assets/sprites/worn_archangel_feather.png"),
	"red_lined_jacket": preload("res://assets/sprites/worn_red_lined_jacket.png"),
	"cross_chain": preload("res://assets/sprites/worn_cross_chain.png"),
	"red_tassel_pin": preload("res://assets/sprites/worn_red_tassel_pin.png"),
	"white_tee": preload("res://assets/sprites/worn_white_tee.png"),
	"white_sneakers": preload("res://assets/sprites/worn_white_sneakers.png"),
	"star_shard": preload("res://assets/sprites/worn_star_shard.png"),
	"blue_star_ring": preload("res://assets/sprites/worn_blue_star_ring.png"),
	"star_breaker": preload("res://assets/sprites/worn_star_breaker.png"),
	"shard_sword": preload("res://assets/sprites/worn_shard_sword.png"),
	"shard_spear": preload("res://assets/sprites/worn_shard_spear.png"),
	"shard_hammer": preload("res://assets/sprites/worn_shard_hammer.png"),
	"shoes_n": preload("res://assets/sprites/worn_shoes_n.png"),
	"cape_b": preload("res://assets/sprites/worn_cape_b.png"),
	"hammer_r": preload("res://assets/sprites/worn_hammer_r.png"),
	"crown_q": preload("res://assets/sprites/worn_crown_q.png"),
	"crown_k": preload("res://assets/sprites/worn_crown_k.png"),
	"hairpin": preload("res://assets/sprites/worn_hairpin.png"),
	"pocket_watch": preload("res://assets/sprites/worn_pocket_watch.png"),
	"bond_sword": preload("res://assets/sprites/worn_bond_sword.png"),
	"patience_sword": preload("res://assets/sprites/worn_patience_sword.png"),
	"grudge_tattoo": preload("res://assets/sprites/worn_grudge_tattoo.png"),
	"hell_ticket": preload("res://assets/sprites/worn_hell_ticket.png"),
	"deer_antler": preload("res://assets/sprites/worn_deer_antler.png"),
	"steel_pipe": preload("res://assets/sprites/worn_steel_pipe.png"),
	"arts_amp": preload("res://assets/sprites/worn_arts_amp.png"),
	"lighthouse": preload("res://assets/sprites/worn_lighthouse.png"),
	"smoke_bomb": preload("res://assets/sprites/worn_smoke_bomb.png"),
	"resonance": preload("res://assets/sprites/worn_resonance.png"),
	"lich_thesis": preload("res://assets/sprites/worn_lich_thesis.png"),
	"white_staff": preload("res://assets/sprites/worn_white_staff.png"),
	"dainsleif": preload("res://assets/sprites/worn_dainsleif_0.png"),
	"flower_brooch": preload("res://assets/sprites/worn_flower_brooch.png"),
	"last_match": preload("res://assets/sprites/worn_last_match.png"),
	"jade_rings": preload("res://assets/sprites/worn_jade_rings.png"),
	"debut_shoes": preload("res://assets/sprites/worn_debut_shoes.png"),
	"jade_pin": preload("res://assets/sprites/worn_jade_pin.png"),
	"jade_tassel": preload("res://assets/sprites/worn_jade_tassel.png"),
	"jade_shawl": preload("res://assets/sprites/worn_jade_shawl.png"),
	"heaven_blade": preload("res://assets/sprites/worn_heaven_blade.png"),
	"matchbox": preload("res://assets/sprites/worn_matchbox.png"),
	"primer_book": preload("res://assets/sprites/worn_primer_book.png"),
	"clover": preload("res://assets/sprites/worn_clover.png"),
	"bookmark_red": preload("res://assets/sprites/worn_bookmark_red.png"),
	"silent_needle": preload("res://assets/sprites/worn_silent_needle.png"),
	"shock_vest": preload("res://assets/sprites/worn_shock_vest.png"),
	"endless_book": preload("res://assets/sprites/worn_endless_book.png"),
	"subspace_coat": preload("res://assets/sprites/worn_subspace_coat.png"),
	"holy_book": preload("res://assets/sprites/worn_holy_book.png"),
	"blindfold": preload("res://assets/sprites/worn_blindfold.png"),
	"whiskey": preload("res://assets/sprites/worn_whiskey.png"),
	"cigar": preload("res://assets/sprites/worn_cigar.png"),
	"red_hat": preload("res://assets/sprites/worn_red_hat.png"),
	"palermo": preload("res://assets/sprites/worn_palermo.png"),
	"dim_foresight": preload("res://assets/sprites/worn_dim_foresight.png"),
	"oracle_flower": preload("res://assets/sprites/worn_oracle_flower.png"),
	"iron_comic": preload("res://assets/sprites/worn_iron_comic.png"),
	"maestro_ring": preload("res://assets/sprites/worn_maestro_ring.png"),
	"wisdom_sword": preload("res://assets/sprites/worn_wisdom_sword.png"),
	"torn_primer": preload("res://assets/sprites/worn_torn_primer.png"),
	"messy_pin": preload("res://assets/sprites/worn_messy_pin.png"),
	"magazine": preload("res://assets/sprites/worn_magazine.png"),
	"flesh": preload("res://assets/sprites/worn_flesh.png"),
	"scabbard": preload("res://assets/sprites/worn_scabbard.png"),
	"kitchen_knife": preload("res://assets/sprites/worn_kitchen_knife.png"),
	"keen_dagger": preload("res://assets/sprites/worn_keen_dagger.png"),
	"four_clover": preload("res://assets/sprites/worn_four_clover.png"),
	"snake_skin": preload("res://assets/sprites/worn_snake_skin.png"),
	"forge_sword": preload("res://assets/sprites/worn_forge_sword.png"),
	"silver_pin": preload("res://assets/sprites/worn_silver_pin.png"),
	"dangga_pin": preload("res://assets/sprites/worn_dangga_pin.png"),
	"rice_ball": preload("res://assets/sprites/worn_rice_ball.png"),
	"kendo_robe": preload("res://assets/sprites/worn_kendo_robe.png"),
	"plum_sword": preload("res://assets/sprites/worn_plum_sword.png"),
	"dog_tag": preload("res://assets/sprites/worn_dog_tag.png"),
	"combat_boots": preload("res://assets/sprites/worn_combat_boots.png"),
	"dragon_horn": preload("res://assets/sprites/worn_dragon_horn.png"),
	"steel_sword": preload("res://assets/sprites/worn_steel_sword.png"),
	"couple_ring": preload("res://assets/sprites/worn_couple_ring.png"),
	"icarus_wings": preload("res://assets/sprites/worn_icarus_wings.png"),
	"blood_pack": preload("res://assets/sprites/worn_blood_pack.png"),
	"broken_fang": preload("res://assets/sprites/worn_broken_fang.png"),
	"black_boots": preload("res://assets/sprites/worn_black_boots.png"),
	"ruby_necklace": preload("res://assets/sprites/worn_ruby_necklace.png"),
	"epaulette_coat": preload("res://assets/sprites/worn_epaulette_coat.png"),
	"ideal_lance": preload("res://assets/sprites/worn_ideal_lance.png"),
	"thorn_helm": preload("res://assets/sprites/worn_thorn_helm.png"),
	"iron_powder": preload("res://assets/sprites/worn_iron_powder.png"),
	"iron_bead": preload("res://assets/sprites/worn_iron_bead.png"),
	"iron_chain": preload("res://assets/sprites/worn_iron_chain.png"),
	"silver_wire": preload("res://assets/sprites/worn_silver_wire.png"),
	"silver_cravat": preload("res://assets/sprites/worn_silver_cravat.png"),
	"silver_mask": preload("res://assets/sprites/worn_silver_mask.png"),
	"silver_shoes": preload("res://assets/sprites/worn_silver_shoes.png"),
	"villain_dress": preload("res://assets/sprites/worn_villain_dress.png"),
	"iron_lily": preload("res://assets/sprites/worn_iron_lily.png"),
	"newsboy_cap": preload("res://assets/sprites/worn_newsboy_cap.png"),
	"black_loafers": preload("res://assets/sprites/worn_black_loafers.png"),
	"dark_ribbon": preload("res://assets/sprites/worn_dark_ribbon.png"),
	"scalpel": preload("res://assets/sprites/worn_scalpel.png"),
	"surgeon_coat": preload("res://assets/sprites/worn_surgeon_coat.png"),
	"jet_blades": preload("res://assets/sprites/worn_jet_blades.png"),
	"piercing_eye": preload("res://assets/sprites/worn_piercing_eye.png"),
	"severed_quirk": preload("res://assets/sprites/worn_severed_quirk.png"),
	"death_whistle": preload("res://assets/sprites/worn_death_whistle.png"),
	"dread_coat": preload("res://assets/sprites/worn_dread_coat.png"),
	"freeshot_coat": preload("res://assets/sprites/worn_freeshot_coat.png"),
	"bandage_roll": preload("res://assets/sprites/worn_bandage_roll.png"),
	"praise_sticker": preload("res://assets/sprites/worn_praise_sticker.png"),
	"wool_clothes": preload("res://assets/sprites/worn_wool_clothes.png"),
	"medicine_bag": preload("res://assets/sprites/worn_medicine_bag.png"),
	"bell_choker": preload("res://assets/sprites/worn_bell_choker.png"),
	"fur_boots": preload("res://assets/sprites/worn_fur_boots.png"),
	"doctor_cap": preload("res://assets/sprites/worn_doctor_cap.png"),
	"kept_names": preload("res://assets/sprites/worn_kept_names.png"),
	"shining_shard": preload("res://assets/sprites/worn_shining_shard.png"),
	"cracker_box": preload("res://assets/sprites/worn_cracker_box.png"),
	"star_badge": preload("res://assets/sprites/worn_star_badge.png"),
	"holy_bullet": preload("res://assets/sprites/worn_holy_bullet.png"),
	"dream_pendant": preload("res://assets/sprites/worn_dream_pendant.png"),
	"platinum_guns": preload("res://assets/sprites/worn_platinum_guns.png"),
	"jelly_umbrella": preload("res://assets/sprites/worn_jelly_umbrella.png"),
	"blue_seed": preload("res://assets/sprites/worn_blue_seed.png"),
	"holy_pass": preload("res://assets/sprites/worn_holy_pass.png"),
	"sleep_mask": preload("res://assets/sprites/worn_sleep_mask.png"),
	"seal_lock": preload("res://assets/sprites/worn_seal_lock.png"),
	"puppet_doll": preload("res://assets/sprites/worn_puppet_doll.png"),
	"somania_proof": preload("res://assets/sprites/worn_somania_proof.png"),
	"hairal_proof": preload("res://assets/sprites/worn_hairal_proof.png"),
	"dragon_scale": preload("res://assets/sprites/worn_dragon_scale.png"),
	"white_hair": preload("res://assets/sprites/worn_white_hair.png"),
	"cuff_gloves": preload("res://assets/sprites/worn_cuff_gloves.png"),
	"leaf_earring": preload("res://assets/sprites/worn_leaf_earring.png"),
	"somania_rosary": preload("res://assets/sprites/worn_somania_rosary.png"),
	"somania_robe": preload("res://assets/sprites/worn_somania_robe.png"),
	"gungnir": preload("res://assets/sprites/worn_gungnir.png"),
	"do_sword": preload("res://assets/sprites/worn_do_sword.png"),
	"burn_cream": preload("res://assets/sprites/worn_burn_cream.png"),
	"buckle_boots": preload("res://assets/sprites/worn_buckle_boots.png"),
	"false_mask": preload("res://assets/sprites/worn_false_mask.png"),
	"leather_gloves": preload("res://assets/sprites/worn_leather_gloves.png"),
	"black_hoodie": preload("res://assets/sprites/worn_black_hoodie.png"),
	"water_demon": preload("res://assets/sprites/worn_water_demon.png"),
	"golden_circlet": preload("res://assets/sprites/worn_golden_circlet.png"),
	"billions": preload("res://assets/sprites/worn_billions.png"),
	"elf_boots": preload("res://assets/sprites/worn_elf_boots.png"),
	"wind_band": preload("res://assets/sprites/worn_wind_band.png"),
	"moon_cloak": preload("res://assets/sprites/worn_moon_cloak.png"),
	"elf_bow": preload("res://assets/sprites/worn_elf_bow.png"),
	"spirit_tear": preload("res://assets/sprites/worn_spirit_tear.png"),
	"high_circlet": preload("res://assets/sprites/worn_high_circlet.png"),
	"tree_seed": preload("res://assets/sprites/worn_tree_seed.png"),
	"mat_shades": preload("res://assets/sprites/worn_mat_shades.png"),
	"mat_chain": preload("res://assets/sprites/worn_mat_chain.png"),
	"mat_cape": preload("res://assets/sprites/worn_mat_cape.png"),
	"mat_ledger": preload("res://assets/sprites/worn_mat_ledger.png"),
	"mat_laevatein": preload("res://assets/sprites/worn_mat_laevatein.png"),
}
## 마검ㅡ다인슬레이브: 봉인이 풀릴 때마다 겉이 벗겨진다.
const PEELED: Array[Texture2D] = [
	preload("res://assets/sprites/worn_dainsleif_0.png"),
	preload("res://assets/sprites/worn_dainsleif_1.png"),
	preload("res://assets/sprites/worn_dainsleif_2.png"),
	preload("res://assets/sprites/worn_dainsleif_3.png"),
]
const BARE := "bare" ## 웃옷을 벗은 몸
const HAT_ROOM := Rect2i(14, 0, 8, 4) ## 앞모습의 이 자리를 덮는 머리 장비는 모자로 보고, 위로 솟은 머리를 숨긴다.
const TATTOO := "grudge_tattoo"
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
const BARE_SIENAID := {"sheet": preload("res://assets/sprites/boss_sienaid_bare.png"), "moves": "res://assets/sprites/move_sienaid_bare.png"} ## 도를 내보내 빈손인 시에나이드
const SMALL_JINYEONG := {"sheet": preload("res://assets/sprites/boss_jinyeong_s.png"), "moves": "res://assets/sprites/move_jinyeong_s.png"} ## 소인화한 이진영
const SLAY_YEHYEON := {"sheet": preload("res://assets/sprites/boss_yehyeon_s.png"), "moves": "res://assets/sprites/move_yehyeon_s.png"} ## 도살의 시간이나 강림 동안의 이예현
const MATTHIAS_SWORDS: Array[Dictionary] = [ ## 마티아스의 레바테인: 봉인, 1단계, 2단계, 다 풀린 모습, 던져서 등에 없는 모습
	{"sheet": preload("res://assets/sprites/boss_matthias.png"), "moves": "res://assets/sprites/move_matthias.png"},
	{"sheet": preload("res://assets/sprites/boss_matthias_s1.png"), "moves": "res://assets/sprites/move_matthias_s1.png"},
	{"sheet": preload("res://assets/sprites/boss_matthias_s2.png"), "moves": "res://assets/sprites/move_matthias_s2.png"},
	{"sheet": preload("res://assets/sprites/boss_matthias_s3.png"), "moves": "res://assets/sprites/move_matthias_s3.png"},
	{"sheet": preload("res://assets/sprites/boss_matthias_s4.png"), "moves": "res://assets/sprites/move_matthias_s4.png"},
]
const OTHER_FORMS := {"ruen": BARE_RUEN, "luna": FREE_LUNA, "sila": FREE_SILA, "sienaid": BARE_SIENAID, "jinyeong": SMALL_JINYEONG, "yehyeon": SLAY_YEHYEON} ## 싸우다 바뀌는 모습
signal posed(skill: String) ## 자세를 바꿨다. 다인전에서 다른 사람에게 알린다. 그냥 공격이면 "", 멈췄으면 "-"

const SMALL_SIZE := 0.4 ## 소인화한 다른 모습의 크기
const SKIN_CRACKS := preload("res://assets/sprites/skin_cracks.png")
const SKIN_FOOT := 3.0 ## 스킨 그림의 바닥에서 발까지의 도트 수
const CELL_HEIGHT := 42.0
const WIDEST := 360.0 ## 화면(UI)에서 스킨 한 칸이 이보다 넓어지지 않는다.
const DRAW_TIME := 0.08 ## 스킬의 동작이 곧바로 떨어지기 전에 무기를 당기는 시간(초)
const STRIKE_TIME := 0.22 ## 스킨이 공격한 자세로 서 있는 시간(초)

static var _hats := {} ## 머리 장비의 그림 -> 모자인지

var costume := "" ## 입은 스킨. 기본 모습이면 빈 문자열

var _sprites := {}
var _sheets := {} ## 겹 -> 체격에 맞추기 전의 그림
var _style := {"hair_style": Styles.BASIC, "eye_style": Styles.BASIC, "outfit": Styles.BASIC, "body": Styles.BASIC}
var _dye := "" ## 고른 옷 색. 고르지 않았으면 빈 문자열
var _layers := Node2D.new()
var _skin := Sprite2D.new()
var _strike_left := 0.0
var _motion: BossMotion ## 스킨이 자기 스킬을 쓸 때의 동작. 처음 쓸 때 만든다.
var _kept: Array[Texture2D] = [] ## 모습이 바뀔 때 멈칫하지 않게 들고 있는 두 모습의 동작 그림
var _moves_left: Array[Dictionary] = [] ## 이어서 휘두를 동작들. {move, wait}
var _sways := false ## 서 있거나 걸을 때도 움직이는 스킨인지. 먹이 바람에 날린다.
var _is_upright := false ## 위나 아래를 보고 있는지
var _turn := 0 ## 번갈아 쓰는 동작의 차례
var _time := 0.0
var _eye := Sprite2D.new()
var _embers := Embers.new()
var _tassel := HangingTassel.new()
var _drift := 0.0
var _is_revealed := false ## 스킨이 가리고 있던 얼굴을 드러냈는지
var _is_slaying := false ## 도살의 시간이나 강림 동안인지
var _sword := 0 ## 마티아스가 멘 레바테인의 모습. MATTHIAS_SWORDS의 차례
var _is_small := false ## 소인화로 작아져 있는지
var _is_bare := false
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
	_wear(look.get("costume", ""))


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
	costume = id if Skins.LIST.has(id) else ""
	_moves_left.clear()
	_kept.clear()
	if _motion:
		_motion.queue_free()
		_motion = null
	_layers.visible = costume.is_empty()
	_skin.visible = not _layers.visible
	_fit()
	if costume.is_empty():
		return
	_skin.texture = Skins.LIST[costume].sheet
	_skin.hframes = Skins.LIST[costume].frames
	_skin.offset = Vector2(0, SKIN_FOOT - _skin.texture.get_height() / 2.0)
	_skin.material = _skin_material(_skin, SKIN_FOOT)
	_sways = SkinMoves.PACES.get(costume, {}).get("sways", false)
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
	made.set_shader_parameter("threads", costume == "sila")
	made.set_shader_parameter("inky", costume == "ruen_marionette")
	return made


## 화면(UI)에서 zoom배로 그린다. 스킨은 키가 크고 무기가 길어서 같은 자리에 들어가도록 덜 키운다.
func set_zoom(zoom: float) -> void:
	if costume.is_empty():
		scale = Vector2.ONE * zoom
		return
	var wide := _skin.texture.get_width() / float(_skin.hframes)
	scale = Vector2.ONE * maxf(floorf(minf(zoom * CELL_HEIGHT / Skins.height(costume), WIDEST / wide)), 1.0)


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
	if _strike_left < STRIKE_TIME * 0.5:
		posed.emit("")
	_strike_left = STRIKE_TIME


## 입은 스킨의 인물이 쓰던 스킬이면 그 동작을 한다. 했으면 true. SPACE는 공격의 이름을 준다.
## is_quick이거나 앞의 동작이 아직 이어지고 있으면, 박자가 느린 스킨도 곧바로 휘두른다.
func act(skill: String, is_quick := false) -> bool:
	var data := SkinMoves.find(costume, skill)
	if data.is_empty():
		return false
	posed.emit(skill)
	ready_motion()
	_moves_left.clear()
	_motion.flip_h = _skin.flip_h
	if data.has("hold"):
		_motion.hold(data.moves[0])
		return true
	var first := 0
	if not data.has("gap"):
		first = _turn % data.moves.size()
		_turn += 1
	var pace: float = DRAW_TIME if is_quick or _motion.is_acting() else SkinMoves.PACES.get(costume, {}).get("wind", DRAW_TIME)
	var wind: float = data.get("wind", pace)
	_motion.wind(data.moves[first], wind)
	_moves_left.append({"move": data.moves[first], "wait": wind, "plain": data.has("plain") or data.has("level") and _is_upright})
	if data.has("gap"):
		for i in range(1, data.moves.size()):
			_moves_left.append({"move": data.moves[i], "wait": data.gap})
	_show_motion()
	return true


## 동작 그림을 미리 불러 둔다. 싸우는 중에 처음 부르면 잠깐 멈칫할 수 있다.
func ready_motion() -> void:
	if _motion or not SkinMoves.LIST.has(Skins.base(costume)):
		return
	_motion = BossMotion.new(SkinMoves.sheet(costume), SkinMoves.rows(costume))
	var pace: Dictionary = SkinMoves.PACES.get(costume, {})
	_motion.hold_time = pace.get("hold", BossMotion.HOLD)
	_motion.rest_step = pace.get("rest", BossMotion.REST_STEP)
	if OTHER_FORMS.has(costume):
		_kept = [_motion.texture, load(OTHER_FORMS[costume].moves)]
	elif costume == Matthias.ID:
		_kept.assign(MATTHIAS_SWORDS.map(func(form): return load(form.moves)))
	_motion.material = _skin_material(_motion, BossMotion.FOOT)
	_motion.visible = false
	add_child(_motion)
	set_revealed(_is_revealed)
	_fit()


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
	elif costume == Sila.ID:
		_skin.texture = FREE_SILA.sheet if on else Skins.LIST.sila.sheet
		if _motion:
			_motion.texture = load(FREE_SILA.moves) if on else SkinMoves.sheet(Sila.ID)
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


func sword() -> int:
	return _sword


func _fit() -> void:
	var is_drawn := costume == Jinyeong.ID
	var size := Vector2.ONE * (SMALL_SIZE if _is_small and not is_drawn else 1.0)
	for part: Node2D in [_layers, _skin, _motion, _eye, _embers]:
		if part:
			part.scale = size
	if is_drawn:
		_skin.texture = SMALL_JINYEONG.sheet if _is_small else Skins.LIST.jinyeong.sheet
		if _motion:
			_motion.texture = load(SMALL_JINYEONG.moves) if _is_small else SkinMoves.sheet(Jinyeong.ID)
	elif costume == Matthias.ID:
		_skin.texture = MATTHIAS_SWORDS[_sword].sheet
		if _motion:
			_motion.texture = load(MATTHIAS_SWORDS[_sword].moves)
	elif costume == Yehyeon.ID:
		_skin.texture = SLAY_YEHYEON.sheet if _is_slaying else Skins.LIST.yehyeon.sheet
		if _motion:
			_motion.texture = load(SLAY_YEHYEON.moves) if _is_slaying else SkinMoves.sheet(Yehyeon.ID)


## 도살의 시간과 강림: 이예현의 눈빛과 칼날이 진홍색이 된다.
func set_slaying(on: bool) -> void:
	if on != _is_slaying:
		_is_slaying = on
		_fit()


func stop_motion() -> void:
	posed.emit("-")
	if _motion:
		_moves_left.clear()
		_motion.stop()
		_show_motion()


func _step_motion(delta: float, moving: bool) -> void:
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
			_motion.strike(next.move, next.get("plain", false))
			if not _moves_left.is_empty():
				_moves_left[0].wait += late
	_motion.step(delta, moving)
	_show_motion()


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
			_put(slot, WORN[id])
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
	_sprites.ringing.visible = on and _sprites.weapon.visible and _sheets.weapon == WORN.resonance


## 풀린 봉인의 단계만큼 마검ㅡ다인슬레이브의 겉을 벗긴다.
func set_peel(stage: int) -> void:
	if _sheets.weapon in PEELED:
		_put("weapon", PEELED[stage])


## 어떤 최강의 안대를 벗으면 머리의 장비가 보이지 않는다.
func set_unveiled(on: bool) -> void:
	_is_unveiled = on
	_sprites.head.visible = not on and _sheets.head == WORN.get("blindfold")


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
	_sprites.cracks.visible = on
	for s: Sprite2D in [_skin, _motion]:
		if s and s.material and not costume.is_empty():
			s.material.set_shader_parameter("cracked", on)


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
	for s: Sprite2D in _sprites.values():
		s.frame_coords = Vector2i(int(_time) % 4, row)
		s.flip_h = row == ROW_SIDE and facing.x < 0
	if _tassel.visible:
		_tassel.follow(_sprites.weapon, _sheets.weapon == HangingTassel.BOND)
	_strike_left = maxf(_strike_left - delta, 0.0)
	if not costume.is_empty():
		_animate_skin(facing, moving)
		_step_motion(delta, moving)


func _eye_height() -> float:
	return EYE_HEIGHT + BodyShape.grow(_style.body)


## 천천히 오르내리며 떠다닌다.
func _float_eye(delta: float) -> void:
	_drift += delta
	_eye.frame = int(_drift * 2.5) % _eye.hframes
	_eye.position = Vector2(roundf(sin(_drift * 0.9) * 2.0), -_eye_height() + roundf(sin(_drift * 1.7) * 2.5))


## 사람은 오른쪽, 체스 기물은 왼쪽을 보는 그림이다. 위나 아래를 볼 때는 보던 쪽을 그대로 본다.
func _animate_skin(facing: Vector2, moving: bool) -> void:
	var is_person := _skin.hframes == Skins.PEOPLE
	var is_step := moving and int(_time) % 2 == 1
	if absf(facing.x) > 0.01:
		_skin.flip_h = (facing.x < 0) == is_person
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
