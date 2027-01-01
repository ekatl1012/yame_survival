class_name RemoteBond
extends TeamBond
## 다른 사람에게 주는 것. 그 사람이 스스로 셈하도록 넘긴다.


func take_wool(time: float) -> void:
	_pass("bond_wool", time)


func take_aid(time: float) -> void:
	_pass("bond_aid", time)


func take_bless(time: float) -> void:
	_pass("bond_bless", time)


func take_together(time: float) -> void:
	_pass("bond_together", time)


func take_command(order: Dictionary) -> void:
	if not _p.dead:
		(_p as RemotePlayer)._pass("bond_command", [order])


func take_escort(time: float, by: float) -> void:
	if not _p.dead:
		(_p as RemotePlayer)._pass("bond_escort", [time, by])


func take_parry(by: float) -> void:
	_pass("bond_parry", by)


func take_domain(time: float) -> void:
	_pass("bond_domain", time)


func take_over(amount: float) -> void:
	_pass("bond_over", amount)


func take_share(amount: float) -> void:
	_pass("bond_share", amount)


func _pass(method: String, amount: float) -> void:
	if not _p.dead:
		(_p as RemotePlayer)._pass(method, [amount])
