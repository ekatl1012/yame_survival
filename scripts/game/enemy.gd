class_name Enemy
extends Node2D
## 모든 몹의 공통 동작. 몹을 추가할 때는 이 클래스를 상속한다.
## 피해는 직접 주지 않고, danger에 맞을 자리를 예고해서 준다. 몸이 닿기만 해서는 다치지 않는다.

signal noted(text: String) ## 머리 위에 잠깐 띄울 글자

const SHADOW := preload("res://assets/sprites/shadow.png")
const OUTLINE := preload("res://scripts/game/outline.gdshader")
const RADIUS := 11.0
const BODY_GAP := 15.0 ## 상대와 이보다 가까워지지 않는다.
const BODY_WIDTH := 0.7 ## 몹은 옆으로 길어서, 좌우로는 더 떨어져야 겹쳐 보이지 않는다.
const BURST_COLOR := Color(0.9, 1.3, 2.0) ## 소각 폭발로 파랗게 달아오른 몸
const STUN_COLOR := Color(0.6, 0.65, 0.9)
## 손가락 혐오증: 소속마다 붙는 추가 피해
const FINGER_POWER := {"finger": 0.1, "index": 0.3}
const FRICTION := 700.0 ## 밀려날 때 느려지는 정도

static var CALM := Ills.new() ## 아무것도 걸리지 않은 것. 모두가 함께 쓰므로 값을 바꾸지 않는다.

var hp := 1.0
var max_hp := 1.0
var damage := 1.0
var speed := 1.0
var xp := 1
var haste := 1.0: ## 공격이 돌아오는 빠르기
	get: return haste * lag()
var knockback := Vector2.ZERO
var danger: Danger
var is_huge := false ## 덩치가 커서 플레이어가 몸으로 밀 수 없다.
var on_board := false ## 체스판의 칸에 서는 몹. 다른 몹이나 우리 편에게 밀리지 않는다.
var always_seen := false ## 시야 밖에서도 보인다.
var revealed := false ## 깊은 투시: 관찰이 붙어 시야 밖에서도 보인다. Game이 매 프레임 채운다.
var seed_slow := 0.0 ## 검푸른 씨앗으로 느려진 비율. Game이 매 프레임 채운다.
var blow_cap := 0.0 ## 플레이어가 한 방에 잃는 체력의 한도. 0이면 한도가 없다.
var blow_weight := 1.0 ## 지금 쓰는 기술의 세기에 따라 blow_cap에 곱하는 값. heft()가 정한다.
var sure_ratio := 0.0 ## 피해에서 보호막과 피해 감소를 무시하는 비율

var relentless := false ## 은신, 보호막, 피해 감소처럼 피해를 막는 것을 모두 무시하고 때린다.

var is_boss := false
var kind_id := "" ## 웨이브 명단(Waves.roster)에 적힌 종류
var codex: Array[String] = [] ## 처음 보면 도감의 몹에 적을 이름들
var is_spawn := false ## 싸우다가 불려 나온 것. 경험치와 아이템을 주지 않는다.
var gone := false ## 스스로 사라졌다. 다음 프레임에 치워진다.
var is_thing := false ## 몹이 아닌 것. 남은 적으로 세지 않는다.
var faction := "" ## 소속. 손가락이면 finger, 그 가운데 검지면 index
var ills := Ills.new()
var shared := CALM ## 같은 팀 사람들이 건 것 가운데 가장 센 것. 읽기만 하고, 다인전에서 IllShare만 새것으로 바꾼다.
var net_id := 0 ## 다인전에서 방장이 붙인 번호
var lure := randf() ## 모닥불 지키기에서 피로 물든 자에게 이끌리는지 정하는 값. CAMP_LURE보다 작으면 이끌린다.
var quarry: Fighter ## 한동안 이 사람만 노린다.
var quarry_left := 0.0
var grips := {} ## 다인전에서 다른 사람이 건 것들. 번호 -> {pace, force, bits}

