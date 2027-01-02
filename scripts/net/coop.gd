class_name Coop
extends Node2D
## 다인전의 게임 쪽. 몹과 웨이브는 방장이 계산해 알리고, 피해와 스킬은 각자 계산해 방장에게 보낸다.
## 상태 이상은 건 사람 쪽에서만 이어지고, 느려짐과 기절처럼 움직임에 드는 것만 방장에게 알린다.

const TICK := 1.0 / 15.0
const STATE_TICK := 1.0 / 20.0
const FAST := 1.5 ## 사람이 적으면(Party.is_few) 이만큼 더 자주 보낸다.
const CHUNK := 80 ## 한 번에 보내는 몹의 수
const CELL := 14 ## 몹 하나의 바이트 수
const STEP := 4.0 ## 자리를 1/4도트까지 보낸다.
const FOLLOW := 16.0
const GRIP_TURNS := 3 ## 몹에게 건 것을 이만큼의 프레임에 나눠 살핀다.
const DRAW_MARGIN := 260.0 ## 화면 밖으로 이보다 먼 연출은 그리지 않는다.
const JUMP := 120.0
const WARN_LATE := 0.4 ## 늦게 온 예고를 이만큼까지 당겨 떨어뜨린다(초).
const TALLY_TICK := 3.0 ## 결과표에 들어갈 것을 알리는 간격(초)
const PASSED: Array[String] = ["take_damage", "seep", "take_sure_damage", "add_nerve", "add_bleed", "add_radiance", "add_crescendo", "lose_mp", "stagger", "stain", "ink", "drench", "trap", "cage", "charm", "dash", "heal", "raise_shield", "rei_suffer", "rei_expose", "rei_block", "rei_clear", "rei_struck", "mable_wound", "timje_shock", "ana_expose", "jg_mark", "jg_shut", "jr_prey", "yo_traced", "yo_untraced", "siren_despair", "siren_weaken", "siren_lull", "siren_sink", "siren_pin", "siren_grieve", "riche_rob", "riche_lock", "riche_shuffle", "riche_bait", "riche_litter", "riche_pick", "riche_gather", "ward", "sila_ward", "sila_shelter"]
const KIND: Array[String] = ["heal", "raise_shield", "sila_shelter", "bond_wool", "bond_aid", "bond_bless", "bond_domain", "bond_together", "bond_escort", "bond_parry", "bond_over", "bond_share"] ## 방장이 아니어도 같은 팀에게 주거나 부탁할 수 있는 것
const DRAWN: Array[String] = ["play", "play_behind", "fly", "line", "span", "wave", "shatter", "slash", "number", "echo", "launch", "spill_dice"]
const GRIPS: Array[String] = ["panic", "no_control", "puppet", "no_core", "locked", "taunt", "no_make", "no_boost", "ptsd"]

signal results_changed

var others := {} ## 번호 -> RemotePlayer
var results := {} ## 번호 -> {name, color, dealt, healed, kills, is_gone}. 나간 사람의 것도 남긴다.
var extra_columns: Array = [] ## 놀이마다 결과표의 앞에 더하는 칸의 이름
var extra_scores := {} ## 번호 -> 그 칸에 적을 글들
var theme := ""
var boss_kind := ""
var intruder := "" ## 이번 웨이브의 끝에 끼어들 보스
var arena := Rect2i() ## 보스전의 무대
var link: BossLink ## 보스전이 아니면 null
var place := Vector2.ZERO ## 방장이 서 있던 자리. 바닷가와 세계수의 자리를 맞춘다.
var left := 0 ## 아직 나오지 않은 몹의 수
var is_waiting := false ## 카드를 다 고르고 다른 사람을 기다리는 중
var is_over := false
var is_opening := false ## 방장: 모두 카드를 골라 다음 웨이브를 여는 중. 테마나 히든 시련을 고르는 동안도 든다.
var is_choosing_gift := false ## 시련에 들고 갈 스킬을 고르는 중

var condition: Condition ## 사람마다 걸린 상태를 맞춘다.
var ally_link: AllyLink ## 소환수를 맞춘다.
var look_link: LookLink ## 몸에 두르거나 바닥에 남긴 것을 맞춘다.
var news: TeamNews ## 맞은 것을 같은 팀에게 알린다.
var tossed: TossedItems ## 던진 아이템
var pot: TrialPot ## 함께 정하는 히든 시련
var theme_pot: ThemePot ## 함께 고르는 다음 테마
var _purses := {} ## 방장: 번호 -> 가진 YAME DICE
var _lucks := {} ## 방장만 쓴다. 번호 -> 아이템 등장 확률
var duel: Duel ## 경쟁전이 아니면 null
var raise_pot: RaisePot ## 운명점을 모아 쓰러진 동료를 일으킨다. 경쟁전이거나 RP 모드면 null
var keeper: PartySave ## 판을 저장하고 잇는다. 경쟁전이면 null
var camp: Camp ## 모닥불 지키기가 아니면 null

var _game: Game
var _desks := {} ## 소식의 종류 -> 받을 곳(Callable)
var _friends: FriendsView
var _wait := 0.0
var _tally_wait := TALLY_TICK
var _state_wait := 0.0
var _next_id := 1
var _by_id := {} ## 번호 -> 몹
var _next_zone := 1
var _known_zones := {} ## 받는 쪽: 이미 받은 예고의 번호
var _warned := {} ## 번호 -> 예고한 자리
var _flights: Flights ## 다른 사람이 쏘아 날아가는 것
var _drawings: Array = [] ## 이번에 그린 연출. 모아서 보낸다.
var _ready_ones := {}
var _arrived := {}
var _chosen := {} ## 카드나 스킬을 다 고른 사람의 번호
## 받는 쪽
var _goals := {} ## 번호 -> 몹이 갈 자리(Glide)
var _set_at := {} ## 번호 -> 지난번에 놓은 자리
var _held := {} ## 번호 -> 지난번에 알린 움직임 상태
var _stuns := {}
var _blows: Array = [] ## 아직 보내지 않은 피해 [번호, 피해, 밀기, 맞았는지]
var _sent: Array[Dictionary] = [] ## 방장이 아직 셈하지 않은 피해 {seq, sums}
var _seq := 0
var _heard := {} ## 번호 -> 방장이 셈한 마지막 순서
var _gone := {} ## 이미 치운 몹의 번호
var _watch := 0 ## 관전하는 사람
var _grip_turn := 0


func _init(game: Game) -> void:
	_game = game


