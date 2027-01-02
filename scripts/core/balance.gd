class_name Balance
## 난이도와 성장 수치를 모아 둔 곳. 밸런스를 바꿀 때는 이 파일만 고치면 된다.

# --- 플레이어 ---
const BASE_MOVE_SPEED := 78.0
const STRIKE_COOLDOWN := {"bang": 1.0, "basic": 1.6, "cleave": 3.0, "thrust": 3.0, "slam": 3.0, "coward": 2.0, "jab": 1.5, "lance": 2.0,
	"step": 2.5, "whack": 2.0, "whip": 2.5, "clock": 2.0, "cloud": 2.5, "gold": 2.0,
	"yap": 2.0, "flame": 1.5, "ram": 2.5, "soul": 2.5, "resonance": 2.0, "holy": 2.5, "manifest": 2.5, "galla": 2.0, "fork_spoon": 1.5, "ray": 2.5, "knife": 2.0, "knife_slash": 2.0, "knife_stab": 2.0,
	"yukhap": 2.5, "yukhap_stab": 2.5, "yukhap_cut": 2.5, "yj_iai": 3.0, "crush": 2.0, "blood_lance": 2.0, "blood_sweep": 2.0, "iron_wire": 2.0, "twin_blades": 2.0, "good_faith": 2.5, "face_it": 2.0, "colpi": 3.0, "luna_dagger": 2.0, "do_slash": 2.0, "sie_light": 2.0, "water_blade": 3.0, "dabi_toss": 3.0, "yeh_sword": 3.0, "yeh_stab": 3.0, "mab_split": 3.0, "jin_aura": 1.5, "jin_baek": 1.5, "srn_flow": 1.2, "srn_cut": 1.2, "srn_tide": 1.2, "sila_hwa": 3.0, "ric_smash": 3.0, "cal_dissect": 2.0, "chh_sword": 3.0, "tj_mak": 3.0, "tj_magi": 3.0, "ana_shot": 3.0, "yj_sword": 3.0, "sis_cross": 3.0, "el_bolt": 1.2, "el_over": 3.0, "sw_sword": 2.0, "sw_pierce": 2.0, "sw_cleave": 2.0, "sw_rend": 2.0, "sw_space": 2.0, "sw_mace": 2.0, "jg_command": 2.0, "jr_zon": 2.0, "yo_two": 3.0, "remi_cut": 2.0, "remi_harpoon": 4.0, "mat_come": 3.0} ## SPACE 공격마다의 쿨타임(초)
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
const DICE_WAVES := 30 ## 보통 플레이에서 이 배수의 웨이브를 깰 때마다 YAME DICE를 하나 준다.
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

# --- 아이템 등급 보너스 ---
const LIFT_FINE := 7 ## 고급: 주 스탯에 더하는 값. 주 스탯이 둘이면 나눠서 올린다.
const LIFT_RATIO := {3: 0.1, 4: 0.2} ## 신화, 전설: 주 스탯이 오르는 비율
const LIFT_UNIQUE := 0.2 ## 특이: 모든 스탯이 오르는 비율
const LIFT_UNIQUE_MAX := 0.4
const LIFT_UNIQUE_STEP := 0.01
const LIFT_UNIQUE_WAVE := 40 ## 이 웨이브 뒤로 LIFT_UNIQUE_EVERY 웨이브마다 한 단계씩 커진다.
const LIFT_UNIQUE_EVERY := 3

# --- 능력 카드 ---
const FUSE_RATIO := 0.2 ## 합성으로 붙는 효과는 카드의 이만큼만 적용된다.
const PACT_COST := 0.1 ## 피의 계약 한 장마다 줄어드는 최대 체력의 비율
const SPARK_RADIUS := 36.0 ## 남은 불씨가 터지는 반지름
const WARMTH_DELAY := 1.5 ## 불가의 온기가 시작될 때까지 가만히 있어야 하는 시간(초)
const OPENING_TIME := 10.0 ## 타오르는 시작이 이어지는 시간(초)
const BRINK_LINE := 0.4 ## 배수진이 켜지는 체력의 비율

# --- 피스 사무소 ---
const GUARD_MAX := 0.6 ## 받는 피해 감소를 모두 더한 값의 상한
const CAP_GUARD := 0.5 ## 한 번에 깎는 체력의 한도는 받는 피해 감소의 이만큼만 낮아진다.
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
const REPLICA_MULT := 1.8 ## 같은 스탯이면 다 맞았을 때 다인슬레이브의 불스아이보다 약하지 않게
const REPLICA_FLAT := 80.0
const CONE_TIME := 0.22 ## 랜스를 앞세운 돌진
const CONE_RIDE := 0.75 ## 랜스의 길이에서 직접 달려 나가는 몫
const AFTER_TIME := 10.0 ## 거미집 아이템의 "스킬 사용 후" 효과
const ECHO_DELAY := 1.0 ## 지혜성도
const STACK_WAIT := 0.5 ## 천이성, 천이성도와 퀴네에 아이템에 쌓이는 회피는 이 간격(초)마다 한 번만 센다.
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
const BOND_LINE := 0.3 ## 다인전: 체력이 이 비율 이하이거나 흐트러진 같은 팀 사람만 대신 맞아 준다.
const BOND_HEAL := 0.5 ## 피스 사무소의 회복이 같은 팀 사람에게 닿는 비율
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
const RAIL_LENGTH := 420.0 ## 철도를 걷는 부츠: 열차가 달리는 길이
const RAIL_WIDTH := 34.0 ## 길의 절반 너비
const RAIL_TIME := 0.45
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
const GALE_MAX := 5 ## 화이트나이트 공방제 가속신발: 1초마다 1씩 쌓이는 가속
const GALE_REST := 1.0 ## 이보다 오래 멈추면 가속이 사라진다.
const GALE_FAITH := 2.0 ## 가속이 최대일 때 신앙이 줄어드는 빠르기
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
const TEAM_NEWS_TICK := 0.2 ## 다인전: 맞은 것을 같은 팀에게 알리는 가장 짧은 간격(초)
const TEAM_REVENGE := 0.5 ## 다인전: 같은 팀 사람이 맞을 때 쌓이는 앙갚음. 두 번에 1
const TEAM_REVENGE_WAIT := 1.0 ## 다인전: 한 사람 몫이 다시 쌓일 때까지(초)
const BULLSEYE_REACH := 3.4
## 아르가네스 - 플레임: 누르고 있는 동안 FLAME_TICK초마다 태운다.
const FLAME_TICK := 0.2
const FLAME_MP := 4.0 ## 1초에 쓰는 MP
const FLAME_START := 4 ## 이만큼 태울 MP가 있어야 켜진다.
const FLAME_BEAT := 10 ## 이만큼 태울 때마다 SPACE 스킬을 한 번 쓴 것으로 센다.
const FLAME_POWER := 0.7 / 1.5 ## 한 번 태울 때의 피해(표에 적힌 피해의 배수)
const FLAME_PUSH := 220.0 ## 추악하고 미천한 것: 한 번 태울 때 밀어내는 힘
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
const UNBREAKABLE_MAX := 0.45 ## 부숴지지 않는 옷의 진가가 깨어났을 때의 방패 한도
const UNBREAKABLE_STEADY := 3.0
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
## 다인전: 한 명 늘 때마다 커지는 비율
const PARTY_STEADY := 4 ## 이 수를 넘으면 몹의 수와 예고, 기술의 간격은 그대로 두고, 아래 PARTY_LATE_ 값으로 바뀐다.
const PARTY_MOB_COUNT := 0.5
const PARTY_MOB_HP := 0.2
const PARTY_MOB_DAMAGE := 0.05
const PARTY_BOSS_HP := 0.8
const PARTY_BOSS_DAMAGE := 0.1
const PARTY_LATE_MOB_HP := 0.4 ## PARTY_STEADY를 넘은 사람마다 커지는 몹의 체력. 수를 늘리지 않는 대신이다.
const PARTY_LATE_HARM := 0.5 ## PARTY_STEADY를 넘은 사람은 적의 피해를 이만큼만 더 키운다. 맞는 사람의 체력은 늘지 않기 때문이다.
## 다인전의 시련은 한 명 늘 때마다 여기에 더 어려워진다: 피해와 기믹이 돌아오는 빠르기는 더하고, 예고와 기술 사이의 간격은 줄인다.
const PARTY_TRIAL_MORE := {"damage": 0.25, "hurry": 0.15}
const PARTY_TRIAL_LESS := {"tempo": 0.1, "interval": 0.12}
const PARTY_TRIAL_LEAST := {"tempo": 0.5, "interval": 0.35} ## 아무리 줄여도 피할 틈은 남긴다.
const PARTY_TRIAL_CHAIN := 2 ## 이만큼 늘 때마다 연속 기술이 하나 는다.
const PARTY_TRIAL_MOBS := {"damage": 0.15, "haste": 0.05}

## 다인전: 아이템 던지기
const TOSS_REACH := 64.0 ## 던져서 떨어지는 거리
const TOSS_SPREAD := 0.3 ## 이어서 던진 것이 겹치지 않게 좌우로 벌어지는 각도
const TOSS_HEIGHT := 24.0
const TOSS_FLIGHT := 0.45 ## 날아가는 시간(초). 떨어진 뒤부터 주울 수 있다.
const TOSS_WAIT := 1.5 ## 던진 사람이 다시 줍지 못하는 시간(초)
const TOSS_FORGET := 8.0 ## 던진 사람이 물러나지 않아도 다시 주울 수 있게 되는 시간(초)
const TOSS_ASK_AGAIN := 2.0 ## 방장의 답이 없을 때 다시 묻기까지(초)
const TOSS_FAR := 320.0 ## 보스전이 끝나거나 테마가 바뀔 때, 모두에게서 이보다 멀리 놓인 것은 곁으로 옮긴다.
const TOSS_PULL := 260.0 ## 주운 사람에게 날아가는 빠르기
const REVIVE_HP := 0.5 ## 보스를 잡아 다시 일어날 때의 체력
const REVIVE_SAFE := 2.0
const MAX_ALIVE := 70
## 경쟁전
const DUEL_RISE := 5.0 ## 마지막 웨이브 전에 쓰러진 뒤 다시 일어날 때까지(초)
const DUEL_ARENA := Vector2i(11, 9) ## 싸움터의 칸
const DUEL_GAP := 130.0 ## 싸움터의 가운데에서 처음 서는 자리까지
const DUEL_COUNT := 3.0 ## 싸움을 시작하기 전에 세는 시간(초)
const DUEL_POWER := 0.68 ## 상대의 체력은 그 웨이브의 보스를 이 값으로 나눈 만큼 버틴다. duel_power()가 쓴다.
const DUEL_HP := Vector2(40, 28) ## 그 웨이브까지 온 사람의 보통 최대 체력: 처음 값, 웨이브마다 느는 값
const DUEL_BLOW_CAP := 0.3 ## 한 번에 잃는 체력의 한도(최대 체력의 비율)
const DUEL_SEEP_CAP := 0.01 ## 1/15초마다 스며들 수 있는 피해의 한도(최대 체력의 비율). 넘는 것은 때린 피해로 셈한다.
const DUEL_STUN_MAX := 1.0 ## 한 번에 기절하는 시간의 한도(초)
const DUEL_STUN_REST := 3.0 ## 기절에서 깬 뒤 다시 기절하지 않는 시간(초)
const DUEL_PACE_MIN := 0.5 ## 아무리 느려져도 남는 이동 속도
const DUEL_HEAL_RATE := 0.02 ## 1초에 회복할 수 있는 양(최대 체력의 비율). 쓰지 않으면 DUEL_HEAL_MAX까지 쌓인다.
const DUEL_HEAL_MAX := 0.15
const DUEL_MAX_ALIVE := 140 ## 여럿이어도 동시에 나와 있는 몹은 이만큼까지. 한 웨이브의 수는 그대로다.
const DUEL_BEAT := 1.0 ## 싸움의 세기를 다시 재는 간격(초)
const DUEL_LOSS := 0.04 ## 맞고 있는 사람이 1초에 잃는 체력의 목표(최대 체력의 비율). 모두의 피해에 같은 배수를 곱해 맞춘다.
const DUEL_WEIGHT := Vector2(0.35, 12.0) ## 그 배수의 한도
const DUEL_WEIGHT_STEP := 1.35 ## 그 배수가 한 번에 바뀌는 한도
const DUEL_LIMIT := 60.0 ## 이 시간이 지나면 회복이 막히고 피해가 점점 커진다.
const DUEL_LATE := 0.05 ## 그 뒤로 1초마다 커지는 피해
const DUEL_TIE := 0.4 ## 마지막 두 팀이 이 시간 안에 함께 쓰러지면 무승부

# 점령전
const SIEGE_ARENA := Vector2i(15, 13) ## 싸움터의 칸
const SIEGE_GAP := 225.0 ## 싸움터의 가운데에서 팀의 자리까지
const SIEGE_RING := 160.0 ## 싸움터의 가운데에서 둘레의 땅까지
const SIEGE_RADIUS := 42.0 ## 땅의 반지름
const SIEGE_TAKE := 3.0 ## 빈 땅을 혼자 차지하는 데 걸리는 시간(초). 남의 땅은 비우는 데에도 이만큼 걸린다.
const SIEGE_HELP := 0.5 ## 함께 선 같은 팀 한 명마다 빨라지는 비율
const SIEGE_HELP_MOST := 2.0 ## 여럿이 서도 이만큼까지만 빨라진다.
const SIEGE_SCORE := 0.5 ## 땅 하나가 1초에 주는 점수
const SIEGE_GOAL := 100.0 ## 먼저 모으면 이기는 점수
const SIEGE_TIME := 240.0
const SIEGE_RISE := 5.0 ## 쓰러진 뒤 다시 일어날 때까지(초)
const SIEGE_SAFE := 2.0 ## 일어난 뒤 다치지 않는 시간(초)
const SIEGE_LOSS := 0.08 ## 맞고 있는 사람이 1초에 잃는 체력의 목표. 다시 일어나므로 결투보다 빨리 쓰러진다.

## 새벽까지
const DAWN_TIME := 900.0 ## 해가 뜰 때까지(초)
const DAWN_BOSS_EVERY := 300.0
const DAWN_BOSSES := 2 ## 해가 뜰 때의 보스는 나오지 않는다.
const DAWN_CARD_EVERY := 60.0 ## 이만큼 버틸 때마다 카드를 하나 고른다.
const DAWN_CROWD := 1.5 ## 한 세기가 이어지는 동안 그 웨이브의 몹이 이만큼 되풀이해 나온다.
const DAWN_WARN := 6.0 ## 보스가 나오기 전에 알리는 시간(초)
const DAWN_LIGHT := 120.0 ## 해가 뜨기 전에 하늘이 밝아 오는 시간(초)
const DAWN_BRIGHT := 0.3 ## 그동안 시야 밖의 어둠이 걷히는 정도

## 갈림길
const FORK_LAST := 30
const FORK_PATHS := 3
const FORK_RISKS := {"many": 0.4, "tough": 0.3, "fierce": 0.25, "swift": 0.2, "dark": 0.3}
const FORK_GIFTS := {"fate": 10.0, "cards": 2.0, "stats": 10.0, "item": 1.0, "xp": 0.3, "luck": 3.0}

# 술래잡기
## 모닥불 지키기
const CAMP_AT := Vector2(0, -44) ## 처음 불을 피우는 자리
const CAMP_HP := 500.0 ## 모닥불의 처음 최대 체력
const CAMP_BURN := 1.6 ## 가만히 두어도 1초에 줄어드는 체력
const CAMP_HIT := 6.0 ## 1웨이브의 몹에게 한 번 맞을 때 잃는 체력
const CAMP_HIT_GROWTH := 0.03 ## 한 웨이브마다 더 아파지는 비율
const CAMP_CARD_HP := 10 ## 최대 체력 카드가 웨이브 수마다 올려 주는 모닥불의 최대 체력
const CAMP_CARD_REST := 0.02 ## 회복 카드가 웨이브가 끝날 때마다 살려 주는 비율
const CAMP_NOTICE := 80.0 ## 몹이 불 대신 곁의 사람을 노리는 거리
const CAMP_LURE := 0.3 ## 몹이 불 대신 피로 물든 자에게 이끌릴 확률. 몹마다 나올 때 정해진다.
const CAMP_WOOD := 3.0 ## 한 웨이브에 나오는 장작의 평균
const CAMP_ALONE_COUNT := 0.8 ## 혼자 지킬 때 몹의 수에 곱하는 값
const CAMP_ALONE_WOOD := 4.0 ## 혼자 지킬 때 한 웨이브에 나오는 장작의 평균
const CAMP_WOOD_MORE := 0.5 ## 한 명 늘 때마다 더 나오는 장작
const CAMP_WOOD_LEFT := 16 ## 바닥에 놓일 수 있는 장작의 한도
const CAMP_CARRY := 3 ## 한 사람이 들 수 있는 장작
const CAMP_FEED := 0.15 ## 장작 하나로 살아나는 최대 체력의 비율
const CAMP_FEED_REACH := 34.0
const CAMP_PICK_REACH := 20.0
const CAMP_LOW := 0.25 ## 이 아래면 불 막대가 깜박인다.
const TRAITOR_FEWEST := 4 ## 모닥불의 배신자: 가장 적은 사람 수
const TRAITOR_TWO := 7 ## 이만큼 모이면 배신자가 둘
const TRAITOR_WAVES := 9 ## 이 웨이브까지 지키면 이긴다. 보스가 나오기 전에 끝난다.
const TRAITOR_ROLE := 6.0 ## 시작할 때 역할을 보여 주는 시간(초)
const TRAITOR_FEED := 0.12 ## 배신자가 넣은 장작 하나로 줄어드는 최대 체력의 비율. 땔감도 한 번에 이보다 많이 줄이지 못한다.
const TRAITOR_LATE := Vector2(1.0, 3.0) ## 배신자가 넣은 뒤 불이 줄어들 때까지(초). 누가 넣었는지 바로 드러나지 않게 한다.
const TRAITOR_DIM := 0.55 ## 그때 모두의 시야에 곱하는 값
const TRAITOR_DIM_TIME := 6.0
const TRAITOR_VOTE_AFTER := 2 ## 이 웨이브를 마친 뒤부터 웨이브마다 투표한다.
const TRAITOR_VOTE := 45.0 ## 투표하는 시간(초). 모두 투표하면 바로 끝난다.
const TRAITOR_RESULT := 5.0 ## 투표의 결과를 보여 주는 시간(초)

const TAIL_PICK := 15.0 ## 꼬리잡기: 가짜 꼬리의 색을 고르는 시간(초)
const TAIL_AREA := Vector2(1000, 760) ## 싸움터
const TAIL_APART := 260.0 ## 흩어질 때 서로 떨어지는 거리의 목표
const TAIL_SAFE := 3.0 ## 웨이브가 시작되거나 기절에서 깬 뒤 다른 사람에게 다치지 않는 시간(초)
const TAIL_DOWN := 5.0 ## 체력이 다하면 기절하는 시간(초). 그동안 꼬리를 잘릴 수 있다.
const TAIL_REACH := 30.0 ## 꼬리를 자를 수 있는 거리
const TAIL_LOSS := 0.08 ## 맞고 있는 사람이 1초에 잃는 체력의 목표. SIEGE_LOSS와 같은 뜻이다.
const TAIL_BOX_WAVES := 3 ## 이만큼의 웨이브마다 상자가 하나 생긴다.
const TAIL_BOX_REACH := 18.0
const TAIL_HINT := 2.0 ## 상자가 표적을 가리키는 시간(초)
const TAIL_CALM := 180.0 ## 마지막 웨이브에서 싸움터가 좁아지기 시작할 때까지(초)
const TAIL_SHRINK := 90.0 ## 다 좁아질 때까지(초). 그 뒤로는 회복이 막히고 피해가 커진다.
const TAIL_LEAST := Vector2(260, 200) ## 다 좁아진 싸움터
const TAG_THEMES: Array[String] = ["office", "china", "taedok", "nahia", "garden", "holy_land", "tsa"] ## 숨을 구조물이 있는 테마
const TAG_AREA := Vector2(860, 660)
const TAG_TIME := 150.0
const TAG_TWO := 6 ## 이만큼 모이면 술래가 둘
const TAG_PACE := 100.0 ## 모두의 이동속도
const TAG_IT_PACE := 112.0 ## 술래의 이동속도
const TAG_SIGHT := 190.0
const TAG_REACH := 24.0 ## 이만큼 가까우면 닿은 것으로 친다. 소식이 늦는 만큼 조금 넉넉하다.
const TAG_FREEZE := 2.0 ## 새 술래가 멈춰 있는 시간(초)
const TAG_SAFE := 3.0 ## 방금 술래였던 사람이 잡히지 않는 시간(초)
const TAG_DASH := 100.0 ## 고속이동의 거리. 구조물을 넘는다.
const TAG_DASH_TIME := 0.18
const TAG_DASH_WAIT := 4.0

const RUSH_TIME := 1.0 ## 신발.N으로 더 빨라지는 시간(초)
const QUAKE_EVERY := 5 ## 망치.R: 이 횟수째 SPACE 스킬마다 둘레를 친다.
const LAST_STAND_MULT := 10 ## 왕관.Q: 버틸 때 주는 피해, 1d근력의 배수
const BOSS_READY_WAVES := 2 ## 보스전의 이만큼 앞 웨이브부터 보스의 동작 그림을 불러 둔다.
const BOSS_XP := 1.5
const BOSS_ORBS := 14 ## 보스의 경험치가 나뉘어 떨어지는 구슬의 수
const TURN_BACK_CAP := 0.15 ## 일반전에서 한 번에 되돌아오는 피해의 한도(최대 체력의 비율). 시련에는 한도가 없다.
const TURN_BACK := 0.25 ## 공운루가 일반전에서 공격을 피하고 되돌려 주는 피해의 비율
const TRIAL_TURN_BACK := 0.5 ## 시련에서 되돌려 주는 피해의 비율
const BOSS_FATE_POINTS := 5 ## 보스를 쓰러뜨리면 더 얻는 운명점

