class_name Balance
## 난이도와 성장 수치를 모아 둔 곳. 밸런스를 바꿀 때는 이 파일만 고치면 된다.

# --- 플레이어 ---
const BASE_MOVE_SPEED := 78.0
const STRIKE_COOLDOWN := {"bang": 1.0, "basic": 2.0, "cleave": 3.0, "thrust": 3.0, "slam": 3.0, "coward": 2.0, "jab": 1.5, "lance": 2.0,
	"step": 2.5, "whack": 2.0, "whip": 2.5, "clock": 2.0, "cloud": 2.5, "gold": 2.0,
	"yap": 2.0, "flame": 1.5, "ram": 2.5, "soul": 2.5, "resonance": 2.0, "holy": 2.5, "manifest": 2.5, "galla": 2.0, "fork_spoon": 1.5, "ray": 2.5, "knife": 2.0, "knife_slash": 2.0, "knife_stab": 2.0,
	"yukhap": 2.5, "yukhap_stab": 2.5, "yukhap_cut": 2.5, "crush": 2.0, "blood_lance": 2.0, "blood_sweep": 2.0, "iron_wire": 2.0, "twin_blades": 2.0, "good_faith": 2.5, "face_it": 2.0, "colpi": 3.0} ## SPACE 공격마다의 쿨타임(초)
const ATTACK_RANGE := 46.0
const ATTACK_HALF_ANGLE := 70.0 ## 바라보는 방향 기준 좌우 각도(도)
const THRUST_REACH := 1.7 ## 내려찌르기가 닿는 거리(공격 범위의 배수)
const THRUST_HALF_WIDTH := 11.0
const SLAM_FORWARD := 0.55 ## 내려찍기의 중심이 앞으로 나간 거리(공격 범위의 배수)
const SLAM_RADIUS := 0.8 ## 내려찍기의 반지름(공격 범위의 배수)
const COWARD_SPEED_TIME := 2.0 ## 이 비겁한...!을 쓴 뒤 빨라지는 시간(초)
const COWARD_SPEED_MULT := 1.1
const SPLIT_AGILITY := 10 ## 좌우로 갈라 내려찍기를 쓴 웨이브 동안 오르는 민첩. 웨이브마다 한 번만 오른다.
const SPLIT_ANGLE := 45.0 ## 앞에서 좌우로 갈라지는 각도(도)
const SPLIT_REACH := 0.95 ## 갈라진 두 충격의 중심까지 거리(공격 범위의 배수)
const SPLIT_RADIUS := 1.0 ## 두 충격 각각의 반지름(공격 범위의 배수)
const SPLIT_KNOCKBACK := 420.0
const FIRST_WAVE_RAISE := 25 ## 피앙게토, 캐슬링, 포크: 1의 자리가 1인 웨이브를 마칠 때마다 오르는 스탯
const FIANCHETTO_CHANCE := 0.1
const FIANCHETTO_DELAY := 0.25 ## SPACE 스킬이 다시 나가기까지의 시간(초)
const HARDEN_MAX := 5 ## 굳음
const HARDEN_MIN_DAMAGE := 1.0 ## 굳음으로 줄어도 이만큼은 받는다.
const BEAT_FORWARD := 0.6 ## 쳐죽임의 중심이 앞으로 나간 거리(공격 범위의 배수)
const BEAT_RADIUS := 0.75
const STONE_RADIUS := 2.0 ## 스톤 클러스트 스트라이크의 반지름(공격 범위의 배수)
const STONE_STUN := 1.0
const SHIELD_TIME := 3.0
const MARCH_LEAD := 1.2 ## 기마 행진: 가장 빠른 적보다 이만큼 빠르게 움직인다.
const PIERCE_REACH := 48.0 ## 돌진의 관통이 닿는 거리와 각도(도)
const PIERCE_HALF_ANGLE := 40.0
const LEAP_CHANCE := 0.2 ## 자유분방
const LEAP_TIME := 0.22
const LEAP_LENGTH := 48.0
const LEAP_BONUS := 0.5 ## 도약한 다음 SPACE 스킬의 추가 피해
const TRAVEL_LENGTH := 2.4 ## 트레블 오브 나이트가 돌진하는 거리(공격 범위의 배수)
const TRAVEL_TIME := 0.2
const TRAVEL_MISS_RATIO := 0.5 ## 빗나갔을 때 대신 나가는 스피어 바이 스피어의 피해 비율
const SHARD_MAX := 99
const SHARD_COST := 30
const SHARD_MP_RATIO := 0.2
const REFLECT_INTERVAL := 1.0 ## 양파상이 다시 발동하기까지의 시간(초)
const SIGHT_RADIUS := 100.0 ## 민첩 0일 때 보이는 반지름
const PICKUP_RANGE := 46.0
const HIT_INVINCIBLE_TIME := 0.35
const BASE_ZOOM := 3.0
const MP_REGEN_PER_SEC := 1.0
const MAG_MP_GAIN := 0.1 ## 마력 1마다 늘어나는 MP 회복량
const WAVE_HEAL := 0.04 ## 웨이브를 마치면 회복하는 체력의 비율. 카드 "모닥불 곁"으로 늘어난다.
const WAVE_FATE_POINTS := 2 ## 웨이브를 클리어할 때마다 얻는 운명점
const POINTS_PER_LEVEL := 5

# --- 이담연 ---
const COPY_RATIO := 0.7 ## 책갈피로 베낀 스킬의 피해, 회복, 보호막, 지속 시간
const BACKLASH := 0.1 ## 개연성 후폭풍: R 스킬을 베끼면 잃는 최대 체력의 비율
const RAGE_TIME := 5.0
const KING_KILLS := 10 ## 지혜의 왕: 같은 종류를 이만큼 쓰러뜨리면 이해한다.
const KING_POWER := 0.1
const BEAST_REACH := 1.5 ## 짐승의 감각: 시야의 이 배수까지 그림자가 보인다.
const FORESEE_WAIT := 10.0
const FORETOLD_TIME := 5.0
const FORETOLD_POWER := 0.2
const MEDITATE_TIME := 3.0
const MEDITATE_WAIT := 15.0
const SLAP_TIME := 3.0 ## 뺨때리기: 흐트러지는 시간
const STORY_MAX := 5
const STORY_TIME := 6.0
const THOUGHT_COST := 0.05
const THOUGHT_STEP := 5 ## 사고가속: 근력 이만큼마다 한 번
const THOUGHT_MAX := 5
const DUST_STOP := 1.0 ## 만상서고의 티끌
const DUST_STOP_BOSS := 0.3
const MASS_MP := 5.0
const MASS_TIME := 2.0
const MASS_SLOW := 0.2
const MASS_SLOW_BOSS := 0.1
const STARLIGHT_EVERY := 3.0
const LIGHTSTEP_REACH := 3.2 ## 고속이동의 거리(공격 범위의 배수)
const LIGHTSTEP_TIME := 0.18
const VOICE_TIME := 4.0
const VOICE_WEAK := 0.2
const METEORS := 5
const METEOR_RADIUS := 26.0
const BRANCH_REACH := 2.6
const BLINDFOLD_LINE := 0.4 ## 안대를 벗는 체력의 비율
const BLINDFOLD_TIME := 8.0
const BLINDFOLD_EVERY := 2.0 ## 아오와 아카
const INFINITY_GUARD := 0.8 ## 무하한
const SHOCK_MP := 30.0

# --- 능력 카드 ---
const PACT_COST := 0.1 ## 피의 계약 한 장마다 줄어드는 최대 체력의 비율
const SPARK_RADIUS := 36.0 ## 남은 불씨가 터지는 반지름
const WARMTH_DELAY := 1.5 ## 불가의 온기가 시작될 때까지 가만히 있어야 하는 시간(초)
const OPENING_TIME := 10.0 ## 타오르는 시작이 이어지는 시간(초)
const BRINK_LINE := 0.4 ## 배수진이 켜지는 체력의 비율

