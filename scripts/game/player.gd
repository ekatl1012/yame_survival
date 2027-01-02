class_name Player
extends Fighter

signal struck(amount: float, foe: Enemy) ## 체력을 잃었다. foe는 때린 적이고, 없으면 null
signal flamed(is_beat: bool) ## 플레임이 한 번 태운다. is_beat면 SPACE 스킬을 한 번 쓴 것으로 센다.
signal touched(attacker: Enemy) ## 적에게 맞았다. 보호막이 모두 막았어도 부른다.
signal wounded ## 맞아서 체력을 잃었다.
signal masked ## 파도치는 가면으로 흐트러짐에서 바로 벗어났다.
signal staggered
signal hurt(ratio: float) ## 피해로 체력을 잃었다. 최대 체력에서 차지하는 비율
signal castled(ally: Summon)
signal shattered ## 얼룩진 파편으로 흐트러짐을 막았다.
signal matched ## 하나 뿐인 성냥개비로 흐트러짐을 막았다.
signal stood ## 왕관.Q로 버텼다.
signal warmed(amount: float) ## 불가의 온기로 회복했다.
signal guarded ## 왕관.K로 아군이 대신 쓰러졌다.
signal reflected(amount: float, attacker: Enemy)
signal struck_back(attacker: Enemy) ## 피와 살을 꿰매낸 뒤에 맞아 반격한다.

const FLAME := "flame" ## 누르고 있는 동안 계속 나가는 SPACE 스킬

var inventory := Inventory.new(stats)
var techs := TechTree.new()
var mp := stats.max_mp()
var office := Office.new(self) ## 피스 사무소
var terra := Terra.new(self) ## 테라기담 1
var unru := Unru.new(self) ## 도시 유람기 2의 공운루
var damyeon := Damyeon.new(self) ## 태독시의 이담연
var is_flaming := false ## 플레임을 뿜고 있다.
var ruen := Ruen.new(self) ## 도시 유람기 2의 뤼엔
var valentina := Valentina.new(self) ## 도시 유람기 2의 발렌치나
var pilhyeon := Pilhyeon.new(self) ## 태독시의 표필현
var seolui := Seolui.new(self) ## 태독시의 유설의
var seonghyeon := Seonghyeon.new(self) ## 태독시의 이성현
var jinyeong := Jinyeong.new(self) ## 태독시의 이진영
var yehyeon := Yehyeon.new(self) ## 태독시의 이예현
var mable := Mable.new(self) ## 테라기담 2의 메이블
var sila := Sila.new(self) ## 테라기담 2의 실라
var riche := Riche.new(self) ## 도시 유람기 2의 리케 옐바냐
var callisto := Callisto.new(self) ## 도시 유람기 2의 칼리스토
var cheonhye := Cheonhye.new(self) ## 태독시의 이천혜
var timje := Timje.new(self) ## 테라기담 2의 팀제
var anastasia := Anastasia.new(self) ## 테라기담 2의 아냐스타샤 볼코바
var yongin := Yongin.new(self) ## 태독시의 용인::조감
var sisya := Sisya.new(self) ## 테라기담 2의 시샤
var eloise := Eloise.new(self) ## 테라기담 2의 엘로이즈 벨리에
var shinwoo := Shinwoo.new(self) ## 태독시의 한신우
var jagong := Jagong.new(self) ## 도시 유람기 2의 자공
var jaro_prey := JaroPrey.new(self) ## 보스 자로에게 맞아 쌓인 주살
var jaro := Jaro.new(self) ## 도시 유람기 2의 자로
var yoru_trace := YoruTrace.new(self) ## 보스 시오미 요루에게 맞아 쌓인 잔상
var yoru := Yoru.new(self) ## 도시 유람기 2의 시오미 요루
var remiel := Remiel.new(self) ## 도시 유람기 2의 레밀 레미엘
var matthias := Matthias.new(self) ## 도시 유람기 2의 마티아스
var taehyeon := Taehyeon.new(self) ## 나히아의 이태현
var rin := Rin.new(self) ## 나히아의 시로가네 린
var rei := Rei.new(self) ## 나히아의 키리사키 레이
var ceres := Ceres.new(self) ## 테라기담 2의 세레스
var luna := Luna.new(self) ## 용살기담의 루나
var sienaid := Sienaid.new(self) ## 용살기담의 시에나이드와 도
var siren := Siren.new(self) ## 용살기담의 세이렌::유키노
var vector := Vector.new(self) ## 나히아의 벡터
var dabi := Dabi.new(self) ## 나히아의 다비
var mat_gear := MatGear.new(self) ## 마티아스의 아이템
var bond := TeamBond.new(self) ## 같은 팀 사람과 나누는 효과
var favor := Favor.new() ## 여신의 축복
var is_facing_one := false ## 시야 안의 적이 하나뿐인지. Game이 채운다.
var werna := Werna.new(self) ## 테라기담 2의 베르나 메이어
var stained := "" ## 아야오에게 맞아 묻은 명암(AyaoMob.LIGHT, DARK)
## 스킨이 가리고 있던 얼굴을 이번 웨이브 동안 드러냈는지. 뤼엔은 흐트러지면 가면을 벗고, 공운루는 삭망을 쓰면 두 눈이 보인다. 루나는 봉인을 푼 동안 자물쇠가 없고, 시에나이드는 도가 나와 있는 동안 빈손이다.
var is_revealed := false:
	set(value):
		is_revealed = value
		hero.set_revealed(value)
var stained_left := 0.0
var inked_left := 0.0 ## 먹물 웅덩이를 밟아 느려진 시간(초)
var shaded := 1.0 ## 보스가 부른 밤으로 줄어든 시야의 배수
var road_sight := 1.0 ## 갈림길에서 시야를 줄이는 길을 고른 동안의 배수
var hazed_left := 0.0 ## 환술에 홀려 시야가 줄어든 시간(초)
var is_entranced := false ## 의식의 세계에 끌려가 움직이거나 공격할 수 없다.
var facing_queen := false ## 퀸과 싸우는 중. Game이 채운다.
var slowed := 0.0 ## 보스가 남긴 진창에서 느려지는 비율
var snared_left := 0.0 ## 그림자의 권능에 발이 묶인 시간(초)
var smothered := 1.0 ## 배신자가 넣은 장작으로 줄어든 시야의 배수
var dimmed_left := 0.0 ## 감춰진 달의 이면으로 시야가 줄어든 시간(초)
var healed := 0.0 ## 이번 판에서 회복한 체력. 같은 팀에게 준 것은 넣고, 같은 팀이 준 것은 뺀다.
var is_aided := false ## 지금 들어오는 회복이 같은 팀이 준 것인지
var by_sea := false ## 지금 들어오는 피해가 시테러의 명흔이나 신경 손상인지
var last_foe: Enemy ## 마지막으로 나를 다치게 한 적. 출혈처럼 때린 이가 없으면 null
var crescendo := 0 ## 트렌트에게 맞을 때마다 쌓인다.
var _flame_wait := 0.0
var _flame_ticks := 0
var _crescendo_left := 0.0
var _stagger_after := false ## 기절이 끝나면 흐트러진다.
var rusty_left := 0.0 ## 보스 린의 쇳가루가 묻은 시간(초)
var last_key := "" ## 가장 최근에 쓴 Q/E/R 스킬의 칸. 보스 시에나이드가 봉인한다.
var tangled_left := 0.0 ## 보스 린의 철사에 걸려 느려진 시간(초)
var _motion_left := 0.0 ## 쿨타임 없이 쓴 스킬의 동작이 끝날 때까지(초)
var charmed_left := 0.0 ## 매료에 홀린 시간(초)
var _charmed_by: Node2D
var _recovery_left := 0.0 ## 이번 공격으로 리커버리 프로텍트가 더 회복할 수 있는 양
var _gear_left := 0.0 ## 장비로 더 회복할 수 있는 체력. 공격할 때마다 새로 정해진다.
var _bleed := 0.0
var _bleed_left := 0.0
var floor_cap := 0.0 ## 바닥에 남은 불과 얼룩, 몹의 공격 한 번이 깎는 체력의 한도. 웨이브마다 Game이 정하고, 0이면 한도가 없다.
var _is_seeping := false ## 지금 들어오는 것이 바닥이나 둘레의 지속 피해인지
var _blow_room := INF ## 방금 맞은 공격이 아직 더 깎을 수 있는 체력
var _bleed_tick := 0.0
var radiance := 0 ## 보스 세레스의 총에 맞아 쌓인 광휘
var _radiance_wait := 0.0
var _regen_wait := 1.0 ## 극복의 시련의 자연 회복
var boss_wet_left := 0.0 ## 보스 벡터의 물에 젖은 시간(초)
var boss_trapped_left := 0.0 ## 보스 벡터의 물방울에 갇혀 움직이지 못하는 시간(초)
var chase := 0 ## 구원의 시련: 적을 처치할 때마다 겹치는 피해(%)
var chase_left := 0.0
var stagger_left := 0.0 ## 흐트러짐이 끝날 때까지 남은 시간(초)

var shards := 0 ## 얼룩진 파편
var wave_kills := 0 ## 은신: 이번 웨이브에 처치한 적의 수
var haste_left := 0.0 ## 이 비겁한...!으로 빨라진 시간(초)

