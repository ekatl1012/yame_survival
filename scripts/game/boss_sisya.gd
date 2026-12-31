class_name BossSisya
extends OfficeBoss
## 시샤: 바짝 붙어 빠르게 벤다. 둘레를 벨 때마다 선율을 얻어 틈이 하나 있는 물결 고리를 퍼뜨리고, 다섯이 모이면 모두 쓰고 날뛴다.
## 때때로 모습을 감추고 둘레를 줄로 가른 뒤에는 지쳐서 틈이 난다. 앞의 작은 원에 맞은 사람은 삼켜진다.

signal shaken(power: float)
signal vanished ## 진혼곡: 다시 나타날 때까지 맞지 않는다.
signal returned

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_sisya.png")
## 그림에 그려진 크기
const CUT_DRAWN := 49.0
const PRELUDE_DRAWN := 49.0
const LINE_DRAWN := 131.0
const NOTE := ["..##", "..#.#", "..#", "..#", "###", "###"] ## 머리 위에 뜨는 음표
const INK := Color("16203c")
const PALE := Color("dce8ff")
const HEAD := Vector2(0, -64)

## 시련의 소중한 순간. 하나마다 한 번씩만 채운다.
enum Dear { ENDURE, SKILLS, STAGGER }
## 맞혔는지 세는 네 기술
enum Skill { NONE, CROSS, PRELUDE, LUNCH, REQUIEM }


## 퍼지는 선율: 틈이 하나 있는 물결 고리. 다른 화면에는 예고(Danger.moving)로만 보인다.
class Ripple extends RefCounted:
	var at := Vector2.ZERO
	var r := 16.0
	var speed := 0.0
	var gap := 0.0
	var hand := {}
	var struck: Array[Player] = [] ## 고리 하나에는 한 번만 맞는다.


## 시련에서 소중한 순간의 조건을 지켜본다. 방장만 쓴다.
class Watch extends RefCounted:
	var left := Balance.SISBOSS_DEAR_TIME
	var lost := 0.0 ## 이번 30초 동안 잃은 체력
	var landed := {} ## 맞힌 기술
	var struck := {} ## 사람 -> 마지막으로 맞힌 뒤 지난 시간
	var shaky := {} ## 사람 -> 지난 프레임에 흐트러져 있었는지
	var done := {} ## 이미 채운 조건


var melody := 0 ## 빨라지는 선율
var score := 0 ## 악보
var dear := 0 ## 시련, 소중한 순간

var _score_left := 0.0
var _frenzy := 0.0 ## 선율을 모두 쓰고 빨라진 시간
var _drunk := 0.0 ## 이번 광란에서 회복한 비율
var _requiem_wait := Balance.SISBOSS_REQUIEM_FIRST
var _has_sung := false ## 진혼곡을 한 번이라도 썼는지
var _is_gone := false ## 진혼곡으로 모습을 감춘 동안
var _tired := 0.0
var _tone := 0.0 ## 시련, 음색의 기억: 화면 가장자리가 빛나는 시간
var _ripples: Array[Ripple] = []
var _watch := Watch.new()

var _eaten: Player ## 삼킨 사람. 방장만 안다.
var _eaten_id := 0 ## 다인전에서 다른 화면에 알리는 그 사람의 번호. 없으면 0
var _eat_left := 0.0
var _presses := 0 ## 삼켜진 사람이 SPACE를 누른 수
var _unseen: Player ## 이 화면에서 삼켜져 보이지 않는 사람

var _top := Node2D.new() ## 머리 위의 음표와 삼킨 사람의 표시
var _rim := CanvasLayer.new()
var _rim_sheet := ColorRect.new()


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 52.0
	max_hp *= Balance.SISBOSS_HP
	hp = max_hp
	_skills = [_cross, _prelude, _lunch]
	_set_motion(MOVES, BossMotion.ROWS.sisya)
	_top.z_index = 2
	_top.draw.connect(_draw_top)
	add_child(_top)
	_rim.layer = 0
	_rim_sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rim_sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rim_sheet.material = ShaderMaterial.new()
	_rim_sheet.material.shader = preload("res://scripts/game/hurt.gdshader")
	_rim_sheet.material.set_shader_parameter("tint", Vector3(0.2, 0.45, 1.0))
	_rim_sheet.visible = false
	_rim.add_child(_rim_sheet)
	add_child(_rim)


