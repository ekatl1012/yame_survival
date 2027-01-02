class_name DamyeonSkills
extends SkillCaster
## 이담연의 SPACE, Q/E/R 스킬과 기초 마법, 책갈피로 베낀 스킬, 그리고 별빛의 정령.

const LIGHT := Color("ffe9a8")
const SPIRIT_COLORS := [Color("fffbe6"), Color("ffe08a"), Color("d8a840")]
const QUOTE := "나의 손으로 잘라낼 수 있다면…"

var _copies := {} ## 책갈피가 쓰는, 주인마다의 스킬
var _spirit := Vector2.ZERO ## 별빛의 정령이 떠 있는 자리
var _spirit_wait := Balance.STARLIGHT_EVERY
var _time_passed := 0.0
var _blind_wait := 0.0


func _init(game: Game) -> void:
	super(game)
	for id: String in ["chess", "office", "terra", "unru", "ruen", "pilhyeon", "seolui", "seonghyeon", Jinyeong.ID, Yehyeon.ID, Mable.ID, Sila.ID, Riche.ID, Callisto.ID, Cheonhye.ID, Timje.ID, Anastasia.ID, Yongin.ID, Sisya.ID, Eloise.ID, Shinwoo.ID, Jagong.ID, Jaro.ID, Yoru.ID, Remiel.ID, Matthias.ID, "taehyeon", "rin", "rei", "werna", "ceres", Luna.ID, Sienaid.ID, Siren.ID, Vector.ID, Dabi.ID, Valentina.ID]:
		var caster: SkillCaster = {"chess": ChessSkills, "office": OfficeSkills, "terra": TerraSkills, "unru": UnruSkills, "ruen": RuenSkills, "pilhyeon": PilhyeonSkills, "seolui": SeoluiSkills, "seonghyeon": SeonghyeonSkills, Jinyeong.ID: JinyeongSkills, Yehyeon.ID: YehyeonSkills, Mable.ID: MableSkills, Sila.ID: SilaSkills, Riche.ID: RicheSkills, Callisto.ID: CallistoSkills, Cheonhye.ID: CheonhyeSkills, Timje.ID: TimjeSkills, Anastasia.ID: AnastasiaSkills, Yongin.ID: YonginSkills, Sisya.ID: SisyaSkills, Eloise.ID: EloiseSkills, Shinwoo.ID: ShinwooSkills, Jagong.ID: JagongSkills, Jaro.ID: JaroSkills, Yoru.ID: YoruSkills, Remiel.ID: RemielSkills, Matthias.ID: MatthiasSkills, "taehyeon": TaehyeonSkills, "rin": RinSkills, "rei": ReiSkills, "werna": WernaSkills, "ceres": CeresSkills, Luna.ID: LunaSkills, Sienaid.ID: SienaidSkills, Siren.ID: SirenSkills, Vector.ID: VectorSkills, Dabi.ID: DabiSkills, Valentina.ID: ValentinaSkills}[id].new(game, true)
		_copies[id] = caster
		add_child(caster)
	var damyeon := _player.damyeon
	damyeon.noted.connect(func(text): game.note(text))
	damyeon.bookmarked.connect(_on_bookmarked)
	damyeon.unveiled.connect(_on_unveiled)


## 책갈피에 꽂힌 스킬을 쓴다.
func cast_page(skill: String) -> void:
	_game.effects.play("page", _player.position + Vector2(0, -36))
	_player.hero.act("bookmark")
	if skill in Damyeon.BASICS:
		cast(skill)
		return
	var owner: String = Techs.SKILLS[skill].owner
	_copies[owner if _copies.has(owner) else "terra" if owner in Terra.PEOPLE else "office"].cast(skill)


# --- 빛 ---

## 질량부여: 빛광선이 맞을 때 MP를 조금 더 써서 무겁게 한다. 모자라면 false.
func pay_mass() -> bool:
	if _player.strike_gear("free_mass") > 0.0:
		return true
	return _player.mp > _player.mp_cost(Balance.MASS_MP) and _player.use_mp(Balance.MASS_MP)


## 고속이동: 빛이 되어 가로지른다.
func _cast_lightstep() -> void:
	var length := _range() * Balance.LIGHTSTEP_REACH
	_player.office.untouchable = maxf(_player.office.untouchable, Balance.LIGHTSTEP_TIME + 0.1)
	_play("lightstep", _middle(), _player.facing.angle(), length / 148.0)
	_player.dash(_player.facing * length, Balance.LIGHTSTEP_TIME, true)
	for enemy in _in_front(length, 16.0):
		_hit("lightstep", enemy, _stats.roll_damage("mag") * 2, Vector2.ZERO)


