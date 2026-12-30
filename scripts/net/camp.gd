class_name Camp
extends Node
## 모닥불 지키기. 몹이 가운데의 모닥불로 몰려온다. 불은 저절로 줄고 맞으면 더 줄며, 몹이 떨어뜨린 장작을 주워 가져가면 살아난다.
## 꺼지면 끝난다. 불의 세기와 장작은 모두 방장이 정해 알린다. 보스와 싸우는 동안과 웨이브 사이에는 줄지 않는다.

const TELL_TICK := 0.2
const WOOD := preload("res://assets/sprites/firewood.png")

static var now: Camp ## 지금 지키는 모닥불. 프로필 창의 땔감이 쓴다.

var fire := Hearth.new()
var hp_max := Balance.CAMP_HP ## 불의 최대 체력. 카드로 늘어난다.
var hp := hp_max ## 불의 체력. 0이면 꺼진다.
var heat: float: ## 불이 남은 비율
	get:
		return hp / hp_max
var logs: Array[Vector2] = [] ## 바닥에 놓인 장작
var held := {} ## 번호 -> 들고 있는 장작의 수

var _coop: Coop
var _game: Game
var _fed := {} ## 번호 -> 넣은 장작의 수
var _tell_wait := 0.0
var _rest := 0.0 ## 웨이브가 끝날 때 살아나는 비율. 카드로 늘어난다.
var _wood_due := 0.0 ## 1이 될 때마다 장작이 하나 나온다.


func _init(coop: Coop, game: Game) -> void:
	_coop = coop
	_game = game
	now = self


func _ready() -> void:
	if _coop:
		_join()
	_game.add_actor(fire)
	fire.position = Balance.CAMP_AT
	fire.hurt.connect(func(share: float):
		if is_burning():
			hp -= Balance.CAMP_HIT * (1.0 + Balance.CAMP_HIT_GROWTH * (_game.wave - 1)) * share)
	_game.add_child(Woods.new(self))
	_game.add_over_dark(Guide.new(self))
	_game.add_under_watch(Meter.new(self))


func _join() -> void:
	_coop.extra_columns = ["넣은 장작"]
	_write_scores()
	_coop.listen("camp", func(from: int, args: Array):
		if from == 1 and not _coop.is_host():
			_take_news(args))
	_coop.listen("camp_out", func(from: int, _args: Array):
		if from == 1:
			_go_out())
	_coop.listen("camp_gift", func(from: int, args: Array):
		if _coop.is_host() and not _coop.is_over and args.size() == 2 and args[0] is String and args[1] is int:
			_take_gift(args[0], args[1], from))


# 혼자 지킬 때는 _coop이 null이고, 내가 1번이다.

func is_over() -> bool:
	return _coop.is_over if _coop else _game.is_done()


## 불의 세기와 장작을 내가 정하는지
func _is_led() -> bool:
	return _coop == null or _coop.is_host()


func person(id: int) -> Player:
	return _coop.person(id) if _coop else _game.player


func eye() -> Player:
	return _coop.eye() if _coop else _game.player


func _ids() -> Array:
	return Party.now.members.keys() if _coop else [1]


## 몹이 불을 노리고, 불이 줄어드는 동안인지
func is_burning() -> bool:
	return _game.is_fighting() and _game.boss == null and not is_over()


## 방장: 새 테마를 깔았다. 구조물이나 물에 걸리면 가까운 빈 자리로 옮긴다.
func settle() -> void:
	if _is_led():
		fire.position = _game.stand_at(fire.position).round()


## 그 몹이 노릴 상대. 기본으로 불을 향해 가다가, 불보다 가까운 사람이 곁에 있으면 그 사람을 친다.
func prey(at: Vector2, person: Fighter) -> Fighter:
	var gap := person.position.distance_to(at)
	var is_there: bool = not person.dead and not (person is Player and person.is_hidden())
	return person if is_there and gap <= Balance.CAMP_NOTICE and gap < fire.position.distance_to(at) else fire


