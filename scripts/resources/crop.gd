class_name Crop
extends Item

@export var buy := 5
@export var sell := 20
@export var grow_time := 2

@export var seed_texture: Texture2D

func get_item_name(data: Dictionary[String, Variant]) -> String:
	if data.get("grown"): return name
	else: return "%s Seeds" % name

func get_texture(data: Dictionary[String, Variant]) -> Texture2D:
	if data.get("grown"): return texture
	else: return seed_texture

func get_default_data() -> Dictionary[String, Variant]:
	return {
		"grown": false
	}
