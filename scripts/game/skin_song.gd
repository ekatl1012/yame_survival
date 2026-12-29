class_name SkinSong
extends AudioStreamPlayer
## 스킨의 노래: 이 판에 노래가 있는 스킨(Skins.LIST의 song)을 입은 사람이 있으면 모두에게 되풀이해 들린다. 멈춘 동안에도 이어진다.

const LOUD: Array[float] = [0.0, 0.2, 0.45, 0.8] ## SaveData.song_volume마다의 크기
const NAMES: Array[String] = ["끔", "작게", "보통", "크게"]
const LOOK_EVERY := 0.5 ## 누가 입고 있는지 다시 보는 사이(초)

var song := "" ## 지금 나오는 노래의 경로

var _game: Game
var _left := 0.0


func _init(game: Game) -> void:
	_game = game
	process_mode = PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		_left = LOOK_EVERY
		_choose()


## 내 스킨의 노래가 먼저고, 없으면 팀원의 것
func _choose() -> void:
	var people: Array[Player] = [_game.player]
	if _game.coop:
		people = _game.coop.everyone()
	var next := ""
	for one in people:
		next = Skins.find(one.hero.own_costume()).get("song", "")
		if next:
			break
	if next != song:
		song = next
		stream = load(song) if song else null
		if stream:
			(stream as AudioStreamOggVorbis).loop = true
	_tune()


func _tune() -> void:
	var loud := LOUD[SaveData.song_volume]
	volume_db = linear_to_db(maxf(loud, 0.0001))
	if stream == null or loud == 0.0:
		stop()
	elif not playing:
		play()


## 노래가 있는 판에서만 메뉴에 두는, 누를 때마다 크기가 바뀌는 버튼
func button(width: int) -> Button:
	var b := UiKit.button(_text(), Callable(), width)
	b.pressed.connect(func():
		SaveData.set_song_volume(posmod(SaveData.song_volume - 1, LOUD.size()))
		b.text = _text()
		_tune())
	return b


func _text() -> String:
	return "노래: " + NAMES[SaveData.song_volume]
