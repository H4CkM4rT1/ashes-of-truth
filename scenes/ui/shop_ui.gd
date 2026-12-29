extends CanvasLayer

@onready var shop_manager = $"../ShopManager"
@onready var wave_manager = $"../WaveManager"
@onready var coins_label: Label = $CenterContainer/PanelContainer/VBoxContainer/CoinsLabel
@onready var items_container: HBoxContainer = $CenterContainer/PanelContainer/VBoxContainer/ItemsContainer
@onready var continue_button: Button = $CenterContainer/PanelContainer/VBoxContainer/ContinueButton
var item_buttons: Array[Button] = []

func _ready() -> void:
	hide()
	
	for child in items_container.get_children():
		if child is Button:
			item_buttons.append(child)
	
	for i in range(item_buttons.size()):
		item_buttons[i].pressed.connect(buy_item.bind(i))
	
	continue_button.pressed.connect(close_shop)

func open_shop() -> void:
	shop_manager.generate_shop()
	
	update_shop()
	
	show()
	get_tree().paused = true

func update_shop() -> void:
	coins_label.text = "Coins: " + str(wave_manager.coins)
	
	for i in range(item_buttons.size()):
		var button = item_buttons[i]
		
		if i >= shop_manager.current_offers.size():
			button.text = "UNAVALIABLE"
			button.disabled = true
			continue
		
		var item = shop_manager.current_offers[i]
		
		if item == null:
			button.text = "SOLD"
			button.disabled = true
			button.self_modulate = Color.GRAY
			continue
		
		button.text = "%s\n\n%s\n\n%s\n\n%d coins" % [
			item.item_name,
			ShopItem.Rarity.keys()[item.rarity],
			item.description,
			item.price
		]
		
		button.self_modulate = get_rarity_color(item.rarity)
		button.disabled = wave_manager.coins < item.price
		
		if item.effect == ShopItem.Effect.HEAL:
			if shop_manager.player.health >= shop_manager.player.max_health:
				button.disabled = true

func buy_item(index: int) -> void:
	print("boton presionado: ", index)
	print("dinero disponible: ", wave_manager.coins)
	
	if shop_manager.buy_item(index):
		print("compra exitosa")
		update_shop()
	else:
		print("compra rechazada")

func close_shop() -> void:
	hide()
	get_tree().paused = false
	wave_manager.next_wave()

func get_rarity_color(rarity: int) -> Color:
	match rarity:
		ShopItem.Rarity.COMMON:
			return Color.WHITE
		ShopItem.Rarity.UNCOMMON:
			return Color("72b99a")
		ShopItem.Rarity.RARE:
			return Color("6599d6")
		ShopItem.Rarity.EPIC:
			return Color("b58bda")
		ShopItem.Rarity.LEGENDARY:
			return Color("e6b65e")
	
	return Color.WHITE
