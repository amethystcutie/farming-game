@tool
extends TileMapLayer

@export var always_update := false
@export var textures: Array[Texture2D]
@export_tool_button("Update Shader", "Shader") var btn_update_shader = update_shader
@export_tool_button("Build Texture Array", "Texture2DArray") var btn_build_textures = build_texture_array

func _ready() -> void:
	update_shader()
	build_texture_array()

func _process(_delta: float) -> void:
	if always_update:
		update_shader()

func update_shader() -> void:
	var rect = get_used_rect()
	var image = Image.create(rect.size.x, rect.size.y, false, Image.FORMAT_R8)
	
	for x in range(rect.size.x):
		for y in range(rect.size.y):
			var coords = Vector2i(x + rect.position.x, y + rect.position.y)
			var tile_data = get_cell_tile_data(coords)
			
			if tile_data:
				var id = get_cell_source_id(coords)
				image.set_pixel(x, y, Color(id / 255.0, 0, 0, 1))
			else:
				image.set_pixel(x, y, Color.RED)
				
	material.set_shader_parameter("tile_data", ImageTexture.create_from_image(image))
	
	image.save_png("res://map.png")
	
	material.set_shader_parameter("map_size", Vector2(rect.size))
	material.set_shader_parameter("map_origin", Vector2(rect.position))
	
func build_texture_array() -> void:
	var images: Array[Image] = []
	for tex in textures:
		var image := tex.get_image()
		if image.is_compressed():
			image.decompress()
		image.convert(Image.FORMAT_RGBA8)
		image.clear_mipmaps()
		images.append(image)
	
	var texture_array = Texture2DArray.new()
	var error := texture_array.create_from_images(images)
	if error != OK:
		push_error("failed to make textures array: %s" % error)
		return
		
	ResourceSaver.save(texture_array, "res://resources/terrain_texture_array.res")
	material.set_shader_parameter("textures", texture_array)

	

func _update_cells(_coords: Array[Vector2i], _forced_cleanup: bool) -> void:
	update_shader()