var harden := 0 ## 굳음
var shield := 0.0 ## 보호막이 더 막을 수 있는 피해
var shield_left := 0.0
var fastest_enemy := 0.0 ## 시야 안에서 가장 빠른 적의 속도. Game이 매 프레임 채운다.
var dash_velocity := Vector2.ZERO ## 돌진이나 도약으로 움직이는 속도
var is_mourning := false ## 다인전에서 같은 팀 사람이 쓰러져 있는지. Coop이 채운다.
var friends: Array[Player] = [] ## 다인전에서 같은 팀인, 서 있는 다른 사람들. 내 회복이 닿는다. Coop이 채운다.
var mates: Array[Fighter] = [] ## 다인전에서 함께 싸우는 다른 사람들과 그 아군. BossLink가 채운다.
var allies: Array[Summon] = [] ## 필드에 있는 아군. Game과 같은 목록이다.

var skill_strikes := 0 ## 망치.R: 지금까지 쓴 SPACE 스킬의 수
var rush := 0.0 ## 신발.N: SPACE 스킬을 쓴 뒤 빨라진 비율
var rush_left := 0.0
var rival_pace := 1.0 ## 경쟁전에서 상대가 느리게 만든 빠르기의 배수. Duel이 채운다.
var run_pace := -1.0 ## 술래잡기의 이동속도. 0 이상이면 능력치 대신 이 속도로 걷고, 공격하지 않는다. Tag가 채운다.
var heal_room := INF ## 경쟁전에서 더 회복할 수 있는 체력. Duel이 채운다.
var lit := 0 ## 등대의 등불이 비추는 적의 수. Game이 채운다.

var _calmed := {} ## 이번 10웨이브 묶음에 이미 즉시 회복한 별(파도치는 가면, 황금 티켓, 큰형님, 마에스트로)
var _stand_ready := true ## 왕관.Q: 이번 10웨이브 묶음에 아직 버틸 수 있다.
var _dash_left := 0.0
var look := SaveData.look ## 이 판에서 입은 모습
var is_moving := false ## 이번 프레임에 걸었는지
var _leaping := false ## 도약 중에는 피해를 받지 않는다.
var has_blinked := false ## 이번 프레임에 순간이동했는지. Game이 구조물에 막히는지 볼 때 지운다.
var _is_flying := false ## 구조물을 넘어가는 돌진 중인지
var _leap_ready := false ## 다음 SPACE 스킬이 강해진다.
var _castling_used := false
var _reflect_wait := 0.0
var _wave_time := 0.0 ## 이번 웨이브가 시작된 뒤 지난 시간(초)
var _still_time := 0.0 ## 가만히 있은 시간(초)
var _skill_waits := {} ## 스킬 -> 남은 쿨타임(초)


func _ready() -> void:
	stats.is_mine = true
	hero.set_look(look)
	hero.ready_motion()
	# 남은 체력의 비율을 지킨다. 장비를 끼면 남은 체력도 함께 늘고, 끼고 빼기를 반복해도 회복되지는 않는다.
	inventory.max_hp_scaled.connect(func(ratio: float): hp *= ratio)
	inventory.changed.connect(func():
		hero.set_equipment(inventory.equipment, inventory.hidden)
		Feats.gather(hero.skin(), inventory.equipment.values() + inventory.items)
		Feats.gear(hero.skin(), inventory.equipment)
		hp = minf(hp, stats.max_hp())
		mp = minf(mp, stats.max_mp()))


func _process(delta: float) -> void:
	if dead:
		return
	var is_dashing := _dash_left > 0.0 and dash_velocity != Vector2.ZERO
	if _dash_left > 0.0:
		rush_to(position + dash_velocity * delta)
		_dash_left -= delta
	else:
		dash_velocity = Vector2.ZERO
		_leaping = false
		_is_flying = false
	act(delta, move_speed(), strike_interval())
	_wave_time += delta
	is_moving = is_dashing or has_walked
	_step_warmth(delta, is_moving)
	pilhyeon.is_still = not is_moving
	damyeon.step(delta, is_moving)
	ruen.step(delta)
	valentina.step(delta)
	seolui.step(delta, is_moving)
	seonghyeon.step(delta)
	jinyeong.step(delta)
	yehyeon.step(delta)
	mable.step(delta)
	sila.step(delta)
	riche.step(delta)
	callisto.step(delta)
	cheonhye.step(delta)
	timje.step(delta)
	anastasia.step(delta)
	yongin.step(delta)
	sisya.step(delta)
	eloise.step(delta)
	shinwoo.step(delta)
	jagong.step(delta)
	jaro_prey.step(delta)
	jaro.step(delta)
	yoru.step(delta)
	remiel.step(delta)
	matthias.step(delta)
	bond.step(delta)
	taehyeon.step(delta)
	rin.step(delta, is_moving)
	rei.step(delta)
	werna.step(delta)
	ceres.step(delta)
	luna.step(delta)
	sienaid.step(delta)
	siren.step(delta)
	inventory.set_elf(techs.has(Sienaid.ID))
	vector.step(delta)
	dabi.step(delta)
	if dead: # 버티다가 MP가 다했다.
		return
	if terra.domain_left <= 0.0 and not luna.is_holding:
		gain_mp(Balance.MP_REGEN_PER_SEC * (1.0 + passive("mp_regen") + rin.rest_mp()) * (1.0 - inventory.effect("slow_mp")) * delta)
	hp = minf(hp, stats.max_hp())
	if passive("undefined") > 0.0:
		slowed = 0.0
		snared_left = 0.0
		dimmed_left = 0.0
		rusty_left = 0.0
		tangled_left = 0.0
		stained_left = 0.0
		inked_left = 0.0
		radiance = 0
		boss_wet_left = 0.0
		boss_trapped_left = 0.0
		rei.clear()
	if is_staggered():
		stagger_left = maxf(stagger_left - delta, 0.0)
		if not is_staggered():
			end_stagger()
	_step_bleed(delta)
	_step_radiance(delta)
	_step_regen(delta)
	stats.sealed = is_staggered()
	hero.set_cracked(is_staggered())
	hero.set_glow(office.restraint / float(Balance.TRUE_RESTRAINT_MAX) if office.is_true_patience() else 0.0)
	hero.set_peel(terra.stage)
	hero.set_ringing(terra.ring_left > 0.0)
	_reflect_wait = maxf(_reflect_wait - delta, 0.0)
	haste_left = maxf(haste_left - delta, 0.0)
	snared_left = maxf(snared_left - delta, 0.0)
	charmed_left = maxf(charmed_left - delta, 0.0)
	boss_wet_left = maxf(boss_wet_left - delta, 0.0)
	boss_trapped_left = maxf(boss_trapped_left - delta, 0.0)
	chase_left = maxf(chase_left - delta, 0.0)
	if chase_left <= 0.0:
		chase = 0
	rusty_left = maxf(rusty_left - delta, 0.0)
	tangled_left = maxf(tangled_left - delta, 0.0)
	stained_left = maxf(stained_left - delta, 0.0)
	inked_left = maxf(inked_left - delta, 0.0)
	_motion_left = maxf(_motion_left - delta, 0.0)
	dimmed_left = maxf(dimmed_left - delta, 0.0)
	hazed_left = maxf(hazed_left - delta, 0.0)
	_crescendo_left -= delta
	if _crescendo_left <= 0.0:
		crescendo = 0
	if _stagger_after and stunned <= 0.0:
		_stagger_after = false
		stagger()
	rush_left = maxf(rush_left - delta, 0.0)
	shield_left = maxf(shield_left - delta, 0.0)
	if shield_left <= 0.0:
		shield = 0.0
	var rest := delta * (1.0 + unru.haste())
	rest_strike(rest - delta)
	for skill: String in _skill_waits:
		_skill_waits[skill] = maxf(_skill_waits[skill] - rest, 0.0)
	hero.modulate.a = Balance.SIS_GONE_ALPHA if sisya.gone_left > 0.0 else 0.3 if is_hidden() else 1.0
	hero.set_faint(Balance.SIS_GONE_ALPHA if sisya.gone_left > 0.0 else 1.0)
	hero.set_veiled(is_hidden())


## 플레임은 누르고 있는 동안 MP를 쓰며 계속 나가고, 끄면 쿨타임이 지나야 다시 켤 수 있다.
func _step_attack(delta: float, interval: float) -> void:
	if run_pace >= 0.0:
		return
	if strike() == "bang" and not ceres.can_fire(): # 재장전하는 동안에는 쏘지 못한다.
		_cooldown = maxf(_cooldown - delta, 0.0)
		return
	if is_held():
		if is_flaming:
			_stop_flame(interval)
		_cooldown = maxf(_cooldown - delta, 0.0)
		return
	if anastasia.heat >= 0.0: # 심장을 겨누는 동안에는 기본 공격을 하지 못한다.
		_cooldown = maxf(_cooldown - delta, 0.0)
		return
	if strike() == Anastasia.SHOT:
		_cooldown = maxf(_cooldown - delta, 0.0)
		var is_held_down := Input.is_action_pressed("attack") and not is_busy and terra.domain_left <= 0.0
		if anastasia.hold(delta, is_held_down, _cooldown <= 0.0):
			_cooldown = interval
			attacked.emit(self)
		return
	if strike() != FLAME:
		if is_flaming:
			_stop_flame(interval)
		super(delta, interval)
		return
	_cooldown = maxf(_cooldown - delta, 0.0)
	var wants := Input.is_action_pressed("attack") and not is_busy and terra.domain_left <= 0.0
	if is_flaming and not wants:
		_stop_flame(interval)
	elif not is_flaming and wants and _cooldown <= 0.0 and mp > _flame_cost() * Balance.FLAME_START:
		is_flaming = true
		_flame_wait = 0.0
		_flame_ticks = 0
	if not is_flaming:
		return
	hero.strike()
	_flame_wait -= delta
	while is_flaming and _flame_wait <= 0.0:
		var cost := _flame_cost()
		if mp <= mp_cost(cost): # MP가 0이 되어 흐트러지기 전에 꺼진다.
			_stop_flame(interval)
			return
		use_mp(cost)
		_flame_wait += Balance.FLAME_TICK
		flamed.emit(_flame_ticks % Balance.FLAME_BEAT == 0)
		_flame_ticks += 1