# --- 몹 ---
const BITE_RANGE := 17.0
const BITE_WARNING := 0.5 ## 들개가 물 자리를 예고하는 시간(초)
const BITE_RADIUS := 13.0
const BITE_INTERVAL := 1.3 ## 예고를 시작한 뒤 다시 물기까지의 시간(초)
## 첫 테마의 1~9웨이브에서만 몹의 체력과 피해에 곱하는 값. 어느 테마로 시작해도 어려움이 비슷하게 맞춘다. 적지 않은 테마는 그대로다.
const FIRST_THEME := {
	"chess": {"damage": 0.85},
	"office": {"damage": 0.8},
}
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
## 홍원의 몹. hp, damage, speed는 들개의 배수, worth는 들개 몇 마리 몫인지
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
const HOLY := { ## 성국의 몹
	"pilgrim": {"hp": 1.0, "damage": 1.0, "speed": 1.0, "worth": 1},
	"censer": {"hp": 1.0, "damage": 1.2, "speed": 0.85, "worth": 2},
	"lancer": {"hp": 2.0, "damage": 1.4, "speed": 0.95, "worth": 3},
	"bellman": {"hp": 3.0, "damage": 1.8, "speed": 0.8, "worth": 4},
	"templar": {"hp": 9.0, "damage": 2.5, "speed": 0.6, "worth": 10},
}
const ELF := { ## 엘븐하임의 엘프와 하이엘프
	"elf_blade": {"hp": 0.9, "damage": 1.0, "speed": 1.3, "worth": 1},
	"elf_archer": {"hp": 0.8, "damage": 1.1, "speed": 1.2, "worth": 2},
	"elf_spirit": {"hp": 0.9, "damage": 1.2, "speed": 1.1, "worth": 2},
	"high_blade": {"hp": 3.6, "damage": 1.6, "speed": 1.3, "worth": 5},
	"high_archer": {"hp": 3.2, "damage": 1.6, "speed": 1.2, "worth": 5},
	"high_spirit": {"hp": 3.6, "damage": 1.8, "speed": 1.1, "worth": 6},
}
const TREE_BLOW := 100000.0 ## 세계수는 한 번에 이만큼 다쳐야 부서진다. 모자란 피해는 쌓이지 않는다.
const TREE_REACH := 60.0 ## 스탯으로 어림한 피해의 이만큼으로도 TREE_BLOW에 못 미치면 세계수를 때리는 것으로 치지 않는다.
const TREE_FALL_TIME := 2.0 ## 세계수가 무너지고 보스전으로 넘어가기까지(초)
const ELF_LAND := Vector2(80, 145) ## 세계수에서 뛰어내리는 자리까지, 플레이어에게서 떨어진 거리
const TEMPLARS_MAX := 3 ## 한 웨이브에 나오는 신전 기사
const TEMPLAR_GUARD := 0.5 ## 신전 기사가 정면에서 막아 내는 피해의 비율
const TEMPLAR_ANGLE := 70.0 ## 정면으로 치는 각도의 절반
const TEMPLAR_TURN := 1.3 ## 신전 기사가 몸을 돌리는 빠르기(1초에 몇 라디안)
const CENSER_TIME := 4.0 ## 향로의 연기가 남는 시간(초)
const CENSER_RADIUS := 30.0
const CENSER_MP := 4.0 ## 연기 안에서 1초마다 줄어드는 MP
## 보스 루나. 시간은 예고에서 공격까지(초), 힘은 공격력의 배수
const LUNA_LINES := [0.7, 0.4] ## 다음 페이즈로 넘어가는 체력
const LUNA_BURST := [1.0, 78.0, 2.0] ## 신성 방출 [시간, 반지름, 힘]
const LUNA_SHARDS := 6 ## 깨진 거울: 모이는 파편의 수
const LUNA_SHARD_REST := 1.0 ## 파편이 하나 더 생기기까지
const LUNA_SHARD_LINE := [1.1, 6.0, 2.2] ## [시간, 폭의 절반, 힘]
const LUNA_UNLOCK := [1.4, 112.0, 2.6] ## 자물쇠 풀기 [시간, 반지름, 힘]
const LUNA_TAINT := [1.1, 9.0, 2.2] ## 오염된 거울 [시간, 폭의 절반, 힘]
const LUNA_TAINT_LENGTH := 200.0
const LUNA_WARP := [0.9, 80.0, 2.4] ## 공간 왜곡 [시간, 반지름, 힘]
const LUNA_WARP_ANGLE := 32.0
const LUNA_WARP_GAP := 36.0 ## 내 등 뒤로 이만큼 떨어져 나타난다.
const LUNA_WARP_EVERY := 15.0
const LUNA_WARP_EVERY_TRIAL := 10.0
const LUNA_STAB := [0.8, 9.0, 2.2] ## 혼돈의 단검 [시간, 폭의 절반, 힘]
const LUNA_STAB_LENGTH := 76.0
const LUNA_STAB_NEAR := 60.0 ## 이보다 가까우면 찌른다.
const LUNA_STAB_MP := 0.12 ## 2페이즈의 단검이 함께 깎는 MP(최대 MP의 비율)
const LUNA_VEIL_TIME := 1.5 ## 안대를 벗는 동안 서로 공격할 수 없다.
const LUNA_MEDUSA := [1.3, 150.0, 55.0] ## 메두사의 눈 [시간, 반지름, 각도의 절반]
const LUNA_MEDUSA_STUN := 2.0
const LUNA_MEDUSA_REST := 7.0
const LUNA_STARE := [3.0, 200.0, 24.0] ## 마안 [충전, 반지름, 각도의 절반]
const LUNA_STARE_TIME := 5.0
const LUNA_STARE_EVERY := 0.5
const LUNA_STARE_POWER := 0.7
const LUNA_STARE_TURN := 0.55 ## 시선이 따라오는 빠르기(1초에 몇 라디안)
const LUNA_STARE_REST := 14.0
const LUNA_EYE_REST := 9.0 ## 공허의 시련: 거울에 비친 눈을 다시 뜰 때까지
const LUNA_EYE_STUN := 2.0 ## 거울에 비친 눈에 루나가 멈추는 시간
const LUNA_FAITH := 0.25 ## 굳건한 신앙: MP 막대의 길이(최대 체력의 비율)
const LUNA_FAITH_SLOW := 0.5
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
const CHEONYI_MAX := 5 ## 천이성
const CHEONYI_AGI := 2.0
const CHEONYI_SPACE := 0.03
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
const DISPOSAL_MULT := 3.0 ## 벨 때마다 주사위에 곱하는 값. 이것도 불스아이보다 약하지 않게
const DISPOSAL_FLAT := 100.0 ## 마지막 베기에 붙는 피해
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
const DEV_ROOM := 200 ## 모든 아이템이 들어가게 늘린 인벤토리 칸

const GEAR_LEECH_CAP := 0.03 ## 101웨이브부터: 망토.B와 마검ㅡ다인슬레이브가 공격 한 번에 회복할 수 있는 최대 체력의 비율
const RECOVERY_CAP := 0.03 ## 리커버리 프로텍트가 공격 한 번에 회복할 수 있는 최대 체력의 비율

## 테라기담 2: 베르나 메이어
const FAITH_HEAL := 0.15 ## 믿는 선의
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
## 플레이어가 몸으로 밀 수 없는 덩치 큰 몹
const HUGE_MOBS: Array[String] = ["lion", "chief", "wolf", "watcher", "arms", "brute", "giant", "templar"]
const PIECE_DAMAGE := 2.0 ## 체스 몹의 공격력(들개 피해의 배수)
const KNIGHT_SURE_RATIO := 0.1 ## 나이트의 피해에서 보호막과 피해 감소를 무시하는 비율

## 태독시: 이천혜
const CHH_WOUND_MAX := 0.4 ## 상처받은 검귀
const CHH_GWISAL := Vector2(0.02, 0.005) ## 귀살: 1초마다 늘어나는 주는 피해와 받는 피해
const CHH_GWISAL_TIME := 30.0
const CHH_IDLE := 4.0 ## 귀신 걸음걸이: 은신하기까지 공격하지 않는 시간(초)
const CHH_HIDE := 3.0
const CHH_DODGE_EVERY := 20.0
const CHH_SEA_TIME := 6.0 ## 대해의 군주: 걸은 자리가 바다로 남는 시간(초)
const CHH_SEA_STEP := 14.0 ## 이만큼 걸을 때마다 물이 번진다.
const CHH_SEA_RADIUS := 24.0
const CHH_SEA_SLOW := 0.15
const CHH_SEA_SLOW_BOSS := 0.08
const CHH_SEA_POWER := 0.1 ## 바다 위의 적이 더 받는 피해
const CHH_CALM_EVERY := 15.0 ## 바다 위에서 흐트러짐이 풀리는 간격(초)
const CHH_CUT_POWER := 0.6 ## 검술 연마
const CHH_SONG_POWER := 0.4 ## 칼의 노래
const CHH_SONG_RADIUS := 2.0 ## 공격 범위의 배수. 아래의 REACH도 같다.
const CHH_SONG_COUNT := 3
const CHH_SONG_GAP := 0.28
const CHH_SONG_TIME := 8.0
const CHH_SONG_MORE := 0.2
const CHH_FLEET_POWER := 0.15 ## 유령 함대
const CHH_FLEET_SHIPS := 12
const CHH_FLEET_LENGTH := 190.0 ## 포탄이 날아가는 거리
const CHH_FLEET_HALF := 25.0 ## 배 한 줄이 맡는 폭의 절반. 줄 사이가 비지 않는다.
const CHH_FLEET_RADIUS := 26.0 ## 포탄이 터지는 넓이
const CHH_FLEET_SPEED := 420.0
const CHH_SUNSAL_REACH := 3.6 ## 순살
const CHH_SUNSAL_HALF := 18.0
const CHH_SUNSAL_POWER := 1.2
const CHH_SUNSAL_LATE := 2.0
const CHH_THREE_POWER := 0.8 ## 삼검식
const CHH_THREE_REACH := 1.8
const CHH_THREE_ANGLE := 75.0
const CHH_THREE_STEP := 26.0
const CHH_THREE_GAP := 0.24
const CHH_PACHEON_REACH := 2.6 ## 파천검도
const CHH_PACHEON_HALF := 34.0
const CHH_PACHEON_POWER := 1.2
const CHH_PACHEON_SEA := Vector2(82, 10) ## 바다의 반지름과 시간(초)
const CHH_SKY_WAIT := 0.62 ## 삼연: 날아올라 내려칠 때까지(초)
const CHH_SKY_POWER := 1.25
const CHH_SKY_SEA := Vector2(110, 12)
const CHH_STORM_TIME := 3.0
const CHH_STORM_TICK := 0.5
const CHH_STORM_POWER := 0.1
const CHH_STORM_RADIUS := 46.0

## 보스 이천혜
const CHH_BOSS_HP := 0.95
const CHH_BOSS_INTERVAL := 1.7
const CHH_BOSS_SECOND := 0.85
const CHH_BOSS_SEA := Vector2(20, 8) ## 걸은 자리의 반지름과 시간(초)
const CHH_BOSS_SEA_MOST := 220
const CHH_BOSS_SEA_SLOW := 0.15
const CHH_BOSS_SEA_HURT := 0.1
const CHH_BOSS_GWISAL := Vector2(0.04, 0.05) ## 10초마다 늘어나는 주는 피해와 받는 피해
const CHH_BOSS_GWISAL_EVERY := 10.0
const CHH_BOSS_GWISAL_MOST := 10
const CHH_BOSS_HIDE_EVERY := 20.0
const CHH_BOSS_HIDE := 3.0
const CHH_BOSS_CUT := Vector3(74, 60, 0.8) ## 닿는 거리, 좌우 각도, 예고(초)
const CHH_BOSS_CUT_POWER := 1.2
const CHH_BOSS_SONG_TIME := 1.0
const CHH_BOSS_SONG_WIDE := 40.0 ## 고리의 폭
const CHH_BOSS_SONG_GAP := 0.55 ## 고리와 고리 사이(초)
const CHH_BOSS_SONG_HOLE := 0.42 ## 고리에 난 틈의 절반(라디안)
const CHH_BOSS_SONG_POWER := 1.2
const CHH_BOSS_FLEET_ROWS := 14
const CHH_BOSS_FLEET_TIME := 1.7
const CHH_BOSS_FLEET_POWER := 1.8
const CHH_BOSS_AIM := Vector3(25, 0.95, 0.24) ## 조준 포격의 반지름, 예고(초), 다음 포격까지(초)
const CHH_BOSS_AIM_POWER := 1.1
const CHH_BOSS_SUNSAL_HALF := 15.0
const CHH_BOSS_SUNSAL_TIME := 0.95
const CHH_BOSS_SUNSAL_POWER := 1.6
const CHH_BOSS_THREE := Vector3(66, 14, 0.75) ## 첫 베기의 거리, 벨 때마다 넓어지는 거리, 예고(초)
const CHH_BOSS_THREE_POWER := 1.2
const CHH_BOSS_PACHEON := Vector2(62, 1.1) ## 반지름과 예고(초)
const CHH_BOSS_PACHEON_POWER := 2.0
const CHH_BOSS_SKY_EVERY := 40.0 ## 파천살-삼연
const CHH_BOSS_SKY_TIME := 3.0
const CHH_BOSS_SKY_POWER := 3.4
const CHH_BOSS_EYE := 32.0 ## 폭풍의 눈
const CHH_BOSS_STORM := 58.0
const CHH_BOSS_STORM_POWER := 0.3 ## 폭풍의 가장자리
const CHH_BOSS_REST := 2.5
const CHH_BOSS_REST_HURT := 0.2

## 보스 용인::조감
const YJ_BOSS_INTERVAL := 1.7
const YJ_BOSS_SHIFT_TIME := 0.8 ## 형태변환. 모양은 RuenArms와 같다.
const YJ_BOSS_SHIFT_POWER := 1.5
const YJ_BOSS_DASH := Vector2(210, 14) ## 충왕: 길이와 폭의 절반
const YJ_BOSS_DASH_TIME := 0.6
const YJ_BOSS_DASH_COUNT := 2
const YJ_BOSS_DASH_SPEED := 900.0
const YJ_BOSS_DASH_POWER := 1.4
const YJ_BOSS_THUNDER := Vector3(26, 0.8, 0.18) ## 뇌전: 원의 반지름, 예고(초), 다음 번개까지(초)
const YJ_BOSS_THUNDER_SPREAD := 44.0 ## 번개가 내 둘레로 퍼지는 간격
const YJ_BOSS_THUNDER_COUNT := 6
const YJ_BOSS_THUNDER_COUNT_TRIAL := 10 ## 시련: 마나하트
const YJ_BOSS_THUNDER_POWER := 1.2
const YJ_BOSS_BREATH := Vector2(150, 50) ## 파이어브레스: 닿는 거리와 좌우 각도
const YJ_BOSS_BREATH_TIME := 1.1
const YJ_BOSS_BREATH_POWER := 1.8
const YJ_BOSS_EMBER := 44.0 ## 불씨 자리의 반지름
const YJ_BOSS_EMBER_COUNT := 3
const YJ_BOSS_EMBER_TIME := 10.0
const YJ_BOSS_ZERO_TIME := 1.6 ## 절대영도
const YJ_BOSS_ZERO_POWER := 2.2
const YJ_BOSS_ZERO_SLOW := 5.0 ## 느려지는 시간(초)
const YJ_BOSS_ZERO_FREEZE := 1.5 ## 시련, 마나하트: 얼어붙는 시간(초)
const YJ_BOSS_SENSE := 10.0 ## 육감: 다시 피할 수 있을 때까지(초)
const YJ_BOSS_EDGE_LINE := 0.5 ## 이 체력에서 무적이 된다.
const YJ_BOSS_EDGE_TIME := 5.0
const YJ_BOSS_EDGE_POWER := 0.5 ## 무적이 끝난 뒤 늘어나는 피해
const YJ_BOSS_FAINT_LINE := 0.3 ## 이 체력에서 기절한다.
const YJ_BOSS_FAINT_TIME := 4.0
const YJ_BOSS_FAINT_TAKEN := 0.3 ## 기절한 동안 더 받는 피해
const YJ_BOSS_IAI_HALF := 32.0 ## 벽력일섬: 폭의 절반
const YJ_BOSS_IAI_TIME := 1.5
const YJ_BOSS_IAI_SPEED := 1400.0
const YJ_BOSS_IAI_LOSS := 0.4 ## 맞으면 잃는 최대 체력의 비율
const YJ_BOSS_IAI_COUNT_TRIAL := 2 ## 시련: 방향을 바꿔 잇따라 벤다.
const YJ_BOSS_TURN_TIME := 1.2 ## 시련, 역전의 한방
const YJ_BOSS_TURN_POWER := 3.0 ## 형태변환의 피해에 곱한다.


## 레벨 L에서 다음 레벨까지 필요한 경험치
static func xp_to_next(level: int) -> int:
	var n := level - 1
	return int(10.0 + 5.0 * n + 0.5 * n * n)


## 첫 보스 다음부터는 웨이브마다 이만큼씩 더 곱해서 뒤로 갈수록 기하급수적으로 어려워진다.
const LATE_WAVE := 10
const LATE_HP := 1.07
const LATE_DAMAGE := 1.06
const LATE_MOB_HP := 1.04 ## 시련이 아닌 곳의 몹은 체력에 LATE_HP 대신 이것을 곱한다. 보스보다 천천히 단단해진다.
const LATE_BOSS := 1.0 ## 보스가 더 곱하는 웨이브의 수를 세는 비율. 1보다 작으면 뒤로 갈수록 몹보다 약해진다.
const LATE_BOSS_SOFT := 0.5 ## 한도가 없는 히든 시련 보스의 공격력과, 경쟁전의 피해를 정할 때 쓰는 LATE_BOSS
const BOSS_LATE_QUICK := 0.01 ## 보통 보스전: 11웨이브부터 웨이브마다 다음 기술까지 기다리는 시간이 이만큼 더 빨리 준다.
const BOSS_LATE_QUICK_MAX := 0.5
const BOSS_LATE_TEMPO := 0.005 ## 보통 보스전: 11웨이브부터 웨이브마다 예고 시간의 배수가 이만큼 준다.
const BOSS_LATE_TEMPO_MIN := 0.7 ## 아무리 줄여도 피할 틈은 남긴다.
const CAP_FREE_WAVE := 100 ## 이 웨이브부터는 보스의 공격 한 번이 깎는 체력에 한도가 없다. 몹의 한도는 남는다.
const BOSS_CALM := 1.04 ## 보통 보스전: 11웨이브부터 웨이브마다 보스의 공격력을 이만큼 나눈다.
const BOSS_TOUGH := 0.6 ## 보통 보스전: 덜어 낸 공격력을 이 지수만큼 체력으로 옮긴다.
## 보통 보스전: 공격 한 번에 한도가 있는 대신 조금 더 빠르다.
const BOSS_QUICK := 1.1 ## 다음 기술까지 기다리는 시간이 이만큼 빨리 준다.
const BOSS_STRIDE := 1.08 ## 걷는 빠르기의 배수
const BOSS_TEMPO := 0.95 ## 예고에서 공격까지 걸리는 시간의 배수
const BOSS_BLOW_CAP := Vector2(60, 11.5) ## 시련이 아닌 곳에서 보스의 공격 한 번이 깎는 체력의 한도: 처음 값, 웨이브마다 느는 값
const BLOW_WEAK := 0.7 ## 약한 기술(공격력의 BLOW_WEAK_LINE배까지)의 한도에 곱하는 값
const BLOW_WEAK_LINE := 1.4
const BLOW_HEAVY := 1.3 ## 큰 기술(공격력의 BLOW_HEAVY_LINE배부터)의 한도에 곱하는 값
const BLOW_HEAVY_LINE := 2.4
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


## 보통 보스전에서 다음 기술까지 기다리는 시간이 주는 빠르기
static func boss_quick(wave: int) -> float:
	return BOSS_QUICK + minf(BOSS_LATE_QUICK * late(wave), BOSS_LATE_QUICK_MAX)


## 보통 보스전에서 예고 시간의 배수
static func boss_tempo(wave: int) -> float:
	return maxf(BOSS_TEMPO - BOSS_LATE_TEMPO * late(wave), BOSS_LATE_TEMPO_MIN) * Ember.warn()


## 몹과 바닥의 공격 한 번이 깎는 체력의 한도. 한도가 없으면 0
static func mob_blow_cap(wave: int) -> float:
	return (MOB_BLOW_CAP.x + MOB_BLOW_CAP.y * wave) * Ember.harm() * Ember.bite() if Trials.active() == "" else 0.0


## 보스의 공격 한 번이 깎는 체력의 한도. 한도가 없으면 0
static func boss_blow_cap(wave: int) -> float:
	var fierce := pow(BOSS_LATE_CAP, late(wave)) if _is_plain_boss() else 1.0
	return (BOSS_BLOW_CAP.x + BOSS_BLOW_CAP.y * wave) * fierce * Ember.harm() if Trials.active() == "" and wave < CAP_FREE_WAVE else 0.0


## 보스의 기술마다 다른 한도의 배수. ratio는 그 기술의 피해가 보스 공격력의 몇 배인지
static func blow_weight(ratio: float) -> float:
	return BLOW_WEAK if ratio <= BLOW_WEAK_LINE else BLOW_HEAVY if ratio >= BLOW_HEAVY_LINE else 1.0


static func enemy_count(wave: int) -> int:
	return mini(10 + 3 * (wave - 1), 150)


static func dog_stats(wave: int) -> Dictionary:
	var stats := _growth(wave)
	if Trials.active() == "": # 뒤로 갈수록 세게 때리기보다 오래 버틴다.
		var calm := pow(MOB_CALM, late(wave))
		stats.damage /= calm
		stats.hp *= pow(calm, MOB_TOUGH) * pow(LATE_MOB_HP / LATE_HP, late(wave))
		if wave > SLOPE_WAVE and _is_plain_boss():
			stats.hp = minf(stats.hp, dog_stats(SLOPE_WAVE).hp * pow(wave / float(SLOPE_WAVE), MOB_SLOPE))
	return stats


## 첫 테마의 몹에 곱하는 값. 시련, 연속 보스전, 연습장, 경쟁전에는 쓰지 않는다.
static func first_theme(theme: String, wave: int) -> Dictionary:
	if wave >= Waves.BLOCK or Waves.trial != "" or Waves.play in ["rush", "practice"] or Party.is_rival():
		return {}
	return FIRST_THEME.get(theme, {})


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


static func holy_stats(kind: String, wave: int) -> Dictionary:
	var stats := dog_stats(wave)
	for stat in ["hp", "damage", "speed"]:
		stats[stat] *= HOLY[kind][stat]
	stats.xp *= HOLY[kind].worth
	return stats


static func elf_stats(kind: String, wave: int) -> Dictionary:
	var stats := dog_stats(wave)
	for stat in ["hp", "damage", "speed"]:
		stats[stat] *= ELF[kind][stat]
	stats.xp *= ELF[kind].worth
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


## 경쟁전: 보스에게 줄 피해를 사람에게 줄 피해로 바꾸는 배수. 웨이브가 뒤일수록 피해가 커지므로 작아진다.
static func duel_power(wave: int) -> float:
	return DUEL_POWER * (DUEL_HP.x + DUEL_HP.y * wave) / boss_stats(wave, LATE_BOSS_SOFT).hp


