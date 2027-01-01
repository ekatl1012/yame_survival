class_name PartyScreen
extends Control
## 멀티 플레이: 방을 만들거나 초대 코드로 들어가고, 모이면 무엇을 할지 정해 시작한다.
## 판이 끝난 뒤 방이 남아 있으면 그 방을 바로 연다.

signal dressing ## 방에서 커스터마이징을 눌렀다.

const WIDE := 1160.0
const HALF := 572.0 ## 둘로 나눈 칸의 폭
const GAP := 16
const FIELD := 48.0 ## 글 칸과 그 옆 버튼의 높이
const ME := Vector2(340, 146) ## 내 칸은 더 넓고, 캐릭터도 더 크다.
const PERSON := Vector2(257, 146)
const BIG_ME := 140.0 ## 날개나 큰 무기가 있는 스킨에 내주는 폭. 이름이 가려지지 않는 만큼만
const BIG := 100.0
const FEW := 4 ## 이보다 많이 모이면 칸을 줄여 두 줄로 늘어놓는다.
const LOW := 92.0 ## 두 줄일 때 칸의 높이
const SIDE := 184.0 ## 규칙 칸의 양옆 폭
const MIDDLE := 600.0 ## 가운데 글의 폭
const COOPS := ["plain", "trial", "dawn", "fork", "rush", "camp", "traitor"] ## 넘겨 보는 차례
const DUELS := ["duel", "siege", "tag", "tail"]
const MODE_NAMES := {"plain": "일반전", "trial": "시련", "traitor": "모닥불의 배신자", "duel": "결투", "siege": "점령전", "tag": "술래잡기", "tail": "꼬리잡기"}
const SLOW_TIME := 45.0 ## 이만큼 기다려도 이어지지 않으면 무엇을 해 볼지 알려 준다.
const TEAM_NAMES: Array[String] = ["1팀", "2팀", "3팀", "4팀", "5팀", "6팀", "7팀", "8팀"]
const TEAM_COLORS: Array[Color] = [Color("ff8f6b"), Color("6fb8ff"), Color("9be36b"), Color("e5a0ff"), Color("ffd84f"), Color("5fe0c0"), Color("ff8fc7"), Color("d8c8b0")]
const RULES := {
	"plain": "한곳에 모여 함께 싸웁니다. 쓰러지면 지켜보다가,\n보스를 잡으면 모두 다시 일어납니다",
	"rush": "방장이 잡아 본 보스들과 차례로 싸웁니다. 몹은 없고,\n보스를 잡을 때마다 카드를 고르고 모두 다시 일어납니다",
	"camp": "가운데 모닥불을 함께 지킵니다. 몹이 떨어뜨린 장작을\n주워 불에 가져가세요. 불이 꺼지면 끝납니다",
	"dawn": "%d분 동안 쉬지 않고 몰려오는 몹을 버팁니다. %d분마다\n보스가 나오고, 잡으면 모두 일어납니다. 카드는 위쪽의\n카드 버튼이나 %s 키로 고릅니다",
	"fork": "%d웨이브로 끝나는 판입니다. %d웨이브마다 테마, 위험,\n보상이 다른 길을 함께 고르고 방장이 확정합니다",
	"traitor": "모닥불을 지키는 사람들 속에 배신자가 숨어 있습니다.\n배신자가 장작을 넣으면 불과 모두의 시야가 줄어듭니다.\n투표로 찾아내며 %d웨이브까지 지키면 이깁니다" % Balance.TRAITOR_WAVES,
	"siege": "%d웨이브까지 한곳에서 몹을 나눠 잡고,\n%d웨이브에는 팀끼리 땅을 뺏습니다",
	"siege_now": "몹 없이 바로 팀끼리 땅을 뺏습니다",
	"tag": "술래에게 닿으면 술래가 됩니다. 공격은 없고, \nSPACE로 고속이동해 달아나세요. 다 끝났을 때\n술래였던 시간이 가장 짧은 사람이 이깁니다",
	"tail": "꼬리의 두 색 가운데 하나만 진짜입니다. 다음 색을\n추리해 쓰러뜨리고 %s 키로 자르세요. 틀리면 탈락합니다.\n%d웨이브는 한 사람만 남을 때까지 끝나지 않습니다",
	"duel": "%d웨이브까지 한곳에서 몹을 나눠 잡고,\n%d웨이브에는 서로 싸웁니다",
	"at_once": "몹 없이 바로 서로 싸웁니다",
	"boss": "그 사이 보스는 함께 잡고, 보상은 각자 받습니다",
	"team": "팀은 자유입니다. 이름 아래의 팀을 눌러 바꾸세요",
	"rp": "고른 인물의 테크를 다 열고 운명점 없이 시작합니다",
}

var _box := VBoxContainer.new()
var _last_trial := "" ## 마지막에 고른 시련. 다른 놀이로 넘겼다 돌아와도 그대로다.
var _note := UiKit.label("", 24, UiKit.EMBER) ## 잘못된 점이나 지금 하는 일
var _is_busy := false
var _is_sure := false ## 나가기를 한 번 눌러 물어봤다.
var _waited := -1.0 ## 답장 코드를 보여 준 뒤 지난 시간. 그 화면이 아니면 음수
var _slow: Label
var _pending := false ## 답장 코드를 넣고 친구를 기다리는 중인지
var _waited_friend := 0.0