func _stop_flame(interval: float) -> void:
	is_flaming = false
	_cooldown = interval


## 한 번 태울 때 쓰는 MP
func _flame_cost() -> float:
	return 0.0 if damyeon.blind_left > 0.0 or siren.is_free() else Balance.FLAME_MP * Balance.FLAME_TICK


## 불줄기가 닿는 거리
func flame_length() -> float:
	return stats.attack_range() * office.reach() * terra.blade_reach(Techs.STRIKES[FLAME].owner) * Techs.STRIKES[FLAME].reach * Balance.THRUST_REACH


func take_damage(amount: float, attacker: Enemy = null) -> bool:
	if dead or _invincible > 0.0 or jinyeong.vanish_left > 0.0 or cheonhye.aloft_left > 0.0 or is_safe():
		return false
	if attacker and attacker.relentless: # 무엇으로도 피하거나 막지 못한다.
		last_foe = attacker
		super(siren.suffer(_capped(amount * attacker.force() * Feats.hurt_from(attacker) * mourn("mourn_guard", -1.0) * (1.0 + damyeon.rage()), attacker)), attacker)
		mat_gear.on_hurt()
		office.on_hurt()
		wounded.emit()
		anastasia.on_wounded()
		luna.on_hurt(attacker)
		rei.on_hurt(attacker)
		shinwoo.on_hurt(attacker)
		jagong.on_hurt(attacker)
		jaro.on_hurt(attacker)
		dabi.on_hurt()
		sienaid.on_attacked(attacker)
		matthias.on_attacked(attacker)
		callisto.on_attacked(attacker)
		cheonhye.on_wounded(attacker)
		return true
	if _leaping or office.untouchable > 0.0:
		return false
	if attacker and attacker == pilhyeon.whisper: # 의식의 세계에서는 서로 공격할 수 없다.
		return false
	if is_hidden():
		if attacker:
			unru.on_evade(attacker, "")
		return false
	var pierces := attacker != null and not attacker.is_boss and randf() < Ember.sure() # 저절로 피하거나 막는 효과를 뚫는다.
	if attacker and not pierces and damyeon.foresees(attacker):
		_invincible = Balance.HIT_INVINCIBLE_TIME
		unru.on_evade(attacker, "")
		return false
	if attacker and not pierces and amount > 0.0 and rin.deceives():
		_invincible = Balance.HIT_INVINCIBLE_TIME
		valentina.on_avoid()
		return false
	if attacker and not pierces and amount > 0.0 and sienaid.dodges():
		_invincible = Balance.HIT_INVINCIBLE_TIME
		unru.on_evade(attacker, "")
		return false
	if attacker and amount > 0.0 and siren.flows():
		_invincible = Balance.HIT_INVINCIBLE_TIME
		unru.on_evade(attacker, "")
		return false
	if attacker and not pierces and amount > 0.0 and cheonhye.dodges():
		_invincible = Balance.HIT_INVINCIBLE_TIME
		unru.on_evade(attacker, "")
		return false
	if attacker and not pierces and amount > 0.0 and timje.dodges(attacker):
		_invincible = Balance.HIT_INVINCIBLE_TIME
		unru.on_evade(attacker, "")
		return false
	if attacker and not pierces and amount > 0.0 and yongin.dodges():
		_invincible = Balance.HIT_INVINCIBLE_TIME
		unru.on_evade(attacker, "")
		return false
	if attacker and not pierces and amount > 0.0 and riche.dodges():
		_invincible = Balance.HIT_INVINCIBLE_TIME
		unru.on_evade(attacker, "")
		return false
	if attacker and (not pierces or mable.parry_left > 0.0) and amount > 0.0 and mable.dodges(attacker):
		_invincible = Balance.HIT_INVINCIBLE_TIME
		unru.on_evade(attacker, "")
		return false
	if attacker and not pierces and (pilhyeon.blocks() or seonghyeon.blocks() or amount > 0.0 and (shinwoo.blocks() or jaro.blocks() or bond.is_escorted())):
		_invincible = Balance.HIT_INVINCIBLE_TIME
		valentina.on_avoid()
		return false
	if attacker:
		amount *= attacker.force() * Feats.hurt_from(attacker)
		if attacker.is_held("no_boost") and not attacker.is_boss: # 강화 절단
			amount = minf(amount, 1.0)
	amount *= 1.0 - pilhyeon.watch_back(attacker)
	amount *= (1.0 + damyeon.rage()) * (1.0 - damyeon.infinity()) * shade() * (1.0 + ceres.weakness()) * mourn("mourn_guard", -1.0) * timje.shocked() * anastasia.suffer() * jagong.suffer() * yoru_trace.suffer()
	if is_staggered():
		amount *= (1.0 - Trials.bonus("composure") / 100.0) * (1.0 - inventory.effect("stagger_guard"))
	if attacker and not pierces and office.swan_blocks():
		_invincible = Balance.HIT_INVINCIBLE_TIME
		valentina.on_avoid()
		reflected.emit(amount, attacker)
		return true
	if attacker and not pierces and amount > 0.0 and valentina.foresees():
		_invincible = Balance.HIT_INVINCIBLE_TIME
		unru.on_evade(attacker, "")
		return false
	amount *= 1.0 - office.queen_bonus()
	var sure := amount * attacker.sure_ratio if attacker else 0.0 # 보호막과 피해 감소로 막지 못하는 피해
	var less := minf(passive("guard") + office.guard() + unru.shawl_guard() + ruen.guard() + pilhyeon.guard(attacker) + seolui.guard(attacker) + seonghyeon.grit() + taehyeon.guard() + rin.guard() + rei.guard(attacker) + werna.guard() + ceres.guard(attacker) + luna.guard() + sienaid.guard() + vector.guard(attacker) + yehyeon.guard() + sila.guard() + timje.guard(attacker) + yongin.guard() + sisya.guard(attacker) + shinwoo.guard(attacker) + jagong.guard(attacker) + jaro.guard(attacker) + matthias.guard() + callisto.guard() + cheonhye.guard() + bond.guard(), Balance.GUARD_MAX)
	amount = (amount - sure) * (1.0 - less) * (1.0 - pilhyeon.stillness()) * (1.0 - favor.value("guard"))
	if harden > 0 and not is_staggered():
		amount = maxf(amount - harden, minf(amount, Balance.HARDEN_MIN_DAMAGE))
	amount -= terra.deflect(amount, attacker)
	if attacker and passive("onion") > 0.0 and _reflect_wait <= 0.0 and amount + sure < stats.total("vit"):
		_reflect_wait = Balance.REFLECT_INTERVAL
		reflected.emit(amount + sure, attacker)
		return true
	office.on_touched(attacker)
	terra.on_attacked(attacker)
	if attacker:
		touched.emit(attacker)
	matthias.on_attacked(attacker)
	callisto.on_attacked(attacker)
	werna.on_attacked()
	sienaid.on_attacked(attacker)
	if attacker and werna.counters():
		struck_back.emit(attacker)
	var blocked := minf(shield, amount)
	shield -= blocked
	var is_shielded := attacker and blocked > 0.0 and blocked >= amount
	blocked += office.block(amount - blocked)
	blocked += terra.block(amount - blocked, attacker)
	amount += sure - blocked
	if amount <= 0.0:
		if is_shielded:
			sila.on_shielded()
		_invincible = Balance.HIT_INVINCIBLE_TIME
		return true
	if attacker and not pierces and pilhyeon.glimpsed(amount):
		_invincible = Balance.HIT_INVINCIBLE_TIME
		unru.on_evade(attacker, "")
		return false
	if passive("harden") > 0.0:
		harden = mini(harden + 1, Balance.HARDEN_MAX)
	last_foe = attacker
	var due := bond.hand_over(_capped(amount, attacker, less))
	if due <= 0.0: # 같은 팀 사람이 모두 대신 맞았다.
		_invincible = Balance.HIT_INVINCIBLE_TIME
		return true
	super(siren.suffer(due), attacker)
	if not _is_seeping or attacker is Rival: # 경쟁전에서는 상대의 공격도 스며드는 피해로 들어온다.
		mat_gear.on_hurt()
		cheonhye.on_wounded(attacker)
	office.on_hurt()
	wounded.emit()
	anastasia.on_wounded()
	luna.on_hurt(attacker)
	rei.on_hurt(attacker)
	shinwoo.on_hurt(attacker)
	jagong.on_hurt(attacker)
	jaro.on_hurt(attacker)
	dabi.on_hurt()
	return true


## 지금 들어오는 피해가 스며드는 지속 피해인지. 경쟁전 상대의 공격은 스며드는 피해로 들어와도 공격으로 친다.
func is_seeped_by(attacker: Enemy) -> bool:
	return _is_seeping and attacker is not Rival


## 스며드는 지속 피해는 원한 장부에 적히지 않는다.
func seep(amount: float, attacker: Enemy = null) -> bool:
	_is_seeping = true
	var landed := super(amount, attacker)
	_is_seeping = false
	return landed