func status() -> String:
	if _eaten_id != 0:
		return "%s %d/%d" % [SaveData.key_name("attack"), _presses, Balance.SISBOSS_LUNCH_PRESSES]
	if _tired > 0.0:
		return "지침"
	if _is_gone:
		return "진혼곡"
	var words: Array[String] = []
	if _frenzy > 0.0:
		words.append("광란 %d초" % ceili(_frenzy))
	if score > 0:
		words.append("악보 %d" % score)
	if dear > 0:
		words.append("소중한 순간 %d" % dear)
	return ", ".join(words)


## 광란 동안에는 걸음도, 다음 기술까지의 간격도 빨라진다.
func pace() -> float:
	return super() * (1.0 + (Balance.SISBOSS_FRENZY_SPEED if _frenzy > 0.0 else 0.0))


func stride() -> float:
	return super() * Balance.SISBOSS_SPEED


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	_step_ripples(delta)
	if trial:
		_step_watch(delta)
	_show(delta)


## 다른 사람의 화면
func hold(_me: Player, delta: float) -> void:
	_show(delta)


func _passive_step(delta: float) -> void:
	if not _is_gone:
		_requiem_wait -= delta
	if trial: # 시련에서 빨라지는 것은 기믹이 돌아오는 때뿐이다.
		delta /= Trials.boss("hurry")
	_tired = maxf(_tired - delta, 0.0)
	_tone = maxf(_tone - delta, 0.0)
	_frenzy = maxf(_frenzy - delta, 0.0)
	if score > 0:
		_score_left -= delta
		if _score_left <= 0.0:
			score = 0
	_step_prey(delta)


# --- 붙는 값 ---

func _against(_fighter: Fighter) -> float:
	return (1.0 + score * Balance.SISBOSS_SCORE_POWER) * (1.0 + (Balance.SISBOSS_DEAR_POWER if dear >= 3 else 0.0))


func reduce(amount: float) -> float:
	return super(amount) * (1.0 - (Balance.SISBOSS_DEAR_GUARD if dear >= 2 else 0.0))


## 기술이 사람을 맞힐 때마다 부른다.
func _on_struck(person: Player, skill: Skill) -> void:
	score = mini(score + 1, Balance.SISBOSS_SCORE_MAX)
	_score_left = Balance.SISBOSS_SCORE_TIME
	_effects.play("sis_hit", person.position + CHEST, position.angle_to_point(person.position), 0.7)
	if _frenzy > 0.0 and _drunk < Balance.SISBOSS_FRENZY_HEAL.y:
		var part := minf(Balance.SISBOSS_FRENZY_HEAL.x, Balance.SISBOSS_FRENZY_HEAL.y - _drunk)
		_drunk += part
		_drink(part)
	if dear >= 1:
		_drink(Balance.SISBOSS_DEAR_HEAL)
	if trial:
		_watch.struck[person] = 0.0
		if skill != Skill.NONE:
			_watch.landed[skill] = true
			if _watch.landed.size() >= Skill.size() - 1:
				_treasure(Dear.SKILLS)


func _drink(ratio: float) -> void:
	var got := recover(max_hp * ratio)
	if got > 0.0:
		_effects.number(position + HEAD, "+" + Tally.short(ceilf(got)), WernaPair.HEALED)


## 예고하고 때린다. 사람이 맞으면 악보가 쌓인다.
func _slash(shape: DangerShape, time: float, ratio: float, skill: Skill, show: Callable, after := Callable()) -> void:
	_warn(shape, time, ratio, show, func(fighter: Fighter):
		if fighter is Player:
			_on_struck(fighter, skill)
			if after.is_valid():
				after.call(fighter))


