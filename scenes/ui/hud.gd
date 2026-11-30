extends CanvasLayer

@onready var health_var: ProgressBar = $MainControl/HealthBar
@onready var health_label: Label = $MainControl/HealthBar/HealthLabel
@onready var dash_bar: ProgressBar = $MainControl/DashBar
var player: CharacterBody2D

func _ready():
	player = get_tree().get_first_node_in_group("player")
	if is_instance_valid(player):
		player.health_changed.connect(update_health)
		update_health(player.health, player.max_health)

func update_health(current_health: int, maximum_health: int):
	health_var.max_value = maximum_health
	health_var.value = current_health
	var hp = str(current_health) + " / " + str(maximum_health) + " HP"
	health_label.text = hp

func _process(_delta: float):
	if is_instance_valid(player):
		dash_bar.value = player.get_dash_progress()
