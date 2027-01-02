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
const RECORD_NAME_LENGTH := 12
const KEYS := { ## 조작마다 처음에 정해진 키. 첫 번째만 바꿀 수 있고, 나머지는 늘 함께 듣는다.
	"move_up": [KEY_W, KEY_UP],
	"move_down": [KEY_S, KEY_DOWN],
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"skill_q": [KEY_Q],
	"skill_e": [KEY_E],
	"skill_r": [KEY_R],
	"attack": [KEY_SPACE],
	"item_skill": [KEY_F],
	"dash": [KEY_SHIFT],
	"profile": [KEY_C, KEY_I],
	"table": [KEY_T],
	"pause": [KEY_ESCAPE],
	"emotes": [KEY_QUOTELEFT],
	"capture": [KEY_TAB],
}
const FIXED_KEYS: Array[String] = ["pause"] ## 바꿀 수 없는 조작
const KEY_LENGTH := 5 ## 키 이름표에 들어가는 글자 수. 이보다 긴 키(음량 조절 등)는 고를 수 없다.
## 다른 데 쓰여서 고를 수 없는 키: 이모지와 카드 고르기(숫자), 확인(Enter), 이동(방향키), 단축키에 섞이는 것
const BARRED_KEYS: Array[int] = [
	KEY_NONE, KEY_UNKNOWN, KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT,
	KEY_CTRL, KEY_ALT, KEY_META, KEY_MENU, KEY_HYPER, KEY_PRINT,
]
const KEY_MARKS := { ## 이름이 길거나 기호인 키를 화면에 적는 글자
	KEY_QUOTELEFT: "`", KEY_MINUS: "-", KEY_EQUAL: "=", KEY_BRACKETLEFT: "[", KEY_BRACKETRIGHT: "]", KEY_BACKSLASH: "\\",
	KEY_SEMICOLON: ";", KEY_APOSTROPHE: "'", KEY_COMMA: ",", KEY_PERIOD: ".", KEY_SLASH: "/", KEY_ESCAPE: "Esc",
	KEY_BACKSPACE: "Back", KEY_CAPSLOCK: "Caps", KEY_INSERT: "Ins", KEY_DELETE: "Del", KEY_PAGEUP: "PgUp", KEY_PAGEDOWN: "PgDn", KEY_SCROLLLOCK: "ScrLk",
	KEY_KP_ADD: "Num+", KEY_KP_SUBTRACT: "Num-", KEY_KP_MULTIPLY: "Num*", KEY_KP_DIVIDE: "Num/", KEY_KP_PERIOD: "Num.",
}
const KEPT_LISTS: Array[String] = ["skins", "styles", "feats", "feat_gifts", "feat_hints", "deeds", "brought"] ## 기록에서 줄어들 일이 없는 목록
const COUNTS: Array[String] = ["defeated", "trials"] ## 이름마다 횟수를 세는 기록
const BESTS: Array[String] = ["best_wave", "best_rush", "mode_best", "trial_tiers", "save_slots"] ## 큰 쪽만 남기는 기록
const KEYCAPS := "keycaps" ## 키 이름을 적은 글자들의 무리
const KEY_WORDS := {"Q": "skill_q", "E": "skill_e", "R": "skill_r", "SPACE": "attack"} ## 별과 아이템의 설명에 적힌 키 -> 조작

