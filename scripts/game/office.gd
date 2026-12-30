class_name Office
extends RefCounted
## 피스 사무소의 테크와 아이템으로 플레이어에게 쌓이는 상태들.
## 피해와 속도에 붙는 값은 Player가 여기서 읽고, 적을 때리는 일은 신호를 받은 Game이 한다.

signal noted(text: String)
signal touched(attacker: Enemy) ## 만지지 마: 나를 맞힌 적을 되때린다.
signal finale ## 고요한 오케스트라
signal refracted ## 차원 굴절 변이체
signal departed(spent: int) ## 철도를 걷는 부츠: 티켓을 쓰면 열차가 달린다.

const PEOPLE: Array[String] = ["yami", "argia", "eka", "jogam", "gayeomae", "ieum"]

var restraint := 0 ## 억누름
var anger := 0 ## 분함
var tickets := 0
var blue_star := 0
var corpses := 0 ## 부패해가는 시체
var faith := 0.0 ## 신앙
var advent := false ## 강림
var eggs := 0 ## 깨져가는 알
var movement := 0 ## 악장
var flame := 0 ## 흑염
var revenge := 0 ## 앙갚음
var _team_revenge := 0.0 ## 다인전: 같은 팀 사람 몫으로 쌓이다 만 앙갚음
var grudge := 0 ## 원한
var despair_shield := 0.0
var despaired := false ## 절망의 기사의 보호막이 깨졌다.
var fury_left := 0.0
var black_heart_left := 0.0
var untouchable := 0.0 ## 피해를 전혀 받지 않는 시간(초)
var adventure_used := false
var pill_ready := false ## 에카의 두통약

var _p: Player
var _restraint_time := 0.0
var _galaxy_wait := Balance.GALAXY_EVERY
var _refraction_wait := Balance.REFRACTION_EVERY
var _chance_wait := 0.0
var _fury_wait := 0.0
var _watch_left := 0.0
var _watch_wait := 0.0
var _slow_left := 0.0
var _slow_wait := 0.0
var _gale := 0.0 ## 가속신발을 신고 이어서 움직인 시간(초)
var _gale_rest := 0.0 ## 멈춰 있는 시간(초)
var _grudge_left := 0.0
var _corpse_used := false
var _old_lady_used := false


func _init(player: Player) -> void:
	_p = player


## in_danger는 플레이어가 적의 빨간 영역 안에 서 있는지
func step(delta: float, in_danger: bool) -> void:
	untouchable = maxf(untouchable - delta, 0.0)
	black_heart_left = maxf(black_heart_left - delta, 0.0)
	fury_left = maxf(fury_left - delta, 0.0)
	_fury_wait = maxf(_fury_wait - delta, 0.0)
	_grudge_left = maxf(_grudge_left - delta, 0.0)
	if _grudge_left <= 0.0:
		grudge = 0
	_step_restraint(delta)
	_step_watch(delta, in_danger)
	_step_gale(delta)
	_chance_wait = maxf(_chance_wait - delta, 0.0)
	if _p.passive("second_chance") > 0.0 and _chance_wait <= 0.0 and not _p.stats.second_chance:
		_p.stats.second_chance = true
		_chance_wait = Balance.SECOND_CHANCE_WAIT
	_p.stats.always_top = fury_left > 0.0 and not _p.is_staggered()
	_p.stats.top_bonus = _p.passive("true_heart")
	_p.stats.omen_bonus = _p.passive("requiem")
	if _p.passive("galaxy") > 0.0:
		_galaxy_wait -= delta
		if _galaxy_wait <= 0.0:
			_galaxy_wait += Balance.GALAXY_EVERY
			_p.heal_all(_p.passive("galaxy"))
			_p.share_heal(_p.passive("galaxy"))
			_p.gain_mp(Balance.GALAXY_MP)
	if _p.passive("refraction") > 0.0:
		_refraction_wait -= delta
		if _refraction_wait <= 0.0:
			_refraction_wait += Balance.REFRACTION_EVERY
			refracted.emit()
	if faith > 0.0:
		faith = maxf(faith - delta * (Balance.GALE_FAITH if is_full_gale() else 1.0), 0.0)
		if faith <= 0.0:
			advent = true
			noted.emit("강림")


func _step_restraint(delta: float) -> void:
	if _p.passive("restraint") <= 0.0 or _p.strike() == Techs.BASIC:
		restraint = 0
		_restraint_time = 0.0
		return
	if _p.strike_wait() > 0.0:
		return
	_restraint_time += delta * (Balance.TRUE_RESTRAINT_RATE if is_true_patience() else 1.0)
	if _restraint_time >= 1.0:
		_restraint_time -= 1.0
		restraint = mini(restraint + 1, _restraint_max())


