class_name Pilhyeon
extends RefCounted
## 태독시의 표필현 테크와 그 아이템으로 쌓이는 상태들: 공포, 흥분도, 순간포착, 칼의 노래, 괴담, 마탄.
## 적을 때리거나 연출을 그리는 일은 신호를 받은 PilhyeonSkills가 한다.

signal noted(text: String)
signal panicked(enemy: Enemy) ## 공포가 다 차서 겁에 질렸다.
signal threatened ## 위협하기
signal whistled ## 데스 휘슬
signal haunted(tale: String) ## 괴담이 빙의했다. 풀리면 빈 문자열

const ID := "pilhyeon"
const FEAR_MAX := 10
## 괴담. 처음에는 앞의 둘만 나온다.
const TALES := {
	"back": {"name": "뒤를 돌아보지 마라", "picture": "tale_back"},
	"door": {"name": "문은 이미 열려있다", "picture": "tale_door"},
	"night": {"name": "밤은 늘 내 곁에 있다", "picture": "tale_night"},
	"tv": {"name": "이야기는 아직 끝나지 않았다", "picture": "tale_tv"},
}
const FIRST_TALES := 2
## 칼의 노래: [이야기, HUD에 적는 짧은 이름]
const SONGS: Array[Array] = [
	["죽고자 하면 살고 살고자 하면 죽는다", "결사"],
	["한 사람이 길목을 지키면 천 사람도 두렵게 한다", "길목"],
	["이는 실로 천행이었다", "천행"],
]
const FORMS: Array[String] = ["knife", "knife_slash", "knife_stab"] ## 찍기, 베기, 찌르기

var form := 0 ## 다음에 나갈 식칼의 동작
var thrill := 0 ## 흥분도
var kills := 0 ## 살인마: 다음 운명점까지 처치한 수
var song := -1 ## 이번 웨이브에 펼쳐진 이야기(SONGS). 없으면 -1
var glimpses := 0 ## 이번 웨이브에 남은 순간포착
var next_tale := "back" ## 다음에 부를 괴담. R 칸에 미리 보인다.
var tale := "" ## 빙의한 괴담
var tale_left := 0.0
var stage := "" ## 무대화한 괴담
var stage_left := 0.0
var sealed_key := "" ## 아라야사키로 이번 웨이브 동안 봉인된 칸
var shades := 0 ## 곁에 선 그림자 분신
var shades_left := 0.0
var shed := 0 ## 뱀의 허물로 오른 체력
var bullets := 0 ## 이번 웨이브에 쏜 마탄
var sure_skill := "" ## 필중이 붙은 스킬
var is_still := false ## 방금 움직이지 않았는지
var whisper: Enemy ## 의식의 세계로 부른 적. 서로 공격할 수 없다.

var _p: Player
var _thrill_left := 0.0
var _calm := 0.0 ## 공격하지 않은 시간(초)
var _threat_wait := 0.0
var _whistle_wait := 0.0
var _fear := 0 ## 시야 안의 적에게 쌓인 공포의 합
var _crowd := 0 ## 시야 안의 적의 수
var _has_survived := false ## 이번 웨이브에 이야기로 버텼다.
var _sure_ready := false
var _sure_left := 0.0


func _init(player: Player) -> void:
	_p = player


## 표필현의 패시브. 사이코패스를 열면 흐트러져도 봉인되지 않는다.
func passive(effect: String) -> float:
	return _p.techs.passive(effect) if _p.techs.passive("psycho") > 0.0 else _p.passive(effect)


func step(delta: float, seen: Array) -> void:
	_fear = seen.reduce(func(sum, enemy): return sum + maxi(enemy.ills.fear, enemy.shared.fear), 0)
	_crowd = seen.size()
	_calm += delta
	_sure_left -= delta
	if _sure_left <= 0.0:
		_p.stats.always_most = _p.sisya.is_tuned()
	_thrill_left -= delta
	if _thrill_left <= 0.0:
		thrill = 0
	_p.stats.throws_twice = passive("desperate") > 0.0 and _p.is_low()
	if tale != "":
		tale_left -= delta
		if tale_left <= 0.0:
			_leave_tale()
	shades_left = maxf(shades_left - delta, 0.0)
	if shades_left <= 0.0:
		shades = 0
	_threat_wait = maxf(_threat_wait - delta, 0.0)
	if passive("threat") > 0.0 and _threat_wait <= 0.0 and seen.any(func(enemy): return enemy.hp < _p.hp):
		_threat_wait = Balance.THREAT_EVERY
		threatened.emit()
	_whistle_wait = maxf(_whistle_wait - delta, 0.0)
	if _p.inventory.effect("whistle") > 0.0 and _whistle_wait <= 0.0 and not seen.is_empty():
		_whistle_wait = Balance.WHISTLE_EVERY
		whistled.emit()