# --- 피스 사무소 ---
const GUARD_MAX := 0.6 ## 받는 피해 감소를 모두 더한 값의 상한
const ALAS_MAX := 0.2 ## 알라스 공방 무기
const HEEL_BOSS := 0.4 ## 데뷔의 신발: 보스는 이 비율만큼만 느려진다. 공운루의 스킬이면 HEEL_BOSS_OWNER
const HEEL_BOSS_OWNER := 0.15 / 0.35
const SHAWL_TIME := 1.0
const SHAWL_SPEED := 0.3
const SHAWL_GUARD := 0.15
# 뤼엔
const HERMES_MORE := 0.5 ## 파도가 성을 무너트리듯이 대행 헤르메스를 하나 더 얻을 확률
const FATHER_GUARD := 0.2 ## 거짓된 아비
const FATHER_POWER := 0.1
const REPLICA_GAP := 0.2 ## [Furioso-Replica]의 무기와 무기 사이(초)
const REPLICA_MULT := 0.8
const REPLICA_FLAT := 40.0
const CONE_TIME := 0.22 ## 랜스를 앞세운 돌진
const CONE_RIDE := 0.75 ## 랜스의 길이에서 직접 달려 나가는 몫
const AFTER_TIME := 10.0 ## 거미집 아이템의 "스킬 사용 후" 효과
const ECHO_DELAY := 1.0 ## 지혜성도
const STACK_WAIT := 0.5 ## 천이성도와 퀴네에 아이템에 쌓이는 회피는 이 간격(초)마다 한 번만 센다.
const HEAVEN_STACKS := 10
const AMBUSH_STACKS := 4
const AMBUSH_TIME := 5.0
const AMBUSH_HIDE := 0.8
const ILL_TIME := 3.0 ## 출혈, 포자, 침잠이 이어지는 시간(초)
const SINK_SLOW := 0.2 ## 침잠: 느려지는 비율
const SINK_SLOW_BOSS := 0.1
const HIT_GAP := 0.12 ## 여러 번 베는 스킬에서 다음 베기까지의 시간(초)
const AROUND_RADIUS := 1.7 ## "주변"을 치는 스킬의 반지름(공격 범위의 배수)
const RESTRAINT_MAX := 5 ## 억누름
const RESTRAINT_GUARD := 0.03
const RESTRAINT_POWER := 0.5
const TRUE_RESTRAINT_MAX := 10 ## 아이템 지괴성도ㅡ페이셰니아가 있을 때의 억누름
const TRUE_RESTRAINT_RATE := 2.0
const TRUE_RESTRAINT_SPEED := 0.02
const TRUE_RESTRAINT_REACH := 3.0
const GALAXY_EVERY := 5.0 ## 은하수의 아이
const GALAXY_MP := 3.0
const ANGER_MAX := 10 ## 분함
const FURY_ANGER := 5 ## 격분이 일어나는 분함
const FURY_TIME := 3.0
const FURY_WAIT := 10.0
const DESPAIR_POWER := 0.1 ## 절망의 기사: 보호막이 깨진 뒤의 추가 피해
const TICKET_MAX := 4
const TICKET_HEAL := 0.1
const TICKET_BIG_HEAL := 0.2
const BLACK_HEART_TIME := 5.0 ## 검게 물든 마음
const BLACK_HEART_POWER := 0.4
const BLACK_HEART_GUARD := 0.2
const EKA_GUARD := 0.05
const EKA_LOW_GUARD := 0.15 ## 체력이 절반 아래일 때
const SECOND_CHANCE_WAIT := 5.0
const SWAN_SIDES := 6 ## 흑조의 꿈
const BLUE_STAR_MAX := 5
const CORPSE_MAX := 300
const CORPSE_STEP := 100 ## 시체가 이만큼 모일 때마다 강해진다. 회복에 쓰는 양도 같다.
const CORPSE_POWER := 0.1
const CORPSE_SPEED := 0.03
const CORPSE_HEAL := 0.3
const OLD_LADY_STUN := 3.0
const OLD_LADY_STUN_BOSS := 1.0
const WATCH_TIME := 1.0
const WATCH_WAIT := 3.0
const SLIME_TIME := 5.0
const FAITH := 12.0 ## 백야
const ADVENT_POWER := 0.2
const ADVENT_GUARD := 0.1
const REFRACTION_EVERY := 5.0
const REFRACTION_RADIUS := 80.0
const SIN_MAX := 5
const SIN_MAX_APOCALYPSE := 3
const SIN_RATIO := 0.2 ## 죄가 터질 때 최대 체력에서 깎는 비율
const SIN_RATIO_BOSS := 0.02
const WOLF_BLEED := 0.5
const WOLF_SPEED := 0.1
const WOLF_HEAL := 0.02
const RED_THREAD_R := 2.0 ## 운명의 붉은 실: R 스킬에는 이만큼 곱한 값이 붙는다.
const EGGS := 3
const EGG_TIME := 1.0
const CHARM_MAX := 4
const CHARM_BIND := 2.0
const MOVEMENTS := 4 ## 악장
const FLAME_MAX := 10
const REVENGE_MAX := 10
const SACRIFICE_POWER := 0.1
const SACRIFICE_TAKEN := 0.05
const TOUCH_WAIT := 1.0
const DANJI_REACH := 2.2 ## 단지가 닿는 거리(공격 범위의 배수)
const DANJI_WEAK_TIME := 5.0
const DANJI_WEAK := 0.3
const MUD_TIME := 2.0
const MUD_SLOW := 0.5
const GRASP_REACH := 3.0
const PULL_GAP := 24.0 ## 끌려온 적이 멈추는 거리
const BOND_REACH := 2.8
const BOND_HALF_WIDTH := 20.0
const HARPOON_TIME := 0.18
const HARPOON_SINK := 0.3
const CURTAIN_TIME := 0.6
const CLOUDCUT_REACH := 2.6
const CLOUDCUT_HALF_WIDTH := 24.0
const CROSSING_REACH := 4.0
const CROSSING_SPEED := 340.0
const CARRY_SHOTS := 3
const BOLT_SPEED := 420.0
const GRUDGE_TIME := 5.0 ## 원한 문신
const GRUDGE_MAX := 5
const LONG_WHIP_EVERY := 5 ## 인연의 검
const LONG_WHIP_REACH := 2.0
const SLOW_TIME := 2.0 ## 회중시계
const SLOW_TIME_WAIT := 20.0
const SLOW_TIME_RATE := 0.5
const OFFICE_ALLY_STEP := 0.1 ## 퀸전: 연 사람이 둘째부터 한 명 늘 때마다 주고받는 피해가 바뀌는 비율

# --- 테라기담 1 ---
## 수치는 모두 시험 전의 안이라 여기서 바꾼다. 스킬의 주사위 배수는 [주사위 수, 곱하는 값]
const TANU_DICE := {"tanu_slam": [2, 3.0], "tanu_heart": [2, 3.5], "unpack1": [2, 4.0], "unpack2": [2, 5.0], "unpack3": [3, 4.0],
	"scent": [3, 3.0], "bullseye": [4, 3.6]} ## 불스아이는 피해 20% 증가를 넣은 값