var _sprite := Sprite2D.new()
var _flash := 0.0
var _betray_wait := 0.0 ## 제어를 잃은 동안 다음에 때릴 때까지(초)
var _stun := 0.0 ## 기절이 풀릴 때까지 남은 시간(초)


func _init(data: Dictionary, texture: Texture2D, frames: int, shadow_texture := SHADOW) -> void:
	hp = data.hp
	max_hp = data.hp
	damage = data.damage
	speed = data.speed * randf_range(0.9, 1.1)
	xp = data.xp
	var shadow := Sprite2D.new()
	shadow.texture = shadow_texture
	shadow.z_index = -1
	add_child(shadow)
	_sprite.texture = texture
	_sprite.hframes = frames
	add_child(_sprite)


## 곧 때릴 기술의 세기에 맞춰 한도를 정하고, 세기를 그대로 돌려준다. 보스만 쓴다.
func heft(ratio: float) -> float:
	blow_weight = Balance.blow_weight(ratio)
	return ratio


## 몸 둘레에 밝은 외곽선을 두른다.
func show_outline() -> void:
	_sprite.material = ShaderMaterial.new()
	_sprite.material.shader = OUTLINE
	_sprite.material.set_shader_parameter("frames", _sprite.hframes)


## 땅을 달려 들이받는 중인지. 구조물에 막히면 면을 타고 미끄러지고, 갈 곳이 없으면 bump()로 멈춘다.
func is_charging() -> bool:
	return false


## 들이받으러 달려가는 방향
func charge_way() -> Vector2:
	return Vector2.ZERO


## 미끄러져 비껴난 만큼 달려갈 자리도 옮긴다. 그래야 같은 방향으로 같은 시간만큼 달린다.
func veer(_by: Vector2) -> void:
	pass


## 뛰어올라 있는지. 구조물을 넘어간다.
func is_airborne() -> bool:
	return false


## 달리다가 구조물 사이의 구석에 몰렸다.
func bump() -> void:
	pass


## 매 프레임 target을 상대로 움직인다.
func chase(_target: Fighter, _delta: float) -> void:
	pass


## 색과 기절 시간을 처리한다. 움직일 수 있으면 true.
func _tick(delta: float) -> bool:
	quarry_left = maxf(quarry_left - delta, 0.0)
	_flash = maxf(_flash - delta, 0.0)
	_stun = maxf(_stun - delta, 0.0)
	_sprite.modulate = Color(4, 4, 4) if _flash > 0.0 else STUN_COLOR if _stun > 0.0 else BURST_COLOR if ills.burst > 0.0 else Color.WHITE
	return _stun <= 0.0


## 상대와 겹치면 밖으로 밀려난다. 발 위치가 떨어져 있어야 누가 앞인지 보인다.
func keep_off(target: Fighter) -> void:
	if is_huge:
		return
	var gap := (position - target.position) * Vector2(BODY_WIDTH, 1.0)
	if gap.length() < BODY_GAP:
		var side := gap.normalized() if gap != Vector2.ZERO else Vector2.RIGHT
		position = target.position + side * BODY_GAP / Vector2(BODY_WIDTH, 1.0)


## 뛰었다가 at에 내려선다. 상대와 겹쳐 떨어졌다가 튕겨 나오지 않게 바로 곁에 선다.
func _come_down(at: Vector2, target: Fighter) -> void:
	var side := position
	position = at
	if is_instance_valid(target):
		if at.distance_to(target.position) < BODY_GAP: # 오던 쪽에 내려선다.
			position = target.position + target.position.direction_to(side)
		keep_off(target)


## 맞는지 확인할 몸의 위치들
func body() -> Array[Vector2]:
	return [position + Vector2(0, -7)]


## 모습을 감추고 있는지. 머리 위의 표시도 함께 감춘다.
func is_unseen() -> bool:
	return is_gulped()


## 몸을 이루는 그림들
func figure() -> Array[Sprite2D]:
	return [_sprite]


## 발에서 머리까지의 높이
func height() -> float:
	return _sprite.texture.get_height() / 2.0 - _sprite.offset.y