## 이 웨이브 뒤로 체력은 웨이브마다 몇 배씩 곱하지 않고, (웨이브 / SLOPE_WAVE)의 거듭제곱으로 는다. 사람의 피해도 그쯤으로 늘기 때문이다.
## 시련과 경쟁전에는 쓰지 않는다.
const SLOPE_WAVE := 30
const BOSS_SLOPE := 7.57
const MOB_SLOPE := 5.95
const BOSS_EASE_WAVE := 30 ## 보통 보스전: 이 웨이브부터 보스의 체력에 BOSS_EASE를 곱한다.
const BOSS_EASE := 0.87
const BOSS_LATE_SOFTEN := 0.98 ## 보통 보스전: 11웨이브부터 웨이브마다 보스의 체력에 이만큼 더 곱한다.
const BOSS_LATE_FIERCE := 1.01 ## 보통 보스전: 11웨이브부터 웨이브마다 보스의 공격력에 이만큼 더 곱한다.
const BOSS_LATE_CAP := 1.005 ## 보통 보스전: 공격 한 번이 깎는 체력의 한도에 이만큼 더 곱한다. 한 방에 쓰러지는 일이 너무 늘지 않게 공격력보다 덜 올린다.


## 경쟁전 안의 보스와 시련의 보스는 BOSS_LATE_SOFTEN, BOSS_LATE_FIERCE, BOSS_LATE_CAP을 쓰지 않는다.
static func _is_plain_boss() -> bool:
	return Trials.active() == "" and not (Party.is_on() and Party.now.rules.kind == "duel")


## 보스는 어느 웨이브에 나오든 같은 공식으로 강해진다. 시련의 보스는 훨씬 강하다.
static func boss_stats(wave: int, part := LATE_BOSS) -> Dictionary:
	var stats := _growth(wave)
	var step := clampf(wave / 10.0 - 1.0, 0.0, 9.0)
	var hard := part if Trials.active() == "" else LATE_BOSS_SOFT
	stats.hp *= (40.0 + 10.0 * step) / pow(LATE_HP, late(wave) * (1.0 - part))
	stats.damage *= 4.5 * (1.0 + 0.1 * step) / pow(LATE_DAMAGE, late(wave) * (1.0 - hard))
	if Trials.active() != "":
		stats.hp *= Trials.boss("hp")
		stats.damage *= Trials.boss("damage")
	else: # 뒤로 갈수록 세게 때리기보다 오래 버틴다.
		var calm := pow(BOSS_CALM, late(wave))
		stats.damage *= Ember.harm() / calm
		stats.hp *= Ember.hp()
		stats.hp *= pow(calm, BOSS_TOUGH)
		if wave >= BOSS_EASE_WAVE and part == LATE_BOSS: # 경쟁전의 기준(LATE_BOSS_SOFT)은 그대로 둔다.
			stats.hp *= BOSS_EASE
		if part == LATE_BOSS and _is_plain_boss():
			stats.hp *= pow(BOSS_LATE_SOFTEN, late(wave))
			stats.damage *= pow(BOSS_LATE_FIERCE, late(wave))
			if wave > SLOPE_WAVE:
				stats.hp = minf(stats.hp, boss_stats(SLOPE_WAVE).hp * pow(wave / float(SLOPE_WAVE), BOSS_SLOPE))
	return stats

const STR_SKILL_POWER := 0.005 ## 근력 1마다 늘어나는 스킬 피해의 비율
const PRO_COOLDOWN := 0.005 ## 숙련 1마다 줄어드는 스킬 쿨타임의 비율
const PRO_SKILL_POWER := 0.005 ## 쿨타임이 한계까지 준 뒤, 남은 숙련 1마다 늘어나는 스킬 피해의 비율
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

# --- 루나 ---

const CULT_LINE := 0.5 ## 교단: MP가 이 비율 이상이면 덜 다친다.
const FRAIL_CHANCE := 0.02 ## 나약한 육체
const FRAIL_COST := 0.1
const BLESS_MP := 3.0 ## 신성 부여
const LUNA_BEAM_REACH := 4.4 ## 신성 발현의 길이(공격 범위의 배수)
const LUNA_BEAM_HALF := 13.0
const LUNA_GAZE_REACH := 2.6 ## 메두사의 눈과 마안
const LUNA_GAZE_ANGLE := 38.0
const MEDUSA_STUN := 2.0
const MEDUSA_STUN_BOSS := 0.6
const GAZE_TIME := 5.0 ## 마안
const GAZE_EVERY := 0.5
const UNSEAL_TIME := 10.0 ## 봉인 해제
const UNSEAL_POWER := 0.2
const CHAOS_REACH := 1.9 ## 혼돈 구현
const CHAOS_HALF := 11.0
const CHAOS_TIME := 5.0
const CHAOS_WEAK := 0.15
const CHAOS_WEAK_BOSS := 0.07
const MIRRORS := 6 ## 깨진 거울
const MIRROR_WAIT := 1.0
const MIRROR_SPEED := 340.0
const MIRROR_WIDTH := 4.0
const MIRROR_FLIGHT := 4.0 ## 파편이 날아가는 거리(공격 범위의 배수)
const MIRROR_SPREAD := 0.09 ## 파편 사이의 각도(라디안)
const FAITH_LINE := 0.1 ## 굳건한 신앙: 체력을 이 비율까지 되찾으면 버티기가 끝난다.

# --- 성국의 아이템 ---

const LOCK_WAIT := 8.0 ## 누군가의 봉인 자물쇠
const LOCK_TIME := 3.0
const LOCK_TIME_BOSS := 1.0
const PUPPET_WAIT := 15.0 ## 꼭두각시 인형
const PUPPET_TIME := 4.0
const PUPPET_STUN := 0.5

# --- 시에나이드와 도 ---

const HOLINESS_MAX := 100.0 ## 신성력
const HOLINESS_START := 25.0
const HOLINESS_REGEN := 1.0 ## 1초에 차는 양
const HOLINESS_POWER := 0.003 ## 남은 신성력 1마다 신성력을 쓰는 스킬의 피해
const HOLINESS_PART := 0.5 ## 도움 스킬에서 나온 값 가운데 신성력이 되는 몫
const HOLINESS_CAP := 20.0
const WORLD_CHILD_HP := 0.5 ## 세계수의 자식: 되살아난 체력
const WORLD_CHILD_TIME := 2.0 ## 되살아난 뒤 다치지 않는 시간(초)
const SIE_FAITH_MAX := 10 ## 시에나이드ㅡ신앙
const SIE_FAITH_TIME := 5.0
const SIE_FAITH_HIT := 2.0
const SIE_FAITH_GUARD := 0.01
const SIE_FAITH_GAIN := 0.03
const KARMA_MAX := 50 ## 카르마
const KARMA_STEP := 10
const EVIL_STRUCK := 15 ## 나나 아군을 맞힌 적에게 붙는 악
const EVIL_HURT := 0.005 ## 악 1마다 시에나이드의 스킬에 더 받는 피해
const EVIL_WAIT := 0.2 ## 한 번의 공격이 두 번 세어지지 않게 하는 시간(초)
const EVIL_FOE := 100 ## 나의 원수, 나의 친우여.
const GOOD_GUARD := 0.002
const STACK_MAX := 99 ## 축적
const STACK_GAIN := 2 ## 최대 체력의 1%를 잃을 때마다
const STACK_POWER := 0.005
const GUIDE_LINE := 25.0 ## 여신의 인도
const GUIDE_REGEN := 2.0
const GUIDE_GAIN := 12.0
const SIE_BLESS_TIME := 5.0 ## 여신의 축복
const SIE_BLESS_POWER := 0.1
const SIE_SHIELD := 0.8 ## 여신의 가호
const SIE_SHIELD_TIME := 5.0
const SIE_HEAL := 0.8 ## 집중 회복
const SIE_WIDE_RADIUS := 100.0 ## 광역 회복이 마물을 태우는 범위
const SIE_SEAL_REACH := 2.2 ## 신성 구현 - 봉인
const SIE_SEAL_HALF := 26.0
const SIE_SEAL_TIME := 3.0
const SIE_SEAL_BOSS := 1.0
const SPEAR_REACH := 5.0 ## 궁니르
const SPEAR_HALF := 18.0
const SIE_BREATH_REACH := 2.8 ## 신성 브레스
const SIE_BREATH_ANGLE := 40.0
const DO_WAVE_REACH := 4.2 ## 도[刀] 검기
const DO_WAVE_HALF := 14.0
const DO_HOLY := 0.25 ## 도가 나와 있을 때 전진패도(SPACE와 검기)가 준 피해에서 신성력으로 얻는 비율
const DO_HP := 0.5 ## 사람으로 나온 도의 체력(플레이어 최대 체력의 비율)
const DO_EVERY := 1.2
const DO_SPEED := 190.0
const DO_SEEK := 150.0
const DO_SLASH_SIZE := 0.75
const SIE_VOW_RAISE := 15 ## 단죄의 서약
const COPY_HOLY_MP := 1.2 ## 신성력 1 대신 드는 MP. 책갈피로 베꼈을 때

# --- 벡터와 다비 ---

const WET_TIME := 8.0 ## 젖음
const WATER_TIME := 5.0 ## 물 1L가 모이는 시간(초)
const WATER_TIME_DEEP := 4.0 ## 깊은 물
const WATER_MAG := 10.0 ## 이만큼의 마력마다 1L를 담는다.
const WATER_LEAST := 3
const WATER_MOST := 10
const WATER_START := 3 ## 웨이브를 시작할 때의 물
const WATER_LINE := 3 ## 수분 피막과 버클 워커가 붙는 물
const SPOUT_REACH := 4.0 ## 물송곳의 길이(공격 범위의 배수)
const SPOUT_HALF := 13.0
const SHOT_LOW := 7 ## 사격술: 이보다 낮은 눈은 끌어올린다.
const PRISON_MOST := 8 ## 물의 감옥
const PRISON_TIME := 2.0
const PRISON_EVERY := 0.5
const PRISON_SLOW := 0.2 ## 보스는 갇히지 않고 느려지기만 한다.
const RIPPER_HITS := 5 ## 잭 더 리퍼
const RIPPER_MOST := 8
const RIPPER_GAP := 0.17
const RIPPER_DASH := 0.1
const RIPPER_STAND := 20.0 ## 벨 적의 앞에 서는 거리
const SAVED_LINE := 0.3 ## 곧, 구원해 드리겠습니다
const SAVIOR_KILLS := 10 ## 거짓 구원자
const SAVIOR_MOST := 10
const SAVIOR_CHANCE := 0.05
const SAVIOR_MP := 8.0
const VICTIMS := 20 ## 연쇄 살해자
const VICTIM_MOST := 2
const FILM_FIRE := 0.2 ## 수분 피막이 줄이는 불의 피해
const SALVATION_RAISE := 15 ## 마지막 구원
const STEAM_WAIT := 3.0 ## 증기
const STEAM_RADIUS := 44.0
const HEAT_MOST := 100.0 ## 열기
const HEAT_LINE := 50.0
const HEAT_TOSS := 10.0 ## 불꽃 던지기가 올리는 열기
const HEAT_POWER: Array[float] = [0.0, 0.15, 0.3] ## 열기의 단계마다 늘어나는 피해
const HEAT_LOSS: Array[float] = [0.0, 0.005, 0.015] ## 1초마다 잃는 최대 체력
const HEAT_FLOOR := 0.1 ## 열기로는 체력이 이 비율 아래로 내려가지 않는다.
const HEAT_QUIET := 4.0 ## 불 스킬을 쓰지 않고 이만큼 지나면 식는다.
const HEAT_QUIET_COLD := 3.0 ## 수족냉증
const HEAT_COOL := 20.0
const CATCH_REACH := 130.0 ## 번지는 불씨가 옮겨 가는 거리
const CATCH_COUNT := 3
const RUN_TIME := 4.0 ## 불길 걷기
const RUN_SPEED := 0.25
const RUN_STAY := 3.0 ## 불길이 남는 시간
const RUN_EVERY := 0.5
const RUN_GAP := 11.0 ## 불길 사이의 거리
const RUN_HALF := 13.0
const INFERNO_RADIUS := 92.0 ## 겁화
const INFERNO_EVERY := 2.0
const INFERNO_DICE: Array[float] = [0.6, 0.8, 1.0, 1.2, 1.4]
const UNSTABLE_WAIT := 10.0 ## 불안정
const UNSTABLE_HEAT := 60.0
const UNSTABLE_RADIUS := 66.0
const EMBER_RAISE := 15 ## 남은 불씨

# --- 벡터와 다비의 아이템 ---

const MASK_TIME := 5.0 ## 가면
const CREAMS := 15 ## 화상 크림: 웨이브마다 회복하는 횟수
# --- 보스 벡터와 다비 ---

const SALVATION_STEP := 5.0 ## 구원의 시련을 깰 때마다 늘어나는 겹침의 한도(%)
const SALVATION_MAX := 50.0
const SALVATION_GAIN := 0.01 ## 하나 겹칠 때마다 늘어나는 피해
const SALVATION_TIME := 10.0
const VBOSS_KEEP := 58.0
const VBOSS_BLADE := Vector2(86, 64) ## 물의 칼날: 거리, 각도의 절반
const VBOSS_BLADE_NEAR := 36.0 ## 다가와서 서는 거리
const VBOSS_BLADE_TIME := 0.7
const VBOSS_BLADE_POWER := 2.0
const VBOSS_WET := 6.0
const VBOSS_SPEAR := Vector2(215, 10) ## 물송곳: 길이, 폭의 절반
const VBOSS_SPEAR_TURN := 0.46 ## 띠 사이의 각도(라디안)
const VBOSS_SPEAR_TIME := 0.8
const VBOSS_SPEAR_POWER := 2.1
const VBOSS_SHOT := Vector2(260, 5) ## 사격
const VBOSS_SHOT_TIME := 0.6
const VBOSS_SHOT_GAP := 0.42
const VBOSS_SHOT_LEAD := 34.0 ## 둘째 발이 앞서 노리는 거리
const VBOSS_SHOT_BACK := 46.0
const VBOSS_SHOT_POWER := 1.6
const VBOSS_PRISON_RADIUS := 32.0 ## 물의 감옥
const VBOSS_PRISON_TIME := 1.0
const VBOSS_PRISON_HOLD := 1.5
const VBOSS_PRISON_POWER := 1.2
const VBOSS_RIPPER := 5 ## 잭 더 리퍼
const VBOSS_RIPPER_RADIUS := 33.0
const VBOSS_RIPPER_FAR := 70.0
const VBOSS_RIPPER_TIME := 1.2
const VBOSS_RIPPER_GAP := 0.32
const VBOSS_RIPPER_POWER := 2.2
const VBOSS_CALL_LINE := 0.75 ## 거짓 구원자
const VBOSS_CALL_MOBS := 4
const VBOSS_CALL_TIME := 8.0
const VBOSS_CALL_POWER := 0.03
const VBOSS_ALONE_POWER := 1.15 ## 구원을 향한 집념
const VBOSS_ALONE_INTERVAL := 0.9
const VBOSS_ALONE_HURT := 1.1
const VBOSS_HAND_LINE := 0.3 ## 시련: 구원의 손길
const VBOSS_HAND_WAIT := 10.0
const VBOSS_HANDS := 4
const VBOSS_HAND_RADIUS := 27.0
const VBOSS_HAND_TIME := 0.75
const VBOSS_HAND_GAP := 0.4
const VBOSS_HAND_LEAD := 30.0
const VBOSS_HAND_POWER := 1.6
const VBOSS_TRICK_FAR := 44.0 ## 시련: 거짓 속삭임. 넷이 둘러서는 거리
const VBOSS_TRICK := Vector2(120, 82)
const VBOSS_TRICK_TIME := 1.25
const DBOSS_KEEP := 118.0
const DBOSS_HEAT := {"_toss": 10.0, "_spread": 20.0, "_run": 25.0, "_inferno": 40.0}
const DBOSS_HEAT_MAX := 100.0
const DBOSS_SINK := 3.0 ## 주저앉음
const DBOSS_SINK_HURT := 1.3
const DBOSS_WET_GUARD := 0.8 ## 젖은 상대에게 주는 불 피해의 배수
const DBOSS_TOSS_RADIUS := 25.0 ## 불꽃 던지기
const DBOSS_TOSS_SIDE := 48.0
const DBOSS_TOSS_TIME := 0.8
const DBOSS_TOSS_POWER := 1.7
const DBOSS_SPREAD_RADIUS := 36.0 ## 번지는 불씨
const DBOSS_SPREAD_TIME := 0.9
const DBOSS_SPREAD_POWER := 2.0
const DBOSS_SEED_RADIUS := 24.0
const DBOSS_SEED_FAR := 46.0
const DBOSS_SEED_TIME := 0.6
const DBOSS_SEED_POWER := 1.6
const DBOSS_RUN_SPEED := 165.0 ## 불길 걷기
const DBOSS_RUN_LEGS := 3
const DBOSS_RUN_LEG := 92.0
const DBOSS_TRAIL_TIME := 4.0
const DBOSS_TRAIL_TIME_TRIAL := 8.0
const DBOSS_TRAIL_GAP := 15.0
const DBOSS_TRAIL_RADIUS := 10.0
const DBOSS_FIRE_TICK := 0.5
const DBOSS_FIRE_POWER := 0.45
const DBOSS_INFERNO: Array[float] = [48.0, 68.0, 88.0, 108.0, 128.0] ## 겁화가 넓어지는 반지름
const DBOSS_INFERNO_TIME := 1.5
const DBOSS_INFERNO_GAP := 0.55
const DBOSS_INFERNO_POWER := 1.8
const DBOSS_ALONE_REACH := 1.2 ## 불안정
const DBOSS_ALONE_HEAT := 2.0
const DBOSS_STEAM_RADIUS := 32.0 ## 젖은 채 불에 맞으면 터지는 증기
const DBOSS_STEAM_TIME := 0.6
const DBOSS_STEAM_POWER := 0.8
const VDPAIR_POOL_SIDE := 34.0 ## 증기 폭발: 가운데에서 웅덩이까지 가로와 세로로 떨어진 거리
const VDPAIR_POOL_RADIUS := 50.0
const VDPAIR_POOL_TIME := 1.0
const VDPAIR_POOL_GAP := 0.8
const VDPAIR_POOL_POWER := 2.2
const VDPAIR_RAIN_TIME := 1.0 ## 끓는 비
const VDPAIR_RAIN_GAP := 0.2
const VDPAIR_RAIN_RADIUS := 22.0
const VDPAIR_RAIN_POWER := 1.8
const VDPAIR_RAIN_STEAM := 1.6
const VDPAIR_STEAM_POWER := 0.45
const VDPAIR_WALL_TIME := 4.0 ## 물의 장막
const VDPAIR_WALL_GUARD := 0.5
const VDPAIR_WALL_TOSS := 0.95
const VDPAIR_TIDE_LINES: Array[float] = [0.4] ## 겁화와 해일
const VDPAIR_TIDE_LINES_TRIAL: Array[float] = [0.4, 0.15]
const VDPAIR_TIDE_FIRE: Array[float] = [48.0, 72.0, 96.0, 118.0]
const VDPAIR_TIDE_WARN := 1.5
const VDPAIR_TIDE_SPEED := 165.0
const VDPAIR_TIDE_DEPTH := 30.0
const VDPAIR_TIDE_GAP := 27.0 ## 빈틈의 폭의 절반
const VDPAIR_TIDE_NEXT := 1.4 ## 시련: 다음 물결까지(초)
const VDPAIR_TIDE_POWER := 3.0
const VDPAIR_FLOOD_WAIT := 20.0 ## 시련: 젖은 무대
const VDPAIR_FLOOD_TIME := 1.5
const VDPAIR_FLOOD_POWER := 2.8
# --- 보스 시에나이드와 도 ---

