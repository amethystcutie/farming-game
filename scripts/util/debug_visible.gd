extends TileMapLayer

func _ready() -> void:
	visible = get_tree().debug_collisions_hint
