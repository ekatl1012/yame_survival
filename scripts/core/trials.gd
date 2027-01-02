class_name Trials
## 메뉴의 [ 시련 ]. 한 번이라도 쓰러뜨린 보스의 시련만 열린다. 아홉 웨이브 동안 그 테마의 몹과 싸우고,
## LAST 웨이브에서 훨씬 강해진 보스를 쓰러뜨리면 보상을 얻는다. 보상은 깰 때마다 쌓이고 죽어도 남는다.

const LAST := 10

## 시련의 보스가 얼마나 강한지. LIST에 boss가 있으면 그것을 쓴다.
## tempo는 예고에서 공격까지 걸리는 시간, interval은 기술과 기술 사이 간격의 배수. hurry는 정해진 때마다 쓰는 기믹이 돌아오는 빠르기,
## chain은 쉬기 전에 이어 쓰는 기술의 최대 수
const BOSS := {"hp": 3.0, "damage": 2.0, "tempo": 0.62, "interval": 0.55, "hurry": 1.5, "chain": 3}
## 둘이 함께 싸우는 피스 사무소와 테라기담 1의 보스, 그리고 퀸. 체력과 피해는 그대로 두고, 예고를 보고 피할 틈을 준다.
const BOSS_FAIR := {"hp": 3.0, "damage": 2.0, "tempo": 1.15, "interval": 0.8, "hurry": 1.1, "chain": 1}
const HIDDEN_CHANCE := 0.05 ## 보통 플레이의 보스전마다 시련에 도전할지 묻는 확률
const DICE_CHANCE := 0.1 ## YAME DICE 하나마다 그 확률에 더하는 값
const DICE_MOST := 9 ## 보스전 하나에 쓸 수 있는 YAME DICE
const SMALL_DIE := 20 ## 우정의 시련: 눈이 이보다 적은 주사위는 최솟값이 덜 오른다.
const CHAIN_WAIT := 0.15 ## 기술을 이어서 쓸 때의 틈(초)

## 깬 시련은 더 어려운 단계가 열린다. 한 단계를 깨면 다음 단계에 도전할 수 있고, n단계는 n번 깬 것으로 친다.
## BOSS와 MOBS에 더 곱하는 값. tempo는 예고의 길이
const TIERS := 3
const TIER := {"hp": [1.0, 1.5, 2.2], "damage": [1.0, 1.25, 1.5], "tempo": [1.0, 0.9, 0.8]}

## 시련의 몹이 얼마나 강한지. haste는 움직이고 공격하는 빠르기. LIST에 mobs가 있으면 그것을 쓴다.
## 맨몸으로 시작하므로 WAVE 1에는 늘어나는 몫의 MOB_START만큼만 강하고, MOB_FULL 웨이브부터 모두 강하다.
const MOBS := {"hp": 3.0, "damage": 2.0, "haste": 1.4}
const MOB_START := 0.3
const MOB_FULL := 8

