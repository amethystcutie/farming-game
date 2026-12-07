class_name Item
extends Resource

const PIXEL_MATERIAL = preload("uid://klorhb5t5h8e")

@export var name: String
@export var id: String : 
	get:
		if !id: 
			id = name.strip_edges().replace(" ", "_").to_lower()
			print("missing id for %s, fallback to %s" % [name, id])
		return id
			
@export var texture: Texture2D
@export var pixelate := false
@export var material := PIXEL_MATERIAL

func get_default_data() -> Dictionary[String, Variant]:
	return {}

func get_max_stack() -> int:
	return 99

func get_item_name(_data: Dictionary[String, Variant]) -> String:
	return name

func get_texture(_data: Dictionary[String, Variant]) -> Texture2D:
	return texture