## 보스와 몹의 공격은 한 번에 깎는 체력에 한도가 있다. 받는 피해 감소(less)의 일부만큼 한도도 낮아져서, 한도에 닿는 공격에도 피해 감소가 듣는다.
func _capped(amount: float, attacker: Enemy, less := 0.0) -> float:
	var cap := attacker.blow_cap * attacker.blow_weight if attacker else floor_cap
	if not attacker is Rival:
		cap *= 1.0 - maxf(less, 0.0) * Balance.CAP_GUARD * (1.0 - (attacker.sure_ratio if attacker else 0.0))
	if cap <= 0.0:
		_blow_room = INF
		return amount
	_blow_room = cap
	return beside_blow(amount)


## 방금 맞은 공격에 딸려 오는 피해(출혈, 심판, 약자 멸시). 그 공격과 합쳐서 한도를 넘지 않는다.
func beside_blow(amount: float) -> float:
	amount = minf(amount, _blow_room)
	_blow_room -= amount
	return amount


## 보스가 건 출혈. amount를 time초에 걸쳐 잃는다. 다시 걸리면 남은 것에 더해진다.
func add_bleed(amount: float, time: float) -> void:
	if passive("undefined") > 0.0:
		return
	if werna.wards():
		return
	_bleed += amount * werna.harm_time() * yongin.harm_time() * yongin.harm_force()
	_bleed_left = time * werna.harm_time() * yongin.harm_time()


func add_crescendo(amount: int) -> void:
	if passive("undefined") > 0.0:
		return
	crescendo = mini(crescendo + amount, Balance.CRESCENDO_MAX)
	_crescendo_left = Balance.CRESCENDO_TIME


func add_nerve(amount: float) -> void:
	super(amount * (Balance.NERVE_CALM if passive("undefined") > 0.0 else 1.0) * yongin.harm_force() * sisya.calm())


## 퀴네에로 숨어서 적이 노리거나 맞힐 수 없는지
func is_hidden() -> bool:
	return unru.hidden_left > 0.0 or seonghyeon.hidden_left > 0.0 or cheonhye.hidden_left > 0.0 or shinwoo.hidden_left > 0.0


## 벽력일섬, 삼검처럼 스스로 낸 무적으로 다치지 않는 동안
func is_safe() -> bool:
	return yongin.is_safe() or shinwoo.is_safe()


func _burst() -> void:
	_dash_left = 0.0
	super()


func is_bleeding() -> bool:
	return _bleed > 0.0


func _step_bleed(delta: float) -> void:
	if _bleed <= 0.0:
		return
	_bleed_tick -= delta
	if _bleed_tick > 0.0:
		return
	_bleed_tick = Ills.TICK
	var share := _bleed / maxf(_bleed_left / Ills.TICK, 1.0)
	_bleed -= share
	_bleed_left -= Ills.TICK
	take_sure_damage(share * (1.0 - passive("stubborn")))


## 보스 세레스의 총에 맞았다. 광휘가 하나 쌓인다.
func add_radiance() -> void:
	if passive("undefined") > 0.0 or werna.wards():
		return
	if radiance <= 0:
		_radiance_wait = 1.0
	radiance = mini(radiance + 1, Balance.GUN_RADIANCE_MAX)


## 광휘: 1초마다 중첩만큼 체력을 잃고 줄어든다.
func _step_radiance(delta: float) -> void:
	if radiance <= 0:
		return
	_radiance_wait -= delta
	if _radiance_wait > 0.0:
		return
	_radiance_wait += 1.0
	var count := radiance
	radiance = int(radiance * Balance.RADIANCE_KEEP)
	take_sure_damage(stats.max_hp() * Balance.GUN_RADIANCE * count * yongin.harm_force())


## 극복의 시련으로 얻은 자연 회복. 받는 회복을 늘리는 것은 더하지 않는다.
func _step_regen(delta: float) -> void:
	_regen_wait -= delta
	if _regen_wait > 0.0 or dead:
		return
	_regen_wait += 1.0
	var ratio := Trials.bonus("regen") / 100.0
	if ratio > 0.0:
		var before := hp
		super.heal(stats.max_hp() * ratio)
		healed += maxf(hp - before, 0.0)


func take_sure_damage(amount: float) -> void:
	if office.untouchable <= 0.0 and jinyeong.vanish_left <= 0.0 and cheonhye.aloft_left <= 0.0 and not is_safe():
		last_foe = null
		super(amount)


## 공운루가 되돌려 준 피해. 보호막, 방패, 피해 감소를 모두 무시한다. 여러 번 때리는 스킬이 한꺼번에 되돌아오지는 않는다.
func take_turned(amount: float, attacker: Enemy) -> void:
	if dead or _invincible > 0.0 or office.untouchable > 0.0 or jinyeong.vanish_left > 0.0 or cheonhye.aloft_left > 0.0 or is_safe():
		return
	_invincible = Balance.HIT_INVINCIBLE_TIME
	last_foe = attacker
	super.take_sure_damage(amount)


func _lose(amount: float) -> void:
	luna.check()
	if luna.is_holding: # 굳건한 신앙: 체력 대신 MP가 줄고, MP가 다하면 쓰러진다.
		mp = maxf(mp - amount, 0.0)
		hurt.emit(amount / stats.max_hp())
		if mp <= 0.0:
			luna.is_holding = false
			super(hp)
		return
	if amount >= hp and shinwoo.holds(): # 상처 입은 자의 걸음
		amount = maxf(hp - 1.0, 0.0)
	if amount >= hp:
		if office.cheat_death() or unru.endure():
			return
		if terra.endure():
			hp = 1.0
			return
		if damyeon.endure() or pilhyeon.endure() or seonghyeon.endure() or seolui.endure() or werna.endure() or sienaid.endure() or anastasia.endure() or shinwoo.endure():
			return
		if inventory.effect("guardian") > 0.0 and not allies.is_empty():
			var ally: Summon = allies.pick_random()
			guarded.emit()
			ally.take_sure_damage(ally.hp)
			return
		if inventory.effect("last_stand") > 0.0 and _stand_ready:
			_stand_ready = false
			amount = hp - 1.0
			stood.emit()
	var before := hp
	if amount >= hp and luna.can_hold():
		hp = 0.0
		if not is_staggered():
			valentina.on_stagger()
			ruen.on_stagger() # 파도치는 가면으로도 벗어나지 못한다.
			matthias.on_stagger()
			callisto.on_stagger()
			_fall_apart()
		luna.hold()
	else:
		super(amount)
	if hp < before:
		struck.emit(before - hp, last_foe if is_instance_valid(last_foe) else null)
		hurt.emit((before - hp) / stats.max_hp())
		unru.on_hurt()
		seolui.on_hurt((before - hp) / stats.max_hp())
		sienaid.on_lost((before - hp) / stats.max_hp())
		sila.on_hurt((before - hp) / stats.max_hp())
		damyeon.absorb(before - hp)
		taehyeon.on_low(before)
	if dead:
		return
	yongin.on_lost()
	if crosses_line(before, hp):
		stagger()
	if before >= stats.max_hp() * 0.5 and is_low():
		office.on_low()
		yehyeon.on_low()


## 맞은 뒤의 짧은 무적이 끝났는지
func is_open() -> bool:
	return _invincible <= 0.0


func is_leaping() -> bool:
	return _leaping


## 투표로 쫓겨났거나 스스로 쓰러진다. 버티는 효과가 모두 듣지 않는다.
func give_up() -> void:
	luna.is_holding = false
	last_foe = null
	if not dead:
		super._lose(hp)


## 다인전: 쓰러졌다가 다시 일어난다.
func rise() -> void:
	dead = false
	hp = stats.max_hp() * Balance.REVIVE_HP
	mp = stats.max_mp()
	stagger_left = 0.0
	_bleed = 0.0
	radiance = 0
	_invincible = Balance.REVIVE_SAFE
	hero.rotation = 0.0
	hero.set_tint(Color.WHITE)


## 함께 싸우는 다른 사람과 그 아군까지 모두. 보스가 넓게 때릴 때 쓴다.
func company() -> Array[Fighter]:
	var list: Array[Fighter] = [self]
	list.append_array(allies)
	list.append_array(mates)
	return list


## 함께 싸우는, 서 있는 사람들
func people() -> Array[Player]:
	var list: Array[Player] = [self]
	for mate in mates:
		if mate is Player:
			list.append(mate)
	return list


## 이동 키를 누르고 있는지
func is_walking() -> bool:
	return Input.get_vector("move_left", "move_right", "move_up", "move_down") != Vector2.ZERO


## 의식의 세계에서 그 방향키를 방금 눌렀는지
func has_pressed(key: String) -> bool:
	return Input.is_action_just_pressed(key)


## 체력이 흐트러지는 선 아래로 내려가는지
func crosses_line(before: float, after: float) -> bool:
	var most := stats.max_hp()
	return Balance.STAGGER_HP_LINES.any(func(line): return before >= most * line and after < most * line)


## MP만 줄어든다. 이것으로는 바닥나지 않아 흐트러지지 않는다.
func lose_mp(amount: float) -> void:
	mp = maxf(mp - amount, minf(mp, 1.0))


## 내 스킬로 체력을 잃는다. 이것으로는 쓰러지지도 흐트러지지도 않고, 맞았을 때의 효과도 일어나지 않는다.
func lose_hp(amount: float) -> void:
	var before := hp
	hp = maxf(hp - amount, minf(hp, 1.0))
	taehyeon.on_low(before)
	yongin.on_lost()


## 마검ㅡ레바테인의 지속 피해. 막거나 줄이지 못하고 1에서 멈추며, 맞은 것으로 치지 않는다. 흐트러지는 선을 넘으면 흐트러진다.
func wither(amount: float) -> void:
	if dead:
		return
	luna.check()
	if luna.is_holding: # 굳건한 신앙: 체력 대신 MP가 줄지만, 이것으로는 다하지 않는다.
		lose_mp(amount)
		return
	var before := hp
	lose_hp(amount)
	if crosses_line(before, hp):
		stagger()