func _ready() -> void:
	Party.now.coop = self
	Party.now.catch_up.call_deferred()
	for id: int in Party.now.members:
		results[id] = {"name": Party.now.title(id), "color": Party.now.color(id), "dealt": 0.0, "healed": 0.0, "kills": 0, "is_gone": false}
	for id: int in Party.now.others():
		var other := RemotePlayer.new(id, self)
		others[id] = other
		if shares():
			_game.add_actor(other)
			_game.add_flame(other)
	_flights = Flights.new(_game)
	_game.add_flights(_flights)
	condition = Condition.new(self, _game)
	listen("tj_foul", _game.timje_skills.take_foul)
	ally_link = AllyLink.new(self, _game)
	look_link = LookLink.new(self, _game)
	news = TeamNews.new(self, _game)
	add_child(WaitBar.new(self))
	if is_duel():
		duel = Tail.new(self, _game) if Waves.play == "tail" else Tag.new(self, _game) if Waves.play == "tag" else Siege.new(self, _game) if Waves.play == "siege" else Duel.new(self, _game)
		add_child(duel)
	if Waves.has_fire():
		camp = Traitor.new(self, _game) if Waves.play == "traitor" else Camp.new(self, _game)
		add_child(camp)
	if not is_duel():
		keeper = PartySave.new(self, _game)
		if Waves.play == "traitor": # 역할이 있는 판은 저장하지 않는다.
			keeper.drop()
		if not RolePlay.is_on():
			raise_pot = RaisePot.new(self, _game)
			add_child(raise_pot)
	_game.add_over_dark(PinView.new(self, _game))
	_friends = FriendsView.new(self, _game)
	_game.add_over_dark(_friends)
	tossed = TossedItems.new(self, _game)
	_game.drops.add_child(tossed)
	pot = TrialPot.new(self, _game)
	add_child(pot)
	theme_pot = ThemePot.new(self, _game)
	add_child(theme_pot)
	_game.player.hero.posed.connect(func(skill: String): Party.now.stream("pose", [skill]))
	_game.player.inventory.changed.connect(_send_gear)
	_game.orbs.shared.connect(func(parts: Dictionary):
		if shares():
			Party.now.tell("xp", [parts]))
	if shares():
		_join_props()
		_join_bosses()
	if keeper:
		listen("hail", func(from: int, args: Array):
			if from == 1:
				_game.notice("%s 님이 웨이브가 끝나면 합류합니다" % args[0]))
		listen("joined", func(from: int, args: Array):
			if from == 1 and args[0] != Party.now.me():
				_on_joined(args[0], args[1], args[2]))
		listen("so_far", func(from: int, args: Array):
			if from == 1:
				results.merge(args[0], true)
				results_changed.emit())
	_game.effects.drawn.connect(func(method: String, args: Array): _drawings.append([method, args]))


## 구조물의 소식을 받는다. 참가자는 때렸다고만 알리고, 다치고 부서지는 것은 방장이 정해 모두에게 알린다.
func _join_props() -> void:
	listen("prop_hit", func(_from: int, args: Array):
		if is_host():
			_game.wear_prop(args[0], args[1], args[2], args[3]))
	listen("tree_hit", func(from: int, args: Array):
		if is_host():
			_game.judge_tree(from, args[0]))
	listen("tree_down", func(from: int, args: Array):
		if from == 1 and not is_host():
			_game.fell_tree(args[0] == Party.now.me()))
	listen("slain", func(from: int, args: Array):
		var foe: Enemy = enemy_of(args[0])
		if from == 1 and is_instance_valid(foe):
			_game.on_slain(foe, args[1]))
	listen("last_blow", func(from: int, args: Array):
		if from == 1 and not is_host():
			_game.mark_theft(args[1], args[0] == Party.now.me()))
	listen("team_slain", func(from: int, args: Array):
		if from == 1 and not is_host():
			_game.credit_slain(args[0], args[1], args[2]))
	listen("prop_worn", func(from: int, args: Array):
		if from == 1 and not is_host():
			_game.settle_prop(args[0], args[1], args[2]))


## 보스전의 소식을 받는다. 모두 방장이 보낸다.
func _join_bosses() -> void:
	if is_host():
		_game.stains.added.connect(func(method: String, args: Array): Party.now.tell("stains", [method, args]))
		listen("risen", func(from: int, _args: Array): _on_risen(from))
		listen("missed", func(from: int, _args: Array):
			if link:
				link.on_missed(person(from)))
		listen("copied", func(_from: int, args: Array):
			if link:
				link.on_copied(Parcel.unpack(args[0], self)))
		return
	_game.mimic.missed.connect(func(): Party.now.tell("missed", [], 1))
	_game.mimic.copied.connect(func(move: Dictionary): Party.now.tell("copied", [Parcel.pack(move)], 1))
	listen("boss", func(from: int, args: Array):
		if from == 1 and link:
			_hear(args[3])
			link.take(args[0], args[1], args[2], args[4], args[5]))
	listen("boss_at", func(from: int, args: Array):
		if from == 1 and link:
			link.take_spots(args[0], args[1], args[2]))
	listen("boss_signal", func(from: int, args: Array):
		if from == 1 and link:
			link.take_signal(args[0], args[1], Parcel.unpack(args[2], self)))
	listen("boss_down", func(from: int, args: Array):
		if from == 1 and link:
			_game.follow_fall(link.boss_of(args[0]), args[1], args[2]))
	listen("prop", func(from: int, args: Array):
		if from == 1 and link:
			link.add_prop(args[0], args[1]))
	listen("unprop", func(from: int, args: Array):
		if from == 1 and link:
			link.drop_prop(args[0]))
	listen("prop_at", func(from: int, args: Array):
		if from == 1 and link:
			link.move_prop(args[0], args[1], args[2], args[3]))
	listen("stains", func(from: int, args: Array):
		if from == 1 and args[0] in ["add_patch", "add_fire"]:
			_game.stains.callv(args[0], args[1]))
	listen("risen", func(from: int, _args: Array): _on_risen(from))


## 보스들을 세웠다. 방장의 보스를 다른 사람도 똑같이 따라 그린다.
func meet(bosses: Array[Boss]) -> void:
	link = BossLink.new(self, _game, bosses)
	for boss in bosses:
		_by_id[boss.net_id] = boss
		_set_at[boss.net_id] = boss.position


## 보스전이 끝났다.
func part() -> void:
	if link:
		link.close()
		link = null


func forget_enemy(id: int) -> void:
	_forget(id)


## 방장: 보스 한 명이 쓰러졌다. crushed는 판 뒤집기에 맞은 사람들
func tell_down(boss: Boss, is_last: bool, crushed: Array[Fighter] = []) -> void:
	if link and boss.net_id != 0:
		for id: int in others:
			Party.now.tell("boss_down", [boss.net_id, is_last, others[id] in crushed], id)
		_forget(boss.net_id)


