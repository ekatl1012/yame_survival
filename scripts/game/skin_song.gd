class_name SkinSong
extends Node
## 스킨과 보스의 노래. 이 판에 노래가 있는 스킨(Skins.LIST의 song)을 입은 사람이 있으면 모두에게 되풀이해 들린다. 멈춘 동안에도 이어진다.
## 노래가 있는 보스(BOSSES)와 싸우는 동안에는 보스의 노래가 대신 나온다. 노래가 바뀔 때는 앞의 것이 작아지며 겹치고, 돌아온 노래는 듣던 자리부터 이어진다.

const LOUD: Array[float] = [0.0, 0.2, 0.45, 0.8] ## SaveData.song_volume마다의 크기
const NAMES: Array[String] = ["끔", "작게", "보통", "크게"]
const LOOK_EVERY := 0.5 ## 누가 입고 있는지 다시 보는 사이(초)
const FADE := 2.0 ## 앞뒤 노래가 겹치는 시간(초)
## 보스(Waves.THEMES의 bosses에 적힌 대로, 둘이 함께면 +로 이은 것) -> 노래. 여럿이면 남은 체력이 PARTS 아래로 내려갈 때마다 다음 것으로 넘어간다.
## 끝과 처음이 바로 이어지는 ogg여야 한다.
const BOSSES := {
	"ruen": ["res://assets/music/boss_ruen_1.ogg", "res://assets/music/boss_ruen_2.ogg", "res://assets/music/boss_ruen_3.ogg"],
	"valentina": ["res://assets/music/boss_valentina.ogg"],
	"matthias": ["res://assets/music/boss_matthias.ogg"],
	"callisto": ["res://assets/music/boss_callisto_1.ogg", "res://assets/music/boss_callisto_2.ogg", "res://assets/music/boss_callisto_3.ogg"],
	"sienaid+do": ["res://assets/music/boss_sienaid.ogg"],
	"ruhen+arganess": ["res://assets/music/boss_arganess.ogg"],
	"werna+ceres": ["res://assets/music/boss_werna.ogg"],
	"damyeon": ["res://assets/music/boss_damyeon.ogg"],
	"rin": ["res://assets/music/boss_rin.ogg"],
	"tanu+taesun": ["res://assets/music/boss_tanu.ogg"],
	"yukino+trent": ["res://assets/music/boss_yukino.ogg"],
	"pilhyeon": ["res://assets/music/boss_pilhyeon.ogg"],
	"mable": ["res://assets/music/boss_mable.ogg"],
	"sila": ["res://assets/music/boss_sila.ogg"],
	"seolui+seonghyeon": ["res://assets/music/boss_seolui.ogg"],
	"eka+ieum": ["res://assets/music/boss_eka.ogg"],
	"argia+gayeomae": ["res://assets/music/boss_argia.ogg"],
	"rei": ["res://assets/music/boss_rei.ogg"],
	"jinyeong": ["res://assets/music/boss_jinyeong.ogg"],
	"luna": ["res://assets/music/boss_luna.ogg"],
	"taehyeon": ["res://assets/music/boss_taehyeon.ogg"],
	"siren_yukino": ["res://assets/music/boss_siren_yukino.ogg"],
	"cheonhye": ["res://assets/music/boss_cheonhye.ogg"],
	"vector+dabi": ["res://assets/music/boss_vector.ogg"],
	"yehyeon": ["res://assets/music/boss_yehyeon.ogg"],
	"remiel": ["res://assets/music/boss_remiel.ogg"],
	"jogam+yami": ["res://assets/music/boss_jogam.ogg"],
	"queen": ["res://assets/music/boss_queen.ogg"],
	"unru": ["res://assets/music/boss_unru.ogg"],
	"riche": ["res://assets/music/boss_riche.ogg"],
	"jaro+jagong": ["res://assets/music/boss_jaro.ogg"],
}
## 끝난 뒤 처음이 아니라 이 자리(초)로 돌아가는 노래. 끝나 가는 소리에 처음이 이미 겹쳐 있다.
const AGAIN := {
	"res://assets/music/boss_sienaid.ogg": 5.0,
	"res://assets/music/boss_arganess.ogg": 5.0,
	"res://assets/music/boss_werna.ogg": 5.0,
	"res://assets/music/boss_damyeon.ogg": 5.0,
	"res://assets/music/boss_rin.ogg": 5.0,
	"res://assets/music/boss_tanu.ogg": 5.0,
	"res://assets/music/boss_yukino.ogg": 5.0,
	"res://assets/music/boss_pilhyeon.ogg": 5.0,
	"res://assets/music/boss_mable.ogg": 5.0,
	"res://assets/music/boss_sila.ogg": 5.0,
	"res://assets/music/boss_seolui.ogg": 5.0,
	"res://assets/music/boss_eka.ogg": 5.0,
	"res://assets/music/boss_argia.ogg": 5.0,
	"res://assets/music/boss_rei.ogg": 5.0,
	"res://assets/music/boss_jinyeong.ogg": 5.0,
	"res://assets/music/boss_luna.ogg": 5.0,
	"res://assets/music/boss_taehyeon.ogg": 5.0,
	"res://assets/music/boss_siren_yukino.ogg": 5.0,
	"res://assets/music/boss_cheonhye.ogg": 5.0,
	"res://assets/music/boss_vector.ogg": 5.0,
	"res://assets/music/boss_yehyeon.ogg": 5.0,
	"res://assets/music/boss_remiel.ogg": 5.0,
	"res://assets/music/boss_jogam.ogg": 5.0,
	"res://assets/music/boss_queen.ogg": 5.0,
	"res://assets/music/boss_unru.ogg": 5.0,
	"res://assets/music/boss_riche.ogg": 5.0,
	"res://assets/music/boss_jaro.ogg": 5.0,
}
const PARTS: Array[float] = [0.5, 0.25] ## 보스의 남은 체력(비율)이 이 아래면 다음 노래
const BACK := 0.05 ## 체력이 다시 차서 이만큼 넘어서면 앞의 노래로 돌아간다.

