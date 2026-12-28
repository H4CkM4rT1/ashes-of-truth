extends Node

enum State {
	PREPARATION,
	SPAWNING,
	COMBAT,
	COMPLETED
}

@export var preparation_duration: float = 3.0
@export var spawn_interval: float = 0.8
@export var base_enemy_count: int = 3
@export var enemies_per_wave: int = 2
@onready var enemy_spawner = $"../EnemySpawner"
@onready var enemies_container: Node2D = $"../Enemies"
@onready var player = $"../Knight"
var current_state: State = State.PREPARATION
var current_wave: int = 1
var enemies_to_spawn: int = 0
var state_timer: float = 0.0

func _ready() -> void:
	start_wave()

func _physics_process(delta: float) -> void:
	if player.is_dead:
		return
	
	match current_state:
		State.PREPARATION:
			state_timer -= delta
			if state_timer <= 0:
				current_state = State.SPAWNING
				state_timer = 0.0
		State.SPAWNING:
			state_timer -= delta
			if state_timer <= 0:
				enemy_spawner.spawn_enemy(current_wave)
				enemies_to_spawn -= 1
				state_timer = spawn_interval
				if enemies_to_spawn <= 0:
					current_state = State.COMBAT
		State.COMBAT:
			if enemies_container.get_child_count() == 0:
				complete_wave()
		State.COMPLETED:
			pass

func start_wave() -> void:
	enemies_to_spawn = base_enemy_count + ((current_wave - 1) * enemies_per_wave)
	
	current_state = State.PREPARATION
	state_timer = preparation_duration
	
	print("preparando oleada", current_wave)
	print("enemigos", enemies_to_spawn)

func complete_wave() -> void:
	current_state = State.COMPLETED
	
	print("oleada completada", current_wave)
	
	current_wave += 1
	start_wave()
