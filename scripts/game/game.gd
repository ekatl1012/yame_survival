class_name Game
extends Node2D
## 한 판의 진행: 웨이브, 전투, 보상, 사망.

const REPAY_COLOR := Color("b06cf0") ## 불의의 시련에서 돌려받는 피해
const PAIR := ["seolui", "seonghyeon"] ## 1초 이내로 함께 쓰러뜨리면 업적이 되는 두 보스
const PAIR_TIME := 1.0
const COPY_STRIKE := 2.2 ## 보스 공운루가 베낀 공격의 피해(보스 공격력의 배수)
const COPY_SKILL := 2.8
const COPY_BLOCK := 1.4 ## 기능 차단은 약하게 베낀다.
const ITEM_NOTE_TIME := 1.4 ## 얻은 아이템 이름이 머리 위에 떠 있는 시간(초)
const SPARK_COLOR := Color("ffb45e") ## 남은 불씨의 피해와 불가의 온기의 회복

var aimed := 1 ## 방금 찾은 적의 수. 침묵의 실과 바늘이 본다.
var is_skill_out := true ## 지금 범위를 찾는 공격이 플레이어의 스킬인지
var is_mine_out := true ## 지금 나가는 공격이 플레이어의 것인지. 아군이 휘두르는 동안에는 거짓
var player := Player.new()
var orbs := XpOrbs.new()
var drops := ItemDrops.new()
var effects := Effects.new()
var enemies: Array[Enemy] = []
var summons: Array[Summon] = [] ## 필드에 살아 있는 아군
var wave := 0
var roster_size := 0 ## 이번 웨이브에 나오는 몹의 수
var rush_order := [] ## 연속 보스전에서 만날 [테마, 보스]. 참가자는 수만 맞는다.
var tally := Tally.new() ## 스킬마다 준 피해와 마지막에 맞은 공격
var kills := 0
var elapsed := 0.0
var _pair_down := {} ## PAIR의 보스 -> 쓰러진 때
const ILLS_AT_ONCE := 8 ## 한 프레임에 도감과 견주는 상태 이상의 수

var _ill_turn := 0
var _hunted: Array[Fighter] = [] ## 몹이 움직이는 동안: 다른 사람과 그 아군 가운데 노릴 수 있는 모두
var _reds: Array[Player] = [] ## 몹이 움직이는 동안: 피로 물든 자
var _stood_people: Array = [] ## 몹이 움직이는 동안: 서 있는 다른 사람들
var _is_hunting := false
var to_spawn: Array[String] = [] ## 이번 웨이브에 아직 나오지 않은 몹의 종류
var danger := Danger.new()
var board := Board.new()
var boss: Boss ## 보스전이 아니면 null
var duo: Duo ## 퀸이 아닌 보스전에서 싸우는 사람들
var stains := Stains.new(danger)
var coop: Coop ## 다인전이 아니면 null
var camp: Camp ## 모닥불 지키기가 아니면 null
var dawn: Dawn ## 새벽까지가 아니면 null
var crossroad: Crossroad ## 갈림길이 아니면 null
var ember_pot: EmberPot ## 100웨이브부터 붙일 규칙을 고르기. 일반전이 아니면 null
var _embers := {} ## 카드로 보여 준 불씨 규칙
var card_debt := 0 ## 받아 두고 아직 고르지 않은 카드의 수. 새벽까지와 갈림길에서만 쌓인다.
var mimic := Mimic.new() ## 보스 공운루와 싸우는 동안 빗나간 공격을 베낀다. 보스 발렌치나에게는 빗나간 것만 알린다.

var chess_skills: ChessSkills
var skills: OfficeSkills
var terra_skills: TerraSkills
var unru_skills: UnruSkills
var damyeon_skills: DamyeonSkills
var ruen_skills: RuenSkills
var valentina_skills: ValentinaSkills
var pilhyeon_skills: PilhyeonSkills
var seolui_skills: SeoluiSkills
var seonghyeon_skills: SeonghyeonSkills
var jinyeong_skills: JinyeongSkills
var yehyeon_skills: YehyeonSkills
var mable_skills: MableSkills
var sila_skills: SilaSkills
var _striker: Fighter ## 지금 때리고 있는 아군. 없으면 플레이어
var _repaid := {} ## 이번 프레임에 돌려받을 피해. 때린 쪽: 피해
var riche_skills: RicheSkills
var callisto_skills: CallistoSkills
var cheonhye_skills: CheonhyeSkills
var timje_skills: TimjeSkills
var anastasia_skills: AnastasiaSkills
var _is_stopped := false ## 멈칫하는 중
var yongin_skills: YonginSkills
var sisya_skills: SisyaSkills
var eloise_skills: EloiseSkills
var shinwoo_skills: ShinwooSkills
var jagong_skills: JagongSkills
var jaro_skills: JaroSkills
var yoru_skills: YoruSkills
var remiel_skills: RemielSkills
var matthias_skills: MatthiasSkills
var taehyeon_skills: TaehyeonSkills
var rin_skills: RinSkills
var rei_skills: ReiSkills
var werna_skills: WernaSkills
var ceres_skills: CeresSkills
var luna_skills: LunaSkills
var sienaid_skills: SienaidSkills
var siren_skills: SirenSkills
var vector_skills: VectorSkills
var dabi_skills: DabiSkills

var _ground := Ground.new()
var _actors := Node2D.new()
var _camera := Camera2D.new()
var _was_dealt := false
var _find := Vector2.INF ## 보스 리케에게 알린, 바닥에 떨어진 아이템의 자리
var _find_wait := 0.0
var _hud := Hud.new()
var _screens := CanvasLayer.new()
var song := SkinSong.new(self) ## 스킨과 보스의 노래
var _emotes := EmoteView.new(self)
var _honors := HonorView.new(self) ## 머리 위에 띄운 업적명
var _watch_bar := WatchBar.new() ## 관전하는 동안 뜨는 이름과 화살표 버튼
var _spawn_timer := 0.0
var _spawn_interval := 1.0
var _wave_running := false
var _summoned: Array[String] = [] ## 이번 웨이브에 이미 소환한 아군
var split_used := false ## 이번 웨이브에 좌우로 갈라 내려찍기를 썼다.
var _cards: Array = [] ## 이번 웨이브의 보상으로 나온 카드들(Cards.LIST)
var _dice_won := 0 ## 이번 웨이브에서 얻은 YAME DICE
var _theme := "" ## 이번 10웨이브 묶음의 테마(Waves.THEMES)
var slain: Array = [] ## 이번 판에 쓰러뜨린, 가치우의 분노와 거미집의 다섯 손가락에 세는 보스들
var vigil_lot := randi() ## 누가 어느 사도가 되는지 정하는 제비(Vigil). 다인전에서는 방장의 것을 쓴다.
var _flames := Node2D.new() ## 사람마다 하나씩 두는 플레임의 불줄기
var _posed: Array[String] = [] ## 이번 프레임에 내가 한 동작
var _boss_kind := "" ## 그 묶음의 끝에 나올 보스. 둘이 함께면 +로 잇는다.
var _city := City.new() ## 피스 사무소 테마의 거리
var _veil := HurtVeil.new()
var _blood_veil: BloodVeil
var _alley := Alley.new() ## 홍원 테마의 골목
var _ruins := Ruins.new() ## 태독시 테마의 멸망한 서울 도심
var _neon := Neon.new() ## 나히아 테마의 밤거리
var _garden := Garden.new() ## 계원 테마의 정원
var _holy_land := HolyLand.new() ## 성국 테마의 신전 거리
var _elvenheim := Elvenheim.new() ## 엘븐하임 테마의 숲과 세계수
var _tsa_street := TsaStreet.new() ## T사 테마의 색이 바랜 거리
var _smoke := CenserSmoke.new() ## 향로지기가 깔아 놓은 연기
var _puddles := InkPuddles.new() ## 먹물 아야오가 남긴 웅덩이
var _webs := Webs.new() ## 거미집 테마의 늘어진 붉은 실
var _boss_room := BossRoom.new() ## 뤼엔의 잿빛 홀과 발렌치나의 붉은 방
var _place := Vector2.ZERO ## 테마가 시작된 자리. 바닷가와 세계수를 놓는 기준
var _scenery := Scenery.new(_actors) ## 테마의 서 있는 구조물
var _prop_age := 0 ## 구조물이 새로 선 웨이브. 다인전에서 앞 테마의 구조물에 대한 늦은 소식을 거른다.
const PROP_MEMORY := 1000 ## 참가자가 때린 구조물을 기억하는 시간(ms)
var _struck_props := {} ## 참가자: 때린 구조물의 이름 -> 때린 때(ms)
var _is_my_strike := false ## 지금 내 공격이 구조물에 닿는지 보고 있다.
var _smashing := "" ## 지금 닿는 자리를 찾고 있는 SPACE 공격. 구조물의 피해를 정할 때 쓴다.
var _is_stolen := false ## 보스의 마지막 일격을 내가 유물 도벽으로 넣었다.
var _last_skill := "" ## 지금 때리는 스킬. 마지막 일격이 무엇인지 볼 때 쓴다.
var _tree_mark := _make_tree_mark() ## 세계수를 때린 피해를 재는 허수아비. 적의 목록에는 없다.
var _is_in_iron := false ## 철제 구조물 속에 서 있는지
var _stood := {} ## 나와 아군이 지난 프레임에 선 자리
var _shore := Shore.new() ## 테라기담 1 테마의 바닷가
var _has_quit := false ## 지금 스스로 쓰러지는 중인지. 누구에게 쓰러진 것으로 치지 않는다.
var _is_cleared := false ## 시련을 끝까지 깼는지
var _fell_at_sea := false ## 마지막 보스가 쓰러질 때 내가 바다 위에 있었는지. 보스의 방과 보스가 만든 바다는 곧 사라져서 그때 적어 둔다.
var _is_felling := false ## 세계수가 무너지고 있는지
var _checkpoint := {} ## 웨이브를 시작하던 때의 저장. 보스와 싸우다 나가면 이것을 남긴다.
var _is_theme_set := false ## 저장한 판을 웨이브의 처음부터 잇는다. 테마를 새로 정하지 않는다.
var intruder := "" ## 이번 웨이브의 끝에 끼어들 보스. 없으면 빈 문자열
var _intruder_wave := 0 ## 끼어들지 정한 마지막 웨이브. 이어 해도 다시 정하지 않는다.
var _own_boss := "" ## 보스가 끼어들어 싸우는 동안 맡아 둔, 이번 묶음의 보스
var _leaning := "" ## 나올 확률을 올린 테마
var _boss_began := 0.0 ## 보스전이 시작된 때(elapsed)
var _boss_took := 0.0 ## 마지막 보스를 쓰러뜨리는 데 걸린 시간(초)
var _planned_boss := "" ## 이어 한 판에서, 저장한 뒤에 이미 정해졌던 보스
var _is_card_taken := false ## 이번 웨이브의 카드를 골랐다. 다시 고르지 않게 저장한다.
var _is_newcomer := false ## 이어 하는 협력전에 처음 왔다. 웨이브를 하나 깰 때까지 최고 웨이브를 적지 않는다.
var _is_saved := false ## 이 판을 저장한 파일이 있다. 판이 끝나면 지운다.
const NO_OFFER := "-"
const QUIT_KEYS: Array[int] = [KEY_CTRL, KEY_SHIFT, KEY_SPACE, KEY_TAB] ## 한꺼번에 누르면 그 자리에서 쓰러진다. 바꿀 수 없다.

var _offer := "" ## 이번 보스전에서 도전할지 물은 시련. 묻지 않기로 했으면 NO_OFFER. 이어하기로 다시 굴릴 수 없게 저장한다.
var _stagger_next := false ## 판 뒤집기에 맞아 다음 웨이브를 흐트러진 채 시작한다.
var _throne: Sprite2D ## 1막 동안 판 위쪽 끝에 서 있는 퀸
var _xp_rest := 0.0
var _shake := 0.0 ## 화면이 흔들리는 세기
var _tilt := 0.0 ## 판이 기우는 정도
var _tilting: Tween ## 판이 기울어 가는 동안의 움직임
var _sight := 0.0 ## 지금 보이는 반지름
var _sight_material := ShaderMaterial.new()
var _danger_material := ShaderMaterial.new()
var _figure_material := ShaderMaterial.new()
var _floor_view: DangerView
var _over_dark := CanvasLayer.new() ## 시야를 가리는 어둠보다 위에 그리는 것들


func _ready() -> void:
	_actors.y_sort_enabled = true
	_actors.add_child(player)
	_actors.add_child(_elvenheim.trunk)
	_actors.add_child(_elvenheim.crown)
	effects.player = player
	player.land = _land_player
	player.glide = _glide_player
	effects.mimic = mimic
	effects.summons = summons
	effects.enemies = enemies
	effects.clear_view = ClearView.new(player, enemies, danger)
	effects.add_child(effects.clear_view)
	player.allies = summons
	_screens.layer = 10
	_camera.position_smoothing_enabled = true
	_camera.position_smoothing_speed = 10.0
	_camera.position = Vector2(0, -12)
	_camera.ignore_rotation = false
	chess_skills = ChessSkills.new(self)
	skills = OfficeSkills.new(self)
	terra_skills = TerraSkills.new(self)
	unru_skills = UnruSkills.new(self)
	damyeon_skills = DamyeonSkills.new(self)
	ruen_skills = RuenSkills.new(self)
	valentina_skills = ValentinaSkills.new(self)
	pilhyeon_skills = PilhyeonSkills.new(self)
	seolui_skills = SeoluiSkills.new(self)
	seonghyeon_skills = SeonghyeonSkills.new(self)
	jinyeong_skills = JinyeongSkills.new(self)
	yehyeon_skills = YehyeonSkills.new(self)
	mable_skills = MableSkills.new(self)
	sila_skills = SilaSkills.new(self)
	riche_skills = RicheSkills.new(self)
	callisto_skills = CallistoSkills.new(self)
	cheonhye_skills = CheonhyeSkills.new(self)
	timje_skills = TimjeSkills.new(self)
	anastasia_skills = AnastasiaSkills.new(self)
	yongin_skills = YonginSkills.new(self)
	sisya_skills = SisyaSkills.new(self)
	eloise_skills = EloiseSkills.new(self)
	shinwoo_skills = ShinwooSkills.new(self)
	jagong_skills = JagongSkills.new(self)
	player.jaro_prey.popped.connect(func(): effects.play("jr_burst", player.position + OfficeBoss.CHEST))
	jaro_skills = JaroSkills.new(self)
	yoru_skills = YoruSkills.new(self)
	remiel_skills = RemielSkills.new(self)
	matthias_skills = MatthiasSkills.new(self)
	_blood_veil = BloodVeil.new(player, danger, enemies)
	taehyeon_skills = TaehyeonSkills.new(self)
	rin_skills = RinSkills.new(self)
	rei_skills = ReiSkills.new(self)
	werna_skills = WernaSkills.new(self)
	ceres_skills = CeresSkills.new(self)
	luna_skills = LunaSkills.new(self)
	sienaid_skills = SienaidSkills.new(self)
	siren_skills = SirenSkills.new(self)
	vector_skills = VectorSkills.new(self)
	dabi_skills = DabiSkills.new(self)
	_scenery.fell.connect(func(at: Vector2, wide: float):
		if at.distance_to(player.position) <= player.sight() + 60.0:
			shake(clampf(wide / 24.0, 1.0, 4.0)))
	_scenery.worn.connect(func(name: Vector3i, total: float):
		if coop:
			Party.now.tell("prop_worn", [_prop_age, name, total]))
	_scenery.crushed.connect(_on_crushed)
	_scenery.struck.connect(func(name: Vector3i, amount: float, by_iron: bool):
		_struck_props[name] = Time.get_ticks_msec()
		Party.now.tell("prop_hit", [_prop_age, name, amount, by_iron], 1))
	danger.struck.connect(_smash_by_enemy)
	board.is_walled = func(at: Vector2): return _scenery.covers(at)
	for node: Node in [_ground, _city, _alley, _ruins, _webs, _boss_room, _neon, _garden, _holy_land, _elvenheim, _tsa_street, _shore, stains, _puddles, _smoke, orbs, drops, _actors, chess_skills, skills, terra_skills, unru_skills, damyeon_skills, ruen_skills, valentina_skills, pilhyeon_skills, seolui_skills, seonghyeon_skills, jinyeong_skills, yehyeon_skills, mable_skills, sila_skills, riche_skills, callisto_skills, cheonhye_skills, timje_skills, anastasia_skills, yongin_skills, sisya_skills, eloise_skills, shinwoo_skills, jagong_skills, jaro_skills, yoru_skills, remiel_skills, matthias_skills, taehyeon_skills, rin_skills, rei_skills, werna_skills, ceres_skills, luna_skills, sienaid_skills, siren_skills, vector_skills, dabi_skills, _flames, effects, _veil, _blood_veil, _blood_veil.sight(), _hud, _screens]:
		add_child(node)
	add_flame(player)
	player.add_child(_camera)
	_camera.zoom = Vector2.ONE * Balance.BASE_ZOOM
	player.attacked.connect(_on_attack)
	player.flamed.connect(_on_flamed)
	player.hero.posed.connect(_on_posed)
	player.died.connect(_on_death)
	player.struck.connect(func(amount: float, foe: Enemy): tally.be_hurt(amount, foe, elapsed))
	# 몹들이 움직이는 도중에 목록이 바뀌지 않도록 한 박자 늦게 돌려준다.
	player.reflected.connect(_on_reflect, CONNECT_DEFERRED)
	player.hurt.connect(_veil.show_hurt)
	player.staggered.connect(_on_stagger)
	player.warmed.connect(func(amount): note("+" + Tally.short(maxf(amount, 1.0)), SPARK_COLOR))
	player.castled.connect(_on_castling)
	player.shattered.connect(func(): note("파편 -%d" % Balance.SHARD_COST))
	player.matched.connect(func(): note("성냥개비"))
	player.shocked.connect(_on_shock)
	player.masked.connect(_on_masked)
	player.stood.connect(_on_last_stand, CONNECT_DEFERRED)
	player.guarded.connect(func(): note("왕관.K"))
	orbs.collected.connect(_on_xp)
	drops.collected.connect(_on_item)
	drops.ground.connect(_on_melted)
	drops.refused.connect(_hud.notice.bind("인벤토리가 가득 찼습니다"))
	_add_sight()
	_hud.setup(self)
	_hud.add_sibling(_watch_bar)
	add_child(_emotes)
	add_over_dark(_honors)
	add_child(ScreenCapture.new())
	add_child(song)
	Ember.forget()
	if Ember.is_here():
		ember_pot = EmberPot.new(self)
		add_child(ember_pot)
	if Modes.is_dawn():
		dawn = Dawn.new(self)
		add_child(dawn)
	elif Modes.is_fork():
		crossroad = Crossroad.new(self)
		add_child(crossroad)
	elif Modes.is_apart():
		camp = Camp.new(null, self)
		add_child(camp)
	if not RunSave.is_resuming:
		player.inventory.fate_points = Feats.start_fate()
		for star: Dictionary in Feats.start_stars():
			player.gain_tech(star)
	if Party.is_on():
		SaveData.do_deed("party")
		coop = Coop.new(self)
		add_child(coop)
		camp = coop.camp
		if dawn:
			dawn.join(coop)
		if ember_pot:
			ember_pot.join(coop)
		if crossroad:
			crossroad.join(coop)
		_emotes.join(coop, coop.friends_view())
		if coop.is_resuming():
			coop.resume()
		elif RolePlay.is_on(): # 인물을 고른 뒤에 arrive()를 부른다.
			player.inventory.is_fateless = true
			player.techs.is_loose = true
			_open(PersonPicker.new(self))
		elif Rush.is_on():
			_ready_rush()
		elif Waves.trial == "":
			coop.arrive() # 모두 들어오면 begin_party()가 불린다.
		else:
			_offer_gift()
		return
	if RunSave.is_resuming:
		RunSave.is_resuming = false
		_resume(RunSave.peek(Waves.trial != ""))
	else:
		if SaveData.is_dev and not Practice.is_on():
			_fill_dev()
		if Practice.is_on():
			_ready_practice()
		elif Rush.is_on():
			_ready_rush()
		elif Waves.trial == "":
			_enter_wave(1)
		else:
			_offer_gift()


## 연속 보스전은 첫 보스 앞에서 받은 것을 쓰고 시작한다.
func _ready_rush() -> void:
	if not _is_guest():
		rush_order = Rush.order()
	Rush.supply(player, Rush.FIRST)
	if coop:
		coop.is_choosing_gift = true
	open_profile().tree_exited.connect(func():
		if not is_inside_tree():
			return
		if coop == null:
			_enter_wave(Rush.FIRST)
		elif not coop.is_over:
			coop.arrive_with_gift())


## 연습장은 별과 스탯을 찍고 시작한다. 지난번 성장을 이어 쓰면 바로 시작한다.
func _ready_practice() -> void:
	var is_same := Practice.can_continue()
	Practice.supply(player)
	add_under_watch(PracticeBoard.new(self))
	if is_same:
		_start_wave(Practice.wave)
		return
	open_profile().tree_exited.connect(func():
		if is_inside_tree():
			_start_wave(Practice.wave))


## 하나면 앞에 세우고, 여럿이면 옆으로 벌려 세운다.
func _place_dummies() -> void:
	var count := Practice.CROWD if Practice.is_crowd else 1
	for i in count:
		var dummy := Dummy.new(wave, count == 1)
		dummy.stand(player.position + Vector2((i - (count - 1) / 2.0) * Practice.CROWD_GAP, -46.0))
		_put_enemy(dummy, dummy.position)


## 연습에서 보스를 쓰러뜨렸다. 걸린 시간만 알려 준다.
func _finish_practice() -> void:
	_is_cleared = true
	_hud.banner("보스 연습", "승리")
	await get_tree().create_timer(2.0, false).timeout
	_close_screens()
	_hud.visible = false
	_open(DeathScreen.new(make_record(), {}, "승리: %.1f초 만에 쓰러뜨렸습니다" % _boss_took))


## 개발자 모드: 운명점과 스탯 포인트, 모든 아이템을 들고 시작한다.
func _fill_dev() -> void:
	player.inventory.fate_points += Balance.DEV_POINTS
	player.stats.points = Balance.DEV_POINTS
	for item in Items.all():
		player.inventory.add(item.duplicate(true))


## 시련은 스킬 하나를 골라 들고 시작한다. joined: 다인전에서 이어 하는 판에 새로 온 사람이 고른 뒤 할 일
func _offer_gift(joined := Callable()) -> void:
	var gift := GiftPicker.new(player)
	if coop:
		coop.is_choosing_gift = true
		gift.tree_exited.connect(func():
			if is_inside_tree() and not coop.is_over:
				if joined.is_valid():
					coop.is_choosing_gift = false
					joined.call()
				else:
					coop.arrive_with_gift())
		gift.left_trial.connect(func(): # 나가기를 묻는 창이 떠 있는 동안 뒤의 카드가 넘어가지 않게 한다.
			gift.set_process_input(false)
			open_pause()
			_screens.get_child(-1).tree_exited.connect(func():
				if is_instance_valid(gift):
					gift.set_process_input(true)))
		_open(gift)
		return
	gift.tree_exited.connect(func():
		if is_inside_tree():
			_start_wave(Trials.LAST if SaveData.is_dev else 1)) # 개발자 모드의 시련은 보스전만 치른다.
	gift.left_trial.connect(func():
		get_tree().paused = false
		get_tree().change_scene_to_file.call_deferred("res://scenes/menu.tscn"))
	_open(gift)


# --- 중간 저장 ---

## 시련을 깨서 끝난 판이 아니면 저장할 수 있다.
func can_save() -> bool:
	return coop == null and not Practice.is_on() and wave > 0 and not player.dead and not _is_cleared and (_wave_running or Waves.trial == "" or wave < Trials.LAST)


## 보스전은 그 웨이브의 처음부터 다시 한다.
func save_run() -> bool:
	var data := _checkpoint if boss else RunSave.capture(self, "fight" if _wave_running else "next" if _is_card_taken else "cards")
	if _is_felling: # 세계수가 무너지는 동안에는 카드 없이 보스전으로 이어진다.
		data.phase = "start"
		data.wave = _wave_after()
	_is_saved = RunSave.write(data)
	return _is_saved


## 웨이브가 시작되고 끝날 때마다 저절로 남긴다. 나가거나 꺼져도 많아야 한 웨이브를 되돌아간다.
func _autosave() -> void:
	if coop:
		if coop.keeper and not _wave_running: # 싸우는 도중에 고른 카드는 웨이브를 마칠 때 함께 남긴다.
			coop.keeper.note()
	elif can_save():
		save_run()


## 혼자: 지금 판을 고른 칸에 남긴다. 전의 칸은 비운다.
func save_run_to(at: int) -> bool:
	return save_run() and RunSave.move(at)


func is_card_taken() -> bool:
	return _is_card_taken