const PRIEST_LINES: Array[float] = [1.0, 0.65, 0.3] ## 단계마다 회복할 수 있는 체력의 한도. 이 아래로 내려가면 그 단계가 된다.
const PRIEST_REST := 2.0 ## 혼자일 때 기술과 기술 사이(초)
const PRIEST_HALT := 3.0 ## 도가 쓰러졌을 때 멈추는 시간(초)
const PRIEST_SLASH_TIME := 0.8 ## 전진패도
const PRIEST_SLASH_GAP := 0.35
const PRIEST_SLASH := Vector2(88, 48) ## 부채꼴의 반지름과 각도의 절반(도)
const PRIEST_SLASH_TILT := 0.62 ## 두 번이 양쪽으로 비켜난 각도(라디안)
const PRIEST_SLASH_POWER := 1.5
const PRIEST_WAVE_TIME := 1.0 ## 도[刀] 검기
const PRIEST_WAVE_GAP := 0.6
const PRIEST_WAVE := Vector2(300, 17) ## 띠의 길이와 폭의 절반
const PRIEST_WAVE_POWER := 1.8
const PRIEST_SEAL_TIME := 0.9 ## 신성 구현 - 봉인
const PRIEST_SEAL_RADIUS := 42.0
const PRIEST_SEAL_POWER := 1.2
const PRIEST_SEAL_LOCK := 4.0
const PRIEST_BREATH_TIME := 1.3 ## 신성 브레스
const PRIEST_BREATH_SWEEP := 1.5
const PRIEST_BREATH := Vector2(160, 62)
const PRIEST_BREATH_STEPS := 7
const PRIEST_BREATH_POWER := 1.6
const PRIEST_BURN := 0.12 ## 화상 한 번의 피해
const PRIEST_BURN_TICKS := 4
const PRIEST_BLESS_SHIELD := 0.05 ## 여신의 가호: 최대 체력의 비율
const PRIEST_BLESS_TIME := 5.0
const PRIEST_BLESS_EVERY := 14.0
const PRIEST_INFERNO_TIME := 5.0 ## 지옥 염화. 이 예고는 줄이지 않는다.
const PRIEST_INFERNO_EVERY := 30.0
const PRIEST_INFERNO_POWER := 4.0 ## 악이 선보다 50 많을 때
const PRIEST_INFERNO_HALT := 2.0
const PRIEST_PRAYERS := 3 ## 금빛 기도 자리
const PRIEST_PRAYERS_TRIAL := 2
const PRIEST_PRAYER_RADIUS := 17.0
const PRIEST_PRAYER_FAR := Vector2(56, 84) ## 플레이어에게서 떨어진 거리
const PRIEST_SPEAR_TIME := 1.4 ## 궁니르
const PRIEST_SPEAR_HALF := 28.0
const PRIEST_SPEAR_POWER := 2.8
const PRIEST_SHOCK_TIME := 0.75
const PRIEST_SHOCK_RADIUS := 74.0
const PRIEST_SHOCK_POWER := 1.6
const PRIEST_PRAY_TIME := 3.0 ## 집중 회복
const PRIEST_PRAY_EVERY := 20.0
const PRIEST_PRAY_HEAL := 0.2
const PRIEST_PRAY_HITS := 3
const PRIEST_PRAY_HITS_TRIAL := 4
const PRIEST_FIELD_EVERY := 30.0 ## 광역 회복
const PRIEST_FIELD_TIME := 5.0
const PRIEST_FIELD_RADIUS := 62.0
const PRIEST_FIELD_HEAL := 0.006 ## 1초마다 회복하는 최대 체력의 비율. 우리 편도 같다.
const PRIEST_FORM_TIME := 12.0 ## 3단계에서 도가 한 모습으로 있는 시간(초)
const PRIEST_JOINT_TIME := 1.2 ## 검이 되어라
const PRIEST_JOINT_LATE := 0.4 ## 검을 받은 뒤 내려칠 때까지
const PRIEST_JOINT_HALF := 14.0
const PRIEST_JOINT_POWER := 1.5
const PRIEST_CRASH := Vector2(64, 46) ## 내려치는 자리의 반지름과 떨어진 거리
const PRIEST_CRASH_POWER := 2.6
const PRIEST_FALL_TIME := 1.6 ## 세계수의 소생: 무릎을 꿇기까지(초)
const PRIEST_RISE_TIME := 1.7 ## 다시 일어서기까지
const PRIEST_RISE_HP := 0.5 ## 되살아난 체력(최대 체력의 비율)
const PRIEST_ROOTS_TIME := 5.5 ## 시련: 녹색 빛이 남아 있는 시간(초)
const PRIEST_ROOTS := 3 ## 시련: 녹색 빛의 수
const PRIEST_ROOTS_HP := Vector2(1.0, 0.2) ## 시련: 되살아날 체력, 빛을 하나 밟을 때마다 줄어드는 양
const PRIEST_FAITH_EVERY := 10.0 ## 시련: 쌓이는 신앙
const PRIEST_FAITH_GUARD := 0.02
const PRIEST_FAITH_LOSS := 5
const JUDGE_MAX := 50 ## 심판의 저울
const JUDGE_HIT := 5
const JUDGE_DODGE := 5
const JUDGE_WAIT := 1.0 ## 한 기술의 여러 자리를 한꺼번에 피해도 선은 이 시간(초)에 한 번만 쌓인다.
const JUDGE_PRAYER := 15
const JUDGE_FOE := 25 ## 세이렌::유키노의 테크를 열었을 때 처음부터 있는 악
const CHAOS_GAP := 0.25 ## 시련: 카르마 - 혼돈과 중립
const CHAOS_MORE := 0.2
const NEUTRAL_GAP := 0.1
const NEUTRAL_LESS := 0.15
const PARTNER_HP := 0.4 ## 도의 체력(시에나이드의 배수)
const PARTNER_BACK := 25.0 ## 쓰러진 도가 다시 나올 수 있을 때까지
const PARTNER_BACK_TRIAL := 15.0
const PARTNER_FIRST := 6.0 ## 시련: 1단계에서 처음 나올 때까지
const PARTNER_DRAW_TIME := 0.7 ## 발도
const PARTNER_DRAW := Vector2(230, 10)
const PARTNER_DRAW_POWER := 1.7
const PARTNER_RELEASE_TIME := 1.0 ## 되갚기
const PARTNER_RELEASE_RADIUS := 82.0
const PARTNER_RELEASE_POWER := 2.0
const PARTNER_RELEASE_STACKS := 60
const PARTNER_STEP_TIME := 0.8 ## 그림자 걸음
const PARTNER_STEP := Vector2(72, 50)
const PARTNER_STEP_BEHIND := 34.0
const PARTNER_STEP_POWER := 1.6
const PARTNER_GUARD_ANGLE := 1.0 ## 시련: 기도하는 시에나이드를 막아서는 방향의 폭(라디안)
const PARTNER_GUARD_TURN := 1.1 ## 막는 쪽이 플레이어를 따라 도는 빠르기(라디안/초)
## 이진영
const IAI_REST := 10.0 ## SPACE나 발도를 쓴 뒤 발도를 다시 쓸 수 있을 때까지(초)
const IAI_REACH := 3.6 ## 공격 범위의 배수
const IAI_HALF := 15.0
const IAI_TIME := 0.14
const SCAR_EVERY := 5.0 ## 천살강기가 검흔을 남기는 간격(초)
const SCAR_REACH := 4.0 ## 공격 범위의 배수
const SCAR_HALF := 13.0
const SCAR_POWER := 1.3
const JIN_CRESCENT_REACH := 4.2
const JIN_CRESCENT_HALF := 14.0
const STAR_BREAK_EVERY := 5
const STAR_BREAK_RADIUS := 1.5
const SMALL_TIME := 30.0 ## 소인화
const JIN_FEAT_TURNS := 30 ## 업적에 필요한, 한 판에 소인화와 전인화를 쓴 수
const SMALL_STATS := 1.0 / 3.0
const GIANT_TIME := 10.0 ## 전인화
const GIANT_STATS := 5.0
const TRUE_STATS := 2.0 ## 전인화-진. 소인화로 줄기 전의 스탯에 곱한다.
const TRUE_WHEEL := 1.2 ## 전인화-진: 청륜이 넓어지는 배수
const CHAIN_EVERY := 30.0 ## 필연쇄: 잔영이 베는 간격(초)
const WHEEL_TIME := 2.0 ## 청륜: 검흔이 터질 때까지, 그리고 피해를 받지 않는 시간(초)
const WHEEL_LENGTH := 3.6
const WHEEL_HALF := 26.0
const WHEEL_FAR := 1.0
const SPACE_WIND := 0.4 ## 공간참: 겨누는 시간(초)
const SPACE_REACH := 4.6 ## 공격 범위의 배수
const SPACE_HALF := 34.0
const SPACE_DICE := 5
const UNHEAL_TIME := 10.0 ## 회복 감소(초)
const UNHEAL_CUT := 0.7
## 보스 이진영. 시간은 예고에서 공격까지(초), 힘은 공격력의 배수
const JBOSS_SMALL_LINE := 0.3 ## 체력이 이만큼 남으면 전인화한다.
const JBOSS_SMALL_LINE_TRIAL := 0.5
const JBOSS_GIANT_POWER := 0.2
const JBOSS_GIANT_GUARD := 0.05
const JBOSS_IAI_TIME := 1.0 ## 발도
const JBOSS_IAI := Vector2(250, 17)
const JBOSS_IAI_POWER := 2.0
const JBOSS_SPIN_RADIUS := 58.0
const JBOSS_SPIN_LATE := 0.3
const JBOSS_CRESCENT_TIME := 0.7 ## 검기 날리기
const JBOSS_CRESCENT_GAP := 0.75
const JBOSS_CRESCENT := Vector2(300, 13)
const JBOSS_CRESCENT_BIG := 26.0
const JBOSS_CRESCENT_POWER := 1.5
const JBOSS_CRESCENT_BIG_POWER := 2.0
const JBOSS_CALL_TIME := 0.6 ## 별부르기
const JBOSS_PULL_TIME := 0.6
const JBOSS_PULL_GAP := 1.2
const JBOSS_PULL_SPEED := 50.0
const JBOSS_BREAK_TIME := 1.2 ## 파성
const JBOSS_BREAK_RADIUS := 105.0
const JBOSS_BREAK_POWER := 2.4
const JBOSS_BREAK_REST := 2.0
const JBOSS_FAN_TIME := 0.8 ## 강기 날리기
const JBOSS_FAN_TURN := 0.42
const JBOSS_FAN_POWER := 1.5
const JBOSS_CUT_TIME := 0.7
const JBOSS_CUT := Vector2(105, 30)
const JBOSS_CUT_POWER := 2.0
const JBOSS_FLOW_TIME := 5.0 ## 수신류
const JBOSS_FLOW_RETURN := 1.3
const JBOSS_FLOW_CAP := 0.6 ## 한 번의 수신류가 되돌려 주는 피해의 한도(플레이어 최대 체력의 비율)
const JBOSS_AWAY_TIME := 3.0 ## 청륜
const JBOSS_TRAILS := 5
const JBOSS_TRAIL_GAP := 0.45
const JBOSS_TRAIL_TIME := 1.0
const JBOSS_TRAIL_HALF := 13.0
const JBOSS_TRAIL_POWER := 1.8
const JBOSS_FIRES := 3 ## 발도가 남기는 불
const JBOSS_FIRE_STEP := 0.15 ## 시련: 체력을 이만큼 잃을 때마다 한 번 더
const JBOSS_FIRE_HALF := 11.0
const JBOSS_FIRE_TICK := 0.5
const JBOSS_FIRE_POWER := 0.3
## 이예현
const YEH_FLAME_REACH := 2.3 ## 멸악의 불꽃: 공격 범위의 배수
const YEH_FLAME_HALF := 45.0 ## 좌우 각도(도)
const YEH_VERDICTS := 3
const YEH_SWORD_FALL := 0.12 ## 빛의 검이 떨어지기까지(초)
const YEH_RAMPAGE_HITS := 4
const YEH_RAMPAGE_GAP := 0.13
const YEH_RAMPAGE_STEP := 22.0
const YEH_RAMPAGE := Vector2(1.5, 26) ## 닿는 거리(공격 범위의 배수)와 폭의 절반
const YEH_BUTCHER_RADIUS := 1.75
const YEH_BUTCHER_LOW := 1.5 ## 체력이 절반 이하인 적에게
const YEH_BUFF_TIME := 8.0 ## 심판의 시간과 도살의 시간
const YEH_JUDGE_GUARD := 0.1
const YEH_JUDGE_POWER := 0.1
const YEH_SLAY_GUARD := -0.2
const YEH_SLAY_POWER := 0.4
const YEH_MYEOL := Vector2(3.6, 20)
const YEH_MYEOL_LATE := 0.2 ## 지나간 길에서 불꽃이 솟기까지
const YEH_SAL_RADIUS := 1.75
const YEH_SAL_SWORDS := 5
const YEH_SAL_LINE := 0.2 ## 처형하는 체력의 비율
const YEH_SAL_BOSS := 1.3 ## 보스에게는 처형 대신 빛의 검이 이만큼 아프다.
const YEH_ADVENT_TIME := 12.0 ## 강림
const YEH_ADVENT_RADIUS := 2.2
const YEH_ADVENT_GUARD := 0.1
const YEH_ADVENT_POWER := 0.5
const YEH_ADVENT_FLAME := 0.6
const YEH_SIN_MAX := 5 ## 죄를 묻는 검
const YEH_SIN_TIME := 8.0
const ENDLESS_HUNT := {"str": 13, "mag": 12}
const JACKET_TIME := 5.0 ## 붉은 안감의 검은 재킷
const FEATHER_SHIELD := 0.2 ## 대천사의 깃털: 최대 체력의 비율
const FEATHER_TIME := 10.0
const TWIN_SWORD := 0.5 ## 가방에 든 짝 검이 보태는 비율
## 보스 이예현. 시간은 예고에서 공격까지(초), 힘은 공격력의 배수
const YBOSS_LINES := Vector2(0.5, 0.2) ## 도살자, 불의 심판자가 되는 체력
const YBOSS_LINES_TRIAL := Vector2(0.65, 0.35)
const YBOSS_JUDGE_GUARD := 0.1
const YBOSS_SLAY_POWER := 0.15
const YBOSS_SLAY_SPEED := 0.15
const YBOSS_SWORD_TIME := 0.6 ## 상급검술연마
const YBOSS_SWORD_GAP := 0.45
const YBOSS_SWORD := Vector2(80, 60)
const YBOSS_STAB := Vector2(170, 12)
const YBOSS_SWORD_POWER := 1.3
const YBOSS_FLAME_TIME := 0.9 ## 멸악의 불꽃
const YBOSS_FLAME := Vector2(140, 45)
const YBOSS_FLAME_POWER := 1.7
const YBOSS_BURN_TIME := 3.0
const YBOSS_BURN_TICK := 0.5
const YBOSS_BURN_POWER := 0.12
const YBOSS_VERDICT_TIME := 0.9 ## 멸악의 심판
const YBOSS_VERDICT_GAP := 0.4
const YBOSS_VERDICT_RADIUS := 32.0
const YBOSS_VERDICT_POWER := 1.6
const YBOSS_TIME_TIME := 2.5 ## 심판의 시간
const YBOSS_TIME_RADIUS := 34.0
const YBOSS_TIME_POWER := 3.0
const YBOSS_TIME_REST := 16.0
const YBOSS_RAMPAGE_TIME := 0.7 ## 광기의 학살
const YBOSS_RAMPAGE := Vector2(160, 16)
const YBOSS_RAMPAGE_POWER := 1.4
const YBOSS_BUTCHER_TIME := 1.2 ## 광기의 도살
const YBOSS_BUTCHER_RADIUS := 98.0
const YBOSS_BUTCHER_POWER := 2.1
const YBOSS_HUNT_TIME := 6.0 ## 도살의 시간
const YBOSS_HUNT_SPEED := 70.0
const YBOSS_HUNT_GAP := 1.2
const YBOSS_HUNT_TIRED := 3.0
const YBOSS_HUNT_REST := 18.0
const YBOSS_ADVENT_TIME := 1.5 ## 강림
const YBOSS_ADVENT_RADIUS := 128.0
const YBOSS_ADVENT_POWER := 2.4
const YBOSS_MYEOL_TIME := 0.8 ## 멸
const YBOSS_MYEOL := Vector2(240, 20)
const YBOSS_MYEOL_POWER := 1.8
const YBOSS_MYEOL_LATE := 1.0
const YBOSS_SAL_TIME := 1.2 ## 살
const YBOSS_SAL_POWER := 1.9
const YBOSS_SIN_MAX := 3 ## 시련: 죄의 선고
const YBOSS_SIN_TIME := 10.0
const YBOSS_SIN_POWER := 1.5
## 메이블
const MAB_DODGE := 0.1 ## 은둔 생활: 자동 회피의 바탕 확률
const MAB_DODGE_AGI := 0.005 ## 민첩 1마다
const MAB_DODGE_MAX := 0.6
const MAB_RESTORE := 3.0 ## 줄어든 확률이 한 단계 돌아오는 시간(초)
const MAB_SCAR_TIME := 4.0 ## 흉터
const MAB_SCAR_SLOW := 0.2
const MAB_SCAR_SLOW_BOSS := 0.1
const MAB_SCAR_WEAK := 0.15
const MAB_SCAR_WEAK_BOSS := 0.07
const MAB_PARRY_TIME := 1.5 ## 흘려 넘기기
const MAB_PARRY_SCAR := 8.0
const MAB_PARRY_BEHIND := 30.0 ## 때린 적의 뒤로 이만큼 떨어진 곳에 선다.
const MAB_SHRED: Array[float] = [1.4, 1.2, 0.9] ## 난도질: 한 바퀴마다의 배수
const MAB_SHRED_ROUND := 0.2 ## 한 바퀴의 시간(초)
const MAB_SHRED_AROUND := 100.0 ## 가장 가까운 적에게서 이만큼까지의 적을 함께 벤다.
const MAB_SHRED_MORE := 2
const MAB_SHRED_SIDE := 0.5 ## 첫 적이 아닌 적에게
const MAB_SHRED_LOW := 0.25 ## 체력이 절반 이하인 적에게
const MAB_SHRED_PAST := 20.0
const MAB_AMBUSH_TIME := 3.0 ## 매복자
const MAB_AMBUSH_POWER := 0.25
const MAB_AMBUSH_REACH := 0.2
const MAB_STEP_RAISE := 25 ## 한 걸음 더: 오르는 민첩
const MAB_BOOTS_TIME := 2.0 ## 끈 묶은 부츠
const MAB_STRAP_WAIT := 1.0 ## 별 장식 어깨끈이 다시 회복할 때까지
## 보스 메이블. 시간은 예고에서 공격까지(초), 힘은 공격력의 배수
const MBOSS_HP := 0.9 ## 피하는 때가 있어 다른 보스보다 낮다.
const MBOSS_SPEED := 1.35
const MBOSS_HIDE_REST := 10.0 ## 은둔 생활: 다시 두르기까지
const MBOSS_VEIL_WAIT := 10.0 ## 은신: 풀린 뒤 다시 숨기까지
const MBOSS_VEIL_WAIT_SECOND := 8.0 ## 체력이 절반 아래일 때
const MBOSS_VEIL_WAIT_TRIAL := 7.0
const MBOSS_VEIL_TIME := 4.0 ## 숨어 있는 시간
const MBOSS_VEIL_TIME_TRIAL := 5.0
const MBOSS_GLIMPSE := 0.5 ## 숨은 채로 맞으면 모습이 비치는 시간
const MBOSS_SCAR_TIME := 4.0 ## 나에게 남는 흉터
const MBOSS_SCAR_SLOW := 0.15
const MBOSS_SCAR_WEAK := 0.1
const MBOSS_SCAR_MAX := 3 ## 시련: 깊어지는 흉터
const MBOSS_DEEP_TIME := 8.0
const MBOSS_DEEP_SLOW := 0.1
const MBOSS_DEEP_WEAK := 0.07
const MBOSS_CUT_TIME := 0.6 ## 끊어 가르기
const MBOSS_CUT_EASE := 1.2 ## 시련에서 예고에 곱하는 값
const MBOSS_CUT := Vector2(82, 60) ## 닿는 거리와 좌우 각도
const MBOSS_CUT_STEP := 58.0 ## 베기 전에 달려드는 거리
const MBOSS_CUT_POWER := 1.3
const MBOSS_PARRY_TIME := 1.5 ## 흘려 넘기기
const MBOSS_STAB_TIME := 0.6
const MBOSS_STAB := Vector2(190, 13)
const MBOSS_STAB_POWER := 1.8
const MBOSS_AMBUSH_HIDE := 2.0 ## 매복
const MBOSS_AMBUSH_TIME := 0.8 ## 시련에서도 이만큼은 준다.
const MBOSS_AMBUSH_RADIUS := 42.0
const MBOSS_AMBUSH_POWER := 2.0
const MBOSS_SHRED_TIME := 0.9 ## 난도질
const MBOSS_SHRED_GAP := 0.32
const MBOSS_SHRED := Vector2(280, 16) ## 띠의 길이와 폭의 절반
const MBOSS_SHRED_POWER := 1.5
const MBOSS_TIRED := 2.5 ## 난도질 뒤에 숨을 고르는 시간
const MBOSS_AWE_TIME := 1.5 ## 위엄
const MBOSS_AWE_RADIUS := 124.0
const MBOSS_AWE_POWER := 2.4
const DUEL_WAVES_MOST := 99 ## 경쟁전에서 정할 수 있는 가장 늦은 마지막 웨이브
## 보스 세이렌::유키노. 시간은 예고에서 공격까지(초), 힘은 공격력의 배수. 페이즈마다 다른 값은 1, 2, 3페이즈 순서
const SBOSS_REST: Array[float] = [3.0, 2.0, 1.5] ## 패턴 하나를 쓴 뒤 숨을 고르는 시간
const SBOSS_POWER: Array[float] = [0.0, 0.1, 0.2] ## 주는 피해와 받는 피해가 함께 늘어나는 비율
const SBOSS_LINES := Vector2(0.5, 0.25) ## 체력이 이 비율 이하면 2페이즈, 이 비율보다 낮으면 3페이즈
const SBOSS_REFILL := Vector2(1.0, 0.5) ## 2페이즈와 3페이즈가 시작될 때의 체력
const SBOSS_CHANGE_TIME := 2.0 ## 페이즈가 바뀌는 동작. 그동안 다치지 않는다.
const SBOSS_DESPAIR := 10.0 ## 2페이즈부터 맞으면 걸리는 <절망>
const SBOSS_NEAR := 120.0 ## 이보다 멀면 먼저 다가온다.
const SBOSS_CHASE := 1.5 ## 다가오는 시간의 한도. 그래도 멀면 멀리 닿는 기술을 쓴다.
const SBOSS_VEIL_TIME := 1.0 ## 시련: 2식을 쓰기 전의 물막
const SBOSS_CUT_TIME := 0.6 ## 아쿠아 소드류 마검식 2식
const SBOSS_CUT := Vector2(84, 55) ## 닿는 거리와 좌우 각도
const SBOSS_CUT_STEP := 60.0
const SBOSS_CUT_POWER := 1.3
const SBOSS_TIDE_TIME := 0.8 ## 아쿠아 소드류 마검식 3식
const SBOSS_TIDE := Vector2(250, 42) ## 띠의 길이와 폭의 절반
const SBOSS_TIDE_WIDE := Vector2(250, 66) ## 3페이즈
const SBOSS_TIDE_RUN := 0.45 ## 파도 그림이 띠 끝까지 가는 시간
const SBOSS_TIDE_POWER := 1.7
const SBOSS_PULL_TIME := 1.2 ## Teleportation
const SBOSS_PULL_RADIUS := 70.0
const SBOSS_PULL_POWER := 0.2
const SBOSS_PULL_LOSS := 0.2 ## 잃는 지금 체력의 비율
const SBOSS_PULL_FAR := 110.0 ## 적어도 이만큼 떨어진 곳으로 옮겨 간다.
const SBOSS_SECRET_TIME := 2.4 ## 아쿠아 소드류 마검식 오의
const SBOSS_SECRET_RADIUS := 105.0
const SBOSS_SECRET_POWER := 2.4
const SBOSS_SECRET_STAGGER := 5.0 ## 쓰는 도중 <절망>이 없는 사람에게 맞으면 흐트러지는 시간
const SBOSS_SPEAR_TIME := 0.8 ## 청정투척창
const SBOSS_SPEARS := 3
const SBOSS_SPEAR_GAP := 0.5
const SBOSS_SPEAR_HALF := 15.0
const SBOSS_SPEAR_RUN := 0.35
const SBOSS_SPEAR_POWER := 1.6
const SBOSS_SPEAR_SLOW := 3.0 ## 3페이즈: 맞으면 느려지는 시간
const SBOSS_WAIL_TIME := 1.6 ## 고통의 레퀴엠, 자신을 위한 레퀴엠
const SBOSS_WAIL_RADIUS := 155.0
const SBOSS_WAIL_POWER := 0.5
const SBOSS_WAIL_COST := 0.01 ## 자신을 위한 레퀴엠: 쓸 때 잃는 지금 체력의 비율
const SBOSS_WAIL_SURE := 0.01 ## 맞은 사람이 잃는 최대 체력의 비율
const SBOSS_END_TIME := 4.0 ## <절망> 아쿠아 소드류 마검식 오의. 예고이자 무적인 시간. 시련에서도 짧아지지 않는다.
const SBOSS_END_RADIUS := 165.0
const SBOSS_END_POWER := 2.4
const SBOSS_END_DOOM := 1.2 ## <절망>이 있으면 잃는 최대 체력의 비율
const SBOSS_END_STAGGER := 15.0
const SBOSS_SWAN_TIME := 0.6 ## 시련: 흑조
const SBOSS_SWANS := 3
const SBOSS_SWAN_AROUND := 40.0
const SBOSS_SWAN_RADIUS := 13.0
const SBOSS_SWAN_SPEED := 58.0
const SBOSS_SWAN_LAST := 5.0
const SBOSS_SWAN_WEAK := 6.0
const SBOSS_SONG_TIME := 1.2 ## 시련: 잠의 노래
const SBOSS_SONG_RADIUS := 110.0
const SBOSS_SONG_POWER := 0.6
const SBOSS_SONG_SLOW := 3.0
const SBOSS_STRAIT_TIME := 2.5 ## 시련: 절망의 해협
const SBOSS_STRAIT_HALF := 26.0 ## 물길 폭의 절반
const SBOSS_STRAIT_FAR := Vector2(60, 130) ## 물길까지의 거리
const SBOSS_STRAIT_POWER := 2.4
const SBOSS_STRAIT_SLOW := 10.0 ## <절망>이 있을 때 맞으면 느려지는 시간
const SBOSS_STRAIT_DROWN := 0.35 ## <절망>이 있으면 더 아픈 비율
const SBOSS_MOURN_NEXT := 1.0 ## 보스 이담연이 베낀 고통의 레퀴엠: 안쪽이 터진 뒤 바깥 고리까지
const SBOSS_MOURN := Vector2(62, 128) ## 안쪽 원과 바깥 고리의 반지름

