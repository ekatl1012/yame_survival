class_name Baekcheong
extends RefCounted
## 이진영 - [ 백청문주 ]: 무엇으로 공격하든 백청색 검기가 더해진다. 겉모습만 바뀌고 피해와 맞는 범위는 그대로이다.

const ID := "jinyeong_baekcheong"
const CHEST := Vector2(0, -12)


## 이진영의 공격은 연출이 통째로 바뀌므로 빼고, 때리지 않는 스킬에도 더하지 않는다.
static func has_slash(costume: String, skill: String) -> bool:
	return costume == ID and skill != "-" and not skill.begins_with(HeroSprite.BOAST) and not SkinMoves.LIST[Skins.base(ID)].has(skill) and skill not in Matthias.HARMLESS


static func adorn(game: Game) -> void:
	var way := game.player.facing
	game.effects.adorn("baek_slash", game.player.position + CHEST, way.angle(), way.x < 0.0)