const SEAL := 10 ## 피의 봉인
const SEAL_LINES: Array[int] = [7, 4, 0] ## 봉인을 푸는 스킬을 쓸 수 있는 수치
const STAGE_POWER: Array[float] = [0.0, 0.2, 0.4, 0.7] ## 봉인 해제 단계마다의 타누 스킬 피해 증가
const STAGE_COST: Array[float] = [0.0, 0.01, 0.02, 0.03] ## 타누 스킬을 쓸 때 잃는 최대 체력의 비율
const REUSE_MP := 30.0 ## 이미 푼 봉인의 스킬을 다시 쓸 때
const DAINSLEIF_TIME := 5.0 ## 이 시간 동안 피해를 주지 못하면 체력을 잃는다.
const DAINSLEIF_COST := 0.2
const REROLLS := 3 ## 아집
const WORN_MAX := 30 ## 아집으로 줄어드는 최대 체력(%)
const COUNTER_WAIT := 5.0 ## 피로 물들은 마검
const BULLSEYE_REACH := 3.4
## 아르가네스 - 플레임: 누르고 있는 동안 FLAME_TICK초마다 태운다.
const FLAME_TICK := 0.2
const FLAME_MP := 4.0 ## 1초에 쓰는 MP
const FLAME_START := 4 ## 이만큼 태울 MP가 있어야 켜진다.
const FLAME_BEAT := 10 ## 이만큼 태울 때마다 SPACE 스킬을 한 번 쓴 것으로 센다.
const FLAME_POWER := 0.7 / 1.5 ## 한 번 태울 때의 피해(표에 적힌 피해의 배수)
const FLAME_PUSH := 145.0 ## 추악하고 미천한 것: 한 번 태울 때 밀어내는 힘
const FLAME_SCORCH := 2
const FLAME_HALF_WIDTH := 28.0 ## 불줄기의 폭의 절반
const SCORCH_MAX := 99 ## 소각 손상
const SCORCH_STEP := 30 ## 이만큼 쌓일 때마다 피해가 늘어난다.
const SCORCH_POWER := 0.1
const BURST_TIME := 5.0 ## 소각 폭발
const BURST_DAMAGE := 3.0 ## 마력의 배수
const BURN_RATIO := 0.3 ## 화상
const BURN_MAX := 2.0 ## 화상의 한도, 마력의 배수
const WHEEL_DAMAGE: Array[float] = [0.03, 0.25, 2.5, 5.0]
const WHEEL_SCORCH: Array[int] = [0, 5, 50, 99]
const DEATHFIRE_SHOTS := 3
const PLATE_MAX := 0.3 ## 방패의 한도, 최대 체력의 비율
const TAUNT_TIME := 3.0
const RAM_REST := 1.0 ## 맞을 때마다 줄어드는 들이받기의 쿨타임
const STAND_WAIT := 3.0
const LEGACY_TIME := 10.0 ## 가호를 받은 아군이 쓰러진 뒤
const SOLO_COUNTERS := 4
const SOULS_START := 5
const SOULS_MAX := 10
const MOON_MAX := 10
const ECLIPSE_MOON := 5
const TOTAL_ECLIPSE_MOON := 7
const ECLIPSE_TARGETS := 5
const TOTAL_ECLIPSE_TARGETS := 3
const GRIP_TARGETS := 5
const BIND := 3 ## 그림자 속박
const BIND_TICK := 3.0
const BIND_SLOW := 0.5
const BIND_SLOW_BOSS := 0.2
const DOMAIN_TIME := 4.5 ## 감춰진 달의 이면
const DOMAIN_BEAT := 1.5
const DOMAIN_ALLY_POWER := 0.2
const SHARPEN_HITS := 5 ## 공격강화 a를 다시 쓰기까지 맞혀야 하는 SPACE 스킬의 수
const CRESCENDO_MAX := 3
const CRESCENDO_POWER := 0.1
const CRESCENDO_TIME := 6.0 ## 보스 트렌트가 쌓은 크레센도가 사라지기까지
const SNARE_SPEED_MULT := 0.5 ## 보스 유키노의 그림자의 권능
const DIM_SIGHT_MULT := 0.7
const DECRESCENDO := 3 ## 데크레센도를 거는 방법과 효과는 은숙님이 정하기 전의 임시안
const DECRESCENDO_WEAK := 0.05
const DUAL_EVERY := 5.0 ## 이중인격
const DUAL_SIDES := 28
const DUAL_TIME := 5.0
const DEVOTION_EVERY := 10.0 ## 희생적인 힐
const DEVOTION_REST := 1.0 ## 잃은 체력이 회복으로 돌아오기까지
const DEVOTION_SIDES := 3 ## 나는 잃은 체력의 1d3 + 1배를 회복한다.
const LIGHT_GAIN := 3 ## 성광
const LIGHT_MAX := 40
const LIGHT_NEED := 20
const AID_TIME := 5.0 ## 성검의 빛ㅡ아군
const AID_POWER := 0.2
const AID_COST := 0.1
const SMOKE_TIME := 5.0
const SMOKE_POWER := 0.5
const HOLY_TIME := 15.0 ## 성검현현
const HOLY_LAST := 5.0 ## 성검개방을 쓸 수 있는 마지막 시간

const HORN_FILL := 5.0 ## 결연한 사슴의 뿔: 한 번에 얻는 방패의 몇 배까지 쌓이는지
const LANTERN_MAX := 10 ## 등대의 등불이 세는 적의 수
const BOMB_TIME := 3.0 ## 연막탄
const BOMB_SMOKE_TIME := 7.0
const RING_DELAY := 0.5 ## 공명검
const THESIS_SOULS := 5 ## 리치의 논문으로 늘어나는 영혼의 시작값과 한도
const STAFF_SCORCH := 30 ## 고귀한 백색 스태프: 소각 폭발이 옮기는 소각 손상
const BLADE_REACH := 1.3 ## 마검ㅡ다인슬레이브의 진가
const BLADE_PAYBACK := 5.0
const BLADE_ENDURE := 5.0
const BLADE_HEAL := 0.3

# --- 흐트러짐 ---
const STAGGER_TIME := 5.0
const STAGGER_HP_LINES: Array[float] = [0.7, 0.4, 0.1] ## 남은 체력 비율이 이 선 아래로 내려갈 때마다 발동
const STAGGER_SPEED_MULT := 0.5
const STAGGER_SIGHT_MULT := 0.5

# --- 웨이브 ---
const SPAWN_DURATION := 12.0 ## 한 웨이브의 적이 모두 등장하는 데 걸리는 시간(초)
const MAX_ALIVE := 70

const RUSH_TIME := 1.0 ## 신발.N으로 더 빨라지는 시간(초)
const QUAKE_EVERY := 5 ## 망치.R: 이 횟수째 SPACE 스킬마다 둘레를 친다.
const LAST_STAND_MULT := 10 ## 왕관.Q: 버틸 때 주는 피해, 1d근력의 배수
const BOSS_XP := 1.5
const BOSS_ORBS := 14 ## 보스의 경험치가 나뉘어 떨어지는 구슬의 수
const TURN_BACK := 0.5 ## 시련의 공운루가 공격을 피하고 되돌려 주는 피해의 비율
const BOSS_FATE_POINTS := 5 ## 보스를 쓰러뜨리면 더 얻는 운명점

