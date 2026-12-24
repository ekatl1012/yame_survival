class_name Boss
extends Enemy
## 모든 웨이브 보스의 공통 부분. Game이 보스전 내내 step()을 부른다.

signal fallen(player_hit: bool) ## 쓰러졌다. player_hit이면 플레이어가 다음 웨이브를 흐트러진 채 시작한다.

var title := ""
var bar_color := Color("b8323a") ## 체력 막대의 색


func _init(wave: int, texture: Texture2D, frames: int, shadow_texture: Texture2D) -> void:
	super(Balance.boss_stats(wave), texture, frames, shadow_texture)
	is_boss = true
	on_board = true
	always_seen = true
	if Trials.active() == "":
		blow_cap = Balance.BOSS_BLOW_CAP.x + Balance.BOSS_BLOW_CAP.y * wave


## alone은 보스가 내보낸 몹이 모두 쓰러졌는지
func step(_delta: float, _alone: bool) -> void:
	pass


## 체력바에 보여줄 흐트러짐 남은 시간
func stagger_left() -> float:
	return 0.0


## 체력바의 이름 옆에 보여줄 기믹의 상태
func status() -> String:
	return ""


## 상태 앞에 붙는 그림. Hud.BOSS_ICONS의 이름
func status_icon() -> String:
	return ""
