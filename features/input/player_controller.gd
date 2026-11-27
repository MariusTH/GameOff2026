class_name PlayerController
extends Node

var dir: Vector2i
var attacking: bool
var moving: bool


func update_player(actor: Actor) -> bool:
	if actor.ability_in_use:
		return false
	_poll_player_input()

	if moving:
		return actor.try_move(dir)

	return false


func _poll_player_input() -> void:
	attacking = Input.is_action_pressed("attack")

	dir = Vector2i.ZERO
	if (Input.is_action_pressed("up")):
		dir = Vector2i.UP
	if (Input.is_action_pressed("down")):
		dir = Vector2i.DOWN
	if (Input.is_action_pressed("left")):
		dir = Vector2i.LEFT
	if (Input.is_action_pressed("right")):
		dir = Vector2i.RIGHT

	moving = !attacking && !dir == Vector2i.ZERO