func _step_watch(delta: float, in_danger: bool) -> void:
	_watch_left = maxf(_watch_left - delta, 0.0)
	_watch_wait = maxf(_watch_wait - delta, 0.0)
	_slow_left = maxf(_slow_left - delta, 0.0)
	_slow_wait = maxf(_slow_wait - delta, 0.0)
	if not in_danger:
		return
	if _p.passive("watch") > 0.0 and _watch_wait <= 0.0:
		_watch_left = Balance.WATCH_TIME
		_watch_wait = Balance.WATCH_WAIT
	if _p.inventory.effect("slow_time") > 0.0 and _slow_wait <= 0.0:
		_slow_left = Balance.SLOW_TIME
		_slow_wait = Balance.SLOW_TIME_WAIT
		noted.emit("회중시계")


## 화이트나이트 공방제 가속신발: 움직이는 동안 가속이 쌓이고, 멈춰 있으면 사라진다. 강림한 동안에는 멈춰도 남는다.
func _step_gale(delta: float) -> void:
	if _p.inventory.effect("gale") <= 0.0:
		_gale = 0.0
		return
	if _p.is_moving:
		_gale_rest = 0.0
		_gale = minf(_gale + delta, Balance.GALE_MAX)
		return
	_gale_rest += delta
	if _gale_rest > Balance.GALE_REST and not (advent and _p.techs.passive("white_night") > 0.0):
		_gale = 0.0


func gale() -> int:
	return floori(_gale + 0.001)


func is_full_gale() -> bool:
	return gale() >= Balance.GALE_MAX


## 가속이 최대일 때 스킬 피해에 곱하는 값. ratio는 그 스킬에 붙는 장비 효과
func gale_power(ratio: float) -> float:
	return 1.0 + ratio if is_full_gale() else 1.0


## 적의 시간이 흐르는 빠르기
func enemy_rate() -> float:
	return Balance.SLOW_TIME_RATE if _slow_left > 0.0 else 1.0


## 지괴성도ㅡ페이셰니아의 아이템과 별이 모두 있어 진가가 깨어났는지
func is_true_patience() -> bool:
	return _p.passive("restraint") > 0.0 and _p.inventory.effect("true_patience") > 0.0


func _restraint_max() -> int:
	return Balance.TRUE_RESTRAINT_MAX if is_true_patience() else Balance.RESTRAINT_MAX


# --- 웨이브 ---

func start_wave(wave: int) -> void:
	flame = 0
	revenge = 0
	_team_revenge = 0.0
	advent = false
	faith = Balance.FAITH if _p.techs.passive("white_night") > 0.0 else 0.0
	despaired = false
	despair_shield = _p.stats.max_hp() * _p.techs.passive("despair")
	_corpse_used = false
	_old_lady_used = false
	if (Waves.starts_block(wave) or Rush.enters_block(wave)) and _p.techs.passive("apocalypse") > 0.0:
		eggs = Balance.EGGS


func finish_wave() -> void:
	if _p.techs.passive("train") > 0.0:
		tickets = mini(tickets + _p.stats.other_die(2), Balance.TICKET_MAX)


## 도시 유람기의 별을 연 피스 사무소 사람의 수
func people() -> int:
	return PEOPLE.filter(func(id): return _p.techs.has(id)).size()


## 퀸전에서만 쓰는 값: 사람이 늘수록 덜 맞고 더 세게 때린다.
func queen_bonus() -> float:
	return maxi(people() - 1, 0) * Balance.OFFICE_ALLY_STEP if _p.facing_queen else 0.0


## 여섯 명을 모두 열었을 때의 퀸전 효과(이음, 에카, 조감)
func all_together() -> bool:
	return people() == PEOPLE.size()


# --- 붙는 값 ---

## 받는 피해가 줄어드는 비율. 늘어나는 효과는 음수로 더한다.
func guard() -> float:
	var total := _p.inventory.effect("guard") + _p.mat_gear.guard() + restraint * Balance.RESTRAINT_GUARD
	if _p.passive("eka") > 0.0:
		total += Balance.EKA_LOW_GUARD if _p.is_low() else Balance.EKA_GUARD
	if black_heart_left > 0.0 and not _p.is_staggered():
		total += Balance.BLACK_HEART_GUARD
	if advent and not _p.is_staggered():
		total += Balance.ADVENT_GUARD
	if _is_sacrificing():
		total -= Balance.SACRIFICE_TAKEN
	return total


