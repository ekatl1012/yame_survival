class_name SixthSense
extends Node2D
## 용인::조감의 육감과 갈릴레오 갈릴레이의 망원경: 시야 밖의 적이 있는 쪽을 화면 가장자리에 표시한다. 같은 쪽의 적은 가장 가까운 하나로 묶는다.

const SECTORS := 16
const EDGE := 16.0 ## 화면 끝에서 떨어진 거리

var _game: Game
var _drawn := false


func _init(game: Game) -> void:
	_game = game


func _process(_delta: float) -> void:
	var is_on := (_game.player.passive("yj_sense") > 0.0 or _game.player.inventory.effect("sw_scope") > 0.0) and not _game.player.dead
	if is_on or _drawn:
		queue_redraw()
	_drawn = is_on


func _draw() -> void:
	if not _drawn:
		return
	var player := _game.player
	var sight := player.sight()
	var nearest := {}
	for enemy in _game.enemies:
		var gap := enemy.position - player.position
		var away := gap.length()
		if enemy.is_thing or away <= sight:
			continue
		var side := posmod(roundi(gap.angle() / TAU * SECTORS), SECTORS)
		if not nearest.has(side) or away < nearest[side].length():
			nearest[side] = gap
	var half := get_viewport_rect().size / Balance.BASE_ZOOM / 2.0 - Vector2.ONE * EDGE
	for gap: Vector2 in nearest.values():
		var spot := _game.screen_center() + FriendsView._to_edge(gap, half)
		if gap.length() < (spot - player.position).length(): # 화면 안이면 그 자리 바로 앞에
			spot = player.position + gap
		draw_set_transform(spot.round(), gap.angle(), Vector2.ONE * 0.8)
		draw_colored_polygon(FriendsView.ARROW_EDGE, UiKit.NIGHT)
		draw_colored_polygon(FriendsView.ARROW, Yongin.LIGHT.lightened(0.3))
	draw_set_transform(Vector2.ZERO)
