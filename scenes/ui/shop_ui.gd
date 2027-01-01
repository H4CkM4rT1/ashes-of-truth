extends CanvasLayer

@onready var shop_manager = $"../ShopManager"
@onready var wave_manager = $"../WaveManager"
@onready var coins_label: Label = $CenterContainer/PanelContainer/VBoxContainer/CoinsLabel
@onready var items_container: HBoxContainer = $CenterContainer/PanelContainer/VBoxContainer/ItemsContainer
@onready var continue_button: Button = $CenterContainer/PanelContainer/VBoxContainer/ContinueButton
var item_buttons: Array[Button] = []
var sold_slots: Array[int] = []

func _ready():
	hide()
	
	for child in items_container.get_children():
		if child is Button:
			item_buttons.append(child)
	
	for i in range(item_buttons.size()):
		item_buttons[i].pressed.connect(buy_item.bind(i))
	
	continue_button.pressed.connect(close_shop)

func open_shop():
	sold_slots.clear()
	
	shop_manager.generate_shop()
	
	update_shop()
	
	show()
	get_tree().paused = true

func update_shop():
	coins_label.text = "Coins: " + str(wave_manager.coins)
	
	for i in range(item_buttons.size()):
		var button = item_buttons[i]
		
		button.disabled = false
		button.self_modulate = Color.WHITE
		button.tooltip_text = ""
		
		if i >= shop_manager.current_offers.size():
			button.text = "UNAVAILABLE"
			button.disabled = true
			button.self_modulate = Color.GRAY
			continue
		
		var item = shop_manager.current_offers[i]
		
		if item == null:
			if sold_slots.has(i):
				button.text = "SOLD"
			else:
				button.text = "UNAVAILABLE"
			
			button.disabled = true
			button.self_modulate = Color.GRAY
			continue
		
		var description: String = item.description
		
		if item.effect == ShopItem.Effect.GRIMOIRE:
			var refund: int = shop_manager.get_scroll_refund(item.spell)
			
			if refund > 0:
				description += "\nRefund: +%d coins" % refund
		
		button.text = "%s\n\n%s\n\n%s\n\n%d coins" % [
			item.item_name,
			ShopItem.Rarity.keys()[item.rarity],
			item.description,
			item.price
		]
		
		button.self_modulate = get_rarity_color(item.rarity)
		
		if not shop_manager.can_buy_item(item):
			button.disabled = true
			button.tooltip_text = "Cannot use this item"
		
		elif wave_manager.coins < item.price:
			button.disabled = true
			button.tooltip_text = "Not enough coins"

func buy_item(index: int):
	if shop_manager.buy_item(index):
		sold_slots.append(index)
	
	update_shop()

func close_shop():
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