func hit(amount: float, push: Vector2) -> bool:
	if _is_gone:
		return false
	if _eaten and _player != _eaten: # 다인전에서는 때린 사람이 _player로 들어온다. 삼켜진 사람은 때릴 수 없다.
		_spit(false)
	return super(amount, push)


func lose(amount: float) -> bool:
	if _is_gone:
		return false
	_watch.lost += amount
	return super(amount)


# --- 기술 ---

func _use_gimmick() -> bool:
	if _requiem_wait > 0.0:
		return false
	_requiem()
	return true


func _inside(at: Vector2) -> Vector2:
	return at.clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))


func _face(way: Vector2) -> void:
	_sprite.flip_h = way.x < 0.0


## 바짝 붙어 베므로 시련에서도 비켜설 틈은 남긴다.
func _near(time: float) -> float:
	return time * (Balance.SISBOSS_NEAR_EASE if trial else 1.0)


## 십자난무: 왼쪽, 오른쪽, 십자로 세 번 벤다. 체력이 절반 아래면 짧은 돌진 베기가 하나 더 붙는다.
func _cross() -> void:
	noted.emit("십자난무")
	var beat := _near(Balance.SISBOSS_CUT_TIME) + Balance.SISBOSS_CUT_GAP
	for i in 3:
		_after(i * beat, _cross_cut.bind(i))
	if second:
		_after(3 * beat, _rush)


func _cross_cut(turn: int) -> void:
	var is_last := turn == 2
	var size := Balance.SISBOSS_CROSS if is_last else Balance.SISBOSS_CUT
	var time := _near(Balance.SISBOSS_CUT_TIME)
	var way := _aim()
	_face(way)
	_act(["cut", "cut2", "cross"][turn], time)
	var from := _inside(position + way * clampf(position.distance_to(_player.position) - 28.0, 0.0, Balance.SISBOSS_CUT_STEP))
	_dash(from, 220.0)
	if not is_last:
		way = way.rotated(deg_to_rad(Balance.SISBOSS_CUT_TURN) * (-1.0 if turn == 0 else 1.0))
	_slash(DangerShape.arc(from, way, size.x, deg_to_rad(size.y)), time, Balance.SISBOSS_CROSS_POWER if is_last else Balance.SISBOSS_CUT_POWER, Skill.CROSS, func():
		_effects.play(["sis_cut", "sis_cut2", "sis_cross"][turn], from + CHEST * 0.5, way.angle(), size.x / CUT_DRAWN, false, way.x < 0.0)
		shaken.emit(3.0 if is_last else 1.5))


func _rush() -> void:
	var time := _near(Balance.SISBOSS_RUSH_TIME)
	var way := _aim()
	_face(way)
	_act("cut", time)
	var from := position
	var to := from + way * Balance.SISBOSS_RUSH.x
	_slash(DangerShape.line(from, to, Balance.SISBOSS_RUSH.y), time, Balance.SISBOSS_RUSH_POWER, Skill.CROSS, func():
		_show_line("sis_requiem", from + CHEST * 0.5, to + CHEST * 0.5, LINE_DRAWN, true)
		_dash(from.lerp(to, 0.8), 900.0)
		shaken.emit(3.0))


## 서막/광란: 둘레를 베고 선율을 1~3 얻는다. 광란 동안에는 얻지 못한다.
func _prelude() -> void:
	noted.emit("서막/광란")
	var time := _near(Balance.SISBOSS_PRELUDE_TIME)
	_act("prelude", time)
	var at := position
	_slash(DangerShape.circle(at, Balance.SISBOSS_PRELUDE_RADIUS), time, Balance.SISBOSS_PRELUDE_POWER, Skill.PRELUDE, func():
		_effects.play("sis_prelude", at + CHEST * 0.5, 0.0, Balance.SISBOSS_PRELUDE_RADIUS / PRELUDE_DRAWN)
		shaken.emit(3.0))
	_after(time + 0.05, _gain_melody) # 벤 뒤에 얻는다. 이번에 맞힌 것으로는 회복하지 않는다.


