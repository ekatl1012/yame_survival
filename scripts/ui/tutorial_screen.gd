class_name TutorialScreen
extends BookScreen
## 튜토리얼: 왼쪽 쪽은 조작 키, 오른쪽 쪽은 게임 방법.

const KEYS := [ ## [조작이나 키의 글자들, 설명]
	[["move_up", "move_left", "move_down", "move_right"], "이동 (방향키도 됩니다)"],
	[["attack"], "공격. 누르고 있으면 반복"],
	[["skill_q", "skill_e", "skill_r"], "스킬. TABLE에서 열면 생김"],
	[["item_skill"], "깃털 (이카로스의 날개 장착)"],
	[["profile"], "프로필, 가방, 도감"],
	[["table"], "TABLE (스킬 테크)"],
	[["pause"], "일시정지, 창 닫기"],
	[["1", "~", "0"], "이모지 (%s 키는 목록)"],
	[["capture"], "화면 캡처"],
]
const RULES := [
	["빨간 영역을 피하세요", "적의 공격은 모두 떨어질 자리가 먼저 붉어집니다."],
	["웨이브", "적을 모두 쓰러뜨리면 다음 웨이브로 넘어갑니다. 10웨이브마다 보스가 나옵니다."],
	["성장", "레벨이 오르면 프로필에서 스탯을 올리고, 웨이브를 넘길 때마다 받는 운명점으로 TABLE의 별을 엽니다."],
	["흐트러짐", "체력이 70%, 40%, 10% 아래로 내려가거나 MP가 0이 되면 5초간 느려지고 스킬을 쓸 수 없습니다."],
	["아이템", "프로필에서 장착하거나, 추출해서 운명점이나 강화 주사위로 바꿉니다. 등급이 낮은 아이템을 바쳐 합성하면 웨이브 보상 가운데 하나가 약하게 붙습니다."],
	["YAME DICE", "시련을 깨거나 30, 60, 90...웨이브를 깨면 하나씩 받습니다. 보상 카드를 다시 굴리거나, 다음 테마를 고르거나, 히든 시련의 확률을 높이거나, 커스터마이징이나 숨은 업적의 조건을 열 때 씁니다."],
	["죽으면 처음부터", "레벨, 아이템, 운명점, 테크가 모두 사라집니다. 도감, 스킨, 커스터마이징, YAME DICE는 남습니다."],
]


func _fill() -> void:
	write(self)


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
	book._heading(book.right, "게임 방법")
	var rules := VBoxContainer.new()
	rules.add_theme_constant_override("separation", 6)
	for rule: Array in RULES:
		rules.add_child(book._text(rule[0], UiKit.INK, UiKit.BOLD))
		rules.add_child(book._text(rule[1]))
	book._scroll(book.right, rules)


## 키를 바꾸는 창을 띄우고, 닫으면 두 쪽을 새로 적는다.
static func _change_keys(book: BookScreen) -> void:
	var screen := KeyScreen.new()
	screen.closed.connect(func():
		for page: Control in [book.left, book.right]:
			for old in page.get_children():
				page.remove_child(old)
				old.queue_free()
		write(book))
	book.add_child(screen)


static func _wide(text: String) -> float:
	return UiKit.REGULAR.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
