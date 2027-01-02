class_name Hud
extends CanvasLayer

const NOTE_SHOWN := 1.2 ## 쪽지가 또렷하게 보이는 시간(초)
const LOCK := preload("res://assets/ui/lock.png")
const PAUSE := preload("res://assets/ui/pause.png")
const BAG := preload("res://assets/ui/bag.png")
const SKULL := preload("res://assets/sprites/skull.png")
const FATE := preload("res://assets/ui/fate_die.png")

const PAWN := preload("res://assets/ui/pawn.png")
const SIN := preload("res://assets/ui/count_sin.png")
## 보스 체력 막대 아래에 붙는 그림. Boss.status_icon()의 이름
const BOSS_ICONS := {
	"anger": preload("res://assets/ui/count_anger.png"),
	"sin": SIN,
	"egg": preload("res://assets/ui/count_egg.png"),
	"movement": preload("res://assets/ui/count_movement.png"),
	"faith": preload("res://assets/ui/count_faith.png"),
	"restraint": preload("res://assets/ui/count_restraint.png"),
	"plate": preload("res://assets/ui/count_plate.png"),
	"seal": preload("res://assets/ui/count_seal.png"),
	"light": preload("res://assets/ui/count_light.png"),
	"eye": preload("res://assets/ui/worst_eye.png"),
	"page": preload("res://assets/ui/count_story.png"),
	"mirror": preload("res://assets/ui/count_mirror.png"),
	"hermes": preload("res://assets/ui/count_hermes.png"),
	"petal": preload("res://assets/ui/petal.png"),
	"breath": preload("res://assets/ui/count_breath.png"),
	"blood_shield": preload("res://assets/ui/count_blood_shield.png"),
	"iron_veil": preload("res://assets/ui/count_iron_veil.png"),
	"sie_faith": preload("res://assets/ui/count_sie_faith.png"),
	"sila_blood": preload("res://assets/ui/count_sila_blood.png"),
	"remi_thirst": preload("res://assets/ui/count_remi_thirst.png"),
	"mat_ledger": preload("res://assets/ui/count_mat_ledger.png"),
	"ric_loot": preload("res://assets/ui/count_ric_loot.png"),
	"cal_view": preload("res://assets/ui/count_cal_view.png"),
	"tj_charge": preload("res://assets/ui/count_tj_charge.png"),
	"el_key": preload("res://assets/ui/count_el_key.png"),
	"ana_hang": preload("res://assets/ui/count_ana_hang.png"),
	"chh_gwisal": preload("res://assets/ui/count_chh_gwisal.png"),
}
## 테크나 아이템으로 쌓이는 수치. 쓸 수 있게 된 것만 왼쪽 위에 보인다.
const COUNTERS := {
	"shard": ["얼룩진 파편", preload("res://assets/ui/shard.png")],
	"harden": ["굳음", preload("res://assets/ui/harden.png")],
	"star_break": ["파성", preload("res://assets/ui/count_star_break.png")],
	"yeh_time": ["심판의 시간, 도살의 시간, 강림", preload("res://assets/ui/count_yeh_time.png")],
	"mab_hermit": ["은둔 생활ㅡ회피 확률", preload("res://assets/ui/count_dodge.png")],
	"sila_blood": ["혈흔, 날염", preload("res://assets/ui/count_sila_blood.png")],
	"sila_stained": ["사염", preload("res://assets/ui/count_sila_stained.png")],
	"sila_charge": ["기", preload("res://assets/ui/count_sila_charge.png")],
	"tj_charge": ["팀제ㅡ기", preload("res://assets/ui/count_tj_charge.png")],
	"tj_shard": ["불반의 파편", preload("res://assets/ui/count_tj_shard.png")],
	"jg_order": ["지휘를 받은 시간", preload("res://assets/ui/count_jg_order.png")],
	"jg_gauge": ["기량 분석", preload("res://assets/ui/count_jg_gauge.png")],
	"jr_prey": ["주살", preload("res://assets/ui/count_jr_prey.png")],
	"yo_traced": ["보스 시오미 요루의 잔상", preload("res://assets/ui/count_yo_traced.png")],
	"jg_breath": ["호흡", preload("res://assets/ui/count_jg_breath.png")],
	"jr_myo": ["각력 [묘]", preload("res://assets/ui/count_jr_myo.png")],
	"jr_map": ["천구성도", preload("res://assets/ui/count_jr_map.png")],
	"jr_hound": ["천구성ㅡ남은 횟수", preload("res://assets/ui/count_jr_hound.png")],
	"sw_chaos": ["한신우ㅡ혼돈", preload("res://assets/ui/count_sw_chaos.png")],
	"sw_one": ["일검의 버프", preload("res://assets/ui/count_sw_one.png")],
	"sw_two": ["이검의 버프", preload("res://assets/ui/count_sw_two.png")],
	"sw_three": ["삼검의 버프", preload("res://assets/ui/count_sw_three.png")],
	"sis_score": ["악성되어 가는 악보", preload("res://assets/ui/count_sis_score.png")],
	"sis_tea": ["사시단청호", preload("res://assets/ui/count_sis_tea.png")],
	"sis_prelude": ["빨라지는 선율", preload("res://assets/ui/count_sis_melody.png")],
	"sis_light": ["소중한 순간", preload("res://assets/ui/count_sis_moment.png")],
	"el_days": ["이대로의 나날들", preload("res://assets/ui/count_el_days.png")],
	"el_key": ["미래로 나아갈 열쇠ㅡ모아 둔 피해", preload("res://assets/ui/count_el_key.png")],
	"el_bag": ["축제 용품 가방", preload("res://assets/ui/count_el_bag.png")],
	"ana_hang": ["숙취", preload("res://assets/ui/count_ana_hang.png")],
	"ana_hero": ["용사의 숨결", preload("res://assets/ui/count_ana_breath.png")],
	"sila_burst": ["저항", preload("res://assets/ui/count_resist.png")],
	"ric_learn": ["지식", preload("res://assets/ui/count_ric_learn.png")],
	"ric_pendant": ["열쇠파 펜던트로 잃은 숙련", preload("res://assets/ui/count_ric_lost.png")],
	"cal_view": ["조망", preload("res://assets/ui/count_cal_view.png")],
	"cal_tibia": ["생체 재료", preload("res://assets/ui/count_cal_flesh.png")],
	"chh_wound": ["상처받은 검귀", preload("res://assets/ui/count_chh_wound.png")],
	"chh_gwisal": ["이천혜ㅡ귀살", preload("res://assets/ui/count_chh_gwisal.png")],
	"remi_thirst": ["갈증", preload("res://assets/ui/count_remi_thirst.png")],
	"remi_best": ["최강", preload("res://assets/ui/count_remi_best.png")],
	"mat_seal": ["마검의 봉인", preload("res://assets/ui/count_mat_seal.png")],
	"jin_form": ["소인화, 전인화", preload("res://assets/ui/count_jin_form.png")],
	"restraint": ["억누름", preload("res://assets/ui/count_restraint.png")],
	"gale": ["가속", preload("res://assets/ui/count_gale.png")],
	"anger": ["분함", preload("res://assets/ui/count_anger.png")],
	"train": ["티켓", preload("res://assets/ui/count_ticket.png")],
	"blue_star": ["푸른 별", preload("res://assets/ui/count_blue_star.png")],
	"corpses": ["부패해가는 시체", preload("res://assets/ui/count_corpses.png")],
	"white_night": ["신앙", preload("res://assets/ui/count_faith.png")],
	"apocalypse": ["깨져가는 알", preload("res://assets/ui/count_egg.png")],
	"orchestra": ["악장", preload("res://assets/ui/count_movement.png")],
	"bullet": ["흑염", preload("res://assets/ui/count_flame.png")],
	"revenge": ["앙갚음", preload("res://assets/ui/count_revenge.png")],
	"grudge": ["원한", preload("res://assets/ui/count_grudge.png")],
	"mat_grudge": ["원한 장부", preload("res://assets/ui/item_mat_ledger.png")],
	"seal": ["피의 봉인", preload("res://assets/ui/count_seal.png")],
	"plate": ["방패", preload("res://assets/ui/count_plate.png")],
	"souls": ["영혼", preload("res://assets/ui/count_soul.png")],
	"moon": ["월광", preload("res://assets/ui/count_moon.png")],
	"light": ["성광", preload("res://assets/ui/count_light.png")],
	"reaper": ["공운루ㅡ영혼", preload("res://assets/ui/count_reaper.png")],
	"cheonyi": ["천이성", preload("res://assets/ui/count_cheonyi.png")],
	"heaven_stack": ["천이성도", preload("res://assets/ui/item_heaven_blade.png")],
	"ambush": ["퀴네에", preload("res://assets/ui/item_kynee_eye.png")],
	"story": ["이야기", preload("res://assets/ui/count_story.png")],
	"hermes": ["대행 [헤르메스]", preload("res://assets/ui/count_hermes.png")],
	"foresight": ["예지안", preload("res://assets/ui/foresight.png")],
	"thrill": ["흥분도", preload("res://assets/ui/count_thrill.png")],
	"glimpse": ["순간포착", preload("res://assets/ui/count_glimpse.png")],
	"song": ["칼의 노래", preload("res://assets/ui/count_song.png")],
	"freeshot": ["마탄", preload("res://assets/ui/count_freeshot.png")],
	"dullard": ["검술 둔재", preload("res://assets/ui/count_dullard.png")],
	"forge": ["대장간", preload("res://assets/ui/count_forge.png")],
	"frontline": ["반짝이는 동경", preload("res://assets/ui/count_longing.png")],
	"serenade": ["길잡이별", preload("res://assets/ui/count_guide.png")],
	"love_story": ["저항", preload("res://assets/ui/count_resist.png")],
	"sanctity": ["신성", preload("res://assets/ui/count_sanct.png")],
	"luna_mirror": ["거울 파편", preload("res://assets/ui/count_mirror.png")],
	"luna_unseal": ["봉인 해제", preload("res://assets/ui/count_unseal.png")],
	"luna_faith": ["굳건한 신앙", preload("res://assets/ui/count_vow.png")],
	"holiness": ["신성력", preload("res://assets/ui/count_holiness.png")],
	"sie_faith": ["시에나이드ㅡ신앙", preload("res://assets/ui/count_sie_faith.png")],
	"karma": ["카르마 - 선", preload("res://assets/ui/count_good.png")],
	"srn_holy": ["신성 - 절망", preload("res://assets/ui/count_srn_holy.png")],
	"srn_return": ["회귀", preload("res://assets/ui/count_srn_return.png")],
	"srn_spear": ["청정투척창", preload("res://assets/ui/count_srn_spear.png")],
	"srn_secret": ["소녀의 첫 번째 비밀", preload("res://assets/ui/count_srn_secret.png")],
	"do_stack": ["축적", preload("res://assets/ui/count_stack.png")],
	"chase": ["구원의 시련ㅡ연쇄", preload("res://assets/ui/count_salvation.png")],
	"sie_bless": ["여신의 축복", preload("res://assets/ui/count_bless.png")],
	"do_call": ["도[刀]", preload("res://assets/ui/count_do.png")],
	"judge": ["여신의 축복: 단죄", preload("res://assets/ui/count_judge.png")],
	"guard": ["여신의 축복: 가호", preload("res://assets/ui/count_favor_guard.png")],
	"guide": ["여신의 축복: 인도", preload("res://assets/ui/count_guide_star.png")],
	"bond_power": ["같은 팀의 도움ㅡ피해 증가", preload("res://assets/ui/count_judge.png")],
	"bond_guard": ["같은 팀의 도움ㅡ피해 감소", preload("res://assets/ui/count_favor_guard.png")],
	"bloom_ego": ["망월, 삭월", preload("res://assets/ui/count_syzygy.png")],
}