func _ready() -> void:
	UiKit.cover(self, 0.94)
	var v := UiKit.centered(self, 10)
	_box.add_theme_constant_override("separation", 12)
	_box.custom_minimum_size.x = WIDE
	v.add_child(_box)
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_note.custom_minimum_size.y = 30
	v.add_child(_note)
	if Party.is_gathered():
		_listen()
		_show_room()
	else:
		_show_door()


func _exit_tree() -> void:
	if not Party.is_on():
		Party.close()


func _process(delta: float) -> void:
	if _waited >= 0.0:
		_waited += delta
		_slow.visible = _waited > SLOW_TIME or not InviteCode.can_meet(Party.now.code, Party.now.their_code())
		_say("방장에게 닿았습니다. 들어가는 중" if Party.now.is_heard() else "방장을 기다리는 중  %d초" % _waited)
	elif _pending and is_instance_valid(Party.now) and Party.now.waiting() > 0:
		_waited_friend += delta
		_say_pending()


func _clear(title: String, size := 48) -> void:
	_box.add_theme_constant_override("separation", 12)
	for child in _box.get_children():
		_box.remove_child(child)
		child.queue_free()
	_say("")
	_waited = -1.0
	_is_sure = false
	_box.add_child(UiKit.title(title, size))


func _say(text: String) -> void:
	_note.text = UiKit.wrap(text, WIDE)


func _text(text: String, color := UiKit.MUTED) -> Label:
	var l := _line(UiKit.wrap(text, WIDE), color)
	_box.add_child(l)
	return l