## amount는 한 번 깰 때마다 쌓이는 값. gain은 grade_등급(확률 %p), 스탯(투자할 수 있는 최대치), damage_low와 other_low(주사위의 가장 작은 눈), fate(운명점을 하나 더 얻을 확률 %), composure(흐트러진 동안 줄어드는 피해 %). healthy(체력이 절반 이상인 적에게 늘어나는 피해 %), rude(체력이 절반 이하인 적에게 늘어나는 피해 %), haughty(내 체력이 절반 이상일 때 늘어나는 피해 %), cooldown(숙련으로 줄일 수 있는 쿨타임의 한계 %). max는 쌓이는 값의 한도.
## regen은 1초마다 저절로 회복하는 최대 체력(%), mending은 받는 회복이 늘어나는 비율(%), mp_cost는 줄어드는 MP 소모량(%), xp는 늘어나는 경험치(%), twice는 내 공격이 한 번 더 맞을 확률(%), boss_power는 보스에게 늘어나는 피해(%). dodge는 따로 굴려 공격을 피할 확률(%). chase는 적을 처치할 때마다 겹치는 피해의 한도(%). calm은 흐트러지는 시간이 줄어드는 비율(%). reach는 늘어나는 공격 범위(%). pace는 늘어나는 이동속도(%). grudge_hit은 피해를 받은 뒤 5초 동안 늘어나는 피해(%). favor는 여신의 축복의 세기(Favor가 깬 횟수를 직접 읽는다). then이 있으면 max까지 쌓은 다음부터 그것이 대신 쌓인다
const LIST: Array[Dictionary] = [
	{"id": "forgive", "name": "용서의 시련", "theme": "office", "bosses": "eka+ieum", "boss": BOSS_FAIR, "gain": "grade_4", "amount": 0.1, "text": "전설 등급 아이템\n등장 확률 +%s%%"},
	{"id": "awaken", "name": "각성의 시련", "theme": "office", "bosses": "jogam+yami", "boss": BOSS_FAIR, "gain": "grade_5", "amount": 0.01, "text": "특이 등급 아이템\n등장 확률 +%s%%"},
	{"id": "bond", "name": "인연의 시련", "theme": "office", "bosses": "argia+gayeomae", "boss": BOSS_FAIR, "gain": "grade_3", "amount": 1.0, "text": "신화 등급 아이템\n등장 확률 +%s%%"},
	{"id": "freedom", "name": "자유의 시련", "theme": "chess", "bosses": "queen", "boss": BOSS_FAIR, "mobs": {"hp": 3.75, "damage": 2.4, "haste": 1.55}, "gain": "agi", "amount": 5.0, "text": "민첩 최대치 +%s"},
	{"id": "worth", "name": "자격의 시련", "theme": "terra", "bosses": "ruhen+arganess", "boss": BOSS_FAIR, "gain": "damage_low", "amount": 5.0, "text": "내 피해 주사위의\n최솟값 +%s"},
	{"id": "friend", "name": "우정의 시련", "theme": "terra", "bosses": "tanu+taesun", "boss": BOSS_FAIR, "gain": "other_low", "amount": 5.0, "text": "피해 외의 내 주사위\n최솟값 +%s (20면)"},
	{"id": "study", "name": "탐구의 시련", "theme": "terra", "bosses": "yukino+trent", "boss": BOSS_FAIR, "gain": "mag", "amount": 5.0, "text": "마력 최대치 +%s"},
	{"id": "learn", "name": "배움의 시련", "theme": "china", "bosses": "unru", "boss": {"hp": 2.0, "damage": 1.5, "tempo": 0.7, "interval": 0.7, "hurry": 1.3, "chain": 2}, "mobs": {"hp": 2.0, "damage": 1.5, "haste": 1.25}, "gain": "pro", "amount": 5.0, "text": "숙련 최대치 +%s"},
	{"id": "story", "name": "이야기의 시련", "theme": "taedok", "bosses": "damyeon", "boss": {"hp": 2.6, "damage": 1.5, "tempo": 0.75, "interval": 0.7, "hurry": 1.3, "chain": 2}, "gain": "fate", "amount": 1.0, "text": "운명점 1개 추가\n획득 확률 +%s%%"},
	{"id": "fear", "name": "공포의 시련", "theme": "taedok", "bosses": "pilhyeon", "boss": {"hp": 2.8, "damage": 1.7, "tempo": 0.68, "interval": 0.55, "hurry": 1.5, "chain": 3}, "gain": "healthy", "amount": 1.0, "text": "체력 50%% 이상인\n적에게 피해 +%s%%"},
	{"id": "love", "name": "사랑의 시련", "theme": "taedok", "bosses": "seolui+seonghyeon", "boss": {"hp": 2.8, "damage": 1.9, "tempo": 0.66, "interval": 0.6, "hurry": 1.5, "chain": 3}, "gain": "vit", "amount": 5.0, "text": "체력 스탯\n최대치 +%s"},
	{"id": "scruple", "name": "양심의 시련", "theme": "taedok", "bosses": "jinyeong", "boss": {"hp": 2.8, "damage": 1.8, "tempo": 0.7, "interval": 0.6, "hurry": 1.3, "chain": 2}, "gain": "xp", "amount": 1.0, "max": 25.0, "text": "얻는 경험치\n+%s%%"},
	{"id": "slaughter", "name": "멸살의 시련", "theme": "taedok", "bosses": "yehyeon", "boss": {"hp": 2.8, "damage": 1.8, "tempo": 0.7, "interval": 0.6, "hurry": 1.3, "chain": 2}, "gain": "boss_power", "amount": 1.0, "max": 25.0, "text": "보스에게 주는 피해\n+%s%%"},
	{"id": "dream", "name": "꿈의 시련", "theme": "nahia", "bosses": "taehyeon", "boss": {"hp": 2.7, "damage": 1.8, "tempo": 0.66, "interval": 0.55, "hurry": 1.5, "chain": 3}, "gain": "str", "amount": 5.0, "text": "근력 스탯\n최대치 +%s"},
	{"id": "reason", "name": "합리의 시련", "theme": "nahia", "bosses": "rin", "boss": {"hp": 3.6, "damage": 2.4, "tempo": 0.58, "interval": 0.48, "hurry": 1.5, "chain": 4}, "mobs": {"hp": 3.5, "damage": 2.3, "haste": 1.5}, "gain": "cooldown", "amount": 1.0, "max": 25.0, "text": "스킬 쿨타임 감소율\n최대치 +%s%%"},
	{"id": "scorn", "name": "멸시의 시련", "theme": "nahia", "bosses": "rei", "boss": {"hp": 2.8, "damage": 1.8, "tempo": 0.7, "interval": 0.55, "hurry": 1.5, "chain": 3}, "gain": "haughty", "amount": 1.0, "max": 25.0, "text": "체력 50%% 이상일 때\n주는 피해 +%s%%"},
	{"id": "salvation", "name": "구원의 시련", "theme": "nahia", "bosses": "vector+dabi", "boss": {"hp": 3.0, "damage": 2.0, "tempo": 0.72, "interval": 0.5, "hurry": 1.5, "chain": 3}, "gain": "chase", "amount": Balance.SALVATION_STEP, "max": Balance.SALVATION_MAX, "text": "처치마다 피해 +1%%\n10초간 최대 +%s%%"},
	{"id": "doubt", "name": "불신의 시련", "theme": "web", "bosses": "ruen", "boss": {"hp": 3.6, "damage": 1.7, "tempo": 0.68, "interval": 0.5, "hurry": 1.5, "chain": 3}, "gain": "composure", "amount": 2.0, "max": 50.0, "text": "흐트러진 동안\n받는 피해 -%s%%"},
	{"id": "rude", "name": "무례의 시련", "theme": "web", "bosses": "valentina", "boss": {"hp": 3.4, "damage": 1.7, "tempo": 0.75, "interval": 0.55, "hurry": 1.0, "chain": 2}, "gain": "rude", "amount": 1.0, "text": "체력 50%% 이하인\n적에게 피해 +%s%%"},
	{"id": "unjust", "name": "불의의 시련", "theme": "web", "bosses": "matthias", "boss": {"hp": 2.6, "damage": 1.6, "tempo": 0.75, "interval": 0.6, "hurry": 1.0, "chain": 2}, "gain": "grudge_hit", "amount": 1.0, "max": 100.0, "text": "맞은 뒤 5초 동안\n가하는 피해 +%s%%"},
	{"id": "overcome", "name": "극복의 시련", "theme": "garden", "bosses": "werna+ceres", "boss": {"hp": 3.0, "damage": 2.0, "tempo": 0.72, "interval": 0.5, "hurry": 1.5, "chain": 3}, "gain": "regen", "amount": 0.5, "max": 2.0, "text": "1초마다 최대 체력의\n%s%% 자연 회복",
		"then": {"gain": "mending", "amount": 1.0, "max": 25.0, "text": "받는 회복\n+%s%%"}},
	{"id": "hermit", "name": "은둔의 시련", "theme": "garden", "bosses": "mable", "boss": {"hp": 2.8, "damage": 1.8, "tempo": 0.7, "interval": 0.6, "hurry": 1.3, "chain": 2}, "gain": "dodge", "amount": 0.5, "max": 10.0, "text": "공격을 저절로\n피할 확률 +%s%%"},
	{"id": "liberation", "name": "해방의 시련", "theme": "garden", "bosses": "sila", "boss": {"hp": 2.8, "damage": 1.8, "tempo": 0.7, "interval": 0.6, "hurry": 1.3, "chain": 2}, "gain": "reach", "amount": 1.0, "max": 20.0, "text": "공격 범위\n+%s%%"},
	{"id": "void", "name": "공허의 시련", "theme": "holy_land", "bosses": "luna", "boss": {"hp": 3.0, "damage": 1.7, "tempo": 0.75, "interval": 0.55, "hurry": 1.0, "chain": 2}, "gain": "mp_cost", "amount": 1.0, "max": 20.0, "text": "MP 소모량\n-%s%%"},
	{"id": "sienaid", "name": "신앙의 시련", "theme": "elvenheim", "bosses": "sienaid+do", "boss": {"hp": 3.0, "damage": 1.7, "tempo": 0.8, "interval": 0.6, "hurry": 1.0, "chain": 2}, "gain": "favor", "amount": 1.0, "max": 20.0, "text": "테크를 모두 열면\n여신의 축복 세기 +%s"},
	{"id": "despair", "name": "절망의 시련", "theme": "elvenheim", "bosses": "siren_yukino", "boss": {"hp": 1.9, "damage": 1.8, "tempo": 0.7, "interval": 0.6, "hurry": 1.3, "chain": 2}, "gain": "calm", "amount": 2.0, "max": 40.0, "text": "흐트러지는 시간\n-%s%%"},
	{"id": "inquiry", "name": "지식의 시련", "theme": "tsa", "bosses": "riche", "boss": {"hp": 2.8, "damage": 1.8, "tempo": 0.7, "interval": 0.6, "hurry": 1.3, "chain": 2}, "gain": "drop", "amount": 0.05, "max": 1.0, "text": "아이템 드랍율\n+%s%%"},
	{"id": "ignorance", "name": "무지의 시련", "theme": "web", "bosses": "callisto", "boss": {"hp": 2.8, "damage": 1.7, "tempo": 0.75, "interval": 0.6, "hurry": 1.0, "chain": 2}, "gain": "ally_power", "amount": 2.0, "max": 50.0, "text": "소환된 아군이\n주는 피해 +%s%%"},
	{"id": "myeongnyang", "name": "명량의 시련", "theme": "taedok", "bosses": "cheonhye", "boss": {"hp": 2.8, "damage": 1.8, "tempo": 0.7, "interval": 0.6, "hurry": 1.3, "chain": 2}, "gain": "space_power", "amount": 1.0, "max": 25.0, "text": "SPACE 스킬 피해\n+%s%%"},
	{"id": "betrayal", "name": "배신의 시련", "theme": "garden", "bosses": "timje", "boss": {"hp": 2.8, "damage": 1.8, "tempo": 0.7, "interval": 0.6, "hurry": 1.3, "chain": 2}, "gain": "twice", "amount": 1.0, "max": 20.0, "text": "내 공격이 한 번 더\n맞을 확률 +%s%%"},
	{"id": "regret", "name": "후회의 시련", "theme": "garden", "bosses": "anastasia", "boss": {"hp": 2.8, "damage": 1.8, "tempo": 0.7, "interval": 0.6, "hurry": 1.3, "chain": 2}, "gain": "far", "amount": 1.0, "max": 20.0, "text": "멀리 있는 적에게\n주는 피해 +%s%%"},
	{"id": "courage", "name": "용기의 시련", "theme": "taedok", "bosses": "yongin", "boss": {"hp": 2.8, "damage": 1.8, "tempo": 0.7, "interval": 0.6, "hurry": 1.3, "chain": 2}, "gain": "yj_courage", "amount": 1.0, "max": 25.0, "text": "내 체력이 50%% 이하일 때\n주는 피해 +%s%%"},
	{"id": "gluttony", "name": "악식의 시련", "theme": "garden", "bosses": "sisya", "boss": {"hp": 2.8, "damage": 1.8, "tempo": 0.7, "interval": 0.6, "hurry": 1.3, "chain": 2}, "gain": "again", "amount": 1.0, "max": 15.0, "text": "Q, E, R 쿨타임이\n바로 돌아올 확률 +%s%%"},
	{"id": "melody", "name": "선율의 시련", "theme": "garden", "bosses": "eloise", "boss": {"hp": 2.8, "damage": 1.8, "tempo": 0.7, "interval": 0.6, "hurry": 1.3, "chain": 2}, "gain": "allied", "amount": 0.25, "max": 5.0, "text": "아군 하나마다\n주는 피해 +%s%%"},
	{"id": "faith", "name": "신념의 시련", "theme": "taedok", "bosses": "shinwoo", "boss": {"hp": 2.8, "damage": 1.8, "tempo": 0.7, "interval": 0.6, "hurry": 1.3, "chain": 2}, "gain": "sw_faith", "amount": 1.0, "max": 25.0, "text": "체력을 잃은 만큼\n주는 피해 최대 +%s%%"},
	{"id": "humanity", "name": "인(仁)의 시련", "theme": "china", "bosses": "jaro+jagong", "boss": {"hp": 2.8, "damage": 1.8, "tempo": 0.7, "interval": 0.6, "hurry": 1.3, "chain": 2}, "gain": "jr_humanity", "amount": 0.1, "max": 2.5, "text": "숙련 10마다\n스킬 피해 +%s%%"},
	{"id": "ruthless", "name": "불인(不仁)의 시련", "theme": "web", "bosses": "yoru", "boss": {"hp": 2.8, "damage": 1.8, "tempo": 0.7, "interval": 0.6, "hurry": 1.3, "chain": 2}, "gain": "yo_ruthless", "amount": 1.0, "max": 25.0, "text": "R 스킬\n피해 +%s%%"},
	{"id": "family", "name": "가족의 시련", "theme": "tsa", "bosses": "remiel", "boss": {"hp": 2.8, "damage": 1.8, "tempo": 0.7, "interval": 0.6, "hurry": 1.3, "chain": 2}, "gain": "pace", "amount": 1.0, "max": 20.0, "text": "이동속도\n+%s%%"},
]


