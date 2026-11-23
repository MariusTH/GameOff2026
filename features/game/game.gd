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
@onready var shift_button: Button = $CanvasLayer/HBoxContainer/Shift
@onready var attack_button: Button = $CanvasLayer/HBoxContainer/Attack

var _current_player: Actor

var _cooldown: bool = false
var _cooldown_time_left: float = 0

var _player_turn: bool = true


func _ready() -> void:
	_spawn_player()
	_spawn_enemies()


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
	player.is_player = true
	_current_player = player
	camera_2d.target = player


func _spawn_enemies() -> void:
	for i in tilelayer.rooms.size():
		for j in range(i + 1):
			var spawn_point = tilelayer.return_spawn_point_in_room(i)
			_spawn_actor(enemy_scenes.pick_random(), spawn_point)


func _spawn_actor(scene: PackedScene, p: Vector2i) -> Actor:
	var actor: Actor = scene.instantiate()
	actor.set_grid_pos(p)
	actor_layer.add_child(actor)
	return actor


func _start_cooldown() -> void:
	_cooldown_time_left = cooldown_time
	_cooldown = true