func _line(text: String, color := UiKit.MUTED) -> Label:
	var l := UiKit.label(text, 24, color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _row(buttons: Array) -> void:
	_box.add_child(UiKit.row(GAP, buttons))


func _gap(height := 8.0) -> void:
	var gap := Control.new()
	gap.custom_minimum_size.y = height
	_box.add_child(gap)


# --- 방 만들기와 참가하기 ---

func _show_door() -> void:
	_clear("멀티 플레이")
	_text("최대 %d명이 함께합니다. 한 사람이 방을 만들고 초대 코드를 친구에게 보내면 됩니다" % Party.MOST)
	_gap()
	var field := Menu.nickname_field()
	_row([_line("내 이름", UiKit.CREAM), field])
	_gap()
	var host := UiKit.button("방 만들기", _host, 300, true)
	var join := UiKit.button("참가하기", _show_join, 300)
	_row([_with_hint(host, "내가 방장이 됩니다"), _with_hint(join, "초대 코드를 받았습니다")])
	_gap()
	_row([UiKit.button("뒤로", queue_free, 240)])
	host.grab_focus()


func _with_hint(b: Button, hint: String) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_child(b)
	v.add_child(_line(hint))
	return v


func _listen() -> void:
	Party.now.changed.connect(_on_changed)
	Party.now.failed.connect(_on_failed)
	Party.now.missed.connect(_on_missed)
	Party.now.held.connect(_show_held)
	Party.now.started.connect(_on_started)


func _open_party() -> void:
	Party.open(get_tree())
	_listen()


func _host() -> void:
	_open_party()
	_clear("방을 만드는 중")
	_text("친구가 찾아올 내 인터넷 주소를 알아보고 있습니다")
	_row([UiKit.button("그만두기", _leave, 240)])
	await Party.now.host()


func _show_join() -> void:
	_clear("참가하기")
	_steps(1)
	_text("방장이 보낸 초대 코드를 넣으세요", UiKit.CREAM)
	var field := _code_field("YAME-", WIDE - 2 * (170 + GAP))
	var enter := _side_button("다음", func(): _join(field.text), 170, true)
	field.text_submitted.connect(_join)
	_row([field, _side_button("붙여넣기", _paste.bind(field, _join), 170), enter])
	_gap()
	_row([UiKit.button("뒤로", _show_door, 240)])
	field.grab_focus()


## 참가하는 순서. now는 지금 할 일
func _steps(now: int) -> void:
	var steps := ["1. 초대 코드 넣기", "2. 답장 코드 보내기", "3. 방장이 넣으면 이어짐"]
	var row := UiKit.row(28)
	for i in steps.size():
		row.add_child(UiKit.title(steps[i], 24, UiKit.GOLD if i + 1 == now else Color(UiKit.MUTED, 0.6)))
	_box.add_child(row)
	_gap()


func _join(text: String) -> void:
	if _is_busy:
		return
	_is_busy = true
	_open_party()
	var party := Party.now
	_say("내 인터넷 주소를 알아보는 중")
	var reason: String = await party.join(text)
	if not is_instance_valid(self):
		return
	_is_busy = false
	if not is_inside_tree() or not is_instance_valid(party) or Party.now != party:
		return
	if reason != "":
		Party.close()
		_say(reason)
		return
	_show_answer()


func _show_answer() -> void:
	_clear("참가하기")
	_steps(2)
	_text("이 답장 코드를 방장에게 보내세요. 방장이 넣으면 저절로 방에 들어갑니다", UiKit.CREAM)
	_row(_code_row(Party.now.code.write(), WIDE))
	_text("코드 속 인터넷 주소(IP)는 암호로 바뀌어 있습니다. 그래도 같이 할 친구에게만 보내세요")
	_row([_line("내 인터넷: %s" % _line_kind(Party.now.code)), _line("방장 인터넷: %s" % _line_kind(Party.now.their_code()))])
	_gap(0)
	_row([UiKit.button("그만두기", _leave, 240)])
	_slow = _text(_advice(Party.now.their_code()), UiKit.EMBER)
	_slow.visible = false
	_waited = 0.0


## 그 코드를 만든 사람의 인터넷이 이어지기 쉬운지
func _line_kind(code: InviteCode) -> String:
	if code.is_open:
		return "바로 들어올 수 있음"
	if code.public_ip == "":
		return "바깥 주소를 찾지 못함"
	return "까다로움" if code.is_strict else "보통"


## 이어지지 않을 때 무엇을 해 볼지
func _advice(their: InviteCode) -> String:
	var detour := "VPN을 쓰고 있다면 두 사람 다 끄고 새 코드로 다시 해 보세요"
	if not InviteCode.can_meet(Party.now.code, their):
		if Party.now.code.public_ip == "" or their.public_ip == "":
			return "바깥 주소를 찾지 못한 쪽이 있어 같은 공유기 안에서만 이어집니다.\n인터넷과 VPN을 확인하고 새 코드로 다시 해 보세요"
		return "두 사람의 인터넷이 모두 까다로워서 바로 이어지기 어렵습니다.\n%s.\n그래도 안 되면 방장을 바꾸거나 다른 인터넷에서 해 보세요" % detour
	return "오래 걸리면 방장이 답장 코드를 넣었는지 확인하고, 새 초대 코드로 다시 해 보세요.\n%s" % detour


func _code_field(hint: String, width: float) -> LineEdit:
	var field := LineEdit.new()
	field.placeholder_text = hint
	field.max_length = 200
	field.custom_minimum_size = Vector2(width, FIELD)
	return field


func _side_button(text: String, action: Callable, width: float, primary := false) -> Button:
	var b := UiKit.button(text, action, int(width), primary)
	b.custom_minimum_size.y = FIELD
	b.add_theme_font_size_override("font_size", 32)
	return b


## 붙여넣은 글이 코드로 읽히면 바로 다음으로 넘어간다.
func _paste(field: LineEdit, to_do: Callable) -> void:
	field.text = DisplayServer.clipboard_get().strip_edges().left(field.max_length)
	to_do.call(field.text)


## 내 코드와 복사 버튼
func _code_row(code: String, width: float) -> Array:
	var field := _code_field("", width - 130 - GAP)
	field.text = code
	field.editable = false
	field.selecting_enabled = true
	field.add_theme_color_override("font_uneditable_color", UiKit.GOLD)
	field.add_theme_stylebox_override("read_only", UiKit.box(UiKit.NIGHT, UiKit.GOLD, false, Vector2(12, 6)))
	var copy := _side_button("복사", Callable(), 130, true)
	copy.focus_mode = Control.FOCUS_NONE
	copy.pressed.connect(func():
		DisplayServer.clipboard_set(code)
		copy.text = "복사됨")
	return [field, copy]


func _warn_strict() -> void:
	if Party.now.code.public_ip == "":
		_text("밖에서 보이는 주소를 알아내지 못해, 같은 공유기 안에서만 이어질 수 있습니다", UiKit.EMBER)
	elif Party.now.is_detoured:
		_text("VPN을 쓰거나 공유기가 두 겹인 것 같습니다. VPN을 끄면 더 잘 이어집니다", UiKit.EMBER)
	elif Party.now.code.is_strict and not Party.now.code.is_open:
		_text("내 인터넷은 까다로운 종류라 이어지는 데 오래 걸리거나 안 될 수 있습니다", UiKit.EMBER)


## 하는 중인 판에 닿았다. 웨이브가 끝나면 저절로 들어간다.
func _show_held() -> void:
	var news := Party.now.held_news
	_clear("합류 대기")
	_text(news.mode if news.is_dawn else "%s  WAVE %d" % [news.mode, maxi(news.wave, 1)], UiKit.GOLD)
	_text(", ".join(news.names), UiKit.CREAM)
	_gap()
	if news.is_over:
		_text("판이 끝났습니다. 방장이 방으로 돌아가면 함께 들어갑니다", UiKit.CREAM)
	else:
		_text("다음 보스를 잡으면 들어갑니다" if news.is_dawn else "이 웨이브가 끝나면 들어갑니다", UiKit.CREAM)
		_text("하던 판이면 나가기 전의 캐릭터로 이어 하고, 처음이면 팀 평균만큼의 레벨과 운명점을 받습니다")
	_gap()
	_row([UiKit.button("그만두기", _leave, 240)])


# --- 모인 뒤 ---

## 커스터마이징을 마쳤다. 바뀐 모습을 모두에게 알린다.
func come_back() -> void:
	visible = true
	if Party.is_gathered():
		Party.now.set_look(SaveData.look.duplicate())
		_show_room()


func _on_changed() -> void:
	if is_inside_tree() and is_instance_valid(Party.now) and not Party.now.members.is_empty():
		_show_room()


func _show_room() -> void:
	var party := Party.now
	var old := _box.find_child("Answer", true, false) as LineEdit
	var typed := old.text if old else ""
	var is_typing := old != null and old.has_focus()
	var old_waves := _box.find_child("Waves", true, false) as LineEdit
	var typed_waves := old_waves.text if old_waves and old_waves.has_focus() else "-"
	_clear("방  %d/%d" % [party.size(), Party.MOST], 32)
	_box.add_theme_constant_override("separation", 12 if party.size() <= FEW else 5) # 두 줄로 앉아도 화면을 넘지 않게 한다.
	_show_crews()
	_seat_people()
	_box.add_child(_rules())
	var waves := _box.find_child("Waves", true, false) as LineEdit
	if waves and typed_waves != "-": # 적던 것을 이어서 적는다.
		waves.grab_focus()
		waves.text = typed_waves
		waves.deselect()
		waves.caret_column = typed_waves.length()
	if party.is_host and party.size() < Party.MOST:
		var field := _invite(typed)
		if is_typing:
			field.grab_focus()
			field.caret_column = typed.length()
	_gap(0)
	var buttons := [UiKit.button("나가기", _ask_leave, 200)]
	if party.is_host and not party.rules.resume.is_empty():
		buttons.append(UiKit.button("이어하기 취소", party.drop_save_pick, 260))
	elif party.is_host and party.rules.kind == "coop" and not PartySave.slots().is_empty():
		buttons.append(UiKit.button("저장한 판", _open_saves, 260))
	if party.is_host:
		var start := UiKit.button("시작" if party.rules.resume.is_empty() else "이어서 시작", _start, 260, true)
		start.disabled = _block() != ""
		buttons.append(start)
	_row(buttons)
	_say_state()


## 맨 위에 우리 팀에 켜진 팀 효과를 적는다. 내가 받는 것은 금색이다.
## 술래잡기는 공격이 없고, RP는 들어가서 인물을 고르므로 적지 않는다.
func _show_crews() -> void:
	var party := Party.now
	if party.rules.kind == "duel" and (party.rules.play == "tag" or party.rules.mode == "rp"):
		return
	var mates := party.members.keys().filter(func(id): return not party.are_foes(party.me(), id))
	var skins := mates.map(func(id): return str(party.members[id].look.get("costume", "")))
	var mine := str(party.members[party.me()].look.get("costume", ""))
	var row := UiKit.row(20)
	for one in Crews.lit(skins):
		row.add_child(UiKit.label("%s +%d%%" % [one[0].name, roundi(one[1] * Crews.GAIN * 100.0)], 24, UiKit.GOLD if Crews.has(one[0], mine) else UiKit.MUTED))
	if row.get_child_count() == 0:
		row.free()
		return
	row.add_child(UiKit.label("팀 효과 공격력", 24, UiKit.CREAM))
	row.move_child(row.get_child(-1), 0)
	if party.size() > FEW and party.size() < Party.MOST: # 두 줄로 앉고 초대 칸도 있으면 자리가 없어, 방 제목과 한 줄에 적는다.
		var head := _box.get_child(0)
		_box.remove_child(head)
		row.add_child(head)
		row.move_child(head, 0)
	_box.add_child(row)
	_box.move_child(row, 0)
	_box.add_theme_constant_override("separation", 5) # 한 줄이 늘어도 화면을 넘지 않게 한다.


## 넷까지는 한 줄로 크게, 그보다 많으면 네 칸씩 두 줄로 앉힌다.
func _seat_people() -> void:
	var party := Party.now
	var ids := party.members.keys()
	if ids.size() <= FEW:
		var people := UiKit.row(GAP)
		for id: int in ids:
			people.add_child(_person(id))
		for i in FEW - ids.size():
			people.add_child(_empty_seat(PERSON))
		_box.add_child(people)
		return
	for from in range(0, Party.MOST, FEW):
		var here := ids.slice(from, from + FEW)
		var is_mine := party.me() in here
		var wide := PERSON.x if is_mine else (WIDE - GAP * (FEW - 1)) / FEW
		var people := UiKit.row(GAP)
		for id: int in here:
			people.add_child(_low_person(id, ME.x if id == party.me() else wide))
		for i in FEW - here.size():
			people.add_child(_empty_seat(Vector2(wide, LOW)))
		_box.add_child(people)


## 두 줄로 앉을 때의 낮은 칸
func _low_person(id: int, wide: float) -> Control:
	var party := Party.now
	var member: Dictionary = party.members[id]
	var is_me := id == party.me()
	var panel := _panel(Party.COLORS[member.color], Vector2(8, 2))
	panel.custom_minimum_size = Vector2(wide, LOW)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 2)
	var title := UiKit.label(member.name, 24, Party.COLORS[member.color])
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	v.add_child(title)
	var line := UiKit.row(6)
	line.alignment = BoxContainer.ALIGNMENT_BEGIN
	if member.get("away", false):
		line.add_child(UiKit.label("결과 보는 중", 24, UiKit.MUTED))
	elif party.rules.kind == "duel" and party.rules.play not in ["tag", "tail"]:
		line.add_child(_team_button(id, member.team))
	if is_me:
		line.add_child(_small_button("꾸미기", dressing.emit, 92))
	if _kept_mark(member) != "" and not is_me and not member.get("away", false):
		line.add_child(UiKit.label(_kept_mark(member), 24, UiKit.GOLD))
	elif id == 1 and not member.get("away", false):
		line.add_child(UiKit.label("방장", 24, UiKit.MUTED))
	line.visible = line.get_child_count() > 0
	v.add_child(line)
	var view := HeroView.new(member.look, 2)
	view.enclose(Vector2(5, 4), _spare(member, BIG))
	panel.add_child(UiKit.row(8, [view, v]))
	return panel


