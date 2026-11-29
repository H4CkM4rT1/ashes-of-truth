extends CharacterBody2D

enum State {
	IDLE,
	CHASE,
	WINDUP,
	ATTACK,
	RECOVERY
}

@export var max_health: int = 100
var health: int
@onready var sprite: Sprite2D = $Sprite2D
var original_color: Color
@export var knockback_force: float = 180.0
@export var knockback_friction: float = 900.0
var knockback_velocity: Vector2 = Vector2.ZERO
@export var speed: float = 80.0
@export var detection_range: float = 200.0
@export var attack_range: float = 50.0
var player: CharacterBody2D
var current_state: State = State.IDLE
@export var windup_duration: float = 0.4
@export var attack_duration: float = 0.15
@export var recovery_duration: float = 0.6
@export var attack_damage: int = 10
var state_timer: float = 0.0
@export var windup_color: Color = Color.YELLOW
@export var attack_color: Color = Color.RED
@export var recovery_color: Color = Color.GRAY
var state_color: Color
var is_flashing: bool = false
@onready var attack_hitbox: Area2D = $AttackHitbox
var attack_direction: Vector2 = Vector2.ZERO

func _ready():
	health = max_health
	original_color = sprite.modulate
	player = get_tree().get_first_node_in_group("player")
	state_color = original_color
	
func take_damage(amount: int, attacker_position: Vector2):
	health -= amount
	
	if health <= 0:
		queue_free()
	
	else: 
		var knockback_direction: Vector2 = (global_position - attacker_position).normalized()
		knockback_velocity = (knockback_direction * knockback_force)
		hit_flash()


func hit_flash():
	is_flashing = true
	sprite.modulate = Color.WHITE
	await get_tree().create_timer(0.1).timeout
	is_flashing = false
	sprite.modulate = state_color
	
func _physics_process(delta):
	if state_timer > 0:
		state_timer -= delta
	var chase_velocity: Vector2 = Vector2.ZERO
	if is_instance_valid(player):
		var distance: float = player.global_position.distance_to(global_position)
		var direction: Vector2 = global_position.direction_to(player.global_position)
		
		match current_state:
			State.IDLE:
				if distance <= detection_range:
					change_state(State.CHASE)
			State.CHASE:
				if distance > detection_range:
					change_state(State.IDLE)
				elif distance > attack_range:
					chase_velocity = direction * speed
				else:
					change_state(State.WINDUP)
			State.WINDUP:
				if state_timer <= 0:
					change_state(State.ATTACK)
			State.ATTACK:
				if state_timer <= 0:
					change_state(State.RECOVERY)
			State.RECOVERY:
				if state_timer <= 0:
					change_state(State.CHASE)
	
	velocity = chase_velocity + knockback_velocity
	move_and_slide()
	
	knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO, knockback_friction * delta)
	
func change_state(new_state: State):
	if current_state == new_state:
		return
	
	current_state = new_state
	
	attack_hitbox.monitoring = false
	
	match current_state:
		State.WINDUP:
			state_timer = windup_duration
			state_color = windup_color
			attack_direction = global_position.direction_to(player.global_position)
			attack_hitbox.rotation = attack_direction.angle()
		State.ATTACK:
			state_timer = attack_duration
			state_color = attack_color
			attack_hitbox.monitoring = true
		State.RECOVERY:
			state_timer = recovery_duration
			state_color = recovery_color
		_:
			state_timer = 0.0
			state_color = original_color
	
	if not  is_flashing:
		sprite.modulate = state_color


func _on_attack_hitbox_area_entered(area: Area2D) -> void:
	print("Impacto detectado")
	
	var target = area.get_parent()
	print(target.name)
	
	if target.is_in_group("player"):
		print("Player hurt")
		
