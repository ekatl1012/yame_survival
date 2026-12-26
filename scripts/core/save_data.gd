extends Node
## 외형과 저장한 캐릭터 프로필을 파일로 보관하고, 조작 키를 등록한다. (자동 로드)

const PATH := "user://save.json"
const DEV_PATH := "user://dev.json" ## 개발자 모드의 기록. 원래 기록은 건드리지 않는다.
const DEV_KEY := "5104faf5721a6b9ce0bbe5833c2c3a9bb0c91eb533bcc4dbb448fbef3e9b7d71"
const DEV_SALT := "yame-campfire"
const DEV_ROUNDS := 30000
const DEV_DICE := 99 ## 개발자 모드에서 켤 때마다 채워 주는 YAME DICE
const PALETTES := {
	"hair": ["2b2530", "6b3f2a", "a8683a", "e0b060", "f1e3c0", "b8bcc8", "b23a3a", "e07a9a", "7a4fa8", "3f6fc0", "3f9a8a", "6fa04a"],
	"skin": ["fbe3cf", "f2c9a1", "e0ac7e", "c98f62", "a56c45", "7d4e33", "5a3627", "d9c0c8", "b7cbb0", "a9bfe0", "c7b0de", "9a9aa6"],
	"eyes": ["3a2a24", "8a5230", "c98a2a", "e8c840", "4f9a4a", "2f9a90", "3f7fd0", "2f4fa0", "8a55c0", "d0588a", "c83a3a", "8f95a3"],
}
const DYES := ["3a3a48", "6a4634", "a88a62", "efe4cc", "c43f3f", "d98a3a", "e08aa0", "5a4590", "2f3f6a", "4a6fa8", "3f7f78", "5f8a4a"] ## 옷 색
const DEFAULT_LOOK := {
	"hair": "6b3f2a", "skin": "f2c9a1", "eyes": "3f7fd0", "eyes2": "c98a2a", "dye": "",
	"hair_style": Styles.BASIC, "eye_style": Styles.BASIC, "outfit": Styles.BASIC, "body": Styles.BASIC,
} ## 색(eyes2는 오드아이의 다른 쪽, dye는 옷 색이고 비면 옷마다 본래의 색)과 종류(Styles.LIST)
const NICKNAME_LENGTH := 8
const KEYS := {
	"move_up": [KEY_W, KEY_UP],
	"move_down": [KEY_S, KEY_DOWN],
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"skill_q": [KEY_Q],
	"skill_e": [KEY_E],
	"skill_r": [KEY_R],
	"attack": [KEY_SPACE],
	"item_skill": [KEY_F],
	"profile": [KEY_C, KEY_I, KEY_TAB],
	"table": [KEY_T],
	"pause": [KEY_ESCAPE],
}

var is_dev := false ## 개발자 모드. 게임을 끄면 풀린다.
var look: Dictionary = DEFAULT_LOOK.duplicate()
var records: Array = []
var nickname := ""
var skins: Array[String] = [] ## 얻은 스킨(Skins.LIST). 죽어도 남는다. 입은 스킨은 look.costume
var styles: Array[String] = [] ## YAME DICE로 연 머리, 눈, 옷. "갈래/이름". 죽어도 남는다.
var met := {"mob": [], "boss": [], "item": [], "ill": []} ## 도감의 갈래 -> 마주한 것들의 이름. 죽어도 남는다.
var trials := {} ## 시련의 이름 -> 깬 횟수. 그 보상도 죽어도 남는다.
var yame_dice := 0 ## 가진 YAME DICE. 카드를 다시 굴리거나, 테마를 고르거나, 히든 시련의 확률을 높이거나, 커스터마이징이나 저장 칸을 열 때 쓴다. 죽어도 남는다.
var save_slots := RunSave.SLOTS ## 보통 플레이의 저장 칸 수. 죽어도 남는다.
var best_wave := 0 ## 시련이 아닌 판에서 도달한 가장 높은 웨이브. 죽어도 남는다.
var defeated := {} ## 보스의 이름 -> 쓰러뜨린 횟수. 죽어도 남아 도감을 채운다.