const DASH := preload("res://assets/ui/yj_dash.png")
const MANA := preload("res://assets/ui/yj_mana.png") ## 용인::조감의 마나
const FEATHER := preload("res://assets/ui/item_icarus_wings.png") ## 이카로스의 날개. 장착했을 때만 스킬 칸 옆에 보인다.
const MAT_SEALS: Array[Texture2D] = [preload("res://assets/ui/count_mat_seal.png"), preload("res://assets/ui/count_mat_seal1.png"), preload("res://assets/ui/count_mat_seal2.png"), preload("res://assets/ui/count_mat_seal3.png")] ## 풀린 단계마다의 레바테인
const FORESIGHT_HOT := preload("res://assets/ui/foresight_hot.png") ## 예지안이 0일 때
const AMMO := {"silver": preload("res://assets/ui/ammo_silver.png"), "holy": preload("res://assets/ui/ammo_holy.png"), "empty": preload("res://assets/ui/ammo_empty.png")} ## 세레스의 탄창
const AMMO_STEP := 14.0
const DROP := {true: preload("res://assets/ui/water_drop.png"), false: preload("res://assets/ui/water_drop_empty.png")} ## 벡터가 모은 물
const DROP_STEP := 12.0
const FLAME := preload("res://assets/ui/heat_flame.png")
const HEAT_BAR := Vector2(104, 14) ## 다비의 열기 막대
const GAUGE_GAP := 14.0
const NERVE_ALERT := 70.0 ## 신경 손상이 이만큼 쌓이면 깜박인다.
const SKILL_KEYS: Array[String] = ["skill_q", "skill_e", "skill_r", "attack"]