## 다인전: 저장한 판을 잇는다. 판의 모습은 방장의 것(world)으로 맞추고, 캐릭터는 저마다의 것(sheet)을 쓴다.
## 처음 온 사람은 sheet가 비어 있고, 오래 빠졌던 사람과 함께 팀 평균(start)만큼은 자란 채로 시작한다.
func resume_party(world: Dictionary, sheet: Dictionary, start: Dictionary, is_raised: bool, is_down := false) -> void:
	var is_new := sheet.is_empty()
	var is_late: bool = is_new or sheet.wave < world.wave
	if not is_new:
		RunSave.restore(self, sheet)
		player.friends.clear()
		# 주운 사람이 저마다 다를 수 있으니, 바닥에 남은 경험치는 바로 받는다.
		var rest: int = orbs._orbs.reduce(func(sum, orb): return sum + orb.amount, 0)
		orbs._orbs.clear()
		if rest > 0:
			_on_xp(rest)
	else:
		elapsed = world.elapsed
	wave = world.wave
	Ember.wave = wave
	_is_newcomer = is_new or SaveData.best_wave < wave # 와 보지 못한 웨이브까지 깬 판에 들어왔다.
	_theme = world.theme
	_boss_kind = world.boss_kind
	_place = world.place
	vigil_lot = world.vigil_lot
	rush_order = world.rush
	take_mode(world.get("mode", {}))
	_prop_age = wave
	_elvenheim.tree = world.tree
	_elvenheim.is_felled = world.felled
	coop.theme = _theme
	coop.boss_kind = _boss_kind
	coop.place = _place
	var owed := 0 ## 빠진 사이에 끝난 웨이브만큼 받을 카드
	if is_late:
		if not is_new:
			owed = _earn_missed(sheet.wave)
		_catch_up(start)
		var ids := Party.now.members.keys()
		var spot: Vector2 = to_land(world.at + Vector2.from_angle(TAU * ids.find(Party.now.me()) / ids.size()) * 28.0)
		for fighter in _fighters():
			fighter.position = spot
	_scenery.mend(world.broken, world.worn)
	_show_ground()
	_camera.reset_smoothing()
	if is_raised and player.dead:
		player.rise()
	if is_down and not player.dead: # 웨이브 도중에 쓰러진 채로 나갔다.
		player.hp = 0.0
		player.dead = true
	if player.dead:
		player.hero.set_tint(Color(0.6, 0.55, 0.6))
		player.hero.rotation = PI / 2
		_hud.visible = false
		coop.lie_down()
	_hud.banner("%d번째 보스까지" % (Rush.index(wave) + 1) if Rush.is_on() else Modes.NAMES.dawn if dawn else "WAVE %d까지" % wave, "도중에 합류" if Party.now.is_late else "이어서 시작")
	_is_card_taken = is_new or sheet.phase == "next"
	if owed > 0:
		if _is_card_taken: # 나가기 전의 카드는 이미 골랐다.
			_is_card_taken = false
			_cards.clear()
			owed -= 1
		card_debt += owed
	if is_new and Waves.trial != "":
		_offer_gift(_after_card)
	else:
		(_after_card if _is_card_taken else _offer_cards).call_deferred()


## 다시 온 사람: 빠진 사이에 팀이 넘긴 웨이브의 클리어 보상을 받는다. from은 마지막으로 마친 웨이브. 골라야 할 카드의 수를 돌려준다.
func _earn_missed(from: int) -> int:
	var before: int = player.inventory.fate_points
	var owed := 0
	if Rush.is_on():
		for at in range(from + Rush.STEP, wave + 1, Rush.STEP):
			player.inventory.fate_points += Balance.WAVE_FATE_POINTS + Balance.BOSS_FATE_POINTS + Trials.extra_fate()
			if not player.dead:
				Rush.supply(player, at + Rush.STEP)
			owed += 1
	else:
		for at in range(from + 1, wave + 1):
			player.inventory.fate_points += Balance.WAVE_FATE_POINTS + (Balance.BOSS_FATE_POINTS if Waves.is_boss(at) else 0) + Trials.extra_fate()
			if (dawn == null or Waves.is_boss(at)) and not Ember.has_no_cards(at): # 새벽까지의 카드는 보스를 잡을 때와 시간이 지날 때만 나온다.
				owed += 1
	var fate: int = player.inventory.fate_points - before
	notice("놓친 웨이브 보상: " + ", ".join((["운명점 +%d" % fate] if fate > 0 else []) + (["카드 %d장" % owed] if owed > 0 else [])))
	return owed


## 팀 평균보다 모자란 만큼의 레벨과 운명점을 받는다.
func _catch_up(start: Dictionary) -> void:
	while player.stats.level < start.level:
		player.stats.add_xp(Balance.xp_to_next(player.stats.level) - player.stats.xp)
	player.inventory.fate_points += maxi(start.fate - PartySave._earned(player), 0)


func _resume(data: Dictionary) -> void:
	_is_saved = true
	RunSave.restore(self, data)
	_camera.reset_smoothing()
	_place = data.get("place", player.position)
	vigil_lot = int(data.get("vigil_lot", vigil_lot))
	_scenery.mend(data.get("broken", []), data.get("worn", {}))
	_show_ground()
	if data.phase == "start":
		_is_theme_set = true
		_start_wave(wave)
		return
	_summoned.assign(data.summoned)
	split_used = data.split_used
	if data.phase in ["cards", "next"]:
		_is_card_taken = data.phase == "next"
		(_after_card if _is_card_taken else _offer_cards).call_deferred()
		return
	to_spawn.assign(data.to_spawn)
	_spawn_timer = data.spawn_timer
	_spawn_interval = data.spawn_interval
	for saved: Dictionary in data.enemies:
		_add_enemy(saved.kind, saved.at).hp = saved.hp
	_wave_running = true
	_hud.banner("%d번째 보스" % (Rush.index(wave) + 1) if Rush.is_on() else place_text(), "이어서 시작")


## 판이 끝났으면 저장한 것도 지운다.
func _drop_save() -> void:
	if _is_saved:
		RunSave.erase()


func _process(delta: float) -> void:
	if player.dead and (coop == null or coop.is_over):
		return
	if floori(elapsed + delta) > floori(elapsed) and not RolePlay.is_on(): # RP 모드의 인물은 처음부터 다 자라 있다.
		SaveData.check_feats(false, player.stats, player.techs)
	elapsed += delta
	Vigil.step(self)
	var center := _eye().position
	_ground.follow(center)
	_city.follow(center, delta)
	_alley.follow(center, delta)
	_ruins.follow(center, delta)
	_webs.follow(center, delta)
	_neon.follow(center, delta)
	_garden.follow(center, delta)
	_holy_land.follow(center, delta)
	_elvenheim.follow(center, delta)
	_tsa_street.follow(center, delta)
	_shore.follow(center, delta)
	_update_sight(delta)
	if not player.dead:
		orbs.step(player.position + Vector2(0, -8), player.stats.pickup_range(), delta)
		drops.step(player.position + Vector2(0, -8), player.stats.pickup_range(), delta, player.inventory)
	player.office.step(delta, danger.threatens(player.position))
	var far := player.sight()
	var seen := enemies.filter(func(enemy): return not enemy.is_thing and enemy.position.distance_to(player.position) <= far)
	for enemy: Enemy in seen:
		for id in enemy.codex:
			SaveData.meet("mob", id)
		enemy.codex.clear()
	player.terra.sees_crescendo = seen.any(terra_skills.is_crescendo)
	player.terra.sees_grand = seen.any(terra_skills.is_grand)
	player.terra.step(delta, not seen.is_empty())
	player.unru.step(delta, seen, enemies)
	player.mat_gear.step(delta, enemies.any(func(enemy): return not enemy.is_thing))
	player.pilhyeon.step(delta, seen)
	player.lit = mini(seen.size(), Balance.LANTERN_MAX)
	_step_ills(delta)
	_step_repaid()
	_face_cups()
	_show_finds(delta)
	if dawn:
		dawn.step(delta)
	_offer_debt()
	if _is_guest(): # 몹은 방장이 움직인다.
		_step_as_guest(delta)
		return
	_spawn(delta)
	var enemy_delta := delta * player.office.enemy_rate()
	var dealer := boss as BossRiche
	danger.only = dealer if dealer and dealer.phase != BossRiche.Cups.NONE else null
	if danger.only == null: # 야바위의 어둠 속에서는 보이지 않는 몹이 멈춘다.
		_move_enemies(enemy_delta)
	mimic.step(enemy_delta)
	if boss:
		_step_boss(enemy_delta)
	danger.step(enemy_delta, _targets() + _helpers())
	for enemy in enemies: # 내려선 자리가 구조물 속이면 그대로 비치기 전에 밀어낸다.
		if not enemy.on_board and not enemy.is_boss and enemy is not Rival and not enemy.is_airborne() and _scenery.covers(enemy.position):
			enemy.position = _scenery.push_out(enemy.position)
	_smash_by_moving()
	stains.step(enemy_delta, _fighters())
	_puddles.step(enemy_delta, player)
	_smoke.step(enemy_delta, player)
	for fighter in _fighters():
		fighter.position = _elvenheim.to_land(_shore.to_land(fighter.position))
	if _elvenheim.visible:
		for enemy in enemies:
			enemy.position = _elvenheim.to_land(enemy.position)
	_block_steps()
	_shake_camera(delta)
	if coop:
		coop.step(delta)
	elif camp:
		camp.step(delta)
	if _wave_running and boss == null and not _is_endless() and to_spawn.is_empty() and foes_left() == 0 and (not player.dead or coop) and not (coop and coop.duel and coop.duel.holds(wave)):
		if intruder and not _elvenheim.is_felled and not _is_felling:
			if coop:
				coop.arena = _arena()
				Party.now.tell("intrude", [intruder, coop.arena])
			start_intrusion(intruder)
			return
		if coop and coop.shares():
			coop.finish_wave()
		_finish_wave()


## 필드에 살아 있는 적의 수. 유해처럼 몹이 아닌 것과, 꼬리잡기의 다른 사람은 세지 않는다.
func foes_left() -> int:
	return enemies.reduce(func(count, enemy): return count + (0 if enemy.is_thing or enemy is Rival and Waves.play == "tail" else 1), 0)


func _exit_tree() -> void:
	_end_hitstop()
	if Practice.is_on() and wave > 0:
		Practice.keep(player)
	_tree_mark.free()
	MoveSheets.prepare("")


## 게임 창을 벗어나면(다른 창으로 옮기거나 최소화하면) 멈추고, 창을 닫으면 저장한다.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		if coop == null:
			_autosave()
		elif coop.keeper: # 다인전은 웨이브 도중을 남기지 않는다.
			coop.keeper.flush()
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and coop == null and is_node_ready() and not player.dead and _screens.get_child_count() == 0:
		open_pause()


## 화면의 부품이 Tab이나 Space를 먼저 가져가지 않게 여기서 본다.
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode in QUIT_KEYS and QUIT_KEYS.all(Input.is_physical_key_pressed) and can_quit():
		get_viewport().set_input_as_handled()
		quit_life()


## 스스로 쓰러질 수 있는지. 창이 떠 있거나, 이미 끝난 판이거나, 쓰러지는 일이 없는 때(술래잡기, 싸움터에서 시작을 세는 동안)에는 안 된다.
func can_quit() -> bool:
	if player.dead or wave <= 0 or _is_cleared or _screens.get_child_count() > 0 or player.run_pace >= 0.0:
		return false
	return coop == null or not coop.is_over and (coop.duel == null or coop.duel.stage in [Duel.HUNT, Duel.FIGHT])


## 무적, 보호막, 버티는 효과와 상관없이 체력이 0이 되어 쓰러진다.
func quit_life() -> void:
	_has_quit = true
	player.give_up()
	_has_quit = false
	SaveData.do_deed("quit_life")


func _unhandled_input(event: InputEvent) -> void:
	if coop and player.dead and not coop.is_over and _screens.get_child_count() == 0 and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		open_pause()
	if coop and coop.is_watching() and _screens.get_child_count() == 0:
		for step: int in [-1, 1]:
			if event.is_action_pressed("move_left" if step < 0 else "move_right"):
				coop.turn(step)
	if player.dead or _screens.get_child_count() > 0:
		return
	if player.run_pace >= 0.0 and not event.is_action_pressed("pause"): # 술래잡기에는 스킬도 장비도 없다.
		return
	if event.is_action_pressed("profile"):
		get_viewport().set_input_as_handled()
		if owes_card():
			_offer_cards()
		else:
			open_profile()
	elif event.is_action_pressed("table"):
		get_viewport().set_input_as_handled()
		open_table()
	elif event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		open_pause()
	else:
		for key: String in ["skill_q", "skill_e", "skill_r"]:
			if event.is_action_pressed(key):
				_cast(key)
		if event.is_action_pressed("item_skill") and not (coop and coop.duel is Tail and (coop.duel as Tail).press_cut()):
			taehyeon_skills.scatter_feathers()
		if event.is_action_pressed("dash"):
			yongin_skills.dash()


## 시야: 플레이어 둘레의 원 안만 보이고, 밖은 어두워서 적이 보이지 않는다.
func _add_sight() -> void:
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sight_material.shader = preload("res://scripts/game/sight.gdshader")
	shade.material = _sight_material
	var layer := CanvasLayer.new()
	layer.layer = 0
	layer.add_child(shade)
	add_child(layer)
	# 공격 예고는 바닥에 그리고, 시야 밖에서도 보이도록 어둠 위에 한 번 더 그린다.
	_floor_view = DangerView.new(danger)
	_floor_view.z_index = -5
	add_child(_floor_view)
	_over_dark.layer = 0
	_over_dark.follow_viewport_enabled = true
	var far_view := DangerView.new(danger)
	far_view.material = _danger_material
	_danger_material.shader = preload("res://scripts/game/danger.gdshader")
	_over_dark.add_child(far_view)
	var figures := FarFigures.new(danger, enemies, summons)
	figures.material = _figure_material
	_figure_material.shader = preload("res://scripts/game/far_figures.gdshader")
	_over_dark.add_child(figures)
	_over_dark.add_child(BeastSense.new(player, enemies))
	_over_dark.add_child(SixthSense.new(self))
	add_child(_over_dark)


func _update_sight(delta: float) -> void:
	var eye := _eye()
	_sight = lerpf(_sight, eye.sight(), minf(delta * 6.0, 1.0))
	var view := get_viewport_rect().size
	var center := eye.get_global_transform_with_canvas() * Vector2(0, -10)
	for shade: ShaderMaterial in [_sight_material, _danger_material, _figure_material]:
		shade.set_shader_parameter("center", center / view)
		shade.set_shader_parameter("view", view)
		shade.set_shader_parameter("radius", _sight * Balance.BASE_ZOOM)
	player.fastest_enemy = 0.0
	var far := eye.sight()
	var is_deep := player.passive("deep_watch") > 0.0
	for enemy in enemies:
		var distance := enemy.position.distance_to(eye.position)
		if distance <= far:
			player.fastest_enemy = maxf(player.fastest_enemy, enemy.speed)
		enemy.revealed = is_deep and enemy.ill("watched") > 0.0
		enemy.modulate.a = 1.0 if enemy.always_seen or enemy.revealed else 1.0 - smoothstep(_sight - 8.0, _sight + 6.0, distance)
	effects.clear_view.step(delta)


# --- 웨이브 ---

## 웨이브에 들어가기 전에, YAME DICE가 있으면 쓸지 묻는다. 새 테마 앞에서는 테마를, 보스전 앞에서는 히든 시련의 확률을 정한다.
func _enter_wave(number: int) -> void:
	if coop and coop.camp and coop.camp.asks(number):
		coop.camp.open(number)
		return
	if ember_pot and ember_pot.asks(number):
		ember_pot.open(number)
		return
	if coop and coop.pot.asks(number, _theme, _boss_kind):
		coop.pot.open(number, Trials.hidden_for(_theme, _boss_kind))
		return
	if coop and coop.theme_pot.asks(number):
		coop.theme_pot.open(number)
		return
	if crossroad and crossroad.asks(number):
		crossroad.open(number)
		return
	if Waves.trial == "" and Waves.play == "" and coop == null:
		if Waves.starts_block(number):
			var picker := ThemePicker.new()
			picker.answered.connect(func(theme: String, leaning: String): open_block(number, theme, leaning))
			_open(picker)
			return
		if SaveData.yame_dice > 0 and Waves.is_boss(number) and Trials.hidden_for(_theme, _boss_kind) != "":
			var picker := HiddenPicker.new()
			picker.answered.connect(func(dice: int): _start_wave(number, "", dice))
			_open(picker)
			return
	_start_wave(number)


## 도달한 웨이브를 기록에 남긴다. 시련, 연속 보스전, 경쟁전은 남기지 않고, 새벽까지 같은 놀이는 따로 남긴다.
func _note_wave() -> void:
	if Modes.is_apart():
		_mark_best()
	elif Waves.trial == "" and not Rush.is_on() and not Party.is_rival():
		SaveData.reach_wave(wave)


## picked: 플레이어가 고른 테마. 비어 있으면 무작위로 정한다. dice: 히든 시련의 확률을 높이려고 쓴 YAME DICE
func _start_wave(number: int, picked := "", dice := 0) -> void:
	if coop and coop.keeper:
		coop.keeper.settle()
	if dawn and _wave_running:
		_pass_slice()
	var is_far := dawn != null and ceili(wave / float(Waves.BLOCK)) != ceili(number / float(Waves.BLOCK)) # 새벽까지는 묶음의 첫 웨이브를 건너뛰기도 한다.
	wave = number
	Ember.wave = number
	_is_stolen = false
	if not _is_newcomer:
		_note_wave()
	_is_card_taken = false
	if coop and coop.shares() and coop.is_watching(): # 쓰러진 채 이어 하는 사람은 아직 아무도 보고 있지 않다.
		watch(coop.eye())
	var is_new_theme := not _is_theme_set and (_theme.is_empty() or Waves.starts_block(wave) or Rush.is_on() or is_far)
	_is_theme_set = false
	if is_new_theme:
		var trial := Trials.find(Waves.trial)
		_theme = (picked if picked else Waves.pick_theme(_leaning, _has_ryoshu())) if trial.is_empty() else str(trial.theme)
		_boss_kind = Waves.pick_boss(_theme, slain) if trial.is_empty() else str(trial.bosses)
		if _planned_boss in Waves.THEMES[_theme].bosses:
			_boss_kind = _planned_boss
		if Practice.is_on():
			_theme = Practice.theme()
			_boss_kind = Practice.boss if Practice.boss else Waves.pick_boss(_theme)
		if Rush.is_on() and not _is_guest():
			_theme = rush_order[Rush.index(wave)][0]
			_boss_kind = rush_order[Rush.index(wave)][1]
		if _is_guest():
			_theme = coop.theme
			_boss_kind = coop.boss_kind
			_place = coop.place
		else:
			_place = camp.fire.position if camp else _eye().position
		_elvenheim.forget()
		_scenery.mend()
		_prop_age = number
		player.sienaid.start_theme(_theme == Sienaid.HOME)
		_show_ground()
		if coop:
			coop.tossed.wash_in()
		if camp:
			camp.settle()
	if _is_guest():
		intruder = coop.intruder
	elif _intruder_wave != wave:
		_intruder_wave = wave
		intruder = Waves.pick_intruder(wave, _boss_kind) if not (coop and coop.is_duel()) and not _elvenheim.is_felled else ""
	_ready_boss()
	Waves.hidden = ""
	if Waves.is_boss(wave) and Waves.trial == "":
		if coop or Waves.play != "": # 다인전의 히든 시련은 들어오기 전에 함께 정했다.
			_offer = NO_OFFER
		elif _offer.is_empty():
			_offer = Trials.hidden_for(_theme, _boss_kind) if randf() < Trials.hidden_chance(dice) else NO_OFFER
	else:
		_offer = ""
	if coop == null and not Practice.is_on():
		_checkpoint = RunSave.capture(self, "start")
		_is_saved = RunSave.write(_checkpoint)
	to_spawn = [] as Array[String] if Practice.is_on() else _roster()
	roster_size = to_spawn.size()
	if coop and coop.shares() and coop.is_host():
		coop.call_wave(number, {"theme": _theme, "boss_kind": _boss_kind, "place": _place, "arena": _arena(), "bosses": rush_order.size(), "lot": vigil_lot, "intruder": intruder, "mode": shared_mode()})
	_spawn_interval = (Dawn.slice_time() / Balance.DAWN_CROWD if dawn else Balance.SPAWN_DURATION) / maxi(to_spawn.size(), 1)
	_spawn_timer = 1.0
	_wave_running = true
	_summoned.clear()
	split_used = false
	player.floor_cap = Balance.mob_blow_cap(wave)
	player.start_wave(wave)
	if player.inventory.effect("ambush") > 0.0: # 퀴네에를 쓰고 있으면 숨은 채로 시작한다.
		unru_skills.hide_player(player.inventory.effect("ambush"))
	if _stagger_next:
		_stagger_next = false
		player.stagger()
	if coop and coop.duel:
		coop.duel.start_wave(wave)
	if coop and coop.duel and coop.duel.is_last(wave):
		coop.duel.open()
	elif Waves.is_boss(wave):
		if coop:
			Waves.hidden = coop.pot.take()
		if _offer in ["", NO_OFFER]:
			_enter_boss()
		else:
			_offer_trial()
	elif Practice.is_on():
		_place_dummies()
		_hud.banner("연습장", "허수아비는 쓰러지지 않습니다")
	elif dawn:
		if is_new_theme:
			_hud.banner(Modes.NAMES.dawn, Waves.THEMES[_theme].name)
	else:
		_hud.banner("WAVE %d" % wave, Trials.find(Waves.trial).get("name", Waves.THEMES[_theme].name) if is_new_theme else "")
	_show_embers()
	if coop and coop.keeper and coop.is_host():
		coop.keeper.plan({"wave": wave, "theme": _theme, "boss": _boss_kind, "hidden": Waves.hidden, "mode": shared_mode()})


## 규칙을 고른 뒤 그 웨이브로 마저 들어간다.
func enter_wave(number: int) -> void:
	_enter_wave(number)


## 불씨 규칙이 새로 붙었으면 카드로 잠깐 보여 준다. 이어 한 판에서는 지금까지 쌓인 것을 보여 준다.
func _show_embers() -> void:
	var now := Ember.counts()
	var fresh := now.keys().filter(func(id): return now[id] > _embers.get(id, 0))
	if not fresh.is_empty():
		_hud.show_embers(fresh if fresh.size() == 1 else [])
	_embers = now


## 고른 테마로 새 묶음을 연다. leaning은 YAME DICE를 내지 않고 고르기만 한 테마. 다인전에서는 방장만 부른다.
func open_block(number: int, theme: String, leaning := "") -> void:
	_leaning = leaning
	_start_wave(number, theme)
	_leaning = ""


## 보스의 동작 그림은 커서, 보스전이 가까운 웨이브에만 들고 있는다.
func _ready_boss() -> void:
	var is_near := Rush.is_on() or posmod(-wave, Waves.BLOCK) <= Balance.BOSS_READY_WAVES or _elvenheim.is_felled # 세계수가 부서지면 다음이 보스전이다.
	MoveSheets.prepare(intruder if intruder else _boss_kind if is_near or _own_boss else "")


func _enter_boss() -> void:
	_start_boss()
	var place := "%d / %d번째 보스" % [Rush.index(wave) + 1, rush_order.size()] if Rush.is_on() else "연습: WAVE %d의 세기" % wave if Practice.is_on() else place_text()
	_hud.banner(" & ".join(bosses().map(func(person): return person.title)), place if Waves.hidden == "" else "%s   %s" % [Trials.find(Waves.hidden).name, place])


## 보통 웨이브의 끝에 잡아 본 보스가 약해진 채로 끼어든다.
func start_intrusion(kind: String) -> void:
	_own_boss = _boss_kind
	_boss_kind = kind
	intruder = ""
	_start_boss()
	for person in bosses():
		person.max_hp *= Balance.INTRUDE_POWER
		person.hp *= Balance.INTRUDE_POWER
		person.damage *= Balance.INTRUDE_POWER
	_hud.banner(" & ".join(bosses().map(func(person): return person.title)), "보스 난입")


## 끼어든 보스가 쓰러졌으면 이번 묶음의 보스로 되돌린다.
func _end_intrusion() -> void:
	if _own_boss:
		_boss_kind = _own_boss
		_own_boss = ""
		_ready_boss()


## 이 보스전을 시련의 난이도로 치를지 묻는다.
func _offer_trial() -> void:
	var offer := TrialOffer.new(Trials.find(_offer))
	offer.answered.connect(func(is_taken: bool):
		if is_taken:
			Waves.hidden = _offer
		_enter_boss())
	_open(offer)


## 테마의 바닥을 깐다. 보스전에는 무대 안에만 있다.
func _show_ground() -> void:
	_ready_boss()
	var room := _boss_kind if board.bounds.has_area() and BossRoom.ROOMS.has(_boss_kind) else ""
	_ground.show_floor(load(BossRoom.ROOMS[room].floor if room else Waves.THEMES[_theme].ground), board.area() if board.bounds.has_area() else Rect2(), room != "")
	var is_home := room == "" or _own_boss == "" # 끼어든 보스의 방에는 원래 테마의 구조물을 치운다.
	_city.show_street(_theme == "office" and is_home, _ground.bounds)
	_alley.show_street(_theme == "china" and is_home, _ground.bounds)
	_ruins.show_street(_theme == "taedok" and is_home, _ground.bounds)
	_webs.show_web(_theme == "web" and not room, _ground.bounds)
	_boss_room.show_room(room, _ground.bounds, _elvenheim.is_felled)
	_neon.show_street(_theme == "nahia" and not room, _ground.bounds)
	_garden.show_garden(_theme == "garden" and is_home and not room, _ground.bounds)
	_holy_land.show_land(_theme == "holy_land" and not room)
	_elvenheim.show_land(_theme == Sienaid.HOME and not room, _place)
	_tsa_street.show_street(_theme == "tsa" and not room)
	danger.is_rimmed = room != "" and BossRoom.ROOMS[room].get("rimmed", false)
	_shore.show_shore(_theme == "terra" and is_home, _ground.bounds, _place)
	var streets := [_city, _alley, _ruins, _webs, _neon, _garden, _holy_land, _elvenheim, _tsa_street, _shore, _boss_room].filter(func(place): return place.visible)
	_scenery.is_told = _is_guest()
	_scenery.show(streets[0] if streets else null, _ground.bounds)
	_scenery.follow(_people_spots())
	_set_darkness(_darkness())


## 사람들이 선 자리
func _people_spots() -> Array[Vector2]:
	var spots: Array[Vector2] = [_eye().position]
	for fighter in _fighters():
		if fighter is Player:
			spots.append(fighter.position)
	return spots


## 나와 아군이 구조물의 밑동을 지나가지 못하게 한다.
func _block_steps() -> void:
	_scenery.follow(_people_spots())
	var stood := {}
	for fighter: Fighter in [player] + summons:
		var before: Vector2 = _stood.get(fighter, fighter.position)
		if fighter == player:
			fighter.position = _step_player(before)
		else:
			fighter.position = _scenery.go_round(fighter.get_instance_id(), before, fighter.position, before + before.direction_to(fighter.position) * 120.0)
		stood[fighter] = fighter.position
	_stood = stood
	var bodies: Array[Vector2] = _people_spots()
	for one: Node2D in enemies + summons:
		bodies.append(one.position)
	_scenery.veil(_eye().position, bodies, danger)