## 사람 수만큼 더 튼튼하게 한다.
func toughen(enemy: Enemy, ratio: float) -> void:
	enemy.max_hp *= ratio
	enemy.hp *= ratio


func _exit_tree() -> void:
	if keeper:
		keeper.flush()
	for other: RemotePlayer in others.values():
		if not other.is_inside_tree():
			other.free()
	Waves.trial = "" # 시련의 난이도가 혼자 하는 판에 남지 않게 한다.
	Waves.play = ""
	if Party.is_on(): # 방으로 돌아가는 길이면 연결을 남긴다.
		Party.close()


## 같은 몹을 함께 잡는지. 경쟁전도 한곳에서 함께 잡고, 마지막 웨이브에는 한 곳에서 서로 싸운다.
func shares() -> bool:
	return true


## 경쟁전에서 서로 싸우는 마지막 웨이브인지
func is_last_duel(number: int) -> bool:
	return duel != null and duel.is_last(number)


## 방장: 누구든 YAME DICE를 갖고 있는지
func has_dice() -> bool:
	_purses[1] = SaveData.yame_dice
	return Party.now.members.keys().any(func(id): return _purses.get(id, 0) > 0)


## 방장: 다른 사람들 가운데 가장 낮은 아이템 등장 확률
func least_luck() -> float:
	return Party.now.members.keys().reduce(func(least, id): return minf(least, _lucks.get(id, 1.0)), 1.0)


func friends_view() -> FriendsView:
	return _friends


func is_duel() -> bool:
	return Party.now.rules.kind == "duel"


func is_host() -> bool:
	return Party.now.is_host


func is_guest() -> bool:
	return shares() and not is_host()


## 살아 있는 다른 사람들
func standing() -> Array:
	return others.values().filter(func(other): return not other.dead)


## 나를 넣은 모든 사람
func everyone() -> Array[Player]:
	var list: Array[Player] = [_game.player]
	list.append_array(others.values())
	return list


## 나를 넣은 살아 있는 사람들
func people() -> Array[Player]:
	return everyone().filter(func(one: Player): return not one.dead)


func person(id: int) -> Player:
	return _game.player if id == Party.now.me() else others.get(id)


func enemy_of(id: int) -> Enemy:
	var enemy: Variant = _by_id.get(id)
	return enemy if is_instance_valid(enemy) else null


## 방장: 사람마다 어디까지 셈했는지
func acks() -> Dictionary:
	return _heard.duplicate()


## 받는 쪽: 방장이 아직 셈하지 않은, 내가 그 몹에게 준 피해
func unheard(id: int) -> float:
	var sum := 0.0
	for one in _sent:
		sum += one.sums.get(id, 0.0)
	for blow: Array in _blows:
		if blow[0] == id:
			sum += blow[1]
	return sum


## 받는 쪽: unheard를 모든 몹에 한 번에 셈한 것. 번호 -> 피해
func _unheard_all() -> Dictionary:
	var sums := {}
	for one in _sent:
		for id: int in one.sums:
			sums[id] = sums.get(id, 0.0) + one.sums[id]
	for blow: Array in _blows:
		sums[blow[0]] = sums.get(blow[0], 0.0) + blow[1]
	return sums


## 새 소식의 받을 곳을 정한다. to_do는 (보낸 사람, 내용)을 받는다.
func listen(kind: String, to_do: Callable) -> void:
	_desks[kind] = to_do


## 한 명 늘 때마다 share만큼 커지는 배수
func scale_for(share: float) -> float:
	return 1.0 + share * (Party.now.size() - 1) if not is_duel() else 1.0


## 몹의 수에 곱하는 값. PARTY_STEADY를 넘으면 더 늘지 않는다.
func count_scale() -> float:
	return 1.0 + Balance.PARTY_MOB_COUNT * Party.now.extra() if not is_duel() else 1.0


## 몹의 체력에 곱하는 값. 수가 늘지 않는 만큼 더 커진다.
func mob_hp_scale() -> float:
	return 1.0 + Balance.PARTY_MOB_HP * Party.now.extra() + Balance.PARTY_LATE_MOB_HP * Party.now.late() if not is_duel() else 1.0


## 몹과 보스의 피해에 곱하는 값
func harm_scale(share: float) -> float:
	return 1.0 + share * Party.now.extra_harm() if not is_duel() else 1.0


## 아이템이 나올 확률에 곱하는 값. 몹의 수가 늘지 않아 한 사람이 잡는 몹이 줄어든 만큼이다.
func loot_scale() -> float:
	return maxf(float(Party.now.size()) / Balance.PARTY_STEADY, 1.0) if not is_duel() else 1.0


# --- 들어오고 나가기 ---

## 저장한 판을 잇는 중인지
func is_resuming() -> bool:
	return keeper != null and (Party.now.is_late or not Party.now.rules.resume.is_empty())


## 방장: 저장한 캐릭터를 나눠 준다. 다른 사람은 올 때까지 기다린다.
func resume() -> void:
	if is_host() and not keeper.deal(Party.now.resume_slot):
		Party.now._fail("저장한 판을 읽지 못했습니다")


## 방장: 웨이브가 끝나기를 기다리는 사람에게 알릴 판의 모습
func lobby_news() -> Dictionary:
	return {"wave": _game.wave, "mode": Trials.title(Trials.find(Waves.trial)) if not Trials.find(Waves.trial).is_empty() else Modes.NAMES.get(Waves.play, "일반전"),
			"names": Party.now.members.values().map(func(member): return member.name), "is_over": is_over, "is_dawn": Modes.is_dawn()}


## 방장: 누가 웨이브가 끝나기를 기다린다고 모두에게 알린다.
func hail(who: String) -> void:
	Party.now.tell("hail", [who])
	_game.notice("%s 님이 웨이브가 끝나면 합류합니다" % who)


## 방장: 웨이브를 마치고 모두의 캐릭터가 모였으면, 기다리던 사람들을 들인다. 들어온 사람이 준비할 때까지 다음 웨이브는 열리지 않는다.
func _let_in() -> void:
	if keeper == null or Party.now.queued().is_empty() or is_over:
		return
	Party.now.drop_ghosts()
	if is_over or is_opening or not keeper.is_gathered():
		return
	for id: int in Party.now.queued():
		Party.now.admit(id)
		var was := keeper.last_id(id)
		var at := _game.player.position
		Party.now.tell("joined", [id, was, at])
		_on_joined(id, was, at)
		if camp:
			camp.welcome(id, was)
		Party.now.tell("so_far", [results], id)
		keeper.deal_to(id)
		tossed.show_to(id)


