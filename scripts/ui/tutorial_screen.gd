class_name TutorialScreen
extends BookScreen
## 튜토리얼: 왼쪽의 책갈피로 기본 / 모드 / 다인전을 넘긴다. 기본은 왼쪽 쪽에 조작 키, 오른쪽 쪽에 게임 방법을 적는다.

const CHAPTERS := {"basic": "기본", "modes": "모드", "party": "다인전"}

const KEYS := [ ## [조작이나 키의 글자들, 설명]
	[["move_up", "move_left", "move_down", "move_right"], "이동 (방향키도 됩니다)"],
	[["attack"], "공격. 누르고 있으면 반복"],
	[["skill_q", "skill_e", "skill_r"], "스킬. TABLE에서 열면 생김"],
	[["item_skill"], "깃털 (이카로스의 날개), 꼬리 자르기"],
	[["dash"], "대시 (용인::조감의 충왕)"],
	[["profile"], "프로필, 가방, 카드, 도감"],
	[["table"], "TABLE (스킬 테크)"],
	[["pause"], "일시정지, 창 닫기"],
	[["1", "~", "0"], "이모지 (%s 키는 목록)"],
	[["capture"], "화면 캡처"],
	[["Ctrl", "Shift", "Space", "Tab"], "한꺼번에 누르면 바로 쓰러짐"],
]
const RULES := [
	["빨간 영역을 피하세요", "적의 공격은 모두 떨어질 자리가 먼저 붉어집니다."],
	["웨이브", "적을 모두 쓰러뜨리면 카드를 한 장 고르고 다음 웨이브로 넘어갑니다. 고른 카드와 쌓인 불씨는 프로필의 카드 책갈피에서 모아 봅니다. 10웨이브마다 보스가 나옵니다."],
	["성장", "레벨이 오르면 프로필에서 스탯을 올리고, 웨이브를 넘길 때마다 받는 운명점으로 TABLE의 별을 엽니다. 모든 스탯이 끝까지 오르면 스탯 포인트 %d점을 운명점 1로 바꿀 수 있습니다." % Balance.FATE_FOR_POINTS],
	["TABLE", "갈래를 눌러 한 단계씩 들어가 별을 새깁니다. 뒤쪽 별을 누르면 앞의 별까지 한 번에 새깁니다. 별을 즐겨찾기나 목표로 삼고, 이름이나 설명으로 찾을 수 있습니다. 갈래 화면은 끌면 돌고, Ctrl과 휠로 확대합니다."],
	["흐트러짐", "체력이 70%, 40%, 10% 아래로 내려가거나 MP가 0이 되면 5초간 느려지고 스킬을 쓸 수 없습니다."],
	["겨누는 활", "아냐스타샤 볼코바의 관통샷은 공격을 누르고 있는 동안 겨누고, 떼면 나갑니다. 오래 겨눌수록 멀리 나가지만 발이 느려집니다. 심장 노리기는 한 번 누르면 겨누고, 다시 누르면 쏩니다."],
	["마나", "용인::조감의 마나하트를 새기면 프로필에서 스탯 포인트 %d점으로 최대 마나를 1 올립니다(최대 %d). 최대 마나 1마다 마력이 %d 오르고, 용인::조감의 Q, E, R 스킬이 마나를 1씩 써서 강해집니다." % [Balance.YJ_MANA_COST, Balance.YJ_MANA_MOST, Balance.YJ_MANA_MAG]],
	["아이템", "프로필에서 장착하거나, 추출해서 운명점이나 강화 주사위로 바꿉니다. 고급은 스탯이, 신화와 전설은 스탯의 비율이 더 오르고, 특이는 웨이브가 지날수록 커집니다. 등급이 낮은 아이템을 바쳐 합성하면 웨이브 보상 가운데 하나가 약하게 붙습니다. 추출 창의 자동을 켜면 고른 등급까지는 줍자마자 운명점으로 바뀝니다."],
	["가방", "아이템에 마우스를 올리면 장착 중인 것과 비교합니다. 오른쪽 클릭으로 잠그면 추출하거나 바칠 수 없습니다. 가방 책에서는 등급, 부위, 인물 순으로 정렬합니다."],
	["저장", "혼자 하는 판은 저절로 저장되고, 플레이에서 이어 할 수 있습니다. 보스전은 그 웨이브의 처음부터 다시 시작합니다. 저장하고 나갈 때 칸을 고르고, YAME DICE로 칸을 늘리거나 다른 판을 덮어쓸 수 있습니다."],
	["YAME DICE", "시련을 깨거나 30, 60, 90...웨이브를 깨면 하나씩 받습니다. 보상 카드를 다시 굴리거나, 다음 테마를 고르거나, 히든 시련의 확률을 높이거나, 커스터마이징, 저장 칸, 숨은 업적의 조건을 열 때 씁니다."],
	["다음 테마", "새 테마에 들어가기 전에 테마를 고릅니다. YAME DICE를 내면 그 테마로 가고, 내지 않고 고르기만 해도 그 테마가 나올 확률이 %d%% 오릅니다." % int(Balance.LEAN_CHANCE * 100)],
	["프로필 전적", "쓰러진 뒤 저장한 프로필을 전적 보기에서 다시 봅니다. 이름을 붙이거나 지울 수 있고, 즐겨찾기한 것은 늘 위에 옵니다. 최근, 웨이브, 레벨, 이름 순으로 늘어놓습니다."],
	["업적", "전적 보기의 업적에서 과제를 보고, 이룬 업적의 보상을 받습니다. 깬 것과 안 깬 것을 나눠 보거나 찾을 수 있습니다. 이룬 업적 하나를 골라 머리 위에 띄울 수 있고, 다인전에서도 서로 보입니다."],
	["노래와 효과음", "여러 보스전에 노래가 나오고, 노래가 있는 스킨을 입은 사람이 있으면 그 판의 모두에게 노래가 들립니다. 노래는 게임을 켠 뒤 따로 받아서 처음에는 조용할 수 있습니다. 노래와 효과음의 크기는 일시정지 메뉴에서 바꾸거나 끕니다."],
	["기록 옮기기", "전적 보기에서 스킨, 업적, 시련 같은 기록을 파일로 내보내고 다른 컴퓨터에서 불러옵니다. 지금 기록과 합쳐지고 줄어들지 않습니다. 하던 판은 옮기지 않습니다."],
	["바탕화면 모닥불", "메뉴의 모닥불을 누르면 바탕화면에 피울 수 있습니다. 게임을 꺼도 남고, 손님이 쉬고 가면 YAME DICE를 받습니다."],
	["죽으면 처음부터", "레벨, 아이템, 운명점, 테크가 모두 사라집니다. 도감, 업적, 스킨, 커스터마이징, YAME DICE는 남습니다."],
]
const ALONE := [
	["일반전", "웨이브를 넘기며 어디까지 갈 수 있는지 도전합니다. 테마와 보스는 10웨이브마다 바뀝니다."],
	["시련", "한 번 잡은 보스의 시련이 열립니다. %d웨이브에서 훨씬 강해진 보스를 쓰러뜨리면 영구 보상과 YAME DICE를 받고, 깰 때마다 쌓입니다. 깨면 다음 단계(%d단계까지)가 열리고, 단계만큼 여러 번 깬 것으로 칩니다." % [Trials.LAST, Trials.TIERS]],
	["히든 시련", "일반전의 보스 앞에서 가끔 도전할지 묻는 창이 뜹니다. YAME DICE를 쓰면 더 자주 나옵니다."],
	["연속 보스전", "잡아 본 보스와 무작위 순서로 이어서 싸웁니다. 보스를 잡을 때마다 카드를 고르고, 다음 보스는 더 강합니다. 1의 자리가 1인 웨이브마다 오르는 스탯은 보스를 잡을 때마다 오릅니다."],
	["보스 난입", "%d웨이브부터 보스가 없는 웨이브의 끝에 잡아 본 보스가 약해진 채로 가끔 끼어듭니다. 쓰러뜨리면 그 보스의 테마 아이템을 하나 줍니다." % Balance.INTRUDE_WAVE],
	["불씨", "일반전과 협력전의 일반전에서 %d웨이브부터 %d웨이브마다 어려운 규칙이 하나씩 붙어 끝까지 쌓입니다. 새로 붙으면 카드로 알려 줍니다." % [Ember.FIRST, Ember.STEP]],
	["%d웨이브부터" % Ember.LAST_CARD, "웨이브를 마쳐도 보상 카드가 나오지 않고, 대신 붙일 불씨 규칙을 둘 가운데 고릅니다. YAME DICE 1개로 둘을 다시 뽑을 수 있습니다. 함께 할 때는 모두가 투표하고 방장이 확정합니다."],
	["%d웨이브부터" % (Ember.LAST_CARD + 1), "웨이브마다 받는 회복이 줄고, 몹의 공격은 더 아파지며 저절로 피하거나 막는 효과를 가끔 뚫습니다. 망토.B와 마검ㅡ다인슬레이브의 회복은 공격 한 번에 최대 체력의 %d%%까지입니다." % roundi(Balance.GEAR_LEECH_CAP * 100.0)],
	["연습장", "허수아비에게 피해를 재거나, 잡아 본 보스와 바로 싸웁니다. 별과 스탯을 마음대로 찍을 수 있고 업적, 기록, 보상은 남지 않습니다."],
	["새벽까지", "%d분 동안 몹이 쉬지 않고 몰려오고 %d분마다 보스가 나옵니다. 1분마다 카드를 고르고, 해가 뜰 때까지 버티면 이깁니다. 보스와 싸우는 동안에도 시간은 갑니다. 함께 할 때는 카드가 쌓이고, 위쪽의 카드 버튼이나 프로필 키로 고릅니다." % [int(Balance.DAWN_TIME / 60.0), int(Balance.DAWN_BOSS_EVERY / 60.0)]],
	["갈림길", "%d웨이브로 끝나는 판입니다. %d웨이브마다 테마, 위험, 보상이 다른 길 세 개 가운데 하나를 고릅니다. 위험은 그 길을 지나는 동안 이어집니다." % [Balance.FORK_LAST, Waves.BLOCK]],
	["모닥불 지키기", "몹이 모닥불을 노리고, 불은 저절로도 줄어듭니다. 떨어진 장작을 주워(%d개까지) 불에 가져가거나 아이템을 땔감으로 추출해 살립니다. 불이 꺼지거나 쓰러지면 끝납니다." % Balance.CAMP_CARRY],
	["따로 남는 기록", "새벽까지, 갈림길, 혼자 지키는 모닥불의 성적은 최고 웨이브와 웨이브 업적에 들어가지 않고 따로 남습니다."],
]
const TOGETHER := [
	["협력전", "함께 웨이브를 넘깁니다. 쓰러지면 지켜보다가 보스를 잡으면 다시 일어납니다. 웨이브 사이에 남은 사람들이 운명점을 모으면 바로 일으킬 수도 있습니다. 시련, 연속 보스전, 새벽까지, 갈림길도 함께 할 수 있습니다."],
	["모닥불 지키기", "협력전입니다. 몹이 모닥불을 노리고, 불은 저절로도 줄어듭니다. 떨어진 장작을 주워(%d개까지) 불에 가져가거나 아이템을 땔감으로 추출해 살립니다. 불이 꺼지면 끝납니다." % Balance.CAMP_CARRY],
	["모닥불의 배신자", "협력전이고 %d명부터 합니다. 모닥불을 지키는 사람들 속에 배신자가 1명(%d명부터는 2명) 숨어 있습니다. 배신자가 장작이나 땔감을 넣으면 잠시 뒤 불이 줄고 모두의 시야가 좁아집니다. %d웨이브를 마친 뒤부터 웨이브마다 투표해 가장 많은 표를 받은 사람을 쫓아냅니다. 배신자를 모두 찾거나 %d웨이브까지 지키면 이기고, 불이 꺼지거나 지키는 사람이 배신자보다 많지 않으면 집니다. 쓰러진 사람은 웨이브가 끝나면 일어납니다. 저장되지 않고, 최고 웨이브와 업적, 도감에도 남지 않습니다." % [Balance.TRAITOR_FEWEST, Balance.TRAITOR_TWO, Balance.TRAITOR_VOTE_AFTER, Balance.TRAITOR_WAVES]],
	["결투", "경쟁전입니다. 몹을 나눠 잡으며 강해지고, 마지막 웨이브에 서로 싸웁니다. RP를 고르면 인물의 테크를 모두 열고 시작합니다."],
	["점령전", "경쟁전입니다. 마지막 웨이브에 땅에 서서 차지합니다. 차지한 땅이 점수를 주고, %d점을 먼저 모은 팀이 이깁니다." % Balance.SIEGE_GOAL],
	["술래잡기", "경쟁전입니다. 술래에게 닿으면 술래가 됩니다. SPACE로 고속이동하고, 술래였던 시간이 가장 짧은 사람이 이깁니다. 새 술래가 멈춰 있는 %d초는 세지 않습니다." % Balance.TAG_FREEZE],
	["꼬리잡기", "경쟁전이고 3명부터 합니다. 꼬리와 이름(스킨은 테두리)의 두 색 가운데 하나만 진짜입니다. 빨주노초파남보핑의 순서로 다음 색을 쓰러뜨리고 F로 꼬리를 자릅니다. 표적이 아니면 내가 탈락합니다."],
]
const JOINING := [
	["1. 방 만들기", "멀티 플레이에서 한 사람이 방을 만들고 초대 코드를 친구에게 보냅니다. 최대 %d명까지 모입니다." % Party.MOST],
	["2. 참가하기", "친구는 참가하기에서 초대 코드를 넣고, 나온 답장 코드를 방장에게 보냅니다."],
	["3. 연결", "방장이 답장 코드를 넣으면 이어집니다. 친구마다 한 번씩 합니다."],
	["코드는 친구에게만", "코드 속 인터넷 주소(IP)는 암호로 바뀌어 있습니다. 그래도 같이 할 친구에게만 보내세요."],
	["이어지지 않으면", "모두 같은 버전인지, VPN을 껐는지 확인하고 새 코드로 다시 해 보세요. 인터넷에 따라 안 될 수도 있습니다."],
]
const PARTY_RULES := [
	["멈추지 않습니다", "창을 열어 둔 동안에도 맞을 수 있습니다."],
	["저장과 이어하기", "협력전은 웨이브를 마칠 때마다 모두의 캐릭터가 방장에게 저장됩니다. 방장이 방을 열고 저장한 판을 고르면 새 초대 코드로 모여 이어 합니다. 빠진 사람이 있어도 되고, 처음 온 사람은 팀 평균만큼의 레벨과 운명점을 받습니다. 모두 쓰러지면 저장도 사라집니다. 경쟁전과 모닥불의 배신자는 저장되지 않습니다."],
	["중도 합류", "협력전은 하는 중에도 들어올 수 있습니다. 방장이 메뉴의 친구 부르기에서 코드를 주고받으면, 웨이브가 끝날 때 합류합니다. 나갔던 사람은 하던 캐릭터로 이어 하며 놓친 웨이브의 운명점과 카드를 받고, 처음 온 사람은 팀 평균만큼의 레벨과 운명점을 받습니다. 새벽까지는 보스를 잡은 뒤에 들어옵니다. 모닥불의 배신자는 안 됩니다."],
	["성장", "경험치는 모두 똑같이 받고, 아이템과 운명점은 각자 받습니다."],
	["아이템 건네기", "가방 책에서 아이템을 고르고 던지기를 누르면 친구가 주울 수 있습니다."],
	["팀", "경쟁전에서는 방에서 이름 아래의 팀을 눌러 바꿉니다."],
	["팀 효과", "인연이 있는 인물의 스킨을 입은 사람이 한 팀에 둘 이상이면, 그 사람들의 공격력이 한 명당 1% 오릅니다. 켜진 효과는 방의 맨 위에 보입니다."],
	["기록", "경쟁전은 최고 웨이브, 도감, 시련 도전 자격에 남지 않고, %d웨이브마다 받는 YAME DICE도 없습니다. 이어 하는 협력전에 처음 온 사람은 웨이브를 하나 깨면 최고 웨이브가 적힙니다." % Balance.DICE_WAVES],
	["친구 찾기", "멀리 있는 친구는 화면 가장자리의 화살표와 이름으로 보입니다."],
	["핀", "땅을 클릭하면 그 자리에 핀이 떠서 같은 팀에게 보입니다."],
	["이모지", "숫자키로 이모지를 띄웁니다. 멀리 있는 친구에게도 보입니다."],
	["방장", "방장이 나가면 모두의 판이 끝납니다. 협력전은 마지막으로 마친 웨이브부터 이어 할 수 있고, 점령전과 술래잡기는 그때의 점수로 승패를 정합니다."],
	["결과표", "판이 끝나면 준 피해, 회복, 처치를 함께 봅니다."],
]