var is_dev := false ## 개발자 모드. 게임을 끄면 풀린다.
var look: Dictionary = DEFAULT_LOOK.duplicate()
var records: Array = []
var nickname := ""
var uid := "" ## 다인전에서 저장한 캐릭터의 주인을 알아보는 고유 번호. 처음 쓸 때 만든다. my_uid()로 읽을 것
var skins: Array[String] = [] ## 얻은 스킨(Skins.LIST). 죽어도 남는다. 입은 스킨은 look.costume
var styles: Array[String] = [] ## YAME DICE로 연 머리, 눈, 옷. "갈래/이름". 죽어도 남는다.
var emotes := {} ## YAME DICE로 연 이모지의 칸("9", "0") -> 직접 적은 말. 죽어도 남는다.
var met := {"mob": [], "boss": [], "item": [], "ill": []} ## 도감의 갈래 -> 마주한 것들의 이름. 죽어도 남는다.
var trials := {} ## 시련의 이름 -> 깬 횟수. 그 보상도 죽어도 남는다.
var yame_dice := 0 ## 가진 YAME DICE. 카드를 다시 굴리거나, 테마를 고르거나, 히든 시련의 확률을 높이거나, 커스터마이징이나 저장 칸이나 숨은 업적의 조건을 열 때 쓴다. 죽어도 남는다.
var save_slots := RunSave.SLOTS ## 보통 플레이의 저장 칸 수. 죽어도 남는다.
var mode_best := {} ## 새벽까지(초), 갈림길과 혼자 지키는 모닥불(웨이브)의 최고 기록과, 이긴 횟수(이름_wins). 웨이브 기록과 섞지 않는다.
var best_rush := 0 ## 연속 보스전 한 판에서 쓰러뜨린 가장 많은 보스의 수. 죽어도 남는다.
var best_wave := 0 ## 시련이 아닌 판에서 도달한 가장 높은 웨이브. 죽어도 남는다.
var defeated := {} ## 보스의 이름 -> 쓰러뜨린 횟수. 죽어도 남아 도감을 채운다.
var feats: Array[String] = [] ## 이룬 업적(Feats.LIST). 죽어도 남는다.
var deeds: Array[String] = [] ## 업적에 쓰는, 한 번이라도 해 본 일: guest(손님 부르기), wave_10(WAVE 10 클리어), party(멀티 플레이), dice_low와 dice_high(3연속 최솟값, 최댓값), fell_tree_elf와 fell_tree(세계수 부수기), slay_로 시작하는 것(스킨을 입고 보스 쓰러뜨리기)
var keys := {} ## 조작 -> 고른 물리 키 번호. 0이면 비어 있다. 개발자 모드와 함께 쓴다.
var hides_hp := false ## 지혜의 왕: 적의 체력 숫자를 껐는지
var song_volume := 2 ## 스킨과 보스의 노래 크기(SkinSong.NAMES)
var sfx_volume := 2 ## 효과음 크기(SkinSong.NAMES)
var honor := "" ## 머리 위에 띄울 업적. 띄우지 않으면 빈 문자열
var feat_gifts: Array[String] = [] ## 보상을 받은 업적. 죽어도 남는다.
var star_favs: Array[String] = [] ## TABLE에서 즐겨찾기한 별. 넣은 차례대로
var star_goal := "" ## TABLE에서 목표로 삼은 별
var star_seen := "" ## TABLE에서 마지막에 보던 화면의 별. 첫 화면이면 ""
var feat_hints: Array[String] = [] ## 이루기 전에 YAME DICE로 과제 내용을 연 숨은 업적. 죽어도 남는다.

var boss_times := {} ## 보스의 이름 -> {solo, party} -> 가장 빨리 쓰러뜨린 {time, wave, skin}. 죽어도 남는다.
var auto_extract := -1 ## 이 등급까지의 아이템은 줍자마자 운명점으로 바꾼다. -1이면 하지 않는다.
var trial_tiers := {} ## 시련의 이름 -> 깬 가장 높은 단계. 1단계만 있던 때의 기록은 trials로 안다. 죽어도 남는다.
var brought: Array[String] = [] ## YAME DICE까지 옮겨 온 기록들의 고유 번호. 같은 기록에서 두 번 받지 않는다.

var _toast := FeatToast.new()
var _later_skins: Array = [] ## 이 버전이 모르는 스킨. 더 새로운 버전에서 얻은 것이라 그대로 다시 적는다.
var _seen := PackedByteArray() ## 마지막으로 읽거나 쓴 기록 파일의 내용. 지금 파일이 이것과 다르면 그사이 함께 켜 둔 다른 게임이 적은 것이다.
var _is_unread := false ## 기록 파일이 있는데 아직 열지 못했다. 읽기 전에는 덮어쓰지 않는다.


func _ready() -> void:
	for action in KEYS:
		InputMap.add_action(action)
	# 공격 키(space)를 연타하다가 메뉴 버튼이 눌리지 않도록 확인 키는 Enter만 쓴다.
	InputMap.action_erase_events("ui_accept")
	InputMap.action_add_event("ui_accept", _key(KEY_ENTER))
	InputMap.action_add_event("ui_accept", _key(KEY_KP_ENTER))
	keys = _default_keys()
	load_file()
	_bind_keys()
	add_child(_toast)
	add_child(Sfx.new())
	add_child(GlitchName.new())
	add_child(Songs.new())