static var tier := 1 ## 메뉴나 방에서 고른 시련의 단계. 보스전에서 뜬 시련에는 듣지 않으므로 level()로 읽는다.


static func level() -> int:
	return tier if Waves.trial != "" else 1


static func title(trial: Dictionary, at := level()) -> String:
	return trial.name if at <= 1 else "%s %d단계" % [trial.name, at]


static func find(id: String) -> Dictionary:
	for trial in LIST:
		if trial.id == id:
			return trial
	return {}


## YAME DICE를 dice개 썼을 때 보스전에서 시련에 도전할지 물을 확률
static func hidden_chance(dice := 0) -> float:
	return HIDDEN_CHANCE + DICE_CHANCE * dice


## 지금 시련의 난이도로 싸우는지. 메뉴에서 고른 시련이거나 보스전에서 받아들인 시련이다.
static func active() -> String:
	return Waves.trial if Waves.trial != "" else Waves.hidden


## 보스전에서 이 보스의 시련에 도전할지 물을 수 있으면 그 시련의 id. 줄 만한 아이템이 없는 테마에서는 묻지 않는다.
static func hidden_for(theme: String, bosses: String) -> String:
	if Items.hidden_grades(theme).is_empty():
		return ""
	for trial in LIST:
		if trial.bosses == bosses:
			return trial.id
	return ""