const EMBER_AT := Vector2(964, 150) ## 불씨 카드의 자리

var _game: Game
var _is_match := false ## 점수판이 떠 있는지
var _root := Control.new()
var _level := UiKit.outlined(UiKit.label("", 36, UiKit.CREAM, UiKit.BOLD))
var _hp := Gauge.new(Vector2(300, 24), UiKit.HP, true)
var _nerve := Gauge.new(Vector2(300, 4), Color("4f86ff")) ## 신경 손상. 쌓였을 때만 보인다.
var _mp := Gauge.new(Vector2(240, 18), UiKit.MP)
var _xp := Gauge.new(Vector2(240, 9), UiKit.GOLD)
var _hp_text := UiKit.outlined(UiKit.label("", 20))
var _mp_text := UiKit.outlined(UiKit.label("", 20))
var _wave := UiKit.outlined(UiKit.title("", 34))
var _left := UiKit.outlined(UiKit.label("", 24, UiKit.CREAM, UiKit.BOLD))
var _clock := UiKit.outlined(UiKit.label("", 24, UiKit.CREAM, UiKit.BOLD))
var _fate := UiKit.outlined(UiKit.label("0", 24, UiKit.CREAM, UiKit.BOLD))
var _counters := {} ## COUNTERS의 이름 -> {row, number}
var _info: Control ## 남은 적과 시간. 보스전에는 보스 체력이 이 자리에 나온다.
const BOSS_WIDTH := 320.0
const DUO_WIDTH := 144.0 ## 보스가 둘일 때 한 명의 폭
const BOSS_GAP := 24.0
var _boss_row := Control.new()
var _boss_home: Node ## 평소에 _boss_row가 놓이는 곳
var _watch_layer := CanvasLayer.new() ## 쓰러져 HUD가 사라진 동안 보스의 체력이 놓이는 곳
var _boss_bars: Array[BossBar] = []
var _charges: Array[TextureRect] = [] ## 퀸에게 남은 기물
var _profile_button: Button
var _card_button: Button ## 다인전에서 싸우는 동안 쌓인 카드를 고르는 버튼
var _skills: Array[Control] = []
var _feather_slot := Control.new()
var _feather_shade: ColorRect
var _dash_slot: Control ## 용인::조감의 충왕. 별을 열었을 때만 보인다.
var _dash_shade: ColorRect
var _magazine := Control.new() ## 세레스의 스킬을 장착했을 때만 스킬 칸 위에 보인다.
var _gauges := Control.new() ## 물과 열기. 벡터나 다비의 스킬을 장착했을 때만 스킬 칸 위에 보인다.
const EXACT := 1e6 ## 체력과 마력은 이보다 작으면 줄이지 않고 그대로 적는다.

var _cells := {} ## 조작 키 -> {panel, icon, shade, state}
var _banner := UiKit.outlined(UiKit.title("", 84, UiKit.GOLD))
var _banner_sub := UiKit.outlined(UiKit.title("", 26))
var _notice := UiKit.outlined(UiKit.title("", 24, UiKit.GOLD))
var _paper := TextureRect.new() ## 보스 표필현의 쪽지
var _paper_text := UiKit.label("", 24, Color("2a2630"))
var _paper_tween: Tween
var _banner_tween: Tween
var _notice_tween: Tween


