class_name BossMotion
extends Sprite2D
## 보스의 이어지는 동작. 예고하는 동안 천천히 힘을 모으고, 공격이 떨어지는 순간 한 번에 휘두른 뒤 자세를 거둔다.
## 그림(assets/sprites/move_<보스>.png)은 한 줄이 동작 하나이고, 마지막 줄은 걷기 6장면과 서서 숨쉬기 8장면이다.
## 빈 양옆과 위쪽은 잘라 두어 칸의 크기가 그림마다 다르다. 가로의 가운데와 바닥이 기준이다.

const COLUMNS := 16
const WIND := 7 ## 준비하는 장면의 수
const HIT := 6 ## 휘두르는 장면의 수. 나머지는 거두는 장면
const HIT_STEP := 0.042 ## 휘두르는 장면 하나의 시간(초)
const HIT_AT := 2 ## 휘두르는 장면 가운데 무기가 닿는 장면
const HOLD := 0.1 ## 휘두른 자세로 멈춰 있는 시간(초)
const REST_STEP := 0.055
const LOOP_KEEP := 0.3 ## hold()를 다시 부르지 않아도 되풀이를 이어 가는 시간(초). 불줄기의 박자보다 길어야 한다.
const DRAW_PART := 0.45 ## 예고의 이만큼 안에 무기를 꺼내고, 남은 시간에 힘을 모은다.
const DRAW_FRAMES := 4
const WALK_FRAMES := 6
const WALK_STEP := 0.085
const STROLL := {"jagong": 0.13, "jaro": 0.13, "yoru": 0.13} ## 천천히 걷는 그림의 걷는 장면 하나의 시간(초)
const BREATH_FRAMES := 8
const BREATH_STEP := 0.16
const FOOT := 20.0 ## 그림의 바닥에서 발까지의 도트 수
const LOW := {"shinwoo": 30.0, "jagong": 16.0, "jaro": 27.0, "yoru": 30.0} ## 무기가 발보다 더 아래로 내려오는 그림

