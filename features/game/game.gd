class_name Game
extends Node2D

const ACTOR = preload("uid://dsnrnk7yb71ik")

@export var cooldown_time: float = 0.15
@export var enemy_scenes: Array[PackedScene]

@onready var tilelayer: LevelGenerator = $Tilelayer
@onready var actor_layer: Node2D = %ActorLayer
@onready var camera_2d: Camera2D = %Camera2D
@onready var player_controller: PlayerController = %PlayerController
@onready var enemy_controller: EnemyController = $EnemyController
@onready var ability_bar: AbilityBar = $CanvasLayer/HBoxContainer
@onready var highlighter: TileHighligther = $TileHighlighter
@onready var death_Screen: CanvasLayer = $DeathScreen
@onready var actor_grid: ActorGrid = $ActorGrid

static var instance: Game

var _current_player: Actor

var _cooldown: bool = false
var _cooldown_time_left: float = 0

var _player_turn: bool = true

var _shift := Shift.new()

var _valid_cells: Array[Vector2i] = []

static var level = 1


func _ready() -> void:
	instance = self
	_spawn_player()
	_spawn_enemies()


func _exit_tree() -> void:
	if instance == self:
		instance = null


func _physics_process(delta: float) -> void:
	if _cooldown:
		_cooldown_time_left -= delta
		_cooldown = _cooldown_time_left > 0

	if _player_turn && !_cooldown && _current_player:
		var acted := player_controller.update_player(_current_player)

		if acted:
			_start_cooldown()
			if !_current_player.has_actions():
				_start_enemy_turn()

	elif !_cooldown:
		var enemies := actor_layer.get_children()
		var enemies_has_moves_left := false
		for enemy in enemies:
			if enemy is Actor:
				if enemy.is_player:
					continue
				enemy_controller.update_enemy(enemy, _current_player)
				if enemy.has_actions():
					enemies_has_moves_left = true

		if enemies_has_moves_left:
			_start_cooldown()
		else:
			_start_player_turn()


func _start_player_turn() -> void:
	_player_turn = true
	if _current_player:
		_current_player.reset_actions()


func _start_enemy_turn() -> void:
	_player_turn = false
	var enemies := actor_layer.get_children()
	for enemy in enemies:
		if enemy is Actor:
			enemy.reset_actions()


func _spawn_player() -> void:
	var player := _spawn_actor(ACTOR, tilelayer.player_start)
	_possess(player)


func _spawn_enemies() -> void:
	for i in tilelayer.rooms.size():
		for j in range(i + 1 + level):
			var spawn_point = tilelayer.return_spawn_point_in_room(i)
			_spawn_actor(enemy_scenes.pick_random(), spawn_point)


func _spawn_actor(scene: PackedScene, p: Vector2i) -> Actor:
	var actor: Actor = scene.instantiate()
	if !actor_grid.put_actor(p, actor):
		push_error("Something went wrong pushing this actor!")
		actor.queue_free()
		return null
	actor_layer.add_child(actor)
	return actor


func _start_cooldown() -> void:
	_cooldown_time_left = cooldown_time
	_cooldown = true


func _possess(actor: Actor) -> void:
	if _current_player:
		_current_player.ability_used.disconnect(_on_ability_used)
		_current_player.ability_selected.disconnect(_on_ability_selected)
		_current_player.died.disconnect(_on_player_died)
		_current_player.is_player = false
		_current_player.ability_in_use = null
	_current_player = actor
	actor.is_player = true
	actor.ability_used.connect(_on_ability_used)
	actor.ability_selected.connect(_on_ability_selected)
	actor.died.connect(_on_player_died)
	camera_2d.target = actor
	print("Adding abilities : actor stuff and shift")
	ability_bar.bind(actor, [_shift])


func _on_player_died(a: Actor) -> void:
	get_tree().paused = true
	death_Screen.show_death()


func _on_ability_selected(ability: Ability) -> void:
	_valid_cells = cells_for(ability, _current_player)
	highlighter.show_cells(_valid_cells)


func _on_ability_used(ability: Ability, target) -> void:
	if ability is Shift and target is Actor:
		_possess(target)
		target.actions_left = 0
	_start_cooldown()
	highlighter.clear()
	_start_enemy_turn()


const DIRS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]


static func cells_for(ability: Ability, user: Actor) -> Array[Vector2i]:
	var origin = Vector2i(user.position / Actor.TILE_SIZE)
	if ability.target_type == Ability.TargetType.SELF:
		return [origin]
	var cells: Array[Vector2i] = []
	for d in DIRS:
		for r in range(1, ability.range + 1):
			var c = origin + d * r
			if !is_floor(c):
				break
			cells.append(c)
	return cells


static func is_floor(c: Vector2i) -> bool:
	var astar = instance.tilelayer.astar
	return astar.is_in_boundsv(c) and !astar.is_point_solid(c)


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed):
		return
	if !_player_turn or _cooldown or !_current_player:
		return
	var a := _current_player.ability_in_use
	if !a:
		return
	if event.button_index == MOUSE_BUTTON_RIGHT:
		_clear_targetting()
		return
	if event.button_index != MOUSE_BUTTON_LEFT:
		return
	var click_cell = Vector2i((get_global_mouse_position() / Actor.TILE_SIZE).floor())
	if click_cell not in _valid_cells:
		return
	var target = _actor_at(click_cell)
	_current_player.selected_target(target)


func _actor_at(c: Vector2i) -> Actor:
	for child in actor_layer.get_children():
		if child is Actor and Vector2i(child.position / Actor.TILE_SIZE) == c:
			return child
	return null


func _clear_targetting() -> void:
	if _current_player:
		_current_player.ability_in_use = null
	_valid_cells.clear()
	highlighter.clear()