func setup(game: Game) -> void:
	_game = game
	process_mode = PROCESS_MODE_ALWAYS # 프로필 창에서 바꾼 값이 뒤의 HUD에도 바로 보이게 한다.
	UiKit.cover(_root)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	# 왼쪽 위: 레벨, 운명점, 체력, MP, 경험치
	# 운명점은 평소에 숫자만 보이고 마우스를 올리면 이름이 나온다.
	var fate := UiKit.row(8, [UiKit.icon(FATE, 2), _fate])
	fate.mouse_filter = Control.MOUSE_FILTER_STOP
	fate.tooltip_text = "운명점"
	var top := UiKit.row(24, [_level, fate])
	top.alignment = BoxContainer.ALIGNMENT_BEGIN
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(top, Rect2(32, 3, 300, 60))
	_place(_hp, Rect2(33, 66, 300, 24))
	_place(_nerve, Rect2(33, 92, 300, 4))
	_place(_mp, Rect2(33, 99, 240, 18))
	_place(_xp, Rect2(33, 126, 240, 9))
	_place(_hp_text, Rect2(346, 66, 200, 24))
	_place(_mp_text, Rect2(286, 96, 200, 24))

	var counters := HFlowContainer.new()
	counters.add_theme_constant_override("h_separation", 16)
	counters.add_theme_constant_override("v_separation", 6)
	counters.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for id: String in COUNTERS:
		var number := UiKit.outlined(UiKit.label("", 24, UiKit.CREAM, UiKit.BOLD))
		var icon := UiKit.icon(COUNTERS[id][1], 2)
		var row := UiKit.row(6, [icon, number])
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		row.tooltip_text = COUNTERS[id][0]
		counters.add_child(row)
		_counters[id] = {"row": row, "number": number, "icon": icon}
	_place(counters, Rect2(33, 144, 300, 160))

	# 가운데 위: 웨이브
	_place(_wave, Rect2(440, 16, 400, 42))
	var gap := Control.new()
	gap.custom_minimum_size.x = 16
	var skull := UiKit.icon(SKULL, 2)
	_info = UiKit.row(8, [skull, _left, gap, _clock])
	_info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(_info, Rect2(440, 56, 400, 38))

	# 보스전: 이름, 체력, 남은 기물
	_boss_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(_boss_row, Rect2(640 - BOSS_WIDTH / 2, 58, BOSS_WIDTH, 60))
	_watch_layer.layer = layer
	add_child(_watch_layer)
	for i in 2:
		var bar := BossBar.new(BOSS_ICONS)
		_boss_bars.append(bar)
		_boss_row.add_child(bar)
	for i in Queen.CHARGES:
		var pawn := UiKit.icon(PAWN, 2)
		pawn.position = Vector2(BOSS_WIDTH - (Queen.CHARGES - i) * 32, 0)
		_boss_row.add_child(pawn)
		_charges.append(pawn)

	# 오른쪽 위: 작은 아이콘 버튼. 이름과 단축키는 마우스를 올리면 나온다.
	_profile_button = _hud_button(BAG, "", _game.open_profile)
	_card_button = _hud_button(null, "", _game.offer_owed)
	_card_button.theme_type_variation = "SmallPrimaryButton"
	var buttons := UiKit.row(8, [
		_card_button,
		_profile_button,
		_hud_button(PAUSE, "일시정지  Esc", _game.open_pause),
	])
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(buttons, Rect2(952, 20, 300, 38))

	# 가운데 아래: 스킬 칸
	for i in 4:
		_slot(SKILL_KEYS[i], Vector2(503 + i * 72, 632))

	_build_feather_slot()
	_magazine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_magazine.draw.connect(_draw_magazine)
	_place(_magazine, Rect2(503, 604, 276, 22))
	_gauges.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gauges.draw.connect(_draw_gauges)
	_place(_gauges, Rect2(503, 604, 276, 22))

	_place(_banner, Rect2(0, 132, 1280, 104))
	_place(_banner_sub, Rect2(0, 234, 1280, 34))
	_place(_notice, Rect2(0, 562, 1280, 32))
	_paper.texture = preload("res://assets/ui/tale_note.png")
	_paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_paper.stretch_mode = TextureRect.STRETCH_SCALE
	_paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paper.modulate.a = 0.0
	_place(_paper, Rect2(440, 156, 400, 88))
	_paper_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_paper_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_paper_text.position = Vector2(0, 6)
	_paper_text.size = Vector2(400, 88)
	_paper.add_child(_paper_text)


## 점령전과 술래잡기의 점수판이 놓이게 웨이브와 남은 적의 자리를 비운다.
func leave_room(is_bare: bool) -> void:
	_is_match = true
	_wave.visible = false
	_info.visible = false
	if is_bare:
		_profile_button.visible = false
		var shelf := Control.new()
		shelf.visible = false
		add_child(shelf)
		for child: Control in _root.get_children():
			if child not in [_banner, _banner_sub, _notice, _profile_button.get_parent()]:
				child.reparent(shelf)


func _process(_delta: float) -> void:
	var p := _game.player
	var s := p.stats
	_level.text = "Lv.%d" % s.level
	_xp.set_value(s.xp, Balance.xp_to_next(s.level))
	_hp.set_value(p.hp, s.max_hp())
	_hp.mark = 0.0 # 체력이 이 선 아래로 내려가면 흐트러진다. 다음에 닿을 선 하나만 보여준다.
	for line in Balance.STAGGER_HP_LINES:
		if _hp.ratio >= line:
			_hp.mark = maxf(_hp.mark, line)
	_mp.set_value(p.mp, s.max_mp())
	_nerve.visible = p.nerve > 0.0
	_nerve.set_value(p.nerve, Balance.NERVE_MAX)
	_nerve.modulate = Color(1.7, 1.7, 1.5) if p.nerve >= NERVE_ALERT and fmod(_game.elapsed, 0.3) < 0.15 else Color.WHITE
	_hp_text.text = "%s / %s" % [Tally.short(ceilf(p.hp), EXACT), Tally.short(s.max_hp(), EXACT)]
	_mp_text.text = "%s / %s" % [Tally.short(floorf(p.mp), EXACT), Tally.short(s.max_mp(), EXACT)]
	_wave.text = "보스 %d / %d" % [Rush.index(_game.wave) + 1, _game.rush_order.size()] if Rush.is_on() else _game.place_text()
	_left.text = str((0 if _game.dawn else _game.to_spawn.size()) + _game.foes_left())
	_card_button.visible = _game.owes_card()
	_card_button.text = "카드 %d" % _game.card_debt
	_card_button.tooltip_text = "쌓인 카드 고르기  " + SaveData.key_name("profile")
	_clock.text = UiKit.clock(int(_game.elapsed))
	for id: String in _counters:
		_counters[id].row.visible = _is_counted(id)
		if _counters[id].row.visible:
			_counters[id].number.text = _count(id)
	if _counters.foresight.row.visible:
		var is_hot := p.valentina.foresight <= 0 and p.techs.has("foresight")
		_counters.foresight.icon.texture = UiKit.scaled(FORESIGHT_HOT if is_hot else COUNTERS.foresight[1], 2)
	if _counters.mat_seal.row.visible:
		_counters.mat_seal.icon.texture = UiKit.scaled(MAT_SEALS[Matthias.stage_of(p.matthias.seal)], 2)
	_fate.text = str(p.inventory.fate_points)
	_fate.get_parent().visible = not p.inventory.is_fateless
	for key in SKILL_KEYS:
		_update_slot(key)
	_feather_slot.visible = p.inventory.effect("feathers") > 0.0
	_feather_shade.size.y = snappedf(48.0 * p.taehyeon.feather_wait / Balance.FEATHER_EVERY, UiKit.PX)
	_dash_slot.visible = p.techs.passive("yj_dash") > 0.0
	_dash_slot.position.x = 431.0 - (72.0 if _feather_slot.visible else 0.0)
	_dash_shade.size.y = snappedf(48.0 * p.yongin.dash_wait / maxf(p.techs.passive("yj_dash"), 0.1), UiKit.PX)
	_magazine.visible = _uses_ammo()
	_magazine.queue_redraw()
	_gauges.position.y = 580.0 if _magazine.visible else 604.0
	_gauges.queue_redraw()
	_update_boss()
	var ready := s.can_invest()
	_profile_button.tooltip_text = "프로필, 가방  " + SaveData.key_name("profile")
	_profile_button.text = "+%d" % s.points if ready else ""
	_profile_button.icon = null if ready else UiKit.scaled(BAG, 2)
	_profile_button.theme_type_variation = "SmallPrimaryButton" if ready else "SmallButton"