# --- 몹 ---
const BITE_RANGE := 17.0
const BITE_WARNING := 0.5 ## 들개가 물 자리를 예고하는 시간(초)
const BITE_RADIUS := 13.0
const BITE_INTERVAL := 1.3 ## 예고를 시작한 뒤 다시 물기까지의 시간(초)
const CHESS_DAMAGE := 0.6 ## 체스 조각과 피스 사무소 테마(시련 제외)의 몹이 주는 피해에 곱하는 값
## 체스 몹. hp는 들개의 배수, worth는 들개 몇 마리 몫인지, interval은 행동 간격(초), stun_cut은 기절이 줄어드는 비율
const PIECES := {
	"sword": {"hp": 1.5, "worth": 2, "interval": 0.8, "stun_cut": 0.2},
	"spear": {"hp": 1.2, "worth": 2, "interval": 0.9, "stun_cut": 0.2},
	"hammer": {"hp": 2.0, "worth": 2, "interval": 1.1, "stun_cut": 0.2},
	"knight": {"hp": 4.0, "worth": 5, "interval": 1.5, "stun_cut": 0.3},
	"bishop": {"hp": 3.5, "worth": 5, "interval": 2.4, "stun_cut": 0.4},
	"rook": {"hp": 9.0, "worth": 10, "interval": 3.0, "stun_cut": 0.4},
}
## 차이나타운의 몹. hp, damage, speed는 들개의 배수, worth는 들개 몇 마리 몫인지
const ALLEY := {
	"rat": {"hp": 1.0, "damage": 1.0, "speed": 1.1, "worth": 1},
	"dart": {"hp": 0.9, "damage": 1.2, "speed": 0.9, "worth": 2},
	"lamp": {"hp": 0.8, "damage": 1.8, "speed": 0.7, "worth": 2},
	"jiangshi": {"hp": 3.0, "damage": 2.0, "speed": 0.8, "worth": 4},
	"lion": {"hp": 8.0, "damage": 2.0, "speed": 1.0, "worth": 10},
	"chief": {"hp": 7.0, "damage": 2.5, "speed": 0.9, "worth": 10},
}
## 태독시의 몹. 들개의 배수, worth는 들개 몇 마리 몫인지
const RUIN := {
	"pup": {"hp": 0.8, "damage": 1.0, "speed": 1.2, "worth": 1},
	"wolf": {"hp": 4.5, "damage": 2.2, "speed": 1.15, "worth": 6},
	"watcher": {"hp": 14.0, "damage": 2.5, "speed": 0.6, "worth": 14},
}
## 거미집의 자동 인형. 들개의 배수, worth는 들개 몇 마리 몫인지
const WEB := {
	"blade": {"hp": 1.1, "damage": 1.0, "speed": 1.0, "worth": 1},
	"legs": {"hp": 2.6, "damage": 1.6, "speed": 1.1, "worth": 4},
	"arms": {"hp": 6.5, "damage": 2.1, "speed": 0.75, "worth": 8},
}
## 나히아의 몹. 들개의 배수, worth는 들개 몇 마리 몫인지
const NAHIA := {
	"rush": {"hp": 1.0, "damage": 1.0, "speed": 1.05, "worth": 1},
	"flyer": {"hp": 1.0, "damage": 1.3, "speed": 1.0, "worth": 2},
	"brute": {"hp": 4.0, "damage": 2.0, "speed": 0.9, "worth": 5},
	"regen": {"hp": 12.0, "damage": 2.5, "speed": 0.7, "worth": 13},
}
## 계원의 아야오. 값은 들개의 배수이고 worth는 들개 몇 마리 몫인지
const GARDEN := {
	"ayao": {"hp": 1.0, "damage": 1.0, "speed": 1.05, "worth": 1},
	"hopper": {"hp": 0.8, "damage": 1.2, "speed": 1.1, "worth": 2},
	"inky": {"hp": 1.0, "damage": 1.2, "speed": 0.8, "worth": 2},
	"curled": {"hp": 3.5, "damage": 1.8, "speed": 0.8, "worth": 4},
	"giant": {"hp": 9.0, "damage": 2.5, "speed": 0.65, "worth": 10},
}
const GIANTS_MAX := 3 ## 한 웨이브에 나오는 큰 아야오
const PACK_REACH := 90.0 ## 무리: 이 안의 다른 아야오를 센다.
const PACK_POWER := 0.04
const PACK_MAX := 0.2
const LIGHT_POWER := 0.1 ## 명암: 빛이면 더 아프게 때리고, 어둠이면 덜 다친다.
const DARK_GUARD := 0.2
const CURL_GUARD := 0.5
const STAINED_TIME := 5.0 ## 나에게 묻은 명암
const STAINED_POWER := 0.1
const INK_SLOW := 0.3
const REGENS_MAX := 3 ## 한 웨이브에 나오는 재생형
const WATCHERS_MAX := 3 ## 한 웨이브에 나오는 어둠파수꾼
const PLANT_TIME := 8.0 ## 몸에 심긴 알이 깨어나기까지
const PLANT_GRIP := 3 ## 어둠파수꾼을 이만큼 맞히면 떨어진다.
const PLANT_DAMAGE := 0.15 ## 깨어날 때 잃는 최대 체력의 비율
const EGG_PUPS := 2
const FLOOR_EGG_TIME := 6.0
const FLOOR_EGG_HP := 1.5
## 시테러. hp와 damage는 들개의 배수, nerve는 신경 손상, worth는 들개 몇 마리 몫인지.
## 계열마다 [심해, 부영양, 퇴행]
const SEABORN := {
	"predator": [{"hp": 0.6, "damage": 1.0, "nerve": 8, "worth": 1}, {"hp": 0.75, "damage": 1.2, "nerve": 10, "worth": 2}, {"hp": 0.7, "damage": 1.0, "nerve": 12, "worth": 2}],
	"spewer": [{"hp": 1.2, "damage": 1.5, "nerve": 6, "worth": 2}, {"hp": 1.5, "damage": 1.8, "nerve": 8, "worth": 3}, {"hp": 1.2, "damage": 1.5, "nerve": 10, "worth": 3}],
	"founder": [{"hp": 3.0, "damage": 2.0, "nerve": 20, "worth": 4}, {"hp": 3.9, "damage": 2.4, "nerve": 25, "worth": 5}, {"hp": 3.0, "damage": 2.0, "nerve": 40, "worth": 5}],
	"swirler": [{"hp": 4.5, "damage": 0.4, "nerve": 5, "worth": 5}, {"hp": 6.3, "damage": 0.5, "nerve": 6, "worth": 7}, {"hp": 4.5, "damage": 0.4, "nerve": 10, "worth": 6}],
	"guide": [{"hp": 9.0, "damage": 2.5, "nerve": 15, "worth": 10}, {"hp": 11.5, "damage": 2.8, "nerve": 18, "worth": 13}, {"hp": 9.0, "damage": 2.5, "nerve": 20, "worth": 12}],
	"reaper": [{"hp": 8.0, "damage": 1.0, "nerve": 5, "worth": 10}, {"hp": 10.0, "damage": 1.3, "nerve": 5, "worth": 13}, {"hp": 8.0, "damage": 1.0, "nerve": 10, "worth": 12}],
}
## 계열마다 같은 값. interval은 예고를 넣은 행동 간격(초), speed는 들개의 배수
const SEABORN_FAMILY := {
	"predator": {"interval": 1.3, "speed": 1.0, "stun_cut": 0.0},
	"spewer": {"interval": 2.2, "speed": 0.4, "stun_cut": 0.0},
	"founder": {"interval": 2.4, "speed": 0.9, "stun_cut": 0.2},
	"swirler": {"interval": 1.0, "speed": 0.75, "stun_cut": 0.5},
	"guide": {"interval": 3.0, "speed": 0.6, "stun_cut": 0.4},
	"reaper": {"interval": 1.8, "speed": 1.15, "stun_cut": 0.2},
}
const DODGE: Array[float] = [0.15, 0.2, 0.15] ## 포식자가 공격을 피할 확률(심해, 부영양, 퇴행)
const DODGE_ATE := 0.1 ## 포식자의 유해를 먹은 시테러에게 더해지는 회피
const NERVE_MAX := 100.0 ## 신경 손상
const NERVE_BURST := 0.25 ## 터질 때 잃는 최대 체력의 비율
const NERVE_STUN := 1.5
const NERVE_REST := 5.0 ## 터진 뒤 쌓이지 않는 시간(초)
const NERVE_QUIET := 5.0 ## 이만큼 쌓이지 않으면 줄어든다.
const NERVE_FADE := 10.0
const NERVE_BLOCKED := 0.5 ## 다 막은 공격이 쌓는 비율
const STAIN_MAX := 12 ## 명흔
const STAIN_WARNING := 0.8
const STAIN_TIME := 8.0
const STAIN_RADIUS := 20.0
const STAIN_DAMAGE := 0.2 ## 들개 피해의 배수
const STAIN_NERVE := 5.0
const REAPER_STACKS := 10.0 ## 열초자가 맞힐 때마다 강해지는 횟수
const REAPER_QUIET := 3.5
const REAPER_FADE := 2.0
# --- 공운루 ---
const OMEN_LINE := 1.15 ## 장엄제: 주사위가 기댓값의 이 배수를 넘으면 피해가 늘어난다.
const OMEN_DODGE := 0.05 ## 장엄제: 회피한 뒤 다음 스킬에 붙는 피해
const NERVE_CALM := 0.5 ## 미정의, 부정의: 쌓이는 신경 손상의 배수
const WORST_POWER := 0.15 ## 아미타: 가장 악한 자에게 주는 피해
const WORST_SPEED := 0.1
const COUNTER_POWER := 0.5 ## 천이성도: SPACE 스킬 피해의 배수
const HEAVEN_WAIT := 1.0 ## 천이성도가 다시 반격하기까지
const BLOOM_MP_BACK := 0.03 ## 현가불철: 개화한 동안 되찾는 최대 MP의 비율
const DEEP_SINK := 0.4 ## 우렁각시의 침잠
const DEEP_SINK_BOSS := 0.2
const HIDE_TIME := 2.0 ## 퀴네에
const GLANCE_RUPTURE := 0.3 ## 흘겨본 감각
const GLANCE_MASTER_RUPTURE := 0.5
const GLANCE_MASTER := 4 ## 같은 모양을 이만큼 회피하면 숙달
const MONSTER_FLAT := 15 ## 고독의 괴물
const MONSTER_HEAL := 0.3
const MONSTER_RAISE := 0.2
const BLOOM_RAISE := 30.0 ## 개화 E.G.O. 삭망
const BLOOM_TURN := 5.0
const BLOOM_COST := 20 ## 5초마다 잃는 최대 MP(%). 여기서 1d(숙련/10)을 뺀다.
const FULL_MOON_POWER := 0.5
const FULL_MOON_OPEN_POWER := 0.75 ## 공격을 준비하지 않는 적에게
const NEW_MOON_SLOW := 0.2
const NEW_MOON_SLOW_BOSS := 0.1
const NEW_MOON_HASTE := 0.25
const EXIST_LINE := 0.1 ## 실존을 쓸 수 있는 체력의 비율
const EXIST_HEAL := 0.5
const EXIST_FLAT := 10
const EXIST_TIME := 1.0 ## 실존으로 버틴 뒤 피해를 받지 않는 시간
const EXIST_RADIUS := 1.9 ## 공격 범위의 배수
# --- 발렌치나 ---
const CONIGLIO_REACH := 4.35 ## 코닐리오가 베는 직선의 길이(공격 범위의 배수)
const CONIGLIO_HALF := 13.0 ## 그 직선 폭의 절반
const CONIGLIO_RIDE := 0.75 ## 직선에서 직접 달려 나가는 몫
const CONIGLIO_TIME := 0.16
const CERVO_REACH := 1.61 ## 체르보의 반지름(공격 범위의 배수)
const ELEFANTE_REACH := 1.78 ## 엘레판테의 반지름(공격 범위의 배수)
const ELEFANTE_STEP := 0.4 ## 엘레판테가 한 번 벨 때마다 나아가는 거리(공격 범위의 배수)
const ELEFANTE_TIME := 0.1
const DISPOSAL_REACH := 9.13 ## 처분이 베는 직선의 길이(공격 범위의 배수)
const DISPOSAL_HALF := 15.0
const DISPOSAL_RIDE := 0.5 ## 직선에서 직접 오가는 몫
const DISPOSAL_GAP := 0.09 ## 한 번 지나갈 때마다 걸리는 시간(초)
const DISPOSAL_CROSS := 0.35 ## 멈춰 선 뒤 붉은 십자가 터지기까지(초)
const VALENTINA_GAP := 0.14 ## 이어 베는 베기와 베기 사이(초)
const HUNT_WAIT := 1.0 ## 사냥 표식이 다른 적에게 옮겨 가기까지(초)
const HUNT_CELLS := 2 ## 사냥 표식의 폭발이 닿는 칸. 2면 5x5칸
const HAT_TIME := 3.0 ## 챙 넓은 붉은 모자
const DIM_TIME := 5.0 ## 불완전한 예지안

