extends Node

@export var item_pool: Array[ShopItem] = []
@onready var wave_manager = $"../WaveManager"
@onready var player = $"../Knight"
var current_offers: Array[ShopItem] = []
@onready var mage = $"../Mage"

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
	
	var available_items: Array[ShopItem] = []
	
	for item in item_pool:
		if item == null:
			continue
		
		if available_items.has(item):
			continue
		
		if not is_item_available(item):
			continue
		
		available_items.append(item)
	
	if mage.mana < 20:
		var mana_item = get_mana_item(available_items)
		
		if mana_item != null:
			current_offers.append(mana_item)
			available_items.erase(mana_item)
	
	while current_offers.size() < SHOP_SIZE:
		if available_items.is_empty():
			break
		
		var item = get_random_item(available_items)
		
		if item == null:
			break
		
		current_offers.append(item)
		available_items.erase(item)
	
	current_offers.shuffle()

func get_mana_item(available_items: Array[ShopItem]) -> ShopItem:
	var cheapest_potion: ShopItem = null
	
	for item in available_items:
		if item.effect != ShopItem.Effect.MANA:
			continue
		
		if cheapest_potion == null:
			cheapest_potion = item
		
		elif item.price < cheapest_potion.price:
			cheapest_potion = item
	
	return cheapest_potion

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

func buy_item(index: int) -> bool:
	if index < 0 or index >= current_offers.size():
		return false
	
	var item = current_offers[index]
	
	if item == null:
		return false
	
	if not can_buy_item(item):
		print("no lo puedes comprar")
		return false
	
	if not wave_manager.spend_coins(item.price):
		print("no suficiten dinero")
		return false
	
	apply_shop_item(item)
	
	current_offers[index] = null
	
	remove_unavailable_offers()
	
	print("comprado ", item.item_name)
	
	return true

func remove_unavailable_offers():
	for i in range(current_offers.size()):
		var item = current_offers[i]
		
		if item == null:
			continue
		
		if not is_item_available(item):
			current_offers[i] = null

func apply_shop_item(item: ShopItem):
	match item.effect:
		ShopItem.Effect.MANA:
			mage.restore_mana(item.amount)
		ShopItem.Effect.MAX_MANA:
			mage.increase_max_mana(item.amount)
		ShopItem.Effect.SPELL_SCROLL:
			mage.add_scroll(item.spell, int(item.amount))
		ShopItem.Effect.GRIMOIRE:
			var refund: int = get_scroll_refund(item.spell)
			
			mage.learn_spell(item.spell)
			
			if refund > 0:
				wave_manager.refund_coins(refund)
				print("pergamiano rembolazado ", refund)
		ShopItem.Effect.MANA_REGENERATION:
			mage.unlock_mana_regeneration(item.amount)
		_:
			player.apply_item(item)

func can_buy_item(item: ShopItem) -> bool:
	if item == null:
		return false
	
	if not is_item_available(item):
		return false
	
	match item.effect:
		ShopItem.Effect.MANA:
			return mage.mana < mage.max_mana
		ShopItem.Effect.HEAL:
			return player.health < player.max_health
	
	return true

func is_item_available(item: ShopItem) -> bool:
	if item == null:
		return false
	
	match item.effect:
		ShopItem.Effect.SPELL_SCROLL, ShopItem.Effect.GRIMOIRE:
			if item.spell == null:
				return false
			
			return not mage.knows_spell(item.spell)
		ShopItem.Effect.MANA_REGENERATION:
			return mage.mana_regeneration <= 0
	
	return true

func get_scroll_refund(spell: SpellData) -> int:
	var scroll_amount = mage.get_scroll_amount(spell)
	
	if scroll_amount <= 0:
		return 0
	
	for item in item_pool:
		if item == null:
			continue
		
		if item.effect != ShopItem.Effect.SPELL_SCROLL:
			continue
		
		if item.spell == spell and item.amount > 0:
			var unit_price: float  = float(item.price) / item.amount
			var refund: int = floori(unit_price * scroll_amount * 0.5)
			
			return refund
	
	return 0
