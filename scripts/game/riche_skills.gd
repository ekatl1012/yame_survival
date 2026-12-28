class_name RicheSkills
extends SkillCaster
## 리케 옐바냐의 스킬: 열쇠 휩쓸기, 유물 도벽, 열쇠파 펜던트, 지식을 담아.
## 보스 리케가 내 발밑에 떨어뜨린 열쇠와 미끼도 여기서 그린다.

const SWEEP_DRAWN := 78.0 ## 그림 속 반지름
const STEAL_DRAWN := 60.0
const PENDANT_DRAWN := 56.0
const KNOW_DRAWN := 96.0
const REAL_KEY := preload("res://assets/ui/ric_real_key.png")
const FAKE_KEY := preload("res://assets/ui/ric_fake_key.png")

var _was_drawn := false


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	_player.riche.noted.connect(func(text): game.note(text, Riche.LIGHT))
	_player.riche.hid.connect(func(): game.unru_skills.hide_player(Balance.RIC_KYNEE_TIME))
	_player.riche.burst.connect(func(at):
		game.effects.play("ric_pendant", at, 0.0, 0.5)
		game.shake(3.0))
	_player.riche.spilled.connect(game.scatter_item)
	_player.riche.picked.connect(game.lose_drop)
	_player.riche.robbed.connect(func(item, amount):
		if game.boss is BossRiche:
			game.ask(game.boss, "riche_took", [item, amount]))


## 열쇠 휩쓸기: 커진 열쇠를 낮게 휘둘러 앞쪽 넓은 반원을 쓸고 밀쳐 낸다.
func _cast_ric_sweep() -> void:
	var at := _middle()
	var way := _player.facing
	var radius := _range() * Balance.RIC_SWEEP_REACH
	_play("ric_sweep", at, way.angle(), radius / SWEEP_DRAWN, false, way.x < 0.0)
	_game.shake(2.0)
	var angle := deg_to_rad(Balance.RIC_SWEEP_ANGLE)
	var targets := _game.targets_in(func(spot: Vector2): return spot.distance_to(at) <= radius + Enemy.RADIUS and (spot.distance_to(at) <= 14.0 or absf(way.angle_to(spot - at)) <= angle))
	for enemy in targets:
		_hit("ric_sweep", enemy, _stats.roll_damage("str") + _stats.roll_damage("pro") + Balance.RIC_SWEEP_FLAT, at.direction_to(enemy.position) * 190.0)


## 유물 도벽: 손을 뻗어 앞쪽을 낚아챈다. 보스를 쓰러뜨리면 보상이 좋아지는 것은 Game.mark_theft가 정한다.
func _cast_ric_steal() -> void:
	var at := _middle()
	var way := _player.facing
	var radius := _range() * Balance.RIC_STEAL_REACH
	_play("ric_steal", at, way.angle(), radius / STEAL_DRAWN, false, way.x < 0.0)
	var angle := deg_to_rad(Balance.RIC_STEAL_ANGLE)
	var targets := _game.targets_in(func(spot: Vector2): return spot.distance_to(at) <= radius + Enemy.RADIUS and (spot.distance_to(at) <= 14.0 or absf(way.angle_to(spot - at)) <= angle))
	for enemy in targets:
		_hit("ric_steal", enemy, _stats.roll_damage("str") + _stats.roll_damage("pro", 2) + Balance.RIC_STEAL_FLAT, enemy.position.direction_to(at) * 60.0)


## 열쇠파 펜던트: 숙련을 잃고 앞쪽 원을 내려찍는다.
func _cast_ric_pendant() -> void:
	var lost := _player.riche.give_up_memory()
	var at := _middle() + _player.facing * _range() * Balance.RIC_PENDANT_FORWARD
	var radius := _range() * Balance.RIC_PENDANT_REACH
	_play("ric_pendant", at, 0.0, radius / PENDANT_DRAWN, false, _player.facing.x < 0.0)
	_game.shake(2.5)
	for enemy in _in_circle(at, radius):
		_hit("ric_pendant", enemy, _stats.roll_damage("pro") * Balance.RIC_PENDANT_MULT + lost * Balance.RIC_PENDANT_LOST, at.direction_to(enemy.position) * 60.0)


## 지식을 담아: 쌓은 지식을 모두 실어 앞쪽 아주 큰 원을 내려찍는다.
func _cast_ric_knowledge() -> void:
	var ratio := 1.0 if _is_copy else _player.riche.spend()
	var at := _middle() + _player.facing * _range() * Balance.RIC_KNOW_FORWARD
	var radius := _range() * Balance.RIC_KNOW_REACH
	_play("ric_knowledge", at, 0.0, radius / KNOW_DRAWN, false, _player.facing.x < 0.0)
	_game.shake(5.0)
	for enemy in _in_circle(at, radius):
		_hit("ric_knowledge", enemy, (_stats.roll_damage("str", 2) + _stats.roll_damage("pro", 3) + Balance.RIC_KNOW_FLAT) * ratio, at.direction_to(enemy.position) * 120.0)


func _process(delta: float) -> void:
	super(delta)
	var has_traps := not _is_copy and not _player.riche.traps.is_empty()
	if has_traps or _was_drawn:
		queue_redraw()
	_was_drawn = has_traps


func _draw() -> void:
	super()
	if _is_copy:
		return
	for trap: Dictionary in _player.riche.traps:
		if trap.left < 2.0 and fmod(trap.left, 0.3) < 0.12: # 곧 사라진다.
			continue
		if trap.kind == "bait":
			_draw_bait(trap)
			continue
		draw_texture_rect(ItemDrops.GLOW, Rect2(trap.at - Vector2(18, 18), Vector2(36, 36)), false, Color(Riche.LIGHT, 0.5))
		var picture: Texture2D = REAL_KEY if trap.kind == "key" else FAKE_KEY
		draw_texture(picture, (trap.at - picture.get_size() / 2.0).round())


## 진짜와 달리 이름 옆에 등급 글자가 없다.
func _draw_bait(trap: Dictionary) -> void:
	var item := Items.find(trap.item)
	var bob := roundf(1.5 * sin(Time.get_ticks_msec() * 0.004))
	draw_texture_rect(ItemDrops.GLOW, Rect2(trap.at - Vector2(24, 24), Vector2(48, 48)), false, Color(1, 1, 1, 0.8))
	draw_texture(Items.icon(item), (trap.at + Vector2(-8, -9 + bob)).round())
	var wide := UiKit.BOLD.get_string_size(item.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	draw_set_transform((trap.at + Vector2(-wide / 4.0, -16)).round(), 0.0, Vector2(0.5, 0.5))
	draw_string_outline(UiKit.BOLD, Vector2.ZERO, item.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 8, UiKit.NIGHT)
	draw_string(UiKit.BOLD, Vector2.ZERO, item.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.WHITE)
	draw_set_transform(Vector2.ZERO)