## 큰 스킨에 더 내줄 수 있는 폭. 이름 옆에 팀 버튼이나 긴 안내가 있으면 내줄 자리가 없다.
func _spare(member: Dictionary, most: float) -> float:
	var rules := Party.now.rules
	var has_team: bool = rules.kind == "duel" and rules.play not in ["tag", "tail"]
	return 0.0 if has_team or member.get("away", false) else most


## 지금 무엇을 기다리는지
func _say_state() -> void:
	var party := Party.now
	_pending = party.is_host and party.waiting() > 0
	if _pending:
		_say_pending()
	else:
		var text := _block() if party.is_host or not party.away_names().is_empty() else "방장이 시작하기를 기다리는 중"
		_say(_full_warning() if text == "" else text)


## 새 협력전을 저장할 칸이 없어 저절로 남긴 판을 덮어쓰게 되면 미리 알린다.
func _full_warning() -> String:
	if Party.now.rules.kind != "coop" or Party.now.rules.play == "traitor" or not Party.now.rules.resume.is_empty() or PartySave._free_slot() != PartySave.AUTO or PartySave.peek(PartySave.AUTO).is_empty():
		return ""
	return "저장 칸이 모두 찼습니다. 새로 시작하면 '자동 저장'에 있던 판을 덮어씁니다"