## 성스러운 목소리: 금빛 글줄이 고리로 퍼진다.
func _cast_voice() -> void:
	_play("voice", _middle(), 0.0, _player.sight() / 100.0)
	for enemy in _seen():
		enemy.ills.hushed = Balance.VOICE_TIME
		_hit("voice", enemy, _stats.roll_damage("mag") * 1.5, Vector2.ZERO)


## 별똥별: 가까운 적부터 하나씩 떨어진다.
func _cast_meteor() -> void:
	var count := Balance.METEORS + int(_player.skill_gear("more_meteors", "meteor"))
	var targets := _closest()
	var struck := {}
	for i in count:
		var target: Variant = targets[i % targets.size()] if not targets.is_empty() else null
		var at: Vector2 = target.position if is_instance_valid(target) else _player.position + Vector2.from_angle(randf() * TAU) * randf_range(20.0, 70.0)
		_fall(at, func():
			for enemy in _in_circle(at + Vector2(0, -7), Balance.METEOR_RADIUS):
				var ratio := 0.5 if struck.has(enemy) else 1.0
				struck[enemy] = true
				_hit("meteor", enemy, _stats.roll_damage("mag") * 1.2 * ratio, Vector2.ZERO))
		if not await _wait(Balance.HIT_GAP):
			return


## 별 하나가 떨어진 뒤 land를 부른다.
func _fall(at: Vector2, land: Callable) -> void:
	_play("meteor", at + Vector2(0, -34))
	if await _wait(0.26):
		_game.shake(1.5)
		land.call()


func _closest() -> Array[Enemy]:
	var list := _seen()
	list.sort_custom(func(a, b): return a.position.distance_to(_player.position) < b.position.distance_to(_player.position))
	return list


## 지식나무의 가지: 가지가 자라 도끼가 되고, 앞을 크게 휩쓴다.
func _cast_branch() -> void:
	var reach := _range() * Balance.BRANCH_REACH
	_game.note(QUOTE, LIGHT)
	_play(_player.hero.fx("branch"), _middle(), _player.facing.angle(), reach / 116.0)
	if not await _wait(0.22):
		return
	_game.shake(7.0)
	for enemy in _game.targets_in_arc(_middle(), _player.facing, reach):
		_hit("branch", enemy, _stats.total("mag") + _stats.roll_damage("mag") * 3, _player.facing * 260.0)


# --- 기초 마법 ---

## 염력: 가장 가까운 적과 그 둘레를 밀쳐낸다.
func _cast_telekinesis() -> void:
	var target := _nearest(_seen())
	var center := target.position + Vector2(0, -7) if target else _middle() + _player.facing * _range()
	_play("telekinesis", center)
	for enemy in _in_circle(center, 30.0):
		_hit("telekinesis", enemy, _stats.roll_damage("mag") * 1.5, _player.position.direction_to(enemy.position) * 300.0)


## 작은 불꽃
func _cast_kindle() -> void:
	var target := _nearest(_seen())
	if target == null:
		_play("kindle", _middle() + _player.facing * _range())
		return
	_shoot("kindle", target, func(enemy: Enemy, way: Vector2):
		_play("kindle", enemy.position + Vector2(0, -9))
		var before := enemy.hp
		if not _hit("kindle", enemy, _stats.roll_damage("mag") * 2, way * 100.0) and enemy in _game.enemies:
			enemy.ills.add_burn((before - enemy.hp) * Balance.BURN_RATIO, true))


## 스파크: 가까운 적 셋을 잠깐 기절시킨다.
func _cast_sparks() -> void:
	var targets := _closest().slice(0, 3)
	_game.aimed = targets.size()
	for enemy: Enemy in targets:
		_play("sparks", enemy.position + Vector2(0, -14))
		enemy.stun(0.2 if enemy.is_boss else 0.5)
		_hit("sparks", enemy, _stats.roll_damage("mag"), Vector2.ZERO)


# --- 패시브와 아이템 ---

## 만상서고의 티끌: 책이 잠깐 열리고 모두 멈춘다.
func _on_bookmarked() -> void:
	_game.note("만상서고의 티끌", LIGHT)
	_game.flash(Color("08060c"), 0.45, 0.85)
	for enemy in _seen():
		enemy.stun(Balance.DUST_STOP_BOSS if enemy.is_boss else Balance.DUST_STOP)


