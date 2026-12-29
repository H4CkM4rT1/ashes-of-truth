extends Resource
class_name ShopItem

enum Rarity {
	COMMON,
	UNCOMMON,
	RARE,
	EPIC,
	LEGENDARY
}

enum Effect {
	DAMAGE,
	MAX_HEALTH,
	HEAL,
	SPEED
}

@export var item_name: String = ""
@export_multiline var description: String = ""
@export var icon: Texture2D
@export var rarity: Rarity = Rarity.COMMON
@export var price: int = 10
@export var effect: Effect = Effect.DAMAGE
@export var amount: int = 5
