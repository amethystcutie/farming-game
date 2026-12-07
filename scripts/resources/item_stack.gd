class_name ItemStack
extends Resource

@export var item: Item
@export var count: int
@export var data: Dictionary[String, Variant]

func is_empty() -> bool:
	return item == null or count < 1

func _init(i: Item, c: int) -> void:
	item = i
	count = c

func get_item_name() -> String:
	return item.get_item_name(data)
	
func get_texture() -> Texture2D:
	return item.get_texture(data)

func with(key: String, value: Variant) -> ItemStack:
	data.set(key, value)
	return self