## 답장 코드를 넣은 뒤 얼마나 지났고 왜 늦어지는지
func _say_pending() -> void:
	var friend: InviteCode = Party.now.awaited()[0]
	var text := "연결하는 중 %d초" % _waited_friend
	if not InviteCode.can_meet(Party.now.code, friend):
		text += ". %s 새 코드로 다시 해 보세요" % ("바깥 주소를 찾지 못했습니다. 인터넷을 확인하고" if "" in [Party.now.code.public_ip, friend.public_ip] else "둘 다 까다로운 인터넷입니다. VPN을 쓰면 끄고")
	elif _waited_friend > 20.0:
		text += ". 친구가 참가 화면을 열어 두었는지, VPN을 껐는지 확인해 주세요"
	_say(text)


func _panel(line := Color("6b5443"), pad := Vector2(16, 12)) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.box(UiKit.COAL, line, true, pad))
	return panel


func _person(id: int) -> Control:
	var party := Party.now
	var member: Dictionary = party.members[id]
	var is_me := id == party.me()
	var panel := _panel(Party.COLORS[member.color], Vector2(10, 8))
	panel.custom_minimum_size = ME if is_me else PERSON
	var view := HeroView.new(member.look, 3 if is_me else 2)
	view.enclose(Vector2(7, 7) if is_me else Vector2(7, 24), _spare(member, BIG_ME if is_me else BIG))
	view.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 6)
	var title := UiKit.label(member.name, 24, Party.COLORS[member.color])
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	v.add_child(title)
	if member.get("honor", "") != "":
		var honor := UiKit.label(member.honor, 24, UiKit.GOLD)
		honor.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		v.add_child(honor)
	var marks: Array[String] = []
	if id == 1:
		marks.append("방장")
	if is_me:
		marks.append("나")
	if member.get("away", false):
		marks.append("결과 보는 중")
	elif _kept_mark(member) != "":
		marks.append(_kept_mark(member))
	if not marks.is_empty():
		v.add_child(UiKit.label(", ".join(marks), 24, UiKit.MUTED))
	var buttons := UiKit.row(8)
	buttons.alignment = BoxContainer.ALIGNMENT_BEGIN
	if party.rules.kind == "duel" and party.rules.play not in ["tag", "tail"]:
		buttons.add_child(_team_button(id, member.team))
	if is_me:
		buttons.add_child(_small_button("꾸미기", dressing.emit, 100))
	v.add_child(buttons)
	panel.add_child(UiKit.row(10, [view, v]))
	return panel


## 누르면 다음 팀으로 넘어간다. 방장은 누구의 팀이든, 다른 사람은 자기 팀만 바꾼다.
func _team_button(id: int, team: int) -> Button:
	var party := Party.now
	var b := _small_button(TEAM_NAMES[team], func(): party.set_team(id, posmod(team + 1, Party.MOST)), 84)
	for state in ["font_color", "font_hover_color", "font_focus_color", "font_disabled_color"]:
		b.add_theme_color_override(state, TEAM_COLORS[team])
	b.disabled = not party.is_host and id != party.me()
	b.tooltip_text = "" if b.disabled else "누르면 팀이 바뀝니다"
	return b


