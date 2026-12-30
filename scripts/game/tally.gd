class_name Tally
extends RefCounted
## 한 판에서 스킬마다 준 피해와, 마지막에 맞은 공격을 적는다. 회복한 양은 Player.healed에 쌓인다.

const OTHER := "그 밖의 효과" ## 무엇으로 준 피해인지 모를 때
const ILL := "상태 이상"
const NO_FOE := "출혈이나 바닥처럼 이어지는 피해" ## 때린 이가 없을 때
const TOLD_TIME := 4.0 ## 보스가 기술의 이름을 띄운 뒤 이만큼(초)까지는 그 기술을 쓰는 중으로 본다.
const SHOWN := 8 ## 프로필에 적는 스킬의 수

var dealt := {} ## 이름 -> 준 피해
var last := {} ## 마지막에 맞은 공격 {foe, amount, skill}
var source := "" ## 지금 때리고 있는 것의 이름. 비어 있으면 casting을 쓴다.
var casting := "" ## 지금 쓰는 중인 스킬의 이름

var _told := {} ## 보스의 kind_id -> [띄운 기술의 이름, 띄운 때]


## 스킬이나 SPACE 공격의 이름. 모르면 빈 글
static func title_of(skill: String) -> String:
	return str(Techs.SKILLS.get(skill, Techs.STRIKES.get(skill, {})).get("name", ""))


func add(amount: float, striker: Fighter) -> void:
	if amount <= 0.0 or not is_finite(amount):
		return
	var name: String = striker.title if striker is Summon else source if source else casting if casting else OTHER
	dealt[name] = dealt.get(name, 0.0) + amount


func total() -> float:
	return dealt.values().reduce(func(sum, amount): return sum + amount, 0.0)


# --- 맞은 것 ---

## 보스가 머리 위에 글자를 띄웠다. 도감에 적힌 기술의 이름일 때만 적어 둔다.
func hear(boss: Enemy, text: String, now: float) -> void:
	for page: Dictionary in Codex.BOSSES:
		if page.id == boss.kind_id and page.notes.any(func(note): return note[0] == text):
			_told[boss.kind_id] = [text, now]


func be_hurt(amount: float, foe: Enemy, now: float) -> void:
	last = {"foe": NO_FOE, "amount": amount, "skill": ""}
	if not is_instance_valid(foe):
		return
	last.foe = name_of(foe)
	var told: Array = _told.get(foe.kind_id, ["", -INF]) if foe.is_boss else ["", -INF]
	if now - told[1] <= TOLD_TIME:
		last.skill = told[0]


## 적의 이름. 도감에 적힌 대로
static func name_of(foe: Enemy) -> String:
	if foe is Rival:
		var remote: Fighter = (foe as Rival).remote
		if remote is RemoteAlly:
			return "%s 님의 아군" % Party.now.title(remote.owner_id())
		return Party.now.title((remote as RemotePlayer).id)
	if foe is Boss:
		return (foe as Boss).title
	var master: Variant = foe.get("master") # 보스가 불러낸 분신
	if is_instance_valid(master) and master is Boss:
		return master.title
	var id := "%s_%s" % [foe.look, foe.kind_id] if foe is NahiaMob else foe.kind_id.trim_suffix("_hatched")
	if foe is Seaborn:
		id = (foe as Seaborn).family
	for page: Dictionary in Codex.MOBS:
		if page.id == id:
			return page.name
	return "몹"


# --- 남기기 ---

func save() -> Dictionary:
	return {"dealt": dealt.duplicate(), "last": last.duplicate()}


func restore(data: Dictionary) -> void:
	dealt = data.get("dealt", {}).duplicate()
	last = data.get("last", {}).duplicate()


## 많이 준 것부터 [이름, 피해, 전체에서의 비율]
static func ranked(dealt: Dictionary) -> Array:
	var sum: float = dealt.values().reduce(func(all, amount): return all + float(amount), 0.0)
	var list := dealt.keys().map(func(name): return [str(name), float(dealt[name]), float(dealt[name]) / maxf(sum, 0.001)])
	list.sort_custom(func(a, b): return a[1] > b[1])
	return list


## 큰 수의 단위. 앞의 것의 만 배씩 커진다.
const UNITS: Array[String] = ["만", "억", "조", "경", "해", "자", "양", "구", "간", "정", "재", "극", "항하사", "아승기", "나유타", "불가사의", "무량대수"]


## 큰 수는 만, 억, 조, 경처럼 단위를 붙여 줄인다. from보다 작으면 그대로 적는다.
static func short(amount: float, from := 1e5) -> String:
	if is_nan(amount):
		return "0"
	if amount < from:
		return str(roundi(amount))
	if is_inf(amount):
		return "무한"
	var at := -1
	while amount >= 9999.5 and at < UNITS.size() - 1: # 9999.5부터는 반올림하면 다음 단위가 된다.
		amount /= 1e4
		at += 1
	if amount >= 9999.5: # 무량대수로도 모자라면 자릿수로
		var zeros := floori(log(amount / 9.95) / log(10.0)) + 1 # 9.95부터는 반올림하면 한 자리가 는다.
		return "%.1fe%d" % [amount / pow(10.0, zeros), zeros + 68]
	return ("%.1f%s" if amount < 999.95 else "%.0f%s") % [amount, UNITS[at]] # 네 자리면 소수점을 떼어 짧게