## 하는 중에 한 사람이 들어왔다. was: 나갔다가 다시 온 사람이면 전의 번호, 아니면 0
func _on_joined(id: int, was: int, at: Vector2) -> void:
	results.erase(was)
	results[id] = {"name": Party.now.title(id), "color": Party.now.color(id), "dealt": 0.0, "healed": 0.0, "kills": 0, "is_gone": false}
	results_changed.emit()
	var other := RemotePlayer.new(id, self)
	other.stand(at)
	others[id] = other
	_game.add_actor(other)
	_game.add_flame(other)
	_game.notice("%s 님이 %s" % [Party.now.title(id), "다시 돌아왔습니다" if was != 0 else "합류했습니다"])
	# 바뀔 때만 알리던 것을 새로 온 사람에게 알려 준다.
	_send_gear()
	condition.forget_sheet()
	if _game.player.dead:
		Party.now.tell("lying", [], id)
	if is_waiting:
		Party.now.tell("waiting", [], id)
	if raise_pot:
		raise_pot.show_to(id)


## 저장한 판에서 쓰러져 있었다.
func lie_down() -> void:
	Party.now.tell("lying")


func arrive() -> void:
	_wait_for_others()
	_send_gear()
	Party.now.tell("arrived", [SaveData.yame_dice], 1)


func _on_arrived(from: int) -> void:
	_arrived[from] = true
	_check_arrived()


func _check_arrived() -> void:
	if not _arrived.is_empty() and Party.now.members.keys().all(func(id): return _arrived.has(id)):
		_arrived.clear()
		if duel:
			duel.prepare(_game.begin_party)
		elif camp:
			camp.prepare(_game.begin_party)
		else:
			_game.begin_party()


func on_left(id: int, who: String) -> void:
	_game.notice("%s 님이 나갔습니다" % who)
	if results.has(id):
		results[id].is_gone = true
		results_changed.emit()
	if not others.has(id):
		return
	var other: RemotePlayer = others[id]
	if _watch == id:
		_watch = 0
	ally_link.clear(other)
	look_link.clear(id)
	condition.forget(id)
	others.erase(id)
	_game.player.friends.erase(other)
	if link:
		link.forget(other)
	if duel:
		duel.leave(id)
	if camp:
		camp.leave(id)
	_game.watch(eye())
	for enemy: Enemy in _by_id.values():
		if is_instance_valid(enemy):
			enemy.grips.erase(id)
	other.queue_free()
	pot.forget(id)
	theme_pot.forget(id)
	if _game.ember_pot:
		_game.ember_pot.forget(id)
	if _game.crossroad:
		_game.crossroad.forget(id)
	_purses.erase(id)
	_lucks.erase(id)
	if raise_pot:
		raise_pot.forget(id)
	if is_host():
		_check_arrived()
		_check_ready()
		_check_over(true)


func on_broken(reason: String) -> void:
	if is_over or duel and not is_host() and duel.settle():
		return
	is_over = true
	_game.end_party(reason)


func on_look(id: int, look: Dictionary) -> void:
	if others.has(id):
		others[id].hero.set_look(look)


# --- 관전 ---

## 화면의 한가운데에 둘 사람
func eye() -> Player:
	if not _game.player.dead or not shares() or duel and duel.stays():
		return _game.player
	var alive := standing()
	if alive.is_empty():
		return _game.player
	if not others.has(_watch) or others[_watch].dead:
		_watch = alive[0].id
	return others[_watch]


## 다음이나 앞의 사람을 본다.
func turn(step: int) -> void:
	var ids := standing().map(func(other): return other.id)
	if ids.size() > 1:
		_watch = ids[posmod(ids.find(_watch) + step, ids.size())]
		_game.watch(eye())


func is_watching() -> bool:
	return eye() != _game.player


# --- 웨이브 ---

func call_wave(number: int, extra := {}) -> void:
	theme = extra.theme
	boss_kind = extra.boss_kind
	intruder = extra.intruder
	place = extra.place
	arena = extra.arena
	is_opening = false
	_stop_waiting()
	Party.now.tell("wave", [number, extra])


func finish_wave() -> void:
	Party.now.tell("finish")


## 카드를 다 골랐다. 모두 고르면 방장이 다음 웨이브를 연다.
func ready_next() -> void:
	_wait_for_others()
	Party.now.tell("ready", [SaveData.yame_dice, _game.player.drop_chance()], 1)


## 시련의 스킬까지 골랐다. 모두 고르면 방장이 첫 웨이브를 연다.
func arrive_with_gift() -> void:
	is_choosing_gift = false
	arrive()


func _wait_for_others() -> void:
	is_waiting = true
	_chosen[Party.now.me()] = true
	Party.now.tell("waiting") # 방장이 다음 웨이브를 열기 전에 모두에게 먼저 닿게 한다.


func _stop_waiting() -> void:
	is_waiting = false
	_chosen.clear()


## 아직 고르고 있는 사람들의 번호
func choosing() -> Array:
	return Party.now.members.keys().filter(func(id): return not _chosen.has(id))


func _check_ready() -> void:
	if not _ready_ones.is_empty() and Party.now.members.keys().all(func(id): return _ready_ones.has(id)):
		_ready_ones.clear()
		is_opening = true
		_game.open_next()


func waiting_text() -> String:
	if not is_waiting or is_over:
		return ""
	if choosing().is_empty():
		return "방장이 웨이브를 여는 중"
	if _game.wave == 0 and Waves.trial == "":
		return "다른 사람이 들어오는 중"
	if _game.wave == 0 and Rush.is_on() or Ember.has_no_cards(_game.wave):
		return "다른 사람이 준비하는 중"
	return "다른 사람이 %s 고르는 중" % ("들고 갈 스킬을" if _game.wave == 0 else "카드를")


func fell() -> void:
	Party.now.tell("fell")
	if duel:
		duel.fell()
	if is_host():
		_check_over()


## is_left: 누가 나가서 살피는 것이다. 연결이 끊겨 끝난 판은 저장한 것을 남긴다.
func _check_over(is_left := false) -> void:
	if duel:
		duel.check()
		return
	if camp and camp.judge():
		return
	if is_host() and not is_over and _game.player.dead and standing().is_empty():
		if not is_left:
			keeper.drop()
		Party.now.tell("over")
		_on_over()


func _on_over() -> void:
	if not is_over:
		is_over = true
		_game.end_party("")