func _gain_melody() -> void:
	if _frenzy > 0.0:
		return
	melody = mini(melody + randi_range(1, 3), Balance.SISBOSS_MELODY_MAX)
	_effects.play("sis_melody", position + HEAD)
	_spread()
	if melody >= Balance.SISBOSS_MELODY_SPEND:
		noted.emit("광란")
		_frenzy = melody
		_drunk = 0.0
		melody = 0


# --- 퍼지는 선율 ---

## 틈은 나를 향한 쪽에서 조금 어긋나 있다. 선율이 많을수록 빠르게 퍼진다.
func _spread() -> void:
	var ripple := Ripple.new()
	ripple.at = position
	ripple.speed = Balance.SISBOSS_WAVE.x + Balance.SISBOSS_WAVE.y * melody
	ripple.gap = _aim().angle() + deg_to_rad(randf_range(-Balance.SISBOSS_WAVE_TURN, Balance.SISBOSS_WAVE_TURN))
	ripple.hand = danger.add_moving(_ripple_shape(ripple))
	ripple.hand.warned = false
	_ripples.append(ripple)


static func _ripple_shape(ripple: Ripple) -> DangerShape:
	var points := PackedVector2Array()
	var open := deg_to_rad(Balance.SISBOSS_WAVE_GAP)
	for side in 2:
		for i in 33:
			var t := i / 32.0 if side == 0 else 1.0 - i / 32.0
			var r := ripple.r + Balance.SISBOSS_WAVE_HALF * (1.0 if side == 0 else -1.0)
			points.append(ripple.at + Vector2.from_angle(ripple.gap + open + (TAU - open * 2.0) * t) * maxf(r, 1.0))
	return DangerShape.traced([points] as Array[PackedVector2Array], ripple.at)


func _step_ripples(delta: float) -> void:
	if not is_able():
		_end_ripples()
		return
	for ripple in _ripples:
		ripple.r += ripple.speed * delta
		ripple.hand.shape = _ripple_shape(ripple)
		_touch(ripple)
		if ripple.r > Balance.SISBOSS_WAVE_REACH:
			danger.remove_moving(ripple.hand)
	_ripples = _ripples.filter(func(ripple): return ripple.r <= Balance.SISBOSS_WAVE_REACH)


func _touch(ripple: Ripple) -> void:
	var target := _player
	for person in _player.people():
		if person == _eaten or person.dead or person in ripple.struck or person.is_hidden() or not ripple.hand.shape.has(person.position):
			continue
		ripple.struck.append(person)
		_player = person
		if person.take_damage(Piece.dice(1, damage * heft(Balance.SISBOSS_WAVE_POWER) * _against(person)), self):
			_on_struck(person, Skill.NONE)
	_player = target


func _end_ripples() -> void:
	for ripple in _ripples:
		danger.remove_moving(ripple.hand)
	_ripples.clear()


# --- 너, 내 점심이니? ---

## 앞의 작은 원에 맞은 한 사람을 삼킨다.
func _lunch() -> void:
	noted.emit("너, 내 점심이니?")
	var way := _aim()
	_face(way)
	_act("lunch", Balance.SISBOSS_LUNCH_TIME)
	var from := _inside(position + way * clampf(position.distance_to(_player.position) - Balance.SISBOSS_LUNCH_FAR, 0.0, Balance.SISBOSS_LUNCH_STEP))
	_dash(from, 200.0)
	var at := from + way * Balance.SISBOSS_LUNCH_FAR
	_slash(DangerShape.circle(at, Balance.SISBOSS_LUNCH_RADIUS), Balance.SISBOSS_LUNCH_TIME, 0.0, Skill.LUNCH, func():
		_effects.play("sis_lunch", at + CHEST * 0.5, way.angle(), 1.0, false, way.x < 0.0)
		shaken.emit(3.0), _swallow)