## 그림마다 위에서부터 들어 있는 동작의 이름. 마지막 줄(걷기와 서기)은 적지 않는다.
const ROWS := {
	"arganess": ["flame", "inferno", "wheel", "lattice", "lattice2", "pyre"],
	"werna_sheep": ["bell", "bell_up", "bell_down", "wrap", "wrap_up", "wrap_down", "wool", "bloom", "stitch", "stitch2", "stitch3", "guard"],
	"arganess_londinium": ["flame", "inferno", "wheel", "lattice", "lattice2", "pyre", "cigar", "cigar2", "cigar3", "flame_up", "flame_down"],
	"argia": ["whack", "whack2", "mud", "train", "train2"],
	"argia_hell": ["whack", "whack2", "mud", "ride", "ride2"],
	"ceres": ["bang", "pop", "works", "rapid", "rapid2", "holy", "reload", "pull"],
	"damyeon": ["ray", "step", "meteor", "branch", "page", "pray", "rise", "ao", "aka", "unveil"],
	"eka": ["whip", "whip2", "grasp", "bond", "swan", "swan2"],
	"gayeomae": ["cut", "cut2", "cut3", "curtain", "pierce", "cage"],
	"ieum": ["gold", "crossing", "shot", "carry", "beat", "beat2", "swell", "finale", "arpeggio"],
	"jogam": ["slam", "stomp", "stomp2", "jab", "jab2", "jab3", "clock", "tick", "tock"],
	"jogam_vigil": ["slam", "stomp", "stomp2", "jab", "jab2", "jab3", "wing", "wing2", "staff"],
	"vigil_follower": ["stab", "stab2"],
	"luna": ["slash", "beam", "burst", "shards", "unlock", "mirror", "warp", "stab", "unveil", "medusa", "gaze"],
	"sienaid": ["slash", "slash2", "wave", "seal", "breath", "bless", "inferno", "gungnir", "heal", "field", "catch", "stun", "fall", "rise"],
	"sienaid_despair": ["slash", "slash2", "flurry", "wave", "seal", "breath", "bless", "inferno", "gungnir", "heal", "field", "catch"],
	"do": ["draw", "release", "step", "turn", "appear"],
	"do_despair": ["draw", "release", "step", "turn", "appear"],
	"siren_yukino": ["flow", "cut", "tide", "swan", "song", "spear", "spear2", "teleport", "requiem", "strait", "rise"],
	"vector": ["blade", "spear", "shot", "prison", "ripper", "ripper2", "pools", "rain", "wall", "summon", "wave"],
	"dabi": ["toss", "spread", "run", "inferno", "sink", "ignite", "unstable"],
	"pilhyeon": ["chop", "slash", "stab", "throw", "dagger", "shade", "shot", "whisper", "note", "araya"],
	"rei": ["twin", "twin2", "stab", "body", "block", "throw", "catch", "lines", "lines2", "quirk"],
	"ruen": ["axe", "stiletto", "bastard", "maul", "rapier", "greatsword", "chain", "cone", "scythe", "fork", "spoon"],
	"ruhen": ["ram", "harden", "burst", "quake"],
	"seolui": ["yuk1", "yuk2", "yuk3", "sakjal", "scabbard", "dance", "dance2", "plunge", "breath", "petals"],
	"seonghyeon": ["crush", "slam", "suplex", "guard", "quake", "cut"],
	"jinyeong": ["iai", "crescent", "crescent2", "call", "burst", "fan", "flow", "wheel", "shrink", "aura"],
	"yehyeon": ["cut", "stab", "flame", "verdict", "time", "rampage", "rampage2", "butcher", "rage", "advent", "myeol", "sal"],
	"mable": ["cut", "cut2", "parry", "stab", "hide", "rise", "shred", "shred2", "awe"],
	"riche": ["smash", "sweep", "pendant", "pendant2", "knowledge", "kynee", "daze", "boast"],
	"riche_yellow": ["smash", "sweep", "pendant", "pendant2", "knowledge", "kynee", "daze", "boast", "shut"],
	"callisto": ["dissect", "rib", "bathe", "melody", "melody2", "melody3", "summon", "closing"],
	"cheonhye": ["cut", "cut2", "song", "fleet", "dash", "three", "three2", "three3", "pacheon", "sky", "daze"],
	"timje": ["cut", "cut2", "cut3", "arts", "charge", "charge2", "burst", "burst2", "lance", "guard", "shard", "voice"],
	"anastasia": ["shot", "focus", "duel", "duel2", "heart", "support", "aim", "heartaim", "smoke", "bash", "kick"],
	"anastasia_commander": ["shot", "focus", "duel", "duel2", "heart", "support", "aim", "heartaim", "smoke", "bash", "kick", "duel_up", "duel2_up", "duel_down", "duel2_down"],
	"yongin": ["slash", "slash2", "axe", "stiletto", "bastard", "maul", "rapier", "greatsword", "chain", "cone", "scythe", "thunder", "breath", "zero", "dash", "iai", "daze"],
	"sisya": ["cut", "cut2", "cross", "prelude", "lunch", "requiem"],
	"eloise": ["shot", "over", "form", "merge", "fall", "maze", "weave"],
	"shinwoo": ["pierce", "cleave", "rend", "space", "mace", "draw", "shots", "burst", "hole", "thorn", "one", "two", "three", "daze", "sword"],
	"jagong": ["ji", "quick", "plan", "star", "hush", "oh", "read", "daze"],
	"jaro": ["zon", "sunbo", "pyo", "chuk", "howi", "nun", "unhae", "daze"],
	"yoru": ["iyeon", "samyeon", "muhyeong", "jeolmyeong", "gonggan", "sunap", "daze"],
	"remiel": ["cut", "cut2", "flash", "blood", "family", "harpoon", "border", "exist", "moon", "kneel"],
	"sila": ["hwa", "hyeol", "geom", "gi", "stage"],
	"taehyeon": ["stab", "sweep", "bite", "thorn", "veil", "chain", "rain", "charge", "allure", "fly"],
	"taesun": ["cross", "cross2", "appear", "aid", "release", "throw", "rain"],
	"tanu": ["yap", "slam", "pound", "bullseye", "unseal"],
	"trent": ["resonance", "accel", "accel2", "accel_end", "rondo", "rondo2", "cross"],
	"matthias": ["come", "come2", "spin", "fun", "stamp", "unwrap", "unwrap2", "unwrap3", "throw", "rush"],
	"valentina": ["colpi", "colpi2", "coniglio", "elefante", "elefante2", "elefante_end", "disposal", "disposal2", "cervo", "cervo2"],
	"werna": ["bell", "wrap", "wool", "bloom", "stitch", "needle", "guard"],
	"yami": ["step", "breath", "breath2", "danji", "draw", "whirl"],
	"yukino": ["souls", "souls2", "shadow", "domain", "eclipse", "closing"],
	"rin": ["web", "barbed", "dust", "spike", "beads", "recall", "crush", "girder", "sweep"],
	"unru": ["galla", "galla2", "galla3", "snail", "heaven", "copy", "exist", "bloom"],
	"sword": ["cleave"],
	"spear": ["thrust"],
	"hammer": ["slam"],
	"knight": ["lance", "travel"],
	"bishop": ["coward", "split"],
	"rook": ["jab", "beat", "stone", "guard"],
}