# --- 태독시: 표필현 ---
const FEAR_TIME := 6.0 ## 공포가 새로 쌓이지 않으면 사라지기까지의 시간(초)
const FEAR_POWER := 0.02 ## 공포 1마다 표필현의 스킬에 더 받는 피해
const PANIC_TIME := 2.0 ## 공포가 다 차서 달아나는 시간(초)
const PANIC_SPEED := 1.3
const PANIC_SLOW_BOSS := 0.2
const PANIC_SPREAD := 3 ## 재앙 속 공포: 옮기는 공포와 옮아가는 적의 수
const KNIFE_FEAR := 1
const KILLER_KILLS := 100
const DARK_FEAR := 5 ## 흑화: 검은 불꽃이 붙는 공포
const DARK_BURN := 0.3
const THRILL_MAX := 10 ## 귀살
const THRILL_TIME := 5.0
const THRILL_POWER := 0.03
const THRILL_STAGGER := 0.2
const SONG_POWER := 0.03 ## 칼의 노래
const SONG_GUARD := 0.03
const SONG_GUARD_MAX := 0.15
const SONG_BLOCK := 0.1
const SWIFT_FULL := 2.0 ## 신속: 체력이 가득 찬 적에게 더 주는 피해(패시브 값의 배수)
const DRAW_TIME := 3.0
const DRAW_POWER := 0.5
const GLIMPSES := 2 ## 순간포착
const GLIMPSE_LINE := 0.1
const GLIMPSE_CHANCE := 0.5
const FEAR_MP := 0.1 ## 공포 애호가: 공포 5마다 늘어나는 MP 회복량
const FEAR_MP_MAX := 0.5
const THREAT_EVERY := 10.0
const THREAT_CHANCE := 0.5
const THREAT_FEAR := 5
const REVEALED_FEAR := 3 ## 결국 언젠가 드러나는 그
const KNIFE_SPEED := 460.0 ## 투척술
const KNIFE_FLIGHT := 5.2 ## 날아가는 거리(공격 범위의 배수)
const KNIFE_SPREAD := 0.3
const KNIFE_WIDTH := 7.0
const FAKE_RATIO := 0.25
const FAKE_FEAR := 2
const DAGGER_REACH := 2.4 ## 공간의 단검: 나아가는 거리와 둘레의 반지름(공격 범위의 배수)
const DAGGER_RADIUS := 1.1
const SHADES := 2 ## 그림자 분신술
const SHADE_TIME := 10.0
const SHADE_RATIO := 0.5
const SHADE_DELAY := 0.22
const WHISPER_TIME := 3.0 ## 거짓된 악마의 속삭임
const WHISPER_TICK := 0.5
const WHISPER_MOB := 200.0
const WHISPER_BOSS := 500.0
const WHISPER_BREAK := 0.03
const TALE_TIME := 8.0 ## 괴담의 빙의
const TALE_HOLD := 0.25 ## R을 이보다 오래 누르면 무대화
const STAGE_TIME := 5.0
const STAGE_RATIO := {"back": 0.6, "door": 0.8, "night": 0.5, "tv": 0.5} ## 무대화의 1초마다의 피해
const BACK_GUARD := 0.5
const BACK_FEAR := 3
const DOOR_REACH := 2.0
const DOOR_RADIUS := 104.0
const NIGHT_SPEED := 0.2
const NIGHT_SIGHT := 0.5
const NIGHT_EVERY := 3.0
const NIGHT_SLOW := 0.4
const NIGHT_SLOW_BOSS := 0.2
const TV_POWER := 0.1
const TV_SHADOWS := 10
const TV_RADIUS := 42.0
const ARAYA_POWER := 10.0 ## 아라야사키
const ARAYA_COST := 0.2
const ARAYA_WIDTH := 34.0
const WHISTLE_EVERY := 15.0 ## 데스 휘슬
const WHISTLE_TIME := 2.0
const WHISTLE_SLOW := 0.2
const WHISTLE_SLOW_BOSS := 0.1
const WHISTLE_FEAR := 3
const SHED_MAX := 10 ## 뱀의 허물
const FREESHOTS := 7 ## 마탄의 사수 코트
const FREESHOT_MP := 5.0
const FREESHOT_COST := 0.05
const HAZE_SIGHT_MULT := 0.8 ## 보스 표필현의 환술에 맞았을 때
## 유설의
const PLUM_MAX := 3
const PLUM_TIME := 8.0
const PLUM_BURST := 0.4 ## 매화 1마다 터지는 피해(1d근력의 배수)
const PLUM_SLOW := 0.15
const PLUM_SLOW_BOSS := 0.07
const PLUM_FREEZE := 1.0
const PLUM_FREEZE_BOSS := 0.3
const THUNDER := [0.5, 1.5, 1.5, 1.5, 1.5, 3.0] ## 천매낙강기-진: 주사위 눈마다의 피해(1d근력의 배수)
const THUNDER_JUMPS := 2
const DULL_HITS := 20 ## 검술 둔재
const DULL_MAX := 20
const PARRY_TIME := 0.6
const UNSHEATHE_TIME := 3.0
const WRATH_LINE := 0.1
const WRATH_RANGE := 0.9
const BREATH_START := 1.0 ## 운기조식: 가만히 서서 호흡을 시작할 때까지
const BREATH_TIME := 2.0
const BREATH_EVERY := 20.0
const BREATH_MP := 0.25
const BREATH_HP := 0.05
const BREATH_STAGGER := 1.0
const BREATH_STAGGER_TIME := 10.0
const BREATH_MAG := 0.1
const DEVIATE_CHANCE := 0.7 ## 주화입마
const DEVIATE_MP := 20.0
const DEVIATE_TIME := 1.5
const FORGE := {2: ["대실패", 0.02], 6: ["실패", 0.05], 10: ["성공", 0.12], 11: ["대성공", 0.25]} ## 40년 전통 대장간: 이 눈까지 -> [결과, SPACE 스킬 피해]
const ZEALOT_HP := 0.5
const ZEALOT_TIME := 3.0
const SCABBARD_REACH := 1.1
const SCABBARD_STUN := 0.5
const SCABBARD_STUN_BOSS := 0.2
const SAKJAL_REACH := 2.6
const SAKJAL_WIDTH := 9.0
const SAKJAL_HITS := 3
const TAESAN_TIME := 4.0
const WOLNYEO_BEATS := 5
const WOLNYEO_EVERY := 0.5
const WOLNYEO_RADIUS := 1.25
const PLUNGE_CHARGE := 1.5
const PLUNGE_LEAP := 40.0 ## 뛰어오르며 앞으로 나아가는 거리
const PLUNGE_RADIUS := 1.9
const CQC_STOP := 1.5
const CQC_STOP_BOSS := 0.5
const CQC_POWER := 0.7
const CQC_GAP := 0.35
## 이성현
const TREMOR_MAX := 10
const TREMOR_TIME := 6.0
const TREMOR_STUN := 1.0
const TREMOR_STUN_BOSS := 0.3
const COLLAPSE_TIME := 3.0
const COLLAPSE_POWER := 0.15
const INSIST_LINE := 0.25 ## 안 되면 되게 하라!
const INSIST_TRIES := 3
const INSIST_ADD := 0.1
const DRAGON_RADIUS := 42.0
const UNYIELD_STEP := 0.05
const UNYIELD_POWER := 0.02
const UNYIELD_MAX := 0.3
const STRONGEST_RAISE := 5
const STEEL_TIME := 3.0 ## 순정강철
const STEEL_EVERY := 10.0
const WAIT_TIME := 3.0 ## 기다리겠습니다
const SEONG_SLAMS := 3
const SEONG_SLAM_FORWARD := 0.7
const SEONG_SLAM_RADIUS := 0.95
const SEONG_SLAM_GAP := 0.35
const GUARD_UP_TIME := 3.0
const GUARD_UP_RADIUS := 1.5
const SUPLEX_REACH := 2.0
const SUPLEX_RADIUS := 40.0
const SUPLEX_BITE := 0.08
const SUPLEX_BITE_BOSS := 0.01
const SEONG_CQC_TIME := 5.0
## 이태현
const VAMPIRE_CAP := 0.01 ## 흡혈귀: 한 번에 회복하는 최대 체력의 비율
const THIRST_LINE := 0.4
const THIRST_HEAL := 0.06
const THIRST_CAP := 0.02
const BITE_HEAL := 0.3 ## 흡혈
const BITE_CAP := 0.05
const BITE_GAP := 20.0
const ABSORB_TIME := 8.0
const ABSORB_SMALL := 2.0 ## 최대 체력이 들개의 이 배수 이하면 작은 몹
const ABSORB_SPEED := 0.1
const ABSORB_GUARD := 0.08
const ABSORB_POWER := 0.1
const BITE_KILLS := 10
const BITE_STAT_MAX := 10
const FLOW_TIME := 5.0 ## 흐르는 피
const IDEAL_LINES: Array[int] = [40, 70, 100]
const IDEAL_REACH := 0.2
const IDEAL_DASH := 46.0
const IDEAL_DASH_POWER := 0.8
const UNBROKEN_LINE := 0.5
const UNBROKEN_TIME := 10.0
const UNBROKEN_RAISE := 10
const ALLURE_EVERY := 10.0
const ALLURE_TIME := 3.0
const THORN_REACH := 1.9
const VEIL_SHIELD := 1.5
const VEIL_TIME := 4.0
const VEIL_RADIUS := 1.6
const CHAIN_RADIUS := 2.6
const CHAIN_SLOW := 0.2
const CHAIN_TIME := 2.0
const RAIN_COUNT := 6
const RAIN_RADIUS := 26.0
const RAIN_GAP := 0.14
const DON_TIME := 8.0 ## 찐돈 흉내
const DON_TIME_IDEAL := 11.0
const DON_POWER := 4.0
const DON_POWER_IDEAL := 5.0
const DON_COOLDOWN := 0.3
const DON_REACH := 0.2
const DON_BLOOD := 0.5
const DON_DASH := 150.0
const DON_WIDTH := 18.0
const DON_REST := 5.0 ## 금빛 가시 투구: 이미 3단계일 때 줄어드는 쿨타임(초)
## 나히아: 시로가네 린
const SHARDS := 6 ## 바닥에 남길 수 있는 쇳조각
const SHARDS_MORE := 10
const SHARD_TIME := 12.0
const DUST_TIME := 4.0 ## 쇳가루 구름
const DUST_RADIUS := 44.0
const DUST_STICK := 6.0
const DUST_SLOW := 0.15
const WIRE_TIME := 5.0 ## 철조망
const WIRE_MIN := 3
const WIRE_HALF := 5.0
const WIRE_SLOW := 0.25
const BEADS := 5
const BEAD_GAP := 0.07
const BEAD_SHARDS := 3
const SPIKE_HOLD := 1.0 ## 사슬촉
const SPIKE_SLOW := 0.2
const SPIKE_SLOW_TIME := 2.0
const RECALL_SPEED := 560.0
const RECALL_HALF := 9.0
const RECALL_HITS := 4
const CRUSH_WAIT := 0.8 ## 짓이기기
const CRUSH_RADIUS := 66.0
const CRUSH_SHARD := 0.04
const GIRDERS := 3
const GIRDER_GAP := 0.18
const GIRDER_RADIUS := 42.0
const GIRDER_SHARD := 0.05
const SILVER_TIME := 8.0 ## 은백의 무대
const SILVER_TICK := 0.5
const SILVER_RADIUS := 56.0
const SILVER_TOUCH := 15.0
const SILVER_COOLDOWN := 0.3
const SILVER_BLAST := 46.0
const DECEIT_EVERY := 20.0
const DECEIT_SHARDS := 2
const ARROGANCE_LINE := 0.7
const SLOTH_DELAY := 1.5
const ARMOR_SHARDS := 4
const LILY_EVERY := 20
const LILY_EVERY_OWNER := 12
const LILY_RADIUS := 60.0
const LILY_POWER := 1.5
const LILY_HEAL := 0.02
const LILY_HEAL_OWNER := 0.04
const FINALE_RAISE := 10
const POWDER_TIME := 2.0 ## 쇳가루(아이템)