## 붙잡는 것을 막는 별이나 저항이 있으면 삼켜지지 않는다.
func _swallow(person: Player) -> void:
	if _eaten or person.dead or person.passive("undefined") > 0.0 or person.werna.wards():
		return
	_eaten = person
	_eaten_id = person.id if person is RemotePlayer else 1 # 삼키는 것은 방장이 셈한다. 방장의 번호는 늘 1이다.
	_eat_left = Balance.SISBOSS_LUNCH_HOLD
	_presses = 0
	_dash_speed = 0.0
	person.is_entranced = true
	person.position = position + Vector2(0, 2)
	_player = person
	noted.emit("SPACE %d번!" % Balance.SISBOSS_LUNCH_PRESSES)
	_motion.play("lunch", Balance.SISBOSS_LUNCH_HOLD, 13)


func _step_prey(delta: float) -> void:
	if _eaten_id == 0:
		return
	if not is_instance_valid(_eaten) or _eaten.dead or not _eaten.is_entranced:
		_let_out()
		return
	_player = _eaten # 곁에 있다가 맞은 사람이어도 이제 그 사람을 노린다.
	_busy = maxf(_busy, 0.2)
	if _eaten.has_pressed("attack") and not (Fighter.is_busy and not _eaten is RemotePlayer):
		_presses += 1
		shaken.emit(1.0)
		if _presses >= Balance.SISBOSS_LUNCH_PRESSES:
			_spit(false)
			return
	_eat_left -= delta
	if _eat_left <= 0.0:
		_spit(true)


## 뱉는다. 스스로나 다른 사람의 도움으로 빠져나왔으면 다치지 않는다.
func _spit(is_hurt: bool) -> void:
	var person := _eaten
	_let_out()
	if not is_instance_valid(person) or person.dead:
		return
	var way := Vector2.LEFT if _sprite.flip_h else Vector2.RIGHT
	_effects.play("sis_spit", position + CHEST, way.angle(), 1.0, false, way.x < 0.0)
	noted.emit("퉤" if is_hurt else "놓쳤다")
	person.dash(way * 160.0, 0.25)
	if is_hurt:
		shaken.emit(4.0)
		person.take_sure_damage(person.stats.max_hp() * Balance.SISBOSS_LUNCH_HURT)
	_busy = 0.0
	_wait = maxf(_wait, 0.9)
	_motion.stop()


func _let_out() -> void:
	if is_instance_valid(_eaten):
		_eaten.is_entranced = false
	_eaten = null
	_eaten_id = 0
	_presses = 0
	_eat_left = 0.0
	_show_prey(null)


func is_tied() -> bool:
	return _eaten_id != 0


func let_go() -> void:
	_let_out()


## 삼켜진 사람은 이 화면에서 보이지 않는다.
func _show_prey(person: Player) -> void:
	if _unseen == person and is_instance_valid(_unseen):
		return
	if is_instance_valid(_unseen):
		_unseen.hero.visible = true
	_unseen = person
	if person:
		person.hero.visible = false


## 다른 화면에서는 번호로 그 사람을 찾는다.
func _find_prey() -> Player:
	if is_instance_valid(_eaten):
		return _eaten
	if _eaten_id == 0 or not is_instance_valid(_effects) or not Party.is_on():
		return null
	var me := _effects.player
	if _eaten_id == Party.now.me():
		return me
	for friend in me.friends:
		if is_instance_valid(friend) and friend is RemotePlayer and friend.id == _eaten_id:
			return friend
	return null


func _exit_tree() -> void:
	_show_prey(null)


# --- 진혼곡 ---