# --- 테크 ---

## 지금 그 별에 드는 운명점. 닉네임이 "조감"이면 넌 언젠가 잘 될거야는 0이다.
static func tech_cost(star: Dictionary) -> int:
	return 0 if star.id == "yj_someday" and SaveData.nickname == "조감" else int(star.cost)


## 별을 열고 운명점을 쓴다. 열 수 없으면 false.
func open_tech(star: Dictionary) -> bool:
	if not techs.is_reachable(star) or inventory.fate_points < tech_cost(star):
		return false
	inventory.fate_points -= tech_cost(star)
	gain_tech(star)
	Feats.learn(hero.skin(), star.id)
	return true


## 값을 치르지 않고 별을 연다.
func gain_tech(star: Dictionary) -> void:
	techs.open(star)
	terra.on_open(star)
	matthias.on_open(star)
	callisto.on_open(star)
	for stat: String in star.get("gain", {}):
		change_stats(stats.raise.bind(stat, star.gain[stat]))
	if star.has("stats"):
		change_stats(stats.raise_all.bind(star.stats))
	for effect: String in star.get("bonus", {}):
		change_stats(func(): stats.bonus[effect] += star.bonus[effect])
	sum_stats()
	jinyeong.on_open(star)
	take_spear()


## 스탯의 셈을 바꾸는 패시브를 옮겨 적는다.
func sum_stats() -> void:
	change_stats(func():
		stats.diagonal = techs.passive("diagonal")
		stats.tattoo = techs.passive("mat_tattoo") > 0.0
		stats.even = techs.passive("yj_survive")
		stats.emperor = int(techs.passive("chh_return")))


## 업적 보상: 시에나이드의 테크를 모두 열면 세이렌::유키노의 청정투척창이 열린다.
func take_spear() -> void:
	if "slay_siren" in SaveData.feat_gifts and not RolePlay.is_on() and not techs.has("srn_spear") and Skins.branch_of(Sienaid.ID).all(techs.has):
		techs.open(Techs.stars_for("skill_e").filter(func(star): return star.id == "srn_spear")[0])


## 이 판에서만 그 스킨을 입는다. 저장된 모습은 그대로다.
func wear(costume: String) -> void:
	look = look.merged({"costume": costume}, true)
	hero.set_look(look)
	hero.ready_motion()


## 테크 패시브의 값. 흐트러진 동안에는 봉인되어 0이다.
func passive(effect: String) -> float:
	return 0.0 if is_staggered() else techs.passive(effect)


## 적 하나를 쓰러뜨렸을 때 아이템이 나올 확률
func drop_chance() -> float:
	return maxf(Items.DROP_CHANCE + stats.perk("luck") + passive("luck") + passive("yj_butcher") + inventory.effect("luck") + Trials.bonus("drop") / 100.0 - Ember.dry(), 0.0)


## 지금 나가는 SPACE 공격. 흐트러지면 기본 공격으로 바뀐다.
func strike() -> String:
	if is_silenced() or rei.locks("attack"):
		return Techs.BASIC
	if is_staggered(): # 한신우의 미지의 검술은 흐트러져도 쓴다.
		return shinwoo.form(techs.strike) if shinwoo.is_using() else Techs.BASIC
	if terra.is_countering:
		return "yap"
	if terra.holy_left > 0.0:
		return "manifest"
	return pilhyeon.knife() if techs.strike == "knife" else taehyeon.lance() if techs.strike == Taehyeon.FORMS[0] else jinyeong.form(siren.form(sienaid.form(shinwoo.form(techs.strike))))


## 주화입마에 빠졌거나 몸을 숨기고 기다리는 동안에는 스킬을 쓸 수 없다.
func is_silenced() -> bool:
	return seolui.deviated > 0.0 or seonghyeon.hidden_left > 0.0


## 지금 그 키를 누르면 나가는 스킬의 별. 때에 따라 같은 키의 다음 스킬로 바뀐다.
func skill_on(key: String) -> Dictionary:
	return jaro.active(shinwoo.active(cheonhye.active(yehyeon.active(jinyeong.active(luna.active(callisto.active(matthias.active(valentina.active(ruen.active(unru.active(terra.active(techs.skill_on(riche.slot_of(key))))))))))))))


## 장착한 아이템이 지금 SPACE 스킬에 주는 효과. 기본 공격은 스킬이 아니라서 0이다.
func strike_gear(effect: String) -> float:
	return 0.0 if strike() == Techs.BASIC else inventory.effect(effect, Techs.owners(Techs.STRIKES[strike()]))


## 장착한 아이템이 Q/E/R 스킬에 주는 효과
func skill_gear(effect: String, skill: String) -> float:
	return inventory.effect(effect, Techs.owners(Techs.SKILLS[skill]))


## 지금 SPACE 공격의 쿨타임(초)
func strike_interval() -> float:
	var interval := stats.attack_interval(strike()) / Ember.swing()
	return interval if strike() == Techs.BASIC else maxf(interval * (1.0 - passive("cooldown")) * (1.0 - strike_gear("space_cooldown")) * (1.0 - strike_gear("cooldown")) * (1.0 - strike_gear("lantern") * lit) * taehyeon.strike_rest() * rin.strike_rest() * shinwoo.strike_rest() * dabi.rest(Techs.STRIKES[strike()].owner) * (1.0 - favor.value("guide")), Balance.COOLDOWN_MIN)


## SPACE 공격 쿨타임이 남은 비율(0~1)
func strike_wait() -> float:
	return clampf(_cooldown / strike_interval(), 0.0, 1.0)


func skill_wait(skill: String) -> float:
	if skill == "jin_iai":
		return jinyeong.draw_rest
	return _skill_waits.get(_wait_of(skill), 0.0)


## 쿨타임을 함께 쓰는 스킬이면 그 스킬의 이름. [Furioso-Replica]는 파도가 성을 무너트리듯과 함께 쓴다.
func _wait_of(skill: String) -> String:
	return "castle_fall" if skill == "replica" else "jr_nun" if skill == "jr_unhae" else "jr_howi" if skill == "jr_unhae_e" else Shinwoo.BLADE if skill in Shinwoo.BLADES else skill


func start_cooldown(skill: String) -> void:
	var wait := _full_cooldown(skill) * stats.skill_cooldown_mult() * (1.0 - passive("cooldown")) * (1.0 - skill_gear("cooldown", skill)) * (1.0 - skill_gear("key_cooldown", skill)) * cheonhye.rest(skill) * (1.0 - skill_gear("lantern", skill) * lit) * dabi.rest(Techs.owners(Techs.SKILLS[skill])) * (1.0 - favor.value("guide"))
	if wait <= Balance.COOLDOWN_MIN and _full_cooldown(skill) > 0.0: # 원래 쿨타임이 없는 스킬은 그대로 둔다.
		wait = Balance.COOLDOWN_MIN
		_motion_left = wait
	if skill == "quirk_cut":
		wait = maxf(wait, Balance.QUIRK_CUT_REST)
	_skill_waits[_wait_of(skill)] = wait


## 줄이는 효과를 넣기 전의 쿨타임(초)
func _full_cooldown(skill: String) -> float:
	if skill == "false_don":
		return Techs.SKILLS[skill].cooldown - taehyeon.don_rest()
	if skill == "body_cut":
		return Techs.SKILLS[skill].cooldown - inventory.effect("body_cut_rest")
	return damyeon.cooldown() if skill == "bookmark" else Techs.SKILLS[skill].cooldown


func shorten_cooldown(skill: String, time: float) -> void:
	_skill_waits[_wait_of(skill)] = maxf(skill_wait(skill) - time, 0.0)


## 악식의 시련: 방금 쓴 스킬의 쿨타임이 바로 돌아오기도 한다.
func try_again(skill: String) -> void:
	if skill_wait(skill) > Balance.COOLDOWN_MIN and randf() < Trials.bonus("again") / 100.0:
		reset_cooldown(skill)
		sisya.noted.emit("쿨타임 초기화")


func reset_cooldown(skill: String) -> void:
	_skill_waits[_wait_of(skill)] = 0.0


## 쿨타임이 거의 사라져도 앞 스킬의 동작이 끝나야 다음 스킬을 쓴다.
func is_in_motion() -> bool:
	return _motion_left > 0.0


## 쿨타임이 남은 비율(0~1)
func skill_wait_ratio(skill: String) -> float:
	if skill == "sharpen":
		return terra.sharpen_wait / float(Balance.SHARPEN_HITS)
	if skill == "jin_iai":
		return jinyeong.draw_rest / Balance.IAI_REST
	if skill in unru.used:
		return 1.0
	return clampf(skill_wait(skill) / maxf(_full_cooldown(skill), 0.1), 0.0, 1.0)


