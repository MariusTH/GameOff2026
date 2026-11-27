class_name Ability
extends Resource

# as everyone are actors, ENEMY will just be defined as !SELF
enum TargetType {SELF, ENEMY, TILE}

@export var name: String = ""
@export var icon: Texture2D
@export var target_type: TargetType = TargetType.ENEMY
# How many tiles away you can reach
@export var range: int = 1

func can_use(a: Actor) -> bool:
	return true

func self_use() -> bool:
	return target_type == TargetType.SELF

func use(user: Actor, target) -> void:
	pass # write use in ability
