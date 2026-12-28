class_name Glide
extends RefCounted
## 다인전에서 보내 온 자리를 지금의 자리로 미루어 본다. 소식은 길에서 걸린 만큼 옛것이므로, 움직이던 대로 그만큼 더 간 자리를 따라가게 한다.

const LEAD_TIME := 0.25 ## 이보다 오래된 소식으로는 더 앞서 가지 않는다(초).
const LEAD_MOST := 32.0 ## 돌진처럼 빠른 것이 멈출 때 너무 지나치지 않게 하는 한도
const PAUSE := 400 ## 소식이 이만큼(밀리초) 끊겼다가 오면 빠르기를 셈하지 않는다.

var goal := Vector2.ZERO ## 마지막으로 들은 자리
var speed := Vector2.ZERO

var _sent := 0
var _from := Vector2.ZERO
var _due := 0 ## 그 자리에 있던 때(이쪽 시계, 밀리초)


func _init(at := Vector2.ZERO) -> void:
	goal = at
	_from = at


## at에 있다고 들었다. sent는 보낸 쪽의 시계, late는 길에서 걸린 시간(초), jump보다 멀리 옮겼으면 순간 이동이다.
func hear(at: Vector2, sent: int, late: float, jump: float, is_moving := true) -> void:
	var gap := sent - _sent
	var is_steady := is_moving and _sent > 0 and gap > 0 and gap < PAUSE and at.distance_to(_from) < jump
	if gap != 0 or not is_moving:
		speed = (at - _from) * 1000.0 / gap if is_steady else Vector2.ZERO
	goal = at
	_from = at
	_sent = sent
	_due = Time.get_ticks_msec() - roundi(late * 1000.0)


## 지금 따라갈 자리. follow의 빠르기로 뒤따르면서 처지는 만큼도 앞선다.
func ahead(follow: float) -> Vector2:
	if speed == Vector2.ZERO:
		return goal
	return goal + (speed * minf((Time.get_ticks_msec() - _due) / 1000.0 + 1.0 / follow, LEAD_TIME)).limit_length(LEAD_MOST)