# --- 세이렌::유키노 (플레이어) ---
const SRN_FORM_TIME := 4.0 ## 마검식을 이만큼 쓰지 않으면 1타부터 다시 시작한다(초).
const SRN_FLOW_TIME := 0.4 ## 흘려내기로 공격을 피하는 시간
const SRN_FLOW_SLIDE := 0.16 ## 미끄러지는 데 걸리는 시간
const SRN_DESPAIR_MAX := 20 ## 적에게 새기는 [절망]의 한도
const SRN_HOLY_START := 20 ## 웨이브를 시작할 때의 [신성 - 절망]
const SRN_HOLY_MAX := 100
const SRN_HOLY_RATE := 2 ## 1초에 얻는 [신성 - 절망]의 한도
const SRN_HOLY_POWER := 0.005 ## [신성 - 절망] 1마다 주는 피해와 받는 피해가 늘어나는 비율
const SRN_SWAN_EVERY := 6.0 ## 흑조
const SRN_SWAN_COUNT := 3
const SRN_SWAN_SPEED := 95.0
const SRN_SWAN_TIME := 2.2
const SRN_SWAN_REACH := 12.0
const SRN_SWAN_WEAK := 0.15
const SRN_SWAN_WEAK_BOSS := 0.07
const SRN_SONG_EVERY := 10.0 ## 잠의 노래
const SRN_SONG_RADIUS := 100.0
const SRN_SONG_TIME := 5.0
const SRN_SONG_SLOW := 0.4
const SRN_SONG_SLOW_BOSS := 0.2
const SRN_TELEPORT_LENGTH := 110.0
const SRN_TELEPORT_RADIUS := 56.0 ## 함께 옮겨지는 적의 거리
const SRN_TELEPORT_POWER := 0.3 ## 남은 체력에서 깎는 비율
const SRN_TELEPORT_POWER_BOSS := 0.01
const SRN_PTSD_TIME := 1.0
const SRN_PTSD_CHANCE := 0.1
const SRN_REQUIEM := 5 ## 고통의 레퀴엠이 새기는 [절망]
const SRN_STRAIT_POWER := 3.0 ## 절망의 해협: 1d마력의 배수
const SRN_STRAIT_MORE := {1: 0.1, 10: 0.25} ## [절망]이 이만큼이면 더해지는 피해
const SRN_STRAIT_SLOW_LINE := 5
const SRN_STRAIT_SLOW := 0.1
const SRN_STRAIT_TIME := 10.0
const SRN_STRAIT_SURE_LINE := 14 ## [절망]이 이보다 많은 만큼 최대 체력에 비례한 고정 피해를 준다.
const SRN_STRAIT_SURE := 0.05
const SRN_STRAIT_SURE_BOSS := 0.003
const SRN_RETURN_DRAIN := 0.01 ## 회귀자: 싸우는 동안 1초에 잃는 최대 체력의 비율
const SRN_RETURN_LINE := 0.5 ## 이 아래로는 잃지 않는다.
const SRN_12002_RAISE := 5
const SRN_ETERNAL_CAP := 0.03 ## 영겁의 회귀자가 한 번에 회복하는 한도(최대 체력의 비율)
const SRN_SPEAR_COST := 0.25 ## 청정투척창이 쓰는 최대 MP의 비율
const SRN_SPEAR_COST_MORE := 0.5 ## MP가 이만큼 있으면 이만큼 쓰고 세 자루를 부른다.
const SRN_SPEAR_COUNT := 3
const SRN_SPEAR_POWER := 0.5
const SRN_SPEAR_HITS := 20
const SRN_SECRET_FREE := 10.0 ## 소녀의 첫 번째 비밀: MP를 쓰지 않는 시간
const SRN_SECRET_LINE := 0.5 ## 한 번에 최대 체력의 이만큼을 넘는 피해는 넘은 만큼 줄어든다.
const SRN_SECRET_CUT := 0.75
const SRN_HINDER_POWER := 0.15 ## 보스의 흑조로 줄어드는 내 피해
const SRN_HINDER_LULL := 0.4 ## 보스의 노래로 느려지는 비율
const SRN_HINDER_SINK := 0.1 ## 보스의 해협으로 느려지는 비율
const SRN_HINDER_SPEAR := 0.5 ## 보스의 청정투척창(3페이즈)으로 느려지는 비율

# --- 실라 (플레이어) ---
const SILA_TURN := 5.0 ## 1턴의 길이(초)
const SILA_BLOOD_MAX := 10 ## 혈흔
const SILA_BLOOD_TIME := 5.0
const SILA_BLOOD_POWER := 0.03
const SILA_BLOOD_REACH := 0.02
const SILA_DYE_BLOOD := 5 ## 혈염검에 필요한 혈흔
const SILA_DYE_POWER := 0.1 ## 그보다 더 태운 혈흔 하나마다 늘어나는 스킬 피해
const SILA_DYE_HARM := 1.5 ## 날염 동안 스스로 잃는 체력의 배수
const SILA_HARM_CAP := 0.06 ## 자해: 정해진 시간 동안 잃는 최대 체력 비율의 한도
const SILA_HARM_TIME := 10.0
const SILA_HARM_LINE := 0.1 ## 체력이 이 비율 이하이면 잃지 않는다.
const SILA_STAIN_MAX := 7 ## 사염
const SILA_STAIN_MP := 0.15
const SILA_STAIN_HURT := 0.02 ## 피로 물든 자: 사염 하나가 되는 피해
const SILA_HWA_GAP := 2.0
const SILA_HWA_COST := 0.005
const SILA_HYEOL_COST := 0.02
const SILA_HYEOL_POWER := 2.6
const SILA_HYEOL_REACH := 1.85
const SILA_HYEOL_BLOOD := 2
const SILA_HYEOL_SHELTER := 1.0
const SILA_SHELTER := 0.3 ## 혈전과 135번째 스테이지로 줄어드는 피해
const SILA_STAGE_HEAL := 0.1
const SILA_STAGE_SHELTER := 3.0
const SILA_GI_COST := 0.02
const SILA_GI_POWER := 0.85
const SILA_GI_HITS := 4
const SILA_GI_GAP := 0.2
const SILA_GI_REACH := 2.3
const SILA_GI_ANGLE := 100.0 ## 좌우로 닿는 각도
const SILA_GI_STAIN := 2
const SILA_FLOW_REST := 10.0 ## 혈류 전환
const SILA_FLOW_RATIO := 2.0
const SILA_FLOW_CAP := 0.03
const SILA_FLOW_TIME := 5.0
const SILA_RADIATE_STAIN := 2 ## 방사
const SILA_RESIST_TIME := 20.0 ## 연사
const SILA_CHARGE_TIME := 5.0 ## 기모으기
const SILA_CHARGE_MAX := 2
const SILA_CHARGE_POWER := 0.1
const SILA_TOKEN_RAISE := 15 ## 무언가의 증표

## 보스 실라. 시간은 예고에서 공격까지(초), 힘은 공격력의 배수
const VBOSS_HP := 1.1
const VBOSS_SPEED := 0.8
const VBOSS_BLOOD_MAX := 10
const VBOSS_BLOOD_TIME := 5.0
const VBOSS_BLOOD_EACH := 0.02 ## 혈흔 하나마다 늘어나는 피해와 범위
const VBOSS_HWA_TIME := 0.8 ## 혈화
const VBOSS_HWA_NEXT := 0.35
const VBOSS_HWA_RADIUS := 34.0
const VBOSS_HWA_STEP := 54.0 ## 다음 원까지의 거리
const VBOSS_HWA_POWER := 1.2
const VBOSS_HWA_COST := 0.005
const VBOSS_HYEOL_TIME := 1.0 ## 혈전
const VBOSS_HYEOL := Vector2(38, 112) ## 안쪽과 바깥쪽 반지름
const VBOSS_HYEOL_POWER := 1.7
const VBOSS_HYEOL_COST := 0.01
const VBOSS_FAN_TIME := 3.0 ## 방사
const VBOSS_FAN_SHIELD := 0.03
const VBOSS_FAN_POWER := 2.2
const VBOSS_FAN_LOSS := 4
const VBOSS_FAN_STOP := 2.0
const VBOSS_GEOM_TIME := 1.2 ## 혈염검
const VBOSS_GEOM := Vector2(120, 80) ## 닿는 거리와 좌우 각도
const VBOSS_GEOM_POWER := 1.8
const VBOSS_DYE_TIME := 12.0
const VBOSS_GI_TIME := 0.7 ## 기염혈상
const VBOSS_GI_LEAST := 0.6 ## 시련에서도 비켜설 수 있는 가장 짧은 예고
const VBOSS_GI_FIRST := 0.5 ## 첫 번째는 이만큼 더 일찍 알려 준다.
const VBOSS_GI_POWER := 1.6
const VBOSS_REST_TIME := 3.0 ## 날염이 끝난 뒤
const VBOSS_REST_TAKEN := 0.2
const VBOSS_SPLASH_EVERY := 20.0 ## 튀는 피
const VBOSS_SPLASH_RAISE := 1.0
const VBOSS_SPLASH_TIME := 6.0
const VBOSS_SPLASH_COVER := 0.3
const VBOSS_SPLASH_COVER_TRIAL := 0.6
const VBOSS_LILIES := 4 ## 붉은 수국
const VBOSS_LILY_HITS := 2
const VBOSS_LILY_NEAR := 70.0
const VBOSS_LILY_BLOOD := 2
const VBOSS_LILY_BACK := 25.0
const VBOSS_POOL_TIME := 6.0 ## 시련: 물든 바닥
const VBOSS_POOL_LOSS := 0.015
const VBOSS_STAIN_MAX := 7
const VBOSS_STAGE_TIME := 1.5 ## 시련: 135번째 스테이지
const VBOSS_STAGE_HEAL := 0.03
const VBOSS_STAGE_BREAK := 0.01

# --- 레밀 레미엘 ---
const REMI_THIRST_TIME := 10.0 ## 갈증이 생길 때까지 출혈 중인 적을 때리지 못한 시간
const REMI_THIRST_WEAK := 0.05
const REMI_SIP := 0.03 ## 피를 탐하는가?: 되찾는 피해의 비율과 스킬 한 번의 한도
const REMI_SIP_CAP := 0.01
const REMI_FIRST_BLOW := 10.0 ## 시 협회
const REMI_FLASH_REACH := 2.7 ## 섬격
const REMI_FLASH_HALF := 14.0
const REMI_FLASH_TIME := 0.16
const REMI_FLASH_FLAT := 7
const REMI_FLASH_POWER := 0.15
const REMI_FORM_FLAT := 10 ## 1식과 2식
const REMI_BLOOD_REACH := 1.75
const REMI_BLOOD_ANGLE := 110.0
const REMI_FAMILY_REACH := 2.5
const REMI_FAMILY_HALF := 22.0
const REMI_FAMILY_TIME := 0.22
const REMI_CRUMBLE_MAX := 5 ## 붕괴
const REMI_CRUMBLE_TIME := 8.0
const REMI_CRUMBLE_POWER := 0.02
const REMI_RECALL_FLAT := 15 ## 작살 회수
const REMI_BORDER := 444.0 ## 사의 경계
const REMI_BORDER_LEAST := 0.44
const REMI_BORDER_BOSS := Vector2(0.04, 0.12) ## 보스의 최대 체력에서 차지하는 비율의 가장 작은 값과 큰 값
const REMI_BORDER_TRIAL := Vector2(0.02, 0.04)
const REMI_MOON_REST := 5.0 ## 달의 울음
const REMI_MOON_SHIELD := 0.04
const REMI_MOON_TIME := 5.0
const REMI_MOON_MP := 0.02
const REMI_NOBLE_MP := 15.0 ## 고귀한 여신
const REMI_NOBLE_POWER := 10.0
const REMI_SLOT := 3.0 ## 마지막 슬롯
const REMI_STEADY_TIME := 1.0
const REMI_THIRD_RAISE := 10 ## 3권속
const REMI_KATANA := Vector2i(-15, 20) ## 시 협회의 일본도: 민첩 주사위에서 빼는 눈과 더하는 값
const REMI_VEIL_CAP := 0.05 ## 르누아르제 특제 신발
const REMI_VEIL_TIME := 5.0
const SHI := { ## T사의 시협회. 값은 들개의 배수이고 worth는 들개 몇 마리 몫인지
	"shi_5": {"hp": 0.9, "damage": 1.1, "speed": 1.2, "worth": 1},
	"shi_4": {"hp": 1.8, "damage": 1.4, "speed": 1.2, "worth": 3},
	"shi_3": {"hp": 3.0, "damage": 1.8, "speed": 1.1, "worth": 4},
	"shi_2": {"hp": 7.5, "damage": 2.5, "speed": 1.3, "worth": 9},
}
const SHI_2_MAX := 3 ## 한 웨이브에 나오는 2과
const SHI_HIDE := 0.7 ## 2과가 사라졌다가 등 뒤로 옮겨 가기까지(초)
const SHI_BEHIND := 34.0 ## 등 뒤로 이만큼 떨어져 나타난다.
const SHI_CUTS := 2
const SHI_AGAIN := 0.5 ## 두 번째 베기의 예고(초)
const SHI_REST := 1.0 ## 두 번 벤 뒤 멈춰 있는 시간(초)


static func shi_stats(kind: String, wave: int) -> Dictionary:
	var stats := dog_stats(wave)
	for stat in ["hp", "damage", "speed"]:
		stats[stat] *= SHI[kind][stat]
	stats.xp *= SHI[kind].worth
	return stats


const DIECI := { ## 리케가 보스인 T사의 디에치 협회. 주먹파와 열쇠파가 값을 함께 쓴다. 값은 들개의 배수이고 worth는 들개 몇 마리 몫인지
	"dieci_6": {"hp": 0.9, "damage": 1.0, "speed": 1.15, "worth": 1},
	"dieci_5": {"hp": 1.4, "damage": 1.1, "speed": 1.15, "worth": 2},
	"dieci_4": {"hp": 1.9, "damage": 1.4, "speed": 1.2, "worth": 3},
	"dieci_3": {"hp": 3.3, "damage": 1.8, "speed": 1.05, "worth": 4},
	"dieci_2": {"hp": 7.5, "damage": 2.4, "speed": 1.15, "worth": 9},
}
const DIECI_WAYS: Array[String] = ["fist", "key"]
const DIECI_2_MAX := 3 ## 한 웨이브에 나오는 2과
const DIECI_AGAIN := 0.5 ## 이어지는 주먹과 내려치기의 예고(초)
const DIECI_RING_TIME := 0.7 ## 땅을 친 뒤 퍼지는 고리의 예고(초)
const DIECI_RELICS := 3 ## 2과 열쇠파가 잇달아 놓는 유물
const DIECI_RELIC_GAP := 0.45
const DIECI_RELIC_POWER := 0.7 ## 잇달아 놓은 유물 하나의 피해 비율
const DIECI_REST := 1.0 ## 2과가 큰 공격을 마치고 멈춰 있는 시간(초)


static func dieci_stats(kind: String, wave: int) -> Dictionary:
	var stats := dog_stats(wave)
	var section: Dictionary = DIECI[kind.left(kind.rfind("_"))]
	for stat in ["hp", "damage", "speed"]:
		stats[stat] *= section[stat]
	stats.xp *= section.worth
	return stats


# --- 보스 레밀 레미엘 ---
const REMI_BOSS_HP := 0.95
const REMI_BOSS_SPEED := 1.35
const REMI_BOSS_THIRST := 5 ## 갈증: 피의 칸 수
const REMI_BOSS_THIRST_TIME := 3.0 ## 한 칸이 줄어드는 시간
const REMI_BOSS_DRINK := 0.01 ## 맞힐 때 되찾는 체력
const REMI_BOSS_KNEEL := 3.0
const REMI_BOSS_KNEEL_TRIAL := 2.0
const REMI_BOSS_KNEEL_TAKEN := 0.2
const REMI_BOSS_BLINK := 0.15 ## 점멸
const REMI_BOSS_GHOST := 0.3
const REMI_BOSS_APART := 22.0 ## 나타날 때 사람과 떨어지는 거리
const REMI_BOSS_LEAST := 0.4 ## 최강이어도 비켜설 수 있는 가장 짧은 예고
const REMI_BOSS_CUT := Vector2(62, 48) ## 비검: 닿는 거리와 좌우 각도
const REMI_BOSS_CUT_NEAR := 36.0
const REMI_BOSS_CUT_TIME := 0.6
const REMI_BOSS_CUT_POWER := 1.4
const REMI_BOSS_FLASH := Vector2(250, 11) ## 섬격: 길이와 폭의 절반
const REMI_BOSS_FLASH_FAR := 100.0
const REMI_BOSS_FLASH_TIME := 0.8
const REMI_BOSS_FLASH_POWER := 1.6
const REMI_BOSS_BLOOD_NEAR := 44.0 ## 1식 - 고혈
const REMI_BOSS_BLOOD_RADIUS := 80.0
const REMI_BOSS_BLOOD_TIME := 1.0
const REMI_BOSS_BLOOD_POWER := 1.8
const REMI_BOSS_FAMILY := Vector2(230, 20) ## 2식 - 가족을 위해
const REMI_BOSS_FAMILY_FAR := 90.0
const REMI_BOSS_FAMILY_TIME := 1.0
const REMI_BOSS_FAMILY_POWER := 2.0
const REMI_BOSS_BLEED := 0.6 ## 공격력의 배수
const REMI_BOSS_BLEED_TIME := 3.0
const REMI_BOSS_POOL_TIME := 4.0
const REMI_BOSS_POOL_HALF := 16.0
const REMI_BOSS_POOL_BLEED := 0.35
const REMI_BOSS_HARPOON := Vector2(150, 7) ## 작살 회수
const REMI_BOSS_HARPOON_TIME := 0.8
const REMI_BOSS_HARPOON_POWER := 0.9
const REMI_BOSS_HOOK_TIME := 2.0
const REMI_BOSS_HOOK_FAR := 160.0 ## 이보다 멀어지면 줄이 끊긴다.
const REMI_BOSS_RECALL_POWER := 2.4
const REMI_BOSS_ROLL := 1.5 ## 사의 경계
const REMI_BOSS_ROLL_FAR := 70.0
const REMI_BOSS_BORDER_TIME := 0.8
const REMI_BOSS_BORDER_HALF := 12.0
const REMI_BOSS_BORDER_POWER := 1.6
const REMI_BOSS_MOON_EVERY := 12.0 ## 달의 울음
const REMI_BOSS_MOON_TIME := 0.8
const REMI_BOSS_MOON_SHIELD := 0.03
const REMI_BOSS_MOON_HASTE := 0.65 ## 보호막이 있는 동안 다음 기술까지의 간격
const REMI_BOSS_MOON_LOSS := 2
const REMI_BOSS_EXIST_LINE := 0.1 ## 실존
const REMI_BOSS_EXIST_TIME := 1.5
const REMI_BOSS_EXIST_RADIUS := 120.0
const REMI_BOSS_EXIST_POWER := 2.4
const REMI_BOSS_EXIST_HEAL := 0.15
const REMI_BOSS_AMBUSH_EVERY := 15.0 ## 시련: 기습
const REMI_BOSS_AMBUSH_HIDE := 0.7
const REMI_BOSS_AMBUSH_FAR := 80.0
const REMI_BOSS_STRONG := 2 ## 시련: 최강
const REMI_BOSS_STRONG_TIME := 0.7
## 이모지
const EMOTE_TIME := 2.5 ## 떠 있는 시간
const TALK_TIME := 2.5 ## 보스를 만났을 때 하는 말이 떠 있는 시간. 글자마다 TALK_LETTER만큼 길어진다.
const TALK_LETTER := 0.07
const EMOTE_POP := 0.18
const EMOTE_FADE := 0.12
const EMOTE_WAIT := 0.5 ## 다시 띄울 수 있을 때까지
const EMOTE_MOST := 4 ## 한 사람에게서 1초에 받는 수
const CAPTURE_NOTE := 2.5 ## 캡처한 뒤 알림이 떠 있는 시간


# --- 돌진이 구조물에 막혔을 때 ---

const GLIDE_LEAST := 0.7 ## 정면으로 막혀도 돌진하던 빠르기의 이만큼으로 미끄러진다.
const GLIDE_FRONT := 0.03 ## 면을 따라가는 쪽의 비율이 이보다 작으면 정면으로 막힌 것으로 본다.
const GLIDE_BACK := 0.1 ## 미끄러질 쪽이 무대의 벽에 막혔을 때, 면을 따라가는 쪽의 비율이 이보다 작으면 반대쪽으로 돌아간다. 크면 구석에 멈춘다.
const GLIDE_TURNS := 6 ## 한 프레임에 이만큼까지 면을 바꿔 탄다.

## 사의 경계에서 4가 나왔을 때의 연출(초). 벤 뒤에 글자가 찍히고 걷힌다.
const REMI_DOOM_TIME := 1.35
const REMI_DOOM_IN := 0.08
const REMI_DOOM_OUT := 0.38
const REMI_DOOM_RAY := 0.3
const REMI_DOOM_WORD := 0.46
const REMI_DOOM_WRITE := 0.2
const REMI_DOOM_WORD_TIME := 0.5


# --- 마티아스 ---

