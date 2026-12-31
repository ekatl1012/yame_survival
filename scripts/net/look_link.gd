class_name LookLink
extends RefCounted
## 다인전에서 저마다 몸에 두르거나 곁에 띄우거나 바닥에 남긴 것을 서로 보여준다. 한 번 터지는 연출은 Effects가 따로 알린다.
## 켜져 있는 것만 모아, 바뀌었을 때와 가끔 한 번씩 보낸다. 겉모습만 맞추고 피해는 주인이 계산한다.

const TICK := 0.1
const AGAIN := 1.0 ## 바뀌지 않아도 이만큼마다 다시 보낸다. 놓쳤거나 늦게 들어온 사람도 보게 된다.

var _coop: Coop
var _game: Game
var _views := {} ## 사람 -> LookView
var _heard := {} ## 사람 -> 마지막으로 받은 순서
var _serial := 0
var _wait := 0.0
var _again := 0.0
var _sent := {} ## 지난번에 보낸 것
var _do_was := Vector2.ZERO


func _init(coop: Coop, game: Game) -> void:
	_coop = coop
	_game = game
	coop.listen("looks", _on_looks)
	coop.listen("chh_leap", func(from: int, _args: Array):
		if _coop.others.has(from):
			CheonhyeSkills.rise(_coop.others[from].hero))


func step(delta: float) -> void:
	_wait -= delta
	_again -= delta
	if _wait > 0.0:
		return
	_wait = maxf(_wait + TICK, 0.0)
	var looks := _body_looks() if not _game.player.dead else {}
	var lefts := {}
	_add_floors(looks, lefts)
	var is_same := looks == _sent
	if is_same and (looks.is_empty() or _again > 0.0):
		return
	_again = AGAIN
	_serial += 1
	var parcel := [_serial, looks, lefts, Time.get_ticks_msec()]
	if looks.keys() == _sent.keys():
		Party.now.stream("looks", parcel)
	else: # 켜지고 꺼진 것은 빠짐없이 알린다.
		Party.now.tell("looks", parcel)
	_sent = looks


func clear(id: int) -> void:
	if _views.has(id):
		_views[id].leave()
		_views.erase(id)
	_heard.erase(id)


func _on_looks(from: int, args: Array) -> void:
	var other: RemotePlayer = _coop.others.get(from)
	if other == null or args[0] <= _heard.get(from, 0):
		return
	_heard[from] = args[0]
	if not _views.has(from):
		if args[1].is_empty():
			return
		_views[from] = LookView.new(other, _game)
		_game.add_look(_views[from])
	_views[from].take(args[1], args[2], args[3], Party.now.lateness(from, args[3]))


# --- 내가 두른 것 ---

## 몸을 따라다니는 것
func _body_looks() -> Dictionary:
	var p := _game.player
	var on := {
		"dye": p.sila.is_dyed() and Skins.base(p.hero.costume) != Sila.ID and not p.is_hidden(), "parry": p.mable.parry_left > 0.0, "timje": p.timje.is_on,
		"judge": p.yehyeon.judge_left > 0.0, "slay": p.yehyeon.slay_left > 0.0, "advent": p.yehyeon.advent_left > 0.0,
		"gale": p.taehyeon.don_left > 0.0, "ring": p.jinyeong.is_small(), "giant": p.jinyeong.is_small() and p.jinyeong.is_giant(),
		"spirit": p.passive("starlight") > 0.0, "bloom": p.unru.is_blooming, "full": p.unru.is_blooming and p.unru.is_full,
		"moon": p.terra.domain_left > 0.0, "ward": _game.effects._guarding() > 0.0, "ringing": p.terra.ring_left > 0.0,
	}
	var looks := {}
	for key: String in on:
		if on[key]:
			looks[key] = true
	if p.terra.stage > 0:
		looks.peel = p.terra.stage
	if p.office.is_true_patience() and p.office.restraint > 0:
		looks.glow = snappedf(p.office.restraint / float(Balance.TRUE_RESTRAINT_MAX), 0.1)
	if is_instance_valid(p.remiel.hooked) and p.remiel.hooked.net_id != 0 and not p.is_hidden():
		looks.hook = p.remiel.hooked.net_id
	var spears := _game.siren_skills._spears
	if not spears.is_empty():
		looks.spears = spears.map(func(spear): return spear.power < 1.0)
	var pilhyeon := _game.pilhyeon_skills
	if not pilhyeon._shades.is_empty() or pilhyeon.echoed > 0:
		looks.shades = [pilhyeon._shades.size(), pilhyeon.echoed, pilhyeon.last_echo]
	var partner := _game.sienaid_skills.partner()
	if partner:
		looks.do = [partner.position.round(), partner.position != _do_was, partner._motion.flip_h, partner.acts, partner.last_act, p.sienaid.is_deep(), partner.hero.lent(), snappedf(p.sienaid.do_left, 0.05)]
		_do_was = partner.position
	return looks


## 바닥에 남긴 것과 괴담이 불러낸 것. 쓰러진 뒤에도 남는다. 줄어드는 시간은 lefts에 따로 담아, 그것만 바뀌어서는 보내지 않는다.
func _add_floors(looks: Dictionary, lefts: Dictionary) -> void:
	var rin := _game.rin_skills
	var shards := _game.player.rin.shards
	if not shards.is_empty():
		looks.shards = PackedByteArray(shards.map(func(shard): return shard.look))
		lefts.shards = PackedFloat32Array(shards.map(func(shard): return shard.left))
		if rin._is_staging: # 도는 자리는 받는 쪽이 그린다.
			looks.silver = true
		else:
			looks.spots = PackedVector2Array(shards.map(func(shard): return shard.at.round()))
	if not rin._floor.wires.is_empty():
		var ends := PackedVector2Array()
		for wire in rin._floor.wires:
			ends.append_array(wire)
		looks.wires = ends
	var copies := _game.damyeon_skills._copies
	var clouds: Array = rin._floor.clouds + copies.rin._floor.clouds
	if not clouds.is_empty():
		looks.clouds = clouds.map(func(cloud): return [cloud.at, cloud.radius])
		lefts.clouds = clouds.map(func(cloud): return cloud.left)
	var steps: Array = _game.dabi_skills._fire.steps + copies[Dabi.ID]._fire.steps
	if not steps.is_empty():
		looks.steps = PackedVector2Array(steps.map(func(fire): return fire.at.round()))
		lefts.steps = PackedFloat32Array(steps.map(func(fire): return fire.left))
	var seas: Array = _game.dabi_skills._fire.seas + copies[Dabi.ID]._fire.seas
	if not seas.is_empty():
		looks.seas = seas.map(func(sea): return [sea.at, sea.radius, sea.whole])
		lefts.seas = seas.map(func(sea): return sea.left)
	var props: Array = _game.pilhyeon_skills.shown() + copies.pilhyeon.shown()
	if not props.is_empty():
		looks.props = props.map(func(prop): return [prop.get_instance_id(), prop._kind, prop.position.round(), prop.frame if prop.is_still else -1, prop.flip_h])
	var shadows := _game.pilhyeon_skills._shadows
	if not shadows.is_empty():
		looks.shadows = PackedVector2Array(shadows)