## 장착한 스킬 가운데 탄을 쓰는 것이 있는지
func _uses_ammo() -> bool:
	var p := _game.player
	return p.techs.strike == "bang" or SKILL_KEYS.any(func(key): return key != "attack" and Ceres.need(p.techs.skill_on(key).get("skill", "")) > 0)


## 남은 탄. 재장전하는 동안에는 왼쪽부터 어둡게 차오른다.
func _draw_magazine() -> void:
	var ceres := _game.player.ceres
	var count := ceres.size()
	var filling := ceres.reload_left > 0.0
	var full := int(ceres.reload_ratio() * count) if filling else ceres.ammo
	var left := roundf((_magazine.size.x - count * AMMO_STEP) / 2.0)
	for i in count:
		var kind := "empty" if i >= full else "holy" if ceres.is_holy and not filling else "silver"
		_magazine.draw_texture_rect(AMMO[kind], Rect2(left + i * AMMO_STEP, 0, 12, 20), false, Color(1, 1, 1, 0.55) if filling and i < full else Color.WHITE)


## 그 인물의 스킬을 하나라도 장착했는지
func _wields(owner: String) -> bool:
	var techs := _game.player.techs
	return Techs.STRIKES[techs.strike].get("owner", "") == owner or SKILL_KEYS.any(func(key): return key != "attack" and Techs.SKILLS.get(techs.skill_on(key).get("skill", ""), {}).get("owner", "") == owner)


## 물방울과 열기 막대. 막대의 금은 다비가 스스로 타기 시작하는 곳이다.
func _draw_gauges() -> void:
	var p := _game.player
	var drops := p.vector.most() if p.techs.passive("water") > 0.0 and _wields(Vector.ID) else 0
	var is_hot := p.techs.passive("heat") > 0.0 and _wields(Dabi.ID)
	var pips := p.yongin.most if _wields(Yongin.ID) else 0
	var mana_wide := pips * DROP_STEP + (GAUGE_GAP if pips > 0 and (drops > 0 or is_hot) else 0.0)
	var wide := mana_wide + drops * DROP_STEP + (HEAT_BAR.x + 20.0 if is_hot else 0.0) + (GAUGE_GAP if drops > 0 and is_hot else 0.0)
	var left := roundf((_gauges.size.x - wide) / 2.0)
	for i in pips:
		_gauges.draw_texture_rect(MANA, Rect2(left + i * DROP_STEP, 2, 10, 16), false, Color.WHITE if i < p.yongin.mana else Color(0.3, 0.28, 0.32))
	for i in drops:
		_gauges.draw_texture_rect(DROP[i < p.vector.water], Rect2(left + mana_wide + i * DROP_STEP, 2, 10, 16), false)
	if not is_hot:
		return
	left += wide - HEAT_BAR.x
	var stage := p.dabi.stage()
	var color: Color = [Color("2c78f2"), Color("6cc0ff"), Color("d8f4ff")][stage]
	_gauges.draw_texture_rect(FLAME, Rect2(left - 20, 0, 16, 20), false, Color.WHITE if p.dabi.heat > 0.0 else Color(0.42, 0.43, 0.46))
	_gauges.draw_rect(Rect2(Vector2(left, 3), HEAT_BAR), UiKit.NIGHT)
	_gauges.draw_rect(Rect2(left + 2, 5, snappedf((HEAT_BAR.x - 4.0) * p.dabi.heat / Balance.HEAT_MOST, 2.0), HEAT_BAR.y - 4.0), color)
	_gauges.draw_rect(Rect2(left + roundf(HEAT_BAR.x * Balance.HEAT_LINE / Balance.HEAT_MOST) - 1, 3, 2, HEAT_BAR.y), UiKit.CREAM)


## 이카로스의 날개(F) 칸
func _build_feather_slot() -> void:
	_feather_shade = _build_side_slot(_feather_slot, "이카로스의 날개", FEATHER, "item_skill", UiKit.GOLD)
	_dash_slot = Control.new()
	_dash_shade = _build_side_slot(_dash_slot, "충왕", DASH, "dash", Yongin.LIGHT)


