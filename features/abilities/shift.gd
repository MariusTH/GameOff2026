class_name Shift
extends Ability

func _init() -> void:
	name = "Shift"
	icon = preload("res://assets/kenney_cursor-pixel-pack/Tiles/tile_0189.png")
	target_type = TargetType.ENEMY
	range = 1

#func use(user, target) -> void:
	#if target is Actor:
		#send_signal_shift.emit(target)
