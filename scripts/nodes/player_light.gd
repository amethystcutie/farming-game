extends PointLight2D

func _process(_delta: float) -> void:
	global_position = PlayerController.camera.global_position
	energy = lerp(0.0, 0.26, 1.0 - TimeSystem.day_time)