## 고속이동과 순간이동은 구조물을 넘어가고, 철제 조작(시로가네 린)은 철제 구조물 속을 지나다닌다.
func _step_player(before: Vector2) -> Vector2:
	if player.is_flying():
		return player.position
	var has_blinked := player.has_blinked
	player.has_blinked = false
	var is_iron := _is_iron_hand()
	if is_iron:
		_is_in_iron = _scenery.covers(player.position)
	elif _is_in_iron: # 철 속에 있다가 별이 봉인되면, 갇히지 않게 걸어 나올 때까지 둔다.
		_is_in_iron = _scenery.covers(player.position)
		is_iron = _is_in_iron
	if has_blinked:
		return _scenery.push_out(player.position, is_iron)
	if player.dash_velocity != Vector2.ZERO:
		return _scenery.march(before, player.position, is_iron)
	_scenery.forget(player.get_instance_id())
	return _scenery.slide(before, player.position, is_iron)


## from에서 way로 달릴 때 구조물에 막히지 않고 갈 수 있는 만큼
func clear_way(from: Vector2, way: Vector2) -> Vector2:
	return way.normalized() * minf(way.length(), (_scenery.march(from, from + way, _is_iron_hand()) - from).dot(way.normalized()))


## 그 자리에서 가장 가까운, 사람이 설 수 있는 자리
func stand_at(at: Vector2) -> Vector2:
	return _scenery.push_out(_on_ground(at, 4.0), _is_iron_hand())


func _is_iron_hand() -> bool:
	return player.passive("iron_control") > 0.0


func _land_player(at: Vector2) -> Vector2:
	at = _on_ground(at, 4.0)
	if player.is_flying():
		return at
	var is_iron := _is_iron_hand() or _is_in_iron
	return _scenery.march(player.position, at, is_iron) if player.dash_velocity != Vector2.ZERO else _scenery.push_out(at, is_iron)


## 플레이어의 돌진을 따라가는 아군도 구조물 앞에서 멈춘다. 그러지 않으면 한 프레임씩 속을 드나들며 떨린다.
func _land_ally(at: Vector2, ally: Summon) -> Vector2:
	at = _on_ground(at, 4.0)
	return _scenery.march(ally.position, at) if player.dash_velocity != Vector2.ZERO and not player.is_flying() else _scenery.push_out(at)


## 플레이어가 돌진으로 at까지 가는 동안 구조물에 막히면 미끄러진 자리
func _glide_player(at: Vector2) -> Vector2:
	if player.is_flying():
		return _on_ground(at, 4.0)
	return _glide(player, at, _is_iron_hand() or _is_in_iron)


## 플레이어의 돌진을 따라가는 아군도 구조물을 타고 미끄러진다.
func _glide_ally(at: Vector2, ally: Summon) -> Vector2:
	return _on_ground(at, 4.0) if player.is_flying() else _glide(ally, at, false)


func _glide(fighter: Fighter, at: Vector2, is_iron: bool) -> Vector2:
	var way := player.dash_velocity.normalized()
	at = _scenery.glide(fighter.get_instance_id(), fighter.position, _on_ground(at, 4.0), way, fighter.facing, is_iron)
	at = _scenery.push_out(_on_ground(at, 4.0), is_iron)
	_stood[fighter] = at # 모서리를 돌아온 길은 이미 살폈다. 다시 곧은 길로 살피면 모서리에 걸린다.
	return at


func _spawn(delta: float) -> void:
	if to_spawn.is_empty() and _is_endless() and _wave_running:
		to_spawn = _roster()
	if to_spawn.is_empty():
		return
	_spawn_timer -= delta
	while _spawn_timer <= 0.0 and not to_spawn.is_empty() and enemies.size() < _most_alive():
		_spawn_timer += _spawn_interval
		var enemy := _add_enemy(to_spawn.pop_back(), _edge_position())
		if enemy is ElfMob:
			_drop_elf(enemy)
	_spawn_timer = maxf(_spawn_timer, 0.0)


func _add_enemy(kind: String, at: Vector2) -> Enemy:
	var enemy := make_enemy(kind, at)
	if coop:
		var ratio := coop.mob_hp_scale()
		enemy.hp *= ratio
		enemy.max_hp *= ratio
		enemy.damage *= coop.harm_scale(Balance.PARTY_MOB_DAMAGE)
	if crossroad:
		crossroad.temper(enemy)
	if enemy is Piece:
		enemy.enter(board, board.nearest_free(at), _near_player(at))
	_put_enemy(enemy, enemy.position if enemy is Piece else at)
	return enemy


## 몹을 만들기만 하고 필드에 놓지는 않는다.
func make_enemy(kind: String, at: Vector2) -> Enemy:
	var enemy: Enemy
	match kind:
		Waves.DOG: enemy = Dog.new(wave)
		"knight": enemy = Knight.new(wave)
		"bishop": enemy = Bishop.new(wave)
		"rook": enemy = Rook.new(wave)
		"sword", "spear", "hammer": enemy = Pawn.new(kind, wave)
		"rat", "dart", "lamp", "jiangshi", "lion", "chief": enemy = _alley_mob(kind)
		"pup", "wolf", "watcher", RuinMob.HATCHED: enemy = _ruin_mob(kind)
		"blade", "legs", "arms": enemy = _web_mob(kind)
		"rush", "flyer", "brute", "regen": enemy = _nahia_mob(kind)
		"ayao", "hopper", "inky", "curled", "giant": enemy = _ayao_mob(kind)
		"pilgrim", "censer", "lancer", "bellman", "templar": enemy = _holy_mob(kind)
		"elf_blade", "elf_archer", "elf_spirit", "high_blade", "high_archer", "high_spirit": enemy = _elf_mob(kind)
		"shi_5", "shi_4", "shi_3", "shi_2": enemy = _shi_mob(kind)
		"dieci_6_fist", "dieci_6_key", "dieci_5_fist", "dieci_5_key", "dieci_4_fist", "dieci_4_key", "dieci_3_fist", "dieci_3_key", "dieci_2_fist", "dieci_2_key": enemy = _dieci_mob(kind)
		_: enemy = _seaborn(kind)
	enemy.codex = ["%s_%s" % [enemy.look, kind] if enemy is NahiaMob else kind.trim_suffix("_hatched")]
	enemy.kind_id = kind
	enemy.is_huge = kind in Balance.HUGE_MOBS
	enemy.haste = Balance.late_haste(wave)
	if Trials.active() != "":
		Trials.toughen(enemy, wave)
	elif _theme in ["chess", "office"]:
		enemy.damage *= Balance.CHESS_DAMAGE
	var first := Balance.first_theme(_theme, wave)
	enemy.hp *= first.get("hp", 1.0)
	enemy.max_hp *= first.get("hp", 1.0)
	enemy.damage *= first.get("damage", 1.0)
	Ember.toughen(enemy)
	if enemy is Seaborn:
		enemy.codex.append(enemy.family)
	enemy.position = at
	enemy.noted.connect(func(text): effects.number(enemy.position + Vector2(0, -26), text, UiKit.CREAM, 0.9, 24))
	if _theme == "office": # 검은 몸이 어두운 거리에 묻히지 않게 한다.
		enemy.show_outline()
		if enemy is Piece:
			enemy.walks = true
	return enemy


func _alley_mob(kind: String) -> AlleyMob:
	var enemy := AlleyMob.new(kind, wave)
	enemy.others = enemies
	enemy.burst.connect(func(at: Vector2):
		effects.wave(at + Vector2(0, -8), AlleyMob.LAMP_RADIUS, UiKit.GOLD)
		effects.shatter(at + Vector2(0, -18)))
	return enemy


func _ruin_mob(kind: String) -> RuinMob:
	var enemy := RuinMob.new(kind, wave)
	enemy.others = enemies
	enemy.played.connect(func(sheet, at, angle, size): effects.play(sheet, at, angle, size))
	# 몹들이 움직이는 도중에 목록이 바뀌지 않게 한 박자 늦게 놓는다.
	enemy.hatched.connect(_hatch, CONNECT_DEFERRED)
	enemy.laid.connect(func(at: Vector2):
		if enemy in enemies:
			var egg := WatcherEgg.new(enemy, wave)
			egg.hatched.connect(_hatch, CONNECT_DEFERRED)
			if coop:
				coop.toughen(egg, coop.mob_hp_scale())
			_put_enemy(egg, at), CONNECT_DEFERRED)
	return enemy


func _web_mob(kind: String) -> WebMob:
	var enemy := WebMob.new(kind, wave)
	enemy.played.connect(func(sheet, at, angle, size): effects.play(sheet, at, angle, size))
	return enemy


## 생김새는 이 묶음의 끝에 나올 보스를 따른다.
func _nahia_mob(kind: String) -> NahiaMob:
	var enemy := NahiaMob.new(kind, NahiaMob.look_for(_boss_kind), wave)
	enemy.played.connect(func(sheet, at, angle, size): effects.play(sheet, at, angle, size))
	return enemy


func _ayao_mob(kind: String) -> AyaoMob:
	var enemy := AyaoMob.new(kind, wave)
	enemy.others = enemies
	enemy.played.connect(func(sheet, at, angle, size): effects.play(sheet, at, angle, size))
	enemy.spilled.connect(spill.bind("ink"))
	return enemy


func _holy_mob(kind: String) -> HolyMob:
	var enemy := HolyMob.new(kind, wave)
	enemy.player = player
	enemy.played.connect(func(sheet, at, angle, size): effects.play(sheet, at, angle, size))
	enemy.smoked.connect(spill.bind("smoke"))
	return enemy


func _elf_mob(kind: String) -> ElfMob:
	var enemy := ElfMob.new(kind, wave)
	enemy.played.connect(func(sheet, at, angle, size): effects.play(sheet, at, angle, size))
	return enemy


func _shi_mob(kind: String) -> ShiMob:
	var enemy := ShiMob.new(kind, wave)
	enemy.played.connect(func(sheet, at, angle, size): effects.play(sheet, at, angle, size))
	return enemy


func _dieci_mob(kind: String) -> DieciMob:
	var enemy := DieciMob.new(kind, wave)
	enemy.played.connect(func(sheet, at, angle, size):
		if sheet in DieciMob.ON_FLOOR:
			effects.play_behind(sheet, at, size)
		else:
			effects.play(sheet, at, angle, size))
	return enemy


## 엘프가 세계수에서 플레이어 근처로 뛰어내린다.
func _drop_elf(elf: ElfMob) -> void:
	elf.position = _elvenheim.landing(_middle())
	elf.fall_from(_elvenheim.branch(elf.position))


## 어둠파수꾼의 알에서 땅강아쥐가 나온다.
func _hatch(at: Vector2) -> void:
	effects.shatter(at + Vector2(0, -8))
	for i in Balance.EGG_PUPS:
		_add_enemy(RuinMob.HATCHED, at + Vector2(14.0 if i % 2 == 0 else -14.0, 4))


func _seaborn(kind: String) -> Seaborn:
	var enemy := Seaborn.new(kind, wave)
	enemy.stains = stains
	enemy.fighters = _targets
	enemy.left_behind.connect(func(family: String, at: Vector2):
		var remains := Remains.new(family)
		remains.others = enemies
		_put_enemy(remains, at), CONNECT_DEFERRED)
	return enemy


func _put_enemy(enemy: Enemy, at: Vector2) -> void:
	if _is_guest() and enemy.net_id == 0: # 방장이 알린 몹만 놓는다.
		enemy.queue_free()
		return
	enemy.danger = danger
	enemy.position = at
	if not enemy.is_boss:
		enemy.blow_cap = player.floor_cap
	enemies.append(enemy)
	_actors.add_child(enemy)


## 살아 있는 우리 편 모두
func _fighters() -> Array[Fighter]:
	var fighters: Array[Fighter] = [player]
	fighters.append_array(summons)
	return fighters


## 적이 노리지는 않지만 공격에는 맞는, 내가 부른 이들
func _helpers() -> Array[Fighter]:
	var list: Array[Fighter] = []
	if sienaid_skills.partner():
		list.append(sienaid_skills.partner())
	list.append_array(callisto_skills.dolls())
	list.append_array(eloise_skills.dragons())
	return list


## 내가 부른 이가 하나도 서 있지 않은지
func _is_alone() -> bool:
	return _helpers().is_empty() and player.allies.all(func(ally): return ally.dead)


## 적이 노릴 수 있는 모두. 다인전에서는 다른 사람도 들어간다. 쓰러진 사람은 빼지만, 첫 자리는 늘 이쪽 플레이어다.
func _targets() -> Array[Fighter]:
	var fighters := _fighters()
	if coop and coop.shares():
		for other: Player in coop.standing():
			fighters.append(other)
			fighters.append_array(other.allies)
	if camp and not _is_guest() and boss == null:
		fighters.append(camp.fire)
	return fighters


## 서 있는 사람 가운데 아무나 한 명
func _someone() -> Player:
	if coop == null or not coop.shares():
		return player
	var people: Array = coop.standing()
	if not player.dead:
		people.append(player)
	return player if people.is_empty() else people.pick_random()


## at에 가장 가까운, 서 있는 사람
func _near_player(at: Vector2) -> Player:
	var nearest := player
	if coop and coop.shares():
		for other: Player in _stood_people if _is_hunting else coop.standing():
			if nearest.dead or other.position.distance_squared_to(at) < nearest.position.distance_squared_to(at):
				nearest = other
	return nearest


func _view_radius() -> float:
	return get_viewport_rect().size.length() / 2.0 / Balance.BASE_ZOOM


## 화면 바로 바깥의 무작위 위치
func _edge_position() -> Vector2:
	return _middle() + Vector2.from_angle(randf() * TAU) * (_view_radius() + 20.0)


## 몹이 모여드는 자리
func _middle() -> Vector2:
	return camp.fire.position if camp else _someone().position


## 그 몹이 다가가는 자리
func _goal_of(enemy: Enemy) -> Vector2:
	return _prey_of(enemy).position if camp and boss == null else _near_player(enemy.position).position


func _move_enemies(delta: float) -> void:
	# 너무 멀어진 적은 화면 근처로 옮겨 웨이브가 늘어지지 않게 한다.
	var limit := _view_radius() * 1.6
	_begin_hunt()
	var stood := enemies.map(func(enemy): return enemy.position)
	var walkers := enemies.duplicate()
	var rushes := enemies.map(func(enemy): return enemy.charge_way()) # 돌진이 끝나는 프레임에도 달려온 방향을 안다.
	for thing in enemies.filter(func(enemy): return enemy.gone):
		danger.clear(thing)
		enemies.erase(thing)
		thing.queue_free()
	var bites: Array[Array] = [] # 제어를 잃은 몹들이 이번에 문 것
	for enemy in enemies:
		if enemy is Rival: # 그 사람이 스스로 움직인다.
			continue
		if enemy.is_gulped():
			danger.clear(enemy)
			enemy.tick_puppet(delta)
			continue
		if enemy.is_held("panic") and enemy.can_flee():
			enemy.flee(_near_player(enemy.position).position, delta)
			continue
		if (enemy.is_held("no_control") or enemy.is_held("puppet")) and not enemy.is_boss:
			var prey := _nearest_prey(enemy)
			if enemy.betray(prey, delta):
				bites.append([enemy, prey])
			continue
		if (enemy.is_held("no_core") or enemy.is_held("locked")) and not enemy.is_boss:
			enemy.shuffle_to(_nearest_fighter(enemy.position), delta)
			continue
		enemy.chase(_prey_of(enemy), delta)
		if player.dead and coop == null:
			_is_hunting = false
			return
		if boss == null and not enemy.is_thing and enemy.position.distance_to(_goal_of(enemy)) > limit:
			danger.clear(enemy)
			if enemy is Piece:
				var edge := _edge_position()
				enemy.enter(board, board.nearest_free(edge), _near_player(edge))
			elif enemy is ElfMob:
				_drop_elf(enemy)
			else:
				enemy.position = _edge_position()
	for bite in bites:
		if bite[0] in enemies and bite[1] in enemies:
			effects.play("incision", bite[1].position + Vector2(0, -9), bite[0].position.angle_to_point(bite[1].position), 0.7)
			extra_hit(bite[1], Piece.dice(1, bite[0].damage) * Balance.BETRAY_POWER, Rei.PINK)
	var reached := walkers.map(func(enemy): return enemy.position) # 밀려나기 전에 스스로 간 자리
	# 몹끼리, 그리고 우리 편과 겹치지 않게 밀어낸다. 체스 기물은 제 칸에 선다.
	var dogs := enemies.filter(func(enemy): return enemy is Dog or enemy is Seaborn or enemy is AlleyMob or enemy is WebMob or enemy is NahiaMob or enemy is AyaoMob or enemy is HolyMob or enemy is ElfMob or enemy is DieciMob or enemy is ShiMob and not enemy.is_unseen() or enemy is RuinMob and not enemy.is_buried)
	_spread(dogs.filter(func(dog): return not dog.is_airborne()), minf(delta * 12.0, 0.5)) # 뛰어오른 몹은 밀려도 제 길로 돌아와 떨린다.
	var people := _targets().filter(func(fighter): return not fighter.dead or coop == null)
	for dog: Enemy in dogs:
		for fighter: Fighter in people:
			dog.keep_off(fighter)
	for i in walkers.size():
		var one: Enemy = walkers[i]
		if one.on_board or one.is_boss or one.gone or one is Rival: # 기물은 막힌 칸에 서지 않는다.
			continue
		_block_enemy(one, stood[i], _goal_of(one), rushes[i], reached[i])
	_is_hunting = false


## 몹마다 되풀이해 찾지 않게, 노릴 수 있는 사람들을 한 번만 모아 둔다.
func _begin_hunt() -> void:
	_is_hunting = false
	_reds = _red_ones()
	_hunted.clear()
	_stood_people = coop.standing() if coop else []
	if coop and coop.shares():
		for other: Player in _stood_people:
			if not other.is_hidden():
				_hunted.append(other)
			_hunted.append_array(other.allies)
	_is_hunting = true


## 몹이 before에서 지금 자리로 오는 동안 구조물에 막히게 한다. goal은 뒤쫓는 상대의 자리, rush는 돌진하던 방향, reached는 돌진으로 간 자리
func _block_enemy(one: Enemy, before: Vector2, goal: Vector2, rush := Vector2.ZERO, reached := Vector2.ZERO) -> void:
	if one.is_airborne():
		_scenery.forget(one.get_instance_id())
	elif rush != Vector2.ZERO and before.distance_to(one.position) <= Scenery.JUMP:
		if (one.position - before).dot(rush) <= 0.0: # 사람에게 밀려도 뒷걸음치며 떨지 않는다.
			one.position = before
		one.position = _scenery.glide(one.get_instance_id(), before, one.position, rush, goal - before)
		one.veer(one.position - reached)
		if reached != before and one.position.distance_to(before) < 0.01: # 갈 곳이 없으면 떨지 않게 그 자리에서 멈춘다.
			one.bump()
	elif one.knockback != Vector2.ZERO or before.direction_to(one.position).dot(before.direction_to(goal)) <= (-0.7 if _scenery.is_rounding(one.get_instance_id()) else 0.0): # 물러날 때는 돌아가지 않는다. 돌아가다 옆의 몹에게 밀린 것은 물러나는 것이 아니다.
		_scenery.forget(one.get_instance_id())
		one.position = _scenery.slide(before, one.position)
	else:
		var way := before.direction_to(one.position)
		if way.dot(before.direction_to(goal)) < 0.9: # 둘레를 도는 몹은 상대가 아니라 도는 쪽을 보고 모서리를 고른다. 그러지 않으면 모서리에서 오락가락한다.
			goal = before + way * 120.0
		one.position = _scenery.go_round(one.get_instance_id(), before, one.position, goal)


## 참가자: 방장에게 들은 goal로 따라가는 몹이 구조물의 모서리를 질러가지 않게 한다. 구조물 위를 뛰어넘는 중이면 그대로 둔다.
func trail(enemy: Enemy, to: Vector2, goal: Vector2) -> Vector2:
	if enemy.on_board or _scenery.covers(enemy.position) or goal.distance_to(_scenery.push_out(goal)) > 1.5: # 받은 자리는 반올림되어 면을 조금 넘기도 한다.
		return to
	return _scenery.glide(enemy.get_instance_id(), enemy.position, to, goal - enemy.position)


## 방장: 참가자가 구조물을 때렸다.
func wear_prop(age: int, name: Vector3i, amount: float, by_iron: bool) -> void:
	if age == _prop_age:
		_scenery.wear(name, amount, by_iron)


## 참가자: 방장이 구조물이 다친 양을 알려 주었다.
func settle_prop(age: int, name: Vector3i, total: float) -> void:
	if age == _prop_age:
		_scenery.settle(name, total)


## 유적 탐사: 내가 부순 구조물에서 아이템이 나올 수 있다. 참가자는 방금 때린 것이면 자기가 부순 것으로 친다.
func _on_crushed(name: Vector3i) -> void:
	var is_mine: bool = Time.get_ticks_msec() - _struck_props.get(name, -PROP_MEMORY) < PROP_MEMORY if _is_guest() else _is_my_strike
	_struck_props.erase(name)
	if is_mine and not player.dead:
		var at := Vector2(name.x, name.y)
		for item in player.riche.dig():
			drops.drop(at + Vector2(0, 8), item)


## 적의 공격이 떨어진 자리의 구조물도 다친다. 다인전에서는 방장이 정한다.
func _smash_by_enemy(owner: Enemy, is_hit: Callable) -> void:
	if not _is_guest():
		_scenery.strike(is_hit, func(): return owner.damage, owner is BossRin or owner is RinDouble)


## 보스가 휘두르는, 움직이는 자리에 닿은 구조물도 다친다.
func _smash_by_moving() -> void:
	for hand in danger.moving:
		if boss and not hand.warned:
			_smash_by_enemy(boss, func(at): return hand.shape.has(at) if hand.shape else hand.center.distance_to(at) <= hand.radius)


## 구조물이 부서지고 다친 상태. 저장한다.
func prop_state() -> Dictionary:
	return {"broken": _scenery.broken.keys(), "worn": _scenery.worn_out.duplicate()}


## 겹친 몹들을 서로 밀어낸다. 몸보다 조금 큰 칸으로 나눠, 가까운 것끼리만 본다.
func _spread(dogs: Array, strength: float) -> void:
	const NEXT: Array[Vector2i] = [Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)]
	var width := 2.0 * Enemy.RADIUS
	var cells := {}
	for dog: Enemy in dogs:
		var cell := Vector2i((dog.position / width).floor())
		if cells.has(cell):
			cells[cell].append(dog)
		else:
			cells[cell] = [dog]
	for cell: Vector2i in cells:
		var here: Array = cells[cell]
		for way in NEXT:
			if not cells.has(cell + way):
				continue
			var near: Array = cells[cell + way]
			for i in here.size():
				var a: Enemy = here[i]
				for j in range(i + 1 if way == Vector2i.ZERO else 0, near.size()):
					var b: Enemy = near[j]
					var gap := b.position - a.position
					var d2 := gap.length_squared()
					if d2 < width * width and d2 > 0.001:
						var d := sqrt(d2)
						var push := gap / d * (width - d) * strength
						a.position -= push
						b.position += push


## 그 적이 이번에 노릴 우리 편. 도발에 걸렸으면 건 사람만 노린다.
func _prey_of(enemy: Enemy) -> Fighter:
	if (enemy.ills.taunt > 0.0 or player.anastasia.heat >= 0.0) and not player.is_hidden() and not player.dead:
		return player
	if coop:
		for id: int in enemy.grips:
			if enemy.is_gripped(id, "taunt") and coop.others.has(id) and not coop.others[id].dead and not coop.others[id].is_hidden():
				return coop.others[id]
		for mate: RemotePlayer in coop.others.values(): # 심장을 겨누는 사람을 먼저 노린다.
			if mate.has_flag("aiming") and not mate.dead and not mate.is_hidden():
				return mate
	if enemy.quarry_left > 0.0 and is_instance_valid(enemy.quarry) and not enemy.quarry.dead and not enemy.quarry.is_hidden():
		return enemy.quarry
	if camp == null or boss:
		return _nearest_fighter(enemy.position)
	if enemy.lure < Balance.CAMP_LURE and not _red_ones().is_empty():
		return _nearest_fighter(enemy.position)
	return camp.prey(enemy.position, _nearest_fighter(enemy.position, false))


## 제어를 잃은 몹이 노릴 다른 몹
func _nearest_prey(hunter: Enemy) -> Enemy:
	var nearest: Enemy = null
	for enemy in enemies:
		if enemy == hunter or enemy.is_thing or enemy.is_boss:
			continue
		if nearest == null or enemy.position.distance_squared_to(hunter.position) < nearest.position.distance_squared_to(hunter.position):
			nearest = enemy
	return nearest


## sees_red가 거짓이면 피로 물든 자도 다른 사람과 똑같이 본다.
func _nearest_fighter(at: Vector2, sees_red := true) -> Fighter:
	var red := _reds.filter(func(one): return not one.dead) if _is_hunting and not _reds.is_empty() else [] if _is_hunting else _red_ones() # 피로 물든 자
	if sees_red and not red.is_empty():
		return red.reduce(func(a, b): return a if a.position.distance_squared_to(at) <= b.position.distance_squared_to(at) else b)
	var nearest: Fighter = unru_skills.decoy if player.is_hidden() else player # 숨으면 숨은 자리를 뒤쫓는다.
	if player.passive("mab_hermit") > 0.0 and not summons.is_empty(): # 은둔 생활: 나보다 아군을 먼저 노린다.
		nearest = summons[0]
	for ally in summons:
		if ally.position.distance_squared_to(at) < nearest.position.distance_squared_to(at):
			nearest = ally
	if coop == null or not coop.shares():
		return nearest
	if not _is_hunting:
		_begin_hunt()
		_is_hunting = false
	var is_seen := nearest is Summon or not player.dead and not player.is_hidden()
	for fighter in _hunted:
		if not is_seen or fighter.position.distance_squared_to(at) < nearest.position.distance_squared_to(at):
			nearest = fighter
			is_seen = true
	return nearest