## 웨이브마다 새로 시작하는 것들
func start_wave(wave: int) -> void:
	inventory.block = (wave - 1) / 10
	inventory.set_wave(wave)
	_wave_time = 0.0
	is_revealed = false
	techs.start_wave()
	harden = 0
	office.start_wave(wave)
	terra.start_wave()
	unru.start_wave(wave)
	damyeon.start_wave()
	ruen.start_wave()
	valentina.start_wave()
	pilhyeon.start_wave()
	seolui.start_wave()
	seonghyeon.start_wave()
	jinyeong.start_wave()
	yehyeon.start_wave()
	mable.start_wave()
	sila.start_wave()
	riche.start_wave()
	callisto.start_wave()
	cheonhye.start_wave()
	timje.start_wave()
	anastasia.start_wave()
	yongin.start_wave()
	sisya.start_wave()
	eloise.start_wave()
	shinwoo.start_wave()
	jagong.start_wave()
	jaro.start_wave()
	yoru.start_wave()
	remiel.start_wave()
	matthias.start_wave()
	bond.start_wave()
	taehyeon.start_wave()
	rin.start_wave(wave)
	rei.clear()
	werna.start_wave()
	ceres.start_wave()
	sienaid.start_wave()
	siren.start_wave()
	vector.start_wave()
	dabi.start_wave()
	mat_gear.start_wave()
	stained_left = 0.0
	inked_left = 0.0
	shaded = 1.0
	hazed_left = 0.0
	is_entranced = false
	slowed = 0.0
	snared_left = 0.0
	charmed_left = 0.0
	boss_wet_left = 0.0
	boss_trapped_left = 0.0
	rusty_left = 0.0
	tangled_left = 0.0
	dimmed_left = 0.0
	crescendo = 0
	_bleed = 0.0
	radiance = 0
	_castling_used = false
	if Waves.starts_block(wave) or Rush.enters_block(wave):
		_stand_ready = true
		_calmed.clear()
		shinwoo.start_block()
	if wave % 10 != 0: # 은신: 10의 배수 웨이브에는 앞 웨이브의 처치 수가 이어진다.
		wave_kills = 0


## 웨이브를 마칠 때 오른 스탯의 이름들을 돌려준다.
func finish_wave(wave: int) -> Array[String]:
	var raised: Array[String] = []
	if wave % 10 == 1 or Rush.is_on(): # 연속 보스전에서는 보스를 잡을 때마다 오른다.
		if techs.passive("fianchetto") > 0.0:
			raised.append("agi")
		if techs.passive("castling") > 0.0:
			raised.append("str")
		if techs.passive("fork") > 0.0:
			raised.append(PlayerStats.ORDER.pick_random())
		if techs.passive("fury") > 0.0:
			raised.append("vit")
		if techs.passive("white_night") > 0.0:
			raised.append("pro")
		if techs.passive("sacrifice") > 0.0:
			raised.append("mag")
		if techs.passive("dust") > 0.0:
			raised.append("mag")
		if techs.passive("luna_prayer") > 0.0:
			raised.append("mag")
		if techs.passive("revealed") > 0.0:
			raised.append("agi")
		if techs.passive("dull_shout") > 0.0:
			raised.append("str")
		if techs.passive("ideal_touched") > 0.0:
			raised.append("str")
		if techs.passive("strongest") > 0.0:
			change_stats(stats.raise_all.bind(Balance.STRONGEST_RAISE))
		if techs.passive("srn_12002") > 0.0:
			change_stats(stats.raise_all.bind(Balance.SRN_12002_RAISE))
		if techs.passive("silver_finale") > 0.0:
			for stat in Rin.STATS:
				change_stats(stats.raise.bind(stat, Balance.FINALE_RAISE))
		if techs.passive("perfect_cut") > 0.0:
			for stat in Rei.STATS:
				change_stats(stats.raise.bind(stat, Balance.PERFECT_RAISE))
		if techs.passive("regained") > 0.0:
			for stat in Werna.STATS:
				change_stats(stats.raise.bind(stat, Balance.REGAINED_RAISE))
		if techs.passive("last_shot") > 0.0:
			for stat in Ceres.STATS:
				change_stats(stats.raise.bind(stat, Balance.LAST_SHOT_RAISE))
		if techs.passive("sie_vow") > 0.0:
			for stat in Sienaid.STATS:
				change_stats(stats.raise.bind(stat, Balance.SIE_VOW_RAISE))
		if techs.passive("last_salvation") > 0.0:
			for stat in Vector.STATS:
				change_stats(stats.raise.bind(stat, Balance.SALVATION_RAISE))
		if techs.passive("last_ember") > 0.0:
			for stat in Dabi.STATS:
				change_stats(stats.raise.bind(stat, Balance.EMBER_RAISE))
		if techs.passive("sila_token") > 0.0:
			for stat in Sila.STATS:
				change_stats(stats.raise.bind(stat, Balance.SILA_TOKEN_RAISE))
		if techs.passive("tj_arts") > 0.0:
			for stat in Timje.STATS:
				change_stats(stats.raise.bind(stat, Balance.TJ_ARTS_RAISE))
		if techs.passive("sis_sea") > 0.0:
			for stat in Sisya.STATS:
				change_stats(stats.raise.bind(stat, Balance.SIS_SEA_RAISE))
		if techs.passive("ana_visitor") > 0.0:
			for stat in Anastasia.STATS:
				change_stats(stats.raise.bind(stat, Balance.ANA_VISITOR_RAISE))
		if techs.passive("remi_third") > 0.0:
			for stat in Remiel.STATS:
				change_stats(stats.raise.bind(stat, Balance.REMI_THIRD_RAISE))
		if techs.passive("mab_step") > 0.0:
			change_stats(stats.raise.bind("agi", Balance.MAB_STEP_RAISE))
		if techs.passive("endless_hunt") > 0.0:
			for stat: String in Balance.ENDLESS_HUNT:
				change_stats(stats.raise.bind(stat, Balance.ENDLESS_HUNT[stat]))
		if techs.passive("ric_branch") > 0.0:
			for stat: String in Balance.RIC_BRANCH:
				change_stats(stats.raise.bind(stat, Balance.RIC_BRANCH[stat]))
	calm()
	office.finish_wave()
	terra.finish_wave()
	unru.finish_wave()
	damyeon.finish_wave()
	ruen.finish_wave()
	valentina.finish_wave()
	pilhyeon.finish_wave()
	seolui.finish_wave()
	seonghyeon.finish_wave()
	jinyeong.finish_wave()
	yehyeon.finish_wave()
	mable.finish_wave()
	sila.finish_wave()
	riche.finish_wave()
	callisto.finish_wave()
	cheonhye.finish_wave()
	timje.finish_wave()
	anastasia.finish_wave()
	yongin.finish_wave()
	sisya.finish_wave()
	eloise.finish_wave()
	shinwoo.finish_wave()
	jagong.finish_wave()
	jaro_prey.clear()
	jaro.finish_wave()
	yoru_trace.clear()
	yoru.finish_wave()
	remiel.finish_wave()
	matthias.finish_wave()
	taehyeon.finish_wave()
	rin.finish_wave()
	rei.clear()
	werna.finish_wave()
	luna.finish_wave()
	siren.finish_wave()
	vector.finish_wave()
	radiance = 0
	_bleed = 0.0
	change_stats(func():
		if pilhyeon.sheds():
			stats.raise("vit", 1)
		stats.boost.clear() # 웨이브 동안만 늘어난 스탯은 웨이브와 함께 끝난다.
		for stat in raised:
			stats.raise(stat, Balance.FIRST_WAVE_RAISE))
	return raised


## 아야오의 명암이 묻는다. 반대쪽이 묻으면 바뀐다.
func stain(tone: String) -> void:
	if passive("undefined") <= 0.0:
		stained = tone
		stained_left = Balance.STAINED_TIME


## 묻은 명암으로 달라지는, 주고받는 피해의 배수
func shade() -> float:
	if stained_left <= 0.0:
		return 1.0
	return 1.0 + (Balance.STAINED_POWER if stained == AyaoMob.LIGHT else -Balance.STAINED_POWER)


## 먹물 웅덩이를 밟고 있는 동안 매 프레임 부른다.
func ink() -> void:
	if passive("undefined") <= 0.0:
		inked_left = 0.15


## 보스 벡터의 물에 젖는다. 젖은 채 다비의 불에 맞으면 불은 덜 아프지만 증기가 터진다.
func drench(time: float) -> void:
	if passive("undefined") <= 0.0 and not werna.wards():
		boss_wet_left = time


## 보스 벡터의 물방울에 갇힌다. 움직이지 못하지만 공격은 할 수 있다.
func trap(time: float) -> void:
	if passive("undefined") <= 0.0 and not werna.wards():
		boss_trapped_left = time


## 보스 칼리스토의 간이 늑골에 갇혀 느려진다.
func cage(time: float) -> void:
	if passive("undefined") <= 0.0 and not werna.wards():
		snared_left = maxf(snared_left, time)


## 홀려서 time초 동안 who를 향해 걸어간다.
func charm(who: Node2D, time: float) -> void:
	if passive("undefined") <= 0.0:
		_charmed_by = who
		charmed_left = time


func _steer() -> Vector2:
	if rei.is_cut("control") and allies.is_empty(): # 제어 절단: 아군이 없으면 움직임이 뒤집힌다.
		return -super()
	if charmed_left <= 0.0 or not is_instance_valid(_charmed_by):
		return super()
	return position.direction_to(_charmed_by.position) if position.distance_to(_charmed_by.position) > 30.0 else Vector2.ZERO


## 보호막을 얻는다. 이미 있으면 더하지 않고 큰 쪽을 남긴다.
func raise_shield(amount: float, time: float) -> void:
	shield = maxf(shield, amount * (1.0 + inventory.effect("shield_more")))
	shield_left = maxf(shield_left, time)


## 인(仁)의 시련의 보상: 숙련 10마다 늘어나는 스킬 피해
func humanity() -> float:
	return Trials.bonus("jr_humanity") / 100.0 * floorf(stats.total("pro") / 10.0)


## 불인(不仁)의 시련의 보상: R 스킬 피해
func ruthless(skill: String) -> float:
	return Trials.bonus("yo_ruthless") / 100.0 if Techs.key_of(skill) == "skill_r" else 0.0


