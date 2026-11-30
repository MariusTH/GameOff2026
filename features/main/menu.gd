extends Control

const GAME_SCENE = "res://features/main/main.tscn"
@onready var start_button = $VBoxContainer/Button

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_button.pressed.connect(_start_pressed)
	start_button.grab_focus()

func _start_pressed() -> void:
	Game.level = 1
	get_tree().change_scene_to_file(GAME_SCENE)
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