## 피로 물든 자를 열어 적이 가장 먼저 노리는 사람들
func _red_ones() -> Array[Player]:
	var list: Array[Player] = [player]
	if coop and coop.shares():
		list.append_array(coop.standing())
	return list.filter(func(person): return person.sila.draws_eyes())


func _finish_wave() -> void:
	_wave_running = false
	stains.clear()
	_puddles.clear()
	_smoke.clear()
	for thing in enemies.filter(func(enemy): return enemy.is_thing):
		thing.gone = true
	for ally in summons:
		ally.calm()
	if Practice.is_on():
		_finish_practice()
		return
	if not player.dead:
		Sfx.play("clear")
	var raised := player.finish_wave(wave)
	if not player.dead:
		player.heal_all(Balance.WAVE_HEAL + player.stats.perk("rest") + player.inventory.effect("rest"))
	if not raised.is_empty():
		_hud.notice(", ".join(raised.map(func(stat): return "%s +%d" % [PlayerStats.NAMES[stat], Balance.FIRST_WAVE_RAISE])))
	if camp:
		camp.finish_wave()
	if Waves.trial != "" and wave >= Trials.LAST:
		_clear_trial()
		return
	if Rush.is_on():
		_finish_rush()
		return
	_is_newcomer = false
	_note_wave()
	if crossroad and wave >= Balance.FORK_LAST:
		_clear_mode("승리: 마지막 길까지 지나왔습니다")
		return
	if wave == Waves.BLOCK and not Modes.is_apart() and not Party.is_rival():
		SaveData.do_deed("wave_10")
	var fate := Balance.WAVE_FATE_POINTS + (Balance.BOSS_FATE_POINTS if Waves.is_boss(wave) else 0)
	var extra := Trials.extra_fate()
	player.inventory.fate_points += fate + extra
	if Waves.trial == "" and dawn == null and wave % Balance.DICE_WAVES == 0 and not Party.is_rival():
		_win_dice()
	_hud.banner("보스 클리어" if dawn else "WAVE %d 클리어" % wave, ("" if player.inventory.is_fateless else "운명점 +%d" % fate + (" +%d" % extra if extra > 0 else "")) + ("   YAME DICE +%d" % _dice_won if _dice_won > 0 else ""))
	_dice_won = 0
	_cards = Cards.draw(Ember.cards()).map(func(card): return card.id)
	_autosave()
	await get_tree().create_timer(1.4, false).timeout
	if player.dead and coop == null:
		return
	_offer_cards()


## 연속 보스전: 보스 하나를 넘겼다. 다음 보스 앞에서 건너뛴 웨이브의 몫을 받고 카드를 고른다.
func _finish_rush() -> void:
	var beaten := Rush.index(wave) + 1
	SaveData.reach_rush(beaten)
	if beaten >= rush_order.size():
		_clear_rush()
		return
	player.inventory.fate_points += Balance.WAVE_FATE_POINTS + Balance.BOSS_FATE_POINTS + Trials.extra_fate()
	if not player.dead:
		Rush.supply(player, wave + Rush.STEP, _stagger_next)
	_hud.banner("%d번째 보스 클리어" % beaten, "남은 보스 %d" % (rush_order.size() - beaten))
	_cards = Cards.draw(Ember.cards()).map(func(card): return card.id)
	_autosave()
	await get_tree().create_timer(1.4, false).timeout
	if not player.dead or coop:
		_offer_cards()


## 깨 본 보스를 모두 다시 쓰러뜨렸다.
func _clear_rush() -> void:
	_is_cleared = true
	_drop_save()
	_hud.banner("연속 보스전", "클리어")
	if coop:
		coop.keeper.drop()
		coop.finish_run()
	await get_tree().create_timer(2.0, false).timeout
	_close_screens()
	_hud.visible = false
	if coop:
		coop.tell_tally()
	_open(DeathScreen.new(make_record(), {}, "승리: 보스 %d번을 모두 넘겼습니다" % rush_order.size(), coop))


func _win_dice() -> void:
	SaveData.add_dice()
	_dice_won += 1


func _offer_cards() -> void:
	var is_inviting := false ## 방장이 친구를 부르던 중인지
	if coop:
		if coop.is_over:
			return
		is_inviting = _screens.get_children().any(func(screen): return screen is PauseScreen and screen.is_inviting())
		_close_screens()
		if coop.duel is Tail and (coop.duel as Tail).is_out(Party.now.me()) or coop.camp and coop.camp.is_out(Party.now.me()): # 탈락한 사람은 고르지 않고 지켜본다.
			_next_wave()
			return
	if Ember.has_no_cards(wave):
		_cards.clear()
		_is_card_taken = true
		_autosave()
		_after_card()
		return
	if _cards.is_empty(): # 카드를 적어 두지 않던 때에 저장한 판
		_cards = Cards.draw(Ember.cards()).map(func(card): return card.id)
	var cards := CardScreen.new(_cards, player.techs.passive("adventure") > 0.0 and not player.office.adventure_used, wave, player.stats)
	cards.adventured.connect(func(): player.office.adventure_used = true)
	cards.dealt.connect(func(ids):
		_cards = ids
		_autosave())
	cards.chosen.connect(_on_card)
	_open(cards)
	if is_inviting:
		var invite := InviteScreen.new()
		cards.set_process_unhandled_key_input(false) # 코드를 적는 동안 뒤의 카드가 골라지지 않게 한다.
		invite.tree_exited.connect(func():
			if is_instance_valid(cards):
				cards.set_process_unhandled_key_input(true))
		_open(invite)


## 이천혜의 스킨을 입고 바다 위에서 시련을 깼으면 업적을 이룬다.
func _check_sea_trial() -> void:
	if Skins.base(player.hero.skin()) == Cheonhye.ID and (_fell_at_sea or cheonhye_skills.is_sea(player.position)):
		SaveData.do_deed("trial_sea")


## 아르가네스의 스킨을 입고 살카즈(유키노, 실라)나 발렌치나, 베르나, 아냐스타샤의 시련을 깼으면 업적을 이룬다.
func _check_war_trial(id: String) -> void:
	if Skins.base(player.hero.skin()) == "arganess" and id in ["study", "liberation", "rude", "overcome", "regret"]:
		SaveData.do_deed("war_hero")


## 아냐스타샤의 스킨을 입고 극복의 시련이나 무례의 시련을 깼으면 업적을 이룬다.
func _check_sober_trial(id: String) -> void:
	if Skins.base(player.hero.skin()) == Anastasia.ID and id in ["overcome", "rude"]:
		SaveData.do_deed("sober_day")


## 체스조각의 스킨을 입고 자유의 시련을 깼으면 업적을 이룬다. 폰은 하나만 입어도 셋을 함께 이룬다.
func _check_free_trial(id: String) -> void:
	if id != "freedom":
		return
	match Skins.base(player.hero.skin()):
		"sword", "spear", "hammer":
			SaveData.do_deed("free_sword")
			SaveData.do_deed("free_spear")
			SaveData.do_deed("free_hammer")
		"knight": SaveData.do_deed("free_knight")
		"bishop": SaveData.do_deed("free_bishop")
		"rook": SaveData.do_deed("free_rook")


## 용인::조감의 스킨을 입고 용기의 시련을 깼으면 업적을 이룬다.
func _check_brave_trial(id: String) -> void:
	if Skins.base(player.hero.skin()) == Yongin.ID and id == "courage":
		SaveData.do_deed("beat_fear")


## 시련을 끝까지 깼다. 보상은 저장 파일에 쌓인다.
func _clear_trial() -> void:
	var trial := Trials.find(Waves.trial)
	_is_cleared = true
	SaveData.add_trial(trial.id, Trials.level())
	_check_sea_trial()
	_check_war_trial(trial.id)
	_check_sober_trial(trial.id)
	_check_free_trial(trial.id)
	_check_brave_trial(trial.id)
	_drop_save()
	_hud.banner(Trials.title(trial), "클리어")
	if coop:
		coop.keeper.drop()
		coop.finish_run()
	await get_tree().create_timer(2.0, false).timeout
	_close_screens()
	_hud.visible = false
	if coop:
		coop.tell_tally()
	_open(DeathScreen.new(make_record(), trial, "", coop))


func _on_card(card: Dictionary) -> void:
	player.change_stats(player.stats.add_card.bind(card))
	if camp and card.id in ["hp", "rest"]:
		camp.give(card.id)
	if card_debt > 0: # 쌓인 카드가 남았다.
		card_debt -= 1
		_cards.clear()
		if not _wave_running:
			_offer_cards()
		elif coop == null and card_debt <= 0 and player.stats.can_invest():
			open_profile()
		return
	_is_card_taken = true
	_autosave()
	_after_card()


func _after_card() -> void:
	if player.stats.can_invest():
		open_profile().tree_exited.connect(_next_wave)
	else:
		_next_wave()


func _next_wave() -> void:
	if not is_inside_tree():
		return
	if coop and coop.shares():
		_autosave() # 카드를 고른 뒤에 투자한 스탯까지 남긴다.
		coop.ready_next()
	else:
		_enter_wave(_wave_after())


## 다음 웨이브. 세계수가 부서졌으면 바로 보스전이다.
func _wave_after() -> int:
	if Rush.is_on():
		return wave + Rush.STEP
	if dawn and (not _elvenheim.is_felled or Waves.is_boss(wave)):
		return dawn.wave_now(wave)
	if not _elvenheim.is_felled or Waves.is_boss(wave) or Waves.play == "traitor": # 배신자 놀이는 보스 없이 끝난다.
		return wave + 1
	var boss_wave := ceili(wave / float(Waves.BLOCK)) * Waves.BLOCK
	return mini(boss_wave, Duel.last()) if coop and coop.is_duel() else boss_wave # 경쟁전은 마지막 웨이브를 넘지 않는다.


# --- 보스전 ---

## 플레이어가 선 곳 둘레의 8×8칸이 무대가 된다. 밖으로는 나갈 수 없다.
func _start_boss() -> void:
	_boss_began = elapsed
	board.bounds = coop.arena if _is_guest() else _arena()
	if coop:
		_gather_in()
	player.seonghyeon.on_boss()
	_show_ground()
	_settle_in()
	for id in _boss_kind.split("+"):
		SaveData.meet("boss", id)
		if id == Yoru.ID and Skins.base(player.hero.skin()) == BossYoru.ARAYA_SKIN:
			SaveData.do_deed("saikai")
	if _boss_kind == "queen":
		_start_queen()
	else:
		_start_office_boss()
	if crossroad:
		for person in bosses():
			crossroad.temper(person)
	_emotes.meet(_boss_kind)
	# 무대 위쪽 끝에 선 보스를 잠깐 올려다본다.
	var look := create_tween().set_trans(Tween.TRANS_SINE)
	look.tween_property(_camera, "position:y", -80.0, 0.4)
	look.tween_property(_camera, "position:y", -12.0, 0.5).set_delay(1.3)


## 함께하는 사람 가운데 료슈의 스킨을 입은 사람이 있는지
func _has_ryoshu() -> bool:
	return player.people().any(func(person): return Skins.base(person.hero.skin()) == BossYoru.ARAYA_SKIN)


## 선 곳 둘레의 무대
func _arena() -> Rect2i:
	if camp: # 불이 싸움에 걸리적거리지 않게 구석에 둔다.
		return Rect2i(Board.cell_of(camp.fire.position) - Vector2i(0, Board.ARENA.y - 1), Board.ARENA)
	return Rect2i(Board.cell_of(_eye().position) - Vector2i(4, 1), Board.ARENA)


## 다인전: 무대에서 멀리 있던 사람은 안으로 옮긴다. 모두가 한 자리에 겹치지 않게 옆으로 벌려 선다.
func _gather_in() -> void:
	var area := board.area()
	for fighter in _fighters():
		if not area.has_point(fighter.position):
			var ids: Array = Party.now.members.keys()
			fighter.position = area.position + area.size * Vector2(0.5, 0.4) + Vector2(ids.find(Party.now.me()) * 36.0 - 54.0, 20.0)


## 무대 밖이나 벽 앞의 구조물 속에 있던 나와 아군을 안쪽의 빈 자리에 세운다.
## 지난 프레임의 자리도 잊는다. 그 자리가 무대 밖이면, 구조물에 막힐 때마다 밖으로 되돌아가 가장자리에 낀다.
func _settle_in() -> void:
	_keep_inside()
	for fighter in _fighters():
		fighter.position = _scenery.push_out(fighter.position, fighter == player and _is_iron_hand())
	_stood.clear()


## 싸움터 밖으로 나가지 못한다.
func _keep_inside() -> void:
	var area := board.area().grow(-4)
	for fighter in _fighters():
		fighter.position = fighter.position.clamp(area.position, area.end)


## 지금 싸우는 보스의 이름(id, 둘이 함께면 +로 이은 것). 보스전이 아니면 빈 문자열
func fought() -> String:
	return _boss_kind if board.bounds.has_area() and boss else ""


## 지금 싸우는 보스들. 둘이 함께 나오면 두 명이다.
func bosses() -> Array[Boss]:
	var list: Array[Boss] = []
	if duo:
		list.assign(duo.members)
	elif boss:
		list.append(boss)
	return list


func _start_office_boss() -> void:
	var people: Array[OfficeBoss] = []
	for id in _boss_kind.split("+"):
		people.append(OfficeBoss.create(id, wave))
	for person in people:
		person.setup(player, effects, board.area())
		person.stains = stains
	duo = Duo.new(people)
	duo.stand()
	boss = people[0]
	for i in people.size():
		people[i].net_id = BossLink.FIRST_ID + i if coop else 0
	for person in people:
		if person is BossSienaid and _elvenheim.is_felled:
			person.forbid_rise()
		_put_enemy(person, person.position)
		person.noted.connect(func(text): _note_at(person, text, -56.0))
		person.noted.connect(func(text): tally.hear(person, text, elapsed))
		person.fallen.connect(func(_player_hit: bool): _on_person_fallen(person), CONNECT_DEFERRED)
		if person is BossGayeomae:
			person.eggs_laid.connect(func(spots: Array[Vector2]):
				enemies.erase(person)
				for spot in spots:
					var egg := Egg.new(wave)
					if coop:
						coop.toughen(egg, coop.scale_for(Balance.PARTY_BOSS_HP))
					_put_enemy(egg, spot))
		if person is BossDamyeon:
			person.closing.connect(_close_dusk)
			person.opened.connect(func():
				flash(Color("ffd860"), 0.3, 0.3)
				shake(6.0))
			person.shaken.connect(shake)
		if person is BossRuen:
			person.shaken.connect(shake)
		if person is BossValentina: # 베끼지는 않고, 빗나간 공격만 알려 준다.
			person.shaken.connect(shake)
			person.mimic = mimic
			mimic.start(false)
			if not _is_guest(): # 다른 사람이 빗맞힌 것은 Coop이 방장에게 알린다.
				mimic.missed.connect(person.on_missed)
		if person is BossSeolui:
			person.shaken.connect(shake)
			person.flashed.connect(flash)
		if person is BossSeonghyeon:
			person.shaken.connect(shake)
		if person is BossTaehyeon:
			person.shaken.connect(shake)
			person.flashed.connect(flash)
			person.pooled.connect(func(pool: Node2D): add_child(pool))
		if person is BossRin:
			person.shaken.connect(shake)
			person.flashed.connect(flash)
			person.called.connect(func(thing: Enemy, at: Vector2): _put_enemy(thing, at), CONNECT_DEFERRED)
		if person is BossRei:
			person.shaken.connect(shake)
			person.flashed.connect(flash)
		if person is WernaPair:
			person.shaken.connect(shake)
			person.flashed.connect(flash)
		if person is BossLuna:
			person.shaken.connect(shake)
			person.flashed.connect(flash)
		if person is BossWerna: # 몹들이 움직이는 도중에 목록이 바뀌지 않게 한 박자 늦게 부른다.
			person.called.connect(func(spots: Array[Vector2]):
				if person in enemies:
					for at in spots:
						var mob := _add_enemy("ayao", at)
						mob.is_spawn = true
						person.patients.append(mob), CONNECT_DEFERRED)
		if person is BossVector: # 위와 같다.
			person.called.connect(func(spots: Array[Vector2]):
				if person in enemies:
					for at in spots:
						person.follow(_add_enemy("rush", at)), CONNECT_DEFERRED)
		if person is BossSienaid:
			_hud.add_child(person.scale_view)
		if person is BossDo:
			person.vanished.connect(func(): enemies.erase(person))
			person.returned.connect(func(): enemies.append(person))
		if person is BossMable:
			person.shaken.connect(shake)
		if person is BossSiren:
			person.shaken.connect(shake)
		if person is BossMatthias:
			person.shaken.connect(shake)
		if person is BossRiche:
			person.shaken.connect(shake)
			person.walled = board.is_walled
			_over_dark.add_child(RicheCups.new(person, player, coop))
			person.vanished.connect(func(): enemies.erase(person))
			person.returned.connect(func(): if person not in enemies: enemies.append(person))
		if person is BossCallisto:
			person.shaken.connect(shake)
			person.flashed.connect(flash)
			person.called.connect(func(thing: Enemy, at: Vector2): # 몹들이 움직이는 도중에 목록이 바뀌지 않게 한 박자 늦게 세운다.
				if person in enemies:
					_put_enemy(thing, at)
					(thing as CalStatue).played.connect(func(sheet, spot, angle, size): effects.play(sheet, spot, angle, size, false, false, BossCallisto.TINT)), CONNECT_DEFERRED)
			person.made.connect(func(kinds: Array, spots: Array):
				if person in enemies:
					for i in kinds.size():
						var mob := _add_enemy(kinds[i], spots[i])
						mob.is_spawn = true
						person.dolls.append(mob), CONNECT_DEFERRED)
		if person is BossCheonhye:
			person.shaken.connect(shake)
			person.flashed.connect(flash)
			person.vanished.connect(func(): enemies.erase(person))
			person.returned.connect(func(): if person not in enemies: enemies.append(person))
		if person is BossTimje:
			person.shaken.connect(shake)
			person.strayed.connect(_on_strayed.bind(person), CONNECT_DEFERRED) # 몹들이 움직이는 도중에 목록이 바뀌지 않게 한 박자 늦게 다친다.
		if person is BossAnastasia:
			person.shaken.connect(shake)
			danger.struck.connect(person.on_mob_struck)
		if person is BossYongin:
			person.shaken.connect(shake)
		if person is BossSisya:
			person.shaken.connect(shake)
			person.vanished.connect(func(): enemies.erase(person))
			person.returned.connect(func(): if person not in enemies: enemies.append(person))
		if person is BossEloise:
			person.shaken.connect(shake)
			person.called.connect(func(thing: EloiseDragonFoe, at: Vector2): # 몹들이 움직이는 도중에 목록이 바뀌지 않게 한 박자 늦게 놓는다.
				if person not in enemies:
					thing.queue_free()
					return
				_put_enemy(thing, at)
				thing.blow_cap = person.blow_cap
				thing.shaken.connect(shake)
				thing.played.connect(func(sheet, spot, angle, size): effects.play(sheet, spot, angle, size)), CONNECT_DEFERRED)
		if person is BossShinwoo:
			person.shaken.connect(shake)
		if person is BossYoru:
			person.shaken.connect(shake)
		if person is BossRemiel:
			person.shaken.connect(shake)
			person.walled = board.is_walled
		if person is BossSila: # 몹들이 움직이는 도중에 목록이 바뀌지 않게 한 박자 늦게 놓는다.
			person.shaken.connect(shake)
			person.splashed.connect(_blood_veil.splash)
			person.fallen.connect(func(_player_hit: bool): _blood_veil.wipe())
			person.called.connect(func(thing: Enemy, at: Vector2):
				if person in enemies:
					_put_enemy(thing, at), CONNECT_DEFERRED)
		if person is BossPilhyeon:
			person.shaken.connect(shake)
			person.posted.connect(_hud.post_note)
			person.called.connect(func(thing: Enemy, at: Vector2):
				if coop and thing is TaleTv:
					coop.toughen(thing, coop.scale_for(Balance.PARTY_BOSS_HP))
				_put_enemy(thing, at), CONNECT_DEFERRED)
			person.darkened.connect(func(time: float): flash(PilhyeonSkills.DARK, time, 0.8))
		if person is BossUnru:
			mimic.start()
			if not _is_guest():
				mimic.copied.connect(person.learn)
				mimic.missed.connect(person.punish)
			person.vanished.connect(func(): enemies.erase(person))
			person.returned.connect(func(): enemies.append(person))
	if coop:
		var all: Array[Boss] = []
		all.assign(people)
		coop.meet(all)


func _start_queen() -> void:
	player.facing_queen = true
	player.office.pill_ready = true
	var queen := Queen.new(wave, board, player, _call_children)
	queen.kind_id = "queen"
	boss = queen
	boss.danger = danger
	_actors.add_child(boss)
	_throne = Sprite2D.new()
	_throne.texture = load("res://assets/sprites/queen_throne.png")
	_throne.position = board.area().position + Vector2(board.area().size.x / 2.0, 14.0 - _throne.texture.get_height() / 2.0)
	_throne.z_index = -1
	add_child(_throne)
	queen.charge_broken.connect(_on_charge_broken)
	queen.descended.connect(_on_descend)
	queen.flipping.connect(func():
		enemies.erase(boss)
		_note_at(boss, "받아들일 수 없는"))
	queen.last_warning.connect(func():
		_level_board()
		_tilting = create_tween()
		_tilting.tween_property(self, "_tilt", 1.0, Queen.LAST_WARNING * (Trials.boss("tempo") if Trials.active() != "" else Balance.boss_tempo(wave))))
	queen.noted.connect(func(text): _note_at(queen, text, -90.0))
	queen.noted.connect(func(text): tally.hear(queen, text, elapsed))
	queen.fallen.connect(func(_player_hit: bool): _on_explosion(player in queen.crushed)) # 다인전의 퀸은 다른 사람을 노리고 있을 수 있다.
	if coop:
		coop.meet([queen] as Array[Boss])


func _step_boss(delta: float) -> void:
	if coop:
		coop.link.aim()
	if duo:
		duo.step(delta, not enemies.any(func(enemy): return enemy is Egg))
	else:
		boss.step(delta, enemies.is_empty())
	_keep_inside()


## 플레이어에게서 떨어진 빈칸마다 하나씩 내보낸다.
func _call_children(kinds: Array[String]) -> void:
	var cells := board.cells().filter(func(cell): return Board.distance(cell, Board.cell_of(player.position)) >= 3)
	cells.shuffle()
	for i in kinds.size():
		effects.wave(Board.center(cells[i]), 22.0, Color("efe6d6"))
		_add_enemy(kinds[i], Board.center(cells[i]))


func _on_charge_broken() -> void:
	_shake = 4.0
	effects.draw_apart(effects.shatter.bind(_throne.position + Vector2(0, 40)))
	_note_at(_throne, "기물 %d" % (boss as Queen).charges, 60.0)


func _on_descend() -> void:
	var throne := _throne
	var tween := create_tween()
	tween.tween_property(throne, "modulate:a", 0.0, 0.5)
	tween.tween_callback(throne.queue_free)
	_shake = 6.0
	effects.draw_apart(effects.wave.bind(boss.position, 60.0, Color("efe6d6")))
	enemies.append(boss)
	_note_at(boss, "흐트러짐", -90.0)


## 기울던 판을 바로 세운다. 다른 사람의 화면에서는 폭발 소식이 기울기가 끝나기 전에 올 수 있어, 기울이던 것부터 멈춘다.
func _level_board() -> void:
	if _tilting:
		_tilting.kill()
		_tilting = null
	_tilt = 0.0


## 판이 뒤집히고 퀸도 그 폭발에 쓰러진다.
func _on_explosion(player_hit: bool) -> void:
	_shake = 10.0
	var flip := BoardFlip.new(board.area())
	flip.slammed.connect(func(): _shake = 12.0)
	_over_dark.add_child(flip)
	var queen := boss
	effects.draw_apart(func():
		for i in 6:
			effects.wave(queen.position + Vector2(randf_range(-60, 60), randf_range(-80, 20)), randf_range(30, 70), Color("ffb066")))
	_on_boss_fallen(player_hit)


## 함께 싸우던 한 명이 쓰러졌다. 남은 사람이 있으면 싸움이 이어진다.
func _on_person_fallen(person: OfficeBoss) -> void:
	if duo == null or person not in duo.members:
		return
	if duo.members.size() < 2:
		_on_boss_fallen()
		return
	if coop:
		coop.tell_down(person, false)
	kills += 1
	enemies.erase(person)
	effects.draw_apart(func():
		person.fall()
		effects.wave(person.position, 60.0, Color("ffb066")))
	person.queue_free()
	_shake = maxf(_shake, 6.0)
	if _is_guest(): # 남은 사람이 어떻게 달라지는지는 방장이 알려 준다.
		duo.members.erase(person)
	else:
		duo.leave(person)
	boss = duo.members[0]