## 시련을 깼다. 이 뒤로는 누가 나가거나 쓰러져도 결과가 바뀌지 않는다.
func finish_run() -> void:
	is_over = true


## 보스를 잡아 쓰러진 사람이 모두 일어난다.
func raise_all() -> void:
	if is_over: # 모두 쓰러진 뒤에 보스가 뒤늦게 쓰러져도 되살아나지 않는다.
		return
	Party.now.tell("rise")
	if keeper:
		keeper.raise_gone()
	_on_rise()


func _on_rise() -> void:
	for other: RemotePlayer in others.values():
		if other.dead and (duel == null or duel.may_rise(other.id)) and not (camp and camp.is_out(other.id)):
			other.rise()
	if _game.player.dead and (duel == null or duel.may_rise(Party.now.me())) and not (camp and camp.is_out(Party.now.me())):
		_game.revive()
		Party.now.tell("risen")


## 스스로 일어났다고 알려 왔다. 쓰러졌다는 소식이 늦게 와서 다시 눕혔을 수 있다.
func _on_risen(from: int) -> void:
	if others.has(from) and others[from].dead:
		others[from].rise()
		_game.watch(eye())


# --- 매 프레임 ---

## 방장: 몹이 움직인 뒤에 부른다. 받는 쪽: 몹을 움직이는 대신 부른다.
func step(delta: float) -> void:
	_game.player.is_mourning = others.values().any(func(other): return other.dead and not Party.now.are_foes(Party.now.me(), other.id))
	_game.player.friends.assign(standing().filter(func(other): return not Party.now.are_foes(Party.now.me(), other.id)))
	var skins := others.values().filter(func(other): return not Party.now.are_foes(Party.now.me(), other.id)).map(func(other): return other.hero.skin())
	_game.player.stats.crew = Crews.power(_game.player.hero.skin(), skins + [_game.player.hero.skin()])
	_tally_wait -= delta
	if _tally_wait <= 0.0:
		Feats.meet(_game.player.hero.skin(), skins)
		_tally_wait += TALLY_TICK
		tell_tally()
	_state_wait -= delta
	if _state_wait <= 0.0:
		_state_wait = maxf(_state_wait + interval(STATE_TICK), 0.0)
		if not _game.player.dead:
			Party.now.stream("state", [condition.mark_state(RemotePlayer.state_of(_game.player)), Time.get_ticks_msec()])
		if not _drawings.is_empty():
			Party.now.stream("draw", [_drawings])
			_drawings = []
	if duel:
		duel.step(delta)
	if camp:
		camp.step(delta)
	if not shares():
		return
	if keeper:
		keeper.step(delta)
	condition.step(delta)
	ally_link.step(delta)
	look_link.step(delta)
	news.step(delta)
	if is_host():
		_let_in()
		_list_enemies()
		_list_zones()
		if link:
			link.send(delta)
		_wait -= delta
		if _wait <= 0.0:
			_wait = maxf(_wait + interval(TICK), 0.0)
			_send_enemies()
	else:
		_step_puppets(delta)
		if link:
			link.step_puppets(delta)


## 소식을 보내는 간격(초)
func interval(tick: float) -> float:
	return tick / FAST if Party.now.is_few() else tick


func _send_gear() -> void:
	Party.now.tell("gear", [_game.player.inventory.equipment, _game.player.inventory.hidden])


## 다른 사람의 캐릭터가 받은 것을 그 사람에게 넘긴다.
func pass_to(other: RemotePlayer, method: String, args: Array, marks := {}) -> void:
	Party.now.tell("suffer", [method, args.map(func(arg): return {"enemy": arg.net_id} if arg is Enemy else arg), marks], other.id)


# --- 방장: 몹을 알린다 ---

func _list_enemies() -> void:
	var here := {}
	for enemy in _game.enemies:
		if enemy is Rival: # 저마다 제 화면에만 둔다.
			continue
		if enemy.net_id == 0:
			enemy.net_id = _new_id()
			_by_id[enemy.net_id] = enemy
			Party.now.tell("spawn", [enemy.net_id, _spec(enemy), enemy.position, enemy.hp, enemy.max_hp])
		here[enemy.net_id] = true
	for id: int in _by_id.keys():
		if not here.has(id) and id < BossLink.FIRST_ID:
			_by_id.erase(id)
			Party.now.tell("gone", [id])


## 오래 하면 번호가 보스의 번호에 닿으므로, 다 쓰면 처음부터 비어 있는 것을 다시 쓴다.
func _new_id() -> int:
	while _by_id.has(_next_id) or _next_id >= BossLink.FIRST_ID:
		_next_id = _next_id + 1 if _next_id < BossLink.FIRST_ID else 1
	_next_id += 1
	return _next_id - 1


## 받는 쪽에서 같은 몹을 만들 수 있게 적는다.
func _spec(enemy: Enemy) -> Array:
	if enemy is Remains:
		return ["remains", enemy.family]
	if enemy is WatcherEgg:
		return ["watcher_egg"]
	if enemy is Egg:
		return ["egg"]
	if enemy is TaleTv:
		return ["tv"]
	if enemy is CalStatue:
		return ["statue"]
	if enemy is EloiseDragonFoe:
		return ["dragon", enemy.kind]
	if enemy is RedLily:
		return ["lily"]
	if enemy is RinDouble:
		return ["double", enemy.master.net_id, enemy.lasts]
	if enemy is PilhyeonShade:
		return ["shade", enemy.master.net_id, enemy.is_stalking]
	return ["mob", enemy.kind_id]


func _send_enemies() -> void:
	var list := _game.enemies.filter(func(enemy): return not enemy is Boss and not enemy is Rival)
	var acks := _heard.duplicate()
	var start := 0
	while start < list.size() or start == 0:
		var data := PackedByteArray()
		var part: Array[Enemy] = list.slice(start, start + CHUNK)
		var middle := part[0].position.round() if not part.is_empty() else Vector2.ZERO
		data.resize(part.size() * CELL)
		for i in part.size():
			var enemy := part[i]
			var sprite := enemy.puppet_figure()
			var at := i * CELL
			var gap := (enemy.position - middle) * STEP
			data.encode_u16(at, enemy.net_id)
			data.encode_s16(at + 2, clampi(roundi(gap.x), -32768, 32767))
			data.encode_s16(at + 4, clampi(roundi(gap.y), -32768, 32767))
			data.encode_float(at + 6, enemy.hp)
			data.encode_u8(at + 10, clampi(sprite.frame, 0, 255))
			data.encode_u8(at + 11, int(sprite.flip_h) | int(sprite.visible) << 1 | int(enemy.visible) << 2 | int(enemy.is_changed()) << 3)
			data.encode_s8(at + 12, clampi(roundi(sprite.position.x), -127, 127))
			data.encode_s8(at + 13, clampi(roundi(sprite.position.y), -127, 127))
		Party.now.stream("mobs", [middle, data, _game.to_spawn.size(), acks, Time.get_ticks_msec()])
		start += CHUNK