## 모습을 감추고 줄을 차례로 긋는다. 시련이거나 체력이 절반 아래면 세 줄씩 뜬다. 마치면 지친다.
func _requiem() -> void:
	noted.emit("진혼곡")
	_requiem_wait = Balance.SISBOSS_REQUIEM_EVERY
	var power := Balance.SISBOSS_REQUIEM_POWER
	var start := 0.0
	if trial and not _has_sung:
		noted.emit("음색의 기억")
		power *= Balance.SISBOSS_TONE_POWER
		_tone = Balance.SISBOSS_TONE_TIME
		start = Balance.SISBOSS_TONE_TIME / tempo # 시련에서도 줄지 않는다.
	_has_sung = true
	var is_fine := trial or second
	var gap := Balance.SISBOSS_REQUIEM_GAP.y if is_fine else Balance.SISBOSS_REQUIEM_GAP.x
	_after(start, _act.bind("requiem", Balance.SISBOSS_REQUIEM_READY))
	start += Balance.SISBOSS_REQUIEM_READY
	_after(start, _go_out)
	var turn := randf() * PI
	for i in Balance.SISBOSS_REQUIEM_COUNT:
		_after(start + 0.1 + i * gap, _requiem_line.bind(i, turn + PI * 0.62 * i, is_fine, power))
	_after(start + 0.1 + (Balance.SISBOSS_REQUIEM_COUNT - 1) * gap + Balance.SISBOSS_REQUIEM_TIME + 0.15, _come_back)


func _go_out() -> void:
	_effects.play("sis_melody", position + CHEST)
	_is_gone = true
	visible = false
	vanished.emit()


func _requiem_line(turn: int, angle: float, is_fine: bool, power: float) -> void:
	var way := Vector2.from_angle(angle)
	var side := way.orthogonal()
	var at := _player.position
	var half := Balance.SISBOSS_REQUIEM_FINE.x if is_fine else Balance.SISBOSS_REQUIEM.y
	if turn % 2 == 1:
		at += side * Balance.SISBOSS_REQUIEM_SIDE * [-1.0, 1.0].pick_random()
	position = _inside(at - way * 60.0)
	for i: int in range(-1, 2) if is_fine else [0]:
		var middle := at + side * Balance.SISBOSS_REQUIEM_FINE.y * i
		var from := middle - way * Balance.SISBOSS_REQUIEM.x / 2.0
		var to := middle + way * Balance.SISBOSS_REQUIEM.x / 2.0
		_slash(DangerShape.line(from, to, half), Balance.SISBOSS_REQUIEM_TIME, power, Skill.REQUIEM, func():
			_show_line("sis_requiem", from + CHEST * 0.5, to + CHEST * 0.5, LINE_DRAWN, true)
			if i == 0:
				shaken.emit(1.5))


func _come_back() -> void:
	position = _inside(_player.position + Vector2(56.0 if randf() < 0.5 else -56.0, 0))
	_appear()
	noted.emit("지침")
	_tired = Balance.SISBOSS_TIRED
	_busy = maxf(_busy, Balance.SISBOSS_TIRED)


func _appear() -> void:
	if not _is_gone:
		return
	_is_gone = false
	_was = position
	visible = true
	returned.emit()
	_effects.play("sis_melody", position + CHEST)


func is_unseen() -> bool:
	return _is_gone


func figure() -> Array[Sprite2D]:
	return [] if _is_gone else super()


## 사라졌다 나타난 것은 돌진이 아니다.
func _leave_ghost(delta: float) -> void:
	if _is_gone or _was.is_finite() and position.distance_to(_was) > 50.0:
		_was = position
	else:
		super(delta)


func _ghost_color() -> Color:
	return Sisya.LIGHT


# --- 시련: 소중한 순간 ---