func start_wave() -> void:
	glimpses = Balance.GLIMPSES
	sealed_key = ""
	bullets = 0
	sure_skill = ""
	_sure_ready = true
	_has_survived = false
	song = -1
	if _p.techs.passive("song") > 0.0:
		song = randi() % SONGS.size()
		noted.emit(SONGS[song][0])


func finish_wave() -> void:
	thrill = 0
	song = -1
	sealed_key = ""
	shades = 0
	whisper = null
	stage = ""
	if tale != "":
		_leave_tale()


## 뱀의 허물: 장착한 채 웨이브를 마치면 체력이 오른다.
func sheds() -> bool:
	if _p.inventory.effect("shed") <= 0.0 or shed >= Balance.SHED_MAX:
		return false
	shed += 1
	return true


# --- 공포 ---

## 공포를 쌓는다. 다 차면 겁에 질린다.
func frighten(enemy: Enemy, amount: int) -> void:
	var ills := enemy.ills
	if enemy.is_thing or ills.panic > 0.0:
		return
	ills.fear += amount
	ills.fear_left = Balance.FEAR_TIME
	if ills.fear < FEAR_MAX:
		return
	ills.fear = 0
	enemy.panic(Balance.PANIC_TIME)
	panicked.emit(enemy)


## 그 적에게만 붙는 추가 피해의 비율
func power_against(enemy: Enemy, owner: String) -> float:
	var total := enemy.ill("fear") * Balance.FEAR_POWER if owner == ID else 0.0
	if enemy.hp >= enemy.max_hp:
		total += passive("swift") * Balance.SWIFT_FULL
	if enemy.hp >= enemy.max_hp * 0.5:
		total += Trials.bonus("healthy") / 100.0
	if enemy.hp <= enemy.max_hp * 0.5:
		total += Trials.bonus("rude") / 100.0
	return total


# --- 붙는 값 ---

## 가하는 모든 피해가 늘어나는 비율
func power() -> float:
	var total := thrill * Balance.THRILL_POWER
	if song == 0 and passive("song") > 0.0:
		total += floorf((1.0 - _p.hp / _p.stats.max_hp()) * 10.0 + 0.001) * Balance.SONG_POWER
	if tale == "tv":
		total += Balance.TV_POWER
	return total


func speed() -> float:
	return passive("swift") + (Balance.NIGHT_SPEED if tale == "night" else 0.0)


func sight() -> float:
	return 1.0 + (Balance.NIGHT_SIGHT if tale == "night" else 0.0)


## 받는 피해가 줄어드는 비율
func guard(attacker: Enemy) -> float:
	var total := 0.0
	if song == 1 and passive("song") > 0.0:
		total += minf(floorf(_crowd / 5.0) * Balance.SONG_GUARD, Balance.SONG_GUARD_MAX)
	if attacker and (attacker.ill("fear") > 0 or attacker.ill("panic") > 0.0):
		total += _p.inventory.effect("dread_guard")
	return total


## 드러나는: 가만히 있는 동안 줄어드는 피해의 비율. 받는 피해 감소의 상한(GUARD_MAX)에 걸리지 않는다.
func stillness() -> float:
	return passive("appearing") if is_still else 0.0


## MP 회복량이 늘어나는 비율
func mp_gain() -> float:
	if passive("fear_lover") <= 0.0:
		return 0.0
	return Balance.FEAR_MP_MAX if is_staging() else minf(floorf(_fear / 5.0) * Balance.FEAR_MP, Balance.FEAR_MP_MAX)


## 귀살: 흥분한 만큼 흐트러짐이 길어지는 시간(초)
func stagger_more() -> float:
	return thrill * Balance.THRILL_STAGGER


# --- 맞고 버티기 ---

## 천행: 이번 공격을 막았는지
func blocks() -> bool:
	if song != 2 or passive("song") <= 0.0 or randf() >= Balance.SONG_BLOCK:
		return false
	noted.emit("천행")
	return true


