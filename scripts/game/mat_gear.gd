class_name MatGear
extends RefCounted
## 마티아스의 아이템으로 플레이어에게 붙는 것들: 원한 장부, 보라색 털 망토, 그리고 마검ㅡ레바테인의 지속 피해.

const TICK := 1.0 ## 지속 피해의 간격(초)

var ledger := 0 ## 원한 장부: 이번 웨이브에 맞은 횟수
var told_doom := 0.0 ## 다인전에서 다른 사람이 낀 장비의 지속 피해 비율. Coop이 채운다.

var _p: Player
var _doom_wait := TICK


func _init(player: Player) -> void:
	_p = player


func start_wave() -> void:
	ledger = 0
	_doom_wait = TICK


## has_foe는 적이 있는지
func step(delta: float, has_foe: bool) -> void:
	var ratio := doom() if has_foe else 0.0
	if ratio <= 0.0 or _p.dead:
		return
	_doom_wait -= delta
	if _doom_wait > 0.0:
		return
	_doom_wait += TICK
	for ally in _p.allies:
		ally.wither(ally.stats.max_hp() * ratio)
	_p.wither(_p.stats.max_hp() * ratio)


## 나와 같은 팀의 서 있는 사람들이 낀 마검ㅡ레바테인이 1초마다 깎는 비율. 여럿이 껴도 한 번만 센다.
func doom() -> float:
	var most := _p.inventory.effect("mat_doom")
	for friend in _p.friends:
		most = maxf(most, friend.mat_gear.told_doom)
	return most


## 다른 사람이 보내 온 장비에서 지속 피해의 비율을 읽는다.
func take_gear(equipment: Dictionary) -> void:
	told_doom = 0.0
	for item: Dictionary in equipment.values():
		told_doom = maxf(told_doom, item.get("effects", {}).get("mat_doom", [0.0])[0])


## 맞을 때마다 부른다.
func on_hurt() -> void:
	if _p.inventory.effect("mat_grudge") > 0.0:
		ledger = mini(ledger + 1, Balance.MAT_LEDGER_MAX)


# --- 붙는 값 ---

## 원한 장부로 늘어나는 피해의 비율. owner는 그 스킬의 주인
func power(owner := "") -> float:
	return ledger * _p.inventory.effect("mat_grudge", owner)


## 보라색 털 망토: 체력이 절반 이하면 더 줄어드는 피해
func guard() -> float:
	return _p.inventory.effect("mat_cape") if _p.hp <= _p.stats.max_hp() * 0.5 else 0.0
