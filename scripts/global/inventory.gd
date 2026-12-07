extends Node

var inventory: Array[ItemStack] = [
	Items.stack_of("ferret", 20)
]

var selected_slot := 0

func get_selected_item() -> ItemStack:
	if inventory.size() <= selected_slot:
		return Items.empty
	return inventory.get(selected_slot)

func _unhandled_input(event: InputEvent) -> void:
	if event.as_text().to_int() in range(1, 9):
		selected_slot = event.as_text().to_int() - 1