## 보스가 쓰러졌다. 무대를 치우고 아이템을 떨어뜨린다.
func _on_boss_fallen(player_hit := false) -> void:
	if boss == null:
		return
	var body := boss
	_fell_at_sea = cheonhye_skills.is_sea(player.position)
	if coop and coop.is_host():
		coop.raise_all()
		if body is Queen:
			coop.tell_down(body, true, body.crushed)
		else:
			coop.tell_down(body, true)
	boss = null
	duo = null
	_level_board()
	stains.clear()
	mimic.stop()
	player.facing_queen = false
	enemies.erase(body)
	effects.draw_apart(func():
		body.fall()
		effects.wave(body.position, 60.0, Color("ffb066")))
	body.queue_free()
	if coop:
		coop.part()
	_shake = maxf(_shake, 8.0)
	board.bounds = Rect2i()
	var kind := _boss_kind
	var is_intruder := _own_boss != ""
	_end_intrusion()
	_show_ground()
	if coop:
		coop.tossed.wash_in()
	if body is BossRiche:
		player.riche.win_back()
	if player.dead:
		return
	_stagger_next = player_hit
	kills += 1
	_boss_took = elapsed - _boss_began
	player.yongin.on_boss(kind)
	if not Party.is_rival():
		for id in kind.split("+"):
			SaveData.add_win(id)
			if not is_intruder and Waves.play == "" and Waves.trial == "":
				SaveData.keep_time(id, _boss_took, wave, player.hero.skin(), coop != null)
		if body is Queen:
			Feats.free_queen(player.hero.skin())
	if Practice.is_on():
		return
	var is_queen := body is Queen
	_drop_boss_xp(body.position, (Balance.INTRUDE_POWER if is_intruder else 1.0) * (1.0 + (Feats.gift("queen_xp") / 100.0 if is_queen else 0.0)))
	if is_queen and Feats.gift("queen_fate") > 0 and not player.inventory.is_fateless:
		player.inventory.fate_points += Feats.gift("queen_fate")
		note("퀸 처치: 운명점 +%d" % Feats.gift("queen_fate"))
	var theme := Waves.theme_of(kind) if is_intruder else _theme
	var loot := Items.roll_boss(theme, wave, Waves.hidden != "", _is_stolen)
	if is_intruder:
		loot.resize(1)
	if _is_stolen:
		note("유물 도벽!", Riche.LIGHT)
	_is_stolen = false
	if Waves.hidden != "": # 보통 플레이에서 뜬 시련도 시련이다.
		_win_dice()
		_check_sea_trial()
		_check_war_trial(Waves.hidden)
		_check_brave_trial(Waves.hidden)
		_check_sober_trial(Waves.hidden)
	Waves.hidden = ""
	_offer = ""
	var found: Array[Dictionary] = []
	for item in loot:
		found.append_array(player.cheonhye.twist(item, theme))
	for i in found.size():
		drops.drop(body.position + Vector2((i - (found.size() - 1) / 2.0) * 26.0, 0), found[i])


## 온통 바다인 곳인지: 테라기담 1 테마와 세이렌::유키노의 보스방
func is_sea_place() -> bool:
	return _theme == "terra" or _boss_kind == "siren_yukino" and board.bounds.has_area()


## 보스의 경험치는 여러 구슬로 흩어진다.
func _drop_boss_xp(at: Vector2, part_of := 1.0) -> void:
	var left := roundi(Balance.boss_xp(wave) * part_of)
	for i in Balance.BOSS_ORBS:
		var part := ceili(left / float(Balance.BOSS_ORBS - i))
		left -= part
		if part > 0:
			orbs.drop(at + Vector2.from_angle(TAU * i / Balance.BOSS_ORBS) * randf_range(12.0, 30.0), part)
	orbs.gather()


func _note_at(node: Node2D, text: String, up := -40.0) -> void:
	effects.number(node.position + Vector2(0, up), text, UiKit.GOLD, 1.4)


## 보스전에서는 판이 조금 비쳐 보이도록 덜 어둡게 한다.
func _darkness() -> float:
	var dark := 0.95 if boss == null and not board.bounds.has_area() else 0.7
	return dark - (Balance.DAWN_BRIGHT * dawn.light() if dawn else 0.0)


## 세게 맞는 순간 잠깐 멈칫한다. 여럿이 함께 하는 동안에는 내 캐릭터의 동작만 멈칫한다.
func hitstop(time: float) -> void:
	if coop: # 함께 할 때에는 남의 화면까지 멈출 수 없어 내 동작만 멈칫한다.
		player.hero.freeze(time)
	if coop or _is_stopped:
		return
	_is_stopped = true
	Engine.time_scale = Balance.HITSTOP_PACE
	await get_tree().create_timer(time, true, false, true).timeout
	_end_hitstop()


func _end_hitstop() -> void:
	if _is_stopped:
		_is_stopped = false
		Engine.time_scale = 1.0


func shake(power: float) -> void:
	_shake = maxf(_shake, power)


## 만상서고의 티끌: 화면 가장자리부터 time초에 걸쳐 어두워졌다가 걷힌다.
func _close_dusk(time: float) -> void:
	var sheet := ColorRect.new()
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sheet.material = ShaderMaterial.new()
	sheet.material.shader = preload("res://scripts/game/dusk.gdshader")
	sheet.material.set_shader_parameter("depth", 0.0)
	var layer := CanvasLayer.new()
	layer.layer = 0
	layer.add_child(sheet)
	add_child(layer)
	var tween := layer.create_tween()
	tween.tween_property(sheet, "material:shader_parameter/depth", 1.0, time).from(0.0)
	tween.tween_property(sheet, "material:shader_parameter/depth", 0.0, 0.35)
	tween.tween_callback(layer.queue_free)


## 화면 전체가 잠깐 그 색으로 물든다. depth는 가장 진할 때의 불투명도.
func flash(color: Color, time: float, depth: float) -> void:
	var sheet := ColorRect.new()
	sheet.color = Color(color, depth)
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var layer := CanvasLayer.new()
	layer.layer = 0
	layer.add_child(sheet)
	add_child(layer)
	var tween := layer.create_tween()
	tween.tween_property(sheet, "color:a", 0.0, time)
	tween.tween_callback(layer.queue_free)


## 가방에서 넘친 아이템이 조금 떨어진 곳에 쏟아진다.
func scatter_item(item: Dictionary) -> void:
	var thief := boss as BossRiche
	var at := player.position
	if thief: # 저절로 딸려 오지 않을 만큼 먼 자리를 고른다.
		for spot: Vector2 in thief.scatter(player.position, 3):
			at = spot if spot.distance_to(player.position) > at.distance_to(player.position) else at
	drops.drop(at, item, true)
	note("넘침: " + item.name, Riche.LIGHT)


## 바닥에 떨어진 내 아이템을 보스 리케에게 알린다. 다인전에서 던진 것은 방장이 알린다.
func _show_finds(delta: float) -> void:
	var thief := boss as BossRiche
	if thief == null:
		_find = Vector2.INF
		return
	_find_wait -= delta
	if _find_wait > 0.0:
		return
	_find_wait = 0.15
	var at := drops.nearest(thief.position, thief.can_reach)
	if coop and coop.is_host():
		var thrown: Vector2 = coop.tossed.nearest(thief.position, thief.can_reach)
		if thrown != Vector2.INF and (at == Vector2.INF or thrown.distance_to(thief.position) < at.distance_to(thief.position)):
			at = thrown
	if at != _find:
		_find = at
		ask(thief, "riche_sees", [at])


## 보스 리케가 at의 아이템을 주웠다.
func lose_drop(at: Vector2) -> void:
	var item := drops.take(at)
	if not item.is_empty():
		player.riche.keep(item)
	elif coop and coop.is_host():
		item = coop.tossed.take(at)
	_find = Vector2.INF
	if not item.is_empty() and boss is BossRiche:
		ask(boss, "riche_got", [item.get("id", "")])


## 열쇠 구멍 야바위 동안에는 구멍이 모두 보이도록 가운데를 비춘다.
func _face_cups() -> void:
	var dealer := boss as BossRiche
	var is_dealt := dealer != null and dealer.phase != BossRiche.Cups.NONE
	if is_dealt:
		_camera.position = dealer.middle - (_camera.get_parent() as Node2D).position
	elif _was_dealt:
		_camera.position = Vector2(0, -12)
	_was_dealt = is_dealt


func _shake_camera(delta: float) -> void:
	_shake = move_toward(_shake, 0.0, 14.0 * delta)
	var power := _shake + _tilt * 2.0
	_camera.offset = Vector2(randf_range(-power, power), randf_range(-power, power)).round()
	_camera.rotation = _tilt * 0.07 * sin(elapsed * 7.0)


# --- 전투 ---

func _on_attack(fighter: Fighter) -> void:
	if fighter == player and player.terra.domain_left > 0.0:
		return
	var strike := player.strike()
	if fighter == player:
		player.timje.on_cast()
		if strike != Techs.BASIC:
			player.jagong.on_cast()
		player.anastasia.on_cast()
		player.sisya.on_cast(strike, "attack")
	swing(fighter)
	if fighter == player:
		player.pilhyeon.on_strike(strike)
		taehyeon_skills.on_strike(strike)
		siren_skills.on_strike(strike)
	if fighter == player and player.strike() != Techs.BASIC:
		player.office.on_skill()
		if player.passive("leap") > 0.0 and randf() < Balance.LEAP_CHANCE:
			player.leap()
			note("자유분방")
		_try_repeat()


## 지금 고른 SPACE 공격을 한 번 한다.
func swing(fighter: Fighter) -> void:
	var outer := [tally.casting] # 여러 번 베는 사이에는 바깥에서 쓰던 스킬의 이름으로 돌려 둔다.
	tally.casting = Tally.title_of(player.strike()) if fighter == player else ""
	await _swing(fighter, outer)
	tally.casting = outer[0]


func _swing(fighter: Fighter, outer: Array) -> void:
	var strike := player.strike()
	if strike == "srn_flow":
		if fighter == player:
			_flow()
			return
		strike = "srn_cut" # 아군은 흘려내지 않고 벤다.
	if strike == "remi_harpoon" and fighter == player and remiel_skills.recall():
		player.hero.act(strike)
		player.skill_strikes += 1
		player.matthias.on_cast(strike)
		player.unru.on_space_hit()
		_after_space()
		return
	var data: Dictionary = Techs.STRIKES[strike]
	var is_bang := strike == "bang"
	if is_bang and fighter == player and not player.ceres.can_fire():
		return
	var is_holy := is_bang and fighter == player and player.ceres.is_holy
	var is_primed := is_bang and fighter == player and player.ceres.is_primed
	var pose := "" # 플레이어가 하는 동작
	var held := 0.0 # 관통샷을 겨눈 시간
	var arm := player.yongin.take_arm() if fighter == player and strike == "yj_sword" else "" # 형태변환
	if fighter == player:
		pose = arm if arm != "" else SkinMoves.pick(player.hero.costume, "holy_bang" if is_holy else strike)
		player.hero.act(pose)
		_watch(strike, data, COPY_STRIKE, true)
	var move := mimic.current()
	var is_skill := strike != Techs.BASIC
	var blow := _blow(data) if fighter == player else {"bleed": data.get("bleed", 0.0), "rupture": data.get("rupture", 0.0), "sink": data.has("sink"), "burn": data.get("burn", 0.0), "scorch": data.get("scorch", 0), "owner": data.get("owner", ""), "magic": _is_magic(data)}
	blow.from = strike
	var direction := fighter.facing
	var reach := fighter.stats.attack_range()
	var is_long := false # 인연의 검의 5번째 SPACE 스킬
	var power := 1.0
	var stat_mult := 1.0
	var amp := 0.0 # 명흔 오리지늄 아츠 증폭기가 주사위 값에 더하는 값
	var hits: int = data.get("hits", 1)
	var is_heavy := false # 질량부여
	var power_up := 1.0 # 나이프 뽑기
	var is_drawn := false # 검 뽑기
	var forms := {} # 육합검: 적 -> 맞은 초식의 수
	if fighter == player:
		player.ready_leech()
		player.yongin.ready(strike)
		player.terra.on_cast(data.get("owner", ""), is_skill)
		if is_skill:
			player.matthias.on_cast(strike)
			player.unru.on_cast()
			player.damyeon.on_cast()
			power_up = player.sisya.flair(strike) * player.pilhyeon.draw_knife() * player.mable.ready_blow(strike)
			is_drawn = player.seolui.on_strike(strike)
			player.taehyeon.ready_drink()
		if is_bang:
			player.ceres.spend(1)
		if strike == "soul":
			hits += player.terra.spend_souls(data.sides.size() - 1)
		if data.has("step"):
			player.dash(direction * data.step, 0.08)
		stat_mult += player.strike_gear("space_stat")
		stat_mult *= player.remiel.take_slot(strike)
		if "마력" in data.dice:
			amp = player.stats.total("mag") * player.strike_gear("mag_dice") * player.stats.strike_mult(strike)
		amp += player.strike_gear("dice_plus") * player.stats.strike_mult(strike)
		if player.strike_gear("rush") > 0.0:
			player.rush = player.strike_gear("rush")
			player.rush_left = Balance.RUSH_TIME
		if strike == "tj_magi":
			timje_skills.slip()
		if strike == "coward":
			player.haste_left = Balance.COWARD_SPEED_TIME
		if strike == Anastasia.SHOT:
			held = player.anastasia.take_hold()
			reach *= Anastasia.stretch(held)
			power_up *= player.anastasia.steady(held)
		if is_skill:
			player.skill_strikes += 1
			reach *= (1.0 + player.strike_gear("reach")) * player.seolui.reach() * player.office.reach() * player.terra.blade_reach(data.get("owner", "")) * player.taehyeon.reach(strike) * player.mable.blow_reach * player.shinwoo.reach(strike)
			if data.get("owner", "") == Sila.ID:
				reach *= player.sila.reach()
			if strike == "good_faith":
				reach *= 1.0 + player.inventory.effect("bell_reach")
			is_long = player.strike_gear("long_whip") > 0.0 and player.skill_strikes % Balance.LONG_WHIP_EVERY == 0
			if is_long:
				reach *= Balance.LONG_WHIP_REACH
	var lag := anastasia_skills.lag(pose)
	for i in hits:
		if i > 0 or lag > 0.0:
			mimic.finish()
			var name := tally.casting
			tally.casting = outer[0]
			outer[0] = ""
			await get_tree().create_timer(Balance.HIT_GAP if i > 0 else lag, false).timeout
			tally.casting = name
			mimic.resume(move)
			if not is_inside_tree() or not is_instance_valid(fighter) or fighter.dead:
				return
		var origin := fighter.position + Vector2(0, -9)
		if fighter == player and is_skill and player.pilhyeon.tale == "door" and not player.is_flaming:
			var door := pilhyeon_skills.open_door()
			if not door.is_empty():
				origin = door.at
				direction = door.way
				if i == 0:
					reach *= Balance.DOOR_REACH
		var form: String = data.forms[i] if data.has("forms") else strike
		var safe_spot := RuenArms.safe_spot(fighter.position) if arm == "chain" else origin
		if arm != "":
			yongin_skills.draw_arm(arm, safe_spot, direction, reach)
		elif strike in Siren.FORMS:
			siren_skills.draw_strike(strike, origin, direction, reach, fighter != player)
		elif strike == "sila_hwa":
			sila_skills.draw_strike(origin, direction, reach, fighter != player)
		elif not is_bang and strike not in Eloise.SHOTS and strike not in Shinwoo.SPACES and strike != Anastasia.SHOT and lag <= 0.0 and not (fighter == player and player.is_flaming): # 뿜는 불줄기는 FlameJet이 그린다.
			effects.strike(form, origin, direction, reach, fighter != player, i)
		is_skill_out = fighter == player and is_skill
		is_mine_out = fighter == player
		_smashing = strike
		var targets := targets_in(func(at: Vector2): return _in_reach(form, at - origin, direction, reach)) if arm == "" else yongin_skills.reached(arm, origin, direction, reach, safe_spot)
		_smashing = ""
		is_skill_out = true
		is_mine_out = true
		if fighter != player and data.has("targets"):
			targets = _first_hit(targets, origin, data.targets)
		if i == 0 and fighter == player:
			if targets.is_empty() and is_skill and player.passive("no_guard") > 0.0:
				targets.append_array(terra_skills.closest(1)) # 노 가드: 빗나가지 않는다.
			if data.has("targets"):
				targets = _first_hit(targets, origin, data.targets + (1 if is_holy else 0))
			_add_quake(targets)
			power = player.strike_power(targets.size()) * power_up
			if arm != "":
				power *= Yongin.arm_power(arm) / data.mult
			if is_holy:
				power *= player.ceres.holy_power()
			if is_skill and player.skill_strikes % Balance.FIFTH_STRIKE == 0:
				power *= 1.0 + player.strike_gear("fifth_strike")
			if strike == "ray" and not targets.is_empty() and player.passive("mass") > 0.0 and damyeon_skills.pay_mass():
				is_heavy = true
				power *= 1.0 + player.passive("mass")
			power *= player.damyeon.needle(targets.size())
			if player.is_flaming:
				power *= Balance.FLAME_POWER
				blow.scorch = Balance.FLAME_SCORCH
		if is_bang:
			ceres_skills.trace(origin, origin + direction * reach * data.reach * Balance.THRUST_REACH if targets.is_empty() else targets[-1].position + Vector2(0, -9), is_holy, fighter != player)
		if strike in Eloise.SHOTS:
			eloise_skills.draw_shot(strike, origin, direction, reach * data.reach * Balance.THRUST_REACH, targets, fighter != player)
		elif strike in Shinwoo.SPACES:
			shinwoo_skills.draw_strike(strike, origin, direction, reach, targets, fighter != player)
		elif strike == Anastasia.SHOT:
			anastasia_skills.draw_shot(fighter, direction, reach * data.reach * Balance.THRUST_REACH, targets, held)
		elif lag > 0.0:
			anastasia_skills.land_basic(pose, targets, direction)
		var struck: Array[Enemy] = [] # 단검술에 맞은 적
		var best := 0.0 # 성검발현의 회복은 가장 큰 피해 하나로 정한다.
		if strike == "soul" and i > 0 and fighter == player:
			player.terra.next_hit()
		for enemy in targets:
			var damage := (fighter.stats.roll_strike(strike, stat_mult, i) + amp) * power # 맞는 적마다 주사위를 따로 굴린다.
			if fighter == player and player.shinwoo.rolls_twice(strike): # 혼돈 15
				damage = maxf(damage, (fighter.stats.roll_strike(strike, stat_mult, i) + amp) * power)
			if data.has("first") and enemy == targets[0]: # 관통샷: 첫 적은 더 다친다.
				damage *= 1.0 + data.first
			var push: Vector2 = direction * (420.0 if is_heavy else Balance.FLAME_PUSH if fighter == player and player.is_flaming and player.passive("vile") > 0.0 else data.get("push", 170.0))
			if data.has("taunt"):
				enemy.ills.taunt = Balance.TAUNT_TIME
			if is_bang:
				ceres_skills.spark(enemy.position + Vector2(0, -9), is_holy, fighter != player)
			if fighter == player:
				if is_primed:
					damage += ceres_skills.sparkle_damage(enemy, is_holy) * power
				if strike == "twin_blades" and i == 1:
					damage *= player.rei.second_cut(enemy)
				var before := enemy.hp
				var was_bleeding := enemy.ill("bleed") > 0.0
				_player_hit(enemy, damage, push, blow)
				best = maxf(best, enemy.lost(before))
				if strike == "sie_light":
					player.sienaid.on_blade(enemy.lost(before))
				if enemy.hp < before:
					struck.append(enemy)
					if is_skill and player.vector.wets(strike):
						enemy.ills.wet = Balance.WET_TIME
				if is_bang:
					ceres_skills.on_bang(enemy, is_holy, is_primed)
					player.ceres.is_primed = false
				if player.strike_gear("ring") > 0.0:
					terra_skills.ring(enemy, enemy.lost(before), data.owner)
				if player.strike_gear("echo") > 0.0:
					ruen_skills.echo(enemy, enemy.lost(before) * player.strike_gear("echo"))
				if is_long:
					skills.pull(enemy)
				if is_skill:
					pilhyeon_skills.on_space_hit(enemy)
					player.taehyeon.drink(enemy, enemy.lost(before), was_bleeding)
					if strike == "yukhap":
						player.seolui.on_yukhap()
						forms[enemy] = forms.get(enemy, 0) + 1
					if is_drawn and i == 0:
						seolui_skills.engrave(enemy, 1)
					if forms.get(enemy, 0) >= hits:
						seolui_skills.engrave(enemy, 1)
				if is_heavy and enemy in enemies:
					enemy.ills.heavy = Balance.MASS_TIME
				if i == 0 and is_skill and enemy in enemies:
					skills.mark(enemy)
			elif not _is_dodged(enemy):
				# 여럿이 함께 때려도 숫자가 겹치지 않도록 아군의 숫자는 옆으로 흩어 놓는다.
				_striker = fighter
				_land_blow(enemy, damage * (player.terra.ally_power(fighter) + player.callisto.ally_power()) * (1.0 + player.sienaid.power()) * (1.0 + player.eloise.power()), push, blow, _scatter())
				_striker = null
				player.anastasia.on_ally_hit(enemy)
				anastasia_skills.tell_hit(enemy)
				if is_skill and player.vector.wets(strike):
					enemy.ills.wet = Balance.WET_TIME
		if fighter == player:
			if strike == "manifest":
				player.terra.give_heal([player.terra.weakest()] as Array[Fighter], best * 0.5)
		elif i == 0 and is_skill and fighter.aid_left > 0.0 and not targets.is_empty():
			terra_skills.help(targets[0])
		if i == 0 and fighter == player and is_skill:
			werna_skills.on_space(strike, targets.size())
			if strike == "luna_dagger":
				luna_skills.bless(struck)
			if strike in ["jin_aura", "jin_baek"] and not struck.is_empty():
				jinyeong_skills.scar()
			siren_skills.pierce(struck)
			shinwoo_skills.on_swing(strike, struck)
			jaro_skills.on_swing(struck)
			jagong_skills.on_swing(strike, func(at: Vector2): return _in_reach(strike, at - origin, direction, reach))
			player.dabi.add_heat(Balance.HEAT_TOSS if strike == "dabi_toss" else 0.0)
			if not targets.is_empty():
				ceres_skills.on_space_hit(targets, data.owner)
				player.office.on_space_hit()
				player.unru.on_space_hit()
				player.terra.add_horn(player.strike_gear("horn"))
				damyeon_skills.on_space_hit()
				rin_skills.on_space_hit(targets)
			skills.fire_bullet()
			pilhyeon_skills.fire_freeshot()
	if fighter == player:
		if is_skill:
			player.ruen.on_used(data.get("owner", ""))
			player.seonghyeon.on_used(data.get("owner", ""))
			if strike == "sila_hwa":
				player.sila.draw_thread()
		mimic.finish()
		_after_space()


## 흘려내기: 피해가 없는 SPACE 스킬. 때려야 일어나는 것과 다음 공격을 세게 하는 것은 그대로 남는다.
func _flow() -> void:
	player.hero.act("srn_flow")
	player.skill_strikes += 1
	siren_skills.flow()
	_after_space()


## SPACE 스킬을 쓸 때마다 뒤따르는 것들
func _after_space() -> void:
	jinyeong_skills.on_space()
	yehyeon_skills.on_space()
	siren_skills.throw_spears()


## 때릴 적이 정해져 있는 SPACE 스킬로 때린다. damage는 배수를 모두 곱한 값
func space_hit(strike: String, enemy: Enemy, damage: float) -> bool:
	return _player_hit(enemy, damage, Vector2.ZERO, _blow(Techs.STRIKES[strike]).merged({"from": strike}))


func is_trial() -> bool:
	return Waves.trial != ""


## 플레임이 한 번 태운다. 정해진 박자에만 스킬을 한 번 쓴 것으로 세고, 그 사이에는 불길만 닿는다.
func _on_flamed(is_beat: bool) -> void:
	if is_beat:
		_on_attack(player)
		return
	if not SkinMoves.find(player.hero.costume, Player.FLAME).is_empty(): # 뿜는 동안 내지른 자세를 이어 간다.
		player.hero.act(Player.FLAME)
	var origin := player.position + Vector2(0, -9)
	var length := player.flame_length()
	var data: Dictionary = Techs.STRIKES[Player.FLAME]
	var amp: float = (player.stats.total("mag") * player.strike_gear("mag_dice") + player.strike_gear("dice_plus")) * player.stats.strike_mult(Player.FLAME)
	var blow := {"scorch": Balance.FLAME_SCORCH, "burns": true, "owner": data.owner, "magic": true, "from": Player.FLAME, "leech": player.inventory.effect("skill_leech", data.owner)}
	_smashing = Player.FLAME
	var targets := targets_in(func(at: Vector2): return at.distance_to(origin) <= Enemy.RADIUS or in_line(at - origin, player.facing, length, Balance.FLAME_HALF_WIDTH))
	_smashing = ""
	var power := player.space_power() * (1.0 + (player.passive("fork") if targets.size() >= 2 else 0.0)) * player.damyeon.needle(targets.size()) * Balance.FLAME_POWER
	for enemy in targets:
		_player_hit(enemy, (player.stats.roll_strike(Player.FLAME, 1.0 + player.strike_gear("space_stat")) + amp) * power, player.facing * Balance.FLAME_PUSH * player.passive("vile"), blow)


## 한 번의 공격이 기본 자세와 스킬의 동작을 잇달아 알릴 수 있어, 그 프레임의 마지막 것만 본다.
func _on_posed(skill: String) -> void:
	if _posed.is_empty():
		_wing.call_deferred()
	_posed = [skill]


func _wing() -> void:
	if Vigil.has_wings(player.hero.costume, _posed[0]):
		Vigil.adorn(self)
	elif Baekcheong.has_slash(player.hero.costume, _posed[0]):
		Baekcheong.adorn(self)
	_posed = []


## 이제부터 나가는 공격을 베끼는지 지켜보게 한다.
func _watch(id: String, data: Dictionary, ratio: float, is_strike: bool) -> void:
	if id in ["remi_border", "remi_exist"] + Matthias.UNWRAPS: # 베낄 수 없는 스킬
		mimic.finish()
		return
	if id == "func_block":
		ratio = COPY_BLOCK
	var icon := "res://assets/skills/%s_icon.png" % data.picture
	mimic.begin(id, data.name, icon if ResourceLoader.exists(icon) else "", ratio, is_strike, player)


## 마력을 쓰는 스킬인지
func _is_magic(data: Dictionary) -> bool:
	return "마력" in data.get("dice", "") + data.get("text", "")


