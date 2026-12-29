class_name Dawn
extends Node
## 새벽까지: 웨이브 사이의 쉬는 시간 없이 몹이 몰려오고, 정해진 시간마다 보스가 나온다. 해가 뜰 때까지 버티면 이긴다.
## 웨이브의 수는 시간이 갈수록 오르는 세기로만 쓴다. 보스와 싸우는 동안에도 시간은 가고, 보스를 잡고 카드를 고르는 동안에는 멈춘다.
## 시간은 저마다 재고, 세기가 바뀔 때마다 방장의 것에 맞춘다.

var clock := 0.0 ## 버틴 시간(초)
var since := 0.0 ## 지금 묶음이 시작된 때. 세계수를 부숴 보스를 일찍 잡았으면 그만큼 이르다.
var given := 0 ## 지금까지 받은 카드의 수

var _game: Game
var _was_warned := false


func _init(game: Game) -> void:
	_game = game


## 다인전: 해가 뜬 것은 방장이 알린다.
func join(coop: Coop) -> void:
	coop.listen("dawn_up", func(from: int, _args: Array):
		if from == 1 and not coop.is_host():
			clock = Balance.DAWN_TIME
			_game.greet_dawn())


## 해가 뜰 때까지 남은 시간(초)
func left() -> int:
	return ceili(Balance.DAWN_TIME - clock)


## 동틀 무렵에 하늘이 밝아 오는 정도. 0부터 1
func light() -> float:
	return clampf(1.0 - (Balance.DAWN_TIME - clock) / Balance.DAWN_LIGHT, 0.0, 1.0)


## 지금 시각의 세기. 보스가 나올 때가 지났으면 보스의 웨이브
func wave_now(wave: int) -> int:
	var met := wave / Waves.BLOCK ## 이미 나온 보스의 수
	if met < mini(int(clock / Balance.DAWN_BOSS_EVERY), Balance.DAWN_BOSSES):
		return (met + 1) * Waves.BLOCK
	if Waves.is_boss(wave):
		since = minf(clock, met * Balance.DAWN_BOSS_EVERY)
	var until := minf((met + 1) * Balance.DAWN_BOSS_EVERY, Balance.DAWN_TIME)
	var slice := int((clock - since) / maxf(until - since, 1.0) * (Waves.BLOCK - 1))
	return met * Waves.BLOCK + 1 + mini(slice, Waves.BLOCK - 2)


## 세기가 한 번 오르기까지의 시간
static func slice_time() -> float:
	return Balance.DAWN_BOSS_EVERY / (Waves.BLOCK - 1)


func step(delta: float) -> void:
	if not _game.is_fighting():
		return
	clock = minf(clock + delta, Balance.DAWN_TIME)
	var due := int(clock / Balance.DAWN_CARD_EVERY)
	if due > given:
		_game.card_debt += due - given
		given = due
	if light() > 0.0:
		_game.refresh_darkness()
	var met := _game.wave / Waves.BLOCK
	var until := (met + 1) * Balance.DAWN_BOSS_EVERY - clock
	if _game.boss == null and met < Balance.DAWN_BOSSES and until <= Balance.DAWN_WARN and until > 0.0:
		if not _was_warned:
			_game.notice("곧 보스가 나타납니다")
		_was_warned = true
	else:
		_was_warned = false
	if _game.is_led_by_other():
		return
	if clock >= Balance.DAWN_TIME:
		if _game.coop:
			Party.now.tell("dawn_up")
		_game.greet_dawn()
	elif not Waves.is_boss(_game.wave):
		var next := wave_now(_game.wave)
		if next != _game.wave:
			_game.turn_dawn(next)
