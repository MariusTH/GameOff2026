class_name StrongHit
extends Ability

func _init() -> void:
	name = "Strong Hit"
	icon = preload("res://assets/kenney_cursor-pixel-pack/Tiles/tile_0136.png")
	target_type = TargetType.ENEMY
	range = 1

func use(user, target) -> void:
	target.take_damage(2)
