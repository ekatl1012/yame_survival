class_name RemoteSiren
extends Siren
## 다른 사람에게 보스 세이렌::유키노가 남기는 것. 저항할지는 그 사람이 정한다. 쌓인 [절망]은 그 사람이 알려 준다.


func add_despair(time: float) -> void:
	(_p as RemotePlayer)._pass("siren_despair", [time])


func grieve(ratio: float, only_despair: bool) -> void:
	(_p as RemotePlayer)._pass("siren_grieve", [ratio, only_despair])


func pin(time: float) -> void:
	(_p as RemotePlayer)._pass("siren_pin", [time])


func weaken(time: float) -> void:
	(_p as RemotePlayer)._pass("siren_weaken", [time])


func lull(time: float) -> void:
	(_p as RemotePlayer)._pass("siren_lull", [time])


func sink_down(time: float) -> void:
	(_p as RemotePlayer)._pass("siren_sink", [time])