## 물리 키 위치로 등록해서 한글 입력 상태에서도 조작된다.
func _key(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = code
	return event


# --- 조작 키 ---

func _default_keys() -> Dictionary:
	var defaults := {}
	for action: String in KEYS:
		if action not in FIXED_KEYS:
			defaults[action] = KEYS[action][0]
	return defaults


## 고른 키를 등록한다. 함께 듣는 키(I)는 다른 조작에 쓰면 뺀다.
func _bind_keys() -> void:
	for action: String in KEYS:
		Input.action_release(action) # 누르고 있던 키의 조작이 바뀌면 눌린 채로 남는다.
		InputMap.action_erase_events(action)
		var codes: Array = [keys.get(action, KEYS[action][0])]
		codes.append_array(KEYS[action].slice(1).filter(func(code): return code not in keys.values()))
		for code: int in codes:
			if code != KEY_NONE:
				InputMap.action_add_event(action, _key(code))
	for cap in get_tree().get_nodes_in_group(KEYCAPS): # 지금 보이는 키 이름표
		cap.text = key_name(cap.get_meta("action"))


static func can_use_key(code: int) -> bool:
	return code not in BARRED_KEYS and not (code >= KEY_0 and code <= KEY_9) and not (code >= KEY_KP_0 and code <= KEY_KP_9) and key_mark(code).length() in range(1, KEY_LENGTH + 1)


## 조작의 키를 바꾼다. 다른 조작이 쓰던 키면 서로 맞바꾸고 그 조작을 돌려준다.
func set_key(action: String, code: int) -> String:
	var other := ""
	for each: String in keys:
		if each != action and keys[each] == code:
			other = each
			keys[each] = keys[action]
	keys[action] = code
	_bind_keys()
	save_file()
	return other


func reset_keys() -> void:
	keys = _default_keys()
	_bind_keys()
	save_file()


## 화면에 적을, 그 조작의 지금 키 이름. "Q", "Space"
func key_name(action: String) -> String:
	var code: int = keys.get(action, KEYS[action][0])
	return "없음" if code == KEY_NONE else key_mark(code)


static func key_mark(code: int) -> String:
	return KEY_MARKS.get(code, OS.get_keycode_string(code))


## 설명 글에 적힌 Q, E, R, SPACE를 지금 키로 바꿔 적는다. "망치.R"이나 "E.G.O."는 그대로 둔다.
func key_text(text: String) -> String:
	if KEY_WORDS.values().all(func(action): return keys[action] == KEYS[action][0]):
		return text
	var pattern := RegEx.create_from_string("(?<![A-Za-z.])(SPACE|Q|E|R)(?![A-Za-z.])")
	var out := ""
	var from := 0
	for found in pattern.search_all(text):
		out += text.substr(from, found.get_start() - from) + key_name(KEY_WORDS[found.get_string()]).to_upper()
		from = found.get_end()
	return out + text.substr(from)


## 저장한 키를 읽는다. 쓸 수 없거나 겹치는 키는 처음 키로 두고, 그것도 다른 데 쓰면 비워 둔다.
func _read_keys(saved: Dictionary) -> void:
	var read := {}
	for action: String in _default_keys():
		var code := int(saved[action]) if saved.get(action) is float else -1
		if code == KEY_NONE or can_use_key(code) and code not in read.values():
			read[action] = code
	for action: String in _default_keys():
		if not read.has(action):
			read[action] = KEYS[action][0] if KEYS[action][0] not in read.values() else KEY_NONE
	keys = read


func set_look(part: String, color: String) -> void:
	look[part] = color
	save_file()


## 새로 얻었으면 true
func add_skin(id: String) -> bool:
	if id in skins or Practice.is_on():
		return false
	skins.append(id)
	save_file()
	check_feats()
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


func has_emote(slot: int) -> bool:
	return is_dev or emotes.has(str(slot))


## YAME DICE를 내고 직접 적는 이모지의 칸을 연다. 모자라면 false
func buy_emote(slot: int) -> bool:
	if has_emote(slot):
		return true
	if yame_dice < Emotes.PRICE:
		return false
	emotes[str(slot)] = ""
	return spend_dice(Emotes.PRICE)


func set_emote(slot: int, text: String) -> void:
	if has_emote(slot):
		emotes[str(slot)] = Emotes.clean(text)
		save_file()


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


func set_song_volume(volume: int) -> void:
	song_volume = volume
	save_file()


func set_sfx_volume(volume: int) -> void:
	sfx_volume = volume
	save_file()


func set_nickname(text: String) -> void:
	nickname = text.strip_edges()
	save_file()
	check_feats()


## 이 기록의 고유 번호. 없으면 만들어 적는다. 인터넷 주소나 컴퓨터와는 상관없는 무작위 글자다.
func my_uid() -> String:
	if uid == "" and _is_unread:
		_read_late()
	if uid == "":
		uid = Crypto.new().generate_random_bytes(12).hex_encode()
		save_file()
	return uid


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


## 저장한 프로필의 이름을 바꾼다. 비우면 이름을 뗀다. 파일에 남기지 못하면 되돌리고 false
func rename_record(index: int, text: String) -> bool:
	var record: Dictionary = records[index]
	var before := str(record.get("name", ""))
	_name_record(record, text.strip_edges().left(RECORD_NAME_LENGTH))
	if save_file():
		return true
	_name_record(record, before)
	return false


func _name_record(record: Dictionary, name: String) -> void:
	if name.is_empty():
		record.erase("name")
	else:
		record.name = name


## 저장한 프로필을 즐겨찾기에 넣거나 뺀다. 파일에 남기지 못하면 되돌리고 false
func favor_record(index: int, on: bool) -> bool:
	var record: Dictionary = records[index]
	var before: Variant = record.get("fav")
	if on:
		record.fav = true
	else:
		record.erase("fav")
	if save_file():
		return true
	if before == null:
		record.erase("fav")
	else:
		record.fav = before
	return false


## 저장한 프로필을 지운다. 최고 웨이브는 따로 적어 두어서 줄지 않는다. 파일에 남기지 못하면 되돌리고 false
func erase_record(index: int) -> bool:
	var record: Dictionary = records.pop_at(index)
	if save_file():
		return true
	records.insert(index, record)
	return false


func has_feat(id: String) -> bool:
	return id in feats


## 처음 해 본 일이면 적는다.
func do_deed(id: String) -> void:
	if id in deeds or not Waves.is_counted() and id != "guest": # 모닥불의 손님은 무엇을 하고 있든 온다.
		return
	deeds.append(id)
	save_file()
	check_feats()


## 새로 이룬 업적을 적고 알린다. 게임을 켤 때처럼 한꺼번에 나올 수 있으면 알리지 않는다. stats, techs: 지금 판의 스탯과 별
func check_feats(is_quiet := false, stats: PlayerStats = null, techs: TechTree = null) -> void:
	if Practice.is_on():
		return
	if not Waves.is_counted():
		return
	for feat: Dictionary in Feats.LIST:
		if has_feat(feat.id) or not (Feats.is_met(feat) or stats and Feats.has_stats(feat, stats) or techs and Feats.has_stars(feat, techs) or is_quiet and Feats.has_old_stars(feat)):
			continue
		feats.append(feat.id)
		save_file()
		if not is_quiet:
			_toast.push(feat)


## 업적의 과제 내용을 볼 수 있으면 true. 숨은 업적은 이루거나 YAME DICE로 열어야 보인다.
func knows_feat(feat: Dictionary) -> bool:
	return not feat.has("secret") or has_feat(feat.id) or feat.id in feat_hints


## YAME DICE를 내고 숨은 업적의 과제 내용을 연다. 업적을 이룬 것은 아니다. 모자라면 false
func buy_hint(feat: Dictionary) -> bool:
	if knows_feat(feat):
		return true
	if yame_dice < Feats.HINT_PRICE:
		return false
	feat_hints.append(feat.id)
	return spend_dice(Feats.HINT_PRICE)


## 이뤘지만 아직 보상을 받지 않은 업적이면 true
func can_claim(feat: Dictionary) -> bool:
	return has_feat(feat.id) and feat.id not in feat_gifts


## 업적의 보상을 받는다. 시작 운명점은 받은 것으로 적어 두면 Feats.start_fate()가 센다. 받을 것이 없으면 false
func claim_feat(feat: Dictionary) -> bool:
	if not can_claim(feat):
		return false
	feat_gifts.append(feat.id)
	yame_dice += feat.get("dice", 0)
	for id: String in Feats.skin_gifts(feat):
		add_skin(id)
	return save_file()


## 마주친 것을 도감에 적는다. 경쟁전에서 본 것은 적지 않는다.
func meet(chapter: String, id: String) -> void:
	if Waves.is_counted() and not Party.is_rival() and not has_met(chapter, id):
		met[chapter].append(id)
		save_file()
		check_feats()


func has_met(chapter: String, id: String) -> bool:
	return id in met[chapter]


## 도달한 웨이브를 적는다. 더 높을 때만 바뀐다.
func reach_wave(wave: int) -> void:
	if Practice.is_on():
		return
	if wave > best_wave and Waves.is_counted():
		best_wave = wave
		save_file()
		check_feats()


func reach_rush(count: int) -> void:
	if count > best_rush:
		best_rush = count
		save_file()


func reach_mode(play: String, count: int) -> void:
	if count > int(mode_best.get(play, 0)):
		mode_best[play] = count
		save_file()


func win_mode(play: String) -> void:
	mode_best[play + "_wins"] = int(mode_best.get(play + "_wins", 0)) + 1
	save_file()


## 최고 웨이브를 적기 전에 남긴 전적과 저장한 판에서 가장 높은 웨이브를 찾는다.
func _best_before() -> int:
	var best := 0
	for record: Dictionary in records:
		if str(record.get("trial", "")) == "" and str(record.get("play", "")) == "":
			best = maxi(best, int(record.get("wave", 0)))
	for at in range(1, save_slots + 1):
		best = maxi(best, int(RunSave.peek(false, at).get("wave", 0)))
	return best


func add_win(boss: String) -> void:
	if Practice.is_on():
		return
	defeated[boss] = wins(boss) + 1
	save_file()


func wins(boss: String) -> int:
	return int(defeated.get(boss, 0))


## 보스를 time초 만에 쓰러뜨렸다. 더 빠를 때만 바뀐다. 새 기록이면 true
func keep_time(boss: String, time: float, wave: int, skin: String, is_party: bool) -> bool:
	var way := "party" if is_party else "solo"
	if Practice.is_on() or time >= best_time(boss, way).get("time", INF):
		return false
	var times: Dictionary = boss_times.get(boss, {})
	times[way] = {"time": snappedf(time, 0.01), "wave": wave, "skin": skin}
	boss_times[boss] = times
	save_file()
	return true


func best_time(boss: String, way: String) -> Dictionary:
	var times: Variant = boss_times.get(boss)
	return times.get(way, {}) if times is Dictionary else {}


## 시련을 깼다. 높은 단계는 그 수만큼 깬 것으로 친다.
func add_trial(id: String, tier := 1) -> void:
	trial_tiers[id] = maxi(trial_tier(id), tier)
	trials[id] = trial_clears(id) + tier
	yame_dice += tier
	save_file()
	check_feats()


## 깬 가장 높은 단계. 깨지 않았으면 0
func trial_tier(id: String) -> int:
	return maxi(int(trial_tiers.get(id, 0)), mini(trial_clears(id), 1))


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
	var my_keys := keys
	is_dev = true
	_forget()
	look = kept.look
	nickname = kept.nickname
	load_file()
	keys = my_keys # 키는 어느 쪽에서 바꿔도 같이 쓴다.
	skins.assign(Skins.LIST.keys())
	for boss: Dictionary in Codex.BOSSES:
		defeated[boss.id] = maxi(wins(boss.id), 1)
		if boss.id not in met.boss:
			met.boss.append(boss.id)
	yame_dice = maxi(yame_dice, DEV_DICE)
	save_file()
	check_feats(true)
	return true


func close_dev() -> void:
	var my_keys := keys
	is_dev = false
	_forget()
	load_file()
	if keys != my_keys:
		keys = my_keys
		save_file()


static func hash_key(password: String) -> String:
	var key := DEV_SALT + password
	for i in DEV_ROUNDS:
		key = (key + DEV_SALT).sha256_text()
	return key


func _forget() -> void:
	look = DEFAULT_LOOK.duplicate()
	nickname = ""
	uid = ""
	records = []
	skins.clear()
	_later_skins = []
	styles.clear()
	emotes = {}
	met = {"mob": [], "boss": [], "item": [], "ill": []}
	trials = {}
	yame_dice = 0
	save_slots = RunSave.SLOTS
	defeated = {}
	best_wave = 0
	best_rush = 0
	boss_times = {}
	auto_extract = -1
	trial_tiers = {}
	brought.clear()
	mode_best = {}
	feats.clear()
	feat_gifts.clear()
	honor = ""
	feat_hints.clear()
	star_favs.clear()
	star_goal = ""
	star_seen = ""
	deeds.clear()
	hides_hp = false
	song_volume = 2
	sfx_volume = 2


func save_file() -> bool:
	if _is_unread and not _read_late():
		return false
	_catch_up()
	var bytes := JSON.stringify(_record(), "\t").to_utf8_buffer()
	var is_done := SafeFile.write(_path(), bytes)
	if is_done:
		_seen = bytes
	SafeFile.keep_spare(_path(), bytes) # 기록 파일에 쓰지 못했어도 남긴다. 얻은 것은 다음에 켤 때 여기서 채운다.
	return is_done


## 게임을 둘 켜 두면 서로 상대가 얻은 것을 모른 채 덮어쓴다. 쓰기 전에, 그사이 다른 게임이 적은 것을 지금 기록에 합친다.
func _catch_up() -> void:
	var bytes := FileAccess.get_file_as_bytes(_path()) if FileAccess.file_exists(_path()) else PackedByteArray()
	if bytes.is_empty() or bytes == _seen:
		return
	var theirs := SafeFile.parse(bytes)
	if theirs.is_empty():
		return
	var base := SafeFile.parse(_seen)
	_seen = bytes
	var mine: Dictionary = JSON.parse_string(JSON.stringify(_record()))
	var both := _join(base, mine, theirs)
	# 전적 화면이 차례로 가리키고 있으므로, 내 전적은 그대로 두고 다른 게임에서 저장한 것만 뒤에 붙인다.
	var known: Array = (_list(base, "records") + _list(mine, "records")).map(_bare_record)
	var my_records := records
	both.records = mine.records + _list(theirs, "records").filter(func(one): return _bare_record(one) not in known)
	var my_keys := keys
	_forget()
	_take(both)
	records = my_records + records.slice(my_records.size())
	if keys != my_keys:
		_bind_keys()


static func _list(data: Dictionary, key: String) -> Array:
	return data[key] if data.get(key) is Array else []


## 함께 읽었던 base에서 갈라진 두 기록을 합친다. 얻은 것은 모두 모으고, 세는 것은 양쪽에서 늘거나 준 만큼 더하고, 고르는 것은 바꾼 쪽을 따른다.
static func _join(base: Dictionary, mine: Dictionary, theirs: Dictionary) -> Dictionary:
	var both := theirs.duplicate(true)
	for key: String in mine:
		var my: Variant = mine[key]
		var other: Variant = theirs.get(key)
		var old: Variant = base.get(key)
		if other == null:
			both[key] = my
		elif key in KEPT_LISTS and my is Array and other is Array:
			both[key] = my + other.filter(func(one): return one not in my)
		elif key == "met" and my is Dictionary and other is Dictionary:
			both[key] = _blend(other, my)
		elif key == "boss_times" and my is Dictionary and other is Dictionary:
			both[key] = _blend_times(other, my)
		elif key in COUNTS and my is Dictionary and other is Dictionary:
			for id: String in my:
				both[key][id] = _add_up(old.get(id) if old is Dictionary else null, my[id], other.get(id))
		elif key == "yame_dice":
			both[key] = _add_up(old, my, other)
		elif key in BESTS and my is float and other is float:
			both[key] = maxf(my, other)
		elif key in BESTS and my is Dictionary and other is Dictionary:
			both[key] = _blend(other, my)
		elif my != old:
			both[key] = my
	return both


## old에서 갈라진 두 수. 갈라지기 전을 모르면 큰 쪽
static func _add_up(old: Variant, my: Variant, other: Variant) -> Variant:
	if not my is float or not other is float:
		return my if my is float else other
	return maxf(my + other - old, 0.0) if old is float else maxf(my, other)


func _record() -> Dictionary:
	return {"nickname": nickname, "uid": uid, "look": look, "records": records, "defeated": defeated, "trials": trials, "yame_dice": yame_dice, "save_slots": save_slots, "best_wave": best_wave, "best_rush": best_rush, "mode_best": mode_best, "skins": skins + _later_skins, "styles": styles, "emotes": emotes, "met": met, "feats": feats, "feat_gifts": feat_gifts, "honor": honor, "feat_hints": feat_hints, "star_favs": star_favs, "star_goal": star_goal, "star_seen": star_seen, "deeds": deeds, "boss_times": boss_times, "auto_extract": auto_extract, "trial_tiers": trial_tiers, "brought": brought, "hides_hp": hides_hp, "song_volume": song_volume, "sfx_volume": sfx_volume, "keys": keys}


## 읽지 못한 기록을 비운 채 덮어쓰지 않는다. 여러 번 읽어 보고, 안 되면 다 쓰고 이름을 못 바꾼 것, 지난번의 사본 순으로 쓴다.
func load_file() -> void:
	var path := SafeFile.find(_path())
	var data := {}
	_is_unread = false
	_seen = FileAccess.get_file_as_bytes(path) if FileAccess.file_exists(path) else PackedByteArray()
	if FileAccess.file_exists(path):
		data = SafeFile.read(path, SafeFile.READ_TRIES)
		if not data.is_empty():
			_fill(data, SafeFile.read(path + SafeFile.SPARE))
		elif SafeFile.is_held(path):
			_is_unread = true
			push_error("저장 파일을 열 수 없습니다: %s" % path)
		else:
			_set_aside(path)
	for name: String in [SafeFile.FRESH, SafeFile.SPARE]:
		if data.is_empty() and FileAccess.file_exists(path + name):
			data = SafeFile.read(path + name)
	# 예전에 잠깐 못 읽어서 옮겨 둔 기록이 멀쩡하면 되돌려 넣는다.
	var lost := SafeFile.read(path + SafeFile.BROKEN) if FileAccess.file_exists(path + SafeFile.BROKEN) else {}
	if not lost.is_empty():
		data = _blend(lost, data)
	if data.is_empty():
		return
	_take(data)
	if not lost.is_empty() and save_file():
		DirAccess.rename_absolute(path + SafeFile.BROKEN, path + SafeFile.MENDED)


## 예전 버전의 게임은 모르는 스킨과 업적을 빼고 저장한다. 줄어들 일이 없는 목록에서 빠진 것과, 아예 없는 갈래를 사본에서 채운다.
static func _fill(data: Dictionary, spare: Dictionary) -> void:
	for key: String in spare:
		if not data.has(key):
			data[key] = spare[key]
		elif key in KEPT_LISTS and data[key] is Array and spare[key] is Array:
			data[key].append_array(spare[key].filter(func(one): return one not in data[key]))


## 손상된 파일을 덮어쓰지 않도록 따로 남겨 둔다.
func _set_aside(path: String) -> void:
	DirAccess.rename_absolute(path, path + SafeFile.BROKEN)
	push_error("저장 파일을 읽을 수 없어 %s로 옮겼습니다." % (path + SafeFile.BROKEN))


## 켤 때 열지 못한 기록을 이제 읽어, 그동안의 기록과 합친다. 아직 열 수 없으면 false
func _read_late() -> bool:
	var path := _path()
	if SafeFile.is_held(path):
		return false
	_is_unread = false
	_seen = FileAccess.get_file_as_bytes(path) if FileAccess.file_exists(path) else PackedByteArray()
	var late := SafeFile.read(path)
	if not late.is_empty():
		var data := _blend(late, JSON.parse_string(JSON.stringify(_record())))
		_forget()
		_take(data)
	elif FileAccess.file_exists(path):
		_set_aside(path)
	return true


## 내보낸 기록을 지금 기록에 합친다. 합치기 전의 기록은 옆에 남긴다. YAME DICE는 다른 기록에서 처음 옮길 때만 많은 쪽으로 맞춘다.
func join_record(other: Dictionary) -> bool:
	var mine: Dictionary = JSON.parse_string(JSON.stringify(_record()))
	mine.uid = my_uid()
	var from := str(other.get("uid", ""))
	if from == mine.uid or from in brought:
		other.erase("yame_dice")
	if look != DEFAULT_LOOK: # 이미 꾸민 모습은 그대로 둔다.
		other.erase("look")
	if not SafeFile.write(_path() + RecordFile.BEFORE, JSON.stringify(mine, "\t").to_utf8_buffer()):
		return false
	var both := _blend(other, mine)
	_forget()
	_take(both)
	if from != "" and from != uid and from not in brought:
		brought.append(from)
	if save_file():
		return true
	_forget()
	_take(mine)
	return false


## 잃었던 기록 old에 그 뒤에 새로 쌓은 now를 합친다. 목록은 모두 모으고, 수는 큰 쪽을 남긴다.
static func _blend(old: Dictionary, now: Dictionary) -> Dictionary:
	var both := old.duplicate(true)
	for key: String in now:
		if key == "records" and both.get(key) is Array and now[key] is Array: # 이름이나 즐겨찾기만 다른 것은 같은 프로필이다.
			var known: Array = now[key].map(_bare_record)
			both[key] = now[key] + both[key].filter(func(one): return _bare_record(one) not in known)
		elif both.get(key) is Array and now[key] is Array:
			both[key] = now[key] + both[key].filter(func(one): return one not in now[key])
		elif both.get(key) is Dictionary and now[key] is Dictionary:
			if key == "boss_times":
				both[key] = _blend_times(both[key], now[key])
			elif key not in ["look", "keys"]: # 모습과 키는 잃기 전에 고른 것을 따른다.
				both[key] = _blend(both[key], now[key])
		elif both.get(key) is float and now[key] is float:
			both[key] = maxf(both[key], now[key])
		elif not both.has(key) or now[key] is String and now[key] != "":
			both[key] = now[key]
	return both


static func _bare_record(record: Variant) -> Variant:
	if not record is Dictionary:
		return record
	var bare: Dictionary = record.duplicate()
	bare.erase("name")
	bare.erase("fav")
	return bare


## 보스마다 더 빠른 기록을 남긴다.
static func _blend_times(old: Dictionary, now: Dictionary) -> Dictionary:
	var both := old.duplicate(true)
	for boss: String in now:
		for way: String in now[boss] if now[boss] is Dictionary else {}:
			if not both.get(boss) is Dictionary:
				both[boss] = {}
			if now[boss][way].time < both[boss].get(way, {}).get("time", INF):
				both[boss][way] = now[boss][way]
	return both


func _take(data: Dictionary) -> void:
	if data.get("keys") is Dictionary:
		_read_keys(data.keys)
	if data.get("styles") is Array:
		styles.assign(data.styles.filter(func(id): return id is String))
	if data.get("emotes") is Dictionary:
		for slot in Emotes.CUSTOM:
			if data.emotes.get(str(slot)) is String:
				emotes[str(slot)] = Emotes.clean(data.emotes[str(slot)])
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
		_later_skins = data.skins.filter(func(id): return id is String and not Skins.LIST.has(id))
	if saved_look is Dictionary and saved_look.get("costume", "") in skins:
		look.costume = saved_look.costume
	if data.get("feats") is Array:
		feats.assign(data.feats.filter(func(id): return id is String))
	if data.get("deeds") is Array:
		deeds.assign(data.deeds.filter(func(id): return id is String))
	hides_hp = data.get("hides_hp") == true
	if data.get("song_volume") is float:
		song_volume = clampi(int(data.song_volume), 0, 3)
	if data.get("sfx_volume") is float:
		sfx_volume = clampi(int(data.sfx_volume), 0, 3)
	if data.get("honor") is String and has_feat(data.honor):
		honor = data.honor
	if data.get("feat_gifts") is Array:
		feat_gifts.assign(data.feat_gifts.filter(func(id): return id is String))
		for feat: Dictionary in Feats.LIST: # 옛 버전으로 한 번 켜면 그때 없던 스킨은 지워진다.
			for id: String in Feats.skin_gifts(feat) if feat.id in feat_gifts else []:
				if id not in skins:
					skins.append(id)
	for feat: Dictionary in Feats.LIST: # 스킨을 얻어야 이루는 업적을 이뤘으면 그 스킨도 얻은 것이다.
		if feat.has("skin") and feat.id in feats:
			for id: String in Skins.with_twins(feat.skin.split("+")):
				if id not in skins:
					skins.append(id)
	if data.get("feat_hints") is Array:
		feat_hints.assign(data.feat_hints.filter(func(id): return id is String))
	if data.get("star_favs") is Array:
		star_favs.assign(data.star_favs.filter(func(id): return id is String))
	star_goal = str(data.get("star_goal", ""))
	star_seen = str(data.get("star_seen", ""))
	nickname = str(data.get("nickname", "")).left(NICKNAME_LENGTH)
	uid = str(data.get("uid", "")).left(Party.UID_LENGTH)
	if data.get("defeated") is Dictionary:
		defeated = data.defeated
	if data.get("trials") is Dictionary:
		trials = data.trials
	if data.get("boss_times") is Dictionary:
		boss_times = _blend_times({}, data.boss_times)
	auto_extract = clampi(int(data.get("auto_extract", -1)), -1, Inventory.AUTO_MOST)
	if data.get("trial_tiers") is Dictionary:
		trial_tiers = data.trial_tiers
	if data.get("brought") is Array:
		brought.assign(data.brought.filter(func(id): return id is String))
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
	best_rush = maxi(int(data.get("best_rush", 0)), 0)
	if data.get("mode_best") is Dictionary:
		mode_best = data.mode_best
	best_wave = maxi(int(data.best_wave), 0) if data.has("best_wave") else _best_before()
	if best_wave > 10 and "wave_10" not in deeds:
		deeds.append("wave_10")
	if "fall_300" not in deeds and Feats.has_old_fall():
		deeds.append("fall_300")
	check_feats(true) # 업적이 생기기 전에 이룬 것