## 방장: 몹이 쓰러졌다. 한 웨이브에 나오는 장작의 수가 몹의 수와 상관없이 비슷하게 한다.
func on_fallen(enemy: Enemy) -> void:
	if enemy.is_boss or enemy.is_thing or enemy.is_spawn:
		return
	var wood := Balance.CAMP_WOOD + Balance.CAMP_WOOD_MORE * (Party.now.size() - 1) if _coop else Balance.CAMP_ALONE_WOOD
	_wood_due += wood / maxf(_game.roster_size, 1.0) * randf_range(0.6, 1.4)
	if _wood_due >= 1.0:
		_wood_due -= 1.0
		_drop(enemy.position)


func _drop(at: Vector2) -> void:
	if logs.size() < Balance.CAMP_WOOD_LEFT:
		logs.append(_game.stand_at(at).round())


## 카드나 땔감으로 불에 보탠다. kind: hp(최대 체력 카드), rest(회복 카드), fuel(땔감, amount는 주사위의 눈)
func give(kind: String, amount := 0) -> void:
	if _coop:
		Party.now.tell("camp_gift", [kind, amount], 1)
	else:
		_take_gift(kind, amount, 1)


func _take_gift(kind: String, amount: int, from: int) -> void:
	match kind:
		"hp":
			hp_max += Balance.CAMP_CARD_HP * _game.wave
			hp += Balance.CAMP_CARD_HP * _game.wave
		"rest":
			_rest += Balance.CAMP_CARD_REST
		"fuel":
			_put_in(from, maxi(amount, 0) / 100.0)


## 방장: 웨이브가 끝났다.
func finish_wave() -> void:
	if _is_led() and _rest > 0.0:
		_kindle(_rest)


## 방장: 그 사람이 장작이나 땔감을 넣었다.
func _put_in(_id: int, share: float) -> void:
	_kindle(share)


## 방장: 그 사람이 든 장작을 지금 불에 넣을지
func _wants_wood(_id: int) -> bool:
	return hp < hp_max


## 그 사람이 든 장작이 내게 보이는지
func shows_held(_id: int) -> bool:
	return true


# --- 모닥불의 배신자(Traitor)가 바꾸는 것 ---

## 방장: 모두 들어왔다. 준비가 끝나면 go를 부른다.
func prepare(go: Callable) -> void:
	go.call()


## 방장: 이 웨이브를 열기 전에 투표할지
func asks(_number: int) -> bool:
	return false


func open(_number: int) -> void:
	pass


## 쫓겨난 사람인지
func is_out(_id: int) -> bool:
	return false


func leave(_id: int) -> void:
	pass


## 방장: 나갔던 사람이 새 번호로 돌아왔으면 넣은 장작의 수를 옮긴다.
func welcome(id: int, was: int) -> void:
	if _fed.has(was):
		_fed[id] = _fed[was]
		_fed.erase(was)
	_write_scores()


## 승패를 스스로 정하면 살펴보고 true
func judge() -> bool:
	return false


## 관전하는 사람에게 언제 일어나는지 알려 주는 말
func rise_hint() -> String:
	return "보스를 잡으면 다시 일어납니다"


## 최대 체력의 share만큼 살아난다.
func _kindle(share: float) -> void:
	hp = minf(hp + hp_max * share, hp_max)
	fire.flare()


## 방장: 저장할 불의 모습
func save() -> Dictionary:
	return {"hp": hp, "hp_max": hp_max, "at": fire.position, "logs": logs.duplicate(), "held": held.duplicate(), "rest": _rest, "due": _wood_due}


## 방장: 저장한 불을 다시 피운다.
func restore(data: Dictionary) -> void:
	if data.is_empty():
		return
	hp_max = data.hp_max
	hp = data.hp
	fire.position = data.at
	logs.assign(data.logs)
	_rest = data.rest
	_wood_due = data.due
	if _coop == null: # 다인전에서는 이어 할 때 사람들의 번호가 달라진다.
		held = data.get("held", {})


