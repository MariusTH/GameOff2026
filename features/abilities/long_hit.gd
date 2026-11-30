class_name LongHit
extends Ability

func _init() -> void:
	name = "Long Hit"
	icon = preload("res://assets/kenney_cursor-pixel-pack/Tiles/tile_0136.png")
	target_type = TargetType.ENEMY
	range = 2

func use(user, target) -> void:
	target.take_damage(1)