## 플레이어의 스킬이 맞을 때 함께 걸리는 것들. 기본 공격이면 아무것도 걸지 않는다.
func _blow(data: Dictionary) -> Dictionary:
	var gear := player.inventory
	if not data.has("owner"): # 지령의 꽃은 기본 공격에도 침잠을 붙인다.
		return {"sink": true} if gear.effect("sink") > 0.0 else {}
	return {
		"skill": true,
		"leech": gear.effect("skill_leech", Techs.owners(data)),
		"bleed": data.get("bleed", 0.0) + gear.effect("bleed", Techs.owners(data)) + (gear.effect("lance_bleed") if data.picture == "blood_lance" else 0.0),
		"bleed_more": gear.effect("remi_bleed", Techs.owners(data)),
		"tremor": data.get("tremor", 0),
		"rupture": data.get("rupture", 0.0),
		"sink": data.has("sink") or gear.effect("sink") > 0.0,
		"scorch": data.get("scorch", 0),
		"burn": data.get("burn", 0.0),
		"burns": data.has("burns"),
		"owner": data.owner,
		"also": data.get("also", ""),
		"magic": _is_magic(data),
	}


## 망치.R: 5번째 SPACE 스킬마다 둘레 3×3칸의 적도 함께 맞는다.
func _add_quake(targets: Array[Enemy]) -> void:
	if player.strike_gear("quake") <= 0.0:
		return
	if player.skill_strikes % Balance.QUAKE_EVERY != 0:
		return
	effects.wave(Board.center(Board.cell_of(player.position, Board.SKILL_CELL), Board.SKILL_CELL), Board.SKILL_CELL * 1.5, Color("e5443a"))
	for enemy in targets_in(func(at: Vector2): return Board.in_block(player.position, at)):
		if enemy not in targets:
			targets.append(enemy)


## 왕관.Q: 버티는 순간 시야 안의 모든 적을 친다.
func _on_last_stand() -> void:
	note("왕관.Q")
	effects.wave(player.position + Vector2(0, -9), player.sight(), UiKit.GOLD)
	var far := player.sight()
	for enemy in enemies.filter(func(e): return e.position.distance_to(player.position) <= far):
		_hit(enemy, enemy.reduce(player.stats.plain_damage("str") * Balance.LAST_STAND_MULT), player.position.direction_to(enemy.position) * 170.0)


## 구조물을 때리는 피해. 적을 때린 것으로 세지 않으려고, 주사위를 따로 굴리지 않고 어림한다.
func _smash_damage() -> float:
	if _smashing != "":
		var ends := player.stats.strike_range(_smashing)
		return randf_range(ends[0], ends[1]) * player.space_power() * player.power() * (Balance.FLAME_POWER if _smashing == Player.FLAME else 1.0)
	var best: float = PlayerStats.ORDER.map(player.stats.total).max()
	return randf_range(0.5, 1.5) * best * player.stats.skill_mult() * player.power()


## 몸통의 위치가 조건에 맞는 적들
## is_attack이 거짓이면 공격이 닿는 자리가 아니라 상대를 고르려고 찾는 것
func targets_in(is_hit: Callable, is_attack := true) -> Array[Enemy]:
	if is_attack:
		mimic.mark(is_hit)
		damyeon_skills.scorch_allies(is_hit)
		if is_mine_out:
			timje_skills.foul(is_hit, _smash_damage)
		if boss is BossRin:
			if coop:
				coop.condition.strike_iron(boss, is_hit)
			else:
				(boss as BossRin).strike_iron(is_hit)
		_is_my_strike = true
		_scenery.strike(is_hit, _smash_damage, _is_iron_hand())
		_is_my_strike = false
	var found := enemies.filter(func(enemy): return not enemy.is_gulped() and enemy.body().any(is_hit))
	aimed = found.size()
	if is_attack and _elvenheim.is_touched(is_hit) and _smash_damage() * Balance.TREE_REACH >= Balance.TREE_BLOW:
		_tree_mark.position = _elvenheim.tree
		found.append(_tree_mark)
	return found


static func _make_tree_mark() -> Enemy:
	var mark := Dog.new(1)
	mark.hp = 1.0 # 남은 체력에 비례하는 피해로는 부수지 못한다.
	mark.max_hp = 1.0
	mark.danger = Danger.new()
	return mark


## 세계수를 때렸다. 한 번에 TREE_BLOW만큼 다치지 않으면 끄떡없다.
func _bruise_tree(damage: float) -> void:
	if _elvenheim.is_felled or not _elvenheim.visible:
		return
	effects.number(_elvenheim.tree + Vector2(0, -40) + _scatter(), Tally.short(damage), Color("fff3d6"))
	if damage < Balance.TREE_BLOW:
		return
	if coop:
		Party.now.tell("tree_hit", [_prop_age], 1)
	else:
		fell_tree(true)


## 방장: from이 세계수를 부쉈다고 알려 왔다. 가장 먼저 온 한 사람만 받아들인다.
func judge_tree(from: int, age: int) -> void:
	if age != _prop_age or _elvenheim.is_felled or not _elvenheim.visible:
		return
	Party.now.tell("tree_down", [from])
	fell_tree(from == Party.now.me())


## 세계수가 부서졌다. 이 엘븐하임에서는 아무도 되살아나지 못하고, 남은 웨이브를 건너뛰어 보스전으로 간다.
func fell_tree(is_by_me: bool) -> void:
	_elvenheim.fell()
	_ready_boss()
	player.sienaid.has_risen = true
	shake(12.0)
	flash(Color("d8ffe8"), 0.5, 0.5)
	if is_by_me:
		SaveData.do_deed("fell_tree_elf" if player.inventory.is_elf else "fell_tree")
	if not _wave_running: # 카드를 고르고 나면 보스전이다.
		return
	_wave_running = false
	to_spawn.clear()
	danger.zones.clear()
	danger.moving.clear()
	stains.clear()
	if _is_guest():
		return
	for enemy in enemies:
		enemy.gone = true
	_is_felling = true
	await get_tree().create_timer(Balance.TREE_FALL_TIME, false).timeout
	_is_felling = false
	if is_inside_tree() and not (coop.is_over if coop else player.dead):
		_enter_wave(_wave_after())


## 보스 팀제가 피아를 가리지 못했다. 그 자리에 있던 다른 적도 다친다.
func _on_strayed(shape: DangerShape, damage: float, who: Enemy) -> void:
	for enemy: Enemy in enemies.duplicate():
		if enemy != who and not enemy.is_thing and shape.has(enemy.position):
			extra_hit(enemy, damage, Timje.BLOOD)


func _scatter() -> Vector2:
	return Vector2([-1, 1].pick_random() * randf_range(13, 20), randf_range(-6, 8))


## 플레이어의 공격에만 붙는 패시브를 더해서 때린다. 쓰러뜨렸으면 true.
func _player_hit(enemy: Enemy, damage: float, push: Vector2, blow := {}) -> bool:
	if enemy == player.pilhyeon.whisper: # 의식의 세계에서는 서로 공격할 수 없다.
		return false
	if enemy is BossJinyeong and enemy.returns():
		ask(enemy, "turn_back", [damage * player.power()])
		return false
	var is_sure: bool = blow.has("skill") and blow.get("from", "") == player.pilhyeon.sure_skill
	if not is_sure and not player.jagong.is_sure(enemy) and _is_dodged(enemy):
		mimic.hurry(blow.get("from", ""))
		return false
	if not is_sure and enemy in enemies and randf() < enemy.reflect_chance():
		_turn_back(enemy, damage * player.power(), blow)
		return false
	mimic.land(blow.get("from", ""))
	var leech: float = blow.get("leech", 0.0)
	player.yongin.on_blow(blow.get("from", ""))
	damage *= player.power() * (1.0 + player.office.power_against(enemy) + player.unru.power_against(enemy) + player.damyeon.power_against(enemy) + player.pilhyeon.power_against(enemy, blow.get("owner", "")) + player.seolui.power_against(enemy) + player.taehyeon.power_against(enemy) + player.rin.power_against(enemy) + player.rei.power_against(enemy) + player.luna.power_against(enemy) + player.vector.power_against(enemy) + player.yehyeon.power_against(enemy) + player.mable.power_against(enemy) + player.timje.power_against(enemy, blow) + player.yongin.power_against(enemy, blow) + player.sisya.power_against(enemy) + player.shinwoo.power_against(enemy, blow) + player.jagong.power_against(enemy) + player.jaro.power_against(enemy, blow) + player.eloise.power_against(blow) + player.anastasia.power_against(enemy, blow) + player.remiel.power_against(enemy) + player.sienaid.power_against(enemy, blow.get("owner", ""))) * player.valentina.gear_ratio(blow.get("owner", ""))
	damage *= (1.0 + Feats.power_against(enemy)) * player.mourn("mourn_power")
	damage *= player.vector.bluff(enemy) * player.jagong.inhale(blow)
	if blow.get("owner", "") == "trent":
		damage *= 1.0 + enemy.ill("crescendo") * Balance.CRESCENDO_POWER
	if blow.get("burns", false):
		damage *= 1.0 + Balance.SCORCH_POWER * floori(enemy.ill("scorch") / float(Balance.SCORCH_STEP))
	if enemy == _tree_mark:
		_bruise_tree(damage * player.damyeon.story_power() + player.passive("flat") if blow.has("skill") else damage)
		return false
	var source := tally.source # 이 공격에 딸려 나가는 피해도 이 공격의 것으로 적는다.
	tally.source = Tally.title_of(blow.get("from", ""))
	if blow.has("skill"):
		player.damyeon.on_skill_hit(blow.get("from", ""))
		player.ruen.on_skill_hit(blow.get("from", ""))
		player.sienaid.on_skill_hit(enemy)
		ask(enemy, "on_skilled")
		damage = damage * player.damyeon.story_power() + player.passive("flat") + player.remiel.first_blow(enemy)
	var traced := player.yoru.bonus(enemy, blow)
	damage += traced
	var pierce := damage * player.passive("pierce")
	if pierce > 0.0:
		var behind := _enemy_behind(enemy, push)
		if behind:
			var behind_hp := behind.hp
			_hit(behind, behind.reduce(pierce), Vector2.ZERO, _scatter())
			player.gear_leech(pierce * leech)
			player.recover(behind.lost(behind_hp))
	player.gear_leech(damage * leech)
	player.terra.on_hit(minf(damage, maxf(enemy.hp, 0.0)), blow.has("skill"))
	var was_bursting := enemy.ill("burst") > 0.0
	var is_prey: bool = enemy.ills.hunted > 0 and blow.get("owner", "") == Valentina.ID
	var before := enemy.hp
	var sips := player.rei.sips(enemy)
	var was_bleeding := enemy.ill("bleed") > 0.0
	_last_skill = blow.get("from", "")
	var is_down := _land_blow(enemy, damage, push, blow)
	_last_skill = ""
	var dealt := enemy.lost(before)
	player.recover(dealt)
	if sips:
		player.rei.sip(dealt)
	player.pilhyeon.on_hit()
	player.siren.on_hit(enemy)
	player.matthias.on_hit(blow.get("from", ""))
	player.riche.on_hit(blow.get("owner", ""))
	player.callisto.on_hit()
	player.sisya.on_hit(enemy, dealt)
	eloise_skills.on_hit(blow, dealt)
	if dealt > 0.0:
		sisya_skills.on_hit(enemy, blow)
	player.remiel.on_hit(enemy, dealt, blow.get("owner", ""), blow.get("from", ""), was_bleeding)
	if blow.get("owner", "") == Jinyeong.ID and not is_down:
		player.jinyeong.haunt(enemy)
	pilhyeon_skills.shadow(enemy, enemy.lost(before), blow)
	ceres_skills.pop_cracker()
	if not is_down:
		player.rei.mark(enemy, blow.has("skill") and Techs.STRIKES.has(blow.get("from", "")))
		_add_gear_ills(enemy, before - enemy.hp, blow)
		player.eloise.on_hit(enemy, before - enemy.hp)
		pilhyeon_skills.on_knife(enemy, before - enemy.hp, blow.get("from", ""))
		seonghyeon_skills.shake(enemy, blow.get("tremor", 0))
		if blow.has("skill") and Techs.SKILLS.has(blow.get("from", "")):
			seolui_skills.burst(enemy)
		is_down = enemy not in enemies
	if was_bursting and not is_down and player.passive("deep_burn") > 0.0:
		is_down = extra_hit(enemy, damage * player.passive("deep_burn"), TerraSkills.SURE_COLOR)
	if blow.has("skill") and not is_down:
		player.mable.on_hit(enemy, blow)
		skills.add_sin(enemy)
		is_down = enemy not in enemies
	if "tanu" in [blow.get("owner", ""), blow.get("also", "")] and player.terra.payback > 0.0 and not is_down:
		is_down = extra_hit(enemy, player.terra.payback, TerraSkills.SURE_COLOR)
	if dealt > 0.0 and not is_down:
		timje_skills.on_hit(enemy, blow)
		is_down = enemy not in enemies
	if dealt > 0.0 and not is_down:
		player.jagong.on_hit(enemy)
		jagong_skills.on_hit(enemy, dealt, blow)
		is_down = enemy not in enemies
	if dealt > 0.0 and not is_down:
		player.yoru.mark(enemy, maxf(dealt - traced, 0.0), blow)
		jaro_skills.on_hit(enemy, blow)
		is_down = enemy not in enemies
	if dealt > 0.0 and not is_down:
		anastasia_skills.on_hit(enemy)
		is_down = enemy not in enemies
	if dealt > 0.0 and not is_down and randf() < Trials.bonus("twice") / 100.0: # 배신의 시련: 한 번 더 맞는다. 다른 효과는 일으키지 않는다.
		is_down = extra_hit(enemy, dealt, Timje.LIGHT)
	if is_down:
		player.sisya.on_kill()
		player.ruen.is_taught = player.inventory.effect("lesson") > 0.0
		if player.inventory.effect("whiskey") > 0.0:
			ruen_skills.blast(enemy.position)
		if is_prey:
			valentina_skills.burst(enemy.position)
	if is_down and blow.has("skill"):
		player.callisto.on_kill(blow.get("owner", ""))
		player.gain_mp(player.inventory.effect("mana_kill"))
		if player.inventory.effect("blue_blast") > 0.0:
			terra_skills.blue_blast(enemy.position)
	tally.source = source
	return is_down


## 적이 공격을 피하고 그 피해의 일부를 플레이어에게 되돌려 준다. 빗나간 것으로 쳐서 베낄 수도 있다.
func _turn_back(enemy: Enemy, damage: float, blow: Dictionary) -> void:
	mimic.hurry(blow.get("from", ""), true)
	_note_at(enemy, "회피, 반사", -56.0)
	effects.play("glance", enemy.position + Vector2(0, -46))
	var back := damage * Balance.TRIAL_TURN_BACK if Trials.active() != "" else minf(damage * Balance.TURN_BACK, player.stats.max_hp() * Balance.TURN_BACK_CAP)
	player.take_turned(back, enemy)


## 불의 탄 마음과 데뷔의 신발. dealt는 실제로 준 피해
func _add_gear_ills(enemy: Enemy, dealt: float, blow: Dictionary) -> void:
	var brand := player.matthias.burn_ratio()
	if brand > 0.0 and dealt > 0.0:
		enemy.ills.add_burn(dealt * brand)
	var ember := player.inventory.effect("ember")
	if ember > 0.0 and dealt > 0.0:
		enemy.ills.add_burn(dealt * ember, true)
	var owner_name: String = blow.get("owner", "")
	var heel := player.inventory.effect("heel", owner_name)
	if heel > 0.0 and blow.has("skill"):
		if enemy.is_boss:
			heel *= Balance.HEEL_BOSS_OWNER if owner_name == "unru" else Balance.HEEL_BOSS
		enemy.ills.heel_slow = maxf(heel, enemy.ills.heel_slow if enemy.ills.heel > 0.0 else 0.0)
		enemy.ills.heel = Balance.ILL_TIME


## 적이 이번 공격을 피했는지. 확정 피해와 상태 이상의 피해는 피하지 못한다.
func _is_dodged(enemy: Enemy) -> bool:
	if enemy not in enemies or not (coop.condition.dodges(enemy) if coop else enemy.dodges()):
		return false
	effects.number(enemy.position + _scatter(), "회피", Color("a9c4e8"), 0.6, 24)
	return true


## 때리고, 걸려 있던 파열을 터뜨린 뒤, 새 상태 이상을 건다. 쓰러뜨렸으면 true.
func _land_blow(enemy: Enemy, damage: float, push: Vector2, blow: Dictionary, note_at := Vector2.ZERO) -> bool:
	if enemy not in enemies:
		return false
	var pierces: bool = blow.get("pierce", false) # 공간참: 줄어드는 것만 무시하고, 무적은 뚫지 못한다.
	var taken := enemy.resist(blow.get("magic", false))
	var cuts := player.jaro.cuts_through(blow) # 몰차란: 피해 감소를 절반만 받는다.
	if cuts and taken > 0.0 and taken < 1.0:
		taken = (taken + 1.0) / 2.0
	damage *= (maxf(taken, 1.0) if pierces and taken > 0.0 else taken) * (1.0 + Balance.COLLAPSE_POWER if enemy.ill("collapse") > 0.0 else 1.0) * (1.0 + enemy.ill("crumble") * Balance.REMI_CRUMBLE_POWER) * (1.0 + Balance.CHH_SEA_POWER if enemy.ill("sea") > 0.0 else 1.0) * (1.0 + (Balance.ANA_FRAIL_BOSS if enemy.is_boss else Balance.ANA_FRAIL) if enemy.ill("ana_frail") > 0.0 else 1.0) * (1.0 + Balance.SIS_MARK_POWER if enemy.ill("sis_mark") > 0.0 else 1.0) * (1.0 + enemy.ill("jg_result") * player.jagong.result_power())
	var ignores: bool = pierces or blow.has("skill") and player.passive("ignore_reduce") > 0.0
	var dealt := maxf(enemy.reduce(damage), damage) if ignores else enemy.reduce(damage)
	if cuts and not ignores and dealt > 0.0 and dealt < damage:
		dealt = (dealt + damage) / 2.0
	if coop.condition.glimpses(enemy, dealt) if coop else enemy.glimpses(dealt):
		_note_at(enemy, "순간포착", -56.0)
		return false
	if _hit(enemy, dealt, push, note_at):
		return true
	if enemy.ills.rupture > 0.0:
		var stored := enemy.ills.rupture * player.jaro.sheath(enemy)
		enemy.ills.rupture = 0.0
		enemy.ills.jr_own = false
		effects.play("rupture", enemy.position + Vector2(0, -9))
		if extra_hit(enemy, stored, OfficeSkills.EXTRA_COLOR) or jaro_skills.on_burst(enemy, stored, _striker == null):
			return true
	if blow.get("bleed", 0.0) > 0.0:
		var is_wolf := player.passive("wolf") > 0.0 and not player.is_low()
		enemy.ills.add_bleed(dealt * blow.bleed * (1.0 + Balance.WOLF_BLEED if is_wolf else 1.0), blow.get("bleed_more", 0.0))
	var rupture: float = blow.get("rupture", 0.0) + player.jaro.rupture(blow)
	if rupture > 0.0:
		enemy.ills.jr_own = blow.get("owner", "") == Jaro.ID
		var spore := player.passive("spore")
		if spore > 0.0:
			enemy.ills.add_spore(dealt * rupture * spore * player.jagong.rupture())
		else:
			enemy.ills.rupture += dealt * rupture * player.jagong.rupture()
	if blow.get("sink", false):
		enemy.ills.sink = Balance.ILL_TIME * blow.get("time", 1.0)
	if blow.get("burn", 0.0) > 0.0:
		enemy.ills.add_burn(dealt * blow.burn)
	if blow.get("owner", "") == "trent" and player.passive("crescendo") > 0.0:
		enemy.ills.crescendo = mini(enemy.ills.crescendo + 1, Balance.CRESCENDO_MAX)
	var burning: float = blow.get("scorch", 0) * (1.0 + player.inventory.effect("scorch_more", blow.get("owner", "")))
	return burning > 0.0 and terra_skills.scorch(enemy, dealt, int(burning))


## 다른 효과를 일으키지 않는 추가 피해. 쓰러뜨렸으면 true.
func extra_hit(enemy: Enemy, damage: float, color: Color) -> bool:
	if enemy == _tree_mark:
		_bruise_tree(damage)
	if enemy not in enemies or enemy.is_gulped():
		return false
	if player.rei.is_cut("boost"):
		damage = minf(damage, 1.0)
	effects.damage(enemy, _scatter(), maxf(damage, 1.0), color, 24)
	_repay(enemy, damage)
	if not _strike(enemy, damage, Vector2.ZERO, false):
		return false
	player.sisya.on_kill()
	on_slain(enemy, _last_skill)
	_defeat(enemy)
	return true


## 불의의 시련: 마티아스에게 준 피해의 일부가 때린 쪽에게 돌아온다. 때리는 도중에 쓰러지지 않게 모아 두었다가 돌려준다.
func _repay(enemy: Enemy, damage: float) -> void:
	if enemy is not BossMatthias or not enemy.trial:
		return
	var who: Fighter = _striker if is_instance_valid(_striker) else player
	_repaid[who] = _repaid.get(who, 0.0) + clampf(damage, 0.0, maxf(enemy.hp, 0.0)) * Balance.MAT_BOSS_REPAY


## 피하거나 막을 수 없고 흐트러지거나 쓰러질 수 있지만, 맞은 것으로는 치지 않는다. 마티아스가 쓰러졌으면 돌려받지 않는다.
func _step_repaid() -> void:
	if _repaid.is_empty():
		return
	var due := _repaid
	_repaid = {}
	if not enemies.any(func(enemy): return enemy is BossMatthias):
		return
	for who: Variant in due:
		if is_instance_valid(who) and not who.dead and due[who] > 0.0:
			who.take_sure_damage(due[who])
			effects.number(who.position + Vector2(0, -30) + _scatter(), Tally.short(maxf(due[who], 1.0)), REPAY_COLOR, Effects.NUMBER_TIME, 24)


## 출혈과 포자
func _step_ills(delta: float) -> void:
	player.is_facing_one = player.inventory.effect("lone") > 0.0 and enemies.filter(func(enemy): return enemy.position.distance_to(player.position) <= player.sight() + Enemy.RADIUS).size() == 1
	for i in ILLS_AT_ONCE: # 처음 마주한 상태 이상을 도감에 적는다. 몹이 많으면 무거우므로 조금씩 돌아가며 본다.
		_ill_turn = (_ill_turn + 1) % (Codex.ILLS.size() + Codex.POWERS.size())
		var ill: Dictionary = Codex.ILLS[_ill_turn] if _ill_turn < Codex.ILLS.size() else Codex.POWERS[_ill_turn - Codex.ILLS.size()]
		if not Party.is_rival() and not SaveData.has_met("ill", ill.id) and Codex.has_ill(ill.id, player, enemies):
			SaveData.meet("ill", ill.id)
	for enemy: Enemy in enemies.duplicate():
		enemy.seed_slow = player.ceres.seed_slow(enemy)
		var damage := enemy.ills.step(delta)
		if damage > 0.0:
			tally.source = Tally.ILL
			extra_hit(enemy, damage, _ill_color(enemy.ills))
			tally.source = ""
		if enemy.ills.afterimage > 0.0:
			enemy.ills.afterimage -= delta
			if enemy.ills.afterimage <= 0.0:
				enemy.ills.afterimage += Balance.CHAIN_EVERY
				jinyeong_skills.chain(enemy)
		if enemy.ills.is_steaming:
			enemy.ills.is_steaming = false
			vector_skills.steam(enemy)
		var glow := enemy.ills.shine(delta)
		if glow > 0.0:
			tally.source = Tally.ILL
			extra_hit(enemy, glow * player.power(), Ceres.RADIANCE)
			tally.source = ""


func _ill_color(ills: Ills) -> Color:
	if ills.spore > 0.0:
		return Color("b8d070")
	if ills.poison > 0.0:
		return SeoluiSkills.POISON_COLOR
	if ills.burn > 0.0 and ills.is_dark:
		return PilhyeonSkills.DREAD_COLOR
	if ills.burn > 0.0 and ills.is_ember:
		return UiKit.GOLD
	return TerraSkills.FIRE_COLOR if ills.burn > 0.0 else Color("ff8a8a")


## 돌진: 때린 방향으로 바로 뒤에 있는 적
func _enemy_behind(front: Enemy, direction: Vector2) -> Enemy:
	var nearest: Enemy = null
	var best := Balance.PIERCE_REACH
	for enemy in enemies:
		var gap := enemy.position - front.position
		if enemy != front and gap.length() < best and absf(direction.angle_to(gap)) <= deg_to_rad(Balance.PIERCE_HALF_ANGLE):
			nearest = enemy
			best = gap.length()
	return nearest


## 피앙게토: 스킬을 쓰면 가끔 SPACE 스킬이 쿨타임 없이 한 번 더 나간다. 다시 나간 스킬로는 이어지지 않는다.
func _try_repeat() -> void:
	if player.passive("fianchetto") <= 0.0 or player.strike() == Techs.BASIC or randf() >= Balance.FIANCHETTO_CHANCE:
		return
	await get_tree().create_timer(Balance.FIANCHETTO_DELAY, false).timeout
	if is_inside_tree() and not player.dead and player.strike() != Techs.BASIC:
		note("피앙게토")
		swing(player)


## 날아가다 먼저 맞는 적부터 count마리
func _first_hit(targets: Array[Enemy], origin: Vector2, count: int) -> Array[Enemy]:
	targets.sort_custom(func(a, b): return a.position.distance_squared_to(origin) < b.position.distance_squared_to(origin))
	return targets.slice(0, count)


## 앞쪽 부채꼴 안의 적들
func targets_in_arc(origin: Vector2, direction: Vector2, reach: float) -> Array[Enemy]:
	return targets_in(func(at: Vector2): return _in_reach(Techs.BASIC, at - origin, direction, reach))


