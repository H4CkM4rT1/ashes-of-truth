extends Node

enum State {
	PREPARATION,
	SPAWNING,
	COMBAT,
	COMPLETED
}

signal coins_changed(amount: int)
signal wave_changed(wave: int)

@onready var shop_ui = $"../ShopUI"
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
var coins: int = 1000
var enemies_defeated: int = 0
var total_coins_earned: int = 0
var best_wave: int = 0
@onready var game_over_ui = $"../GameOverUI"

const SAVE_PATH: String = "user://records.cfg"

func _ready():
	load_record()
	
	player.player_defeated.connect(on_player_defeated)
	
	start_wave()

func _physics_process(delta: float):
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
				var enemy = enemy_spawner.spawn_enemy(current_wave)
				enemy.enemy_defeated.connect(on_enemy_defeated)
				enemies_to_spawn -= 1
				state_timer = spawn_interval
				if enemies_to_spawn <= 0:
					current_state = State.COMBAT
		State.COMBAT:
			if enemies_container.get_child_count() == 0:
				complete_wave()
		State.COMPLETED:
			pass

func start_wave():
	enemies_to_spawn = base_enemy_count + ((current_wave - 1) * enemies_per_wave)
	
	current_state = State.PREPARATION
	state_timer = preparation_duration
	
	wave_changed.emit(current_wave)

func complete_wave():
	current_state = State.COMPLETED
	
	shop_ui.open_shop()

func next_wave():
	current_wave += 1
	start_wave()

func add_coins(amount: int):
	coins += amount
	total_coins_earned += amount
	coins_changed.emit(coins)


func spend_coins(amount: int) -> bool:
	if amount < 0 or coins < amount:
		return false
	
	coins -= amount
	coins_changed.emit(coins)
	
	return true

func on_enemy_defeated(reward: int):
	enemies_defeated += 1
	add_coins(reward)

func save_record():
	var config = ConfigFile.new()
	
	config.set_value("records", "best_wave", best_wave)
	
	var error = config.save(SAVE_PATH)
	
	if error != OK:
		push_error("Could not save record")
	else:
		print("Record saved successfully")

func load_record():
	var config = ConfigFile.new()
	
	var error = config.load(SAVE_PATH)
	
	if error == OK:
		best_wave = config.get_value("records", "best_wave", 0)
		print("Best wave: ", best_wave)
	elif error != ERR_FILE_NOT_FOUND:
		push_warning("Could not load record")
		

func on_player_defeated():
	var new_record: bool = false
	
	if current_wave > best_wave:
		best_wave = current_wave
		new_record = true
		save_record()
	
	game_over_ui.show_game_over(
		current_wave,
		enemies_defeated,
		total_coins_earned,
		best_wave,
		new_record
	)

func refund_coins(amount: int):
	if amount <= 0:
		return
	
	coins += amount
	coins_changed.emit(coins)
