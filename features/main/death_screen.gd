extends CanvasLayer

const GAME_SCENE := "res://features/main/main.tscn"
const MENU_SCENE := "res://features/main/menu.tscn"

@onready var restart_button: Button = $ColorRect/VBoxContainer/RestartButton
@onready var go_to_menu: Button = $ColorRect/VBoxContainer/GoToMenu
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	hide()
	restart_button.pressed.connect(_restart_pressed)
	go_to_menu.pressed.connect(_go_to_menu)

func _restart_pressed() -> void:
	get_tree().paused = false
	Game.level = 1
	get_tree().change_scene_to_file(GAME_SCENE)

func _go_to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MENU_SCENE)

func show_death() -> void:
	show()
	restart_button.grab_focus()
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
