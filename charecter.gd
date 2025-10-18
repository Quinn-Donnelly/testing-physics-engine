class_name Character
extends CharacterBody2D

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity") 
var move_speed = 500

var jump_impulse = 1000
@export var jump_curve: Curve
var is_jumping = false
var jump_start_time = 0
var jump_time = 0
var max_jump_time = 1000.0

@onready var jumpTimer = $JumpStartTimer

func _physics_process(delta: float) -> void:
	velocity.x = 0

	if Input.is_action_pressed("move_right"):
		velocity.x += move_speed
	if Input.is_action_pressed("move_left"):
		velocity.x -= move_speed

	if Input.is_action_just_pressed("jump") and not is_jumping:
		is_jumping = true
		jump_time = 0
		jump_start_time = Time.get_ticks_msec()
		jumpTimer.start()


	if is_jumping:
		velocity.y = jump_curve.sample(jump_time / max_jump_time)
	else:
		velocity.y += gravity * delta

	if is_jumping:
		jump_time = Time.get_ticks_msec() - jump_start_time

	for index in get_slide_collision_count():
		var collision = get_slide_collision(index)
		var theFuckerWhoHitMe  = collision.get_collider()
		if theFuckerWhoHitMe is Node and (theFuckerWhoHitMe as Node).is_in_group("floor") and jumpTimer.is_stopped():
			is_jumping = false
			jump_time = 0
			print("floor")

	print("jump time", jump_time)
	print("is  jumping: ", is_jumping)
	print("sampling", jump_curve.sample(jump_time / max_jump_time))
	move_and_slide()