## 실제로 받을 피해
func reduce(amount: float) -> float:
	return amount


## 체력을 회복하고 실제로 회복한 양을 돌려준다. 공간참에 베였으면 덜 회복한다. 적의 회복은 모두 이것을 거친다.
func recover(amount: float) -> float:
	var before := hp
	hp = minf(hp + amount * (1.0 - Balance.UNHEAL_CUT if ill("unheal") > 0.0 else 1.0), max_hp)
	return hp - before


## 가량선생으로 길어진 공격 간격. 공격이 돌아오는 빠르기에 곱한다.
func lag() -> float:
	return 1.0 / (1.0 + Balance.JG_SLOW * (0.5 if is_boss else 1.0)) if ill("jg_slow") > 0.0 else 1.0


## 이번 공격을 피했는지
func dodges() -> bool:
	return false


## 플레이어의 공격을 피하고 되돌려 줄 확률
func reflect_chance() -> float:
	return 0.0


## 플레이어의 스킬에 맞을 때마다 부른다.
func on_skilled() -> void:
	pass


## 받는 피해의 배수. is_magic은 마력을 쓰는 스킬인지
func resist(_is_magic: bool) -> float:
	return 1.0


## 움직임의 빠르기. 침잠과 진창으로 느려진다.
func pace() -> float:
	var slow := seed_slow
	if ills.sink > 0.0:
		slow = Balance.SINK_SLOW_BOSS if is_boss else Balance.SINK_SLOW
	if ills.mud > 0.0:
		slow = maxf(slow, Balance.MUD_SLOW * (0.5 if is_boss else 1.0))
	if ills.deep_sink > 0.0:
		slow = maxf(slow, Balance.DEEP_SINK_BOSS if is_boss else Balance.DEEP_SINK)
	if ills.heavy > 0.0:
		slow = maxf(slow, Balance.MASS_SLOW_BOSS if is_boss else Balance.MASS_SLOW)
	if ills.heel > 0.0:
		slow = maxf(slow, ills.heel_slow)
	if ills.new_moon > 0.0:
		slow = maxf(slow, Balance.NEW_MOON_SLOW_BOSS if is_boss else Balance.NEW_MOON_SLOW)
	if ills.rib > 0.0:
		slow = maxf(slow, Balance.CAL_RIB_SLOW_BOSS if is_boss else Balance.CAL_RIB_SLOW)
	if ills.rust > 0.0:
		slow = maxf(slow, Balance.DUST_SLOW)
	if ills.powder > 0.0:
		slow = maxf(slow, ills.powder_slow)
	if ills.blocked > 0.0:
		slow = maxf(slow, Balance.FUNC_BLOCK_SLOW_BOSS if is_boss else Balance.FUNC_BLOCK_SLOW)
	if ills.no_make > 0.0:
		slow = maxf(slow, Balance.CUT_SLOW)
	if ills.bind > 0:
		slow = maxf(slow, Balance.BIND_SLOW_BOSS if is_boss else Balance.BIND_SLOW)
	if ills.night > 0.0:
		slow = maxf(slow, Balance.NIGHT_SLOW_BOSS if is_boss else Balance.NIGHT_SLOW)
	if ills.whistle > 0.0:
		slow = maxf(slow, Balance.WHISTLE_SLOW_BOSS if is_boss else Balance.WHISTLE_SLOW)
	if ills.plum > 0 and ills.is_iced:
		slow = maxf(slow, Balance.PLUM_SLOW_BOSS if is_boss else Balance.PLUM_SLOW)
	if ills.caged > 0.0:
		slow = maxf(slow, Balance.PRISON_SLOW)
	if ills.scar > 0.0:
		slow = maxf(slow, Balance.MAB_SCAR_SLOW_BOSS if is_boss else Balance.MAB_SCAR_SLOW)
	if ills.song > 0.0:
		slow = maxf(slow, Balance.SRN_SONG_SLOW_BOSS if is_boss else Balance.SRN_SONG_SLOW)
	if ills.yj_cold > 0.0:
		slow = maxf(slow, ills.yj_cold_slow)
	if ill("jr_slow") > 0.0:
		slow = maxf(slow, Balance.JR_BREAK_BOSS if is_boss else Balance.JR_BREAK_SLOW)
	if ills.strait > 0.0:
		slow = maxf(slow, Balance.SRN_STRAIT_SLOW)
	if ills.sea > 0.0:
		slow = maxf(slow, Balance.CHH_SEA_SLOW_BOSS if is_boss else Balance.CHH_SEA_SLOW)
	if ills.panic > 0.0 and is_boss:
		slow = maxf(slow, Balance.PANIC_SLOW_BOSS)
	return minf(1.0 - slow, outer_pace())


