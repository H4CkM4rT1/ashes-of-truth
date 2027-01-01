extends CharacterBody2D
signal health_changed(current_health: int, maximum_health: int)
signal player_defeated

var speed: float = 150.0
var last_direction: Vector2 = Vector2.DOWN
var dash_speed: float = 600.0
var dash_duration: float = 0.15
var dash_timer: float = 0.0
var is_dashing: bool = false
var dash_direction: Vector2 = Vector2.ZERO
var dash_cooldown: float = 0.5
var cooldown_timer: float = 0.0
var is_attacking: bool = false
@onready var attack_hitbox: Area2D = $AttackHitbox
var attack_duration: float = 0.2
var attack_timer: float = 0.0
var attack_cooldown: float = 0.3
var attack_cooldown_timer: float = 0.0
@export var attack_damage: int = 10
@onready var camera: Camera2D = $Camera2D
@export var shake_strength: float = 4.0
@export var shake_duration: float = 0.15
var shake_timer: float = 0.0
@export var max_health: int = 100
var health: int
@export var invulnerability_duration: float = 0.8
var invulnerability_timer: float = 0.0
var is_invulnerable: bool = false
@onready var sprite: Sprite2D = $Sprite2D
@export var blink_interval: float = 0.1
var blink_timer: float = 0.0
var is_dead: bool = false

func _ready():
	health = max_health
	print(health)

func _physics_process(delta):
	if is_dead:
		return
	if cooldown_timer > 0:
		cooldown_timer -= delta
	if attack_cooldown_timer > 0:
		attack_cooldown_timer -= delta
	var direction: Vector2 = Input.get_vector("move_left","move_right","move_up","move_down")
	if direction != Vector2.ZERO:
		last_direction = direction
	if Input.is_action_just_pressed("dash") and not is_dashing and cooldown_timer <= 0 and not is_attacking:
		is_dashing = true
		dash_timer = dash_duration
		dash_direction = last_direction
	if is_dashing:
		velocity = dash_direction * dash_speed
		dash_timer -= delta
		
		if dash_timer <= 0:
			is_dashing = false
			cooldown_timer = dash_cooldown
			
	else:
		velocity = direction * speed
	if Input.is_action_just_pressed("attack") and not is_dashing and not is_attacking and attack_cooldown_timer <= 0:
		is_attacking = true
		attack_timer = attack_duration
		attack_hitbox.rotation = last_direction.angle()
		attack_hitbox.monitoring = true
		
	if is_attacking:
		attack_timer -= delta
			
		if attack_timer <= 0:
			is_attacking = false
			attack_hitbox.monitoring = false
			attack_cooldown_timer = attack_cooldown
	
	if shake_timer > 0:
		shake_timer -= delta
		var shake_x: float = randf_range(-shake_strength, shake_strength)
		var shake_y: float = randf_range(-shake_strength, shake_strength)
		camera.offset = Vector2(shake_x, shake_y)
	else:
		camera.offset = Vector2.ZERO
	
	if is_invulnerable:
		invulnerability_timer -= delta
	
		if invulnerability_timer <= 0:
			is_invulnerable = false
			invulnerability_timer = 0.0
	
	update_invulnerability_visual(delta)

	move_and_slide()


func _on_attack_hitbox_area_entered(area: Area2D):
	if is_dead:
		return
	
	var enemy = area.get_parent()
	
	if enemy.has_method("take_damage"):
		enemy.take_damage(attack_damage, global_position)
		hit_stop()
		screen_shake()

func hit_stop():
	Engine.time_scale = 0.1
	await get_tree().create_timer(0.06, true, false, true).timeout
	Engine.time_scale = 1.0

func screen_shake():
	shake_timer = shake_duration

func take_damage(amount: int):
	if is_invulnerable or is_dead:
		return
	health = maxi(health - amount, 0)
	health_changed.emit(health, max_health)
	
	if health <= 0:
		die()
	
	else:
		start_invulnerability()

func heal(amount: int):
	if is_dead:
		return
	
	health = min(health + amount, max_health)
	health_changed.emit(health, max_health)

func start_invulnerability():
	is_invulnerable = true
	invulnerability_timer = invulnerability_duration

func update_invulnerability_visual(delta: float):
	if is_invulnerable:
		blink_timer -= delta
		
		if blink_timer <= 0:
			if sprite.modulate.a == 1.0:
				sprite.modulate.a = 0.3
			else:
				sprite.modulate.a = 1.0
			
			blink_timer = blink_interval
	else:
		sprite.modulate.a = 1.0
		blink_timer = 0.0

func die():
	if is_dead:
		return
	
	is_dead = true
	is_dashing = false
	is_attacking = false
	is_invulnerable = false
	
	velocity = Vector2.ZERO
	
	attack_hitbox.set_deferred("monitoring", false)
	
	sprite.modulate = Color.GRAY
	
	shake_timer = 0.0
	camera.offset = Vector2.ZERO
	
	player_defeated.emit()

func get_dash_progress() -> float:
	if is_dashing:
		return 0.0
	if dash_cooldown <= 0:
		return 1.0
	var progress: float = 1.0 - (cooldown_timer / dash_cooldown)
	return clampf(progress, 0.0, 1.0)

func apply_item(item: ShopItem):
	match item.effect:
		ShopItem.Effect.DAMAGE:
			attack_damage += item.amount
		ShopItem.Effect.MAX_HEALTH:
			max_health += item.amount
			health += item.amount
			health_changed.emit(health, max_health)
		ShopItem.Effect.HEAL:
			health = mini(health + item.amount, max_health)
			health_changed.emit(health, max_health)
		ShopItem.Effect.SPEED:
			speed += item.amount
