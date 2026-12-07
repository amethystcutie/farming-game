class_name Tool
extends Item

enum type {
	WATERING_CAN,
	SHOVEL,
	GUN
}

func get_max_stack() -> int:
	return 1