func _small_button(text: String, action: Callable, width: float) -> Button:
	var b := UiKit.button(text, action)
	b.theme_type_variation = "SmallButton"
	b.custom_minimum_size = Vector2(width, 38)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.add_theme_font_override("font", UiKit.REGULAR)
	b.add_theme_font_size_override("font_size", 24)
	b.focus_mode = Control.FOCUS_NONE
	return b


func _empty_seat(size: Vector2) -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.box(UiKit.NIGHT, UiKit.ASH, false, Vector2(10, 8)))
	panel.custom_minimum_size = size
	var text := _line("빈 자리", Color(UiKit.MUTED, 0.5))
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	panel.add_child(text)
	return panel


## 친구를 부르는 두 단계
func _invite(typed: String) -> LineEdit:
	var send := VBoxContainer.new()
	send.add_child(UiKit.label("1. 초대 코드를 복사해 친구에게 보내기", 24, UiKit.CREAM))
	send.add_child(UiKit.row(8, _code_row(Party.now.code.write(), HALF - 32 + GAP - 8)))
	var take := VBoxContainer.new()
	take.add_child(UiKit.label("2. 친구가 보내 준 답장 코드 넣기", 24, UiKit.CREAM))
	var field := _code_field("YAME-", HALF - 32 - 170 - 110 - 16)
	field.name = "Answer"
	field.text = typed
	field.text_submitted.connect(func(_text): _accept(field))
	take.add_child(UiKit.row(8, [field, _side_button("붙여넣기", _paste.bind(field, func(_text): _accept(field)), 170), _side_button("연결", _accept.bind(field), 110)]))
	var both := UiKit.row(GAP)
	for step: VBoxContainer in [send, take]:
		step.add_theme_constant_override("separation", 8)
		var panel := _panel()
		panel.custom_minimum_size.x = HALF
		panel.add_child(step)
		both.add_child(panel)
	_box.add_child(both)
	_text("코드 속 인터넷 주소(IP)는 암호로 바뀌어 있습니다. 그래도 같이 할 친구에게만 보내세요")
	_warn_strict()
	return field


# --- 규칙 ---

## 방장이 고르고, 다른 사람에게는 고른 것만 밝게 보인다. 오른쪽에는 고른 것의 설명이 뜬다.
func _rules() -> Control:
	var rules := Party.now.rules
	var is_host := Party.now.is_host
	var is_duel: bool = rules.kind == "duel"
	var trial := Trials.find(rules.trial) if not is_duel and rules.play == "" else {}
	var left := VBoxContainer.new()
	for one: Array in [["협력전", "coop"], ["경쟁전", "duel"]]:
		left.add_child(_choice([[one[0], rules.kind == one[1], _pick_kind.bind(one[1])]]))
	var right := VBoxContainer.new()
	if is_duel:
		if rules.play != "tag":
			right.add_child(_choice([["일반", rules.mode == "plain", _pick.bind("mode", "plain")], ["RP", rules.mode == "rp", _pick.bind("mode", "rp")]]))
			right.add_child(_line("웨이브 수", UiKit.CREAM))
			var last := int(rules.waves)
			right.add_child(UiKit.row(4, [_wave_step("-", last - 1), _wave_field(), _wave_step("+", last + 1)]))
		else:
			right.add_child(ModeArt.new("tag", Vector2(SIDE, 116) / 2.0))
	elif trial.is_empty():
		right.add_child(ModeArt.new(_mode_id(), Vector2(SIDE, 116) / 2.0))
	else:
		var faces := UiKit.row(4, TrialScreen.faces(trial))
		faces.alignment = BoxContainer.ALIGNMENT_CENTER
		right.add_child(faces)
		if is_host:
			right.add_child(_choice([["시련 고르기", false, _pick_trial]]))
	for side: VBoxContainer in [left, right]:
		side.alignment = BoxContainer.ALIGNMENT_CENTER
		side.custom_minimum_size.x = SIDE
		side.add_theme_constant_override("separation", 6)
	var middle := VBoxContainer.new()
	middle.add_theme_constant_override("separation", 4)
	if not rules.resume.is_empty():
		middle.add_child(_line(_resume_text(rules.resume), UiKit.CREAM))
	else:
		middle.add_child(UiKit.title(_mode_name(_mode_id()) if trial.is_empty() else Trials.title(trial, int(rules.get("tier", "1"))), 32, UiKit.GOLD))
		for line: Label in _trial_lines(trial) if not trial.is_empty() else _duel_lines() if is_duel else [_line(_play_text(rules.play), UiKit.CREAM)]:
			line.text = UiKit.wrap(line.text, MIDDLE)
			middle.add_child(line)
	for line: Label in middle.get_children():
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var ids := _mode_ids()
	var wheel := ModeWheel.new(ids.map(_mode_name), maxi(ids.find(_mode_id()), 0), middle, _can_turn, is_host and rules.resume.is_empty())
	wheel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wheel.turned.connect(func(index: int): _turn_mode(ids[index]))
	var panel := _panel()
	panel.custom_minimum_size.x = WIDE
	panel.add_child(UiKit.row(12, [left, wheel, right]))
	return panel


