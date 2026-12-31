class_name SirenSkills
extends SkillCaster
## 세이렌::유키노의 마검식과 흑조, 노래, 고통의 레퀴엠, 절망의 해협, 그리고 떠 있는 은빛 창.

const SPEAR := preload("res://assets/effects/srn_spear_float.png")
const SPEAR_FRAMES := 4
## 그림에 그려진 크기
const FLOW_DRAWN := 80.0
const CUT_DRAWN := 50.0
const TIDE_DRAWN := 120.0
const SONG_DRAWN := 100.0
const TELEPORT_DRAWN := 56.0
const SPEAR_DRAWN := 150.0

var _spears: Array[Dictionary] = [] ## 떠 있는 창 {left, power}
var _swans: Array[Dictionary] = [] ## 날아가는 흑조 {at, way, left}
var _swan_wait := 0.0
var _song_wait := 0.0
var _passed := 0.0


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	_player.siren.noted.connect(func(text): game.note(text, Siren.DESPAIR))
	_player.siren.unveiled.connect(func():
		_play("srn_requiem", _middle(), 0.0, 1.6)
		_game.flash(Siren.WATER, 0.35, 0.25))
	game.danger.recoiled.connect(_on_recoil)


func _process(delta: float) -> void:
	super(delta)
	if _is_copy:
		return
	_passed += delta
	var siren := _player.siren
	siren.is_fighting = _game.foes_left() > 0
	if _player.dead or not siren.is_fighting:
		_swans.clear()
		if _player.dead:
			_spears.clear()
	else:
		_step_swans(delta)
		_step_song(delta)
	queue_redraw()


func _draw() -> void:
	super()
	for swan in _swans:
		Flights.draw_swan(self, swan, _passed)
	for i in _spears.size():
		draw_spear(self, _spear_at(i), i, _passed, _spears[i].power < 1.0)


## 떠 있는 창 하나. 다인전의 다른 사람 것도 이것으로 그린다.
static func draw_spear(on: CanvasItem, at: Vector2, index: int, time: float, is_copied: bool) -> void:
	on.draw_set_transform(at.round())
	on.draw_texture_rect_region(SPEAR, Rect2(-10, -24, 20, 48), Rect2(int(time * 6.0 + index) % SPEAR_FRAMES * 20, 0, 20, 48), COPY_TINT if is_copied else Color.WHITE)
	on.draw_set_transform(Vector2.ZERO)


# --- SPACE ---

## SPACE 공격을 할 때마다 부른다. 마검식은 다음 순서로 넘어간다.
func on_strike(strike: String) -> void:
	if strike in Siren.FORMS:
		_player.siren.next_form()


## 마검식의 연출. 아군이 쓰면 흐리다.
func draw_strike(strike: String, origin: Vector2, direction: Vector2, reach: float, gray: bool) -> void:
	reach *= Techs.STRIKES[strike].reach
	var mirrored := direction.x < 0.0
	match strike:
		"srn_flow": _game.effects.play(strike, origin, direction.angle(), 1.0, gray, mirrored)
		"srn_cut": _game.effects.play(strike, origin, direction.angle(), reach / CUT_DRAWN, gray, mirrored)
		"srn_tide":
			var length := reach * Balance.THRUST_REACH
			_game.effects.play(strike, origin + direction * length / 2.0, direction.angle(), length / TIDE_DRAWN, gray, mirrored)


## 흘려내기: 바라보는 쪽으로 미끄러지며 공격을 피한다. 피해가 없어서, 다음 공격이 세지는 효과를 쓰지 않는다.
func flow() -> void:
	_player.siren.flow_left = Balance.SRN_FLOW_TIME
	_player.dash(_player.facing * Techs.STRIKES.srn_flow.step, Balance.SRN_FLOW_SLIDE)
	draw_strike("srn_flow", _middle() + _player.facing * FLOW_DRAWN * 0.25, _player.facing, Balance.ATTACK_RANGE, false)


## 절망의 레이피어: SPACE 공격에 맞은 적마다 한 번 더 찌른다.
func pierce(enemies: Array[Enemy]) -> void:
	var share := _player.passive("srn_rapier")
	if share <= 0.0:
		return
	for enemy in enemies:
		if enemy in _game.enemies:
			_play("srn_rapier", enemy.position + Vector2(0, -9), _player.facing.angle())
			_game.extra_hit_from("srn_rapier", enemy, _stats.roll_damage("str", 1, share) * _player.power(), EXTRA_COLOR)


# --- 흑조와 노래 ---

