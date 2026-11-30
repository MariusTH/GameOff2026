class_name EnemyController
extends Node

@export var level: LevelGenerator


func update_enemy(enemy: Actor, player: Actor) -> void:
	if !player or !level:
		return

	if !enemy.has_actions():
		return
	
	try_attack(enemy)
	move(enemy, player)

func try_attack(enemy: Actor) -> void:
	var viable := enemy.ai_get_viable_ability_and_target()
	if viable.size() == 0:
		return
	var action: ViableAbility = viable.pick_random()
	action.ability.use(enemy, action.target)
	enemy.actions_left = 0
	
func move(enemy: Actor, player: Actor) -> void:
	var path: Array[Vector2] = level.generate_path_between(
		enemy.global_position,
		player.global_position,
	)
	if path.size() < 2:
		return

	var delta := path[1] - path[0]
	var dir: Vector2i = Vector2i.ZERO
	if absf(delta.x) > absf(delta.y):
		dir = Vector2i.RIGHT if delta.x > 0 else Vector2i.LEFT
	else:
		dir = Vector2i.DOWN if delta.y > 0 else Vector2i.UP
	if dir != Vector2i.ZERO:
		if !enemy.try_move(dir):
			enemy.actions_left -= 1
