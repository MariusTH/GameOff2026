class_name Actor
extends Node2D

const TILE_SIZE: int = 16
const TILE_SIZE_VECTOR: Vector2 = Vector2(TILE_SIZE, TILE_SIZE)
@warning_ignore("integer_division")
const HALF_TILE_SIZE: int = TILE_SIZE / 2
const HALF_TILE_SIZE_VECTOR: Vector2 = Vector2(HALF_TILE_SIZE, HALF_TILE_SIZE)

@export var is_player: bool
@export var move_interval := 0.15

@export var actions_left: int = 2
@export var max_health: int = 3

@export var abilities: Array[Ability] = []

signal ability_selected(ability: Ability)
signal ability_used(ability: Ability, target)

var ability_in_use: Ability = null

var move_cd := 0.0
var _raycast: RayCast2D
var _health: int

@onready var area_2d: Area2D = $Area2D


func try_move(direction: Vector2i) -> bool:
	if (actions_left <= 0):
		return false

	var result := _do_raycast(direction, 1)
	if result.colliding:
		print("Unable to move in direction ", direction)
		return false

	var newpos: Vector2 = position + direction * float(TILE_SIZE)

	set_position(snap_pos(newpos))
	actions_left -= 1
	return true

func take_damage(dmg: int):
	_health -= dmg
	if _health <= 0:
		if is_player:
			# Damns you lost
			print("LOST!!!")
		else:
			queue_free()
	
func try_attack(dir: Vector2i, length: int = 1) -> bool:
	if !has_actions():
		return false
	# We are currently only attack one direction
	var result := _do_raycast(	dir, length)
	if result.actor == null:
		return false
	result.actor.take_damage(1)
	actions_left = 0
	return true

func has_actions() -> bool:
	return actions_left > 0


func reset_actions() -> void:
	actions_left = 2


func set_grid_pos(p: Vector2i) -> void:
	set_position(snap_pos(p * float(TILE_SIZE)))


func snap_pos(newpos: Vector2) -> Vector2:
	var snappedposition: Vector2 = snapped(newpos, TILE_SIZE_VECTOR)
	return snappedposition


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	snap_pos(position)
	_health = max_health
	_raycast = RayCast2D.new()
	_raycast.set_collision_mask_value(1, true)
	_raycast.hit_from_inside = false
	_raycast.collide_with_areas = true
	_raycast.position = HALF_TILE_SIZE_VECTOR
	_raycast.target_position = Vector2i(0, 0)
	_raycast.enabled = false

	add_child(_raycast)


func _do_raycast(direction: Vector2i, length: int) -> RayCastResult:
	_raycast.target_position = direction * length * TILE_SIZE
	_raycast.force_raycast_update()

	var result = RayCastResult.new()

	if _raycast.is_colliding():
		print("Collide")
		result.colliding = true
		result.collision_point = _raycast.get_collision_point()
		var shape := _raycast.get_collider()
		print(shape)
		if shape is Area2D:
			var actor = shape.get_parent()
			if (actor is Actor):
				result.actor = actor
			else:
				push_error("Unknown collision expected actor")

	return result

func selected_ability(ability: Ability) -> void:
	if not ability.can_use(self):
		return
	ability_in_use = ability
	ability_selected.emit(ability)

func selected_target(target) -> void:
	if ability_in_use == null:
		return
	if ability_in_use.self_use() and target == self:
		var ability := ability_in_use
		ability_in_use = null
		ability.use(self, target)
		ability_used.emit(ability, target)
	elif not ability_in_use.self_use() and target != self:
		var ability := ability_in_use
		ability_in_use = null
		ability.use(self, target)
		ability_used.emit(ability, target)