## 지금 고른 놀이. 일반전은 plain, 시련은 trial, 결투는 duel
func _mode_id() -> String:
	var rules := Party.now.rules
	if rules.play != "":
		return rules.play
	return "duel" if rules.kind == "duel" else "trial" if rules.trial != "" else "plain"


## 넘겨 볼 수 있는 놀이들. 시련은 방장이 열어 둔 것이 있을 때만 나온다.
func _mode_ids() -> Array:
	if Party.now.rules.kind == "duel":
		return DUELS
	return COOPS.filter(func(id): return id != "trial" or Party.now.rules.trial != "" or not _first_trial().is_empty())


func _mode_name(id: String) -> String:
	return MODE_NAMES[id] if MODE_NAMES.has(id) else Modes.NAMES[id]


func _turn_mode(id: String) -> void:
	match id:
		"plain", "duel": _pick_play("")
		"trial":
			Party.now.rules.play = ""
			Party.now.rules.tier = str(Trials.tier)
			Party.now.set_rule("trial", _last_trial if _last_trial and Trials.is_open(Trials.find(_last_trial), Trials.tier) else str(_first_trial().id))
		_: _pick_play(id)


## 방장이 고를 수 있는 첫 시련
func _first_trial() -> Dictionary:
	for trial: Dictionary in Trials.LIST:
		if Trials.is_open(trial, Trials.tier):
			return trial
	return {}


## 위에 다른 창이 떠 있지 않은지
func _can_turn() -> bool:
	return visible and not get_children().any(func(child): return child is TrialScreen or child is SaveScreen)


func _play_text(play: String) -> String:
	match play:
		"dawn": return RULES.dawn % [int(Balance.DAWN_TIME / 60.0), int(Balance.DAWN_BOSS_EVERY / 60.0), SaveData.key_name("profile")]
		"fork": return RULES.fork % [Balance.FORK_LAST, Waves.BLOCK]
	return SaveData.key_text(RULES[play if play else "plain"])


## 이어 할 판에 저장한 캐릭터가 있는지
func _kept_mark(member: Dictionary) -> String:
	if Party.now.rules.resume.is_empty():
		return ""
	return "Lv.%d" % member.kept if member.get("kept", 0) > 0 else "새로 합류"


func _resume_text(resume: Dictionary) -> String:
	var names: Array = resume.people.slice(0, 4)
	var more: int = resume.people.size() - names.size()
	return "%s  WAVE %d 다음부터 이어서 합니다\n%s%s\n처음 온 사람은 팀 평균만큼의\n레벨과 운명점을 받고 시작합니다" % [resume.mode, resume.wave, UiKit.wrap(", ".join(names), 620), " 외 %d명" % more if more > 0 else ""]


## 저장한 협력전을 고르는 창. 방장만 연다.
func _open_saves() -> void:
	var saves := SaveScreen.new(true)
	saves.picked.connect(func():
		if is_instance_valid(Party.now):
			Party.now.pick_save(saves.slot)
		saves.queue_free())
	saves.tree_exited.connect(func():
		if is_inside_tree() and Party.is_gathered(): # 판을 지웠거나 이름을 바꿨을 수 있다.
			_show_room())
	add_child(saves)


## 경쟁전의 설명. 술래잡기는 웨이브가 없다.
func _duel_lines() -> Array:
	var rules := Party.now.rules
	if rules.play == "tag":
		return [_line(_play_text("tag"), UiKit.CREAM)]
	var last := int(rules.waves)
	var is_siege: bool = rules.play == "siege"
	var is_tail: bool = rules.play == "tail"
	var words: String = RULES.siege if is_siege else RULES.duel
	var lines := [_line(RULES.tail % [SaveData.key_name("item_skill"), last], UiKit.CREAM) if is_tail else _line(words % [last - 1, last] if last > 1 else RULES.siege_now if is_siege else RULES.at_once, UiKit.CREAM)]
	if last > 10: # 10의 배수 웨이브가 마지막 앞에 있을 때만 보스가 나온다.
		lines.append(_line(RULES.boss))
	if rules.mode == "rp" or not is_tail:
		lines.append(_line(RULES.rp if rules.mode == "rp" else RULES.team))
	return lines


func _wave_step(text: String, count: int) -> Button:
	var b := _small_button(text, _set_waves.bind(count), 48)
	b.disabled = not Party.now.is_host or count < 1 or count > Balance.DUEL_WAVES_MOST
	return b


## 웨이브 수를 직접 적는 칸. 적는 대로 바로 바뀐다.
func _wave_field() -> LineEdit:
	var field := LineEdit.new()
	field.name = "Waves"
	field.text = Party.now.rules.waves
	field.max_length = 2
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	field.editable = Party.now.is_host
	field.select_all_on_focus = true
	field.custom_minimum_size.x = 72
	field.text_changed.connect(func(text: String):
		if text.is_valid_int():
			_set_waves(int(text)))
	field.text_submitted.connect(func(_text): field.release_focus())
	field.focus_exited.connect(func(): field.text = Party.now.rules.waves if is_instance_valid(Party.now) else field.text)
	return field


