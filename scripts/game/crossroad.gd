class_name Crossroad
extends Node
## 갈림길: 10웨이브마다 테마, 위험, 보상이 다른 길 세 개 가운데 하나를 고른다.
## 다인전에서는 모두가 가고 싶은 길을 고르고, 확정은 방장이 한다. 보상은 저마다 받는다.

signal changed

const RISKS := {
	"many": "몹이 %d%% 더 많음",
	"tough": "적의 체력 +%d%%",
	"fierce": "적의 공격력 +%d%%",
	"swift": "몹의 이동속도 +%d%%",
	"dark": "내 시야 -%d%%",
}
const GIFTS := {
	"fate": "지금 운명점 +%d",
	"cards": "지금 카드 %d장 고르기",
	"stats": "지금 스탯 포인트 +%d",
	"item": "지금 고급 이상\n아이템 %d개",
	"xp": "이 길에서\n경험치 +%d%%",
	"luck": "이 길에서\n아이템 드랍율 %d배",
}

var path := {} ## 지금 걷는 길 {theme, risk, gift}. 아직 고르지 않았으면 비어 있다.
var paths := [] ## 고르고 있는 길들. 저장한 판을 이어도 다시 굴리지 않는다.
var wishes := {} ## 번호 -> 가고 싶은 길의 순서

var _game: Game
var _number := 0
var _screen: Control


func _init(game: Game) -> void:
	_game = game


func join(coop: Coop) -> void:
	coop.listen("fork_open", _on_open)
	coop.listen("fork_wish", _on_wish)
	coop.listen("fork_close", _on_close)


## 이 웨이브 앞에서 길을 고르는지
func asks(number: int) -> bool:
	return Waves.starts_block(number) and number <= Balance.FORK_LAST


static func risk_text(risk: String) -> String:
	return RISKS[risk] % roundi(Balance.FORK_RISKS[risk] * 100.0)


static func gift_text(gift: String) -> String:
	var value: float = Balance.FORK_GIFTS[gift]
	return GIFTS[gift] % roundi(value * 100.0 if gift == "xp" else value)


## 지금 길의 위험이 주는 값. 다른 위험이면 0
func risk(id: String) -> float:
	return Balance.FORK_RISKS[id] if path.get("risk", "") == id else 0.0


func gift(id: String) -> float:
	return Balance.FORK_GIFTS[id] if path.get("gift", "") == id else 0.0


## 다인전에서는 방장만 부른다.
func open(number: int) -> void:
	if paths.is_empty():
		paths = _draw()
		_game.keep_roads()
	if _game.coop:
		Party.now.tell("fork_open", [number, paths])
	_on_open(1, [number, paths])


## 서로 겹치지 않는 길 세 개. 방금 지나온 테마는 빼고 뽑는다.
func _draw() -> Array:
	var themes := Waves.THEMES.keys().filter(func(theme): return theme != path.get("theme", "") and not Waves.THEMES[theme].bosses.is_empty())
	var risks := RISKS.keys()
	var gifts := GIFTS.keys()
	for list: Array in [themes, risks, gifts]:
		list.shuffle()
	return range(Balance.FORK_PATHS).map(func(i): return {"theme": themes[i], "risk": risks[i], "gift": gifts[i]})


func wish(index: int) -> void:
	if _game.coop:
		Party.now.tell("fork_wish", [index])
		_on_wish(Party.now.me(), [index])


## 이 길로 정한다.
func settle(index: int) -> void:
	if not is_instance_valid(_screen) or index < 0 or index >= paths.size() or _game.coop and (not _game.coop.is_host() or _game.coop.is_over):
		return
	if _game.coop:
		Party.now.tell("fork_close", [index])
	_on_close(1, [index])
	_game.open_block(_number, path.theme)


func forget(id: int) -> void:
	wishes.erase(id)
	changed.emit()


func _on_open(from: int, args: Array) -> void:
	if from != 1:
		return
	_number = args[0]
	paths = args[1]
	wishes.clear()
	if _game.coop:
		_game.coop.is_waiting = false
	_screen = RoadPicker.new(self, _number)
	_game.open_screen(_screen)


func _on_wish(from: int, args: Array) -> void:
	if is_instance_valid(_screen) and Party.now.members.has(from) and args[0] is int and args[0] >= 0 and args[0] < paths.size():
		wishes[from] = args[0]
		changed.emit()


func _on_close(from: int, args: Array) -> void:
	if from != 1 or not is_instance_valid(_screen):
		return
	path = paths[args[0]]
	paths = []
	# 이 화면을 먼저 치워야 다음 화면의 일시정지가 유지된다.
	_screen.get_parent().remove_child(_screen)
	_screen.queue_free()
	_screen = null
	settle_sight()
	_give()


## 시야를 줄이는 길인지를 캐릭터에 옮긴다. 이어 한 판에서도 부른다.
func settle_sight() -> void:
	_game.player.road_sight = 1.0 - risk("dark")


## 들어설 때 바로 주는 보상
func _give() -> void:
	var player := _game.player
	player.inventory.fate_points += int(gift("fate"))
	player.stats.points += int(gift("stats"))
	_game.card_debt += int(gift("cards"))
	for i in int(gift("item")):
		_game.drops.drop(player.position, Items.roll_fine(path.theme), true)


## 이 길의 위험만큼 몹이나 보스를 강하게 한다.
func temper(enemy: Enemy) -> void:
	enemy.max_hp *= 1.0 + risk("tough")
	enemy.hp *= 1.0 + risk("tough")
	enemy.damage *= 1.0 + risk("fierce")
	if not enemy.is_boss:
		enemy.speed *= 1.0 + risk("swift")
