extends Node

@export var item_pool: Array[ShopItem] = []
@onready var wave_manager = $"../WaveManager"
@onready var player = $"../Knight"
var current_offers: Array[ShopItem] = []

const SHOP_SIZE: int = 4
const RARITY_WEIGHTS = {
	ShopItem.Rarity.COMMON: 50,
	ShopItem.Rarity.UNCOMMON: 27,
	ShopItem.Rarity.RARE: 15,
	ShopItem.Rarity.EPIC: 7,
	ShopItem.Rarity.LEGENDARY: 1
}


func generate_shop():
	current_offers.clear()
	
	var avaliable_items: Array[ShopItem] = []
	
	for item in item_pool:
		if item != null and not avaliable_items.has(item):
			avaliable_items.append(item)
	
	for i in range(SHOP_SIZE):
		if avaliable_items.is_empty():
			break
		
		var item = get_random_item(avaliable_items)
		
		if item != null:
			current_offers.append(item)
			avaliable_items.erase(item)
		
	print_shop()

func get_random_item(avaliable_items: Array[ShopItem]) -> ShopItem:
	var avaliable_rarities = {}
	
	for item in avaliable_items:
		if not avaliable_rarities.has(item.rarity):
			avaliable_rarities[item.rarity] = []
		
		avaliable_rarities[item.rarity].append(item)
	
	var total_weight: int = 0
	
	for rarity in avaliable_rarities:
		total_weight += RARITY_WEIGHTS[rarity]
	
	var roll: int = randi_range(1, total_weight)
	
	for rarity in avaliable_rarities:
		roll -= RARITY_WEIGHTS[rarity]
		
		if roll <= 0:
			return avaliable_rarities[rarity].pick_random()
	
	return null

func print_shop() -> void:
	print("----- SHOP -----")
	
	for item in current_offers:
		print(
			item.item_name,
			"|",
			ShopItem.Rarity.keys()[item.rarity],
			"|",
			item.price,
			"coins"
		)
	
	print("----------------")

func buy_item(index: int) -> bool:
	if index < 0 or index >= current_offers.size():
		return false
	
	var item = current_offers[index]
	
	if item == null:
		return false
	
	if item.effect == ShopItem.Effect.HEAL:
		if player.health >= player.max_health:
			return false
	
	if not wave_manager.spend_coins(item.price):
		return false
	
	player.apply_item(item)
	
	current_offers[index] = null
	
	print("comprado", item.item_name)
	
	return true