## 가하는 피해가 늘어나는 비율
func power() -> float:
	if _p.is_staggered():
		return 0.0
	var total := blue_star * _p.passive("blue_star") + revenge * _p.passive("revenge")
	if despaired:
		total += Balance.DESPAIR_POWER
	if black_heart_left > 0.0:
		total += Balance.BLACK_HEART_POWER
	if _p.passive("corpses") > 0.0:
		total += _corpse_steps() * Balance.CORPSE_POWER
	if advent:
		total += Balance.ADVENT_POWER
	if _p.is_low() or _p.allies.any(func(ally): return ally.is_low()) or _p.friends.any(func(friend): return friend.is_low()):
		total += _p.passive("comrade")
	if _is_sacrificing():
		total += Balance.SACRIFICE_POWER
	return total


## 그 적에게만 붙는 추가 피해의 비율
func power_against(enemy: Enemy) -> float:
	var total := _p.passive("slime") if enemy.ill("slime") > 0.0 else 0.0
	if enemy.ill("sink") > 0.0:
		total += _p.passive("yin")
	if not enemy.is_boss:
		total += _p.passive("elder")
	if _p.passive("finger_hate") > 0.0:
		total += Enemy.FINGER_POWER.get(enemy.faction, 0.0)
	return total


## 이동속도가 늘어나는 비율
func speed() -> float:
	var total := _p.passive("watch") if _watch_left > 0.0 else 0.0
	if _p.passive("corpses") > 0.0:
		total += _corpse_steps() * Balance.CORPSE_SPEED
	if _p.passive("wolf") > 0.0 and _p.is_low():
		total += Balance.WOLF_SPEED
	if is_true_patience():
		total += restraint * Balance.TRUE_RESTRAINT_SPEED
	return total + gale() * _p.inventory.effect("gale")


## 늘 붙어 있는 SPACE 스킬 피해의 증가율
func space_power() -> float:
	var alas := minf(_p.speed_ratio() * _p.passive("alas"), Balance.ALAS_MAX)
	return alas + _p.passive("red_thread")


## Q/E/R 스킬 피해의 증가율
func key_power(key: String) -> float:
	return _p.passive("ieum_power") + _p.passive("red_thread") * (Balance.RED_THREAD_R if key == "skill_r" else 1.0)


func _corpse_steps() -> int:
	return floori(corpses / float(Balance.CORPSE_STEP))


func _is_sacrificing() -> bool:
	return _p.passive("sacrifice") > 0.0 and _p.techs.has("eka")


# --- SPACE 스킬 ---

## 이번 SPACE 스킬이 닿는 거리에 곱하는 값
func reach() -> float:
	return Balance.TRUE_RESTRAINT_REACH if is_true_patience() and restraint >= Balance.TRUE_RESTRAINT_MAX else 1.0


## SPACE 스킬을 쓸 때 쌓아 둔 억누름과 분함을 쓰고, 이번 피해에 곱할 값을 돌려준다.
func spend(is_hit: bool) -> float:
	var mult := 1.0 + restraint * Balance.RESTRAINT_POWER
	restraint = 0
	_restraint_time = 0.0
	if _p.passive("anger") <= 0.0:
		return mult
	if not is_hit:
		anger = mini(anger + 1, Balance.ANGER_MAX)
		return mult
	mult *= 1.0 + anger * _p.passive("anger")
	if anger >= Balance.FURY_ANGER and _fury_wait <= 0.0 and _p.passive("fury") > 0.0:
		fury_left = Balance.FURY_TIME
		_fury_wait = Balance.FURY_WAIT
		_p.stats.always_top = true
		noted.emit("격분")
	anger = 0
	return mult


## SPACE 스킬이 적을 맞혔을 때
func on_space_hit() -> void:
	if _p.passive("blue_star") > 0.0:
		blue_star = mini(blue_star + 1, Balance.BLUE_STAR_MAX)
	if _p.passive("good_deeds") > 0.0:
		_p.heal_all(_p.passive("good_deeds"))
		_p.share_heal(_p.passive("good_deeds"))
	_p.gain_mp(_p.passive("scarecrow"))
	if _p.passive("wolf") > 0.0 and _p.is_low():
		_p.heal(_p.stats.max_hp() * Balance.WOLF_HEAL)


