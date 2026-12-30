class_name Sfx
extends Node
## 효과음. SaveData가 하나 만들어 둔다. 자동 로드로 두면, 받은 pck를 덮어 읽는 모바일 앱에는 그 이름이 없어 게임이 켜지지 않는다.
## 버튼 소리는 버튼마다 적지 않고, 화면에 놓이는 모든 버튼에 저절로 붙는다.

const LOUD: Array[float] = [0.0, 0.3, 0.6, 1.0] ## SaveData.sfx_volume마다의 크기
const SOUNDS := {
	"button": preload("res://assets/sfx/button.wav"),
	"xp": preload("res://assets/sfx/xp.wav"),
	"dice": preload("res://assets/sfx/dice.wav"),
	"stagger": preload("res://assets/sfx/stagger.wav"),
	"clear": preload("res://assets/sfx/clear.wav"),
}
const GAP := {"xp": 70, "button": 40} ## 같은 소리가 겹쳐 시끄럽지 않게 두는 사이(밀리초)
const GAP_ELSE := 200
const VOICES := 8 ## 한꺼번에 나는 소리의 수

static var _me: Sfx

var _voices: Array[AudioStreamPlayer] = []
var _last := {} ## 소리 -> 마지막으로 난 때(밀리초)
var _next := 0


func _ready() -> void:
	_me = self
	process_mode = PROCESS_MODE_ALWAYS
	for i in VOICES:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		_voices.append(voice)
	get_tree().node_added.connect(_on_node)


func _on_node(node: Node) -> void:
	if node is BaseButton and not node.pressed.is_connected(_on_press):
		node.pressed.connect(_on_press)


func _on_press() -> void:
	play("button")


## 소리를 냈으면 true. 꺼 두었거나 방금 난 소리면 내지 않는다.
static func play(id: String) -> bool:
	return _me != null and _me._play(id)


func _play(id: String) -> bool:
	var loud := LOUD[SaveData.sfx_volume]
	var now := Time.get_ticks_msec()
	if loud == 0.0 or now - int(_last.get(id, -9999)) < int(GAP.get(id, GAP_ELSE)):
		return false
	_last[id] = now
	var voice := _voices[_next]
	_next = (_next + 1) % VOICES
	voice.stream = SOUNDS[id]
	voice.volume_db = linear_to_db(loud)
	voice.play()
	return true


## 누를 때마다 크기가 바뀌는 버튼
static func button(width: int) -> Button:
	var b := UiKit.button(_text(), Callable(), width)
	b.pressed.connect(func():
		SaveData.set_sfx_volume(posmod(SaveData.sfx_volume - 1, LOUD.size()))
		b.text = _text())
	return b


static func _text() -> String:
	return "효과음: " + SkinSong.NAMES[SaveData.sfx_volume]
