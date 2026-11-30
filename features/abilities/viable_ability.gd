class_name ViableAbility
extends RefCounted

var ability: Ability
var target # This is any

func _init(a: Ability, t) -> void:
	ability = a
	target = t
	
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