func _ready() -> void:
	for action in KEYS:
		InputMap.add_action(action)
		for key in KEYS[action]:
			InputMap.action_add_event(action, _key(key))
	# 공격 키(space)를 연타하다가 메뉴 버튼이 눌리지 않도록 확인 키는 Enter만 쓴다.
	InputMap.action_erase_events("ui_accept")
	InputMap.action_add_event("ui_accept", _key(KEY_ENTER))
	InputMap.action_add_event("ui_accept", _key(KEY_KP_ENTER))
	load_file()


## 물리 키 위치로 등록해서 한글 입력 상태에서도 조작된다.
func _key(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = code
	return event


func set_look(part: String, color: String) -> void:
	look[part] = color
	save_file()


## 새로 얻었으면 true
func add_skin(id: String) -> bool:
	if id in skins:
		return false
	skins.append(id)
	save_file()
	return true


func has_style(part: String, id: String) -> bool:
	return is_dev or id == Styles.BASIC or part in Styles.FREE or "%s/%s" % [part, id] in styles


## YAME DICE를 내고 머리, 눈, 옷을 연다. 모자라면 false
func buy_style(part: String, id: String) -> bool:
	if has_style(part, id):
		return true
	if yame_dice < Styles.PRICE:
		return false
	styles.append("%s/%s" % [part, id])
	return spend_dice(Styles.PRICE)


## YAME DICE를 내고 저장 칸을 하나 늘린다. 모자라거나 더 늘릴 수 없으면 false
func buy_slot() -> bool:
	if save_slots >= RunSave.SLOTS_MOST or yame_dice < RunSave.SLOT_PRICE:
		return false
	save_slots += 1
	return spend_dice(RunSave.SLOT_PRICE)


## 스킨을 입는다. 빈 문자열이면 기본 모습으로 돌아간다.
func wear(id: String) -> void:
	look.costume = id
	save_file()


func set_nickname(text: String) -> void:
	nickname = text.strip_edges()
	save_file()


## 소환한 아군의 이름. 닉네임을 정하지 않았으면 무기 이름만 쓴다.
func ally_name(weapon: String) -> String:
	return weapon if nickname.is_empty() else "%s/%s" % [nickname, weapon]


## 저장에 성공하면 true. 실패하면 목록에도 남기지 않는다.
func add_record(record: Dictionary) -> bool:
	records.push_front(record)
	if save_file():
		return true
	records.pop_front()
	return false


## 마주친 것을 도감에 적는다.
func meet(chapter: String, id: String) -> void:
	if not has_met(chapter, id):
		met[chapter].append(id)
		save_file()


func has_met(chapter: String, id: String) -> bool:
	return id in met[chapter]


## 도달한 웨이브를 적는다. 더 높을 때만 바뀐다.
func reach_wave(wave: int) -> void:
	if wave > best_wave:
		best_wave = wave
		save_file()


## 최고 웨이브를 적기 전에 남긴 전적과 저장한 판에서 가장 높은 웨이브를 찾는다.
func _best_before() -> int:
	var best := 0
	for record: Dictionary in records:
		if str(record.get("trial", "")) == "":
			best = maxi(best, int(record.get("wave", 0)))
	for at in range(1, save_slots + 1):
		best = maxi(best, int(RunSave.peek(false, at).get("wave", 0)))
	return best


func add_win(boss: String) -> void:
	defeated[boss] = wins(boss) + 1
	save_file()


func wins(boss: String) -> int:
	return int(defeated.get(boss, 0))


func add_trial(id: String) -> void:
	trials[id] = trial_clears(id) + 1
	add_dice()


func trial_clears(id: String) -> int:
	return int(trials.get(id, 0))


func add_dice() -> void:
	yame_dice += 1
	save_file()


## YAME DICE를 count개 쓴다. 모자라면 false
func spend_dice(count := 1) -> bool:
	if yame_dice < count:
		return false
	yame_dice -= count
	save_file()
	return true


func _path() -> String:
	return DEV_PATH if is_dev else PATH


# --- 개발자 모드 ---

## 비밀번호가 맞으면 개발자 모드를 켠다. 저장소가 공개라 비밀번호는 해시로만 견준다.
func open_dev(password: String) -> bool:
	if hash_key(password) != DEV_KEY:
		return false
	var kept := {"look": look.duplicate(), "nickname": nickname}
	is_dev = true
	_forget()
	look = kept.look
	nickname = kept.nickname
	load_file()
	skins.assign(Skins.LIST.keys())
	for boss: Dictionary in Codex.BOSSES:
		defeated[boss.id] = maxi(wins(boss.id), 1)
		if boss.id not in met.boss:
			met.boss.append(boss.id)
	yame_dice = maxi(yame_dice, DEV_DICE)
	save_file()
	return true


func close_dev() -> void:
	is_dev = false
	_forget()
	load_file()


static func hash_key(password: String) -> String:
	var key := DEV_SALT + password
	for i in DEV_ROUNDS:
		key = (key + DEV_SALT).sha256_text()
	return key


func _forget() -> void:
	look = DEFAULT_LOOK.duplicate()
	nickname = ""
	records = []
	skins.clear()
	styles.clear()
	met = {"mob": [], "boss": [], "item": [], "ill": []}
	trials = {}
	yame_dice = 0
	save_slots = RunSave.SLOTS
	defeated = {}
	best_wave = 0


func save_file() -> bool:
	var file := FileAccess.open(_path(), FileAccess.WRITE)
	if file == null:
		push_error("저장 실패: %s" % error_string(FileAccess.get_open_error()))
		return false
	return file.store_string(JSON.stringify({"nickname": nickname, "look": look, "records": records, "defeated": defeated, "trials": trials, "yame_dice": yame_dice, "save_slots": save_slots, "best_wave": best_wave, "skins": skins, "styles": styles, "met": met}, "\t"))


func load_file() -> void:
	if not FileAccess.file_exists(_path()):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(_path()))
	if not data is Dictionary:
		# 손상된 파일을 덮어쓰지 않도록 따로 남겨 둔다.
		DirAccess.rename_absolute(_path(), _path() + ".broken")
		push_error("저장 파일을 읽을 수 없어 %s.broken으로 옮겼습니다." % _path())
		return
	if data.get("styles") is Array:
		styles.assign(data.styles.filter(func(id): return id is String))
	var saved_look = data.get("look")
	if saved_look is Dictionary:
		for part in DEFAULT_LOOK:
			look[part] = str(saved_look.get(part, DEFAULT_LOOK[part]))
		for part: String in Styles.LIST:
			look[part] = Styles.pick(look, part)
			if not has_style(part, look[part]):
				look[part] = Styles.BASIC
	if data.get("skins") is Array:
		skins.assign(data.skins.filter(func(id): return Skins.LIST.has(id)))
	if saved_look is Dictionary and saved_look.get("costume", "") in skins:
		look.costume = saved_look.costume
	nickname = str(data.get("nickname", "")).left(NICKNAME_LENGTH)
	if data.get("defeated") is Dictionary:
		defeated = data.defeated
	if data.get("trials") is Dictionary:
		trials = data.trials
	if data.get("met") is Dictionary:
		for chapter: String in met:
			if data.met.get(chapter) is Array:
				met[chapter] = data.met[chapter]
	for boss: String in defeated: # 도감을 나누기 전에 쓰러뜨린 보스
		if boss not in met.boss:
			met.boss.append(boss)
	if data.has("yame_dice"):
		yame_dice = maxi(int(data.yame_dice), 0)
	else: # YAME DICE가 생기기 전에 깬 시련도 쳐 준다.
		for id: String in trials:
			yame_dice += trial_clears(id)
	save_slots = clampi(int(data.get("save_slots", RunSave.SLOTS)), RunSave.SLOTS, RunSave.SLOTS_MOST)
	if data.get("records") is Array:
		records = data.records.filter(func(r): return r is Dictionary)
	best_wave = maxi(int(data.best_wave), 0) if data.has("best_wave") else _best_before()
