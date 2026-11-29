extends CharacterBody2D

enum State {
	IDLE,
	CHASE,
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

func _ready():
	health = max_health
	original_color = sprite.modulate
	player = get_tree().get_first_node_in_group("player")
	
func take_damage(amount: int, attacker_position: Vector2):
	health -= amount
	
	if health <= 0:
		queue_free()
	
	else: 
		var knockback_direction: Vector2 = (global_position - attacker_position).normalized()
		knockback_velocity = (knockback_direction * knockback_force)
		hit_flash()


func hit_flash():
	sprite.modulate = Color.WHITE
	await get_tree().create_timer(0.1).timeout
	sprite.modulate = original_color
	
func _physics_process(delta):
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
			State.ATTACK:
				pass
			State.RECOVERY:
				pass
	
	velocity = chase_velocity + knockback_velocity
	move_and_slide()
	
	knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO, knockback_friction * delta)
	
func change_state(new_state: State):
	if current_state == new_state:
		return
	
	print(State.keys()[current_state], "->", State.keys()[new_state])
	current_state = new_state