## 개발자 모드
const DEV_POINTS := 999 ## 처음부터 가진 운명점과 스탯 포인트
const DEV_ROOM := 150 ## 모든 아이템이 들어가게 늘린 인벤토리 칸

const RECOVERY_CAP := 0.03 ## 리커버리 프로텍트가 공격 한 번에 회복할 수 있는 최대 체력의 비율

## 테라기담 2: 베르나 메이어
const MEND_CAP := 0.02 ## 베르나의 별로 1초 동안 회복할 수 있는 최대 체력의 비율. 피와 살을 꿰매낸만 빠진다.
const FAITH_HEAL := 0.15 ## 믿는 선의
const FAITH_CAP := 0.005
const FACE_SHIELD := 0.4 ## 마주할 의지
const BLOOM_COST_SIDES := 3 ## 이지러진 꽃밭
const BLOOM_TIME := 5.0
const BLOOM_RADIUS := 64.0
const BLOOM_HEAL := 0.012
const WOOL_TIME := 6.0 ## 따스한 양털
const WOOL_GUARD := 0.1
const BANDAGES := 3 ## 단단한 붕대
const BANDAGE_TIME := 3.0
const BANDAGE_HEAL := 0.015
const BANDAGE_REACH := 3.6 ## 기본 공격 거리의 배수
const BANDAGE_HALF_WIDTH := 13.0
const BANDAGE_DRAWN := 160.0 ## 그림에 그려진 길이
const STITCH_MAX := 8 ## 피와 살을 꿰매낸
const STITCH_HEAL := 0.05
const STITCH_COUNTER := 4.0
const STITCH_COUNTER_WAIT := 0.5
const DOCTOR_PENALTY := 0.2 ## 군의관
const DOCTOR_STEP := 5.0 ## 숙련 이만큼마다 1%p씩 덜 줄어든다.
const DOCTOR_CARE := 0.25
const MEMORY_CARE := 0.25 ## 기억할 마음
const LONGING_MAX := 10 ## 반짝이는 동경
const LONGING_TIME := 3.0
const LONG_VEIL_WAIT := 5.0
const LONG_VEIL_TIME := 5.0
const LONG_VEIL_RATIO := 0.005
const SHINE_RATIO := 0.1 ## 반짝임 속 스테이지
const SHINE_CAP := 0.02
const LOVE_CARE := 0.25 ## 초록빛 노래
const RESIST_TIME := 20.0
const BEAT_TIME := 5.0 ## 성광소야곡
const GUIDES_MAX := 5
const GUIDE_HEAL := 0.002
const BEAT_SHIELD := 0.03
const BEAT_GUARD := 0.05
const BEATING_RATIO := 0.5 ## 이어지는 박동
const BEATING_CAP := 0.1
const BEATING_TIME := 5.0
const REGAINED_RAISE := 15
const PRAISE_RAISE := 6 ## 칭찬 스티커
const FIFTH_STRIKE := 5 ## 신성탄(아이템)
const KIT_LINE := 0.4 ## 약품 가방
const NAMES_TIME := 3.0 ## 잊지 않은 이름들

## 테라기담 2: 세레스
const MAGAZINE := 6
const RELOAD_TIME := 2.0
const WEAK_TIME := 4.0 ## 재장전 뒤의 취약
const WEAK_HURT := 0.15
const QUICK_RELOAD := 1.2 ## 빠른 손
const QUICK_WEAK := 0.08
const HOLY_EVERY := 3 ## 신성탄이 돌아오는 재장전의 횟수
const HOLY_POWER := 0.15
const SANCT_MAX := 3 ## 신성
const SANCT_TIME := 10.0
const SANCT_HEAL := 0.003
const RADIANCE_MAX := 20 ## 광휘
const RADIANCE_POWER := 0.05 ## 중첩 하나가 1초마다 주는 피해(민첩의 비율)
const RADIANCE_KEEP := 2.0 / 3.0
const RADIANCE_MORE := 2 ## Q/E/R이 맞은 적에게 더 쌓이는 광휘
const CHARIOT_LINE := 5 ## 전차
const CHARIOT_POWER := 0.1
const CHOICE_TIME := 5.0 ## 선택의 결과
const CHOICE_ALLY := 0.03
const CHOICE_HEAL := 0.01
const CHOICE_SELF := 0.01
const CHOICE_FLOOR := 0.1
const POP_REACH := 3.4 ## 펑!펑!과 불꽃놀이!가 닿는 거리(기본 공격 거리의 배수)
const POP_RADIUS := 40.0
const POP_MORE := 0.2
const FIREWORK_RADIUS := 72.0
const RAPID_MORE := 0.05
const RAPID_GAP := 0.09
const BOMB_CHANCE := 0.25 ## 반짝!펑!
const BOMB_RADIUS := 26.0
const BOMB_RADIANCE := 3
const BOMB_HEAL := 0.003
const SPARKLE_RADIANCE := 2 ## 반짝반짝!
const SPARKLE_POWER := 0.1
const LAST_SHOT_RAISE := 15
const COPY_BULLET_MP := 10.0 ## 이담연이 베낀 세레스의 스킬이 한 발에 쓰는 MP

