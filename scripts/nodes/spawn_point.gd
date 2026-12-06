class_name SpawnPoint
extends Marker2D

func _ready() -> void:
	PlayerController.global_position = position