func _list_zones() -> void:
	var here := {}
	for zone in _game.danger.zones:
		if zone.owner == null: # 바닥에 남는 자리는 각자 스스로 예고한다.
			continue
		if not zone.has("net"):
			zone.net = _next_zone
			_next_zone += 1
			_warned[zone.net] = zone
			var shape: Array = zone.shape.pack() if zone.shape else []
			var news := [zone.net, zone.owner.net_id, pack_cells(zone.cells), zone.center, zone.radius, shape, pack_cells(zone.safe), zone.left, zone.total, zone.get("faint", false), zone.get("blue", false), Time.get_ticks_msec()]
			Party.now.tell("warn", news)
			Party.now.stream("warn", news) # 앞의 소식을 잃어 다시 받는 동안에도 예고는 제때 보이게 한 번 더 보낸다. 먼저 온 것만 쓴다.
		here[zone.net] = true
	for id: int in _warned.keys():
		if not here.has(id):
			if _warned[id].left > 0.0: # 떨어지기 전에 거둬졌다.
				Party.now.tell("unwarn", [id])
			_warned.erase(id)
	_moving_wait -= get_process_delta_time()
	if _moving_wait <= 0.0 and (not _game.danger.moving.is_empty() or _had_moving):
		_moving_wait = maxf(_moving_wait + interval(STATE_TICK), 0.0)
		_had_moving = not _game.danger.moving.is_empty()
		Party.now.stream("moving", [_game.danger.moving.map(func(hand): return [hand.shape.pack() if hand.shape else [], hand.get("center", Vector2.ZERO), hand.get("radius", 0.0), hand.warned])])


var _had_moving := false
var _moving_wait := 0.0


## 받는 쪽이 준 피해를 셈한다.
func _on_blows(from: int, seq: int, blows: Array) -> void:
	_heard[from] = seq
	var bosses := link # 때리는 도중에 보스전이 끝날 수 있다.
	for blow: Array in blows:
		var enemy: Enemy = enemy_of(blow[0])
		if not is_instance_valid(enemy) or enemy not in _game.enemies:
			continue
		if bosses and (enemy is Boss or enemy.is_thing):
			bosses.as_from(person(from), _count_blow.bind(enemy, blow, from))
		else:
			_count_blow(enemy, blow, from)


func _count_blow(enemy: Enemy, blow: Array, from: int) -> void:
	if enemy.hit(blow[1], blow[2]) if blow[3] else enemy.lose(blow[1]):
		if enemy.is_boss:
			if is_duel():
				Party.now.tell("slain", [enemy.net_id, blow[4]], from)
			else:
				_game.on_slain(enemy, blow[4], from)
		_fall(enemy, from)


func _on_kill(from: int, id: int) -> void:
	var enemy: Enemy = enemy_of(id)
	if is_instance_valid(enemy) and enemy in _game.enemies:
		_fall(enemy, from)


func _fall(enemy: Enemy, from: int) -> void:
	if enemy.is_boss or enemy.is_thing:
		_game.defeat(enemy)
		return
	tell_fallen(enemy, from)
	_game.fall_quietly(enemy)


## 방장: 몹이 쓰러졌다. from은 쓰러뜨린 사람
func tell_fallen(enemy: Enemy, from := 1) -> void:
	_game.credit_knight(enemy)
	if camp:
		camp.on_fallen(enemy)
	if enemy.net_id == 0: # 알리기도 전에 쓰러졌다.
		return
	_by_id.erase(enemy.net_id)
	Party.now.tell("fallen", [enemy.net_id, from])


func _on_grip(from: int, id: int, pace: float, force: float, bits: int) -> void:
	var enemy: Enemy = enemy_of(id)
	if is_instance_valid(enemy):
		enemy.grips[from] = {"pace": pace, "force": force, "bits": bits}
		if bits & 1 and enemy.can_flee():
			_game.danger.clear(enemy)


# --- 받는 쪽: 몹을 따라 그린다 ---

func _on_spawn(id: int, spec: Array, at: Vector2, hp: float, max_hp: float) -> void:
	var enemy: Enemy
	match spec[0]:
		"remains": enemy = Remains.new(spec[1])
		"watcher_egg": enemy = WatcherEgg.new(null, _game.wave)
		"egg": enemy = Egg.new(_game.wave)
		"tv": enemy = TaleTv.new(_game.wave)
		"lily": enemy = RedLily.new()
		"statue": enemy = CalStatue.new()
		"dragon": enemy = EloiseDragonFoe.new(spec[1] if spec[1] in ["form", "rite", "drake"] else "form")
		"double", "shade":
			var master: Boss = link.boss_of(spec[1]) if link else null
			if master is BossRin:
				enemy = RinDouble.new(master, spec[2])
			elif master is BossPilhyeon:
				enemy = PilhyeonShade.new(master, spec[2])
			else:
				return
		_: enemy = _game.make_enemy(spec[1], at)
	enemy.net_id = id
	enemy.max_hp = max_hp
	enemy.hp = hp
	_by_id[id] = enemy
	_goals[id] = Glide.new(at)
	_set_at[id] = at
	_game.put_puppet(enemy, at)


func _on_mobs(middle: Vector2, data: PackedByteArray, count: int, acks: Dictionary, sent: int) -> void:
	left = count
	var late := Party.now.lateness(1, sent)
	if _game.to_spawn.size() != count:
		_game.to_spawn.resize(count)
	_hear(acks)
	var mine := _unheard_all()
	for i in data.size() / CELL:
		var at := i * CELL
		var id := data.decode_u16(at)
		var enemy: Enemy = enemy_of(id)
		if not is_instance_valid(enemy):
			continue
		_goals[id].hear(middle + Vector2(data.decode_s16(at + 2), data.decode_s16(at + 4)) / STEP, sent, late, JUMP)
		var hp := data.decode_float(at + 6)
		hp -= mine.get(id, 0.0)
		enemy.hp = hp if not enemy.is_boss else maxf(hp, 1.0)
		var sprite := enemy.puppet_figure()
		var flags := data.decode_u8(at + 11)
		sprite.frame = mini(data.decode_u8(at + 10), sprite.hframes * sprite.vframes - 1)
		sprite.flip_h = flags & 1 != 0
		sprite.visible = flags & 2 != 0
		enemy.visible = flags & 4 != 0
		enemy.change(flags & 8 != 0)
		sprite.position = Vector2(data.decode_s8(at + 12), data.decode_s8(at + 13))