var _marks := VBoxContainer.new()


func _fill() -> void:
	_marks.add_theme_constant_override("separation", 8)
	_marks.position = Vector2(-112, 40)
	_book.add_child(_marks)
	_turn("basic")


## 갈래를 펼친다.
func _turn(chapter: String) -> void:
	_clear([left, right, _marks])
	for id: String in CHAPTERS:
		_marks.add_child(mark(CHAPTERS[id], id == chapter, _turn.bind(id)))
	match chapter:
		"basic":
			write(self)
		"modes":
			_write_page(self, left, "혼자", ALONE)
			_write_page(self, right, "함께", TOGETHER)
		"party":
			_write_page(self, left, "친구와 모이기", JOINING)
			_write_page(self, right, "다인전 규칙", PARTY_RULES)


static func _clear(pages: Array) -> void:
	for page: Control in pages:
		for old in page.get_children():
			page.remove_child(old)
			old.queue_free()


## 책의 두 쪽을 조작과 게임 방법으로 채운다. 도감의 조작 갈래에서도 쓴다.
static func write(book: BookScreen) -> void:
	var left := book.left
	book._heading(left, "조작")
	var change := UiKit.paper_button("키 바꾸기", _change_keys.bind(book), Vector2(120, 32))
	change.position = Vector2(PAGE.x - 120, 0)
	left.get_child(0).add_child(change)
	left.add_theme_constant_override("separation", 8)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 7)
	for line: Array in KEYS:
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 2)
		var names: Array = line[0].map(func(key): return SaveData.key_name(key) if SaveData.KEYS.has(key) else key)
		var text: String = line[1].replace("%s", SaveData.key_name("emotes"))
		var caps := UiKit.row(6, names.map(UiKit.keycap))
		caps.alignment = BoxContainer.ALIGNMENT_BEGIN
		v.add_child(caps)
		var words := book._text(text)
		var wide: float = names.reduce(func(sum, key): return sum + _wide(key) + 20.0, _wide(text)) # 20은 키 이름표의 테두리와 간격
		if wide <= PAGE.x - 16.0: # 한 줄에 들어가면 키 옆에 적는다.
			caps.add_child(words)
		else:
			v.add_child(words)
		lines.add_child(v)
	book._scroll(left, lines) # 키 이름이 길어 줄이 늘어도 쪽을 넘지 않는다.
	_write_page(book, book.right, "게임 방법", RULES)


## 한 쪽을 제목과 [굵은 글, 설명]들로 채운다.
static func _write_page(book: BookScreen, page: VBoxContainer, title: String, list: Array) -> void:
	book._heading(page, title)
	var rules := VBoxContainer.new()
	rules.add_theme_constant_override("separation", 6)
	for rule: Array in list:
		rules.add_child(book._text(rule[0], UiKit.INK, UiKit.BOLD))
		rules.add_child(book._text(rule[1]))
	book._scroll(page, rules)


## 키를 바꾸는 창을 띄우고, 닫으면 두 쪽을 새로 적는다.
static func _change_keys(book: BookScreen) -> void:
	var screen := KeyScreen.new()
	screen.closed.connect(func():
		_clear([book.left, book.right])
		write(book))
	book.add_child(screen)


static func _wide(text: String) -> float:
	return UiKit.REGULAR.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
