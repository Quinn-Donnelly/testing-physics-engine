class_name Character
extends CharacterBody2D

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity") 

## Horiziontal move speed
@export var move_speed = 300

var jump_impulse = 1000
@export var jump_curve: Curve
var is_jumping = false
var jump_start_time = 0
var jump_time = 0
var max_jump_time = 1000.0

@onready var jumpTimer: Timer  = $JumpStartTimer
@onready var wallTimer: Timer = $WallTimer
var wallJumpUsed: bool = false

func _ready() -> void:
	wallTimer.timeout.connect(self._on_wall_timer_timeout)

func _physics_process(delta: float) -> void:
	velocity.x = 0

	if Input.is_action_pressed("move_right"):
		velocity.x += move_speed
	if Input.is_action_pressed("move_left"):
		velocity.x -= move_speed

	if is_on_floor():
		is_jumping = false
		jump_time = 0
		wallJumpUsed = false

	if Input.is_action_just_pressed("jump") and not is_jumping:
		is_jumping = true
		jump_time = 0
		jump_start_time = Time.get_ticks_msec()
		jumpTimer.start()

	if is_jumping:
		jump_time = Time.get_ticks_msec() - jump_start_time
		velocity.y = jump_curve.sample(jump_time / max_jump_time)
		print(velocity.y)
	else:
		velocity.y += gravity * delta

	if is_on_wall_only():
		wall_jump()
	
	move_and_slide()

func wall_jump() -> void:
	if wallJumpUsed:
		return	

	if wallTimer.is_stopped():
		is_jumping = false 
		wallTimer.start()
	
	if not is_jumping:
		velocity.y = 0


func _on_wall_timer_timeout() -> void:
	wallJumpUsed = true