const MAT_TATTOO := 4 ## 원한 문신: 근력과 체력이 이만큼마다 1 오른다.
const MAT_SEAL := 10 ## 마검의 봉인
const MAT_SEAL_OPEN := 7 ## 마검ㅡ레바테인을 들었을 때
const MAT_SEAL_LINES: Array[int] = [7, 4, 0] ## 저절로 나가는 스킬이 나가는 봉인
const MAT_UNWRAP_GAP := 0.5
const MAT_UNWRAP_POWER := 0.15
const MAT_UNWRAP_BURN := 0.1
const MAT_UNWRAP_REACH: Array[float] = [2.0, 2.2, 2.5] ## 둘레 원의 반지름(공격 범위의 배수)
const MAT_YOUTH_GUARD := 0.1
const MAT_PAYBACK_WAIT := 5.0
const MAT_PAYBACK_SAFE := 0.5 ## 반격하는 동안 다치지 않는 시간
const MAT_SPIN_REACH := 1.7
const MAT_SPIN_FLAT := 20.0
const MAT_FUN_REACH := 2.0
const MAT_FUN_FLAT := 30.0
const MAT_STAMP_REACH := 1.8
const MAT_STAMP_FLAT := 50.0
const MAT_STAMP_LEAP := 0.9
const MAT_STAMP_TIME := 0.24
const MAT_THROW_REACH := 3.4 ## 던진 검이 날아가는 거리(공격 범위의 배수)
const MAT_THROW_HALF := 14.0
const MAT_THROW_WIND := 0.3 ## 던지기 전에 검을 크게 휘두르는 시간(초)
const MAT_THROW_TIME := 0.24
const MAT_THROW_STEPS := 4 ## 날아가는 동안 나누어 때리는 수
const MAT_THROW_FLAT := 30.0
const MAT_SWORD_TIME := 5.0
const MAT_SWORD_SIGHT := 0.85 ## 검은 시야의 이 안쪽에 꽂힌다. 어둠 속에 꽂히면 보이지 않는다.
const MAT_DASH_SPEED := 1000.0
const MAT_DASH_HALF := 20.0


# --- 보스 마티아스 ---

const MAT_BOSS_HP := 0.8 ## 원한 장부가 받는 피해를 줄이는 만큼 낮춘다.
const MAT_BOSS_INTERVAL := 1.7
const MAT_BOSS_SECOND := 0.85 ## 2막에서 기술 사이의 간격에 곱하는 값
const MAT_BOSS_LEDGER_GAP := 0.5 ## 원한 장부는 이 시간에 한 번까지만 쌓인다.
const MAT_BOSS_LEDGER_EACH := 0.01
const MAT_BOSS_LEDGER_GUARD := 0.5 ## 원한 장부로 줄어드는 피해의 한도
const MAT_BOSS_SEAL := 10
const MAT_BOSS_SEAL_TRIAL := 7
const MAT_BOSS_UNWRAP_AT: Array[int] = [7, 4, 0] ## 봉인이 이만큼 남으면 포장을 벗긴다.
const MAT_BOSS_UNWRAP_POWER: Array[float] = [0.0, 0.1, 0.3, 0.5] ## 벗긴 포장의 수에 따라 늘어나는 피해. 더하지 않고 바뀐다.
const MAT_BOSS_UNWRAP_TIME := 1.2
const MAT_BOSS_UNWRAP_RADIUS: Array[float] = [82.0, 98.0, 114.0]
const MAT_BOSS_UNWRAP_RATIO: Array[float] = [1.5, 1.7, 1.9]
const MAT_BOSS_BURN := 0.05 ## 마지막 포장을 벗긴 뒤 모든 공격에 붙는 화상. 피해의 비율
const MAT_BOSS_BURN_TIME := 3.0
const MAT_BOSS_COME_TIME := 0.8
const MAT_BOSS_COME_LENGTH := Vector2(100, 170) ## 가장 짧을 때와 가장 길 때
const MAT_BOSS_COME_WIDTH := 19.0 ## 폭의 절반
const MAT_BOSS_COME_RATIO := 1.5
const MAT_BOSS_COME_SPEED := 1100.0
const MAT_BOSS_SPIN_TIME := 0.9
const MAT_BOSS_SPIN_RADIUS := 68.0
const MAT_BOSS_SPIN_RATIO := 1.5
const MAT_BOSS_FUN_TIME := 1.0
const MAT_BOSS_FUN_RADIUS := 98.0
const MAT_BOSS_FUN_RATIO := 1.8
const MAT_BOSS_STAMP_TIME := 1.1
const MAT_BOSS_STAMP_RADIUS := 62.0
const MAT_BOSS_STAMP_RATIO := 1.9
const MAT_BOSS_STAMP_FLY := 0.18 ## 뛰어 있는 시간(초)
const MAT_BOSS_STAMP_SHORT := 14.0 ## 원의 가운데에서 이만큼 앞에 내려선다.
const MAT_BOSS_BULLS_EVERY := 20.0
const MAT_BOSS_BULLS_TIME := 1.4
const MAT_BOSS_BULLS_WIDTH := 13.0 ## 폭의 절반
const MAT_BOSS_BULLS_RATIO := 1.7
const MAT_BOSS_BULLS_SPEED := 1400.0 ## 던진 검이 날아가는 빠르기
const MAT_BOSS_RUSH_TIME := 0.9
const MAT_BOSS_RUSH_WIDTH := 24.0 ## 폭의 절반
const MAT_BOSS_RUSH_RATIO := 2.0
const MAT_BOSS_RUSH_SPEED := 1500.0
const MAT_BOSS_REST := 2.5 ## 불스아이군!!! 뒤에 숨을 고르는 시간. 장부가 쌓이지 않는다.
const MAT_BOSS_GRUDGE_EVERY := 3.0 ## 시련: 원한 갚기가 다시 준비될 때까지
const MAT_BOSS_GRUDGE_TIME := 0.5 ## 반격의 예고. 시련의 배수를 곱하지 않은 실제 시간(초)
const MAT_BOSS_GRUDGE_REACH := 220.0 ## 반격으로 파고드는 가장 먼 거리
const MAT_BOSS_GRUDGE_RADIUS := 48.0 ## 반격으로 찍는 원한 스탬핑의 크기
const MAT_BOSS_REPAY := 0.05 ## 시련: 마티아스가 받은 피해 가운데 때린 쪽에게 돌려주는 비율
const GRUDGE_HIT_TIME := 5.0 ## 불의의 시련의 보상: 피해를 받은 뒤 이 시간 동안 피해가 늘어난다.


# --- 마티아스의 아이템 ---

const MAT_LEDGER_MAX := 15 ## 원한 장부가 세는 횟수
const MAT_PAGE_RADIUS := 84.0 ## 보스 이담연의 책갈피: 원한 스탬핑의 반지름

# --- 리케 옐바냐 ---
const RIC_SWEEP_REACH := 1.7 ## 열쇠 휩쓸기: 공격 범위의 배수
const RIC_SWEEP_ANGLE := 95.0
const RIC_SWEEP_FLAT := 10
const RIC_STEAL_REACH := 1.5 ## 유물 도벽: 공격 범위의 배수
const RIC_STEAL_ANGLE := 45.0
const RIC_STEAL_FLAT := 10
const RIC_PENDANT_FORWARD := 0.9 ## 열쇠파 펜던트: 앞쪽 원의 거리와 반지름(공격 범위의 배수)
const RIC_PENDANT_REACH := 0.8
const RIC_PENDANT_MULT := 1.5
const RIC_PENDANT_LOST := 5.0 ## 잃은 숙련 1마다 더하는 피해
const RIC_PENDANT_LEAST := 10.0 ## 숙련이 이보다 많아야 쓴다.
const RIC_KNOW_FORWARD := 1.4 ## 지식을 담아
const RIC_KNOW_REACH := 2.0
const RIC_KNOW_FLAT := 30
const RIC_LEARN_MAX := 20
const RIC_LEARN_POWER := 0.1 ## 지식 1마다 지식을 담아의 피해
const RIC_RELIC_MAX := 0.3
const RIC_LOST_STEP := 10.0
const RIC_LOST_MAX := 0.2
const RIC_BRANCH := {"pro": 15, "str": 10} ## 신성한 지식의 가지
const RIC_KYNEE_CHANCE := 0.1 ## 리케 옐바냐ㅡ퀴네에: 맞을 때 숨을 확률
const RIC_KYNEE_TIME := 1.5 ## 숨어 있는 시간
const RIC_KYNEE_REST := 5.0 ## 한 번 숨은 뒤 이만큼은 다시 숨지 않는다.
const RIC_BOAST := 2.0 ## 스킨: 신화부터 특이까지의 아이템을 얻고 자랑하는 시간

# --- 보스 리케 옐바냐 ---
const RIC_BOSS_RELIC := 0.9 ## 빼앗기: 맞았을 때 유물을 빼앗을 확률
const RIC_BOSS_ITEM := 0.6 ## 유물이 없을 때 다른 아이템을 빼앗을 확률
const RIC_BOSS_STAT := Vector2(0.7, 1.0)
const RIC_BOSS_STAT_SHARE := Vector2(0.1, 0.15) ## 한 번에 빼앗는 스탯의 비율(보통, 시련)
const RIC_BOSS_STAT_MAX := Vector2(0.4, 0.6) ## 싸움을 시작할 때의 값에서 빼앗을 수 있는 비율(보통, 시련)
const RIC_BOSS_PARTY_STAT_MAX := 0.3 ## 다인전에서는 시련도 이만큼
const RIC_BOSS_PARTY_ITEM_MAX := Vector2i(5, 8) ## 다인전에서 한 사람에게서 빼앗는 아이템의 한도(보통, 시련). 혼자면 한도가 없다.
const RIC_BOSS_BACK := 0.3 ## 쓰러뜨리면 아이템 하나가 돌아올 확률
const RIC_BOSS_PARTY_BACK := 0.5 ## 다인전
const RIC_BOSS_MIGHT_ITEM := 0.03
const RIC_BOSS_MIGHT_STAT := 0.01 ## 스탯을 한 번 빼앗을 때마다
const RIC_BOSS_MIGHT_MAX := 0.3
const RIC_BOSS_HASTE := Vector2(0.6, 0.9) ## 잃은 체력에 비례해 빨라지는 이동속도의 최대(보통, 시련)
const RIC_BOSS_FLEE := 4.0
const RIC_BOSS_FLEE_SPEED := 1.6
const RIC_BOSS_FLEE_TAKEN := 0.5
const RIC_BOSS_FLEE_HITS := 5
const RIC_BOSS_DAZE := 1.5
const RIC_BOSS_DAZE_TAKEN := 0.2
const RIC_BOSS_BOAST_EVERY := 15.0
const RIC_BOSS_BOAST := 5.0
const RIC_BOSS_BOAST_SHIELD := 0.1
const RIC_BOSS_PARTY_BOAST_SHIELD := 0.05 ## 다인전. 사람 수만큼 늘어난 체력에 곱해진다.
const RIC_BOSS_BOAST_HEAL := 0.08
const RIC_BOSS_PARTY_HP := 0.7 ## 다인전의 최대 체력. 보스들의 평균(0.98)에 견준 값이고, 사람 수만큼 늘어나는 것은 여기에 곱해진다.
const RIC_BOSS_PARTY_BOAST_HEAL := 0.02 ## 다인전
const RIC_BOSS_LOCK := 10.0
const RIC_BOSS_LOCK_MAX := 2
const RIC_BOSS_KEYS := Vector2i(3, 5) ## 떨어지는 열쇠의 수(보통, 시련). 하나만 진짜
const RIC_BOSS_BAIT_EVERY := 10.0
const RIC_BOSS_BAIT := 12.0
const RIC_BOSS_SHUFFLE := 10.0
const RIC_BOSS_DODGE := 0.1 ## 퀴네에: 맞을 때 피할 확률
const RIC_BOSS_KYNEE_CHANCE := 0.25 ## 피한 뒤 사라질 확률
const RIC_BOSS_KYNEE := 2.0 ## 사라져 있는 시간. 그동안 아무것도 맞지 않는다.
const RIC_BOSS_AMBUSH := Vector2(34, 50) ## 기습: 등 뒤로 떨어진 거리와 반지름
const RIC_BOSS_AMBUSH_TIME := 0.6
const RIC_BOSS_AMBUSH_POWER := 1.7
const RIC_BOSS_FETCH_SPEED := 1.8 ## 떨어진 아이템을 주우러 가는 빠르기
const RIC_BOSS_FETCH_TIME := 6.0 ## 이만큼 걸려도 닿지 못하면 그 아이템을 단념한다.
const RIC_BOSS_CROW := 1.0 ## 주운 것을 자랑하는 시간
const RIC_BOSS_CUPS_EVERY := 22.0 ## 열쇠 구멍 야바위의 간격
const RIC_BOSS_CUPS := Vector2i(4, 6) ## 뒤섞이는 열쇠 구멍의 수(보통, 시련)
const RIC_BOSS_CUP_RADIUS := 25.0 ## 안에 선 것으로 치는 반지름
const RIC_BOSS_CUP_AWAY := Vector2(92, 54) ## 늘어놓는 타원의 반지름
const RIC_BOSS_CUP_SHOW := 1.2 ## 열쇠를 보여 주는 시간
const RIC_BOSS_CUP_SWAPS := Vector2i(6, 9)
const RIC_BOSS_CUP_TIME := Vector2(0.45, 0.32) ## 한 번 자리를 바꾸는 시간
const RIC_BOSS_CUP_PICK := Vector2(1.8, 1.5) ## 구멍을 찾아 들어갈 시간
const RIC_BOSS_CUP_OPEN := 0.6
const RIC_BOSS_CUP_POWER := 2.0 ## 엉뚱한 구멍에 섰을 때
const RIC_BOSS_FAKE := Vector2(0.4, 0.55)
const RIC_BOSS_SMILE := 0.22 ## 치기 직전에 웃는 시간
const RIC_BOSS_LEAST := 0.35 ## 바뀐 공격도 이만큼은 예고한다.
const RIC_BOSS_GRIN := 0.25 ## 진짜로 칠 때도 웃을 확률
const RIC_BOSS_SHAM := Vector2(0.35, 0.5) ## 펜던트 뒤에 멈춘 척만 할 확률(보통, 시련)
const RIC_BOSS_SHAM_TIME := 0.7 ## 멈춘 척하는 시간
const RIC_BOSS_SHAM_HIT := Vector2(64, 0.7) ## 멈춘 척하다 둘레를 칠 때의 반지름과 예고
const RIC_BOSS_SHAM_POWER := 1.4
const RIC_BOSS_BOAST_GAP := 1.5 ## 자랑하는 동안 둘레를 치는 간격
const RIC_BOSS_BOAST_HIT := Vector2(56, 0.8) ## 그 반지름과 예고
const RIC_BOSS_BOAST_POWER := 1.0
const RIC_BOSS_LITTER_GAP := 0.6 ## 도망치며 가짜 열쇠를 흘리는 간격
const RIC_BOSS_LITTER := 6.0 ## 흘린 열쇠가 남아 있는 시간
const RIC_BOSS_CRAWL := 24.0 ## 미끼가 다가오는 빠르기
const RIC_BOSS_SMASH := Vector2(150, 17) ## 내려치기: 길이와 폭의 절반
const RIC_BOSS_SMASH_TIME := 0.9
const RIC_BOSS_SMASH_POWER := 1.7
const RIC_BOSS_SMASH_HOLD := 0.6
const RIC_BOSS_SWEEP := Vector2(88, 95) ## 휩쓸기: 닿는 거리와 좌우 각도
const RIC_BOSS_SWEEP_TIME := 0.95
const RIC_BOSS_SWEEP_POWER := 1.6
const RIC_BOSS_SWEEP_BACK := 0.5
const RIC_BOSS_PENDANT := Vector2(40, 46) ## 펜던트: 앞쪽 원까지의 거리와 반지름
const RIC_BOSS_PENDANT_TIME := 0.75
const RIC_BOSS_PENDANT_POWER := 1.4
const RIC_BOSS_KNOW := Vector2(50, 108) ## 지식을 담아
const RIC_BOSS_KNOW_TIME := 1.5
const RIC_BOSS_KNOW_POWER := 2.4
const RIC_BOSS_KNOW_BACK := Vector2(64, 0.6) ## 등 뒤에 나타나 내려칠 때의 반지름과 예고


# --- 칼리스토 ---

const CAL_VIEW_EVERY := 10.0 ## 조망이 저절로 하나 줄어드는 간격(초)
const CAL_VIEW_HURT := 0.5 ## 맞아서 줄어드는 것은 이 시간에 한 번까지
const CAL_VIEW_GUARD := 0.3 ## 조망이 있는 동안 줄어드는 피해
const CAL_FLESH_MAX := 30
const CAL_CORPSE_COST := 3
const CAL_AUDIENCE_VIEW := 4
const CAL_AUDIENCE_DOLLS := 5
const CAL_ART_EVERY := 15.0
const CAL_ART_FORWARD := 46.0 ## 미술품이 서는 자리까지의 거리
const CAL_RIB_TIME := 10.0
const CAL_RIB_SLOW := 0.5
const CAL_RIB_SLOW_BOSS := 0.25
const CAL_RIB_REACH := 1.9 ## 공격 범위의 배수. 아래의 REACH도 같다.
const CAL_RIB_HALF := 15.0
const CAL_BATHE_REACH := 1.95
const CAL_BATHE_NEAR := 1.8 ## 출혈이 번지는 거리. 베는 거리의 배수
const CAL_BATHE_SPREAD := 3
const CAL_BLEED := 0.3
const CAL_MELODY_REACH := 4.0
const CAL_MELODY_HALF := 20.0
const CAL_CLOSING_MULT := 2.5
const CAL_CLOSING_SHOWN := 24 ## 한꺼번에 그리는 뼈 기둥의 수
const CAL_DOLLS_MAX := 8
const CAL_DOLL_SEEK := 230.0 ## 플레이어에게서 이보다 먼 적은 쫓지 않는다.
## 인형: 내 최대 체력에 대한 체력, 1d숙련에 곱하는 값, 간격(초), 닿는 거리, 각도의 절반(0이면 직선), 베는 횟수, 걷는 빠르기
const CAL_DOLLS := {
	"blade": {"hp": 0.2, "power": 0.25, "every": 1.0, "reach": 44.0, "angle": 60.0, "hits": 1, "speed": 92.0},
	"legs": {"hp": 0.35, "power": 0.5, "every": 1.3, "reach": 100.0, "angle": 0.0, "hits": 1, "speed": 100.0},
	"arms": {"hp": 0.5, "power": 0.35, "every": 1.5, "reach": 74.0, "angle": 85.0, "hits": 2, "speed": 74.0},
}
const CAL_BOSS_HP := 0.9 ## 조망이 받는 피해를 줄이는 만큼 낮춘다.
const CAL_BOSS_INTERVAL := 1.8
const CAL_BOSS_SECOND := 0.85
const CAL_BOSS_VIEW := 21
const CAL_BOSS_VIEW_TRIAL := 10
const CAL_BOSS_BLEED_TIME := 3.0
const CAL_BOSS_DISSECT := Vector2(84, 62) ## 닿는 거리와 좌우 각도
const CAL_BOSS_DISSECT_TIME := 0.8
const CAL_BOSS_DISSECT_POWER := 1.4
const CAL_BOSS_RIB_RADIUS := 26.0
const CAL_BOSS_RIB_TIME := 0.9
const CAL_BOSS_RIB_POWER := 1.0
const CAL_BOSS_RIB_SLOW := 5.0 ## 이동속도가 절반이 되는 시간(초)
const CAL_BOSS_BATHE_RADIUS := 104.0
const CAL_BOSS_BATHE_TIME := 1.0
const CAL_BOSS_BATHE_BACK := 0.6
const CAL_BOSS_BATHE_POWER := 1.4
const CAL_BOSS_MELODY_HALF := 17.0
const CAL_BOSS_MELODY_SPREAD := 30.0 ## 갈래 사이의 각도
const CAL_BOSS_MELODY_TIME := 1.2
const CAL_BOSS_MELODY_POWER := 1.9
const CAL_BOSS_CLOSE_TIME := 2.5
const CAL_BOSS_CLOSE_POWER := 3.2
const CAL_BOSS_CLOSE_SAFE := 36.0 ## 안전한 원의 반지름
const CAL_BOSS_CLOSE_NEAR := Vector2(50, 120) ## 첫 안전한 원까지의 거리
const CAL_BOSS_REST := 2.5
const CAL_BOSS_MAKE_EVERY := 20.0
const CAL_BOSS_DOLLS_MAX := 6
const CAL_BOSS_TAUNT := 6.0
const CAL_STATUE_HP := 0.15
const CAL_STATUE_EVERY := 4.0
const CAL_STATUE_TIME := 1.2
const CAL_STATUE_RADIUS := 88.0
const CAL_STATUE_POWER := 1.2

# --- v2.0.35: 테마 확률, 스탯 포인트 바꾸기, 핀, 동료 일으키기, 보스 난입 ---
const LEAN_CHANCE := 0.15 ## YAME DICE를 내지 않고 고른 테마가 나올 확률에 더하는 몫
const FATE_FOR_POINTS := 5 ## 모든 스탯이 끝까지 올랐을 때 운명점 하나로 바꾸는 스탯 포인트
const PIN_TIME := 4.0 ## 다인전에서 클릭한 자리의 핀이 떠 있는 시간(초)
const PIN_FADE := 0.5
const PIN_WAIT := 0.4
const PIN_MOST := 4 ## 한 사람에게서 1초에 받아들이는 핀의 수
const RAISE_COST := Vector2(8, 2) ## 쓰러진 동료 한 명을 일으키는 운명점: 기본값과 10웨이브마다 더하는 값
const INTRUDE_WAVE := 51 ## 이 웨이브부터 보통 웨이브에 보스가 끼어든다.
const INTRUDE_CHANCE := 0.15
const INTRUDE_POWER := 0.6 ## 끼어든 보스의 체력, 피해, 경험치에 곱하는 값


# --- 팀제 ---

const TJ_FOUL_CHANCE := 0.15 ## 고대 영혼의 목소리: 공격이 아군도 맞힐 확률
const TJ_FOUL_TIME := 3.0 ## 굴린 결과가 이어지는 시간
const TJ_FOUL_CAP := 0.08 ## 한 번에 깎는 아군 체력의 한도(최대 체력의 비율)
const TJ_LOW := 0.1 ## 체력이 이 아래면 불반이 꺼지고, 선혈의 창이 체력을 쓰지 않는다.
const TJ_IDLE_TIME := 3.0 ## 그럼 주거
const TJ_CROUCH_WEAK := 0.08
const TJ_REACT_POWER := 0.1
const TJ_FRAIL := 0.1 ## 오래된 영혼의 잔재
const TJ_FRAIL_TIME := 5.0
const TJ_ECHO_REACH := 110.0
const TJ_ECHO_MORE := 2
const TJ_ARTS_RAISE := 15
const TJ_SLIP := 34.0 ## 마력베기: 비켜서는 거리
const TJ_SLIP_TIME := 0.3
const TJ_SLIP_REST := 6.0
const TJ_CHARGE: Array[float] = [1.1, 0.8]
const TJ_CHARGE_ARC := Vector2(1.6, 70) ## 닿는 거리(공격 범위의 배수)와 좌우 각도
const TJ_CHARGE_GAIN := 2
const TJ_CHARGE_COST := 2
const TJ_CHARGE_MAX := 4
const TJ_GI := 1.3
const TJ_GI_ARC := Vector2(2.0, 80)
const TJ_GI_MOST := 3
const TJ_GI_GAP := 0.24
const TJ_LANCE: Array[float] = [1.4, 1.2, 0.9]
const TJ_LANCE_COST := 0.04
const TJ_LANCE_LOW := 0.8
const TJ_LANCE_REACH := 5.0
const TJ_LANCE_HALF := 11.0
const TJ_LANCE_GAP := 0.18
const TJ_SHARD_POWER := 0.25
const TJ_SHARD_GUARD := 0.1
const TJ_SHARD_SPEED := 0.05
const TJ_SHARD_MAGIC := 0.05
const TJ_SHARD_EVERY := 5.0
const TJ_SHARD_COST := 0.025
const TJ_FLOW_COST := 0.03
const TJ_FLOW_RATIO := 2.0
const TJ_FLOW_TIME := 5.0
const TJ_FLOW_GUARD := 0.3
const TJ_FLOW_GUARD_TIME := 1.0