## 방장이 어디까지 셈했는지 들었다.
func _hear(acks: Dictionary) -> void:
	var heard: int = acks.get(Party.now.me(), 0)
	_sent = _sent.filter(func(one): return one.seq > heard)


func _step_puppets(delta: float) -> void:
	var held: Array = []
	_grip_turn = (_grip_turn + 1) % GRIP_TURNS
	for id: int in _by_id.keys():
		var enemy: Variant = _by_id[id]
		if not is_instance_valid(enemy):
			_by_id.erase(id)
			continue
		if enemy is Boss: # 자리는 BossLink가 옮긴다.
			_set_at[id] = enemy.position
		# 내 스킬이 끌어당기거나 밀어낸 것을 방장에게 알린다.
		var shift: Vector2 = enemy.position - _set_at[id]
		if shift.length() > 1.0:
			held.append(["shift", id, shift])
			if _goals.has(id):
				_goals[id].goal += shift
		if enemy.knockback != Vector2.ZERO:
			held.append(["push", id, enemy.knockback])
			enemy.knockback = Vector2.ZERO
		if enemy.stun_left() > _stuns.get(id, 0.0) + 0.02:
			held.append(["stun", id, enemy.stun_left()])
		enemy.tick_puppet(delta)
		_stuns[id] = enemy.stun_left()
		if id % GRIP_TURNS == _grip_turn or enemy.is_boss: # 몹이 많으므로 나눠서 살핀다.
			_mark_grip(id, enemy, held)
		if enemy is Boss:
			_set_at[id] = enemy.position
			continue
		var goal: Vector2 = _goals[id].ahead(FOLLOW)
		enemy.position = goal if enemy.position.distance_to(goal) > JUMP else _game.trail(enemy, enemy.position.lerp(goal, 1.0 - exp(-delta * FOLLOW)), goal)
		_set_at[id] = enemy.position
	if not _blows.is_empty():
		_flush()
	if not held.is_empty():
		Party.now.tell("held", held, 1)


## 내가 그 몹에게 건 것이 바뀌었으면 held에 적는다.
func _mark_grip(id: int, enemy: Enemy, held: Array) -> void:
	var pace: float = snappedf(enemy.pace(), 0.05)
	var force: float = snappedf(enemy.own_force(), 0.05)
	var bits := 0
	for i in GRIPS.size():
		if enemy.ills.get(GRIPS[i]) > 0.0:
			bits |= 1 << i
	var now := [pace, force, bits]
	if now != _held.get(id, [1.0, 1.0, 0]):
		_held[id] = now
		held.append(["grip", id, pace, force, bits])


func _on_held(from: int, held: Array) -> void:
	for one: Array in held:
		var enemy: Enemy = enemy_of(one[1])
		if not is_instance_valid(enemy) or enemy not in _game.enemies:
			continue
		match one[0]:
			"shift":
				if not enemy.on_board:
					enemy.position += one[2]
			"push": enemy.knockback = one[2]
			"stun": enemy.stun(one[2])
			"grip": _on_grip(from, one[1], one[2], one[3], one[4])


## 내가 준 피해. 방장은 바로 셈하고, 받는 쪽은 모아 둔다. 이쪽에서 보기에 쓰러졌으면 true.
func strike(enemy: Enemy, amount: float, push: Vector2, is_hit: bool) -> bool:
	if enemy is Rival: # 방장이 아니라 그 사람에게 바로 알린다.
		return enemy.hit(amount, push) if is_hit else enemy.lose(amount)
	if is_host():
		return Condition.strike_as(enemy, _game.player, amount, push, is_hit)
	_blows.append([enemy.net_id, amount, push, is_hit, _game.last_skill()])
	if is_hit:
		enemy.flash()
	if enemy.is_thing:
		return false
	enemy.hp -= amount
	if enemy.is_boss:
		enemy.hp = maxf(enemy.hp, 1.0)
		return false
	return enemy.hp <= 0.0


func _flush() -> void:
	_seq += 1
	var sums := {}
	for blow: Array in _blows:
		sums[blow[0]] = sums.get(blow[0], 0.0) + blow[1]
	_sent.append({"seq": _seq, "sums": sums})
	Party.now.tell("blows", [_seq, _blows], 1)
	_blows = []


## 받는 쪽: 내가 쓰러뜨렸다.
func tell_kill(enemy: Enemy) -> void:
	if not _blows.is_empty():
		_flush()
	_forget(enemy.net_id)
	Party.now.tell("kill", [enemy.net_id], 1)


func _forget(id: int) -> void:
	for list: Dictionary in [_by_id, _goals, _set_at, _held, _stuns]:
		list.erase(id)


func _on_fallen(id: int, from: int) -> void:
	var enemy: Enemy = enemy_of(id)
	if not is_instance_valid(enemy):
		return
	_forget(id)
	if from == Party.now.me():
		_game.defeat(enemy, true)
	else:
		_game.fall_quietly(enemy)


func _on_gone(id: int) -> void:
	var enemy: Enemy = enemy_of(id)
	_forget(id)
	if is_instance_valid(enemy):
		_game.enemies.erase(enemy)
		enemy.queue_free()


# --- 받는 쪽: 공격 예고 ---

func _on_warn(id: int, owner_id: int, cells: PackedByteArray, center: Vector2, radius: float, shape: Array, safe: PackedByteArray, zone_left: float, total: float, faint: bool, blue: bool, sent: int) -> void:
	if _known_zones.has(id):
		return
	_known_zones[id] = true
	# 방장이 보는 내 자리는 조금 늦으므로, 그만큼 먼저 떨어지게 해서 피한 것이 피한 것으로 남게 한다.
	var late := minf(Party.now.travel(1, sent) + Party.now.ping(1) / 2.0, WARN_LATE)
	_game.danger.zones.append({"net": id, "faint": faint, "blue": blue, "owner": enemy_of(owner_id), "cells": unpack_cells(cells), "center": center, "radius": radius, "shape": DangerShape.unpack(shape) if shape else null, "safe": unpack_cells(safe),
			"left": maxf(zone_left - late, 0.05), "total": total, "land": func(_hit): pass, "touched": false})


