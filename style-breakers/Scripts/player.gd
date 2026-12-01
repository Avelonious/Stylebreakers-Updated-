extends CharacterBody2D
# --- Inputs ---
@export var Jump_action := "ui_accept"
@export var moveRight := "ui_right"
@export var moveLeft := "ui_left"
@export var melee_Action := "p1_melee"
@export var special_Action := "p1_special"
@export var melee_Up := "p1_melee_up"
@export var melee_Down :="p1_melee_down"
# --- Nodes ---
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitboxShape: CollisionShape2D = $AnimatedSprite2D/Hitbox/CollisionShape2D
@onready var hitbox: Hitbox = $AnimatedSprite2D/Hitbox


# --- Constants ---
const SPEED = 300.0
const JUMP_VELOCITY = -400.0
const MAX_JUMPS = 2
const HITBOX_OFFSET = 30.00
const METER_MAX = 100.0
const SPECIAL_COST = 25.0
# --- Variables ---
@export var max_health: int = 100
var health: int = 0
var jump_count = 0
var hitbox_base_position: Vector2
var meter: float = 0.0

var melee_timer: float = 0.0
var melee_active: bool = false

var _is_dead: bool = false
enum States {
	IDLE,
	RUN,
	JUMP,
	MELEE,
	HIT,
	DEATH,
}
var current_state: States = States.IDLE

signal health_changed (health: int, max_health: int)
signal meter_changed (meter: float, METER_MAX: float)


func _ready() -> void:
	health = max_health
	hitbox_base_position = hitboxShape.position
	hitboxShape.set_deferred("disabled", true)
#Take Damge/Health change
func take_damage(amount: int)-> void:
	if health <= 0:
		return
	health = maxi(health - amount, 0) 
	health_changed.emit(health, max_health)
	
	if health > 0:
		current_state = States.HIT
		hitboxShape.set_deferred("disabled", true)
	else:
		current_state = States.DEATH
		_on_death()
func charge_meter(amount: float)-> void:
	meter = clampf(meter + amount, 0.0, METER_MAX)
	meter_changed.emit(meter, METER_MAX)
	if meter >= METER_MAX:
		print("Full Charge!")

func _physics_process(delta: float) -> void:
	if current_state == States.DEATH:
		return
	 #Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		jump_count = 0
	# Handle jump.
	if Input.is_action_just_pressed(Jump_action):
		if is_on_floor() or jump_count < MAX_JUMPS:
			velocity.y = JUMP_VELOCITY
			jump_count += 1

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis(moveLeft, moveRight)
	
	if current_state != States.MELEE and current_state != States.HIT:
		if direction:
			velocity.x = direction * SPEED
			if current_state == States.RUN:
				sprite.scale.x = direction
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	match current_state:
		States.IDLE:
			sprite.play("idle")
			hitboxShape.set_deferred("disabled", true)
			if Input.is_action_just_pressed(Jump_action):
				current_state = States.JUMP
			elif direction != 0:
				current_state = States.RUN
			elif _is_melee_input():
				current_state = States.MELEE
				melee_timer = 0.0
				melee_active = true
		States.RUN:
			sprite.play("run")
			if direction != 0:
				sprite.scale.x = direction
				
			if direction == 0:
				current_state = States.IDLE
			elif _is_melee_input():
				current_state = States.MELEE
				melee_timer = 0.0
				melee_active = true
		States.JUMP:
			sprite.play("jump")
			if is_on_floor():
				current_state = States.IDLE
		States.MELEE:
			hitboxShape.set_deferred("disabled",false)
			melee_timer += delta
			
			#--- Melee Up Logic ---
			if Input.is_action_pressed(melee_Up):
				sprite.play("meleeUp")
				hitboxShape.position = hitbox_base_position + Vector2(0, -HITBOX_OFFSET)
			#--- Melee Down Logic ---
			elif Input.is_action_pressed(melee_Down):
				sprite.play("meleeDown")
				hitboxShape.position = hitbox_base_position + Vector2(0, HITBOX_OFFSET)
			#--- Melee Logic ---
			elif Input.is_action_pressed(melee_Action):
				sprite.play("melee")
				hitboxShape.position = hitbox_base_position
			#--- Special Logic ---
			elif Input.is_action_pressed(special_Action):
				if meter >= SPECIAL_COST:
					charge_meter(-SPECIAL_COST)
					hitbox.set_damage(20)
					sprite.play("special")
					hitboxShape.position = hitbox_base_position
					melee_timer = 0.3
				else:
					pass
				
			else:
					pass
			if melee_timer > 0.4:
				hitboxShape.set_deferred("disabled",true)
				current_state = States.IDLE
				melee_active = false
		States.HIT:
			if sprite.animation != "hit":
				sprite.play("hit")
				hitboxShape.set_deferred("disabled",true)
		States.DEATH:
			pass
			
func _is_melee_input() -> bool:
	return Input.is_action_pressed(melee_Action) or \
		Input.is_action_pressed(special_Action) or \
		Input.is_action_pressed(melee_Up) or \
		Input.is_action_pressed(melee_Down)
		
func _on_death()-> void:
	if _is_dead:
		return
	_is_dead = true
	
	sprite.play("death")
	set_physics_process(false)
	
	var winner_found := false
	for p in get_tree().get_nodes_in_group("players"):
		if p != self and p is CharacterBody2D and p.health > 0:
				GameScene.winner_name = p.name
				winner_found = true
				break
	if not winner_found:
		GameScene.winner_name = "Draw"
	get_tree().create_timer(1.0).timeout.connect(func():
		get_tree().change_scene_to_file("res://PlayerWinScreen.tscn")
		)
	

func _on_animated_sprite_2d_animation_finished() -> void:
	if current_state == States.HIT:
		current_state = States.IDLE



	