const HITSTOP_PACE := 0.05 ## 멈칫하는 동안 시간이 흐르는 빠르기
const ANA_DRAW_MAX := 2.0 ## 관통샷: 겨눈 시간을 이만큼까지 센다(초).
const ANA_DRAW_REACH := 0.5 ## 겨눈 1초마다 늘어나는 사거리
const ANA_DRAW_SIGHT := 0.15 ## 겨눈 1초마다 늘어나는 시야
const ANA_DRAW_SLOW := 0.3
const ANA_STEADY_EVERY := 0.5 ## 정조준
const ANA_STEADY_MAX := 0.8
const ANA_FOCUS: Array[float] = [0.2, 0.4] ## 집중
const ANA_FOCUS_SINGLE := 0.2
const ANA_DUEL: Array[float] = [0.9, 0.7] ## 일대일 결투
const ANA_DUEL_ARC := Vector2(1.6, 75) ## 닿는 거리(공격 범위의 배수)와 좌우 각도
const ANA_DUEL_TIMES: Array[float] = [0.16, 0.3] ## 활이 닿는 순간까지의 시간
const ANA_FRAIL := 0.2 ## 급소가 드러나 더 받는 피해
const ANA_FRAIL_BOSS := 0.1
const ANA_FRAIL_TIME := 5.0
const ANA_HEART := {2: [1.95, 1], 3: [2.98, 2], 4: [4.2, 2], 5: [7.5, 3]} ## 심장 노리기: 집중 예열 -> [배수, 맞는 적의 수]
const ANA_HEART_NEXT := 0.75 ## 첫 적이 아니면 줄어드는 배수
const ANA_HEART_REACH := 7.0 ## 닿는 거리(공격 범위의 배수)
const ANA_HEART_HALF := 13.0
const ANA_HEART_SLOW := 0.4
const ANA_HEAT_LEAST := 2
const ANA_HEAT_MAX := 3.0
const ANA_HEAT_FREE := 3 ## 겨누지 않고 저절로 나가는 심장 노리기의 예열
const ANA_COVER_REST := 5.0 ## 원호 사격술
const ANA_COVER_ALONE := 0.5
const ANA_STAR_TIME := 5.0 ## 그날의 빛나는 별
const ANA_STAR_MP := 20.0
const ANA_TRIP_TIME := 10.0 ## 돌아가는 여행길
const ANA_TRIP_POWER := 0.15
const ANA_HANG_EVERY := 5.0 ## 숙취
const ANA_HANG_GAIN := 0.05
const ANA_HANG_MAX := 0.3
const ANA_HANG_MORE := 0.05
const ANA_TREMBLE := 0.1 ## 전율
const ANA_VISITOR_RAISE := 15 ## 계원의 방문객
const ANA_FAR := 110.0 ## 이만큼 떨어져 있으면 멀리 있는 적으로 친다.
const ANA_BREATH_EVERY := 5.0 ## “용사”의 검
const ANA_BREATH_HALF := 10
const ANA_BREATH_MAX := 19
const ANA_BREATH_POWER := 0.1
const ANA_TURN_TIME := 10.0
const ANA_TURN_POWER := 0.2
const ANA_BASIC_LAG := 0.14 ## 기본 공격의 술병이나 발이 닿을 때까지
const ANA_STOP_SHOT := 0.08 ## 맞는 순간 멈칫하는 시간(초)
const ANA_STOP_DUEL: Array[float] = [0.08, 0.12]
const ANA_STOP_HEART := 0.12
const ANA_STOP_BASIC := 0.12
const ABOSS_KEEP := 150.0 ## 보스 아냐스타샤가 두려는 거리
const ABOSS_NEAR := 80.0 ## 이보다 붙으면 후려치거나 물러난다.
const ABOSS_SHOT_TIME := 0.8 ## 관통샷
const ABOSS_SHOT := Vector2(420, 11)
const ABOSS_SHOT_POWER := 1.7
const ABOSS_DUEL_TIME := 0.7 ## 일대일 결투
const ABOSS_DUEL := Vector2(82, 70)
const ABOSS_DUEL_STEP := 40.0
const ABOSS_DUEL_POWER := 1.2
const ABOSS_BACK_TIME := 0.6 ## 물러나며 쏘기
const ABOSS_BACK := Vector2(210, 9)
const ABOSS_BACK_SPREAD := 22.0
const ABOSS_BACK_STEP := 90.0
const ABOSS_BACK_POWER := 1.1
const ABOSS_FOCUS_TIME := 1.0 ## 집중
const ABOSS_FOCUS := 0.3
const ABOSS_HEART := Vector2(520, 12) ## 심장 노리기
const ABOSS_HEART_TIME := 0.7
const ABOSS_HEART_POWER := 2.4
const ABOSS_HEART_SPREAD := 16.0 ## 줄과 줄 사이의 각도
const ABOSS_HEART_BREAK := 0.025
const ABOSS_HEART_STUN := 2.5
const ABOSS_HEAT_MAX := 5
const ABOSS_HEAT_TWO := 3.0 ## 줄이 둘이 되는 예열
const ABOSS_COVER_TIME := 0.6 ## 원호 사격
const ABOSS_COVER := 30.0
const ABOSS_COVER_POWER := 1.0
const ABOSS_ROAD_TIME := 10.0 ## 시련, 돌아가는 여행길
const ABOSS_ROAD := 0.25

const TBOSS_SPEED := 1.3
const TBOSS_VOICE := 0.2 ## 고대 영혼의 목소리
const TBOSS_VOICE_TRIAL := 0.4
const TBOSS_VOICE_POWER := 0.25 ## 시련에서 헤매는 기술이 더 아픈 비율
const TBOSS_CHARGE_MAX := 4
const TBOSS_MAK_TIME := 0.7 ## 막베기
const TBOSS_MAK := Vector2(76, 55)
const TBOSS_MAK_STEP := 34.0
const TBOSS_MAK_POWER := 1.1
const TBOSS_CHARGE_TIME := 1.0 ## 모으며베기
const TBOSS_CHARGE := Vector2(88, 62)
const TBOSS_CHARGE_POWER := 1.3
const TBOSS_CHARGE_BREAK := 0.015
const TBOSS_GI_TIME := 0.9 ## 기써베기
const TBOSS_GI := Vector2(122, 72)
const TBOSS_GI_POWER := 1.8
const TBOSS_MAGI_TIME := 0.8 ## 마력베기
const TBOSS_MAGI := Vector2(280, 14)
const TBOSS_MAGI_SLIP := 62.0
const TBOSS_MAGI_SLIP_TIME := 0.4
const TBOSS_MAGI_POWER := 1.7
const TBOSS_LANCE_TIME := 0.8 ## 선혈의 창
const TBOSS_LANCE_GAP := 0.4
const TBOSS_LANCE := Vector2(420, 10)
const TBOSS_LANCE_POWER := 1.4
const TBOSS_LANCE_COST := 0.005
const TBOSS_LANCE_FAR := 130.0
const TBOSS_FLOW_EVERY := 24.0 ## 혈류 전환
const TBOSS_FLOW_TIME := 4.0
const TBOSS_FLOW_COST := 0.01
const TBOSS_FLOW_SHIELD := 0.03
const TBOSS_FLOW_STOP := 2.0
const TBOSS_SHARD_TIME := 20.0 ## 불반의 파편
const TBOSS_SHARD_REST := 15.0
const TBOSS_SHARD_POWER := 0.15
const TBOSS_SHARD_SPEED := 0.1
const TBOSS_SHARD_EVERY := 5.0
const TBOSS_SHARD_COST := 0.005
const TBOSS_TIRED := 3.0
const TBOSS_TIRED_TAKEN := 0.2
const TBOSS_STILL := 5.0 ## 시련, 현상 유지: 아이템 효과가 멈추는 시간
const TBOSS_SHOCK := 0.25 ## 시련, 오리지늄 파장 충격
const TBOSS_SHOCK_TIME := 5.0
const TBOSS_CALL_EVERY := 22.0 ## 목소리: 어디선가 들려 와 그쪽으로 달려가 날뛴다.
const TBOSS_CALL_TIME := 1.4 ## 귀를 기울이는 시간. 시련에서도 줄지 않는다.
const TBOSS_CALL_FAR := 150.0
const TBOSS_RAVE_COUNT := 4
const TBOSS_RAVE_TIME := 0.5
const TBOSS_RAVE_END := 0.9
const TBOSS_RAVE_REACH := Vector2(80, 118) ## 달려가며 베는 거리와 마지막 원의 반지름

const YJ_LOW := 0.5 ## 용기의 검날과 역전의 한방이 일어나는 체력
const YJ_EDGE_TIME := 5.0
const YJ_FAINT_LINE := 0.3
const YJ_IAI_TIME := 0.32 ## 벽력일섬으로 달리는 시간
const YJ_IAI_HALF := 26.0
const YJ_IAI_LENGTH := 480.0 ## 그림 속 길이
const YJ_IAI_LEAST := 150.0 ## 화면 끝에 붙어 있어도 이만큼은 달린다.
const YJ_THUNDER := Vector2i(6, 10) ## 번개의 수: 그냥, 마나를 쓰면
const YJ_THUNDER_POWER := 0.6
const YJ_THUNDER_MANA := 1.3
const YJ_THUNDER_GAP := 0.11
const YJ_BREATH := Vector2(50, 65) ## 좌우 각도: 그냥, 마나를 쓰면
const YJ_BREATH_REACH := 120.0
const YJ_BREATH_POWER := 1.6
const YJ_BREATH_MANA := 1.5
const YJ_ZERO_POWER := 1.2
const YJ_ZERO_MANA := 1.5
const YJ_ZERO_TIME := 5.0
const YJ_ZERO_SLOW := 0.3
const YJ_ZERO_SLOW_BOSS := 0.15
const YJ_ZERO_FREEZE := 2.5
const YJ_MANA_MOST := 10
const YJ_MANA_COST := 15 ## 최대 마나 1에 드는 스탯 포인트
const YJ_MANA_MAG := 10
const YJ_MANA_EVERY := 10.0
const YJ_SURVIVE_HARM := 0.5 ## 압도적인 생존력: 해로운 효과의 시간과 세기에 곱한다.
const YJ_DASH_LENGTH := 78.0
const YJ_DASH_TIME := 0.16
const YJ_VIGOR_TIME := 10.0
const YJ_EAT_STAT := 2 ## 경이로운 위장
const YJ_EAT_GUARD := 0.005
const YJ_EAT_POWER := 0.01
const YJ_SHIFT_ODDS := [["axe", "stiletto", "bastard"], ["rapier", "maul", "greatsword"], ["cone", "chain", "scythe"]]
const YJ_SHIFT_SHARE := [0.6, 0.3, 0.1]
const YJ_SHIFT_POWER := [1.5, 2.0, 3.0]

# 보스 시샤
const SIS_SCORE_MAX := 10 ## 시샤: 악보
const SIS_TEA_MAX := 5
const SIS_APPA := 0.001 ## 민첩과 숙련 1마다 늘어나는 십자난무의 피해
const SIS_TONE_TIME := 2.6 ## 음색의 기억이 그 스킬에 붙어 있는 시간
const SIS_PRELUDE := 0.6
const SIS_PRELUDE_REACH := 1.6 ## 기본 공격 거리의 배수
const SIS_MELODY_MAX := 7
const SIS_MELODY_SPEND := 5
const SIS_MELODY_MORE := 0.01 ## 선율 1마다 늘어나는 민첩과 이동속도
const SIS_MELODY_HURT := 0.1
const SIS_FRENZY_HEAL := 0.015
const SIS_HEAL_CAP := 0.02 ## 광란과 소중한 순간이 1초에 회복하는 한도
const SIS_FAR := 2.0 ## 점심과 진혼곡이 닿는 거리(기본 공격 거리의 배수)
const SIS_LUNCH_TIME := 3.0
const SIS_LUNCH_HURT := 0.5
const SIS_LUNCH_BITE := 0.01
const SIS_REQUIEM := 0.22
const SIS_REQUIEM_TIMES := Vector2i(1, 10)
const SIS_FINE := Vector2i(3, 30)
const SIS_REQUIEM_WIND := 0.2
const SIS_GONE_ALPHA := 0.12
const SIS_REQUIEM_GAP := 0.14
const SIS_REQUIEM_TIME := 1.8 ## 베는 동안의 한도. 많이 벨수록 촘촘해진다.
const SIS_DANCE: Array[float] = [0.3, 0.3, 0.4]
const SIS_SEA_RAISE := 15
const SIS_AEGIR_NERVE := 0.5
const SIS_ABYSS_SEA := 0.25
const SIS_VAN_MP := 0.2
const SIS_VAN_EVERY := 8.0
const SIS_MARK_TIME := 4.0
const SIS_MARK_POWER := 0.1
const SIS_HUNT_EVERY := 5.0
const SIS_HUNT_BACK := 0.01
const SIS_DEAR_QUIET := 20.0
const SIS_DEAR_BITE := 0.1
const SIS_DEAR_HEAL := 0.02
const SIS_DEAR_GUARD := 0.1
const SIS_DEAR_GUARD_BOSS := 0.2
const SIS_DEAR_POWER := 0.3
const SIS_SHELL_EVERY := 5.0
const SIS_MAP_TIME := 10.0
const SISBOSS_HP := 0.95 ## 진혼곡을 쓰는 동안 맞지 않아 다른 보스보다 조금 낮다.
const SISBOSS_SPEED := 1.4
const SISBOSS_NEAR_EASE := 1.2 ## 바짝 붙어 베는 기술은 시련에서 예고에 이만큼 곱한다.
const SISBOSS_CUT_TIME := 0.7 ## 십자난무
const SISBOSS_CUT_GAP := 0.06
const SISBOSS_CUT := Vector2(78, 52) ## 닿는 거리와 좌우 각도
const SISBOSS_CUT_TURN := 24.0 ## 왼쪽 베기와 오른쪽 베기가 비껴 나가는 각도
const SISBOSS_CUT_STEP := 40.0
const SISBOSS_CUT_POWER := 1.1
const SISBOSS_CROSS := Vector2(90, 48)
const SISBOSS_CROSS_POWER := 1.5
const SISBOSS_RUSH_TIME := 0.6 ## 체력이 절반 아래일 때 붙는 짧은 돌진 베기
const SISBOSS_RUSH := Vector2(130, 15)
const SISBOSS_RUSH_POWER := 1.4
const SISBOSS_PRELUDE_TIME := 0.8 ## 서막/광란
const SISBOSS_PRELUDE_RADIUS := 84.0
const SISBOSS_PRELUDE_POWER := 1.7
const SISBOSS_MELODY_MAX := 7
const SISBOSS_MELODY_SPEND := 5 ## 선율이 이만큼 모이면 모두 쓴다.
const SISBOSS_WAVE := Vector2(95, 11) ## 물결 고리가 퍼지는 빠르기와, 선율 1마다 빨라지는 정도
const SISBOSS_WAVE_HALF := 6.0
const SISBOSS_WAVE_REACH := 250.0
const SISBOSS_WAVE_GAP := 32.0 ## 트인 틈의 절반(도)
const SISBOSS_WAVE_TURN := 45.0 ## 틈이 플레이어 쪽에서 어긋나는 정도(도)
const SISBOSS_WAVE_POWER := 1.1
const SISBOSS_FRENZY_SPEED := 0.4
const SISBOSS_FRENZY_HEAL := Vector2(0.005, 0.03) ## 맞힐 때마다 회복하는 최대 체력의 비율과, 한 번의 광란 동안의 한도
const SISBOSS_LUNCH_TIME := 0.9 ## 너, 내 점심이니?
const SISBOSS_LUNCH_STEP := 64.0
const SISBOSS_LUNCH_FAR := 32.0 ## 원이 놓이는 앞쪽 거리
const SISBOSS_LUNCH_RADIUS := 27.0
const SISBOSS_LUNCH_HOLD := 3.0 ## 삼키고 있는 시간. 시련에서도 줄지 않는다.
const SISBOSS_LUNCH_PRESSES := 10
const SISBOSS_LUNCH_HURT := 0.2 ## 뱉어질 때 잃는 최대 체력의 비율
const SISBOSS_REQUIEM_FIRST := 11.0 ## 진혼곡을 처음 쓸 때까지
const SISBOSS_REQUIEM_EVERY := 21.0
const SISBOSS_REQUIEM_READY := 0.6 ## 사라지기까지
const SISBOSS_REQUIEM_TIME := 0.9
const SISBOSS_REQUIEM_COUNT := 10
const SISBOSS_REQUIEM_GAP := Vector2(0.32, 0.44) ## 줄과 줄 사이. 뒤의 것은 세 줄씩 뜰 때
const SISBOSS_REQUIEM := Vector2(290, 13) ## 줄의 길이와 폭의 절반
const SISBOSS_REQUIEM_FINE := Vector2(9, 58) ## 세 줄씩 뜰 때 폭의 절반과, 줄 사이의 거리
const SISBOSS_REQUIEM_SIDE := 24.0 ## 짝수 번째 줄이 나에게서 비껴 나는 거리
const SISBOSS_REQUIEM_POWER := 1.3
const SISBOSS_TIRED := 2.0
const SISBOSS_SCORE_MAX := 10 ## 악보
const SISBOSS_SCORE_POWER := 0.02
const SISBOSS_SCORE_TIME := 5.0
const SISBOSS_TONE_TIME := 1.2 ## 시련, 음색의 기억: 화면 가장자리가 푸르게 빛나는 시간
const SISBOSS_TONE_POWER := 1.5
const SISBOSS_DEAR_TIME := 30.0 ## 시련, 소중한 순간
const SISBOSS_DEAR_LOSS := 0.1
const SISBOSS_DEAR_HEAL := 0.003
const SISBOSS_DEAR_GUARD := 0.1
const SISBOSS_DEAR_POWER := 0.2
const SISBOSS_DEAR_BLAME := 1.0 ## 맞힌 뒤 이 시간 안에 흐트러졌으면 보스가 흐트러뜨린 것으로 친다.

# --- 엘로이즈 ---
const EL_FLY := 620.0 ## 날아가는 마력탄의 빠르기
const EL_OVER_HEAL := 1.0 / 3.0 ## 과부하 책략 모듈이 준 피해에서 회복하는 비율과 한도
const EL_OVER_CAP := 0.03
const EL_PACK := 3 ## 드래고네트의 한도
const EL_FAR := 260.0 ## 플레이어와 이보다 멀어지면 곁으로 옮겨 온다.
const EL_DRAGONET := {"hp": 1.0 / 3.0, "every": 1.5, "power": 0.3, "seek": 170.0, "speed": 190.0}
const EL_DRAKE := {"time": 30.0, "every": 3.0, "dice": 2, "radius": 150.0, "seek": 230.0, "speed": 130.0}
const EL_KEY_WAIT := 20.0 ## 미래로 나아갈 열쇠
const EL_KEY_CAP := 0.3
const EL_KEY_TIME := 10.0
const EL_QUIET := 20.0 ## 나만의 절대 "정의"
const EL_DAYS_KILLS := 20
const EL_DAYS_MAX := 0.2
const EL_DELIVER_EVERY := 2
const EL_SLEEP := 20.0 ## 늦잠 자는 카나리아
const EL_SLEEP_AGI := -0.4
const EL_FALL_TURN := 24.0
const EL_FALL_REACH := 3.4 ## 기본 공격 거리의 배수
const EL_FALL_RADIUS := 42.0
const EL_MAZE_TURN := 13.0
const EL_MAZE_REACH := 3.6
const EL_MAZE_RADII: Array[float] = [30.0, 46.0, 64.0]
const EL_MAZE_GAP := 0.28
const EL_WEAVE_REACH := 1.4
const EL_WEAVE_RADIUS := 62.0
const EL_WEAVE_SHIELD := 0.1
const EL_WEAVE_TIME := 5.0
const EL_ALLIES_MAX := 5 ## 선율의 시련의 보상이 세는 아군의 수
const EL_GLOW_MP := 30.0 ## 푸른 휘광
const EL_GLOW_BACK := 5.0
const EL_BAG_EVERY := 5.0 ## 축제 용품 가방
const EL_BAG_HEAL := 0.005
const EL_BAG_BURN := 0.05
const EL_BAG_SPEED := 0.08
const EL_BAG_SLOW := Vector2(0.2, 0.1) ## 몹과 보스
const EL_BAG_SLOW_TIME := 3.0
# 보스 엘로이즈
const ELBOSS_HP := 0.95
const ELBOSS_THIRD := 1.0 / 3.0 ## 드래고네트의 체력과 공격력
const ELBOSS_FORM_AGAIN := 10.0 ## 드래고네트가 쓰러진 뒤 다시 부를 때까지
const ELBOSS_RITE_FIRST := 14.0 ## 재합성을 처음 쓸 때까지
const ELBOSS_RITE_EVERY := 34.0
const ELBOSS_RITE_TIME := 8.0 ## 시련에서도 줄지 않는다.
const ELBOSS_RITE_HP := 0.04 ## 의식의 드래고네트의 체력
const ELBOSS_RITE_FAR := 74.0
const ELBOSS_DRAKE_HP := 0.25
const ELBOSS_DRAKE_GUARD := 0.5 ## 수호: 드레이크가 살아 있는 동안 줄어드는 피해
const ELBOSS_WEAVE_FIRST := 0.05
const ELBOSS_WEAVE_NEXT := 0.1
const ELBOSS_WEAVE_TIME := 3.0 ## 시련에서도 줄지 않는다.
const ELBOSS_WEAVE_SHOT := 0.9
const ELBOSS_WEAVE_TURN := 20.0
const ELBOSS_WEAVE_HALF := 15.0
const ELBOSS_WEAVE_POWER := 1.4
const ELBOSS_MAZE_BOX := Vector2(210, 150)
const ELBOSS_MAZE_COUNT := 9
const ELBOSS_MAZE_GAP := 0.42
const ELBOSS_MAZE_TIME := 1.0
const ELBOSS_MAZE_HALF := 12.0
const ELBOSS_MAZE_POWER := 1.0
const ELBOSS_MAZE_ECHO := 0.45 ## 덧붙는 피해 사이의 시간
const ELBOSS_FALL_TIME := 1.0
const ELBOSS_FALL_GAP := 0.55
const ELBOSS_FALL_RADIUS := 34.0
const ELBOSS_FALL_POWER := 1.2
const ELBOSS_ECHO_TIME := 0.8 ## 에코 보이스
const ELBOSS_ECHO := Vector2(104, 26) ## 거리와 반쪽 각도
const ELBOSS_ECHO_EVERY := 3.4
const ELBOSS_ECHO_POWER := 1.2
const ELBOSS_ECHO_PUSH := 58.0
const ELBOSS_DRAGONET_SPEED := 62.0
const ELBOSS_BOOM_TIME := 2.0 ## 폭음파
const ELBOSS_BOOM_SAFE := 40.0
const ELBOSS_BOOM_NEAR := Vector2(34, 84) ## 노리는 사람에게서 안전지대까지의 거리
const ELBOSS_BOOM_POWER := 2.0
const ELBOSS_RUSH_TIME := 0.8 ## 응전
const ELBOSS_RUSH_HALF := 30.0
const ELBOSS_RUSH_POWER := 1.5
const ELBOSS_DRAKE_EVERY := 3.2
const ELBOSS_DRAKE_SPEED := 40.0
const ELBOSS_DUST_EVERY := 5.0 ## 시련, 오리지늄 분진
const ELBOSS_DUST_COUNT := 3
const ELBOSS_DUST_COST := 3 ## 최대 체력의 %
const ELBOSS_KEY_EVERY := 20.0 ## 시련, 분홍색 열쇠
const ELBOSS_KEY_RATIO := 1.0 / 3.0
const ELBOSS_KEY_CAP := 0.04
const ELBOSS_WEAVE_HOLD := 9.0 ## 둘째 보호막이 남아 있는 시간
const ELBOSS_RITE_BREAK := 2.5 ## 재합성이 깨진 뒤 쉬는 시간
const ELBOSS_MAZE_PULL := 620.0 ## 가두는 자리로 끌려 들어가는 빠르기
const ELBOSS_MAZE_READY := 0.7