func _step_swans(delta: float) -> void:
	_swan_wait = maxf(_swan_wait - delta, 0.0)
	if _player.passive("srn_swan") > 0.0 and _swan_wait <= 0.0 and _game._sees_enemy():
		_swan_wait = Balance.SRN_SWAN_EVERY
		var first := randf() * TAU
		for i in Balance.SRN_SWAN_COUNT:
			var way := Vector2.from_angle(first + TAU * i / Balance.SRN_SWAN_COUNT)
			_swans.append({"at": _middle(), "way": way, "left": Balance.SRN_SWAN_TIME})
			_game.effects.launch("swan", _middle(), [way, Balance.SRN_SWAN_TIME])
	for swan in _swans:
		swan.left -= delta
		swan.at += swan.way * Balance.SRN_SWAN_SPEED * delta
		for enemy in _game.enemies:
			if not enemy.is_thing and not enemy.ills.swan and enemy.body().any(func(at): return at.distance_to(swan.at) <= Balance.SRN_SWAN_REACH + Enemy.RADIUS):
				enemy.ills.swan = true
				_play("srn_feather", enemy.position + Vector2(0, -12))
	_swans = _swans.filter(func(swan): return swan.left > 0.0)


## 잠의 노래: 닿을 적이 있을 때 퍼진다.
func _step_song(delta: float) -> void:
	_song_wait = maxf(_song_wait - delta, 0.0)
	if _player.passive("srn_song") <= 0.0 or _song_wait > 0.0:
		return
	var radius := Balance.SRN_SONG_RADIUS * (1.0 + _player.inventory.effect("song_reach"))
	var near := _game.enemies.filter(func(enemy): return not enemy.is_thing and enemy.position.distance_to(_player.position) <= radius + Enemy.RADIUS)
	if near.is_empty():
		return
	_song_wait = Balance.SRN_SONG_EVERY
	_game.effects.play_behind("srn_song", _middle(), radius / SONG_DRAWN)
	for enemy: Enemy in near:
		enemy.ills.song = Balance.SRN_SONG_TIME


# --- PTSD ---

## 괴로워하던 적이 제 공격에 스스로 맞았다.
func _on_recoil(enemy: Enemy) -> void:
	if enemy not in _game.enemies:
		return
	_game._note_at(enemy, "PTSD", -56.0)
	_play("srn_rapier", enemy.position + Vector2(0, -9), PI / 2)
	_game.extra_hit(enemy, Piece.dice(1, enemy.damage) * Balance.BETRAY_POWER, Siren.DESPAIR)


# --- Q, E, R ---

## 책갈피로 베낀 파도. 마검식의 3타와 같은 자리를 때린다.
func _cast_srn_tide() -> void:
	var form: Dictionary = Techs.STRIKES.srn_tide
	var length: float = _range() * form.reach * Balance.THRUST_REACH
	_play("srn_tide", _middle() + _player.facing * length / 2.0, _player.facing.angle(), length / TIDE_DRAWN, false, _player.facing.x < 0.0)
	for enemy in _in_front(length, form.half_width):
		_hit("srn_tide", enemy, _stats.roll_damage("mag") * form.mult, _player.facing * form.push)

## 시야 안의 적과, 시야 밖이어도 화면에 드러나 있는 적
func _on_screen() -> Array[Enemy]:
	var seen := _seen()
	var half := _game.get_viewport_rect().size / _game._camera.zoom / 2.0
	for enemy in _game.enemies:
		var gap := (enemy.position - _player.position).abs()
		if enemy not in seen and (enemy.always_seen or enemy.revealed) and gap.x <= half.x and gap.y <= half.y:
			seen.append(enemy)
	return seen.filter(func(enemy): return not enemy.is_thing)


## Teleportation: 둘레의 적을 데리고 앞으로 옮겨 간다. 보스와 칸에 서는 기물은 따라오지 않는다.
func _cast_srn_teleport() -> void:
	var from := _player.position
	var near := _in_circle(_middle(), Balance.SRN_TELEPORT_RADIUS).filter(func(enemy): return not enemy.is_thing)
	_play("srn_teleport", from, 0.0, Balance.SRN_TELEPORT_RADIUS / TELEPORT_DRAWN)
	var ride := _player.facing * Balance.SRN_TELEPORT_LENGTH
	_player.blink(ride)
	_play("srn_teleport", _player.position, 0.0, Balance.SRN_TELEPORT_RADIUS / TELEPORT_DRAWN)
	for enemy: Enemy in near:
		if not enemy.is_boss:
			_game.danger.clear(enemy)
			if not enemy.on_board:
				_carry(enemy, ride)
		var share := Balance.SRN_TELEPORT_POWER_BOSS if enemy.is_boss else Balance.SRN_TELEPORT_POWER
		if not _is_copy:
			_player.siren.on_hit(enemy)
		_game.extra_hit(enemy, enemy.hp * _time(share), TerraSkills.SURE_COLOR)


