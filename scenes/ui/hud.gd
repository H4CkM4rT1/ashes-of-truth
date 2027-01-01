extends CanvasLayer

@onready var health_var: ProgressBar = $MainControl/HealthBar
@onready var health_label: Label = $MainControl/HealthBar/HealthLabel
@onready var dash_bar: ProgressBar = $MainControl/DashBar
var player: CharacterBody2D
@onready var coins_label: Label = $MainControl/CoinsLabel
@onready var wave_label: Label = $MainControl/WaveLabel
@onready var wave_manager = get_node_or_null("../WaveManager")
@onready var mana_bar: ProgressBar = $MainControl/ManaBar
@onready var mana_label: Label = $MainControl/ManaBar/ManaLabel
@onready var mage = $"../Mage"

func _ready():
	mage.mana_changed.connect(update_mana)
	update_mana(mage.mana, mage.max_mana)
	player = get_tree().get_first_node_in_group("player")
	if is_instance_valid(player):
		player.health_changed.connect(update_health)
		update_health(player.health, player.max_health)
	
	if is_instance_valid(wave_manager):
		wave_manager.coins_changed.connect(update_coins)
		wave_manager.wave_changed.connect(update_wave)
		
		update_coins(wave_manager.coins)
		update_wave(wave_manager.current_wave)

func update_health(current_health: int, maximum_health: int):
	health_var.max_value = maximum_health
	health_var.value = current_health
	var hp = str(current_health) + " / " + str(maximum_health) + " HP"
	health_label.text = hp

func _process(_delta: float):
	if is_instance_valid(player):
		dash_bar.value = player.get_dash_progress()

func update_coins(amount: int):
	coins_label.text = "Coins = " + str(amount)

func update_wave(wave: int):
	wave_label.text = "Wave = " + str(wave)

func update_mana(current_mana: float, maximum_mana: float):
	mana_bar.max_value = maximum_mana
	mana_bar.value = current_mana
	
	mana_label.text = str(int(current_mana)) + " / " + str(int(maximum_mana))