enum Stage { NONE, WIND, HIT, REST, PLAY }

var moves: Array[String] = [] ## 그림의 줄 순서대로 적은 동작의 이름
var hold_time := HOLD
var rest_step := REST_STEP
var _held := 0.0 ## 되풀이를 이어 갈 남은 시간(초)
var loop := -1 ## 누르고 있는 동안 되풀이할 첫 장면. 음수면 마지막 장면에서 멈춘다.
var foot := FOOT
var walk_step := WALK_STEP
var stalls := {} ## 닿는 장면에서 더 멈춰 있는 시간(초). 무겁게 휘두르는 동작에 쓴다.
var forms: ArayaForms ## 글리치와 함께 여러 모습이 섞여 나오는 몸(아라야). 없으면 null
var rest_move := "" ## 마지막 줄 대신 걷고 서는 데 쓰는 줄. 비어 있으면 마지막 줄

var _stage := Stage.NONE
var _is_plain := false ## 휘두르는 장면에 그려진 칼빛, 빛줄기, 창을 건너뛰고 곧바로 휘두른 자세가 된다. 겨눈 방향으로 따로 그리는 기술에 쓴다.
var _row := 0
var _time := 0.0
var _wind := 1.0 ## 힘을 모으는 시간(초)
var _idle := 0.0
var _first := 0 ## 이어서 보여주는 줄에서 처음 장면
var _is_swaying := false ## 처음 장면과 마지막 장면 사이를 오가는지


func _init(sheet: Texture2D, names: Array) -> void:
	moves.assign(names)
	hframes = COLUMNS
	vframes = names.size() + 1
	texture = sheet
	foot = LOW.get(ROWS.find_key(names), FOOT)
	walk_step = STROLL.get(ROWS.find_key(names), WALK_STEP)
	_stand()
	texture_changed.connect(_stand)


## 그림마다 빈 위쪽을 잘라 낸 만큼이 달라서, 그림이 바뀔 때마다 발을 원점에 맞춘다.
func _stand() -> void:
	if texture:
		offset = Vector2(0, foot - texture.get_height() / float(vframes) / 2.0)