func step(delta: float) -> void:
	fire.heat = heat
	if not _is_led() or is_over():
		return
	if is_burning():
		hp -= Balance.CAMP_BURN * delta
	var ids := _ids()
	for id: int in ids:
		_step_person(id, person(id))
	for id: int in held.keys():
		if id not in ids: # 나간 사람
			held.erase(id)
	hp = clampf(hp, 0.0, hp_max)
	if hp <= 0.0:
		if _coop:
			_tell_news()
			Party.now.tell("camp_out")
		_go_out()
		return
	if _coop == null:
		return
	_tell_wait -= delta
	if _tell_wait <= 0.0:
		_tell_wait = TELL_TICK
		_tell_news()


## 장작은 지나가면 줍고, 불 곁에 가면 넣는다. 쓰러지면 들고 있던 것을 놓친다.
func _step_person(id: int, person: Player) -> void:
	if person == null:
		return
	var count: int = held.get(id, 0)
	if person.dead:
		for i in count:
			_drop(person.position + Vector2.from_angle(TAU * i / count) * 14.0)
		held.erase(id)
		return
	if count > 0 and person.position.distance_to(fire.position) <= Balance.CAMP_FEED_REACH and _wants_wood(id):
		held[id] = count - 1
		_put_in(id, Balance.CAMP_FEED)
		_fed[id] = _fed.get(id, 0) + 1
		if _coop:
			_write_scores()
		return
	for at in logs:
		if count < Balance.CAMP_CARRY and person.position.distance_to(at) <= Balance.CAMP_PICK_REACH:
			logs.erase(at)
			held[id] = count + 1
			return


func _go_out() -> void:
	hp = 0.0
	fire.heat = 0.0
	if _coop == null:
		_game.end_alone("모닥불이 꺼졌습니다")
	elif not _coop.is_over:
		_coop.keeper.drop()
		_coop.is_over = true
		_game.end_party("모닥불이 꺼졌습니다")


func _tell_news() -> void:
	Party.now.stream("camp", [hp, hp_max, fire.position, PackedVector2Array(logs), held, _fed])


func _take_news(args: Array) -> void:
	if args.size() != 6 or not args[0] is float or not args[1] is float or not args[2] is Vector2 or not args[3] is PackedVector2Array or not args[4] is Dictionary or not args[5] is Dictionary or not (args[4].values() + args[5].values()).all(func(count): return count is int):
		return
	if args[0] > hp + 1.0:
		fire.flare()
	hp = args[0]
	hp_max = maxf(args[1], 1.0)
	fire.position = args[2]
	logs.assign(args[3])
	held = args[4]
	_fed = args[5]
	_write_scores()


func _write_scores() -> void:
	for id: int in Party.now.members:
		_coop.extra_scores[id] = [str(_fed.get(id, 0))]
	_coop.results_changed.emit()


## 몹이 노리는 모닥불. 맞으면 얼마나 센 공격이었는지만 알리고, 몹의 세기와 상관없이 비슷하게 줄어든다.
class Hearth:
	extends Fighter

	signal hurt(share: float)

	var heat := 1.0

	var _camp_fire := Campfire.new(1.0)

	func _init() -> void:
		super()
		for child in get_children():
			child.hide()
		add_child(_camp_fire)

	func _process(delta: float) -> void:
		_invincible = maxf(_invincible - delta, 0.0)
		_camp_fire.strength = heat
		_camp_fire.modulate = Color(1.0, 0.6, 0.55) if _invincible > 0.0 else Color.WHITE

	func flare() -> void:
		_camp_fire.flare()

	func take_damage(amount: float, attacker: Enemy = null) -> bool:
		if _invincible > 0.0:
			return false
		_invincible = Balance.HIT_INVINCIBLE_TIME
		hurt.emit(clampf(amount / maxf(attacker.damage, 0.01), 0.5, 2.0) if is_instance_valid(attacker) else 1.0)
		return true

	func take_sure_damage(_amount: float) -> void:
		take_damage(0.0)

	func seep(_amount: float, _attacker: Enemy = null) -> bool:
		return false

	func wither(_amount: float) -> void:
		pass

	func add_nerve(_amount: float) -> void:
		pass


