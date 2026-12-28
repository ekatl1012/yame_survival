class_name RolePlay
extends RefCounted
## 경쟁전의 RP 모드. 고른 인물의 테크를 모두 열고 그 스킨을 입힌다. 운명점은 그 판에서 더 받지 않는다.

const KEY := "rp" ## 다른 사람에게 알리는 모습(look)에 고른 인물을 함께 적는 이름
const STAND_WIDTH := 78 ## 서 있는 그림에서 보여줄 폭(도트)

static var _stands := {}


static func is_on() -> bool:
	return Party.is_on() and Party.now.rules.kind == "duel" and Party.now.rules.mode == "rp" and Party.now.rules.play != "tag"


## 그 테크에서 고를 수 있는 인물(스킨의 id)
static func people_of(tech: Dictionary) -> Array[String]:
	var list: Array[String] = []
	for id: String in Skins.earned():
		if tech.stars.any(func(star): return star.id == _root(id)):
			list.append(id)
	return list


static func _root(id: String) -> String:
	return Skins.LIST[id].get("star", id)


## 그 인물로 열리는 별들. 인물까지 이어지는 별을 먼저, 그다음에 인물의 별을 여는 순서대로 적는다.
static func stars_of(id: String) -> Array[Dictionary]:
	var stars := {}
	for tech in Techs.LIST:
		for star: Dictionary in tech.stars:
			stars[star.id] = star
	var list: Array[Dictionary] = []
	_add_road(_root(id), stars, list)
	for next in Skins.branch_of(_root(id)).slice(1):
		list.append(stars[next])
	list.append_array(stars.values().filter(func(star): return star.has("extra") and star.needs.all(func(need): return stars[need] in list)))
	return list


static func _add_road(id: String, stars: Dictionary, list: Array[Dictionary]) -> void:
	for before: String in stars[id].needs:
		_add_road(before, stars, list)
	if stars[id] not in list:
		list.append(stars[id])


## TABLE에 보여줄 별들. RP 모드에서는 어느 인물로도 열 수 없는 별을 뺀다.
static func shown_stars(tech: Dictionary) -> Array:
	if not is_on():
		return tech.stars
	var owned := {}
	for id in people_of(tech):
		for star in stars_of(id):
			owned[star.id] = true
	return tech.stars.filter(func(star): return owned.has(star.id))


## 그 인물이 쓰는 공격과 스킬의 별. 저절로 바뀌어 나가는 것은 뺀다.
static func skills_of(id: String) -> Array[Dictionary]:
	return stars_of(id).filter(func(star): return (star.has("space") or star.has("key")) and not star.has("follows"))


## 그 인물이 된다. 새로 고를 축복이 있으면 그 사람들을 돌려준다.
static func become(player: Player, id: String) -> Array[String]:
	for star in stars_of(id):
		player.gain_tech(star)
	player.wear(id)
	player.hp = player.stats.max_hp()
	player.mp = player.stats.max_mp()
	Party.now.set_look(player.look.merged({KEY: id}, true))
	return player.favor.finish(stars_of(id)[-1], player.techs)


## 그 사람이 고른 인물. 아직 고르지 않았으면 빈 문자열
static func pick_of(member: int) -> String:
	var id: Variant = Party.now.members[member].look.get(KEY, "")
	return id if id is String and Skins.LIST.has(id) else ""


## 서 있는 그림
static func stand(id: String) -> Texture2D:
	if not _stands.has(id):
		var sheet: Texture2D = Skins.LIST[id].sheet
		var wide: int = sheet.get_width() / Skins.LIST[id].frames
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2(maxi((wide - STAND_WIDTH) / 2, 0), 0, mini(wide, STAND_WIDTH), sheet.get_height())
		_stands[id] = atlas
	return _stands[id]


static func color(id: String) -> Color:
	return SkillCard.COLORS[Techs.skill_info(skills_of(id)[0]).picture]
