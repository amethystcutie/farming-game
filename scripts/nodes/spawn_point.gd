class_name SpawnPoint
extends Marker2D

func _ready() -> void:
	PlayerController.global_position = position
	PlayerController.reparent.call_deferred(get_tree().current_scene)
