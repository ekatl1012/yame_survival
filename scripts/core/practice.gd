class_name Practice
## 연습장: 별과 스탯을 마음대로 찍고 허수아비나 잡아 본 보스를 때려 본다.
## 아무것도 남지 않는다. 업적, 도감, 전적, YAME DICE, 보스 기록, 중간 저장을 모두 건너뛴다.

const PLAY := "practice"
const WAVES := Vector2i(10, 200) ## 고를 수 있는 세기
const STEP := 10
const CROWD := 5
const CROWD_GAP := 34.0
const FATE := 9999
const HOME := "chess" ## 허수아비가 서는 테마

static var boss := "" ## 싸울 보스(Waves.THEMES의 bosses). 비어 있으면 허수아비
static var wave := 10 ## 보스의 세기, 또는 허수아비의 체력을 정하는 웨이브
static var is_crowd := false ## 허수아비를 다섯 세운다. 하나면 보스로, 다섯이면 몹으로 친다.
static var is_full := true ## 별과 스탯을 모두 찍을 수 있을 만큼 받는다. 아니면 그 웨이브까지 온 만큼
static var kept := {} ## 지난번에 찍은 별과 스탯, 장비. 게임을 끄기 전까지 남는다.
static var kept_for := [] ## kept가 어떤 성장으로 찍은 것인지


static func is_on() -> bool:
	return Waves.play == PLAY


static func theme() -> String:
	return Waves.theme_of(boss) if boss else HOME


## 지금 고른 성장. 이것이 바뀌면 지난번에 찍은 것을 쓰지 않는다.
static func growth() -> Array:
	return [is_full] if is_full else [is_full, wave]


static func can_continue() -> bool:
	return not kept.is_empty() and kept_for == growth()


## 별과 스탯을 찍을 만큼 채워 준다. 지난번에 찍은 것이 있으면 그대로 이어 쓴다.
static func supply(player: Player) -> void:
	player.techs.is_loose = true
	if can_continue():
		_put_back(player)
	else:
		for item in Items.all():
			if SaveData.has_met("item", item.id):
				player.inventory.add(item.duplicate(true))
		if is_full:
			player.inventory.fate_points = FATE
			player.stats.points = PlayerStats.ORDER.reduce(func(sum, stat): return sum + player.stats.cap(stat) - player.stats.values[stat], 0)
		else:
			_grow(player)
	player.hp = player.stats.max_hp()
	player.mp = player.stats.max_mp()


## 그 웨이브까지 모든 몹을 잡고 왔을 때의 레벨과 운명점, 카드. 카드는 골고루 고른 것으로 친다.
static func _grow(player: Player) -> void:
	var xp := 0
	var fate := Feats.start_fate()
	for at in range(1, wave):
		xp += Balance.boss_xp(at) if at % Waves.BLOCK == 0 else Balance.enemy_count(at) * Balance.dog_stats(at).xp
		fate += Balance.WAVE_FATE_POINTS + (Balance.BOSS_FATE_POINTS if at % Waves.BLOCK == 0 else 0)
	player.stats.add_xp(xp)
	player.inventory.fate_points = fate
	var cards := Cards.LIST.filter(func(card): return not card.has("roll") and card.id != "pact")
	for i in wave - 1:
		player.stats.add_card(cards[i % cards.size()])


static func keep(player: Player) -> void:
	kept_for = growth()
	kept = {
		"stars": player.techs.opened(), "strike": player.techs.strike, "switches": player.techs.switches,
		"chosen": player.techs._chosen.keys().map(func(key): return player.techs._chosen[key].id),
		"inventory": RunSave._state(player.inventory), "stats": RunSave._state(player.stats),
	}


static func _put_back(player: Player) -> void:
	RunSave._restore_techs(player.techs, kept)
	player.take_spear()
	RunSave._apply(player.inventory, kept.inventory)
	RunSave._apply(player.stats, kept.stats)
	player.inventory.changed.emit()