## 지금 시련의 보스에 곱하는 값(BOSS)
static func boss(key: String) -> float:
	return _for_party(key, find(active()).get("boss", BOSS)[key]) * _harder(key)


static func _harder(key: String) -> float:
	return TIER[key][level() - 1] if TIER.has(key) else 1.0


## 다인전에서는 함께하는 사람이 늘수록 시련이 더 어려워진다.
static func _for_party(key: String, value: float) -> float:
	var more := Party.now.extra() if Party.is_on() else 0
	if more <= 0:
		return value
	if key == "damage":
		return value * (1.0 + Balance.PARTY_TRIAL_MORE.damage * Party.now.extra_harm())
	if key == "chain":
		return value + more / Balance.PARTY_TRIAL_CHAIN
	if Balance.PARTY_TRIAL_LESS.has(key):
		return maxf(value * (1.0 - Balance.PARTY_TRIAL_LESS[key] * more), minf(value, Balance.PARTY_TRIAL_LEAST[key]))
	return value * (1.0 + Balance.PARTY_TRIAL_MORE.get(key, 0.0) * more)


## 몹 하나를 시련에 맞게 강하게 한다.
static func toughen(enemy: Enemy, wave: int) -> void:
	var mobs: Dictionary = find(active()).get("mobs", MOBS)
	var part := lerpf(MOB_START, 1.0, clampf((wave - 1.0) / (MOB_FULL - 1.0), 0.0, 1.0))
	var haste := lerpf(1.0, mobs.haste, part)
	enemy.max_hp *= lerpf(1.0, mobs.hp, part) * _harder("hp")
	enemy.hp = enemy.max_hp
	enemy.damage *= lerpf(1.0, mobs.damage, part) * _harder("damage")
	if Party.is_on():
		enemy.damage *= 1.0 + Balance.PARTY_TRIAL_MOBS.damage * Party.now.extra_harm() * part
		haste *= 1.0 + Balance.PARTY_TRIAL_MOBS.haste * Party.now.extra() * part
	enemy.speed *= haste
	enemy.haste = haste


