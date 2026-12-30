extends CanvasLayer

@onready var container = $CenterContainer/PanelContainer/VBoxContainer
@onready var wave_label: Label = container.get_node("WaveLabel")
@onready var kills_label: Label = container.get_node("KillsLabel")
@onready var coins_label: Label = container.get_node("CoinsLabel")
@onready var record_label: Label = container.get_node("RecordLabel")
@onready var new_record_label: Label = container.get_node("NewRecordLabel")
@onready var restart_button: Button = container.get_node("RestartButton")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	
	restart_button.pressed.connect(restart_game)

func show_game_over(
	wave: int,
	kills: int,
	total_coins: int,
	record: int,
	new_record: bool
):
	wave_label.text = "Wave reached: " + str(wave)
	kills_label.text = "Enemies defeated: " + str(kills)
	coins_label.text = "Gold earned: " + str(total_coins)
	record_label.text = "Best wave: " +str(record)
	new_record_label.visible = new_record
	
	Engine.time_scale = 1.0
	
	show()
	get_tree().paused = true

func restart_game() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	
	var error = get_tree().reload_current_scene()
	
	if error != OK:
		push_error("Could not restart the game")
		get_tree().paused = true