## 칸들을 칸마다 4바이트로 줄인다. 예고는 자주, 사람마다 가므로 크기가 크게 든다.
static func pack_cells(cells: Array[Vector2i]) -> PackedByteArray:
	var data := PackedByteArray()
	data.resize(cells.size() * 4)
	for i in cells.size():
		data.encode_s16(i * 4, cells[i].x)
		data.encode_s16(i * 4 + 2, cells[i].y)
	return data


static func unpack_cells(data: PackedByteArray) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for i in data.size() / 4:
		cells.append(Vector2i(data.decode_s16(i * 4), data.decode_s16(i * 4 + 2)))
	return cells


func _on_unwarn(id: int) -> void:
	_known_zones[id] = true
	_game.danger.zones = _game.danger.zones.filter(func(zone): return zone.get("net", 0) != id)


func _on_moving(hands: Array) -> void:
	_game.danger.moving.assign(hands.map(func(hand): return {"shape": DangerShape.unpack(hand[0]) if hand[0] else null, "center": hand[1], "radius": hand[2], "warned": hand[3]}))


# --- 결과표 ---

## 지금까지의 피해, 회복, 처치를 모두에게 알린다.
func tell_tally() -> void:
	var mine := [_game.tally.total(), _game.player.healed, _game.kills]
	_on_tally(Party.now.me(), mine)
	if Party.is_on():
		Party.now.tell("tally", mine)


func credit_heal(amount: float) -> void:
	_game.player.healed += amount


func _on_tally(from: int, args: Array) -> void:
	if not results.has(from) or args.size() != 3 or not args.all(func(value): return (value is float or value is int) and is_finite(value) and value >= 0.0):
		return
	results[from].merge({"dealt": float(args[0]), "healed": float(args[1]), "kills": int(args[2])}, true)
	results_changed.emit()


# --- 받기 ---

func take(from: int, kind: String, args: Array) -> void:
	if kind == "tally": # 판이 끝난 뒤의 마지막 소식도 받는다.
		_on_tally(from, args)
		return
	if is_over:
		return
	if _desks.has(kind):
		_desks[kind].call(from, args)
		return
	var other: RemotePlayer = others.get(from)
	match kind:
		"state":
			if other and not other.dead:
				other.take_state(args[0], args[1], Party.now.lateness(from, args[1]))
		"pose":
			if other and not other.dead:
				_pose(other.hero, args[0])
		"gear":
			if other:
				other.gear = args
				other.hero.set_equipment(args[0], args[1])
				other.mat_gear.take_gear(args[0])
		"draw":
			if shares():
				_draw_others(args[0])
		"suffer": # 방장이 몹을 계산하므로 방장에게서만 온다. 회복은 같은 팀이면 누구에게서나 온다.
			if (from == 1 and args[0] in PASSED or _is_kindness(from, args)) and not _game.player.dead:
				condition.suffer(args[0], args[1].map(func(arg): return enemy_of(arg.enemy) if arg is Dictionary and arg.has("enemy") else arg), args[2])
		"xp":
			if duel:
				_game.orbs.vanish(args[0])
			else:
				_game.orbs.take_from_other(args[0])
		"fell":
			if other:
				other.fall()
				if not Party.now.are_foes(Party.now.me(), from):
					_game.mark_loss()
					if not RolePlay.is_on():
						Feats.lose_mate(_game.player.hero.skin(), other.hero.skin())
				_game.notice("%s 님이 쓰러졌습니다" % Party.now.title(from))
				_game.watch(eye())
				_check_over()
		"lying":
			if other:
				other.fall()
				_game.watch(eye())
		"waiting": _chosen[from] = true
		"arrived" when is_host():
			_purses[from] = args[0]
			_on_arrived(from)
		"ready" when is_host():
			_purses[from] = args[0]
			_lucks[from] = float(args[1])
			_ready_ones[from] = true
			_check_ready()
		"blows" when is_host(): _on_blows(from, args[0], args[1])
		"kill" when is_host(): _on_kill(from, args[0])
		"held" when is_host(): _on_held(from, args)
	if from != 1 or is_host():
		return
	match kind:
		"wave":
			theme = args[1].theme
			boss_kind = args[1].boss_kind
			intruder = args[1].intruder
			place = args[1].place
			arena = args[1].arena
			_game.rush_order.resize(args[1].bosses)
			_game.vigil_lot = args[1].lot
			_game.take_mode(args[1].mode)
			_stop_waiting()
			_game.follow_wave(args[0])
		"intrude":
			arena = args[1]
			_game.start_intrusion(args[0])
		"finish": _game.follow_finish()
		"over": _on_over()
		"rise": _on_rise()
		"spawn": _on_spawn(args[0], args[1], args[2], args[3], args[4])
		"mobs": _on_mobs(args[0], args[1], args[2], args[3], args[4])
		"fallen": _on_fallen(args[0], args[1])
		"gone": _on_gone(args[0])
		"warn": _on_warn.callv(args)
		"unwarn": _on_unwarn(args[0])
		"moving": _on_moving(args[0])
		"spill": _game.spill(args[0], args[1])


## 같은 팀이 준 회복이나 보호막인지
func _is_kindness(from: int, args: Array) -> bool:
	if args[0] == "bond_command": # 자공의 지휘는 묶음 하나로 오고, 값은 받는 쪽이 걸러 읽는다.
		return others.has(from) and not Party.now.are_foes(from, Party.now.me()) and args[1].size() == 1 and args[1][0] is Dictionary
	return args[0] in KIND and others.has(from) and not Party.now.are_foes(from, Party.now.me()) \
			and args[1].all(func(value): return value is float and is_finite(value) and value >= 0.0)


func _pose(hero: HeroSprite, skill: String) -> void:
	match skill:
		"": hero.strike()
		"-": hero.stop_motion()
		_ when skill.begins_with(HeroSprite.BOAST): hero.boast(skill.trim_prefix(HeroSprite.BOAST))
		_: hero.act(skill)


## 연출이 나오는 자리. 적혀 있지 않으면 늘 그리도록 화면의 가운데
func _place_of(args: Array) -> Vector2:
	for value: Variant in args:
		if value is Vector2:
			return value
	return _game.screen_center()


func _draw_others(drawings: Array) -> void:
	_game.effects.is_echo = true
	var center := _game.screen_center()
	var most := _game._view_radius() + DRAW_MARGIN
	for one: Array in drawings:
		if one[0] in DRAWN and _place_of(one[1]).distance_to(center) <= most:
			if one[0] == "launch":
				_flights.take(one[1][0], one[1][1], Parcel.unpack(one[1][2], self))
				continue
			_game.effects.callv(one[0], Parcel.unpack(one[1], self) if one[0] == "echo" else one[1])
	_game.effects.is_echo = false