## 스킬 칸 왼쪽에 붙는 작은 칸. 쿨타임을 가리는 그늘을 돌려준다.
func _build_side_slot(slot: Control, title: String, picture: Texture2D, action: String, color: Color) -> ColorRect:
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(slot, Rect2(431, 632, 60, 60))
	var panel := Panel.new()
	panel.tooltip_text = title
	panel.size = Vector2(60, 60)
	panel.add_theme_stylebox_override("panel", UiKit.box(color))
	slot.add_child(panel)
	var icon := UiKit.icon(picture, 2)
	icon.position = Vector2(0, -4)
	icon.size = Vector2(60, 60)
	slot.add_child(icon)
	var shade := ColorRect.new()
	shade.color = Color(UiKit.NIGHT, 0.7)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.position = Vector2(6, 6)
	shade.size = Vector2(48, 0)
	slot.add_child(shade)
	var holder := CenterContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.position = Vector2(-10, 48)
	holder.size = Vector2(80, 28)
	holder.add_child(UiKit.action_cap(action))
	slot.add_child(holder)
	return shade


func _update_boss() -> void:
	var boss := _game.boss
	_boss_row.visible = boss != null
	_info.visible = boss == null and not _is_match
	_follow_watch()
	if boss == null:
		return
	var people := _game.bosses()
	var wide := BOSS_WIDTH if people.size() < 2 else DUO_WIDTH
	var left := (BOSS_WIDTH - wide * people.size() - BOSS_GAP * (people.size() - 1)) / 2.0
	for i in _boss_bars.size():
		_boss_bars[i].visible = i < people.size()
		if _boss_bars[i].visible:
			_boss_bars[i].position.x = roundf(left + i * (wide + BOSS_GAP))
			_boss_bars[i].show_boss(people[i], wide)
	var charges: int = boss.charges if boss is Queen else 0
	for i in _charges.size():
		_charges[i].visible = charges > 0
		_charges[i].modulate = UiKit.CREAM if i < charges else Color(UiKit.CREAM, 0.2)


## 다인전에서 쓰러져 관전하는 동안에도 보스의 체력은 보인다.
func _follow_watch() -> void:
	var coop := _game.coop
	var is_apart := _boss_row.get_parent() == _watch_layer
	var is_watching := not visible and coop != null and coop.is_watching() and not coop.is_over
	if is_watching != is_apart:
		if is_watching:
			_boss_home = _boss_row.get_parent()
		_boss_row.reparent(_watch_layer if is_watching else _boss_home)
	_watch_layer.visible = is_watching and not _game.has_screen()


func banner(text: String, sub := "") -> void:
	_banner.text = text
	_banner_sub.text = sub
	if _banner_tween:
		_banner_tween.kill()
	_banner_tween = _fade([_banner, _banner_sub], 1.0)


## 낡은 쪽지가 위에서 떨어져 time초 동안 붙어 있는다.
func post_note(text: String, time: float) -> void:
	_paper_text.text = text
	if _paper_tween:
		_paper_tween.kill()
	var is_long := "\n" in text
	_paper.size.y = 88.0 if is_long else 56.0
	_paper_text.size.y = _paper.size.y - 10.0
	_paper.modulate.a = 1.0
	_paper.position.y = 110.0
	_paper_tween = create_tween()
	_paper_tween.tween_property(_paper, "position:y", 156.0, 0.15)
	if time > NOTE_SHOWN: # 오래 붙어 있을 때는 뒤가 비쳐 보인다.
		_paper_tween.tween_property(_paper, "modulate:a", 0.6, 0.3).set_delay(NOTE_SHOWN)
		time -= NOTE_SHOWN + 0.3
	_paper_tween.tween_property(_paper, "modulate:a", 0.0, 0.25).set_delay(maxf(time - 0.15, 0.1))


func show_embers(fresh: Array) -> void:
	var card := EmberCard.new(fresh)
	_root.add_child(card)
	card.pass_by(EMBER_AT)


func notice(text: String) -> void:
	_notice.text = text
	if _notice_tween:
		_notice_tween.kill()
	_notice_tween = _fade([_notice], 1.6)


## 프로필 창에도 스킬 칸이 있어서, 창이 떠 있는 동안에는 아래쪽 스킬 칸을 감춘다.
func show_skills(on: bool) -> void:
	for c in _skills:
		c.visible = on


func _fade(labels: Array, hold: float) -> Tween:
	var tween := create_tween().set_parallel()
	for l: Label in labels:
		l.modulate.a = 1.0
		tween.tween_property(l, "modulate:a", 0.0, 0.3).set_delay(hold)
	return tween


## 쌓여 있는 효과를 "이름 값"으로 적은 글. 최종 프로필에 적는다.
func powers() -> Array[String]:
	var lines: Array[String] = []
	for id: String in COUNTERS:
		if _is_counted(id):
			var count := _count(id)
			if count not in ["", "0", "-", "x1", "x1.0"]:
				lines.append("%s %s" % [COUNTERS[id][0], count])
	return lines


## 왼쪽 위에 보일 수치인지: 그 별이나 아이템이 있거나, 고른 축복이거나, 도가 나와 있다.
func _is_counted(id: String) -> bool:
	var p := _game.player
	if Favor.LIST.has(id):
		return p.favor.picks[id] > 0
	if id == "chase":
		return p.chase > 0
	if id == "bond_power":
		return p.bond.power() > 0.0
	if id == "bond_guard":
		return p.bond.guard() > 0.0
	if id == "jg_gauge":
		return p.jagong.gauge > 0 or p.jagong.frail_left > 0.0
	if id == "jr_prey":
		return p.jaro_prey.marks > 0
	if id == "yo_traced":
		return p.yoru_trace.traces > 0
	if id == "jg_order":
		return p.jagong.order_left() > 0.0
	if id in ["sw_one", "sw_two", "sw_three"]:
		return p.shinwoo.buff == id and p.shinwoo.buff_left > 0.0
	return p.techs.passive(id) > 0.0 or p.inventory.effect(id) > 0.0 or id == "do_call" and p.sienaid.is_out() or id in ["ric_pendant", "tj_charge", "tj_shard", "sis_prelude"] and p.techs.has(id) or id == "plate" and p.inventory.effect("unbreakable") > 0.0