## 동작을 준비한다. time초 뒤에 land()가 불린다.
func wind(move: String, time: float, is_plain := false) -> void:
	_is_plain = is_plain
	_row = moves.find(move)
	_stage = Stage.WIND
	_time = 0.0
	_wind = maxf(time, 0.05)


## 준비한 동작과 상관없이 곧바로 그 동작으로 휘두른다. 여러 번 이어 베거나 다른 공격이 끼어들 때 쓴다.
func strike(move: String, is_plain := false) -> void:
	_is_plain = is_plain
	_row = moves.find(move)
	_stage = Stage.HIT
	_time = 0.0


## 휘두르기 시작한 동작의 앞 장면 몇 개를 건너뛴다.
func skip(frames: int) -> void:
	_time = frames * HIT_STEP
	step(0.0, false)


## 휘두른 자세를 그대로 이어 간다. 계속 나가는 공격이 끝날 때까지 부른다.
func hold(move: String) -> void:
	if _stage != Stage.HIT or _row != moves.find(move):
		strike(move)
	if loop < 0:
		_time = minf(_time, HIT * HIT_STEP)
	_held = LOOP_KEEP


## 공격이 떨어졌다.
func land() -> void:
	if _stage != Stage.NONE:
		_stage = Stage.HIT
		_time = 0.0


## 한 줄을 time초에 걸쳐 고르게 보여주고 마지막 장면에서 멈춘다. is_swaying이면 first부터 끝까지를 오간다.
func play(move: String, time: float, first := 0, is_swaying := false) -> void:
	_row = moves.find(move)
	_stage = Stage.PLAY
	_time = 0.0
	_wind = maxf(time, 0.05)
	_first = first
	_is_swaying = is_swaying


func stop() -> void:
	_stage = Stage.NONE


func is_acting() -> bool:
	return _stage != Stage.NONE


## 지금 보이는 동작의 이름. 걷거나 서 있으면 빈 문자열
func move_name() -> String:
	return moves[_row] if is_acting() and _row < moves.size() else ""


func step(delta: float, is_walking: bool) -> void:
	_time += delta
	_held -= delta
	_idle += delta
	var column := 0
	match _stage:
		Stage.WIND:
			var part := _time / _wind
			if part < DRAW_PART:
				column = int(part / DRAW_PART * DRAW_FRAMES)
			else:
				column = mini(DRAW_FRAMES + int((part - DRAW_PART) / (1.0 - DRAW_PART) * (WIND - DRAW_FRAMES)), WIND - 1)
		Stage.HIT:
			if loop >= 0 and _held > 0.0 and _time >= HIT * HIT_STEP:
				_time -= (HIT - loop) * HIT_STEP
			var stall: float = stalls.get(moves[_row], 0.0) if _row >= 0 and _row < moves.size() else 0.0
			var at := HIT_STEP * (HIT_AT + 0.99)
			var passed := _time if _time < at else maxf(at, _time - stall)
			column = WIND + mini(int(passed / HIT_STEP), HIT - 1)
			if _is_plain:
				column = WIND - 1 if _time < HIT_STEP else WIND + HIT
			if _time >= HIT * HIT_STEP + hold_time + stall:
				_stage = Stage.REST
				_time = 0.0
		Stage.REST:
			column = WIND + HIT + int(_time / rest_step)
			if column >= COLUMNS:
				_stage = Stage.NONE
		Stage.PLAY:
			var part := pingpong(_time / _wind, 1.0) if _is_swaying else minf(_time / _wind, 1.0)
			column = mini(_first + int(part * (COLUMNS - _first)), COLUMNS - 1)
	if _stage == Stage.NONE:
		_row = moves.size() if rest_move.is_empty() else moves.find(rest_move)
		column = int(_idle / walk_step) % WALK_FRAMES if is_walking else WALK_FRAMES + int(_idle / BREATH_STEP) % BREATH_FRAMES
	frame_coords = Vector2i(column, _row)
	if forms:
		forms.step(delta, self)
