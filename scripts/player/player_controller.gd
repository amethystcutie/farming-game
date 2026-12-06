extends CharacterBody2D

@export var walk_speed := 15.0
@export var run_speed := 20.0
@export var acceleration := 500.0

var holding_item := false
@onready var camera = $Camera2D

func _physics_process(delta: float) -> void:
	
	var input_dir := Input.get_vector("left", "right", "up", "down")
	
	var speed := 0.0
	
	if input_dir.length() > 0.2:
		if Input.is_action_pressed("run"):
			speed = run_speed
			$AnimationPlayer.speed_scale = run_speed / walk_speed
		else:
			speed = walk_speed
			$AnimationPlayer.speed_scale = 1.0
	else:
		$AnimationPlayer.speed_scale = 1.0
	
	velocity = velocity.move_toward(input_dir * speed * 5.0, acceleration * delta)
	
	if input_dir.x > 0: $Sprite2D.flip_h = true
	elif input_dir.x < 0: $Sprite2D.flip_h = false
	
	move_and_slide()
	
	if Input.is_action_just_pressed("pause"): get_tree().quit()