## 순간포착: 크게 다칠 공격을 피했는지. 피하면 SPACE 쿨타임이 바로 돌아온다.
func glimpsed(amount: float) -> bool:
	if passive("glimpse") <= 0.0 or glimpses <= 0 or amount < _p.stats.max_hp() * Balance.GLIMPSE_LINE:
		return false
	glimpses -= 1
	if randf() >= Balance.GLIMPSE_CHANCE:
		return false
	noted.emit("순간포착")
	_p.rest_strike(INF)
	return true


## 등 뒤를 지키는 귀신이 막아 주는 비율. 때린 적은 겁을 먹는다.
func watch_back(attacker: Enemy) -> float:
	if tale != "back" or attacker == null or _p.facing.dot(_p.position.direction_to(attacker.position)) >= 0.0:
		return 0.0
	frighten(attacker, Balance.BACK_FEAR)
	return Balance.BACK_GUARD


## 이야기는 아직 끝나지 않았다: 웨이브마다 한 번 죽을 피해를 버틴다.
func endure() -> bool:
	if tale != "tv" or _has_survived:
		return false
	_has_survived = true
	_p.hp = 1.0
	noted.emit(TALES.tv.name)
	return true


# --- 때리기 ---

## 지금 나갈 식칼의 동작
func knife() -> String:
	return FORMS[form]


## 공격을 할 때마다 부른다.
func on_strike(strike: String) -> void:
	if strike in FORMS:
		form = (form + 1) % FORMS.size()


## 신속: 한동안 공격하지 않았으면 다음 SPACE 스킬이 강해진다.
func draw_knife() -> float:
	var is_drawn := passive("swift") > 0.0 and _calm >= Balance.DRAW_TIME
	_calm = 0.0
	if is_drawn:
		noted.emit("나이프 뽑기")
	return 1.0 + (Balance.DRAW_POWER if is_drawn else 0.0)


func on_hit() -> void:
	if passive("thrill") <= 0.0:
		return
	thrill = mini(thrill + 1, Balance.THRILL_MAX)
	_thrill_left = Balance.THRILL_TIME


## 살인마: 정해진 수를 처치할 때마다 운명점을 얻는다.
func on_kill() -> void:
	if _p.techs.passive("killer") <= 0.0:
		return
	kills += 1
	if kills >= Balance.KILLER_KILLS:
		kills = 0
		_p.inventory.fate_points += 1 + Trials.extra_fate()
		if not _p.inventory.is_fateless:
			noted.emit("운명점 +1")


# --- 스킬 ---

## Q/E/R 스킬이 나가기 직전에 부른다. 필중은 웨이브마다 첫 스킬에 붙는다.
func on_cast(skill: String) -> void:
	_calm = 0.0
	sure_skill = ""
	if _sure_ready and _p.inventory.effect("sure_shot") > 0.0:
		_sure_ready = false
		sure_skill = skill
		_sure_left = 1.5
		noted.emit("필중")
	_p.stats.always_most = _p.sisya.tune(skill) or sure_skill != ""


## 지금 그 스킬을 쓸 수 없는 까닭. 쓸 수 있으면 빈 문자열.
func cast_block(skill: String) -> String:
	if is_staging():
		return "무대화하는 동안에는 쓸 수 없습니다"
	if skill == "whisper" and _crowd <= 0:
		return "부를 적이 보이지 않습니다"
	if skill == "arayasaki" and sealable().is_empty():
		return SaveData.key_text("봉인할 Q, E 스킬이 없습니다")
	return ""


## 아라야사키로 봉인할 수 있는 칸들
func sealable() -> Array[String]:
	var keys: Array[String] = []
	for key: String in ["skill_q", "skill_e"]:
		if not _p.techs.skill_on(key).is_empty():
			keys.append(key)
	return keys


func is_staging() -> bool:
	return stage != ""


## 지금 나올 수 있는 괴담들
func tales() -> Array:
	return TALES.keys() if _p.techs.passive("all_tales") > 0.0 else TALES.keys().slice(0, FIRST_TALES)


## 다음 괴담을 꺼내고, 그다음 괴담을 정한다.
func take_tale() -> String:
	var now := next_tale
	next_tale = tales().pick_random()
	return now


func possess(id: String) -> void:
	tale = id
	tale_left = Balance.TALE_TIME
	haunted.emit(id)


func _leave_tale() -> void:
	tale = ""
	haunted.emit("")
