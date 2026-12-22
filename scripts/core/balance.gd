class_name Balance
## 난이도와 성장 수치를 모아 둔 곳. 밸런스를 바꿀 때는 이 파일만 고치면 된다.

# --- 플레이어 ---
const BASE_MOVE_SPEED := 78.0
const ATTACK_INTERVAL := 0.5
const ATTACK_RANGE := 46.0
const ATTACK_HALF_ANGLE := 70.0 ## 바라보는 방향 기준 좌우 각도(도)
const SIGHT_RADIUS := 100.0 ## 민첩 0일 때 보이는 반지름
const PICKUP_RANGE := 46.0
const HIT_INVINCIBLE_TIME := 0.35
const BASE_ZOOM := 3.0
const MP_REGEN_PER_SEC := 1.0
const WAVE_HEAL_RATIO := 0.3
const POINTS_PER_LEVEL := 5

# --- 흐트러짐 ---
const STAGGER_TIME := 5.0
const STAGGER_HP_LINES: Array[float] = [0.7, 0.4, 0.1] ## 남은 체력 비율이 이 선 아래로 내려갈 때마다 발동
const STAGGER_SPEED_MULT := 0.5
const STAGGER_SIGHT_MULT := 0.5

# --- 웨이브 ---
const SPAWN_DURATION := 12.0 ## 한 웨이브의 적이 모두 등장하는 데 걸리는 시간(초)
const MAX_ALIVE := 70


## 레벨 L에서 다음 레벨까지 필요한 경험치
static func xp_to_next(level: int) -> int:
	var n := level - 1
	return int(10.0 + 5.0 * n + 0.5 * n * n)


static func enemy_count(wave: int) -> int:
	return mini(10 + 3 * (wave - 1), 150)


static func dog_stats(wave: int) -> Dictionary:
	var n := wave - 1
	return {
		"hp": 18.0 * pow(1.13, n),
		"damage": 6.0 * pow(1.09, n),
		"speed": 54.0 * minf(1.0 + 0.015 * n, 1.6),
		"xp": 1 + int(n / 2.0),
	}