## 공격 모양 안에 적이 들어왔는지. offset은 공격이 시작된 곳에서 적까지.
func _in_reach(strike: String, offset: Vector2, direction: Vector2, reach: float) -> bool:
	var distance := offset.length()
	if distance <= Enemy.RADIUS: # 바로 붙은 적은 방향과 상관없이 맞는다.
		return true
	var data: Dictionary = Techs.STRIKES[strike]
	reach *= data.reach
	match data.shape:
		"line":
			return in_line(offset, direction, reach * Balance.THRUST_REACH, data.get("half_width", Balance.THRUST_HALF_WIDTH))
		"circle":
			return offset.distance_to(direction * reach * Balance.SLAM_FORWARD) <= reach * Balance.SLAM_RADIUS + Enemy.RADIUS
	return distance <= reach + Enemy.RADIUS and absf(direction.angle_to(offset)) <= deg_to_rad(data.get("angle", Balance.ATTACK_HALF_ANGLE))


func in_line(offset: Vector2, direction: Vector2, length: float, half_width := Balance.THRUST_HALF_WIDTH) -> bool:
	var along := offset.dot(direction)
	return along > 0.0 and along <= length + Enemy.RADIUS and absf(offset.cross(direction)) <= half_width + Enemy.RADIUS


## 한 번 때린다. 쓰러뜨렸으면 true. note_at은 피해량 숫자를 적에게서 얼마나 옆에 띄울지.
func _hit(enemy: Enemy, damage: float, push: Vector2, note_at := Vector2.ZERO) -> bool:
	if enemy not in enemies or enemy.is_gulped(): # 관통 피해로 먼저 쓰러졌거나 삼켜져 있다.
		return false
	if player.rei.is_cut("boost"): # 강화 절단: 무엇으로 때리든 1이다.
		damage = minf(damage, 1.0)
	effects.damage(enemy, note_at, damage, Color("fff3d6"))
	_repay(enemy, damage)
	if not _strike(enemy, damage, push, true):
		return false
	on_slain(enemy, _last_skill)
	_defeat(enemy)
	return true


## 피해를 주고, 실제로 깎은 만큼을 적는다. 쓰러뜨렸으면 true
func _strike(enemy: Enemy, damage: float, push: Vector2, is_hit: bool) -> bool:
	var before := enemy.hp
	var is_down: bool = coop.strike(enemy, damage, push, is_hit) if coop else enemy.hit(damage, push) if is_hit else enemy.lose(damage)
	var lost := enemy.lost(before)
	if _is_guest() and enemy.is_thing: # 알처럼 방장이 셈하는 것은 이쪽에서 체력이 줄지 않는다.
		lost = minf(damage, maxf(before, 0.0))
	tally.add(lost * ((enemy as Rival).power if enemy is Rival else 1.0), _striker if is_instance_valid(_striker) else null)
	if enemy is Dummy:
		enemy.refill()
	return is_down


## 스킬에 딸린 추가 피해를 줄 때, 그 스킬로 쓰러뜨린 것으로 친다. 쓰러뜨렸으면 true
func extra_hit_from(skill: String, enemy: Enemy, damage: float, color: Color) -> bool:
	var before := _last_skill
	_last_skill = skill
	var is_down := extra_hit(enemy, damage, color)
	_last_skill = before
	return is_down


func last_skill() -> String:
	return _last_skill


## 내가 마지막 일격을 넣었다. 협력전에서는 누가 넣었든 방장이 불러 모두에게 알린다. from은 협력전에서 넣은 사람
func on_slain(enemy: Enemy, skill: String, from := 1) -> void:
	if not enemy.is_boss or enemy is Rival:
		return
	if enemy is Egg and enemies.any(func(other): return other is Egg and other != enemy):
		return # 가여매는 마지막 알이 깨질 때 쓰러진다.
	var kind := "gayeomae" if enemy is Egg else enemy.kind_id
	var faction := "" if enemy is Egg else enemy.faction
	if coop and coop.is_host() and not coop.is_duel():
		Party.now.tell("team_slain", [kind, faction, skill])
		Party.now.tell("last_blow", [from, skill])
	mark_theft(skill, from == 1)
	credit_slain(kind, faction, skill)
	_credit_pair(kind)


## 유물 도벽으로 마지막 일격을 넣은 사람만 보상이 좋아진다. 여럿인 보스는 마지막에 쓰러진 쪽으로 본다.
func mark_theft(skill: String, is_mine: bool) -> void:
	_is_stolen = is_mine and skill == "ric_steal"


## 유설의와 이성현이 거의 같은 때에 쓰러졌으면, 둘을 함께 쓰러뜨린 것으로도 친다.
func _credit_pair(kind: String) -> void:
	if kind not in PAIR:
		return
	var other: String = PAIR[1 - PAIR.find(kind)]
	if elapsed - float(_pair_down.get(other, -INF)) <= PAIR_TIME:
		if coop and coop.is_host() and not coop.is_duel():
			Party.now.tell("team_slain", ["+".join(PAIR), "", ""])
		credit_slain("+".join(PAIR), "", "")
	_pair_down[kind] = elapsed


## 퀸이 살아 있는 동안 나이트가 쓰러졌다. 이것도 보스처럼 같은 팀 누구의 것이어도 된다.
func credit_knight(enemy: Enemy) -> void:
	if not enemy is Knight or not boss is Queen or boss.hp <= 0.0:
		return
	if coop and coop.is_host() and coop.shares():
		Party.now.tell("team_slain", ["queen_knight", "", ""])
	credit_slain("queen_knight", "", "")


## 보스 처치 업적. 쓰러져 있어도 스킨의 조건이 맞으면 이룬다. skill은 마지막 일격의 스킬로, 같은 팀 누구의 것이어도 된다.
func credit_slain(kind: String, faction: String, skill: String) -> void:
	Feats.slay(player.hero.skin(), kind, faction, skill, player.techs)
	if kind in Feats.WRATH + Waves.FINGERS and kind not in slain:
		slain.append(kind)
		if kind in Feats.WRATH and Feats.WRATH.all(slain.has):
			SaveData.do_deed("gachiu_wrath")
	if kind == Ceres.ID and not player.dead:
		_mark_showdown()


## is_told: 쓰러진 것을 방장이 먼저 알려 주었다.
func _defeat(enemy: Enemy, is_told := false) -> void:
	if enemy is OfficeBoss:
		_on_person_fallen(enemy)
		return
	if enemy == boss:
		_on_boss_fallen()
		return
	if enemy.is_thing: # 다음 프레임에 치워진다.
		enemy.gone = true
		effects.shatter(enemy.position + Vector2(0, -6))
		return
	if coop and coop.shares() and not is_told:
		if _is_guest():
			coop.tell_kill(enemy)
		else:
			coop.tell_fallen(enemy)
	elif not is_told:
		credit_knight(enemy)
		if camp:
			camp.on_fallen(enemy)
	kills += 1
	player.count_kill()
	player.damyeon.on_kill(enemy)
	player.yongin.on_kill(enemy)
	player.vector.on_kill(enemy)
	player.remiel.on_kill(enemy)
	unru_skills.draw_soul(enemy.position)
	pilhyeon_skills.on_fallen(enemy)
	_leave_loot(enemy)
	enemies.erase(enemy)
	dabi_skills.pass_on(enemy)
	if enemy.ills.spore > 0.0: # 포자는 가장 가까운 적에게 옮겨 간다.
		var nearest: Enemy = null
		for other in enemies:
			if nearest == null or other.position.distance_to(enemy.position) < nearest.position.distance_to(enemy.position):
				nearest = other
		if nearest:
			nearest.ills.add_spore(enemy.ills.spore)
	enemy.fall()
	enemy.queue_free()
	if randf() < player.stats.perk("spark"):
		_spark(enemy.position)


## 경험치와 아이템을 떨어뜨린다. 다인전에서는 사람마다 따로 굴린다.
func _leave_loot(enemy: Enemy, is_mine := true) -> void:
	if enemy.is_spawn or Practice.is_on():
		return
	var at := _shore.to_land(enemy.position) # 바다에 빠진 것은 물가로 떠밀려 온다.
	orbs.drop(at, enemy.xp, str(enemy.net_id) if enemy.net_id else "")
	if is_mine and randf() < player.drop_chance() * (coop.loot_scale() if coop else 1.0) * (maxf(crossroad.gift("luck"), 1.0) if crossroad else 1.0):
		var found := player.cheonhye.twist(Items.roll(_theme), _theme)
		for i in found.size():
			drops.drop(at + Vector2(i * 18.0, 0), found[i])


## 남은 불씨: 쓰러진 적이 터져 주변의 적에게 가장 높은 스탯의 주사위만큼 피해를 준다. 이 피해로 쓰러진 적도 터질 수 있다.
func _spark(at: Vector2) -> void:
	effects.play("spark", at + Vector2(0, -6), 0.0, Balance.SPARK_RADIUS / 30.0)
	var s := player.stats
	var best: String = PlayerStats.ORDER.reduce(func(top, stat): return stat if s.total(stat) > s.total(top) else top)
	for enemy in targets_in(func(point): return point.distance_to(at) <= Balance.SPARK_RADIUS, false):
		extra_hit(enemy, s.roll_damage(best) * (1.0 + s.perk("attack")) * player.power(), SPARK_COLOR)


func _on_reflect(amount: float, attacker: Enemy) -> void:
	note("반사", UiKit.CREAM)
	if attacker in enemies:
		_hit(attacker, attacker.reduce(amount) / (attacker.power if attacker is Rival else 1.0), player.position.direction_to(attacker.position) * 170.0)


## 캐릭터 머리 위에 잠깐 뜨는 글자
func note(text: String, color := UiKit.GOLD) -> void:
	effects.number(player.position + Vector2(0, -2.0 - player.hero.height()), text, color)


## 뤼엔의 금 간 가면이 머리 위에서 모였다가 다시 흩어진다.
func _on_masked() -> void:
	effects.play("wave_mask", player.position + Vector2(0, -21.0 - player.hero.height()))
	effects.number(player.position + Vector2(0, -30.0 - player.hero.height()), "파도치는 가면", RuenArms.BLUE) # 가면 위에


## 그 키의 스킬을 쓴다. 쓸 수 없으면 까닭을 알려준다.
func _cast(key: String) -> void:
	var star := player.skill_on(key)
	if star.get("skill", "") == "throw" and pilhyeon_skills.bend():
		return
	if star.get("skill", "") == "mat_bullseye" and matthias_skills.ride():
		return
	var reason := cast_block(star)
	if not reason.is_empty():
		if player.ceres.ammo < Ceres.need(star.get("skill", "")) and player.skill_wait(star.skill) <= 0.0:
			player.ceres.reload()
		_hud.notice(reason)
		return
	if star.get("skill", "") == "tale": # 톡 누르면 빙의, 누르고 있으면 무대화
		pilhyeon_skills.hold(star)
		return
	_perform(star)


func _perform(star: Dictionary) -> void:
	if player.anastasia.starts_aim(star): # 심장 노리기: 처음에는 겨누기만 한다.
		anastasia_skills.begin_heart(star)
		return
	if star.has("summon"):
		_summon(star.summon)
	else:
		use_skill(star)
	player.office.on_skill()
	_try_repeat()


## 지금 스킬을 쓸 수 없는 까닭. 쓸 수 있으면 빈 문자열.
func cast_block(star: Dictionary) -> String:
	if star.is_empty():
		return "스킬이 아직 잠겨 있습니다"
	if player.stunned > 0.0:
		return "기절해서 스킬을 쓸 수 없습니다"
	if player.is_entranced and boss is BossSisya:
		return "시샤에게 삼켜졌습니다. %s 키를 눌러 빠져나오세요" % SaveData.key_name("attack")
	if star.key == player.pilhyeon.sealed_key:
		return "아라야사키: 이번 웨이브 동안 봉인되었습니다"
	if player.riche.locks.has(star.key):
		return "자물쇠: 리케가 잠근 칸입니다"
	if player.rei.locks(star.key):
		return "개성 절단: 레이가 잘라 낸 칸입니다"
	if is_sealed(star.key):
		if boss is BossTaehyeon:
			return "능력 흡수: 이태현이 훔쳐 간 칸입니다"
		if boss is BossSienaid:
			return "봉인: 시에나이드가 잠근 칸입니다"
		return "대국: 퀸이 봉인한 칸입니다" if boss is Queen else "아라야사키: 표필현이 봉인한 칸입니다"
	if star.has("summon"):
		if summons.any(func(ally): return ally.kind == star.summon):
			return "이미 소환되어 있습니다"
		if star.summon in _summoned:
			return "이번 웨이브에는 더 소환할 수 없습니다"
	elif player.skill_wait(star.skill) > 0.0 and not player.seonghyeon.is_free(star.key) and not (star.skill == "bookmark" and player.damyeon.can_hurry()):
		return "쿨타임 %.1f초" % player.skill_wait(star.skill)
	elif player.is_in_motion():
		return "앞 스킬의 동작이 아직 끝나지 않았습니다"
	if player.jagong.shut_left > 0.0 and not star.has("summon") and player.skill_mp(star) > 0.0:
		return "언성을 높이지 말게나: MP를 쓰는 스킬이 막혔습니다"
	if player.is_staggered() and star.get("skill") not in ["existence", "remi_exist", "sila_135"] + Shinwoo.BLADES: # 실존과 135번째 스테이지, 삼검식은 흐트러져도 쓴다.
		return "흐트러져서 스킬을 쓸 수 없습니다"
	var reason := player.terra.cast_block(star.get("skill", ""))
	if reason.is_empty():
		reason = player.unru.cast_block(star.get("skill", ""))
	if reason.is_empty():
		reason = player.pilhyeon.cast_block(star.get("skill", ""))
	if reason.is_empty():
		reason = _love_block(star.get("skill", ""))
	if reason.is_empty():
		reason = player.ceres.cast_block(star.get("skill", ""))
	if reason.is_empty():
		reason = sienaid_skills.cast_block(star.get("skill", ""))
	if reason.is_empty():
		reason = vector_skills.cast_block(star.get("skill", "")) + dabi_skills.cast_block(star.get("skill", ""))
	if reason.is_empty():
		reason = player.jinyeong.cast_block(star.get("skill", "")) + player.yehyeon.cast_block(star.get("skill", "")) + player.sila.cast_block(star.get("skill", ""))
	if reason.is_empty():
		reason = player.valentina.cast_block(star.get("skill", "")) + player.matthias.cast_block(star.get("skill", "")) + player.riche.cast_block(star.get("skill", "")) + player.callisto.cast_block(star.get("skill", "")) + player.timje.cast_block(star.get("skill", "")) + sisya_skills.cast_block(star.get("skill", "")) + player.eloise.cast_block(star.get("skill", "")) + player.anastasia.cast_block(star.get("skill", "")) + yoru_skills.cast_block(star.get("skill", ""))
	if reason.is_empty() and player.mp < player.mp_cost(player.skill_mp(star)):
		return "MP가 모자랍니다"
	return reason


## 유설의와 이성현의 상태 때문에 쓸 수 없는 까닭
func _love_block(skill: String) -> String:
	if player.seolui.deviated > 0.0:
		return "주화입마로 스킬을 쓸 수 없습니다"
	if player.seonghyeon.hidden_left > 0.0:
		return "몸을 숨기고 있어 스킬을 쓸 수 없습니다"
	if skill == "suplex" and not _sees_enemy():
		return "잡을 적이 보이지 않습니다"
	if skill == "blood_bite" and not _sees_enemy():
		return "물 적이 보이지 않습니다"
	if skill in ["iron_beads", "chain_spike", "yeh_verdict", "mab_shred"] and not _sees_enemy():
		return "맞힐 적이 보이지 않습니다"
	if skill == "iron_recall" and player.rin.shards.is_empty():
		return "바닥에 쇳조각이 없습니다"
	return ""


func _sees_enemy() -> bool:
	var far := player.sight() + Enemy.RADIUS
	return enemies.any(func(enemy): return enemy.position.distance_to(player.position) <= far)


## 퀸이나 표필현, 또는 내 아라야사키가 봉인한 스킬 칸인지
func is_sealed(key: String) -> bool:
	if key == player.pilhyeon.sealed_key or player.rei.locks(key) or player.riche.locks.has(key):
		return true
	if not is_instance_valid(boss): # 쓰러져 사라진 보스는 봉인하지 않는다.
		return false
	return boss is Queen and key in boss.sealed or boss is BossPilhyeon and key == boss.sealed_key or boss is BossTaehyeon and key == boss.stolen_key or boss is BossSienaid and key == boss.sealed_key


func _summon(kind: String) -> void:
	player.use_mp(Techs.SUMMON_MP * player.eloise.thrift({"summon": kind}))
	_summoned.append(kind)
	player.terra.bless(add_ally(kind))


func add_ally(kind: String) -> Summon:
	var ally := Summon.new(player, kind)
	summons.append(ally)
	ally.land = _land_ally.bind(ally)
	ally.glide = _glide_ally.bind(ally)
	ally.attacked.connect(_on_attack)
	ally.shocked.connect(_on_shock)
	ally.died.connect(_on_ally_death.bind(ally))
	_actors.add_child(ally)
	return ally


func use_skill(star: Dictionary) -> void:
	if player.anastasia.starts_aim(star):
		anastasia_skills.begin_heart(star)
		return
	var mp := player.skill_mp(star)
	player.damyeon.on_cast()
	player.sila.on_cast()
	player.timje.on_cast()
	player.jagong.on_cast()
	player.anastasia.on_cast()
	player.sisya.on_cast(star.skill, star.key)
	player.last_key = star.key
	mp += player.remiel.on_cast(star.skill, star.key, mp)
	if star.skill == "bookmark":
		_use_bookmark(mp)
		player.remiel.after_cast(star.key)
		return
	var owner: String = Techs.SKILLS[star.skill].owner
	if not player.seonghyeon.take_free(star.key):
		player.start_cooldown(star.skill)
		player.try_again(star.skill)
	jaro_skills.on_cast(star.skill)
	terra_skills.unseal(star.skill)
	player.seolui.on_cast(owner)
	player.terra.on_cast(Techs.owners(Techs.SKILLS[star.skill]), star.key != "skill_e", star.skill == "bullseye")
	player.matthias.on_cast(star.skill)
	player.unru.on_cast(star.skill)
	player.ruen.on_cast(star.skill)
	player.pilhyeon.on_cast(star.skill)
	if star.key == "skill_e":
		player.terra.throw_bomb(player.skill_gear("bomb", star.skill))
	player.ready_leech()
	player.yongin.ready(star.skill)
	_watch(star.skill, Techs.SKILLS[star.skill], COPY_SKILL * (1.4 if star.key == "skill_r" else 1.0), false)
	player.eloise.ready(mp)
	_caster(owner).cast(star.skill)
	player.remiel.after_cast(star.key)
	Feats.cast(player.hero.skin(), star.skill)
	player.ruen.on_used(owner)
	player.seonghyeon.on_used(owner)
	mimic.finish()
	player.use_mp(mp) # 0이 되어 흐트러지더라도 때린 뒤에 흐트러진다.
	player.sisya.on_spent(mp)
	player.eloise.on_spent(mp)
	player.callisto.on_spent(owner, mp)
	player.werna.on_spent(mp)
	damyeon_skills.holy_star()


func _caster(owner: String) -> SkillCaster:
	match owner:
		"chess": return chess_skills
		"unru": return unru_skills
		"damyeon": return damyeon_skills
		"ruen": return ruen_skills
		Valentina.ID: return valentina_skills
		"pilhyeon": return pilhyeon_skills
		"seolui": return seolui_skills
		"seonghyeon": return seonghyeon_skills
		Jinyeong.ID: return jinyeong_skills
		Yehyeon.ID: return yehyeon_skills
		Mable.ID: return mable_skills
		Sila.ID: return sila_skills
		Riche.ID: return riche_skills
		Callisto.ID: return callisto_skills
		Cheonhye.ID: return cheonhye_skills
		Timje.ID: return timje_skills
		Anastasia.ID: return anastasia_skills
		Yongin.ID: return yongin_skills
		Sisya.ID: return sisya_skills
		Eloise.ID: return eloise_skills
		Shinwoo.ID: return shinwoo_skills
		Jagong.ID: return jagong_skills
		Jaro.ID: return jaro_skills
		Yoru.ID: return yoru_skills
		Remiel.ID: return remiel_skills
		Matthias.ID: return matthias_skills
		"taehyeon": return taehyeon_skills
		"rin": return rin_skills
		"rei": return rei_skills
		"werna": return werna_skills
		"ceres": return ceres_skills
		Luna.ID: return luna_skills
		Sienaid.ID: return sienaid_skills
		Siren.ID: return siren_skills
		Vector.ID: return vector_skills
		Dabi.ID: return dabi_skills
	return terra_skills if owner in Terra.PEOPLE else skills


## 책갈피: 꽂아 둔 스킬을 차례로 쓴다. 베낀 스킬도 이담연의 스킬로 친다.
func _use_bookmark(mp: float) -> void:
	var damyeon := player.damyeon
	var skill := damyeon.current()
	var hurries := player.skill_wait("bookmark") > 0.0
	damyeon.set_cooldown(skill)
	if not player.seonghyeon.take_free(Techs.key_of("bookmark")):
		player.start_cooldown("bookmark")
		player.try_again("bookmark")
	jaro_skills.on_cast(skill)
	player.seolui.on_cast()
	player.terra.on_cast("damyeon", false)
	player.matthias.on_cast(skill)
	player.unru.on_cast("bookmark")
	player.ruen.on_cast("bookmark")
	player.pilhyeon.on_cast(skill)
	player.terra.throw_bomb(player.skill_gear("bomb", "bookmark"))
	_watch(skill, Techs.SKILLS[skill], COPY_SKILL, false)
	player.eloise.ready(mp)
	damyeon_skills.cast_page(skill)
	Feats.cast(player.hero.skin(), skill)
	player.ruen.on_used("damyeon")
	mimic.finish()
	damyeon.turn_page()
	player.use_mp(mp)
	player.sisya.on_spent(mp)
	player.eloise.on_spent(mp)
	player.werna.on_spent(mp)
	if hurries:
		damyeon.hurry()
	if damyeon.has_backlash(skill):
		note("후폭풍")
		player.lose_hp(player.stats.max_hp() * Balance.BACKLASH)
	damyeon_skills.holy_star()


## 유설의ㅡCQC: 그 칸의 스킬을 MP와 쿨타임 없이 이어 쓴다. 쓸 수 없는 스킬이면 false.
func free_cast(key: String) -> bool:
	if key == "attack":
		if player.strike() == Techs.BASIC or player.strike() == Player.FLAME:
			return false
		player.hero.strike()
		player.timje.on_cast()
		player.jagong.on_cast()
		player.anastasia.on_cast()
		player.sisya.on_cast(player.strike(), "attack")
		swing(player)
		return true
	var star := player.skill_on(key)
	if star.is_empty() or star.has("summon") or star.skill in ["seolui_cqc", "bookmark"] or Techs.SKILLS[star.skill].has("once"):
		return false
	if is_sealed(key) or not (player.terra.cast_block(star.skill) + player.unru.cast_block(star.skill) + player.pilhyeon.cast_block(star.skill) + _love_block(star.skill) + player.ceres.cast_block(star.skill) + sienaid_skills.cast_block(star.skill) + vector_skills.cast_block(star.skill) + dabi_skills.cast_block(star.skill) + player.jinyeong.cast_block(star.skill) + player.yehyeon.cast_block(star.skill) + player.sila.cast_block(star.skill) + player.matthias.cast_block(star.skill) + player.riche.cast_block(star.skill) + player.callisto.cast_block(star.skill) + player.timje.cast_block(star.skill) + sisya_skills.cast_block(star.skill) + player.eloise.cast_block(star.skill) + player.anastasia.cast_block(star.skill) + yoru_skills.cast_block(star.skill)).is_empty():
		return false
	player.timje.on_cast()
	player.jagong.on_cast()
	player.anastasia.on_cast()
	player.sisya.on_cast(star.skill, star.key)
	player.matthias.on_cast(star.skill)
	jaro_skills.on_cast(star.skill)
	_caster(Techs.SKILLS[star.skill].owner).cast(star.skill)
	return true


## 저절로 나가는 스킬을 쓴다. 제 칸의 스킬로 치지만 MP와 쿨타임을 쓰지 않고, 마검의 봉인도 풀지 않는다.
func cast_free(skill: String) -> void:
	var data: Dictionary = Techs.SKILLS[skill]
	var key := Techs.key_of(skill)
	player.damyeon.on_cast()
	player.sila.on_cast()
	player.timje.on_cast()
	player.jagong.on_cast()
	player.anastasia.on_cast()
	player.sisya.on_cast(skill, key)
	player.remiel.on_cast(skill, key, 0.0)
	jaro_skills.on_cast(skill)
	player.seolui.on_cast(data.owner)
	player.terra.on_cast(Techs.owners(data), key != "skill_e")
	player.unru.on_cast(skill)
	player.ruen.on_cast(skill)
	player.pilhyeon.on_cast(skill)
	if key == "skill_e":
		player.terra.throw_bomb(player.skill_gear("bomb", skill))
	player.ready_leech()
	player.yongin.ready(skill)
	_watch(skill, data, 0.0, false)
	_caster(data.owner).cast(skill)
	player.remiel.after_cast(key)
	Feats.cast(player.hero.skin(), skill)
	player.ruen.on_used(data.owner)
	player.seonghyeon.on_used(data.owner)
	player.office.on_skill()


## Q/E/R 스킬로 때린다. dice는 굴린 주사위의 합. 쓰러뜨렸으면 true.
## extra는 이번에만 함께 걸리는 것들.
func skill_hit(skill: String, enemy: Enemy, dice: float, push: Vector2, extra := {}) -> bool:
	var ratio := player.skill_gear("echo", skill)
	var before := enemy.hp
	var is_down := _player_hit(enemy, _skill_damage(skill, dice), push, _blow(Techs.SKILLS[skill]).merged(extra, true).merged({"from": skill}))
	if ratio > 0.0 and not is_down:
		ruen_skills.echo(enemy, maxf(before - enemy.hp, 0.0) * ratio)
	return is_down