## at단계에 도전할 수 있는지
static func is_open(trial: Dictionary, at := 1) -> bool:
	return SaveData.trial_tier(trial.id) >= at - 1 and Array(trial.bosses.split("+")).all(func(boss): return SaveData.wins(boss) > 0)


static var _sums := {} ## 지금까지 깬 시련으로 쌓인 값. gain -> 합
static var _summed := -1 ## _sums를 셀 때의 깬 횟수들(SaveData.trials)의 해시


## 지금까지 깬 시련으로 쌓인 값. 한 프레임에도 수십 번 부르므로, 깬 횟수가 바뀔 때만 다시 센다.
static func bonus(gain: String) -> float:
	var now := SaveData.trials.hash()
	if now != _summed:
		_summed = now
		_sums.clear()
		for trial in LIST:
			for stage in _stages(trial, SaveData.trial_clears(trial.id)):
				_sums[stage.gain] = _sums.get(stage.gain, 0.0) + stage.total
	return _sums.get(gain, 0.0)


## times번 깼을 때 단계마다 쌓인 값 {gain, text, total}. then이 없는 시련은 단계가 하나다.
static func _stages(trial: Dictionary, times: int) -> Array[Dictionary]:
	var stages: Array[Dictionary] = []
	var stage := trial
	while not stage.is_empty():
		stages.append({"gain": stage.gain, "text": stage.text, "total": _total(stage, maxi(times, 0))})
		stage = stage.get("then", {})
		if not stage.is_empty():
			times -= ceili(trial.max / trial.amount)
	return stages