## 다인전의 손님은 몹의 자리를 바꿀 수 없어, 같은 거리만큼 밀려 가게 한다.
func _carry(enemy: Enemy, ride: Vector2) -> void:
	if _game._is_guest():
		enemy.knockback = ride.normalized() * sqrt(2.0 * Enemy.FRICTION * ride.length())
	else:
		enemy.position = _game.to_land(enemy.position + ride)


## 고통의 레퀴엠
func _cast_srn_requiem() -> void:
	_game.shake(2.0)
	for enemy in _on_screen():
		_play("srn_requiem", enemy.position + Vector2(0, -9))
		Siren.engrave(enemy, roundi(_time(Balance.SRN_REQUIEM)))


## 절망의 해협: 새겨진 [절망]이 깊을수록 크게 다친다.
func _cast_srn_strait() -> void:
	var targets := _on_screen()
	_game.aimed = targets.size()
	_game.shake(6.0)
	_game.flash(Siren.DESPAIR, 0.35, 0.3)
	for enemy in targets:
		var depth := enemy.ills.despair
		var power := 1.0
		for line: int in Balance.SRN_STRAIT_MORE:
			if depth >= line:
				power += Balance.SRN_STRAIT_MORE[line]
		_play("srn_strait", enemy.position + Vector2(0, -36), 0.0, 1.0)
		if depth >= Balance.SRN_STRAIT_SLOW_LINE:
			enemy.ills.strait = _time(Balance.SRN_STRAIT_TIME)
		var is_down := _hit("srn_strait", enemy, _stats.roll_damage("mag") * Balance.SRN_STRAIT_POWER * power, Vector2.ZERO)
		if not is_down and depth > Balance.SRN_STRAIT_SURE_LINE:
			var share := Balance.SRN_STRAIT_SURE_BOSS if enemy.is_boss else Balance.SRN_STRAIT_SURE
			is_down = _game.extra_hit_from("srn_strait", enemy, enemy.max_hp * _time(share) * (depth - Balance.SRN_STRAIT_SURE_LINE), TerraSkills.SURE_COLOR)
		if not is_down:
			enemy.ills.despair /= 2


## 청정투척창: 다시 부르면 새 창으로 바뀐다. 베껴 부른 창도 같은 자리에 뜬다.
func _cast_srn_spear() -> void:
	if _is_copy:
		_game.siren_skills.raise_spears(1, _player.damyeon.copy_ratio())
	else:
		raise_spears(_player.siren.spear_count(), 1.0)


func raise_spears(count: int, power: float) -> void:
	_spears.clear()
	for i in count:
		_spears.append({"left": Balance.SRN_SPEAR_HITS, "power": power})
		_play("srn_feather", _spear_at(i), 0.0, 0.8)


func spears() -> int:
	return _spears.size()


## 떠 있는 창들이 앞으로 더 던져질 횟수
func spear_hits() -> int:
	return _spears.reduce(func(most, spear): return maxi(most, spear.left), 0)


func _spear_at(index: int) -> Vector2:
	return _player.position + spear_spot(index, _spears.size(), _passed)


## 발에서 잰, 떠 있는 창의 자리
static func spear_spot(index: int, count: int, time: float) -> Vector2:
	var side: float = (index - (count - 1) / 2.0) * 20.0
	return Vector2(side, -46.0 + absf(side) * 0.3 + sin(time * 3.0 + index) * 2.0)


## SPACE 스킬을 쓸 때마다 창마다 가까운 적을 하나씩 찌른다. [절망]은 새기지 않는다.
func throw_spears() -> void:
	if _spears.is_empty() or _player.is_staggered():
		return
	var near := _seen().filter(func(enemy): return not enemy.is_thing)
	near.sort_custom(func(a, b): return a.position.distance_squared_to(_player.position) < b.position.distance_squared_to(_player.position))
	if near.is_empty():
		return
	for i in _spears.size():
		var enemy: Enemy = near[i % near.size()]
		var spear := _spears[i]
		spear.left -= 1
		if enemy not in _game.enemies:
			continue
		var from := _spear_at(i)
		var way := from.direction_to(enemy.position + Vector2(0, -9))
		_play("srn_spear", enemy.position + Vector2(0, -9) - way * SPEAR_DRAWN * 0.2, way.angle(), 0.5)
		_strike_extra(enemy, _stats.roll_damage("mag") * Balance.SRN_SPEAR_POWER * spear.power * _stats.skill_mult() * _player.key_power("srn_spear"))
	_spears = _spears.filter(func(spear): return spear.left > 0)
