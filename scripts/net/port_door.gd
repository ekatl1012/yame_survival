class_name PortDoor
extends RefCounted
## 집 공유기에 내 포트로 오는 것을 들여보내 달라고 부탁한다(UPnP). 공유기가 받아 주면 친구가 바로 찾아올 수 있다.
## 공유기의 답을 기다리는 동안 게임이 멈추지 않게 따로 돌린다.

const FIND_TIME := 1000 ## 공유기를 찾는 시간(밀리초). 엔진이 네 번 찾으므로, 답이 없으면 모두 4초쯤 걸린다.
const LEASE := 21600 ## 닫지 못하고 꺼져도 이만큼(초) 뒤에는 저절로 닫힌다.

static var skips := false ## 시험할 때 공유기에 묻지 않는다.
static var _working: Array[PortDoor] = [] ## 따로 도는 일이 끝나기 전에 방이 닫혀도 사라지지 않게 붙들어 둔다.

var is_open := false
var is_done := false
var outer_ip := "" ## 공유기가 말하는 바깥 주소

var _port := 0
var _is_closed := false
var _router: UPNP
var _task := -1


func ask(port: int) -> void:
	_port = port
	if skips:
		is_done = true
		return
	_work(_open)


## 급한 일감(true)으로 맡긴다. 급하지 않은 일감이 밀려 있으면 게임을 끌 때 엔진이 끝없이 기다린다.
func _work(job: Callable) -> void:
	_working.append(self)
	_task = WorkerThreadPool.add_task(job, true)


## 맡긴 일이 끝났다. 거두지 않은 일감은 게임을 끌 때까지 남는다.
func _rest() -> void:
	WorkerThreadPool.wait_for_task_completion(_task)
	_working.erase(self)


func _open() -> void:
	var router := UPNP.new()
	var is_found := router.discover(FIND_TIME) == UPNP.UPNP_RESULT_SUCCESS and router.get_gateway() != null and router.get_gateway().is_valid_gateway()
	var opened := is_found and (_add(router, LEASE) or _add(router, 0)) # 시간을 정할 수 없는 공유기도 있다.
	_finish.call_deferred(router if opened else null, router.query_external_address() if opened else "")


func _add(router: UPNP, lease: int) -> bool:
	return router.add_port_mapping(_port, _port, "YAME_SURVIVAL", "UDP", lease) == UPNP.UPNP_RESULT_SUCCESS


func _finish(router: UPNP, ip: String) -> void:
	_rest()
	outer_ip = ip
	is_done = true
	is_open = router != null
	_router = router
	if _is_closed: # 기다리는 사이에 방을 닫았다.
		close()


## 열어 둔 문을 닫는다.
func close() -> void:
	if is_open:
		_work(_shut)
	_is_closed = true
	is_open = false


func _shut() -> void:
	_router.delete_port_mapping(_port, "UDP")
	_rest.call_deferred()
