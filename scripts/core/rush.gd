class_name Rush
## 연속 보스전: 잡몹 없이, 깨 본 보스를 차례로 상대한다. 보스 하나가 웨이브 하나이고, 웨이브의 수는 보스의 세기를 나타낸다.
## 건너뛴 웨이브에서 얻었을 경험치와 운명점, 아이템은 그때그때 채워 준다.

const FIRST := 10 ## 첫 보스의 세기(웨이브)
const STEP := 5 ## 보스를 하나 잡을 때마다 다음 보스가 이만큼 뒤 웨이브의 세기로 나온다.
const FIRST_ITEMS := 3


static func is_on() -> bool:
	return Waves.play == "rush"


## 한 번이라도 잡아 본 보스들. [테마, 보스]. 둘이 함께 나오는 조는 둘 다 잡아 봐야 한다.
static func beaten() -> Array:
	var list := []
	for theme: String in Waves.THEMES:
		for kind: String in Waves.THEMES[theme].bosses:
			if Array(kind.split("+")).all(func(boss): return SaveData.wins(boss) > 0):
				list.append([theme, kind])
	return list


static func order() -> Array:
	var list := beaten()
	list.shuffle()
	return list


## 그 웨이브가 몇 번째 보스인지. 0부터
static func index(wave: int) -> int:
	return maxi((wave - FIRST) / STEP, 0)


## 이 보스 앞에서 새 묶음이 시작되었는지. 첫 보스는 1웨이브부터 온 것으로 친다.
static func enters_block(wave: int) -> bool:
	return is_on() and (wave <= FIRST or range(wave - STEP + 1, wave + 1).any(Waves.starts_block))


## 다음 보스 앞에서 채워 주는 것. 건너뛴 웨이브에서 얻었을 만큼
## is_crushed: 퀸의 마지막 판 뒤집기에 맞았다. 그 피해까지 회복해 버리면 맞지 않은 것과 같아서, 깎인 만큼은 남긴다.
static func supply(player: Player, next: int, is_crushed := false) -> void:
	var is_first := next <= FIRST
	var xp := 0
	for wave in range(1 if is_first else next - STEP + 1, next):
		xp += Balance.enemy_count(wave) * Balance.dog_stats(wave).xp
		player.inventory.fate_points += Balance.WAVE_FATE_POINTS
	player.stats.add_xp(roundi(xp))
	for i in FIRST_ITEMS if is_first else 1:
		player.inventory.add(Items.roll(Waves.pick_theme()))
	player.heal(maxf(player.stats.max_hp() * (1.0 - Queen.LAST_RATIO if is_crushed else 1.0) - player.hp, 0.0))
	player.restore_mp(1.0)
