class_name TileHighligther
extends Node2D

var cells: Array[Vector2i] = []
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func show_cells(c: Array[Vector2i]) -> void:
	cells = c
	queue_redraw()
	
func clear() -> void:
	show_cells([])

func _draw() -> void:
	for c in cells:
		draw_rect(Rect2(c * Actor.TILE_SIZE, Actor.TILE_SIZE_VECTOR), Color(0.267, 1.0, 0.0, 0.349))
