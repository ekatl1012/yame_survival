class_name HonorView
extends Node2D
## 머리 위에 칭호처럼 띄우는 업적명. 업적 탭에서 고르고, 다인전에서는 서로의 것이 이름 위에 보인다. 어둠 위에 그린다.

const WIDTH := 330.0 ## 이보다 긴 이름은 줄을 바꾼다.
const LINE := 11.0
const GAP := 13.0 ## 다인전의 이름 위로 띄우는 높이

var _game: Game
var _kept := {} ## 업적명 -> 나눈 줄들


func _init(game: Game) -> void:
	_game = game



func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var coop := _game.coop
	if coop == null:
		if SaveData.honor and not _game.player.dead:
			_write(_head(_game.player), Feats.honor(SaveData.honor, SaveData.nickname))
		return
	var area := get_viewport_rect().size / 2.0 / Balance.BASE_ZOOM
	for id: int in Party.now.members:
		var who: Player = _game.player if id == Party.now.me() and not coop.is_watching() else coop.others.get(id)
		if who == null or not who.visible or who is RemotePlayer and _is_out(who.position + Vector2(0, -12) - _game.screen_center(), area):
			continue
		_write(_head(who) + Vector2(0, -GAP - (5.0 if who is RemotePlayer else 0.0)), Party.now.members[id].get("honor", ""))


func _head(who: Player) -> Vector2:
	return who.position + Vector2(0, -8.0 - who.hero.height())


## 화면 밖에 있어 이름이 화살표 곁으로 옮겨 간 사람. 그때는 칭호를 쓰지 않는다.
static func _is_out(gap: Vector2, area: Vector2) -> bool:
	return absf(gap.x) > area.x - FriendsView.EDGE + 12.0 or absf(gap.y) > area.y - FriendsView.EDGE + 12.0


## 업적명이 차지하는 높이(게임 화면의 단위)
func height_of(id: int) -> float:
	var text: String = Party.now.members[id].get("honor", "") if Party.is_on() and Party.now.members.has(id) else Feats.honor(SaveData.honor, SaveData.nickname) if not Party.is_on() else ""
	return _lines(text).size() * LINE if text else 0.0


func _lines(text: String) -> PackedStringArray:
	if not _kept.has(text):
		_kept[text] = UiKit.wrap(text, WIDTH).split("\n")
	return _kept[text]


## foot은 마지막 줄의 자리
func _write(foot: Vector2, text: String) -> void:
	if text == "":
		return
	var lines := _lines(text)
	for i in lines.size():
		var wide := UiKit.REGULAR.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		draw_set_transform((foot - Vector2(0, (lines.size() - 1 - i) * LINE)).round(), 0.0, Vector2.ONE / Balance.BASE_ZOOM)
		var from := Vector2(roundf(-wide / 2.0), 0)
		draw_string_outline(UiKit.REGULAR, from, lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 8, UiKit.NIGHT)
		draw_string(UiKit.REGULAR, from, lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, UiKit.GOLD)
	draw_set_transform(Vector2.ZERO)