## 스킬을 쓸 때마다 부른다.
func on_skill() -> void:
	if _p.passive("orchestra") <= 0.0:
		return
	movement += 1
	if movement >= Balance.MOVEMENTS:
		movement = 0
		finale.emit()


# --- 맞았을 때 ---

## 보호막에 막혔더라도 맞으면 부른다.
func on_touched(attacker: Enemy) -> void:
	if attacker == null:
		return
	if _p.passive("dont_touch") > 0.0 and attacker.ills.touch_wait <= 0.0:
		attacker.ills.touch_wait = Balance.TOUCH_WAIT
		touched.emit(attacker)
	if _p.passive("old_lady") > 0.0 and not _old_lady_used:
		_old_lady_used = true
		attacker.stun(Balance.OLD_LADY_STUN_BOSS if attacker.is_boss else Balance.OLD_LADY_STUN)


## 체력이 줄었을 때
func on_hurt() -> void:
	if _p.passive("anger") > 0.0:
		anger = mini(anger + 1, Balance.ANGER_MAX)
	blue_star = 0
	add_revenge()
	if _p.inventory.effect("grudge") > 0.0:
		grudge = mini(grudge + 1, Balance.GRUDGE_MAX)
		_grudge_left = Balance.GRUDGE_TIME


func add_revenge() -> void:
	if _p.passive("revenge") > 0.0:
		revenge = mini(revenge + 1, Balance.REVENGE_MAX)


## 다인전: 같은 팀 사람이 맞았다. 내가 맞을 때보다 적게 쌓인다.
func add_team_revenge() -> void:
	_team_revenge += Balance.TEAM_REVENGE
	if _team_revenge >= 1.0:
		_team_revenge -= 1.0
		add_revenge()


## 절망의 기사: 보호막이 막아 준 피해
func block(amount: float) -> float:
	if despair_shield <= 0.0:
		return 0.0
	var blocked := minf(despair_shield, amount)
	despair_shield -= blocked
	if despair_shield <= 0.0:
		despaired = true
		noted.emit("절망")
	return blocked


## 흑조의 꿈: 이번 피해를 돌려주는지
func swan_blocks() -> bool:
	return _p.passive("black_swan") > 0.0 and randi_range(1, Balance.SWAN_SIDES) == 1


## 죽을 피해를 막았으면 true
func cheat_death() -> bool:
	if eggs > 0:
		eggs -= 1
		_p.hp = 1.0
		untouchable = Balance.EGG_TIME
		noted.emit("깨져가는 알 %d" % eggs)
		return true
	if pill_ready and _p.facing_queen and all_together():
		pill_ready = false
		_p.hp = _p.stats.max_hp()
		_p.mp = _p.stats.max_mp()
		noted.emit("K사 특제 두통약")
		return true
	return false


## 웃는 시체들의 산: 체력이 절반 아래로 내려간 순간
func on_low() -> void:
	if _p.passive("corpses") > 0.0 and not _corpse_used and corpses >= Balance.CORPSE_STEP:
		_corpse_used = true
		corpses -= Balance.CORPSE_STEP
		_p.heal(_p.stats.max_hp() * Balance.CORPSE_HEAL)
		noted.emit("웃는 시체들의 산")


## 흐트러지는 순간. 티켓은 봉인되지 않는다.
func on_stagger() -> void:
	var has_train := _p.techs.passive("train") > 0.0
	var ticket_item := _p.inventory.effect("ticket")
	if ticket_item > 0.0:
		_p.heal(_p.stats.max_hp() * ticket_item * (2.0 if has_train else 1.0))
	if not has_train or tickets == 0:
		return
	var ratio := Balance.TICKET_HEAL if tickets <= 2 else Balance.TICKET_BIG_HEAL
	_p.heal(_p.stats.max_hp() * ratio)
	if tickets > 2:
		_p.restore_mp(ratio)
	noted.emit("티켓 %d장" % tickets)
	var spent := tickets
	tickets = 0
	if _p.hero.costume == SkinMoves.RIDER:
		_p.hero.act(SkinMoves.RIDE)
	if _p.inventory.effect("rail") > 0.0:
		departed.emit(spent)


func on_stagger_end() -> void:
	if _p.techs.passive("black_army") > 0.0:
		black_heart_left = Balance.BLACK_HEART_TIME
		noted.emit("검게 물든 마음")


func on_kill() -> void:
	if _p.techs.passive("corpses") > 0.0:
		corpses = mini(corpses + 1, Balance.CORPSE_MAX)