var song := "" ## 지금 나오는 노래의 경로
var now := AudioStreamPlayer.new()

var _old := AudioStreamPlayer.new() ## 작아지고 있는 앞의 노래
var _mix := 1.0 ## 겹치는 정도. 1이면 지금 노래만 들린다.
var _heard := {} ## 노래 -> 듣던 자리(초)
var _boss := "" ## 노래를 틀어 준 보스
var _part := 0
var _kept: Array = [] ## 이 보스전에서 쓸 노래. 넘어갈 때 끊기지 않게 미리 불러 둔다.
var _game: Game
var _left := 0.0


func _init(game: Game) -> void:
	_game = game
	process_mode = PROCESS_MODE_ALWAYS
	add_child(now)
	add_child(_old)


func _process(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		_left = LOOK_EVERY
		_choose()
	if _mix < 1.0:
		_mix = minf(_mix + delta / FADE, 1.0)
		_tune()
		if _mix >= 1.0:
			_old.stop()


## 보스의 노래가 먼저고, 그다음은 내 스킨의 노래, 없으면 팀원의 것
func _choose() -> void:
	var next := _boss_song()
	if next == "":
		var people: Array[Player] = [_game.player]
		if _game.coop:
			people = _game.coop.everyone()
		for one in people:
			next = Skins.find(one.hero.own_costume()).get("song", "")
			if next:
				break
	if next != song or next and now.stream == null and Songs.open(next): # 틀려던 노래를 이제 받았을 때도
		_change(next)


func _boss_song() -> String:
	var kind := _game.fought()
	if not BOSSES.has(kind):
		kind = ""
	if kind != _boss: # 다음에 만나면 처음부터 듣는다.
		for path: String in BOSSES.get(_boss, []) + BOSSES.get(kind, []):
			_heard.erase(path)
		_boss = kind
		_part = 0
		_kept = BOSSES.get(kind, []).map(func(path): return Songs.open(path))
	if kind == "":
		return ""
	var hp := 0.0
	var most := 0.0
	for person in _game.bosses():
		hp += maxf(person.hp, 0.0)
		most += person.max_hp
	var ratio := hp / most if most > 0.0 else 1.0
	while _part < PARTS.size() and ratio < PARTS[_part]:
		_part += 1
	while _part > 0 and ratio > PARTS[_part - 1] + BACK:
		_part -= 1
	return BOSSES[kind][mini(_part, BOSSES[kind].size() - 1)]


func _change(next: String) -> void:
	if now.playing:
		_heard[song] = now.get_playback_position()
	var was := _old
	_old = now
	now = was
	song = next
	now.stop()
	now.stream = Songs.open(song) if song else null
	if now.stream:
		(now.stream as AudioStreamOggVorbis).loop = true
		(now.stream as AudioStreamOggVorbis).loop_offset = AGAIN.get(song, 0.0)
	_mix = 0.0 if _old.playing else 1.0
	_tune()


func _tune() -> void:
	var loud := LOUD[SaveData.song_volume]
	now.volume_db = linear_to_db(maxf(loud * sin(_mix * PI / 2.0), 0.0001))
	_old.volume_db = linear_to_db(maxf(loud * cos(_mix * PI / 2.0), 0.0001))
	if loud == 0.0:
		_old.stop()
	if now.stream == null or loud == 0.0:
		if now.playing:
			_heard[song] = now.get_playback_position()
		now.stop()
	elif not now.playing:
		now.play(_heard.get(song, 0.0))


## 누를 때마다 크기가 바뀌는 버튼
func button(width: int) -> Button:
	var b := UiKit.button(_text(), Callable(), width)
	b.pressed.connect(func():
		SaveData.set_song_volume(posmod(SaveData.song_volume - 1, LOUD.size()))
		b.text = _text()
		_tune())
	return b


func _text() -> String:
	return "노래: " + NAMES[SaveData.song_volume]