## 기초 마법서: SPACE 스킬이 맞으면 가끔 가장 가까운 적을 한 번 더 친다.
func on_space_hit() -> void:
	if randf() >= _player.strike_gear("primer"):
		return
	var target := _nearest(_seen())
	if target:
		_shoot("starlight", target, func(enemy: Enemy, _way: Vector2): _strike_extra(enemy, _stats.roll_damage("mag")))


## 성스러운 빛의 마법서: Q, E, R 스킬을 쓸 때마다 별똥별이 하나 떨어진다.
func holy_star() -> void:
	if _player.inventory.effect("holy_star") <= 0.0:
		return
	var target := _nearest(_seen())
	if target:
		var at := target.position
		_fall(at, func():
			for enemy in _in_circle(at + Vector2(0, -7), Balance.METEOR_RADIUS):
				_strike_extra(enemy, _stats.roll_damage("mag") * 1.5))


## 격노 함께: 웨이브가 시작된 뒤 잠깐 동안 내 스킬이 아군에게도 맞는다.
func scorch_allies(is_hit: Callable) -> void:
	if _player.damyeon.rage() <= 0.0 or not _game.is_skill_out:
		return
	for ally: Summon in _game.summons.duplicate():
		if is_hit.call(ally.position + Vector2(0, -7)):
			ally.take_damage(_stats.plain_damage("mag"))


func _on_unveiled(on: bool) -> void:
	_game.note("육안" if on else "안대", Color("8fd0ff"))
	_player.hero.set_unveiled(on)
	_blind_wait = 0.6
	if on:
		_game.flash(Color("bfe4ff"), 0.5, 0.7)


## 아오와 아카: 끌어당긴 뒤 밀쳐낸다.
func _pull_and_push() -> void:
	var center := _middle()
	var radius := _range() * 2.2
	_play(_player.hero.fx("ao"), center)
	for enemy in _in_circle(center, radius):
		_copies.office.pull(enemy)
	if not await _wait(0.45):
		return
	center = _middle()
	_play(_player.hero.fx("aka"), center)
	_game.shake(4.0)
	for enemy in _in_circle(center, radius * 0.7):
		_strike_extra(enemy, _stats.roll_damage("mag") * 2)
		if enemy in _game.enemies and not enemy.is_boss:
			enemy.knockback = center.direction_to(enemy.position) * 380.0


func _process(delta: float) -> void:
	super(delta)
	_time_passed += delta
	if _player.dead:
		return
	if _player.damyeon.blind_left > 0.0:
		_blind_wait -= delta
		if _blind_wait <= 0.0:
			_blind_wait = Balance.BLINDFOLD_EVERY
			_pull_and_push()
	if _player.passive("starlight") > 0.0:
		_step_spirit(delta)
	queue_redraw()


func _step_spirit(delta: float) -> void:
	var home := _player.position + spirit_spot(_time_passed)
	_spirit = home if _spirit.distance_to(home) > 160.0 else _spirit.lerp(home, minf(delta * 6.0, 1.0))
	_spirit_wait -= delta
	if _spirit_wait > 0.0:
		return
	var target := _nearest(_seen())
	if target:
		_spirit_wait = Balance.STARLIGHT_EVERY
		_shoot("starlight", target, func(enemy: Enemy, _way: Vector2): _strike_extra(enemy, _stats.roll_damage("mag", 1, _player.passive("starlight"))), _spirit)


func _draw() -> void:
	super()
	if _player.dead or _player.passive("starlight") <= 0.0:
		return
	draw_spirit(self, _spirit.round(), _time_passed)


## 정령이 떠 있으려는, 발에서 잰 자리
static func spirit_spot(time: float) -> Vector2:
	return Vector2(cos(time * 1.1) * 20.0, -34.0 + sin(time * 2.3) * 4.0)


static func draw_spirit(on: CanvasItem, at: Vector2, time: float) -> void:
	var long := 4 if fmod(time, 0.8) < 0.4 else 3
	for i in range(long, 0, -1): # 십자 별
		var color: Color = SPIRIT_COLORS[mini(i - 1, 2)]
		for side: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			on.draw_rect(Rect2(at + side * i, Vector2.ONE), color)
	on.draw_rect(Rect2(at - Vector2.ONE, Vector2.ONE * 3), SPIRIT_COLORS[1])
	on.draw_rect(Rect2(at, Vector2.ONE), Color.WHITE)
