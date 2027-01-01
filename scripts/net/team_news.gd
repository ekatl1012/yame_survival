class_name TeamNews
extends RefCounted
## 다인전에서 맞은 사람이 같은 팀에게 알리는 전갈. 가족을 위한 앙갚음과 피로 물들은 마검, “용사”의 검이 듣는다. 맞힌 적을 알리는 것은 원호 사격술이 듣는다.
## 그 별을 연 사람에게만, 모아 두었다가 TEAM_NEWS_TICK마다 한 번 보낸다.

var _coop: Coop
var _game: Game
var _wait := 0.0
var _is_hurt := false ## 아직 알리지 않은, 체력을 잃은 일이 있는지
var _foe: Enemy ## 아직 알리지 않은, 나를 때린 적
var _rests := {} ## 번호 -> 그 사람 몫의 앙갚음이 다시 쌓일 때까지(초)


func _init(coop: Coop, game: Game) -> void:
	_coop = coop
	_game = game
	game.player.touched.connect(func(attacker: Enemy): _foe = attacker)
	game.player.wounded.connect(func(): _is_hurt = true)
	coop.listen("struck", _on_struck)
	coop.listen("mate_hit", _on_mate_hit)


func step(delta: float) -> void:
	for id: int in _rests:
		_rests[id] = maxf(_rests[id] - delta, 0.0)
	_wait = maxf(_wait - delta, 0.0)
	if _wait > 0.0 or not _is_hurt and _foe == null:
		return
	_wait = Balance.TEAM_NEWS_TICK
	var foe := _name_of(_foe)
	for friend: RemotePlayer in _game.player.friends:
		var is_hurt := _is_hurt and friend.techs.passive("revenge") > 0.0
		var is_foe := not foe.is_empty() and (friend.techs.passive("counter") > 0.0 or friend.has_hero_sword)
		if is_hurt or is_foe:
			Party.now.tell("struck", [is_hurt, foe if is_foe else []], friend.id)
	_is_hurt = false
	_foe = null


## 때린 적을 다른 사람도 알아볼 수 있게 적는다. [경쟁전의 상대인지, 번호]
func _name_of(foe: Variant) -> Array:
	if not is_instance_valid(foe):
		return []
	if foe is Rival:
		return [true, foe.remote.id] if foe.remote is RemotePlayer else []
	return [false, foe.net_id] if foe.net_id != 0 else []


func _foe_of(name: Array) -> Enemy:
	if name.size() < 2:
		return null
	if name[0]:
		return _coop.duel.rival_of(name[1]) if _coop.duel else null
	return _coop.enemy_of(name[1])


## 같은 팀 사람이 맞았다.
func _on_struck(from: int, args: Array) -> void:
	var player := _game.player
	if player.dead or not _coop.others.has(from) or Party.now.are_foes(from, Party.now.me()):
		return
	if args[0] and _rests.get(from, 0.0) <= 0.0:
		_rests[from] = Balance.TEAM_REVENGE_WAIT
		player.office.add_team_revenge()
	var foe := _foe_of(args[1])
	if foe and foe in _game.enemies:
		player.terra.on_friend_attacked(foe)
		player.anastasia.on_ally_struck(foe)


## 내가 때린 적을, 원호 사격술이나 준비는 됐나.를 연 같은 팀에게 알린다.
func tell_hit(enemy: Enemy) -> void:
	var name := _name_of(enemy)
	if name.is_empty():
		return
	for friend: RemotePlayer in _game.player.friends:
		if friend.techs.passive("ana_cover") > 0.0 or friend.techs.passive("jr_ready") > 0.0 and Crews.person(_game.player.hero.skin()) in Jaro.MATES:
			Party.now.tell("mate_hit", [name], friend.id)


func _on_mate_hit(from: int, args: Array) -> void:
	if _game.player.dead or not _coop.others.has(from) or Party.now.are_foes(from, Party.now.me()):
		return
	var foe := _foe_of(args[0])
	if foe and foe in _game.enemies:
		_game.player.anastasia.on_ally_hit(foe)
	if foe and foe in _game.enemies:
		_game.jaro_skills.on_mate_hit(foe, _coop.others[from].hero.skin())
