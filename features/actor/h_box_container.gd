class_name HeartContainer
extends HBoxContainer

@export var max_life: int = 3
@export var full: Texture2D
@export var empty: Texture2D

var current_life: int = 0
var hearts: Array[TextureRect] = []
var heart_size = Vector2i(16,16)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	scale = Vector2(0.25, 0.25)
	current_life = max_life
	for l in range(max_life):
		var heart := TextureRect.new()
		hearts.append(heart)
		add_child(heart)
	redraw()
		
func take_damage(dmg: int):
	current_life = clampi(current_life - dmg, 0, max_life)
	redraw()

func heal(dmg: int):
	current_life = clampi(current_life + dmg, 0, max_life)
	redraw()

func redraw():
	for i in hearts.size():
		hearts[i].texture = full if i < current_life else empty

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
