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
@export var is_alive: bool = true

@export var abilities: Array[Ability] = []

signal ability_selected(ability: Ability)
signal ability_used(ability: Ability, target)

var grid_pos: Vector2i
var actor_grid: ActorGrid

var ability_in_use: Ability = null

var move_cd := 0.0
var _raycast: RayCast2D
var _health: int

@onready var area_2d: Area2D = $Area2D
@onready var sprite: Sprite2D = $Sprite2D
@onready var health_container: HeartContainer = $HBoxContainer

signal died(actor: Actor)


func try_move(direction: Vector2i) -> bool:
	if (actions_left <= 0):
		return false

	var result := _do_raycast(direction, 1)
	if result.colliding:
		print("Unable to move in direction ", direction)
		return false

	if actor_grid:
		var newpos: Vector2i = grid_pos + direction
		actor_grid.move_actor(newpos, self)
	else:
		var newpos: Vector2 = position + direction * float(TILE_SIZE)
		push_warning("Moving outside of grid")
		set_position(snap_pos(newpos))
	actions_left -= 1
	return true


func take_damage(dmg: int):
	_health -= dmg
	create_tween().tween_property(sprite, "modulate:a", 1.0, 0.2).from(0.2)
	health_container.take_damage(dmg)
	if _health <= 0:
		if actor_grid:
			actor_grid.remove_actor(self)
		is_alive = false
		died.emit(self)
		if not is_player:
			queue_free()


func try_attack(dir: Vector2i, length: int = 1) -> bool:
	if !has_actions():
		return false
	# We are currently only attack one direction
	var result := _do_raycast(dir, length)
	if result.actor == null:
		return false
	result.actor.take_damage(1)
	actions_left = 0
	return true


func has_actions() -> bool:
	return actions_left > 0 || !is_alive


func reset_actions() -> void:
	actions_left = 2


func set_grid_pos(p: Vector2i) -> void:
	grid_pos = p
	set_position(snap_pos(p * float(TILE_SIZE)))


func snap_pos(newpos: Vector2) -> Vector2:
	var snappedposition: Vector2 = snapped(newpos, TILE_SIZE_VECTOR)
	return snappedposition


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("Actor")
	#snap_pos(position)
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
	var result = RayCastResult.new()

	if actor_grid:
		for i in range(1, length + 1):
			var actor_at := actor_grid.get_actor_at(grid_pos + direction * i)
			if actor_at != null:
				result.actor = actor_at
				result.colliding = true
				return result

	_raycast.target_position = direction * length * TILE_SIZE
	_raycast.force_raycast_update()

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
				push_error("Actor found without grid", actor)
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


func _get_all_actors():
	var actors: Array[Actor] = []
	for node in get_tree().get_nodes_in_group("Actor"):
		if node is Actor:
			actors.append(node)
	return actors


func ai_get_viable_ability_and_target() -> Array[ViableAbility]:
	var options: Array[ViableAbility] = []
	var actors = _get_all_actors()
	for a in abilities:
		if a.self_use():
			options.append(ViableAbility.new(a, self))

		var viable_targets = []
		if a.target_type == Ability.TargetType.ENEMY:
			for actor in actors:
				if actor.is_player != self.is_player:
					viable_targets.append(actor)
		var cells = Game.cells_for(a, self)
		for c in cells:
			for vt in viable_targets:
				if Vector2i(vt.position / Actor.TILE_SIZE) == c:
					options.append(ViableAbility.new(a, vt))
	return options
