class_name ActorGrid
extends Node

var _grid_to_actor: Dictionary[Vector2i, Actor] = { }
var _actor_to_grid: Dictionary[Actor, Vector2i] = { }


func put_actor(p: Vector2i, actor: Actor) -> bool:
	if _actor_to_grid.get(actor) != null:
		push_error("Actor already placed on grid", actor)
		return false

	if _grid_to_actor.get(p):
		push_warning("Place not empty", p)
		return false

	_set_grid(p, actor)
	actor.actor_grid = self
	return true


func move_actor(new_p: Vector2i, actor: Actor) -> bool:
	var old_p: Vector2i = _actor_to_grid.get(actor)
	if !old_p:
		push_error("Actor not on grid", actor)
		return false

	if _grid_to_actor.get(new_p):
		print("New position is not empty", new_p)
		return false

	_set_grid(new_p, actor)
	_grid_to_actor.erase(old_p)
	return true


func remove_actor(actor: Actor) -> void:
	if !_actor_to_grid.get(actor):
		push_error("Actor not in grid when removing", actor)
		return
	var p: Vector2i = _actor_to_grid.get(actor)
	if !p:
		push_error("Actor not in grid")
		return

	_grid_to_actor.erase(p)
	_actor_to_grid.erase(actor)


func get_actor_at(p: Vector2i) -> Actor:
	return _grid_to_actor.get(p)


func _set_grid(p: Vector2i, actor: Actor) -> void:
	_grid_to_actor[p] = actor
	_actor_to_grid[actor] = p
	actor.set_grid_pos(p)