## times번 깼을 때의 보상을 적은 글. 두 줄로 나뉘어 있다.
## 단계가 있는 시련에서 times가 0이면 다음에 깰 때, 1이면 방금 깨서 얻는 것을 지금 단계에 맞게 적는다.
static func reward_text(trial: Dictionary, times := 0) -> String:
	if not trial.has("then"):
		return _fill(trial.text, _total(trial, maxi(times, 1)))
	if times > 1:
		var texts := _stages(trial, times).filter(func(stage): return stage.total > 0.0).map(func(stage): return _fill(stage.text, stage.total))
		return ", ".join(texts)
	var clears := maxi(SaveData.trial_clears(trial.id) + 1 - times, 1)
	var before := _stages(trial, clears - 1)
	var after := _stages(trial, clears)
	for i in after.size():
		var gained: float = after[i].total - before[i].total
		if gained > 0.0 or i == after.size() - 1: # 끝까지 쌓았으면 +0%로 적힌다.
			return _fill(after[i].text, gained)
	return ""


static func _fill(text: String, amount: float) -> String:
	return text % str(snappedf(amount, 0.01)).trim_suffix(".0")


## times번 깼을 때 쌓이는 값. max가 적힌 시련은 거기서 멈춘다.
static func _total(trial: Dictionary, times: int) -> float:
	return minf(trial.amount * times, trial.get("max", INF))


## 보상이 더 쌓이지 않게 되는 횟수. 한도가 없으면 0
static func most_times(trial: Dictionary) -> int:
	var times := 0
	var stage := trial
	while not stage.is_empty():
		if not stage.has("max"):
			return 0
		times += ceili(stage.max / stage.amount)
		stage = stage.get("then", {})
	return times


static func most_text(trial: Dictionary) -> String:
	var most := most_times(trial)
	return "최대 %d" % most if most > 0 else "무제한"


## 최솟값이 오른 주사위의 가장 작은 눈. 가장 큰 눈보다는 늘 작다.
static func low_face(raised: int, sides: int) -> int:
	return clampi(1 + raised, 1, maxi(sides - 1, 1))


## 운명점을 times번 얻을 때 더 얻는 운명점. 한 번에 하나씩, 확률이 100%를 넘으면 넘은 만큼 하나를 더 노린다.
static func extra_fate(times := 1) -> int:
	var chance := bonus("fate") / 100.0
	var extra := 0
	for i in times:
		extra += int(chance + randf())
	return extra


## 피해 외의 내 주사위. 눈이 SMALL_DIE보다 적으면 그 비율만큼만 오른다. 한 번 깬 것으로 가장 큰 눈만 나오지 않게 한다.
static func other_low(sides: int) -> int:
	return low_face(int(bonus("other_low") * minf(sides / float(SMALL_DIE), 1.0)), sides)
