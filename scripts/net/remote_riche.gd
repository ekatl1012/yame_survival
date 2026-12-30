class_name RemoteRiche
extends Riche
## 다른 사람에게 보스 리케가 하는 일. 무엇을 빼앗길지는 그 사람이 정하고, 빼앗은 것만 보스에게 돌아온다.


func step(_delta: float) -> void:
	pass


func rob(is_trial: bool) -> void:
	(_p as RemotePlayer)._pass("riche_rob", [is_trial])


func lock(spots: Array, is_trial: bool) -> void:
	(_p as RemotePlayer)._pass("riche_lock", [spots, is_trial])


func shuffle() -> void:
	(_p as RemotePlayer)._pass("riche_shuffle")


func gather(at: Vector2) -> void:
	(_p as RemotePlayer)._pass("riche_gather", [at])


func litter(at: Vector2, is_trial: bool) -> void:
	(_p as RemotePlayer)._pass("riche_litter", [at, is_trial])


func drop_bait(at: Vector2, is_trial: bool) -> void:
	(_p as RemotePlayer)._pass("riche_bait", [at, is_trial])


func pick_up(at: Vector2) -> void:
	(_p as RemotePlayer)._pass("riche_pick", [at])