func _set_waves(count: int) -> void:
	if count >= 1 and count <= Balance.DUEL_WAVES_MOST:
		_pick("waves", str(count))


func _choice(list: Array) -> Control:
	var is_host := Party.now.is_host
	var row := UiKit.row(8)
	for one: Array in list:
		var b := _side_button(one[0], one[2], (SIDE - 8 * (list.size() - 1)) / list.size(), one[1])
		if list.size() > 2: # 버튼이 많으면 글자 옆의 빈 곳을 줄인다.
			b.theme_type_variation = "SmallPrimaryButton" if one[1] else "SmallButton"
		b.custom_minimum_size.y = 42
		b.add_theme_font_size_override("font_size", 24)
		b.focus_mode = Control.FOCUS_NONE
		b.disabled = not is_host and not one[1]
		b.mouse_filter = Control.MOUSE_FILTER_STOP if is_host else Control.MOUSE_FILTER_IGNORE
		row.add_child(b)
	return row


func _pick(key: String, value: String) -> void:
	if Party.now.rules[key] != value:
		Party.now.set_rule(key, value)


## 협력전과 경쟁전은 고를 수 있는 놀이가 다르다.
func _pick_kind(kind: String) -> void:
	if Party.now.rules.kind != kind:
		Party.now.rules.play = ""
		Party.now.set_rule("kind", kind)


## 협력전에서 할 놀이. 고르던 시련은 거둔다.
func _pick_play(play: String) -> void:
	Party.now.rules.trial = ""
	Party.now.set_rule("play", play)


func _pick_trial() -> void:
	var screen := TrialScreen.new()
	screen.picked.connect(func(id: String):
		if is_instance_valid(Party.now): # 고르는 사이에 연결이 끊어졌을 수 있다.
			_last_trial = id
			Party.now.rules.play = ""
			Party.now.rules.tier = str(Trials.tier)
			Party.now.set_rule("trial", id))
	add_child(screen)


## 고른 시련과 보상
func _trial_lines(trial: Dictionary) -> Array:
	var tier := int(Party.now.rules.get("tier", "1"))
	return [
		UiKit.label("깨면 모두 " + Trials.reward_text(trial).replace("\n", " ") + (" x%d" % tier if tier > 1 else ""), 24, UiKit.CREAM),
		UiKit.label("YAME DICE %d개도 받습니다. 나는 %d번 깼습니다" % [tier, SaveData.trial_clears(trial.id)], 24),
	]


## 아직 시작할 수 없는 까닭
func _block() -> String:
	var party := Party.now
	var away := party.away_names()
	if not away.is_empty():
		return "%s 님이 아직 지난 판의 결과를 보고 있습니다" % ", ".join(away)
	if party.is_host and party.rules.play == "rush" and Rush.beaten().is_empty():
		return "방장이 잡아 본 보스가 없어 연속 보스전을 할 수 없습니다"
	if party.size() < 2:
		return "친구가 들어오면 시작할 수 있습니다"
	if party.rules.play == "traitor" and party.size() < Balance.TRAITOR_FEWEST:
		return "모닥불의 배신자는 %d명부터 할 수 있습니다" % Balance.TRAITOR_FEWEST
	if party.rules.play == "tail" and party.size() < Tail.FEWEST:
		return "꼬리잡기는 %d명부터 할 수 있습니다" % Tail.FEWEST
	if party.rules.kind == "duel" and party.rules.play not in ["tag", "tail"] and party.members.values().all(func(member): return member.team == party.members[1].team):
		return "모두 같은 팀입니다. 팀을 나눠 주세요"
	return ""


func _accept(field: LineEdit) -> void:
	var reason := Party.now.accept(field.text)
	if reason == "":
		field.clear()
		_waited_friend = 0.0
		_say_state()
	else:
		_say(reason)


func _start() -> void:
	if _block() == "":
		Party.now.start()


func _on_started() -> void:
	get_tree().change_scene_to_file.call_deferred("res://scenes/game.tscn")


## 답장 코드를 넣었는데 이어지지 않았다.
func _on_missed() -> void:
	_say("친구와 이어지지 않았습니다. 친구가 참가 화면을 닫지 않았는지, 둘 다 VPN을 껐는지 보고 코드를 다시 주고받아 주세요")


func _on_failed(reason: String) -> void:
	Party.close()
	if is_inside_tree():
		_close_picker()
		_show_door()
		_say(reason)


func _close_picker() -> void:
	for child in get_children():
		if child is TrialScreen or child is SaveScreen:
			child.queue_free()


## 다른 사람이 있는 방에서는 한 번 더 묻는다.
func _ask_leave() -> void:
	if _is_sure or Party.now.size() < 2:
		_leave()
		return
	_is_sure = true
	_say("방장이 나가면 방이 닫힙니다. 나가려면 한 번 더 누르세요" if Party.now.is_host else "나가려면 한 번 더 누르세요")


func _leave() -> void:
	Party.close()
	_show_door()


func _unhandled_input(event: InputEvent) -> void:
	if not visible: # 커스터마이징하는 중
		return
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if Party.is_gathered():
			_ask_leave()
		elif is_instance_valid(Party.now):
			_leave()
		else:
			queue_free()