## 늘 붙어 있는 SPACE 스킬 피해의 배수
func space_power() -> float:
	if strike() == Techs.BASIC:
		return 1.0
	return (1.0 + passive("space_power") + unru.space_power() + cheonhye.space_power() + office.space_power() + seolui.space_power() + shinwoo.space_power()) * (1.0 + passive("skill_power")) * (1.0 + humanity()) * (1.0 + ruen.skill_power()) \
			* (1.0 + strike_gear("space_power")) * (1.0 + office.grudge * strike_gear("grudge")) * office.gale_power(strike_gear("gale_power")) * terra.owner_power(Techs.STRIKES[strike()].owner) * luna.skill_power(Techs.STRIKES[strike()].owner) * dabi.skill_power(Techs.STRIKES[strike()].owner) * sila.skill_power(Techs.STRIKES[strike()].owner) * remiel.skill_power(Techs.STRIKES[strike()].owner) * siren.sword_power(strike()) * unru.cast_power * seolui.skill_power() * riche.skill_power() * callisto.skill_power(Techs.STRIKES[strike()].owner) * cheonhye.skill_power()


## Q/E/R 스킬 피해의 배수
func key_power(skill: String) -> float:
	# 스톤 클러스트 스트라이크는 단순하고도 무식하게로 약해지지 않는다.
	var from_techs := 0.0 if skill == "stone" else passive("key_power")
	return (1.0 + from_techs + office.key_power(Techs.key_of(skill))) * (1.0 + passive("skill_power")) * (1.0 + humanity()) * (1.0 + ruen.skill_power()) \
			* (1.0 + skill_gear("key_power", skill)) * (1.0 + (skill_gear("q_power", skill) if Techs.key_of(skill) == "skill_q" else 0.0)) * (1.0 + office.grudge * skill_gear("grudge", skill)) * office.gale_power(skill_gear("gale_power", skill)) * (1.0 + ruthless(skill)) * terra.owner_power(Techs.owners(Techs.SKILLS[skill])) * luna.skill_power(Techs.owners(Techs.SKILLS[skill])) * dabi.skill_power(Techs.owners(Techs.SKILLS[skill])) * sila.skill_power(Techs.owners(Techs.SKILLS[skill])) * remiel.skill_power(Techs.owners(Techs.SKILLS[skill])) * sienaid.spear_power(skill) * unru.cast_power * seolui.skill_power() * riche.skill_power() * callisto.skill_power(Techs.owners(Techs.SKILLS[skill])) * cheonhye.skill_power() * eloise.key_power()


## 공격이나 스킬을 한 번 쓸 때마다 부른다. 한 번에 회복할 수 있는 한도가 새로 정해진다.
func ready_leech() -> void:
	_recovery_left = stats.max_hp() * Balance.RECOVERY_CAP
	_gear_left = stats.max_hp() * Balance.GEAR_LEECH_CAP
	riche.ready()
	callisto.ready()
	cheonhye.on_used()
	rei.ready_sip()
	siren.ready_sip()
	remiel.ready_sip()


## 리커버리 프로텍트: 실제로 깎은 체력의 일부를 회복한다. 쓰러뜨리고 남은 피해는 세지 않는다.
func recover(dealt: float) -> void:
	var amount := minf(dealt * passive("leech"), _recovery_left)
	if amount > 0.0:
		_recovery_left -= amount
		heal(amount)
	siren.sip(dealt)


## 장비의 "준 피해만큼 회복". 100웨이브를 넘기면 피해가 끝없이 커지므로 한 번에 회복하는 양에 한도를 둔다.
func gear_leech(amount: float) -> void:
	if amount <= 0.0:
		return
	if Ember.depth() > 0:
		amount = minf(amount, _gear_left)
		_gear_left -= amount
	heal(amount)


## 이번 웨이브가 시작된 뒤 지난 시간(초)
func wave_time() -> float:
	return _wave_time


## 가하는 모든 피해의 배수
func power() -> float:
	return (1.0 + card_power()) * (1.0 + passive("power") + office.power() + terra.power() + taehyeon.power() + rin.power() + rei.power() + ceres.power() + yehyeon.power() + cheonhye.power() + yongin.power()) * rei.hindered() * mable.hindered() * siren.hindered() * (1.0 + siren.power()) * (1.0 + office.queen_bonus()) * (1.0 + damyeon.rage()) * ruen.power() * (1.0 + valentina.power()) * (1.0 + matthias.power()) * (1.0 + riche.power()) * (1.0 + timje.power()) * (1.0 + sisya.power()) * (1.0 + eloise.power()) * (1.0 + shinwoo.power()) * (1.0 + jagong.power()) * (1.0 + anastasia.power()) * (1.0 + bond.power()) * (1.0 + pilhyeon.power()) * (1.0 + seonghyeon.grit()) * werna.power() * (1.0 + sienaid.power()) * (1.0 + favor.value("judge")) * shade() * (1.0 + chase * Balance.SALVATION_GAIN)


## 타오르는 시작과 배수진으로 늘어나는 피해의 비율
func card_power() -> float:
	var ratio: float = stats.perk("opening") if _wave_time < Balance.OPENING_TIME else 0.0
	return ratio + (stats.perk("brink") if hp <= stats.max_hp() * Balance.BRINK_LINE else 0.0)


## 불가의 온기: 가만히 있으면 1초마다 회복한다.
func _step_warmth(delta: float, is_moving: bool) -> void:
	if is_moving or stats.perk("warmth") <= 0.0:
		_still_time = 0.0
		return
	_still_time += delta
	if _still_time < Balance.WARMTH_DELAY + 1.0:
		return
	_still_time -= 1.0
	var before := hp
	heal(stats.max_hp() * stats.perk("warmth"))
	if hp > before:
		warmed.emit(hp - before)


## SPACE 스킬이 targets마리를 맞힐 때 곱하는 값. 도약, 억누름, 분함으로 얻은 추가 피해는 여기서 쓴다.
func strike_power(targets: int) -> float:
	if strike() == Techs.BASIC:
		return 1.0
	var power := space_power() * office.spend(targets > 0) * terra.spend_charge(targets > 0) * sienaid.spend_on_space(targets > 0)
	if targets >= 2:
		power *= 1.0 + passive("fork")
	if _leap_ready:
		_leap_ready = false
		power *= 1.0 + Balance.LEAP_BONUS
	return power


## 자유분방: 무작위 방향으로 도약한다.
func leap() -> void:
	dash(Vector2.from_angle(randf() * TAU) * Balance.LEAP_LENGTH, Balance.LEAP_TIME)
	_leaping = true
	_leap_ready = true


## is_flight이면 그동안 맵의 구조물을 넘어간다.
func dash(way: Vector2, time: float, is_flight := false) -> void:
	_is_flying = is_flight
	dash_velocity = way / time
	_dash_left = time


## 순간이동. 맵의 구조물을 넘어간다.
func blink(way: Vector2) -> void:
	position += way
	has_blinked = true


## 하던 돌진을 멈추고 그 자리로 순간이동한다.
func stop_at(at: Vector2) -> void:
	_dash_left = 0.0
	dash_velocity = Vector2.ZERO
	_leaping = false
	_is_flying = false
	blink(at - position)


## 같은 팀 사람이 쓰러져 있는 동안에만 붙는 업적 보상의 배수
func mourn(gift: String, sign := 1.0) -> float:
	return 1.0 + sign * Feats.gift(gift) / 100.0 if is_mourning else 1.0


func is_flying() -> bool:
	return _is_flying


## 지금 그 스킬에 드는 MP(줄이는 패시브를 넣기 전)
func skill_mp(star: Dictionary) -> float:
	if seonghyeon.is_free(star.get("key", "")) and not star.has("summon"):
		return 0.0
	if star.get("skill") == "stone" and harden >= Balance.HARDEN_MAX:
		return 0.0
	if damyeon.blind_left > 0.0 or siren.is_free():
		return 0.0
	if star.get("skill") == Anastasia.HEART and anastasia.heat >= 0.0: # 겨누기 시작할 때 이미 썼다.
		return 0.0
	if star.get("skill") == "srn_spear":
		return siren.spear_mp()
	if star.get("skill") == "bookmark":
		return damyeon.mp() * sisya.thrift() * eloise.thrift(star) * jagong.thrift(star)
	if terra.is_reusing(star.get("skill", "")):
		return Balance.REUSE_MP
	return Techs.skill_info(star).mp * sisya.thrift() * eloise.thrift(star) * jagong.thrift(star)


## 적이 쓰러질 때마다 부른다. 아군이 쓰러뜨린 적도 센다.
func count_kill() -> void:
	wave_kills += 1
	if stats.perk("reap") > 0.0:
		heal(stats.perk("reap"))
	office.on_kill()
	terra.on_kill()
	unru.on_kill()
	pilhyeon.on_kill()
	eloise.on_kill()
	var most := int(Trials.bonus("chase"))
	if most > 0:
		chase = mini(chase + 1, most)
		chase_left = Balance.SALVATION_TIME
	if techs.passive("shard") > 0.0:
		shards = mini(shards + 1, Balance.SHARD_MAX)


## MP가 줄어드는 패시브까지 넣은 실제 소모량
func mp_cost(amount: float) -> float:
	return amount * (1.0 - passive("mp_cost")) * (1.0 - inventory.effect("mp_cost")) * (1.0 - Trials.bonus("mp_cost") / 100.0)


## 스킬이 MP를 쓸 때 부른다. MP가 모자라면 쓰지 않고 false. 0이 되면 흐트러진다.
func use_mp(amount: float) -> bool:
	amount = mp_cost(amount)
	if amount <= 0.0:
		return true
	if mp < amount:
		return false
	mp -= amount
	var refund := amount * passive("mp_back")
	if mp <= 0.0:
		stagger()
	mp = minf(mp + refund, stats.max_mp())
	return true


