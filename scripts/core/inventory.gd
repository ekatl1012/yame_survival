class_name Inventory
extends RefCounted
## 이번 판에서 얻은 아이템과 강화 포인트.

var items: Array[Dictionary] = []
var enhance_points := 0


func add(item: Dictionary) -> void:
	items.append(item)


## 고른 아이템을 갈아 강화 포인트로 바꾸고, 얻은 포인트를 돌려준다.
func extract(picked: Array[Dictionary]) -> int:
	var gained := 0
	for item in picked:
		# 내용이 같은 다른 아이템이 지워지지 않도록 같은 물건인지로 찾는다.
		for i in items.size():
			if is_same(items[i], item):
				gained += Items.points(item)
				items.remove_at(i)
				break
	enhance_points += gained
	return gained