# --- 한신우 (태독시) ---
const SW_STAND_MAX := 7 ## 자립 그리고 의지: 곁에 아군이 있을 때의 한도
const SW_TOGETHER := 8.0
const SW_TOGETHER_TIME := 10.0
const SW_MACE_NEAR := 3 ## 가까운 적이 이만큼이면 철퇴를 꺼낸다.
const SW_MACE_KILLS := 3
const SW_MACE_GAIN_MAX := 5
const SW_COSTS: Array[float] = [0.003, 0.005, 0.01, 0.01] ## 초식마다 드는 최대 체력의 비율
const SW_SPACE_MP := 10.0
const SW_CHAOS_MAX := 20
const SW_CHAOS_FREE := 5
const SW_CHAOS_STRONG := 10
const SW_CHAOS_TWICE := 15
const SW_CHAOS_MORE := 0.2
const SW_BLADE_CHAOS := 2
const SW_BLADE_WIND: Array[float] = [0.42, 0.48, 0.62] ## 일검, 이검, 삼검을 들어 올리는 시간(초)
const SW_BLADE_LAG := 0.084 ## 휘두르기 시작해서 닿을 때까지
const SW_BLADE_MORE: Array[float] = [1.0, 1.0, 1.5] ## 태운 비율에 곱한다.
const SW_BLADE_MOST: Array[float] = [0.5, 1.0, 1.5]
const SW_BUFF_TIMES: Array[float] = [10.0, 10.0, 15.0]
const SW_ONE_BUFF := 0.6
const SW_TWO_BUFF := 0.3
const SW_THREE_BUFF := 1.5
const SW_THREE_REST := 0.5
const SW_THREE_HEAL := 0.03
const SW_THREE_SAFE := 1.2
const SW_ONE_BOX := Vector2(104, 122) ## 앞으로 닿는 거리와 폭의 절반
const SW_TWO_BOX := Vector2(296, 30)
const SW_THREE_RADIUS := 170.0
const SW_SHOTS_GAP := 0.11
const SW_SHOTS_POWER := 0.8
const SW_BURST_TIME := 10.0
const SW_BURST_COUNT := 40
const SW_BURST_TURN := 16.0 ## 흩어지는 각도
const SW_BURST_REACH := 4.0
const SW_BURST_POWER := 0.12
const SW_HOLE_CHARGE := 1.5
const SW_HOLE_LENGTH := 420.0
const SW_HOLE_HALF := 10.0
const SW_HOLE_POWER := 1.2
const SW_HOLE_HIDE := 3.0
const SW_THORN_TIME := 8.0
const SW_THORN_POWER := 0.2
const SW_ENDLESS_SAFE := 2.0
const SW_RELEASE_WAIT := 1.0
const SW_RELEASE_RADIUS := 62.0
const SW_WITNESS_GUARD := 0.08
const SW_NUMBER_DICE := 8 ## 미지수의 검이 보스에게 주는 주사위의 수
const SW_CROWN_WAIT := 1.0
const SW_CLOWN_WAIT := 10.0
const SW_BRACER_EVERY := 15.0
const SW_BRACER_CHANCE := 0.5
const SW_BRACER_TIME := 4.0
const SW_BRACER_BOSS := 0.08
const SW_BRACER_RADIUS := 110.0
const SW_LOOK_EVERY := 0.25
# 보스 한신우
const SWBOSS_MACE := Vector2(74, 0.8) ## 철퇴: 반지름과 예고(초)
const SWBOSS_MACE_POWER := 1.7
const SWBOSS_MACE_NEAR := 96.0 ## 이보다 멀면 철퇴 대신 미지의 검술을 쓴다.
const SWBOSS_FORM_TIME := 0.6 ## 미지의 검술 한 번의 예고
const SWBOSS_PIERCE := Vector2(150, 24) ## 닿는 거리와 맞는 원의 반지름
const SWBOSS_CLEAVE := Vector2(190, 15)
const SWBOSS_REND := Vector2(94, 78) ## 닿는 거리와 좌우 각도
const SWBOSS_FORM_POWERS: Array[float] = [1.1, 1.2, 1.5]
const SWBOSS_FORM_STEP := 34.0
const SWBOSS_SHOT_RADIUS := 21.0
const SWBOSS_SHOT_CHASE := 0.65 ## 원이 나를 따라오는 시간
const SWBOSS_SHOT_LOCK := 0.35 ## 멈춘 뒤 쏘기까지
const SWBOSS_SHOT_GAP := 0.26
const SWBOSS_SHOT_POWER := 1.2
const SWBOSS_HOLE := Vector2(13, 1.5) ## 구멍: 폭의 절반과 예고(초)
const SWBOSS_HOLE_POWER := 2.0
const SWBOSS_SUN_TIME := 4.0
const SWBOSS_BLADE_TIMES: Array[float] = [1.2, 1.2, 1.8] ## 일검, 이검, 삼검
const SWBOSS_BLADE_POWERS: Array[float] = [1.9, 2.3, 2.8]
const SWBOSS_BLADE_CAPS: Array[float] = [1.5, 1.8, 2.0] ## 한 번에 깎는 체력의 한도에 곱한다. 삼검식에만 쓴다.
const SWBOSS_BAND := 44.0 ## 일검과 이검: 띠 폭의 절반
const SWBOSS_FAN := Vector2(270, 13.5) ## 삼검: 반지름과 한 갈래의 절반 각도
const SWBOSS_FAN_COUNT := 8
const SWBOSS_LOSS := 0.03 ## 삼검에 태우는 최대 체력의 비율
const SWBOSS_DROP_TIME := 4.0
const SWBOSS_DROP_TAKEN := 0.3
const SWBOSS_CHAOS := 20
const SWBOSS_CHAOS_GAIN := 2
const SWBOSS_SPACE := Vector2(98, 1.3) ## 공간참: 반지름과 예고(초)
const SWBOSS_SPACE_POWER := 2.4
const SWBOSS_RISE := 0.25
const SWBOSS_RISE_TIME := 1.6 ## 되살아나는 동안
const SWBOSS_RISE_QUICK := 0.85
const SWBOSS_TRIAL_LOST := 0.4 ## 시련: 체력을 잃은 만큼 늘어나는 피해
const SWBOSS_TRIAL_AGAIN := 1.1 ## 시련: 삼검의 여파의 예고
const SWBOSS_TRIAL_QUICK := 1.5
# 자공
## 지휘마다: 늘어나는 피해(power)와 시간(초), MP 회복, 다음 공격의 추가타, 한 번 더 들어가는 스킬의 피해 비율
const JG_ORDERS := {"jg_command": {"time": 3.0, "power": 0.08, "mp": 3.0}, "jg_quick": {"time": 4.0, "power": 0.1, "mp": 10.0, "twice": true},
	"jg_plan": {"again": 0.5}, "jg_star": {"time": 5.0, "power": 0.15, "again": 0.75}}
const JG_SIGN_TIME := 4.0
const JG_SIGN_GUARD := 0.1 ## 천기성: 내가 맞힌 적에게 받는 피해 감소
const JG_FAN_LINE := 0.75
const JG_ECHO_TIME := 2.5 ## 한 번 더 들어가는 스킬: 첫 적이 맞은 뒤 이 시간까지 맞는 것
const JG_ECHO_WAIT := 0.35
const JG_READ := 0.3 ## 수읽기의 확률
const JG_READ_STAT := 0.001
const JG_READ_MORE := 0.15
const JG_READ_MAX := 0.7
const JG_READ_POWER := 1.6
const JG_BACK := 0.5 ## 거기까지도 당연히 예상했지.: 되돌려 더하는 공격의 비율
const JG_GAUGE_MAX := 5
const JG_GAUGE_POWER := 0.04
const JG_RESULT_MAX := 5
const JG_RESULT_POWER := 0.02
const JG_BREATH_MAX := 5
const JG_BREATH_POWER := 0.5
const JG_SLOW := 0.15 ## 가량선생: 길어지는 공격 간격. 보스는 절반
const JG_LOOK_EVERY := 0.25
const JG_QUICK_REACH := 3.2
const JG_QUICK_HALF := 12.0
const JG_QUICK_POWER := 0.6
const JG_PLAN_FAR := 1.6
const JG_PLAN_RADIUS := 1.3
const JG_PLAN_WAIT := 0.4
const JG_PLAN_POWER := 0.9
const JG_STAR_WAIT := 0.6
const JG_STAR_POWER := 1.3
const JG_HUSH_RADIUS := 1.7
const JG_HUSH_STR := 0.5
const JG_HUSH_MAG := 0.8
const JG_OH_WAIT := 0.4
const JG_OH_AGI := 0.5
const JG_OH_MAG := 1.1
const JG_BLOW_WAIT := 0.25
const JG_BLOW_REACH := 3.4
const JG_BLOW_HALF := 18.0
const JG_BLOW_TURN := 24.0
const JG_BLOW_MAG := 0.9
const JG_BLOW_PRO := 0.6
# 자로
const JR_FORCE_MAX := 3 ## 각력 [묘]
const JR_FORCE_BIG := 1.0 ## 그 눈으로는 쫓지 못할 거다.와 운해현현의 추가타: 1d민첩에 곱하는 값
const JR_FORCE_REST := 0.15 ## 각력을 쓴 스킬의 쿨타임 감소
const JR_MARKS := 3 ## 주살을 걸 때의 수
const JR_MARK_REST := 5.0 ## 같은 적에게 다시 걸 때까지
const JR_BREAK_TIME := 4.0
const JR_BREAK_SLOW := 0.15
const JR_BREAK_BOSS := 0.08
const JR_MAP_MAX := 20
const JR_MAP_NEED := 10
const JR_MAP_NEED_GEAR := 7 ## 무기 천구성도의 진가
const JR_MAP_GAIN := 2
const JR_MAP_TEAM := 1
const JR_MAP_GAP := 1.0
const JR_MAP_GUARD := 5 ## 초속호위로 막았을 때
const JR_HOUND_USES := 3
const JR_HOUND_TIME := 10.0
const JR_HOUND_POWER := 0.2
const JR_GUARD_TIME := 1.5
const JR_GUARD_NEAR := 120.0 ## 초속호위: 대신 막아 주는 팀원까지의 거리
const JR_GUARD_REACH := 1.9
const JR_SCARF_TIME := 2.0
const JR_READY_REST := 3.0
const JR_READY_NEAR := 260.0
const JR_SAFE := 0.35 ## 몰차란: 스킬을 쓰고 맞지 않는 시간
const JR_SUNBO_FAR := 4.2
const JR_SUNBO_HALF := 15.0
const JR_SUNBO_TIME := 0.12
const JR_SUNBO_STOP := 20.0 ## 노린 적의 앞에서 멈추는 거리
# 시오미 요루
const YO_TRACE_MOST := 999 ## 적 하나에 쌓이는 잔상
const YO_THREE_REACH := 1.75
const YO_THREE_ANGLE := 80.0 ## 부채꼴의 절반(도)
const YO_THREE_PLUS := 20.0
const YO_VOID_REACH := 1.6
const YO_VOID_MORE := 4 ## 맞았을 때 이어 베는 수
const YO_VOID_GAP := 0.14
const YO_END_LENGTH := 300.0
const YO_END_HALF := 20.0
const YO_END_WAIT := 0.4 ## 칼을 넣기까지(초)
const YO_END_POWER := 5.0
const YO_END_PLUS := 80.0
const YO_RIFT_NEED := 200 ## 공간참-연으로 벨 수 있는 잔상
const YO_RIFT_POWER := 7.0
const YO_RIFT_MORE := 3.0 ## 잔상으로 늘어나는 피해의 한도
const YO_RIFT_HOPS := 8
const YO_RIFT_GAP := 0.08
const YO_RIFT_WAIT := 0.35

const JR_PYO_REACH := 1.7
const JR_CHUK_REACH := 3.8
const JR_CHUK_HALF := 13.0
const JR_NUN_GAP := 0.05
const JR_NUN_CUTS := 9 ## 잔상이 오가는 적의 수. 피해는 모두에게 준다.
const JR_UNHAE_WAIT := 0.35
const JR_UNHAE_HALF := 46.0
# 보스 자공
const JGBOSS_ALONE := 0.85 ## 혼자 남았을 때 기술 간격의 배수
const JGBOSS_FAN := Vector2(112, 52) ## 지휘: 반지름과 좌우 각도
const JGBOSS_FAN_TIME := 0.8
const JGBOSS_FAN_POWER := 1.2
const JGBOSS_PUSH := 44.0
const JGBOSS_LINE := Vector2(230, 11) ## 빠른 지휘: 길이와 폭의 절반
const JGBOSS_LINE_TIME := 0.5
const JGBOSS_LINE_POWER := 1.1
const JGBOSS_CELL := 44.0
const JGBOSS_CELLS := 5
const JGBOSS_BOARD_TIME := 1.2
const JGBOSS_BOARD_AGAIN := 0.7
const JGBOSS_BOARD_POWER := 1.5
const JGBOSS_HUSH_RADIUS := 86.0
const JGBOSS_HUSH_TIME := 0.9
const JGBOSS_HUSH_POWER := 1.3
const JGBOSS_SHUT := 2.0
const JGBOSS_STANCE := 1.5
const JGBOSS_BLOW := Vector2(240, 17)
const JGBOSS_BLOW_TURN := 26.0
const JGBOSS_BLOW_TIME := 0.5
const JGBOSS_BLOW_POWER := 1.7
const JGBOSS_STAR_TIME := 1.8
const JGBOSS_STAR_STEP := 0.12 ## 별과 별 사이
const JGBOSS_STAR_RADIUS := 27.0
const JGBOSS_STAR_HALF := 8.0
const JGBOSS_STAR_POWER := 1.9
const JGBOSS_STAR_SPAN := Vector2(560, 430)
const JGBOSS_DIPPER: Array[Vector2] = [Vector2(0.30, 0.30), Vector2(0.40, 0.20), Vector2(0.49, 0.33), Vector2(0.58, 0.28), Vector2(0.64, 0.52), Vector2(0.77, 0.54), Vector2(0.79, 0.28)]
const JGBOSS_MARKS := 5 ## 기량 분석이 이만큼 쌓이면 더 아프게 맞는다.
const JGBOSS_MARK_TIME := 8.0
const JGBOSS_MARK_POWER := 0.15
# 보스 자로
const JRBOSS_MAP := 10 ## 천구성도가 이만큼 쌓이면 운해현현을 쓴다.
const JRBOSS_GUARD_MAP := 5 ## 초속호위로 막았을 때
const JRBOSS_TRIAL_MAP := 5 ## 필두, 출진.: 시련에서 처음부터 가진 것
const JRBOSS_PREY := 3 ## 주살이 터지는 수
const JRBOSS_PREY_TIME := 6.0
const JRBOSS_PREY_POWER := 0.5 ## 마지막에 맞은 피해에 곱하는 값
const JRBOSS_ZON := Vector2(104, 80) ## 존명.: 반지름과 좌우 각도
const JRBOSS_ZON_TIME := 0.7
const JRBOSS_ZON_POWER := 1.3
const JRBOSS_SUNBO := Vector2(140, 13) ## 순보: 길이와 폭의 절반
const JRBOSS_SUNBO_COUNT := 3
const JRBOSS_SUNBO_TIME := 0.6
const JRBOSS_SUNBO_GAP := 0.16
const JRBOSS_SUNBO_POWER := 1.0
const JRBOSS_PYO := 82.0
const JRBOSS_PYO_TIME := 0.8
const JRBOSS_PYO_POWER := 1.2
const JRBOSS_PUSH := 60.0
const JRBOSS_CHUK := 15.0
const JRBOSS_CHUK_TIME := 1.0
const JRBOSS_CHUK_POWER := 1.7
const JRBOSS_STANCE := 1.5
const JRBOSS_HOWI := 92.0
const JRBOSS_HOWI_TIME := 0.6
const JRBOSS_HOWI_POWER := 1.7
const JRBOSS_NUN := Vector2(340, 10) ## 그 눈으로는 쫓지 못할 거다.: 줄의 길이와 폭의 절반
const JRBOSS_NUN_COUNT := 5
const JRBOSS_NUN_TIME := 1.2
const JRBOSS_NUN_STEP := 0.1
const JRBOSS_NUN_OFF := Vector2(34, 58) ## 둘째 줄부터 나에게서 비켜 가는 거리
const JRBOSS_NUN_POWER := 1.3
const JRBOSS_UNHAE := 46.0
const JRBOSS_UNHAE_TIME := 1.8
const JRBOSS_UNHAE_POWER := 2.2
const JRBOSS_REST := 3.0
const JRBOSS_AGAIN := 0.12 ## 지휘를 받아 한 번 더 쓰기까지
const JRBOSS_COVER_WAIT := 10.0
const JRBOSS_FROZEN := 1.5
const JRBOSS_TAUGHT := 20.0 ## 스승의 가르침: 선의 폭의 절반
const JRBOSS_CLOUD_TIME := 4.0
const JRBOSS_CLOUD_SLOW := 0.4
const WRATH_LEAN := 5 ## 가치우의 분노: 고르기만 한 홍원이 나올 확률에 더하는 %p
const RYOSHU_WEB := 0.05 ## 료슈의 스킨을 입은 사람이 있으면 거미집이 나올 확률에 더하는 몫
const SAIKAI_LEAN := 5 ## SAIKAI: 고르기만 한 거미집이 나올 확률에 더하는 %p
# 보스 시오미 요루
const YOBOSS_CHAIN := 4 ## 쉬지 않고 잇는 공격의 수
const YOBOSS_GAP := 0.05 ## 공격과 공격 사이
const YOBOSS_TAIL := 0.22 ## 휘두른 칼을 거두는 시간
const YOBOSS_SHEATHE := 3.0 ## 수납
const YOBOSS_TRIAL_SHEATHE := 2.0
const YOBOSS_SHEATHES := 3 ## 수납을 이만큼 마치면 공간참을 쓴다.
const YOBOSS_TRACE := 10 ## 맞을 때마다 쌓이는 잔상
const YOBOSS_TRACE_MOST := 50
const YOBOSS_TRACE_POWER := 0.01 ## 1마다 늘어나는 받는 피해
const YOBOSS_ECHO_TIME := 0.7 ## 지혜성도의 잔상이 같은 자리를 다시 벨 때까지
const YOBOSS_ECHO_STEP := 0.14 ## 벤 차례대로 잔상이 잇는 간격
const YOBOSS_ECHO_POWER := 0.6 ## 원래 공격에 곱하는 값
const YOBOSS_IYEON := Vector2(96, 46) ## 이연: 반지름과 좌우 각도
const YOBOSS_IYEON_TURN := 32.0 ## 두 부채꼴이 엇갈린 각도
const YOBOSS_IYEON_TIME := 0.6
const YOBOSS_IYEON_GAP := 0.28
const YOBOSS_IYEON_POWER := 1.0
const YOBOSS_SAMYEON := Vector3(92, 8, 64) ## 삼연: 첫 반지름, 벨 때마다 커지는 값, 좌우 각도
const YOBOSS_SAMYEON_TIME := 0.7
const YOBOSS_SAMYEON_STEP := 34.0 ## 벨 때마다 나아가는 거리
const YOBOSS_SAMYEON_POWER := 1.1
const YOBOSS_VOID := 32.0 ## 무형참
const YOBOSS_VOID_TIME := 0.5
const YOBOSS_VOID_MOST := 4
const YOBOSS_VOID_POWER := 0.9
const YOBOSS_END := 17.0 ## 절명: 띠의 폭의 절반
const YOBOSS_END_TIME := 1.2
const YOBOSS_END_DASH := 150.0
const YOBOSS_END_POWER := 1.9
const YOBOSS_NIGHT := 0.8 ## 절명과 공간참에 바닥이 남색으로 가라앉는 정도
const YOBOSS_RIFT := 36.0 ## 공간참
const YOBOSS_RIFT_CHASE := Vector2(1.3, 0.8) ## 첫 사람과 그다음 사람을 따라다니는 시간
const YOBOSS_RIFT_LAG := 9.0 ## 클수록 바짝 따라붙는다.
const YOBOSS_RIFT_TIME := 0.5
const YOBOSS_RIFT_POWER := 2.2
const YOBOSS_CRACK_TIME := 4.0 ## 시련: 공간참 자리에 남는 금
const YOBOSS_CRACK_AGAIN := 1.0 ## 금 위에 서 있을 때 잔상이 다시 쌓이는 간격