## 나히아: 키리사키 레이
const REI_WATCH_TIME := 8.0 ## 관찰
const REI_WATCH_DEEP := 12.0
const EXPOSE_TIME := 10.0 ## 약점 식별
const VITAL_SPOT := 1.0 / 0.75 ## 급소: 두 번째 베기의 1d근력 x 0.75가 x 1.0이 된다.
const SCORN_LINE := 0.5 ## 약자 멸시
const SCORN_WEAK := 0.05
const SCORN_LEECH := 0.1
const SCORN_CAP := 0.01
const SCORN_CAP_MORE := 0.02
const CUT_DRAWN := 80.0 ## 베는 그림에 그려진 반지름
const BLOCK_DRAWN := 84.0
const BODY_CUT_REACH := 1.8 ## 기본 공격 거리의 배수
const BODY_CUT_ANGLE := 65.0
const BODY_CUT_MORE := 0.3
const INCISION_COUNT := 3
const INCISION_REACH := 160.0
const FUNC_BLOCK_REACH := 1.8
const FUNC_BLOCK_TIME := 5.0
const FUNC_BLOCK_WEAK := 0.2
const FUNC_BLOCK_SLOW := 0.3
const FUNC_BLOCK_SLOW_BOSS := 0.15
const QUIRK_CUT_REACH := 2.2
const QUIRK_CUT_ANGLE := 80.0
const QUIRK_CUT_REST := 15.0 ## 쿨타임을 아무리 줄여도 이보다 짧아지지 않는다.
const CUT_STEP := 10.0 ## 마력 이만큼마다 1초
const CUT_MIN := 3.0
const CUT_MAX := 10.0
const CUT_HURT := 0.1
const CUT_SLOW := 0.2
const CUT_STUN := 1.5
const CUT_WEAK_BOSS := 0.5
const CUT_CORE_BOSS := 3.0
const BETRAY_REACH := 30.0 ## 제어를 잃은 몹이 다른 몹을 때리는 거리
const BETRAY_REACH_BOARD := 72.0
const BETRAY_INTERVAL := 1.0
const BETRAY_POWER := 2.0
const PERFECT_RAISE := 15
## 보스 레이가 나에게 거는 것
const REI_BLOCK_WEAK := 0.2
const REI_BLOCK_SLOW := 0.3
const CUT_BOSS_TIME := {"make": 5.0, "control": 2.5, "boost": 3.0, "core": 3.0}
const CUT_BOSS_HURT := 0.1
## 나히아 아이템
const FEATHER_EVERY := 15.0
const FEATHER_REACH := 110.0
const FEATHERS := 12
const FEATHER_POWER := 2.0
## 태독시 아이템
const NEEDLE_EVERY := 3.0
const NEEDLE_POISON := 0.3
const REMAINS_TIME := 6.0 ## 퇴행 시테러의 유해
const EAT_TIME := 1.5
const EAT_HEAL := 0.3
const PIECE_DAMAGE := 2.0 ## 체스 몹의 공격력(들개 피해의 배수)
const KNIGHT_SURE_RATIO := 0.1 ## 나이트의 피해에서 보호막과 피해 감소를 무시하는 비율


## 레벨 L에서 다음 레벨까지 필요한 경험치
static func xp_to_next(level: int) -> int:
	var n := level - 1
	return int(10.0 + 5.0 * n + 0.5 * n * n)


## 첫 보스 다음부터는 웨이브마다 이만큼씩 더 곱해서 뒤로 갈수록 기하급수적으로 어려워진다.
const LATE_WAVE := 10
const LATE_HP := 1.07
const LATE_DAMAGE := 1.06
const LATE_BOSS := 0.5 ## 보스는 이미 많이 강해서, 더 곱하는 웨이브의 수를 이만큼만 센다.
const BOSS_CALM := 1.04 ## 보통 보스전: 11웨이브부터 웨이브마다 보스의 공격력을 이만큼 나눈다.
const BOSS_TOUGH := 0.6 ## 보통 보스전: 덜어 낸 공격력을 이 지수만큼 체력으로 옮긴다.
## 보통 보스전: 공격 한 번에 한도가 있는 대신 조금 더 빠르다.
const BOSS_QUICK := 1.1 ## 다음 기술까지 기다리는 시간이 이만큼 빨리 준다.
const BOSS_STRIDE := 1.08 ## 걷는 빠르기의 배수
const BOSS_TEMPO := 0.95 ## 예고에서 공격까지 걸리는 시간의 배수
const BOSS_BLOW_CAP := Vector2(60, 11.5) ## 시련이 아닌 곳에서 보스의 공격 한 번이 깎는 체력의 한도: 처음 값, 웨이브마다 느는 값
const MOB_CALM := 1.04 ## 시련이 아닌 곳의 몹: 11웨이브부터 웨이브마다 공격력을 이만큼 나눈다.
const MOB_TOUGH := 0.6 ## 덜어 낸 공격력을 이 지수만큼 체력으로 옮긴다.
const MOB_BLOW_CAP := Vector2(30, 5.75) ## 시련이 아닌 곳에서 몹의 공격 한 번이 깎는 체력의 한도: 처음 값, 웨이브마다 느는 값
const LATE_HASTE := 0.015 ## 몹이 공격하는 빠르기는 더해서 늘고 LATE_HASTE_MAX에서 멈춘다.
const LATE_HASTE_MAX := 1.5


## 후반 난이도가 붙은 웨이브의 수
static func late(wave: int) -> int:
	return maxi(wave - LATE_WAVE, 0)


static func late_haste(wave: int) -> float:
	return minf(1.0 + LATE_HASTE * late(wave), LATE_HASTE_MAX)


static func enemy_count(wave: int) -> int:
	return mini(10 + 3 * (wave - 1), 150)


static func dog_stats(wave: int) -> Dictionary:
	var stats := _growth(wave)
	if Trials.active() == "": # 뒤로 갈수록 세게 때리기보다 오래 버틴다.
		var calm := pow(MOB_CALM, late(wave))
		stats.damage /= calm
		stats.hp *= pow(calm, MOB_TOUGH)
	return stats


## 몹과 보스가 함께 쓰는 웨이브별 기준
static func _growth(wave: int) -> Dictionary:
	var n := wave - 1
	return {
		"hp": 4.0 * pow(1.13, n) * pow(LATE_HP, late(wave)),
		"damage": 2.5 * pow(1.09, n) * pow(LATE_DAMAGE, late(wave)),
		"speed": 54.0 * minf(1.0 + 0.015 * n, 1.6),
		"xp": 1 + int(n / 2.0),
	}


static func piece_stats(kind: String, wave: int) -> Dictionary:
	var stats := dog_stats(wave)
	var piece: Dictionary = PIECES[kind]
	stats.hp *= piece.hp
	stats.damage *= PIECE_DAMAGE
	stats.xp *= piece.worth
	return stats.merged(piece)


static func alley_stats(kind: String, wave: int) -> Dictionary:
	var stats := dog_stats(wave)
	for stat in ["hp", "damage", "speed"]:
		stats[stat] *= ALLEY[kind][stat]
	stats.xp *= ALLEY[kind].worth
	return stats


static func ruin_stats(kind: String, wave: int) -> Dictionary:
	var stats := dog_stats(wave)
	for stat in ["hp", "damage", "speed"]:
		stats[stat] *= RUIN[kind][stat]
	stats.xp *= RUIN[kind].worth
	return stats


static func nahia_stats(kind: String, wave: int) -> Dictionary:
	var stats := dog_stats(wave)
	for stat in ["hp", "damage", "speed"]:
		stats[stat] *= NAHIA[kind][stat]
	stats.xp *= NAHIA[kind].worth
	return stats


static func garden_stats(kind: String, wave: int) -> Dictionary:
	var stats := dog_stats(wave)
	for stat in ["hp", "damage", "speed"]:
		stats[stat] *= GARDEN[kind][stat]
	stats.xp *= GARDEN[kind].worth
	return stats


static func web_stats(kind: String, wave: int) -> Dictionary:
	var stats := dog_stats(wave)
	for stat in ["hp", "damage", "speed"]:
		stats[stat] *= WEB[kind][stat]
	stats.xp *= WEB[kind].worth
	return stats


## grade는 심해 0, 부영양 1, 퇴행 2
static func seaborn_stats(family: String, grade: int, wave: int) -> Dictionary:
	var stats := dog_stats(wave)
	var data: Dictionary = SEABORN[family][grade]
	stats.hp *= data.hp
	stats.damage *= data.damage
	stats.speed *= SEABORN_FAMILY[family].speed
	stats.xp *= data.worth
	stats.nerve = data.nerve
	return stats


## 보스가 떨어뜨리는 경험치. 그 웨이브에서 몹을 모두 잡은 경험치의 배수
static func boss_xp(wave: int) -> int:
	return roundi(enemy_count(wave) * dog_stats(wave).xp * BOSS_XP)


