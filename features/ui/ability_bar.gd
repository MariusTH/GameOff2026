class_name AbilityBar
extends HBoxContainer

# We need a way to update this and get it
var player: Actor

func bind(actor: Actor, extra: Array[Ability] = []) -> void:
	if player:
		player.ability_selected.disconnect(_ability_selected)
		player.ability_used.disconnect(_ability_used)
	player = actor
	for child in get_children():
		child.queue_free()
	for ability in extra + actor.abilities:
		var button := Button.new()
		button.icon = ability.icon
		button.text = ability.name
		button.pressed.connect(actor.selected_ability.bind(ability))
		button.focus_mode = Control.FOCUS_NONE
		add_child(button)
	actor.ability_selected.connect(_ability_selected)
	actor.ability_used.connect(_ability_used)
	
func _ability_selected(abilitiy: Ability) -> void:
	pass
func _ability_used(ability: Ability, target) -> void:
	pass
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