## 이 적이 주는 피해에 곱하는 값
func force() -> float:
	return _weakened_by(shared) * (outer_force(Party.now.me()) if not grips.is_empty() and Party.is_on() else 1.0)


## 내가 약하게 만든 만큼만 곱한 값. 방장에게는 이것만 알린다.
func own_force() -> float:
	return _weakened_by(CALM)


## 나와 team이 건 약화. 같은 이름은 한 번만, 쌓이는 것은 많은 쪽으로 센다.
func _weakened_by(team: Ills) -> float:
	return (1.0 - Balance.DANJI_WEAK if ills.weak + team.weak > 0.0 else 1.0) * (1.0 - maxi(ills.decrescendo, team.decrescendo) * Balance.DECRESCENDO_WEAK) * (1.0 - Balance.VOICE_WEAK if ills.hushed + team.hushed > 0.0 else 1.0) \
			* (1.0 - Balance.FUNC_BLOCK_WEAK if ills.blocked + team.blocked > 0.0 else 1.0) * (1.0 - Balance.CUT_WEAK_BOSS if ills.no_boost + team.no_boost > 0.0 and is_boss else 1.0) \
			* (1.0 - (Balance.CHAOS_WEAK_BOSS if is_boss else Balance.CHAOS_WEAK) if ills.chaos + team.chaos > 0.0 else 1.0) \
			* (1.0 - (Balance.MAB_SCAR_WEAK_BOSS if is_boss else Balance.MAB_SCAR_WEAK) if ills.scar + team.scar > 0.0 else 1.0) \
			* (1.0 - (Balance.SRN_SWAN_WEAK_BOSS if is_boss else Balance.SRN_SWAN_WEAK) if ills.swan or team.swan else 1.0) \
			* (1.0 - Balance.TJ_FRAIL if ills.tj_frail + team.tj_frail > 0.0 else 1.0)


## 공격에 맞는다. 쓰러지면 true.
func hit(amount: float, push: Vector2) -> bool:
	knockback = push
	_flash = 0.09
	return lose(amount)


## 체력만 줄어든다. 출혈처럼 맞은 것이 아닌 피해에 쓴다. 쓰러지면 true.
func lose(amount: float) -> bool:
	hp -= amount
	return hp <= 0.0


## before였던 체력에서 실제로 깎인 만큼. 이미 쓰러진 적이면 before가 음수이므로 0으로 본다.
func lost(before: float) -> float:
	return maxf(maxf(before, 0.0) - maxf(hp, 0.0), 0.0)


## 겁에 질린다. 칸에 서는 몹은 달아나지 못하고 얼어붙고, 보스는 느려지기만 한다.
func panic(time: float) -> void:
	ills.panic = time
	if is_boss:
		return
	if can_flee():
		danger.clear(self)
	else:
		stun(time)


func can_flee() -> bool:
	return not on_board and not is_boss


## 겁에 질린 동안 from에게서 달아난다.
func flee(from: Vector2, delta: float) -> void:
	if not _tick(delta):
		return
	var way := from.direction_to(position)
	position += way * speed * Balance.PANIC_SPEED * pace() * delta
	_sprite.frame = int(ills.panic * 8.0) % 2
	if absf(way.x) > 0.2:
		_sprite.flip_h = way.x < 0.0