## 책갈피로 베낀 스킬로 때린다. dice는 이미 줄인 주사위의 합. 원래 주인의 스킬에 붙는 효과는 받지 않는다.
func copy_hit(skill: String, enemy: Enemy, dice: float, push: Vector2, extra := {}) -> bool:
	var data: Dictionary = Techs.SKILLS[skill].merged({"owner": "damyeon", "also": "", "tremor": 0}, true)
	return _player_hit(enemy, _copy_damage(dice), push, _blow(data).merged(extra, true).merged({"from": skill, "magic": true, "time": player.damyeon.copy_ratio()}, true))


func _copy_damage(dice: float) -> float:
	return (dice + player.stats.total("mag") * player.skill_gear("mag_dice", "bookmark")) * player.stats.skill_mult() * player.key_power("bookmark") * player.damyeon.needle(aimed)


## 트레블 오브 나이트가 빗나가면 대신 나가는 스피어 바이 스피어
func miss_lance(enemy: Enemy, damage: float, push: Vector2, is_copy: bool) -> void:
	damage *= Balance.TRAVEL_MISS_RATIO * player.key_power("bookmark" if is_copy else "travel")
	_player_hit(enemy, damage, push, _blow(Techs.SKILLS.travel.merged({"owner": "damyeon"} if is_copy else {}, true)))


## 천이성도의 반격. 스킬로 세지 않지만 SPACE 스킬에 붙는 피해 증가는 받는다. damage는 굴린 피해.
func counter_hit(enemy: Enemy, damage: float, push: Vector2) -> void:
	var power := player.unru.cast_power # 다음 스킬에 쓸 배수는 반격에 곱하지 않는다.
	player.unru.cast_power = 1.0
	_player_hit(enemy, damage * player.space_power(), push)
	player.unru.cast_power = power


func _skill_damage(skill: String, dice: float) -> float:
	if "마력" in Techs.SKILLS[skill].text:
		dice += player.stats.total("mag") * player.skill_gear("mag_dice", skill)
	return (dice + player.skill_gear("dice_plus", skill)) * player.stats.skill_mult() * player.key_power(skill) * player.damyeon.needle(aimed)


func _on_castling(ally: Summon) -> void:
	note("캐슬링")
	for at in [player.position, ally.position]:
		effects.wave(at + Vector2(0, -9), 20.0, Color("efd875"))


func _on_ally_death(ally: Summon) -> void:
	summons.erase(ally)
	mark_loss()
	player.terra.on_ally_death(ally)
	if player.techs.passive("crowd") > 0.0:
		player.change_stats(func():
			for stat in PlayerStats.ORDER:
				player.stats.add_boost(stat, ally.stats.values[stat]))
		note("집단 행동")


func _on_xp(amount: int) -> void:
	Sfx.play("xp")
	_xp_rest += amount * (player.passive("xp") + player.passive("yj_someday") + Trials.bonus("xp") / 100.0 + (crossroad.gift("xp") if crossroad else 0.0))
	var extra := int(_xp_rest) # 소수점은 다음 구슬로 넘긴다.
	_xp_rest -= extra
	var gained := player.stats.add_xp(amount + extra)
	if gained > 0:
		note("LEVEL UP")
		_hud.notice("레벨 업! 스탯 포인트 +%d" % (gained * Balance.POINTS_PER_LEVEL))


func _on_item(item: Dictionary) -> void:
	player.inventory.add(item)
	if item.grade >= 3: # 리케 스킨은 귀한 것을 얻으면 자랑한다.
		player.hero.boast(item.get("id", ""))
	effects.number(player.position + Vector2(0, -16), Items.title(item), Items.color(item), ITEM_NOTE_TIME, 24)


## 줍자마자 저절로 추출했다.
func _on_melted(item: Dictionary) -> void:
	var points := Items.roll_points(item) + Trials.extra_fate()
	player.inventory.fate_points += points
	effects.number(player.position + Vector2(0, -16), "운명점 +%d" % points, Items.color(item), ITEM_NOTE_TIME, 24)


func _on_stagger() -> void:
	Sfx.play("stagger")
	note("흐트러짐")


## 신경 손상이 터졌다.
func _on_shock(fighter: Fighter) -> void:
	effects.wave(fighter.position + Vector2(0, -9), 30.0, Color("5c8cff"))
	effects.number(fighter.position + Vector2(0, -2.0 - fighter.hero.height()), "신경 손상", Color("8ab0ff"), 1.2)
	if fighter == player:
		_shake = maxf(_shake, 5.0)


## 보스 세레스와 나만 남아 겨루다가 한쪽이 쓰러졌다. 베르나는 먼저 쓰러져 있어야 하고, 내 소환수나 살아 있는 팀원이 있으면 1대1이 아니다.
func _mark_showdown() -> void:
	var foes := bosses()
	if foes.size() == 1 and foes[0].kind_id == Ceres.ID and _is_alone() and (coop == null or coop.standing().is_empty()):
		Feats.showdown(player.hero.skin())


## 쓰러뜨린 보스를 업적에 알린다. 출혈이나 바닥처럼 때린 이가 없는 피해면 지금 싸우는 보스가 쓰러뜨린 것으로 친다.
func _mark_fall() -> void:
	if RolePlay.is_on():
		return
	if _has_quit:
		Feats.fall(player.hero.skin(), [], _theme, player.techs, coop == null and _is_alone())
		return
	_mark_showdown()
	if wave >= Feats.TRIUMPH_WAVE and Waves.trial == "" and not Rush.is_on() and not Modes.is_apart() and not Party.is_rival(): # 최고 웨이브로 남는 판만
		SaveData.do_deed("fall_300")
	var killers := [player.last_foe] if is_instance_valid(player.last_foe) else enemies.filter(func(enemy): return enemy.is_boss)
	var foes: Array[String] = []
	for enemy: Enemy in killers:
		if enemy.is_boss and enemy is not Rival:
			foes.append_array([enemy.kind_id, enemy.faction])
	if player.by_sea or is_instance_valid(player.last_foe) and player.last_foe is Seaborn:
		foes.append("seaborn")
	if is_instance_valid(player.last_foe) and (player.last_foe is RinDouble or player.last_foe is NahiaMob and player.last_foe.look == "villain"): # 빌런인 몹과 린의 분신
		foes.append("outlaw")
	if boss is Queen and boss.act == Queen.Act.FLIP and not is_instance_valid(player.last_foe): # 판 뒤집기의 폭발에는 때린 이가 없다.
		foes.append("queen_flip")
	Feats.fall(player.hero.skin(), foes, _theme, player.techs, coop == null and _is_alone())


## 나나 같은 팀의 누군가, 또는 그 소환수가 쓰러졌다. 딸려 오던 아이템도 가진 것으로 친다.
func mark_loss() -> void:
	if not RolePlay.is_on():
		Feats.lose(player.hero.skin(), player.inventory.items + player.inventory.equipment.values() + drops.coming())


func _on_death() -> void:
	_mark_best()
	_mark_fall()
	mark_loss()
	if coop == null or not coop.shares():
		_wave_running = false
	_drop_save()
	_hud.visible = false
	if coop:
		_fall_in_party()
		return
	await get_tree().create_timer(1.0).timeout
	if not _is_cleared: # 시련을 깬 뒤에 쓰러졌으면 클리어 화면만 띄운다.
		_open(DeathScreen.new(make_record()))


# --- 새벽까지, 갈림길, 혼자 지키는 모닥불 ---

## 어디까지 왔는지 적은 글
func place_text() -> String:
	if dawn:
		return "해 뜰 때까지 %s" % UiKit.clock(dawn.left())
	return "WAVE %d / %d" % [wave, Balance.FORK_LAST] if crossroad else "WAVE %d" % wave


## 다인전의 참가자라서 방장이 웨이브를 정하는지
func is_led_by_other() -> bool:
	return _is_guest()


## 몹이 다 쓰러져도 웨이브가 끝나지 않고 계속 몰려오는지
func _is_endless() -> bool:
	return dawn != null and not Waves.is_boss(wave)


## 모두에게 같은, 이 모드의 상태
func shared_mode() -> Dictionary:
	if dawn:
		return {"clock": dawn.clock, "since": dawn.since}
	if ember_pot:
		return {"ember": ember_pot.save()}
	return {"path": crossroad.path.duplicate()} if crossroad else {}


## 저장할 이 모드의 상태
func mode_state() -> Dictionary:
	var state := shared_mode()
	state.debt = card_debt
	if dawn:
		state.given = dawn.given
	if ember_pot:
		state.ember.paths = ember_pot.paths.duplicate()
	if crossroad:
		state.paths = crossroad.paths.duplicate(true)
	if camp and coop == null:
		state.camp = camp.save()
	return state


func take_mode(state: Dictionary) -> void:
	card_debt = state.get("debt", card_debt)
	if dawn and state.has("clock"):
		dawn.clock = state.clock
		dawn.since = state.since
		dawn.given = state.get("given", dawn.given)
	if ember_pot and state.has("ember"):
		ember_pot.restore(state.ember)
	if crossroad and state.has("path"):
		crossroad.path = state.path
		crossroad.paths = state.get("paths", crossroad.paths)
		crossroad.settle_sight()
	if camp and coop == null:
		camp.restore(state.get("camp", {}))


## 고를 길을 뽑았다. 이어 해도 같은 길이 나오게 남긴다.
func keep_roads() -> void:
	if coop == null:
		_autosave()


## 최고 기록을 따로 적는다.
func _mark_best() -> void:
	if Modes.is_apart() and wave > 0:
		SaveData.reach_mode(Waves.play, int(dawn.clock) if dawn else wave)


## 다인전: 쌓인 카드를 고를 수 있는지. 멈추지 않으므로 저절로 열지 않고 버튼이나 프로필 키로 연다.
func owes_card() -> bool:
	return card_debt > 0 and coop != null and _wave_running and not player.dead


## 혼자: 쌓인 카드가 있으면 멈추고 고르게 한다. 보스와 싸우는 동안에는 미룬다.
func _offer_debt() -> void:
	if card_debt > 0 and coop == null and _wave_running and boss == null and not player.dead and not has_screen():
		_offer_cards()


func offer_owed() -> void:
	if owes_card() and not has_screen():
		_offer_cards()


## 새벽까지: 세기가 바뀔 때다. 웨이브를 하나 넘긴 만큼 받고 바로 이어 간다.
func _pass_slice() -> void:
	player.finish_wave(wave)
	if not player.dead:
		player.heal_all(Balance.WAVE_HEAL + player.stats.perk("rest") + player.inventory.effect("rest"))
	var fate := Balance.WAVE_FATE_POINTS + Trials.extra_fate()
	player.inventory.fate_points += fate
	if not player.inventory.is_fateless:
		note("운명점 +%d" % fate)
	_is_card_taken = true # 여기서 이어 하면 카드를 더 고르지 않는다.
	if coop:
		coop.keeper.note()


## 새벽까지: 다음 세기로 간다. 보스가 나올 때면 남은 몹은 흩어진다.
func turn_dawn(next: int) -> void:
	if Waves.is_boss(next):
		_scatter_mobs()
	_start_wave(next)


func _scatter_mobs() -> void:
	to_spawn.clear()
	for enemy: Enemy in enemies.filter(func(one): return not one.is_boss):
		effects.shatter(enemy.position + Vector2(0, -6))
		enemies.erase(enemy)
		enemy.fall()
		enemy.queue_free()


func refresh_darkness() -> void:
	if not has_screen():
		_set_darkness(_darkness())


## 해가 떴다. 남은 적은 모두 흩어진다.
func greet_dawn() -> void:
	if _is_cleared:
		return
	flash(Color("ffcf8a"), 2.4, 0.45)
	create_tween().tween_method(_set_darkness, _darkness(), 0.0, 1.6)
	_clear_mode("승리: 해가 뜰 때까지 버텼습니다")


## 모드를 끝까지 깼다.
func _clear_mode(words: String) -> void:
	_mark_best()
	SaveData.win_mode(Waves.play)
	_is_cleared = true
	_wave_running = false
	card_debt = 0
	player._invincible = 9.0
	if not _is_guest():
		_scatter_mobs()
	for person in bosses(): # 해가 뜰 때까지 남아 있던 보스는 물러난다.
		person.hide()
		person.process_mode = Node.PROCESS_MODE_DISABLED
	danger.zones.clear()
	danger.moving.clear()
	stains.clear()
	_drop_save()
	_hud.banner("해가 떴습니다" if dawn else Modes.NAMES[Waves.play], "클리어")
	if coop:
		coop.keeper.drop()
		coop.finish_run()
	await get_tree().create_timer(2.6, false).timeout
	if not is_inside_tree():
		return
	_close_screens()
	_hud.visible = false
	if coop:
		coop.tell_tally()
	_open(DeathScreen.new(make_record(), {}, words, coop))


## 혼자 하던 판이 쓰러지지 않고 끝났다.
func end_alone(reason: String) -> void:
	if _is_cleared or player.dead:
		return
	_mark_best()
	_is_cleared = true
	_wave_running = false
	_drop_save()
	await get_tree().create_timer(1.0, false).timeout
	if is_inside_tree():
		_hud.visible = false
		_close_screens()
		_open(DeathScreen.new(make_record(), {}, reason))


## 판이 이미 끝났는지. 끝난 화면이 뜨기를 기다리는 동안이다.
func is_done() -> bool:
	return _is_cleared or player.dead


# --- 다인전 ---

## 적에게 일어난 일을 알린다. 다인전에서 방장이 아니면 방장의 보스에게 시킨다.
func ask(enemy: Enemy, method: String, args: Array = []) -> void:
	if coop:
		coop.condition.ask(enemy, method, args)
	else:
		enemy.callv(method, args)


## 몹을 방장에게 맡기고 있는지
func _is_guest() -> bool:
	return coop != null and coop.is_guest()


## 화면의 한가운데에 있는 사람. 쓰러져서 관전할 때만 다른 사람이다.
func _eye() -> Player:
	return coop.eye() if coop else player


func add_actor(node: Node2D) -> void:
	_actors.add_child(node)


## 그 사람이 뿜는 플레임을 그린다. 다인전의 다른 사람 것도 보여 준다.
func add_flame(who: Player) -> void:
	_flames.add_child(FlameJet.new(who))


## 다인전의 다른 사람이 두르거나 바닥에 남긴 것
func add_look(view: LookView) -> void:
	_flames.add_child(view)


## 다른 사람이 쏜 것을 불줄기와 같은 층에 그린다.
func add_flights(flights: Flights) -> void:
	_flames.add_child(flights)


## 몹과 사람이 서 있는 곳
func actors() -> Node2D:
	return _actors


func add_over_dark(node: Node2D) -> void:
	_over_dark.add_child(node)


## 그 사람의 머리 위에 띄운 업적명의 높이. 혼자면 번호는 0
func honor_height(id: int) -> float:
	return _honors.height_of(id)


## at이 바다나 나무 속, 보스전의 무대 밖이면 안쪽으로 옮긴 자리. edge는 무대의 벽에서 떨어지는 거리
func to_land(at: Vector2, edge := 8.0) -> Vector2:
	return _scenery.push_out(_on_ground(at, edge))


## 구조물은 빼고 본 갈 수 있는 자리
func _on_ground(at: Vector2, edge: float) -> Vector2:
	if board.bounds.has_area():
		var stage := board.area().grow(-edge)
		at = at.clamp(stage.position, stage.end)
	return _elvenheim.to_land(_shore.to_land(at))


func notice(text: String) -> void:
	_hud.notice(text)


## 프로필이나 카드처럼 고르는 창이 떠 있는지
func has_screen() -> bool:
	return _screens.get_child_count() > 0


func theme_name() -> String:
	return _theme


## 웨이브가 진행되는 중인지
func is_fighting() -> bool:
	return _wave_running


## 화면의 가운데가 가리키는 자리
func screen_center() -> Vector2:
	return _camera.get_screen_center_position()


## 모두 들어왔다. 나란히 서서 시작한다.
func begin_party() -> void:
	_enter_wave(Rush.FIRST if Rush.is_on() else 1)


func _roster() -> Array[String]:
	var list := Waves.roster(_theme, wave, _boss_kind)
	if crossroad:
		list = _crowd(list, 1.0 + crossroad.risk("many"))
	if camp and coop == null:
		list = _crowd(list, Balance.CAMP_ALONE_COUNT)
	if coop == null or not coop.shares():
		return list
	if _is_guest(): # 남은 수만 맞춘다. 방장이 다시 알려 준다.
		return list
	if coop.duel:
		return coop.duel.roster(list)
	return _crowd(list, coop.count_scale())


## 몹의 수를 ratio배로 한다.
func _crowd(list: Array[String], ratio: float) -> Array[String]:
	if list.is_empty():
		return list
	var count := maxi(roundi(list.size() * ratio), 1)
	list.resize(mini(count, list.size()))
	while list.size() < count:
		list.insert(randi() % (list.size() + 1), list.pick_random())
	return list


func _most_alive() -> int:
	if coop and coop.duel:
		return mini(Balance.MAX_ALIVE * Party.now.size(), Balance.DUEL_MAX_ALIVE)
	return roundi(Balance.MAX_ALIVE * (coop.count_scale() if coop else 1.0))


## 방장이 연 웨이브를 따라 시작한다.
func follow_wave(number: int) -> void:
	_start_wave(number)


## 방장이 보스 한 명이 쓰러졌다고 알려 왔다.
func follow_fall(person: Boss, is_last: bool, was_crushed: bool) -> void:
	if person == null:
		return
	coop.forget_enemy(person.net_id)
	if not is_last:
		_on_person_fallen(person as OfficeBoss)
		return
	boss = person
	if person is Queen:
		_on_explosion(was_crushed)
	else:
		_on_boss_fallen()


func follow_finish() -> void:
	if _wave_running:
		danger.zones.clear()
		danger.moving.clear()
		_finish_wave()


## 모두 카드를 골랐다. 방장만 부른다.
func open_next() -> void:
	var next := _wave_after()
	var plan := coop.keeper.take_plan(next) if coop.keeper else {}
	if plan.is_empty():
		_enter_wave(next)
		return
	if plan.hidden != "":
		coop.pot.bring_back(plan.hidden)
	_planned_boss = plan.boss
	take_mode(plan.get("mode", {}))
	_start_wave(next, plan.theme)
	_planned_boss = ""


## 히든 시련을 함께 정했다. 방장만 부른다.
func open_boss(number: int) -> void:
	_start_wave(number)


## 방장이 알린 몹을 놓는다. 움직이지 않고, 예고도 여기서는 하지 않는다.
func put_puppet(enemy: Enemy, at: Vector2) -> void:
	_put_enemy(enemy, at)
	enemy.danger = Danger.new()
	if enemy is Piece: # 칸은 방장만 맡는다. 비어 있는 판이라 쓰러질 때도 아무 일이 없다.
		enemy.board = board
		enemy.player = player


func _step_as_guest(delta: float) -> void:
	coop.step(delta)
	if boss:
		mimic.step(delta)
		_keep_inside()
	danger.step(delta, _fighters())
	stains.step(delta, _fighters())
	_puddles.step(delta, player)
	_smoke.step(delta, player)
	for fighter in _fighters():
		fighter.position = _elvenheim.to_land(_shore.to_land(fighter.position))
	_block_steps()
	_shake_camera(delta)


func defeat(enemy: Enemy, is_told := false) -> void:
	_defeat(enemy, is_told)


## 경쟁전의 마지막 웨이브: 몹이 없다고 웨이브가 끝나지 않게 한다.
func hold_wave() -> void:
	_wave_running = false


## 싸움터의 가운데. 엘븐하임에서는 세계수의 밑동을 피해 그 앞에 둔다.
func arena_center() -> Vector2:
	return _elvenheim.tree + Vector2(0, 250) if _elvenheim.visible else _eye().position


func enter_arena(bounds: Rect2i) -> void:
	board.bounds = bounds
	_boss_kind = "" # 보스의 방이 아니라 테마의 바닥을 깐다.
	_show_ground()
	_camera.reset_smoothing()


## 멀리 옮긴 뒤 화면이 미끄러지지 않고 바로 따라오게 한다.
func settle_view() -> void:
	_camera.reset_smoothing()


## 점령전과 술래잡기의 점수판. 웨이브와 남은 적 대신 보이고, is_bare면 체력과 스킬도 감춘다.
func show_match(view: Control, is_bare: bool) -> void:
	_hud.leave_room(is_bare)
	add_under_watch(view)


## 쓰러진 동안에도 보이는, 위쪽의 표시를 놓는다.
func add_under_watch(view: Control) -> void:
	var layer := CanvasLayer.new() # 쓰러져 HUD가 사라진 동안에도 보인다.
	layer.layer = _watch_bar.layer - 1
	layer.add_child(view)
	add_child(layer)


func show_banner(text: String, sub: String) -> void:
	_hud.banner(text, sub)


## 다른 사람이 쓰러뜨린 몹을 치운다.
func fall_quietly(enemy: Enemy) -> void:
	player.eloise.on_kill()
	_leave_loot(enemy, coop.duel == null) # 경쟁전의 아이템은 잡은 사람에게만 나온다.
	enemies.erase(enemy)
	enemy.fall()
	enemy.queue_free()


## 바닥에 남는 것은 각자 자기 화면에서 이어 간다.
func spill(at: Vector2, kind: String) -> void:
	if coop and coop.shares() and coop.is_host():
		Party.now.tell("spill", [at, kind])
	match kind:
		"ink": _puddles.add(at)
		"smoke": _smoke.add(at)


## 쓰러졌다. 남은 사람을 지켜본다.
func _fall_in_party() -> void:
	coop.fell()
	await get_tree().create_timer(1.2).timeout
	if is_inside_tree() and player.dead and not coop.is_over:
		watch(coop.eye())


## 카메라를 그 사람에게 옮긴다.
func watch(who: Player) -> void:
	if _camera.get_parent() != who and who.is_inside_tree():
		_camera.reparent(who, false)
		_camera.reset_smoothing()
	_watch_bar.show_for(coop)


func revive() -> void:
	player.rise()
	_hud.visible = _screens.get_child_count() == 0
	watch(player)


## 판이 끝났다. reason이 있으면 연결이 끊어진 것이다.
func end_party(reason: String) -> void:
	_mark_best()
	_wave_running = false
	_hud.visible = false
	_watch_bar.visible = false
	_close_screens()
	await get_tree().create_timer(1.0).timeout
	if is_inside_tree():
		_close_screens() # 이긴 사람은 그사이에 창을 열 수 있다.
		coop.tell_tally()
		_open(DeathScreen.new(make_record(), {}, reason if reason else "모두 쓰러졌습니다", coop))


# --- 화면 ---

func open_profile() -> ProfileScreen:
	var screen := ProfileScreen.new(player)
	_open(screen, true)
	screen.table_requested.connect(func(): open_table().tree_exited.connect(screen.reload))
	_show_behind(true)
	screen.tree_exiting.connect(_show_behind.bind(false))
	return screen


## 프로필 창 뒤로 멈춘 게임 화면이 비쳐 보이게 한다. 시야 밖의 적은 그대로 숨어 있다.
func _show_behind(on: bool) -> void:
	_hud.show_skills(not on)
	_set_darkness(0.55 if on else _darkness())


## 시야 밖을 어둡게 가리는 정도
func _set_darkness(value: float) -> void:
	for shade: ShaderMaterial in [_sight_material, _figure_material]:
		shade.set_shader_parameter("darkness", value)


## 스킬 테크 화면. 프로필 창 위에도 겹쳐 열 수 있다.
func open_table() -> TableScreen:
	var screen := TableScreen.new(player)
	_open(screen, true)
	return screen


## 그 키(attack은 SPACE)에 놓을 스킬을 고르는 창
func open_skills(key: String) -> void:
	if _screens.get_child_count() == 0 and not player.dead:
		_open(SkillPicker.new(player, key), true)


func open_pause() -> void:
	_open(PauseScreen.new(self))


## 화면을 띄우는 동안 게임을 멈춘다. keep_hud가 true면 HUD를 그대로 둔다.
func open_screen(screen: Control) -> void:
	_open(screen)


func _open(screen: Control, keep_hud := false) -> void:
	get_tree().paused = coop == null
	Fighter.is_busy = true
	screen.process_mode = Node.PROCESS_MODE_ALWAYS
	_hud.visible = keep_hud
	screen.tree_exiting.connect(func():
		if _screens.get_child_count() > 1: # 아래에 다른 화면이 남아 있다.
			return
		get_tree().paused = false
		Fighter.is_busy = false
		_hud.visible = not player.dead)
	_screens.add_child(screen)


## 다인전에서는 창을 연 채로 웨이브나 판이 끝날 수 있다. 다음 화면이 위에 겹치지 않게 닫는다.
func _close_screens() -> void:
	for screen in _screens.get_children():
		screen.queue_free()


func make_record() -> Dictionary:
	var s: PlayerStats = player.stats
	return {
		"version": Updater.current_version(),
		"date": Time.get_datetime_string_from_system(false, true).left(16),
		"wave": wave,
		"trial": Waves.trial,
		"tier": Trials.level(),
		"play": Waves.play,
		"clock": int(dawn.clock) if dawn else 0,
		"level": s.level,
		"kills": kills,
		"dealt": tally.dealt.duplicate(),
		"healed": player.healed,
		"last_hit": {} if _is_cleared else tally.last.duplicate(),
		"time": int(elapsed),
		"stats": PlayerStats.ORDER.reduce(func(list, stat): list[stat] = s.base(stat); return list, {}),
		"invested": s.values.duplicate(),
		"totals": s.full(),
		"effects": s.summary() + _hud.powers(),
		"stars": player.techs.opened(),
		"full": Feats.full_of(player.techs),
		"cards": s.cards.duplicate(),
		"look": player.look.duplicate(),
		"equipment": player.inventory.equipment.duplicate(true),
		"gear_texts": _gear_texts(),
		"hidden": player.inventory.hidden.duplicate(),
	}


## 장착한 아이템의 효과와 강화를 적은 글. 칸 -> 글
func _gear_texts() -> Dictionary:
	var texts := {}
	for slot: String in player.inventory.equipment:
		texts[slot] = Items.describe(player.inventory.equipment[slot])
	return texts
