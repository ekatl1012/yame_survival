class_name Vigil
extends RefCounted
## 조감 - [ 백야상주 ]: 입은 사람의 팀원과 소환수가 저마다 사도 넷 가운데 하나의 모습이 되고, 무엇을 하든 날개의 연출이 더해진다.
## 겉모습만 바뀌고 능력치와 맞는 범위는 그대로이다.

const ID := "jogam_vigil"
const WINGS := {"wing": "vigil_wing", "wing2": "vigil_wing2", "staff": "vigil_staff"} ## 동작 -> 덧그릴 연출
const BAR := -68.0 ## 사도가 된 소환물의 머리 위 막대의 높이
const CHEST := Vector2(0, -12)


## 판에 있는 모두의 모습을 맞춘다. 사람이 들어오거나 나가고 소환수가 나올 때를 따로 챙기지 않도록 매 프레임 본다.
static func step(game: Game) -> void:
	var people := {0: game.player}
	if game.coop:
		people = game.coop.others.duplicate()
		people[Party.now.me()] = game.player
	var led := people.keys().filter(func(id): return people[id].hero.skin() == ID)
	for id: int in people:
		var is_led: bool = led.any(func(other): return other == id or not Party.now.are_foes(other, id))
		people[id].hero.follow(_kind(game.vigil_lot, id) if is_led and id not in led else "")
		for ally: Summon in people[id].allies:
			ally.follow(_kind(game.vigil_lot, id, ally.kind) if is_led else "")
		var is_mine: bool = people[id] == game.player
		for look: Array in game.eloise_skills.looks(id, is_mine) + game.callisto_skills.looks(id, is_mine):
			look[1].follow(_kind(game.vigil_lot, id, look[0]) if is_led else "")
		var partner := game.sienaid_skills.partner() if people[id] == game.player else null
		if partner:
			partner.hero.follow(_kind(game.vigil_lot, id, DoAlly.ID) if is_led else "")


## 사람의 도트가 아닌 소환물(용, 인형)은 사도가 된 동안 본래 그림을 감추고 사도를 그린다. 다른 사람의 것을 그릴 때도 쓴다.
static func dress(sado: HeroSprite, drawn: Sprite2D, apart: Vector2, is_moving: bool, delta: float) -> void:
	sado.visible = not sado.lent().is_empty()
	sado.z_index = -1 if sado.visible else 0 # 몸집이 커서 주인을 가리지 않게 뒤에 그린다.
	sado.position = apart
	drawn.self_modulate.a = 0.0 if sado.visible else 1.0
	if sado.visible:
		sado.animate(Vector2.LEFT if drawn.flip_h else Vector2.RIGHT, is_moving, delta)


## 사도 넷 가운데 누구인지. 한 판 동안 그대로이고, 다인전에서는 모두에게 같게 보인다.
static func _kind(lot: int, id: int, ally := "") -> String:
	return Skins.LENT.keys()[rand_from_seed(("%d %d %s" % [lot, id, ally]).hash())[0] % Skins.LENT.size()]


## 내 공격마다 날개, 발차기, 지팡이의 연출을 그 동작에 맞춰 덧그린다. 조감의 스킬은 연출이 통째로 바뀌므로 뺀다.
static func adorn(game: Game) -> void:
	var way := game.player.facing
	game.effects.adorn(WINGS[game.player.hero.last_move()], game.player.position + CHEST, way.angle(), way.x < 0.0)


static func has_wings(costume: String, skill: String) -> bool:
	return costume == ID and skill != "-" and not SkinMoves.LIST[Skins.base(ID)].has(skill)
