class_name Cheonhye
extends RefCounted
## 태독시의 이천혜 테크로 쌓이는 상태들: 상처받은 검귀, 귀살, 귀신 걸음걸이, 칼의 노래, 바다 위에 섰는지.
## 스킬과 연출, 바다와 유령 함대는 CheonhyeSkills가 맡는다.

signal noted(text: String)

const ID := "cheonhye"
const LIGHT := Color("8cb4f4")
const MERGED := "chh_samyeon"
const PARTS: Array[String] = ["chh_sunsal", "chh_samgeom", "chh_pacheon"] ## 모두 열면 MERGED로 합쳐지는 별

var wounds := 0 ## 상처받은 검귀: 이번 웨이브에 맞은 횟수
var song_left := 0.0 ## 칼의 노래의 여운
var hidden_left := 0.0 ## 귀신 걸음걸이로 은신한 시간
var aloft_left := 0.0 ## 파천살-삼연으로 하늘에 떠 있는 시간. 피해를 받지 않는다.
var is_at_sea := false ## 바다 위에 서 있는지. CheonhyeSkills가 매 프레임 채운다.
var is_sunk := false ## 보스 이천혜의 바다를 밟고 있는지. 위와 같다.
var is_fighting := false ## 웨이브가 이어지는 중인지. 위와 같다.

var _idle := 0.0 ## 마지막으로 공격한 뒤 지난 시간
var _dodge_wait := 0.0
var _calm_wait := 0.0
var _p: Player


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	song_left = maxf(song_left - delta, 0.0)
	aloft_left = maxf(aloft_left - delta, 0.0)
	_dodge_wait = maxf(_dodge_wait - delta, 0.0)
	_calm_wait = maxf(_calm_wait - delta, 0.0)
	_step_hiding(delta)
	_calm_down()


func start_wave() -> void:
	wounds = 0
	_idle = 0.0


func finish_wave() -> void:
	wounds = 0
	song_left = 0.0
	hidden_left = 0.0
	aloft_left = 0.0
	is_sunk = false


## 순살, 삼검식, 파천검도를 모두 열었으면 파천살-삼연으로 바뀐다.
func active(star: Dictionary) -> Dictionary:
	if star.get("id", "") in PARTS and PARTS.all(_p.techs.has):
		return {"id": MERGED, "name": Techs.SKILLS[MERGED].name, "key": star.key, "skill": MERGED}
	return star


# --- 귀신 걸음걸이 ---

func _step_hiding(delta: float) -> void:
	if hidden_left > 0.0:
		hidden_left = maxf(hidden_left - delta, 0.0)
		return
	if not is_fighting or _p.passive("chh_walk") <= 0.0:
		_idle = 0.0
		return
	_idle += delta
	if _idle >= Balance.CHH_IDLE:
		_idle = 0.0
		hidden_left = Balance.CHH_HIDE
		noted.emit("귀신 걸음걸이")


## 공격이나 스킬을 쓸 때마다 부른다.
func on_used() -> void:
	_idle = 0.0
	hidden_left = 0.0


## 이번 공격을 피했는지
func dodges() -> bool:
	if _dodge_wait > 0.0 or _p.passive("chh_walk") <= 0.0:
		return false
	_dodge_wait = Balance.CHH_DODGE_EVERY
	return true


func speed() -> float:
	return _p.passive("chh_walk")


# --- 상처받은 검귀와 귀살 ---

func on_wounded(attacker: Enemy) -> void:
	if attacker and _p.techs.passive("chh_wound") > 0.0:
		wounds += 1


func wound_power() -> float:
	return minf(wounds * _p.passive("chh_wound"), Balance.CHH_WOUND_MAX)


## 귀살이 쌓인 시간(초)
func frenzy() -> float:
	return minf(floorf(_p.wave_time()), Balance.CHH_GWISAL_TIME) if _p.passive("chh_gwisal") > 0.0 else 0.0


## 가하는 모든 피해가 늘어나는 비율
func power() -> float:
	return wound_power() + frenzy() * Balance.CHH_GWISAL.x


## 받는 피해가 줄어드는 비율. 귀살로는 오히려 늘어난다.
func guard() -> float:
	return (_p.inventory.effect("chh_hood") if is_at_sea else 0.0) - frenzy() * Balance.CHH_GWISAL.y


# --- 스킬에 붙는 값 ---

func space_power() -> float:
	return (Balance.CHH_SONG_MORE if song_left > 0.0 else 0.0) + Trials.bonus("space_power") / 100.0


## 해상제독
func skill_power() -> float:
	return 1.0 + _p.passive("chh_admiral") * (2.0 if is_at_sea else 1.0)


## 열두 번째 배의 닻: 쿨타임에 곱하는 값
func rest(skill: String) -> float:
	return 1.0 - _p.inventory.effect("chh_anchor") if skill == "chh_fleet" else 1.0


# --- 바다 ---

## 대해의 군주: 바다 위에서 흐트러지면 바로 풀린다. 흐트러진 동안에도 이것만은 남는다.
func _calm_down() -> void:
	if _p.stagger_left <= 0.0 or _calm_wait > 0.0 or not is_at_sea or _p.luna.is_holding or _p.techs.passive("chh_monarch") <= 0.0:
		return
	_calm_wait = Balance.CHH_CALM_EVERY
	_p.stagger_left = 0.0
	_p.end_stagger()
	noted.emit("대해의 군주")


## 보스의 바다에서 이동속도에 곱하는 값
func drag() -> float:
	return 1.0 - Balance.CHH_BOSS_SEA_SLOW if is_sunk and _p.passive("undefined") <= 0.0 else 1.0


# --- 천부적인 왜곡자 ---

## 얻을 아이템에 타짜와 천부적인 왜곡자를 따로 굴린다. 한 아이템은 한 단계까지만 오른다.
func twist(item: Dictionary, theme: String) -> Array[Dictionary]:
	var found := _p.riche.hustle(item, theme)
	if is_same(found[0], item) and randf() < _p.passive("chh_distort"):
		var better := Items.better(theme, item.grade)
		if not better.is_empty():
			found[0] = better
			noted.emit("천부적인 왜곡자")
	return found
