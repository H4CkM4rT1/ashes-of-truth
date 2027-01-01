extends Resource
class_name SpellData

enum SpellType {
	HEAL,
	FIREBALL,
	BARRIER,
	FROST_NOVA,
	BERSERK
}

@export_group("Information")
@export var spell_name: String
@export_multiline var description: String
@export var icon: Texture2D
@export var spell_type: SpellType

@export_group("Statistics")
@export var mana_cost: float = 20.0
@export var cooldown: float = 5.0
@export var power: int = 30
@export var duration: float = 0.0