## 제어 절단과 꼭두각시 인형: 다른 몹을 뒤쫓는다. 이번에 때렸으면 true. 칸에 서는 몹은 제자리에서 때린다.
func betray(prey: Enemy, delta: float) -> bool:
	if not _tick(delta):
		return false
	_betray_wait -= delta * pace()
	if prey == null:
		return false
	var way := position.direction_to(prey.position)
	if absf(way.x) > 0.2:
		_sprite.flip_h = way.x < 0.0
	if position.distance_to(prey.position) > (Balance.BETRAY_REACH_BOARD if on_board else Balance.BETRAY_REACH):
		if not on_board:
			position += way * speed * pace() * delta
			_sprite.frame = int(maxf(ills.no_control, ills.puppet) * 6.0) % 2
		return false
	if _betray_wait > 0.0:
		return false
	_betray_wait = Balance.BETRAY_INTERVAL
	return true


## 핵심 절단과 봉인 자물쇠: 공격하지 못하고 걷기만 한다.
func shuffle_to(target: Fighter, delta: float) -> void:
	if not _tick(delta) or on_board:
		return
	var way := position.direction_to(target.position)
	if position.distance_to(target.position) > 28.0:
		position += way * speed * pace() * delta
	_sprite.frame = int(maxf(ills.no_core, ills.locked) * 5.0) % 2
	if absf(way.x) > 0.2:
		_sprite.flip_h = way.x < 0.0


## 이만큼 다칠 공격을 알아채고 피했는지
func glimpses(_amount: float) -> bool:
	return false


func stun(time: float) -> void:
	_stun = maxf(_stun, time)
	danger.clear(self)


## 공격을 준비하고 있는지
func is_winding() -> bool:
	return danger.left(self) > 0.0


## 쓰러져서 사라지기 직전에 부른다.
func fall() -> void:
	danger.clear(self)


# --- 다인전 ---

func outer_pace() -> float:
	if grips.is_empty():
		return 1.0
	return grips.values().reduce(func(least, grip): return minf(least, grip.pace), 1.0)


## 방장: to가 맞을 때, to의 다른 팀이 약하게 만든 만큼 곱하는 값. 같은 팀이 건 것은 to 쪽에서 shared로 셈한다.
func outer_force(to: int) -> float:
	var ratio := own_force() if to != Party.now.me() and Party.now.are_foes(Party.now.me(), to) else 1.0
	for id: int in grips:
		if Party.now.are_foes(id, to):
			ratio *= grips[id].force
	return ratio


## 나나 같은 팀 사람이 건 그 상태의 센 쪽. "그 상태인가"와 쌓인 수를 물을 때 쓴다. 지속 피해의 양과 터뜨릴 것은 ills에서 읽는다.
func ill(id: String) -> float:
	return maxf(float(ills.get(id)), float(shared.get(id)))


func is_gripped(id: int, ill: String) -> bool:
	return grips.has(id) and grips[id].bits & 1 << Coop.GRIPS.find(ill) != 0


## 나나 다른 사람이 그 상태에 빠뜨렸는지
func is_held(ill: String) -> bool:
	if ill == "no_boost" and shared.no_boost > 0.0: # 나머지는 방장이 grips로 안다.
		return true
	return ills.get(ill) > 0.0 or not grips.is_empty() and grips.keys().any(func(id): return is_gripped(id, ill))


## 시샤에게 삼켜졌는지. 움직이지도 맞지도 않는다.
func is_gulped() -> bool:
	return not is_boss and (ills.sis_gulp > 0.0 or shared.sis_gulp > 0.0)


func stun_left() -> float:
	return _stun


func flash() -> void:
	_flash = 0.09


## 다른 화면에 장면을 알릴 그림
func puppet_figure() -> Sprite2D:
	return figure()[0]


## 겉모습이 둘인 몹이 지금 둘째 모습인지
func is_changed() -> bool:
	return false


func change(_on: bool) -> void:
	pass


## 방장이 움직이는 몹의 색과 기절 시간만 흐르게 한다.
func tick_puppet(delta: float) -> void:
	_tick(delta)
	queue_redraw()
