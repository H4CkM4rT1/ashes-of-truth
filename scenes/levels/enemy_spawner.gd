extends Node2D

@export var enemy_scene: PackedScene
@onready var spawn_points: Node2D = $SpawnPoints
@onready var enemies_container: Node2D = $"../Enemies"

func spawn_enemy(wave: int) -> Node2D:
	var points = spawn_points.get_children()
	var spawn_point = points.pick_random()
	var enemy = enemy_scene.instantiate()
	
	enemy.max_health = roundi(enemy.max_health * pow(1.07, wave - 1))
	
	enemy.attack_damage = roundi(enemy.attack_damage * pow(1.05, wave - 1))
	
	enemy.position = enemies_container.to_local(spawn_point.global_position)
	
	enemies_container.add_child(enemy)
	
	return enemy