func _count(id: String) -> String:
	var office := _game.player.office
	var terra := _game.player.terra
	match id:
		"shard": return str(_game.player.shards)
		"harden": return str(_game.player.harden)
		"gale": return str(office.gale())
		"train": return str(office.tickets)
		"star_break": return "%d/%d" % [_game.player.jinyeong.strikes, _game.player.jinyeong.burst_every()]
		"jin_form": return "%d초" % ceili(_game.player.jinyeong.giant_left if _game.player.jinyeong.is_giant() else _game.player.jinyeong.small_left) if _game.player.jinyeong.is_small() else "-"
		"yeh_time": return "%d초" % ceili(_game.player.yehyeon.time_left()) if _game.player.yehyeon.time_left() > 0.0 else "-"
		"mab_hermit": return "%d%%" % roundi(_game.player.mable.chance() * 100.0)
		"sila_blood": return "%d" % _game.player.sila.blood + ("  날염 %d초" % ceili(_game.player.sila.dye_left) if _game.player.sila.is_dyed() else "")
		"sila_stained": return str(_game.player.sila.stain)
		"sila_charge": return str(_game.player.sila.charge)
		"sila_burst": return str(_game.player.sila.resist)
		"tj_charge": return str(_game.player.timje.charge)
		"tj_shard": return "켜짐" if _game.player.timje.is_on else "-"
		"jg_order": return str(ceili(_game.player.jagong.order_left()))
		"jg_gauge": return str(ceili(_game.player.jagong.frail_left)) + "초" if _game.player.jagong.frail_left > 0.0 else str(_game.player.jagong.gauge)
		"jr_prey": return "%d/%d" % [_game.player.jaro_prey.marks, Balance.JRBOSS_PREY]
		"yo_traced": return "%d/%d" % [_game.player.yoru_trace.traces, Balance.YOBOSS_TRACE_MOST]
		"jg_breath": return str(_game.player.jagong.breath)
		"jr_myo": return str(_game.player.jaro.force)
		"jr_map": return str(_game.player.jaro.map)
		"jr_hound": return str(Balance.JR_HOUND_USES - _game.player.jaro.hunt_uses) + ("  준비" if _game.player.jaro.is_hunting else "")
		"sw_chaos": return str(_game.player.shinwoo.chaos)
		"sw_one", "sw_two", "sw_three": return str(ceili(_game.player.shinwoo.buff_left))
		"sis_score": return str(_game.player.sisya.score)
		"sis_tea": return str(_game.player.sisya.tea)
		"sis_prelude": return "광란 %d초" % ceili(_game.player.sisya.frenzy_left) if _game.player.sisya.frenzy_left > 0.0 else str(_game.player.sisya.melody)
		"sis_light": return str(_game.player.sisya.won.count(true))
		"el_days": return "+%d%%" % roundi(_game.player.eloise.days() * 100.0)
		"el_key": return Tally.short(ceilf(_game.player.eloise.stored))
		"el_bag": return Eloise.BAG_NAMES[_game.player.eloise.bag] if _game.player.eloise.bag > 0 else "-"
		"ana_hang": return "%+d%%" % roundi(_game.player.anastasia.hangover() * 100.0)
		"ana_hero": return "버티는 중 %d초" % ceili(_game.player.anastasia.turn_left) if _game.player.anastasia.turn_left > 0.0 else str(_game.player.anastasia.breath)
		"ric_learn": return str(_game.player.riche.knowledge)
		"ric_pendant": return String.num(_game.player.riche.lost, 1).trim_suffix(".0")
		"cal_view": return str(_game.player.callisto.view)
		"cal_tibia": return str(_game.player.callisto.flesh)
		"chh_wound": return "+%d%%" % roundi(_game.player.cheonhye.wound_power() * 100.0)
		"chh_gwisal": return "%d초" % int(_game.player.cheonhye.frenzy())
		"remi_thirst": return "갈증" if _game.player.remiel.is_thirsty() else "%d초" % ceili(_game.player.remiel.thirst_left())
		"remi_best": return _game.player.remiel.slot_text()
		"mat_seal": return str(_game.player.matthias.seal)
		"white_night": return "강림" if office.advent else str(ceili(office.faith))
		"apocalypse": return str(office.eggs)
		"orchestra": return str(office.movement)
		"bullet": return str(office.flame)
		"seal": return str(terra.seal) + ["", "  1단계", "  2단계", "  다인슬레이브"][terra.stage]
		"plate": return Tally.short(ceilf(terra.plate))
		"souls": return str(terra.souls)
		"moon": return str(terra.moon)
		"reaper": return str(_game.player.unru.souls)
		"mat_grudge": return str(_game.player.mat_gear.ledger)
		"cheonyi": return str(_game.player.unru.cheonyi)
		"heaven_stack": return "x%.1f" % _game.player.unru.counter_power()
		"ambush": return "x%d" % int(pow(2.0, _game.player.unru.ambush))
		"bloom_ego": return _game.player.unru.moon_text()
		"hermes": return str(_game.player.ruen.hermes)
		"foresight": return str(_game.player.valentina.foresight)
		"story": return str(_game.player.damyeon.story)
		"frontline": return str(_game.player.werna.longing)
		"serenade": return str(_game.player.werna.guides)
		"love_story": return str(_game.player.werna.resist)
		"sanctity": return str(_game.player.ceres.sanctity)
		"luna_mirror": return str(_game.player.luna.mirrors)
		"luna_unseal": return "%d초" % ceili(_game.player.luna.unsealed_left) if _game.player.luna.is_unsealed() else "-"
		"luna_faith": return "버티는 중" if _game.player.luna.is_holding else "-"
		"holiness": return str(floori(_game.player.sienaid.holiness))
		"sie_faith": return str(_game.player.sienaid.faith)
		"karma": return str(_game.player.sienaid.good)
		"srn_holy": return str(_game.player.siren.holy)
		"srn_return": return "-1%/초" if _game.player.siren.is_draining() else "-"
		"srn_spear": return "%d자루  %d번" % [_game.siren_skills.spears(), _game.siren_skills.spear_hits()] if _game.siren_skills.spears() > 0 else "-"
		"srn_secret": return "MP 0  %d초" % ceili(_game.player.siren.free_left) if _game.player.siren.is_free() else "준비" if _game.player.siren.has_secret else "-"
		"do_stack": return str(_game.player.sienaid.stacks)
		"sie_bless": return "%d초" % ceili(_game.player.sienaid.bless_left) if _game.player.sienaid.bless_left > 0.0 else "-"
		"do_call": return "%d" % ceili(_game.player.sienaid.do_hp())
		"judge", "guard", "guide": return _game.player.favor.text(id)
		"chase": return "+%d%%  %d초" % [_game.player.chase, ceili(_game.player.chase_left)]
		"bond_power": return "+%d%%  %d초" % [roundi(_game.player.bond.power() * 100.0), ceili(_game.player.bond.power_left())]
		"bond_guard": return "-%d%%  %d초" % [roundi(_game.player.bond.guard() * 100.0), ceili(_game.player.bond.wool_left)]
		"thrill": return str(_game.player.pilhyeon.thrill)
		"glimpse": return str(_game.player.pilhyeon.glimpses)
		"song": return Pilhyeon.SONGS[_game.player.pilhyeon.song][1] if _game.player.pilhyeon.song >= 0 else "-"
		"freeshot": return str(Balance.FREESHOTS - _game.player.pilhyeon.bullets)
		"dullard": return "%d%%" % _game.player.seolui.dull()
		"forge": return "%d%%" % roundi(_game.player.seolui.forged * 100.0)
		"light": return str(terra.light) + ("  %d초" % ceili(terra.holy_left) if terra.holy_left > 0.0 else "")
	return str(office.get(id))