## 바닥에 놓인 장작
class Woods:
	extends Node2D

	var _camp: Camp

	func _init(camp: Camp) -> void:
		_camp = camp
		z_index = -2

	func _process(_delta: float) -> void:
		queue_redraw()

	func _draw() -> void:
		for at in _camp.logs:
			draw_texture(WOOD, at - Vector2(8, 5))


## 어둠 위에 그리는 것: 멀리 있는 불과 장작, 화면 밖의 불을 가리키는 화살표, 들고 있는 장작
class Guide:
	extends Node2D

	var _camp: Camp
	var _time := 0.0

	func _init(camp: Camp) -> void:
		_camp = camp

	func _process(delta: float) -> void:
		_time += delta
		queue_redraw()

	func _draw() -> void:
		var game := _camp._game
		var eye := _camp.eye()
		for at in _camp.logs:
			draw_texture(WOOD, at - Vector2(8, 5), Color(1.4, 1.3, 1.1, 0.55 + 0.25 * sin(_time * 4.0)))
		var fire := _camp.fire.position
		if fire.distance_to(eye.position) > eye.sight():
			var wide := Campfire.TEXTURE.get_width() / 8.0
			draw_texture_rect_region(Campfire.TEXTURE, Rect2(fire - Vector2(wide / 2.0, 42), Vector2(wide, 44)), Rect2(wide * (int(_time * 9.0) % 8), 0, wide, 44), Color(1, 1, 1, 0.4 + 0.5 * _camp.heat))
		for id: int in _camp.held:
			var person := _camp.person(id)
			if person and not person.dead and _camp.shows_held(id):
				for i: int in _camp.held[id]:
					draw_texture(WOOD, (person.position + Vector2(-20, -30 + 7 * i)).round())
		if game.boss: # 보스와 싸우는 동안에는 불을 돌보지 않아도 된다.
			return
		var gap := fire + Vector2(0, -16) - game.screen_center()
		var half := get_viewport_rect().size / 2.0 / Balance.BASE_ZOOM - Vector2.ONE * FriendsView.EDGE
		if absf(gap.x) > half.x + 20.0 or absf(gap.y) > half.y + 20.0:
			draw_set_transform((game.screen_center() + FriendsView._to_edge(gap, half)).round(), gap.angle(), Vector2.ONE * 1.4)
			draw_colored_polygon(FriendsView.ARROW_EDGE, UiKit.NIGHT)
			draw_colored_polygon(FriendsView.ARROW, UiKit.EMBER if _camp.heat > Balance.CAMP_LOW or fmod(_time, 0.5) < 0.25 else UiKit.HP)
			draw_set_transform(Vector2.ZERO)


## 위쪽의 불 막대
class Meter:
	extends Control

	const BAR := Vector2(180, 10)

	var _camp: Camp
	var _time := 0.0

	func _init(camp: Camp) -> void:
		_camp = camp
		position = Vector2(640, 108)
		mouse_filter = MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		_time += delta
		visible = _camp._game.boss == null and not _camp.is_over() and not _camp._game.has_screen()
		queue_redraw()

	func _draw() -> void:
		var from := Vector2(-BAR.x / 2.0, 0)
		var is_low := _camp.heat <= Balance.CAMP_LOW
		draw_rect(Rect2(from, BAR).grow(3), UiKit.NIGHT)
		draw_rect(Rect2(from, BAR), UiKit.ASH)
		draw_rect(Rect2(from, Vector2(roundf(BAR.x * _camp.heat), BAR.y)), UiKit.HP if is_low and fmod(_time, 0.5) < 0.25 else UiKit.EMBER)
		var count := "%d / %d" % [ceili(_camp.hp), roundi(_camp.hp_max)]
		draw_string_outline(UiKit.REGULAR, Vector2(BAR.x / 2.0 + 10, 14), count, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 8, UiKit.NIGHT)
		draw_string(UiKit.REGULAR, Vector2(BAR.x / 2.0 + 10, 14), count, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, UiKit.CREAM)
		var wide := Campfire.TEXTURE.get_width() / 8.0
		draw_texture_rect_region(Campfire.TEXTURE, Rect2(from + Vector2(-wide - 4, -26), Vector2(wide, 44)), Rect2(0, 0, wide, 44))
