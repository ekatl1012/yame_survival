class_name Danger
extends RefCounted
## 적의 공격 예고. 맞을 자리가 먼저 붉어지고, 시간이 다 되면 그 안에 있는 우리 편이 맞는다.
## 적이 주는 모든 피해는 여기를 거친다.

signal landed(owner: Enemy) ## 적의 공격이 떨어졌다. 아무도 맞지 않았어도 부른다.
signal struck(owner: Enemy, is_hit: Callable) ## 적의 공격이 떨어진 자리. 구조물도 여기에 다친다.
signal recoiled(owner: Enemy) ## <절망> PTSD에 걸린 적이 제 공격에 스스로 맞았다.
signal evaded(owner: Enemy, shape: String) ## 플레이어가 붉은 자리에 있다가 떨어지기 전에 빠져나왔거나, 숨은 채로 맞지 않았다.

const FLASH_TIME := 0.12
const SMALL_EDGES: Array[Vector2] = [Vector2(-5, 0), Vector2(5, 0), Vector2(0, -5), Vector2(0, 5)] ## 소인화하면 이만큼 안쪽까지 들어가야 맞는다.

var only: Enemy = null ## 있으면 이 적의 공격만 이어지고 나머지는 멈춘다.
var zones: Array[Dictionary] = [] ## {owner, cells, center, radius, shape, safe, left, total, land, touched}. touched는 플레이어가 들어온 적이 있는지
var moving: Array[Dictionary] = [] ## 움직이는 자리 {shape, center, radius, warned}. shape이 null이면 원. 닿았는지는 만든 쪽이 확인한다. warned면 아직 예고일 뿐이다.
var is_rimmed := false ## 붉은 바닥에 묻히지 않게 예고에 밝은 테두리를 두른다.
var is_crowded := false ## 몹이 많아 예고가 묻히기 쉽다. ClearView가 정하고, 이때도 테두리를 두른다.
var flashes: Array[Dictionary] = [] ## 방금 떨어진 공격


## 체스판의 칸들을 예고한다. 때가 되면 land(맞은 우리 편 목록)를 부른다. safe는 안전하다고 알려 줄 칸.
func warn(owner: Enemy, cells: Array[Vector2i], time: float, land: Callable, safe: Array[Vector2i] = []) -> void:
	time = _quicken(owner, time)
	zones.append({"owner": owner, "cells": cells, "center": Vector2.ZERO, "radius": 0.0, "shape": null, "safe": safe, "left": time, "total": time, "land": land, "touched": false})


func warn_circle(owner: Enemy, center: Vector2, radius: float, time: float, land: Callable) -> void:
	time = _quicken(owner, time)
	zones.append({"owner": owner, "cells": [] as Array[Vector2i], "center": center, "radius": radius, "shape": null, "safe": [] as Array[Vector2i], "left": time, "total": time, "land": land, "touched": false})


## is_faint면 다치지 않는 자리라서 옅게 보인다.
func warn_shape(owner: Enemy, shape: DangerShape, time: float, land: Callable, is_faint := false) -> void:
	time = _quicken(owner, time)
	zones.append({"faint": is_faint, "owner": owner, "cells": [] as Array[Vector2i], "center": Vector2.ZERO, "radius": 0.0, "shape": shape, "safe": [] as Array[Vector2i], "left": time, "total": time, "land": land, "touched": false})


## 불씨 단계에서는 몹의 예고가 짧아진다. 보스의 예고는 Balance.boss_tempo()가 줄인다.
func _quicken(owner: Enemy, time: float) -> float:
	return time * Ember.warn() if owner and not owner.is_boss else time


## 움직이는 자리를 올려 둔다. 돌려받은 것의 shape을 바꿔 움직인다.
func add_moving(shape: DangerShape) -> Dictionary:
	var hand := {"shape": shape, "warned": true}
	moving.append(hand)
	return hand


func add_moving_circle(center: Vector2, radius: float) -> Dictionary:
	var hand := {"shape": null, "center": center, "radius": radius, "warned": true}
	moving.append(hand)
	return hand


func remove_moving(hand: Dictionary) -> void:
	moving.erase(hand)


## 예고하거나 방금 떨어진 공격이 있는지
func is_busy() -> bool:
	return not zones.is_empty() or not moving.is_empty() or not flashes.is_empty()


## 플레이어가 지금 적의 붉은 영역 안에 있는지
func threatens(at: Vector2) -> bool:
	for zone in zones:
		if covers(zone, at):
			return true
	for hand in moving:
		if hand.shape.has(at) if hand.shape else hand.center.distance_to(at) <= hand.radius:
			return true
	return false


## 그 적의 예고를 거둔다. 쓰러지거나 기절하거나 밀려나면 공격도 사라진다.
func clear(owner: Enemy) -> void:
	zones = zones.filter(func(zone): return zone.owner != owner)


## 그 적의 공격이 떨어지기까지 남은 시간. 예고한 것이 없으면 0.
func left(owner: Enemy) -> float:
	for zone in zones:
		if zone.owner == owner:
			return maxf(zone.left, 0.001)
	return 0.0


func step(delta: float, fighters: Array[Fighter]) -> void:
	var player: Player = fighters[0]
	for flash in flashes:
		flash.left -= delta
	flashes = flashes.filter(func(flash): return flash.left > 0.0)
	for zone in zones:
		if only and zone.owner != only:
			continue
		zone.left -= delta
		if not zone.touched and covers(zone, player.position):
			zone.touched = true
	for zone in zones.filter(func(z): return z.left <= 0.0):
		if zone not in zones: # 앞선 공격의 결과로 거둬졌다.
			continue
		zones.erase(zone)
		var flash: Dictionary = zone.duplicate()
		flash.left = FLASH_TIME
		flashes.append(flash)
		var hit := fighters.filter(func(fighter): return not fighter.dead and _catches(zone, fighter))
		if not (zone.owner and zone.owner.relentless):
			hit = hit.filter(func(fighter): return not (fighter is Player and fighter.is_hidden()))
		var recoils: bool = zone.owner and not zone.get("faint", false) and zone.owner.is_held("ptsd") and randf() < Balance.SRN_PTSD_CHANCE
		if recoils and not zone.owner.is_boss: # 몹은 저만 맞고, 보스는 함께 맞는다.
			hit.clear()
		zone.land.call(hit)
		if recoils and is_instance_valid(zone.owner):
			recoiled.emit(zone.owner)
		if zone.owner and not zone.get("faint", false):
			landed.emit(zone.owner)
			if is_instance_valid(zone.owner):
				struck.emit(zone.owner, func(at): return covers(zone, at))
		if zone.touched and zone.owner and player not in hit and not player.dead:
			evaded.emit(zone.owner, _kind_of(zone))


static func _kind_of(zone: Dictionary) -> String:
	if zone.shape:
		return zone.shape.kind
	return "circle" if zone.radius > 0.0 else "cells"


## 소인화한 플레이어는 작아진 몸이 모두 들어가야 맞는다.
static func _catches(zone: Dictionary, fighter: Fighter) -> bool:
	if not covers(zone, fighter.position):
		return false
	return not (fighter is Player and fighter.jinyeong.is_small()) or SMALL_EDGES.all(func(edge): return covers(zone, fighter.position + edge))


## 그 자리가 붉은 영역 안인지
static func covers(zone: Dictionary, at: Vector2) -> bool:
	if zone.shape:
		return zone.shape.has(at)
	if zone.radius > 0.0:
		return zone.center.distance_to(at) <= zone.radius
	return Board.cell_of(at) in zone.cells