## 보스는 어느 웨이브에 나오든 같은 공식으로 강해진다. 시련의 보스는 훨씬 강하다.
static func boss_stats(wave: int) -> Dictionary:
	var stats := _growth(wave)
	var step := clampf(wave / 10.0 - 1.0, 0.0, 9.0)
	var eased := late(wave) * (1.0 - LATE_BOSS)
	stats.hp *= (40.0 + 10.0 * step) / pow(LATE_HP, eased)
	stats.damage *= 4.5 * (1.0 + 0.1 * step) / pow(LATE_DAMAGE, eased)
	if Trials.active() != "":
		stats.hp *= Trials.boss("hp")
		stats.damage *= Trials.boss("damage")
	else: # 뒤로 갈수록 세게 때리기보다 오래 버틴다.
		var calm := pow(BOSS_CALM, late(wave))
		stats.damage /= calm
		stats.hp *= pow(calm, BOSS_TOUGH)
	return stats

const PRO_COOLDOWN_MAX := 0.75 ## 숙련으로 줄일 수 있는 쿨타임의 한계. 강화로 숙련이 100을 넘을 수 있고, 합리의 시련으로 한계도 오른다.
const COOLDOWN_MIN := 0.2 ## 쿨타임이 모두 사라져도 같은 스킬 사이에 남는 간격(초)

# --- 보스 베르나와 세레스 ---

const GUN_AMMO := 6 ## 세레스의 탄창
const GUN_RELOAD := 2.5
const GUN_RELOAD_HURT := 1.3 ## 재장전하는 동안 받는 피해의 배수
const GUN_HOLY_EVERY := 3 ## 이만큼 재장전할 때마다 첫 발이 신성탄
const GUN_HOLY_EVERY_TRIAL := 2
const GUN_KEEP := 118.0 ## 세레스가 거리를 두는 정도
const GUN_BANG_TIME := 0.6 ## 탕!
const GUN_BANG := Vector2(330, 7) ## 길이, 폭의 절반
const GUN_BANG_POWER := 1.4
const GUN_POP_TIME := 0.9 ## 펑!펑!
const GUN_POP_GAP := 0.35
const GUN_POP_RADIUS := 34.0
const GUN_POP_AHEAD := 46.0 ## 둘째 원이 움직이는 쪽으로 앞선 거리
const GUN_POP_POWER := 1.7
const GUN_WORK_TIME := 1.2 ## 불꽃놀이!
const GUN_WORK_GAP := 0.3
const GUN_WORK_RADIUS := 44.0
const GUN_WORK_FAR := 74.0 ## 바깥 원 넷이 가운데에서 떨어진 거리
const GUN_WORK_POWER := 2.2
const GUN_RAPID := 5 ## 탕!탕!탕!탕!탕!...+
const GUN_RAPID_TIME := 1.0
const GUN_RAPID_GAP := 0.3
const GUN_RAPID_TURN := 16.0 ## 띠와 띠 사이의 각도
const GUN_RAPID_POWER := 1.4
const GUN_HOLY_TIME := 1.0 ## 신성탄
const GUN_HOLY_HALF := 21.0
const GUN_HOLY_POWER := 3.0
const GUN_RADIANCE_MAX := 5 ## 세레스의 총에 맞아 나에게 쌓이는 광휘
const GUN_RADIANCE := 0.004 ## 중첩 하나가 1초마다 깎는 최대 체력의 비율
const GUN_ALONE_POWER := 1.15 ## 베르나가 먼저 쓰러졌을 때
const GUN_ALONE_TIME := 5.0
const GUN_ALONE_LOSS := 0.01

const MEDIC_BELL_TIME := 1.0 ## 방울 소리
const MEDIC_BELL := Vector2(32, 96) ## 고리의 안쪽과 바깥쪽 반지름
const MEDIC_BELL_POWER := 2.0
const MEDIC_WRAP_TIME := 0.8 ## 단단한 붕대
const MEDIC_WRAP := Vector2(230, 10)
const MEDIC_WRAP_POWER := 1.7
const MEDIC_WRAP_SLOW := 2.0 ## 맞으면 30% 느려지는 시간(초)
const MEDIC_BANDAGE := 3
const MEDIC_BANDAGE_TRIAL := 5
const MEDIC_BANDAGE_TICK := 3.0
const MEDIC_BANDAGE_HEAL := 0.004
const MEDIC_WOOL_TIME := 1.0 ## 따스한 양털
const MEDIC_WOOL := Vector2(320, 14)
const MEDIC_WOOL_GAP := 52.0 ## 뭉치와 뭉치 사이
const MEDIC_WOOL_POWER := 2.0
const MEDIC_FIELD_TIME := 1.1 ## 이지러진 꽃밭
const MEDIC_FIELD_LAST := 5.0
const MEDIC_FIELD_RADIUS := 34.0
const MEDIC_FIELD_FAR := 88.0
const MEDIC_FIELD_POWER := 1.8
const MEDIC_FIELD_TICK := 0.8 ## 꽃밭에 서 있을 때 1초마다 주는 피해의 배수
const MEDIC_FIELD_HEAL := 0.003
const MEDIC_STITCH_TIME := 1.3 ## 피와 살을 꿰매낸
const MEDIC_STITCH_HALF := 8.0
const MEDIC_STITCH_POWER := 2.4
const MEDIC_STANCE := 2.0
const MEDIC_COUNTER_TIME := 0.7
const MEDIC_COUNTER_REST := 0.5
const MEDIC_COUNTER := Vector2(260, 8)
const MEDIC_COUNTER_POWER := 1.5
const MEDIC_ALONE_INTERVAL := 0.85 ## 세레스가 먼저 쓰러졌을 때

const PAIR_INTERVAL := 0.6 ## 기술과 기술 사이 간격의 배수
const PAIR_JOINT_INTERVAL := 12.0 ## 합동기 간격(초)
const PAIR_TEMPO := 0.9 ## 시련이 아닐 때 예고에서 공격까지 걸리는 시간에 BOSS_TEMPO와 함께 곱하는 값
const PAIR_CROWD := 0.3 ## 짝이 넓은 기술을 쓰는 동안 넓은 기술이 겹칠 확률
const PAIR_CROWD_TRIAL := 0.5
const PAIR_TREAT_LINE := 0.75 ## 야전 치료
const PAIR_TREAT_MOBS := 4
const PAIR_TREAT_TIME := 8.0
const PAIR_TREAT_HEAL := 0.005
const PAIR_MEMORY_LINE := 0.25 ## 눈앞의 기억과 마주하기
const PAIR_MEMORY_ROUNDS := 3
const PAIR_MEMORY_TIME := 2.5
const PAIR_MEMORY_POWER := 3.0
const PAIR_MEMORY_REACH := 55.0 ## 가까운 안전한 자리까지의 거리
const PAIR_FACE_RADIUS := 27.0
const PAIR_FACE_STUN := 4.0
const PAIR_RIBBON_TIME := 5.0 ## 별빛 붕대
const PAIR_RIBBON := Vector2(96, 9)
const PAIR_RIBBON_POWER := 2.0
const PAIR_CRACKER_TIME := 0.9 ## 양털 폭죽
const PAIR_CRACKER_GAP := 0.8
const PAIR_CRACKER_RADIUS := 48.0
const PAIR_CRACKER_POWER := 2.4
const PAIR_BACK_TIME := 4.0 ## 등을 맡기다
const PAIR_BACK_GAP := 0.75
const PAIR_BACK_ANGLE := 1.0 ## 막는 방향의 폭(라디안)
const PAIR_BACK_TURN := 1.1
const PAIR_CARE_TIME := 6.0 ## 시련: 살리는 손
const PAIR_CARE_HITS := 4
const PAIR_CARE_HP := 0.3
const PAIR_SONG_LINE := 0.75 ## 시련: 성광소야곡
const PAIR_SONG_TIME := 5.0
const PAIR_SONG_SHIELD := 0.03
const PAIR_STARS := 4
const PAIR_STAR_TIME := 1.0
const PAIR_STAR_RADIUS := 26.0
const PAIR_STAR_POWER := 1.6

# --- 계원의 아이템 ---

const CRACKER_WAIT := 1.0 ## 반짝이는 폭죽 상자
const CRACKER_POWER := 0.3
const CRACKER_SCORCH := 2
const JELLY_WAIT := 2.0 ## 해파리 우산
const JELLY_PROOF := 0.35 ## 존재증명이 나올 확률. 나머지는 지각
const JELLY_DESCEND := 0.1 ## 강림ㅡ강명이 나올 확률
const JELLY_POWER := {"sense": 0.5, "proof": 0.6, "descend": 2.5}
const JELLY_HEAL := 0.005
const JELLY_MP := 5.0
