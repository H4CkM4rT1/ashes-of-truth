extends CharacterBody2D

signal mana_changed(current_mana: float, maximum_mana: float)
signal inventory_changed

@export var max_mana : float = 100.0
@export var mana_regeneration: float = 0.0
var mana: float = 10.0
@export var speed: float = 120.0
@export var follow_distance: float = 60.0
@export var catch_up_distance: float = 150.0
@export var catch_up_speed: float = 220.0
@onready var navigation_agent: NavigationAgent2D = $NavigationAgent2D
var player: CharacterBody2D
@export var separation_distance: float = 30.0
@export var separation_speed: float = 100.0
var heal_cooldown_timer: float = 0.0

@export_group("StartingSpells")
@export var heal_spells: SpellData
var spells_scrolls: Dictionary = {}
var learned_spells: Array[SpellData] = []
var spell_cooldowns: Dictionary = {}

func _ready():
	player = get_tree().get_first_node_in_group("player")
	mana = max_mana
	add_scroll(heal_spells, 2)
	await get_tree().physics_frame

func _physics_process(delta: float):
	if not is_instance_valid(player):
		return
	
	if player.is_dead:
		velocity = Vector2.ZERO
		return
	
	regenerate_mana(delta)
	update_spell_cooldowns(delta)
	
	if Input.is_action_just_pressed("cast_heal"):
		cast_spell(heal_spells)
	
	var distance: float = global_position.distance_to(player.global_position)
	
	if distance < separation_distance:
		var away_direction: Vector2 = player.global_position.direction_to(global_position)
		
		if away_direction == Vector2.ZERO:
			away_direction = Vector2.RIGHT
		
		velocity = away_direction * separation_speed
		move_and_slide()
		return
	
	if distance <= follow_distance:
		velocity = Vector2.ZERO
		return
	
	navigation_agent.target_position = player.global_position
	
	if navigation_agent.is_navigation_finished():
		velocity = Vector2.ZERO
		return
	
	var next_position: Vector2 = navigation_agent.get_next_path_position()
	var direction: Vector2 = global_position.direction_to(next_position)
	var current_speed: float = speed
	
	if distance >= catch_up_distance:
		current_speed = catch_up_speed
	
	velocity = direction * current_speed
	
	move_and_slide()

func regenerate_mana(delta: float):
	if mana_regeneration <= 0:
		return
	
	if mana >=  max_mana:
		return
	
	mana = minf(mana + mana_regeneration * delta, max_mana)
	mana_changed.emit(mana, max_mana)

func spend_mana(amount: float) -> bool:
	if mana < amount:
		return false
	
	mana -= amount
	mana_changed.emit(mana, max_mana)
	
	return true

func restore_mana(amount: float):
	mana = minf(mana + amount, max_mana)
	mana_changed.emit(mana, max_mana)

func increase_max_mana(amount: float):
	max_mana += amount
	restore_mana(amount)

func unlock_mana_regeneration(amount:float):
	mana_regeneration = amount
	print("reliquia desbloqueada")

func add_scroll(spell: SpellData, amount: int = 1):
	if spell == null or amount <= 0:
		return
	
	if learned_spells.has(spell):
		return
	
	spells_scrolls[spell] = spells_scrolls.get(spell, 0) + amount
	
	inventory_changed.emit()
	
	print(spell.spell_name, " scrolls: ", spells_scrolls[spell])

func get_scroll_amount(spell: SpellData) -> int:
	return spells_scrolls.get(spell, 0)

func consume_scroll(spell: SpellData):
	if get_scroll_amount(spell) <= 0:
		return
	
	spells_scrolls[spell] -= 1
	
	if spells_scrolls[spell] <= 0:
		spells_scrolls.erase(spell)
	
	inventory_changed.emit()

func learn_spell(spell: SpellData):
	if spell == null:
		return
	
	if learned_spells.has(spell):
		return
	
	learned_spells.append(spell)
	
	spells_scrolls.erase(spell)
	
	inventory_changed.emit()
	
	print("nuevo hechizo aprendido: ", spell.spell_name)

func knows_spell(spell: SpellData) -> bool:
	return learned_spells.has(spell)

func update_spell_cooldowns(delta: float):
	for spell in spell_cooldowns.keys():
		spell_cooldowns[spell] -= delta
		
		if spell_cooldowns[spell] <= 0:
			spell_cooldowns.erase(spell)

func get_spell_cooldown(spell: SpellData) -> float:
	return spell_cooldowns.get(spell, 0.0)

func cast_spell(spell: SpellData):
	if spell == null:
		return
	
	if not is_instance_valid(player):
		return
	
	if player.is_dead:
		return
	
	if get_spell_cooldown(spell) > 0:
		print("hechizo en espera")
		return
	
	if not knows_spell(spell) and get_scroll_amount(spell) <= 0:
		print("no hay pergaminos")
		return
	
	if mana < spell.mana_cost:
		print("no hay suficiente mana")
		return
	
	match  spell.spell_type:
		SpellData.SpellType.HEAL:
			if player.health >= player.max_health:
				print("la vida esta llena")
				return
			player.heal(spell.power)
		
		_:
			print("no hay implementacion del hechizo")
			return
	
	spend_mana(spell.mana_cost)
	
	if not knows_spell(spell):
		consume_scroll(spell)
	
	spell_cooldowns[spell] = spell.cooldown
	
	print("hechizo utilizado", spell.spell_name)
	print("mana restante: ", mana)
	print("pergaminos restantes: ", get_scroll_amount(spell))
