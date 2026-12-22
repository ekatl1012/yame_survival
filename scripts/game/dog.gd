class_name Dog
extends Enemy
## 기본 몹: 들개


func _init(wave: int) -> void:
	super(Balance.dog_stats(wave), preload("res://assets/sprites/dog.png"))
