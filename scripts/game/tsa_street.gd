class_name TsaStreet
extends Backdrop
## T사 테마의 거리: 색이 바랜 벽돌집과 가스등이 늘어선 자갈길에 안개가 낮게 깔린다. 모두 무채색이다.
## 서 있는 것의 밑동은 길을 막는다. BLOCK 크기마다 같은 자리에 되풀이된다. 보스전에서는 BossRoom의 무너진 저택이 대신한다.

enum Prop { TALL, GABLED, SHOP, LAMP, CRATES, CRATE, RAILING }

const PROPS := "res://assets/sprites/tsa_props.png"
const FOG := "res://assets/sprites/tsa_fog.png"
const CELL := Vector2(128, 136)
const LIGHT := Color("f0f0f0")
const DRIFT := Vector2(9, 3) ## 안개가 1초에 흐르는 거리
## 한 구역에 놓인 것들. [그림 번호, 발의 위치]. 줄마다 위에서 아래로 적는다.
const LAYOUT := [[Prop.TALL, Vector2(50, 146)], [Prop.GABLED, Vector2(158, 146)], [Prop.SHOP, Vector2(318, 146)],
	[Prop.LAMP, Vector2(238, 156)], [Prop.CRATE, Vector2(100, 252)], [Prop.LAMP, Vector2(48, 262)], [Prop.CRATES, Vector2(300, 266)],
	[Prop.LAMP, Vector2(196, 330)], [Prop.RAILING, Vector2(286, 352)], [Prop.TALL, Vector2(94, 376)]]
const VIEW := Vector2(310, 270)

var _fog: Texture2D ## 이 테마일 때만 들고 있는 안개
var _center := Vector2.ZERO
var _time := 0.0


func _init() -> void:
	z_index = -7
	visible = false
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	cell = CELL
	layout = LAYOUT
	irons = [Prop.LAMP, Prop.RAILING]
	toughness = {Prop.TALL: 200.0, Prop.GABLED: 240.0, Prop.SHOP: 220.0, Prop.LAMP: 90.0, Prop.CRATES: 60.0, Prop.CRATE: 30.0, Prop.RAILING: 60.0}
	bases = {
		Prop.TALL: [base(70, 20)],
		Prop.GABLED: [base(110, 20)],
		Prop.SHOP: [base(96, 20)],
		Prop.LAMP: [base(18, 7)],
		Prop.CRATES: [base(48, 12)],
		Prop.CRATE: [base(26, 11)],
		Prop.RAILING: [base(90, 7)],
	}


func show_street(on: bool) -> void:
	visible = on
	sheet = load(PROPS) if on else null
	_fog = load(FOG) if on else null


func follow(center: Vector2, delta: float) -> void:
	if not visible:
		return
	_center = center
	_time += delta
	queue_redraw()


func _draw() -> void:
	var first := (_center / BLOCK).floor()
	for y in range(-1, 2):
		for x in range(-1, 2):
			for prop: Array in LAYOUT:
				var at: Vector2 = (first + Vector2(x, y)) * BLOCK + prop[1]
				if prop[0] == Prop.LAMP and not is_broken(Prop.LAMP, at):
					_draw_pool(at)
	var corner := (_center - VIEW).floor()
	draw_texture_rect_region(_fog, Rect2(corner, VIEW * 2.0), Rect2((corner - (DRIFT * _time).floor()).posmodv(_fog.get_size()), VIEW * 2.0))


## 가스등 아래의 흰 불빛
func _draw_pool(at: Vector2) -> void:
	if absf(at.x - _center.x) > VIEW.x or absf(at.y - _center.y) > VIEW.y:
		return
	for ring in [[40.0, 0.05], [27.0, 0.06], [14.0, 0.07]]:
		var radius: float = ring[0]
		for y in range(-int(radius * 0.5), int(radius * 0.5) + 1, 2):
			var half := roundf(sqrt(maxf(radius * radius - y * y * 4.0, 0.0)) / 2.0) * 2.0
			draw_rect(Rect2((at + Vector2(-half, y)).round(), Vector2(half * 2.0, 2)), Color(LIGHT, ring[1]))