func _place(c: Control, rect: Rect2) -> void:
	c.position = rect.position
	c.size = rect.size
	_root.add_child(c)


func _hud_button(icon: Texture2D, hint: String, action: Callable) -> Button:
	var b := UiKit.button("", func(): action.call())
	b.theme_type_variation = "SmallButton"
	b.icon = UiKit.scaled(icon, 2) if icon else null
	b.tooltip_text = hint
	b.focus_mode = Control.FOCUS_NONE
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size = Vector2(38, 38)
	b.add_theme_font_override("font", UiKit.REGULAR)
	b.add_theme_font_size_override("font_size", 24)
	return b


func _slot(action: String, at: Vector2) -> void:
	var slot := Panel.new()
	slot.tooltip_text = "눌러서 스킬 고르기"
	slot.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_game.open_skills(action))
	_place(slot, Rect2(at, Vector2(60, 60)))
	_skills.append(slot)
	var icon := UiKit.icon(LOCK, 2)
	_place(icon, Rect2(at + Vector2(0, -4), Vector2(60, 60)))
	_skills.append(icon)
	var shade := ColorRect.new() # 쿨타임이 남은 만큼 위에서부터 어둡게 덮는다.
	shade.color = Color(UiKit.NIGHT, 0.7)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(shade, Rect2(at + Vector2(6, 6), Vector2(48, 0)))
	_skills.append(shade)
	var page := UiKit.outlined(UiKit.label("", 24, UiKit.GOLD)) # 책갈피의 장
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(page, Rect2(at + Vector2(8, 2), Vector2(24, 26)))
	_skills.append(page)
	var holder := CenterContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(UiKit.action_cap(action))
	_place(holder, Rect2(at + Vector2(-10, 48), Vector2(80, 28)))
	_skills.append(holder)
	_cells[action] = {"panel": slot, "icon": icon, "shade": shade, "page": page, "state": []}


## 바로 쓸 수 있으면 금색, 열었지만 지금은 못 쓰면 어두운 색, 잠겼으면 자물쇠.
func _update_slot(action: String) -> void:
	var texture: Texture2D = LOCK
	var usable := true
	var wait := 0.0 # 쿨타임이 남은 비율
	var page := 0
	var cell: Dictionary = _cells[action]
	if action == "attack":
		usable = _game.player.terra.domain_left <= 0.0
		texture = Techs.icon(Techs.STRIKES[_game.player.strike()].picture)
		wait = _game.player.strike_wait()
	else:
		var star := _game.player.skill_on(action)
		usable = _game.cast_block(star).is_empty()
		if not star.is_empty():
			texture = Techs.icon(Techs.skill_info(star).picture)
		if star.get("skill", "") == "tale": # 다음에 부를 괴담
			texture = Techs.icon(Pilhyeon.TALES[_game.player.pilhyeon.next_tale].picture)
		if star.get("skill", "") == "bookmark": # 다음에 나갈 장
			texture = Techs.icon(Techs.SKILLS[_game.player.damyeon.current()].picture)
			page = _game.player.damyeon.page + 1
		var can_ride: bool = star.get("skill", "") == "mat_bullseye" and _game.matthias_skills.can_ride()
		if can_ride: # 꽂힌 검이 남은 시간. 다시 누르면 돌진한다.
			usable = true
			page = ceili(_game.player.matthias.sword_left)
		if star.has("skill"):
			wait = 0.0 if _game.player.seonghyeon.is_free(action) or can_ride else _game.player.skill_wait_ratio(star.skill)
		if _game.is_sealed(action):
			texture = LOCK
			usable = false
	cell.page.text = str(page) if page > 0 and texture != LOCK else ""
	cell.shade.size.y = snappedf(48.0 * wait, UiKit.PX)
	if cell.state == [texture, usable]:
		return
	cell.state = [texture, usable]
	cell.panel.add_theme_stylebox_override("panel", UiKit.box(UiKit.GOLD if usable else UiKit.COAL))
	cell.icon.texture = UiKit.scaled(texture, 2)
	cell.icon.modulate = Color("8a7a66") if texture == LOCK else Color.WHITE if usable else Color(0.42, 0.43, 0.46)