# --- 상태 ---

## 흐트러짐: 이동속도와 시야가 절반이 되고 스킬과 패시브가 봉인된다.
## 스킬을 추가할 때는 is_staggered()가 true이면 발동하지 않게 하고, 패시브는 passive()로 읽는다.
## 캐슬링으로 아군과 자리를 바꾸거나, 얼룩진 파편을 쓰면 흐트러지지 않는다.
func stagger() -> void:
	if taehyeon.unbroken_left > 0.0 or remiel.steady_left > 0.0 or terra.steady_left > 0.0: # 꺾이지 않는 마음, 마지막 슬롯, 부숴지지 않는 옷
		return
	if luna.is_holding: # 이미 흐트러져 있고, 무엇으로도 벗어나지 못한다.
		return
	if yongin.iai_left > 0.0: # 벽력일섬이 끝나면 어차피 흐트러진다.
		return
	if stunned > 0.0: # 신경 손상으로 기절한 동안에는 미룬다.
		_stagger_after = true
		return
	if siren.undoes_stagger(): # 소녀의 첫 번째 비밀
		return
	valentina.on_stagger()
	var is_brother := matthias.on_stagger()
	var is_maestro := callisto.on_stagger()
	if ruen.on_stagger() and _calms("wave_mask"): # 파도치는 가면
		masked.emit()
		return
	if techs.has("ticket") and _calms("ticket"): # 황금 티켓
		valentina.noted.emit("황금 티켓")
		return
	if is_brother and _calms("mat_bro"): # 큰형님
		matthias.noted.emit("큰형님")
		return
	if is_maestro and _calms("cal_maestro"): # 마에스트로
		callisto.noted.emit("마에스트로")
		return
	if techs.has("yo_will") and _calms("yo_will"): # 집념
		yoru.noted.emit("집념")
		return
	if techs.passive("castling") > 0.0 and not _castling_used and not allies.is_empty():
		_castling_used = true
		stagger_left = 0.0
		var ally: Summon = allies.pick_random()
		var here := position
		position = ally.position
		ally.position = here
		castled.emit(ally)
		return
	if techs.passive("shard") > 0.0 and shards >= Balance.SHARD_COST:
		shards -= Balance.SHARD_COST
		stagger_left = 0.0
		restore_mp(Balance.SHARD_MP_RATIO)
		shattered.emit()
		return
	if inventory.effect("match") > 0.0:
		inventory.burn_match()
		stagger_left = 0.0
		matched.emit()
		return
	_drop()


## 용인::조감의 기절: 막거나 푸는 효과를 모두 무시하고 흐트러진다.
func faint() -> void:
	if dead or luna.is_holding:
		return
	valentina.on_stagger()
	matthias.on_stagger()
	callisto.on_stagger()
	ruen.on_stagger()
	_drop()


func _drop() -> void:
	stagger_left = maxf((damyeon.stagger_time() + pilhyeon.stagger_more() - seolui.stagger_less()) * (1.0 - Trials.bonus("calm") / 100.0) * (1.0 - inventory.effect("ana_calm")), 0.5)
	_fall_apart()
	staggered.emit()


## 흐트러지자마자 회복하는 별. 별마다 10웨이브에 한 번이고, 흐트러졌다가 풀린 것으로 친다. 이미 썼으면 false
func _calms(star: String) -> bool:
	if _calmed.has(star):
		return false
	_calmed[star] = true
	stagger_left = 0.0
	office.on_stagger()
	end_stagger()
	return true


## 흐트러지는 순간에 일어나는 일
func _fall_apart() -> void:
	pilhyeon.stage = "" # 무대화도 끝난다.
	office.on_stagger()
	terra.on_stagger()
	anastasia.on_stagger()
	stats.sealed = true
	reveal("ruen")


## 흐트러짐에서 벗어나는 순간에 일어나는 일
func end_stagger() -> void:
	office.on_stagger_end()
	damyeon.on_stagger_end()
	yehyeon.on_stagger_end()
	shinwoo.on_stagger_end()


## 입은 스킨이 costume이면 가린 얼굴을 드러낸다.
func reveal(costume: String) -> void:
	if hero.costume == costume:
		is_revealed = true


func is_staggered() -> bool:
	return stagger_left > 0.0 or luna.is_holding


## 무대에 섰거나 의식의 세계에 끌려가서 움직일 수 없는지
func is_held() -> bool:
	return is_entranced or pilhyeon.is_staging()


func move_speed() -> float:
	if run_pace >= 0.0:
		return run_pace
	if is_held() or boss_trapped_left > 0.0:
		return 0.0
	var base := stats.move_speed() * (1.0 + pilhyeon.speed()) * (1.0 + inventory.effect("speed") + mable.speed() + sila.speed() + jaro.speed() + (rush if rush_left > 0.0 else 0.0)) * rival_pace * Ember.pace()
	if is_staggered():
		return base if inventory.effect("rail") > 0.0 else base * Balance.STAGGER_SPEED_MULT
	base *= anastasia.drag() * (1.0 + unru.shawl_speed()) * (1.0 + valentina.speed())
	var speed := base * (1.0 + wave_kills * passive("stealth")) * (Balance.COWARD_SPEED_MULT if haste_left > 0.0 else 1.0) * (1.0 + office.speed() + terra.speed() + unru.speed() + ruen.speed() + taehyeon.speed() + rin.speed() + rei.speed() + werna.speed() + vector.speed() + dabi.speed() + cheonhye.speed() + timje.speed() + sisya.speed() + eloise.speed()) * rei.drag() * mable.drag() * siren.drag() * cheonhye.drag() * (1.0 + seolui.speed()) * yongin.ease(1.0 - slowed) * yongin.ease(Balance.SNARE_SPEED_MULT if snared_left > 0.0 else 1.0) * yongin.ease(1.0 - BossRin.TANGLE if tangled_left > 0.0 else 1.0) * yongin.ease(1.0 - BossRin.RUST if rusty_left > 0.0 else 1.0) * yongin.ease(1.0 - Balance.INK_SLOW if inked_left > 0.0 else 1.0)
	return maxf(speed, fastest_enemy * Balance.MARCH_LEAD) if passive("march") > 0.0 else speed


## 기본 이동속도에서 늘어난 비율
func speed_ratio() -> float:
	return maxf(move_speed() / Balance.BASE_MOVE_SPEED - 1.0, 0.0)


func sight() -> float:
	if run_pace >= 0.0:
		return Balance.TAG_SIGHT
	return stats.sight() * (Balance.STAGGER_SIGHT_MULT if is_staggered() else 1.0) * yongin.ease(Balance.DIM_SIGHT_MULT if dimmed_left > 0.0 else 1.0) * yongin.ease(Balance.HAZE_SIGHT_MULT if hazed_left > 0.0 else 1.0) * (1.0 + inventory.effect("sight")) * shaded * road_sight * smothered * damyeon.sight() * pilhyeon.sight() * luna.sight() * anastasia.sight()


## 정해진 양을 회복한다. 마력이 높을수록 많이 회복한다.
func gain_mp(amount: float) -> void:
	mp = minf(mp + amount * stats.mp_gain_mult() * (1.0 + inventory.effect("mp_gain") + pilhyeon.mp_gain()), stats.max_mp())


## 최대 MP의 비율로 회복한다. 비율로 적힌 회복은 마력으로 더 늘지 않는다.
func restore_mp(ratio: float) -> void:
	mp = minf(mp + stats.max_mp() * ratio, stats.max_mp())


## 스킬로 주는 회복의 배수. owner는 그 스킬의 주인
func care(owner := "") -> float:
	return 1.0 + inventory.effect("care", owner)


## 옥가락지: 내가 회복한 만큼의 절반을 아군도 회복한다.
func heal(amount: float) -> void:
	if shinwoo.holds(): # 가시덩굴이 감긴 동안에는 회복하지 못한다.
		return
	var before := hp
	super(minf(amount * (1.0 + inventory.effect("heal_more") + passive("somania") + (Trials.bonus("mending") + Feats.gift("mending")) / 100.0), heal_room))
	heal_room -= hp - before
	if not is_aided:
		healed += maxf(hp - before, 0.0)
	var share := (hp - before) * inventory.effect("shared_heal")
	if share > 0.0:
		for ally in allies:
			ally.heal(share)


## 나와 소환된 아군이 각자 최대 체력의 ratio만큼 회복한다.
func heal_all(ratio: float) -> void:
	if terra.dark_left > 0.0:
		terra.turned.emit(stats.max_hp() * ratio)
		return
	heal(stats.max_hp() * ratio)
	for ally in allies:
		ally.heal(ally.stats.max_hp() * ratio)


## 피스 사무소의 회복은 다인전의 같은 팀 사람에게도 절반만큼 닿는다.
func share_heal(ratio: float) -> void:
	if terra.dark_left > 0.0:
		return
	for friend in friends:
		friend.heal(friend.stats.max_hp() * ratio * Balance.BOND_HEAL)


## 최대 체력이 늘 수 있는 변경을 실행하고, 늘어난 만큼 체력을 회복한다.
func change_stats(change: Callable) -> void:
	var before := stats.max_hp()
	change.call()
	_mend(maxf(stats.max_hp() - before, 0.0)) # 아군과 나누는 회복이 아니다.
	# 줄었을 때도 최대치를 넘지 않게 맞춘다.
	hp = minf(hp, stats.max_hp())
	mp = minf(mp, stats.max_mp())
