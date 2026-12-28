class_name Jinyeong
extends RefCounted
## 태독시의 이진영 테크로 쌓이는 상태들: 발도를 다시 쓸 수 있을 때까지, 파성, 소인화와 전인화, 청륜.
## 스킬과 연출은 JinyeongSkills가 맡는다.

signal noted(text: String)
signal grown ## 소인화가 끝나 원래대로 돌아왔다.

const ID := "jinyeong"
const STARS: Array[String] = ["jinyeong", "last_scruple", "jin_aura", "jin_iai", "jin_crescent", "star_break", "jin_small", "jin_giant", "jin_wheel", "jin_chain"]

var draw_rest := 0.0 ## 발도를 다시 쓸 수 있을 때까지. SPACE나 발도를 쓸 때마다 처음부터 센다.
var scar_wait := 0.0 ## 천살강기가 다시 검흔을 남길 수 있을 때까지
var strikes := 0 ## 파성: 마지막으로 터진 뒤 SPACE를 쓴 수
var small_left := 0.0 ## 소인화. 전인화 동안에는 줄지 않는다.
var giant_left := 0.0 ## 전인화
var has_wheeled := false ## 이번 전인화에 청륜을 썼다.
var is_whole := false ## 이진영의 별을 모두 열어 깎인 스탯을 돌려받았다.
var vanish_left := 0.0 ## 청륜을 놓고 피해를 받지 않는 동안

var turns := 0 ## 이번 판에 소인화와 전인화를 쓴 수. 업적에 쓴다.

var _p: Player


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	draw_rest = maxf(draw_rest - delta, 0.0)
	scar_wait = maxf(scar_wait - delta, 0.0)
	vanish_left = maxf(vanish_left - delta, 0.0)
	_p.hero.set_small(is_small())
	if giant_left > 0.0:
		giant_left = maxf(giant_left - delta, 0.0)
		if giant_left <= 0.0:
			end()
	elif small_left > 0.0:
		small_left = maxf(small_left - delta, 0.0)
		if small_left <= 0.0:
			end()


func start_wave() -> void:
	draw_rest = 0.0


func finish_wave() -> void:
	vanish_left = 0.0
	if is_small():
		end()


# --- 별 ---

## 마지막 양심: 이진영의 별을 모두 열면 첫 별이 깎은 숙련과 민첩이 돌아온다.
func on_open(star: Dictionary) -> void:
	_check_feat()
	if is_whole or star.id not in STARS or not has_all():
		return
	is_whole = true
	_p.change_stats(func():
		for stat: String in _p.techs.star(ID).gain:
			_p.stats.raise(stat, -_p.techs.star(ID).gain[stat]))
	noted.emit("마지막 양심, 전인화-진")


func has_all() -> bool:
	return STARS.all(_p.techs.has)


## 저장한 판을 되살린 뒤에 부른다. 필연쇄가 생기기 전의 저장은 나머지 별을 모두 열었으면 이미 돌려받은 것이다.
func mend(state: Dictionary) -> void:
	is_whole = state.get("is_whole", STARS.all(func(id): return id == "jin_chain" or _p.techs.has(id)))


## 소인화하면 전인화로, 전인화하면 청륜으로 바뀐다.
func active(star: Dictionary) -> Dictionary:
	if star.get("id", "") != "jin_small" or not is_small():
		return star
	if is_giant() and _p.techs.has("jin_wheel"):
		return _p.techs.star("jin_wheel")
	if has_all():
		return {"id": "jin_true", "name": Techs.SKILLS.jin_true.name, "key": star.key, "skill": "jin_true"}
	return _p.techs.star("jin_giant") if _p.techs.has("jin_giant") else star


## 지금 그 스킬을 쓸 수 없는 까닭. 쓸 수 있으면 빈 문자열.
func cast_block(skill: String) -> String:
	if skill == "jin_small" and is_small():
		return "이미 작아져 있습니다"
	if skill in ["jin_giant", "jin_true"] and (is_giant() or not is_small()):
		return "소인화한 동안에만 쓸 수 있습니다" if not is_small() else "이미 전인화했습니다"
	if skill == "jin_wheel" and (has_wheeled or not is_giant()):
		return "전인화마다 한 번만 쓸 수 있습니다"
	return ""


# --- SPACE ---

## 백청검법: 별을 모두 열면 천살강기와 기본 공격이 바뀐다.
func form(strike: String) -> String:
	return "jin_baek" if strike in ["jin_aura", Techs.BASIC] and has_all() else strike


## SPACE 공격을 할 때마다 부른다. 빗나간 것도 센다. 이번에 파성이 터지면 true.
func on_space() -> bool:
	draw_rest = Balance.IAI_REST
	if _p.passive("star_break") <= 0.0:
		return false
	strikes += 1
	if strikes < burst_every():
		return false
	strikes = 0
	return true


## 몇 번째 SPACE마다 파성이 터지는지
func burst_every() -> int:
	return Balance.STAR_BREAK_EVERY - int(_p.inventory.effect("quick_star"))


# --- 소인화와 전인화 ---

func is_small() -> bool:
	return small_left > 0.0


func is_giant() -> bool:
	return giant_left > 0.0


func shrink() -> void:
	_count_turn()
	small_left = Balance.SMALL_TIME
	_resize(Balance.SMALL_STATS)


func enlarge() -> void:
	_count_turn()
	giant_left = Balance.GIANT_TIME + _p.inventory.effect("giant_more")
	has_wheeled = false
	_resize(Balance.SMALL_STATS * Balance.GIANT_STATS)


## 전인화-진: 남은 소인화 동안 이어지고, 줄어든 스탯을 없던 일로 한다.
func enlarge_true() -> void:
	_count_turn()
	giant_left = small_left + _p.inventory.effect("giant_more")
	has_wheeled = false
	_resize(Balance.TRUE_STATS)


## 원래대로 돌아온다. 소인화의 쿨타임은 이때부터 센다.
func end() -> void:
	small_left = 0.0
	giant_left = 0.0
	_resize(1.0)
	_p.hero.set_small(false)
	_p.start_cooldown("jin_small")
	grown.emit()


# --- 업적 ---

func _count_turn() -> void:
	turns += 1
	_check_feat()


## 한 판에 충분히 커지고 작아졌고 별도 모두 열었으면 이룬다. 어느 쪽을 나중에 채워도 된다.
func _check_feat() -> void:
	if turns >= Balance.JIN_FEAT_TURNS and has_all() and not RolePlay.is_on(): # RP 모드는 별을 처음부터 거저 준다.
		SaveData.do_deed("jin_forms")


# --- 필연쇄 ---

## 이진영의 공격이 맞은 적에게 잔영을 남긴다. 이미 남아 있으면 그대로 둔다.
func haunt(enemy: Enemy) -> void:
	if _p.passive("jin_chain") > 0.0 and is_instance_valid(enemy) and not enemy.is_thing and enemy.ills.afterimage <= 0.0:
		enemy.ills.afterimage = Balance.CHAIN_EVERY


## 모든 스탯을 한꺼번에 줄이거나 늘린다. 체력은 비율을 지켜서 회복되거나 다치지 않는다.
func _resize(stature: float) -> void:
	var ratio := _p.hp / _p.stats.max_hp()
	_p.stats.stature = stature
	_p.hp = ratio * _p.stats.max_hp()
