extends Node

@export var registry: Array[Item]
var empty := ItemStack.new(null, 0)

func _ready() -> void:
	for entry in registry:
		print("Registered %s: %s (%s)" % [entry.get_script().get_global_name(), entry.name, entry.id])

func get_item(id: String) -> Item:
	for entry in registry:
		if entry.id == id:
			return entry
	return

func exists(id: String) -> bool:
	for entry in registry:
		if entry.id == id:
			return true
	return false

func stack_of(id: String, count: int) -> ItemStack:
	var stack := ItemStack.new(get_item(id), count)
	return stack