func _step_watch(delta: float) -> void:
	if not _is_gone and is_able(): # 때릴 수 없는 동안은 재지 않는다. 흐트러진 동안도 봐준다.
		_watch.left -= delta
	if _watch.lost >= max_hp * Balance.SISBOSS_DEAR_LOSS:
		_watch.lost = 0.0
		_watch.left = Balance.SISBOSS_DEAR_TIME
	elif _watch.left <= 0.0:
		_watch.lost = 0.0
		_watch.left = Balance.SISBOSS_DEAR_TIME
		_treasure(Dear.ENDURE)
	for person in _player.people():
		var is_shaky := person.is_staggered()
		if _watch.struck.has(person):
			_watch.struck[person] += delta
			if is_shaky and not _watch.shaky.get(person, false) and _watch.struck[person] <= Balance.SISBOSS_DEAR_BLAME:
				_treasure(Dear.STAGGER)
		_watch.shaky[person] = is_shaky


func _treasure(which: Dear) -> void:
	if _watch.done.has(which):
		return
	_watch.done[which] = true
	dear += 1
	noted.emit("소중한 순간 %d" % dear)
	_effects.play("sis_melody", position + HEAD, 0.0, 1.4)


# --- 정리와 그리기 ---

func _stop() -> void:
	super()
	_tired = 0.0
	_tone = 0.0
	_appear()
	_let_out()
	_end_ripples()


func _leave() -> void:
	_let_out()
	_end_ripples()


func _show(delta: float) -> void:
	_show_prey(_find_prey())
	_rim_sheet.visible = _tone > 0.0
	if _rim_sheet.visible:
		_rim_sheet.material.set_shader_parameter("depth", 0.55 * sin(clampf(_tone / Balance.SISBOSS_TONE_TIME, 0.0, 1.0) * PI))
	_top.queue_redraw()


func _draw_top() -> void:
	for i in melody: # 음표는 부채처럼 펼쳐져 저마다 흔들린다.
		var off := i - (melody - 1) / 2.0
		_draw_note(HEAD + Vector2(off * 8.0, absf(off) * 1.5 + sin(_time * 4.0 + i) * 1.5), Sisya.LIGHT.lerp(PALE, 0.25 + 0.25 * sin(_time * 5.0 + i * 1.7)))
	if _tired > 0.0: # 땀방울
		for i in 2:
			var fall := fposmod(_time * 1.2 + i * 0.5, 1.0)
			_top.draw_rect(Rect2((Vector2(-13 + i * 24, -40.0 + fall * 14.0)).round(), Vector2(2, 3)), Color(PALE, 1.0 - fall))
	if _eaten_id != 0: # 삼켜진 사람을 감싼 물방울과, 누른 만큼 차는 칸
		var middle := Vector2(0, -16)
		for i in 44:
			var spot := middle + Vector2.from_angle(TAU * i / 44.0) * Vector2(23, 25) * (1.0 + 0.05 * sin(_time * 10.0 + i * 0.6))
			_top.draw_rect(Rect2(spot.round(), Vector2(2, 2)), Sisya.LIGHT if i % 6 else Color.WHITE)
		_top.draw_circle(middle, 22.0, Color(Sisya.LIGHT, 0.16))
		var wide := Balance.SISBOSS_LUNCH_PRESSES * 5
		_top.draw_rect(Rect2(Vector2(-wide / 2.0 - 1.0, HEAD.y - 1.0), Vector2(wide + 1, 7)), INK)
		for i in Balance.SISBOSS_LUNCH_PRESSES:
			_top.draw_rect(Rect2(Vector2(-wide / 2.0 + i * 5, HEAD.y), Vector2(4, 5)), PALE if i < _presses else Color("3a4a78"))


func _draw_note(at: Vector2, color: Color) -> void:
	var corner := (at - Vector2(2, 3)).round()
	for pass_of in 2: # 먼저 어두운 테두리를 깐다.
		for y in NOTE.size():
			for x in NOTE[y].length():
				if NOTE[y][x] == "#":
					var dot := Rect2(corner + Vector2(x, y), Vector2.ONE)
					_top.draw_rect(dot.grow(1.0) if pass_of == 0 else dot, INK if pass_of == 0 else color)
