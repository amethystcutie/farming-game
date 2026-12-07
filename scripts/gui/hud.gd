extends CanvasLayer

func _ready() -> void:
	var slots := %Inventory/Slots.get_children()
	for slot in slots:
		var index := slots.find(slot)
		print(slot, index)
		slot.pressed.connect(func():
			print(index)
			Inventory.selected_slot = index)

func _process(_delta: float) -> void:
	var slots := %Inventory/Slots.get_children()
	for slot: Button in slots:
		var index := slots.find(slot)
		var stack: ItemStack
		if Inventory.inventory.size() > index:
			stack = Inventory.inventory.get(index)
		else:
			stack = Items.empty
			
		if stack and !stack.is_empty():
			slot.get_node("Label").text = str(stack.count)
			slot.get_node("TextureRect").texture = stack.get_texture()
			slot.tooltip_text = "%s (%d)" % [stack.get_item_name(), stack.count]
		else:
			slot.get_node("Label").text = ""
			slot.get_node("TextureRect").texture = null
			slot.tooltip_text = ""
			
		slot.disabled = index == Inventory.selected_slot
