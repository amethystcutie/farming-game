shader_type canvas_item;

uniform sampler2DArray textures : filter_nearest, repeat_enable;
uniform sampler2D tile_data : hint_default_black, filter_nearest;
uniform vec2 map_size;
uniform vec2 map_origin;
varying highp vec2 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 p = floor(world_position);
	
	ivec2 cell = ivec2(floor(world_position / 16.0)) - ivec2(map_origin);
	cell = clamp(cell, ivec2(0), ivec2(map_size) - 1);
	
	int tile_id = int(round(texelFetch(tile_data, cell, 0).r * 255.0));

	ivec2 px = ivec2(mod(p, 64.0));
	
	COLOR = texelFetch(textures, ivec3(px, tile_id), 0);
	//COLOR = vec4(vec3(float(tile_id) / 2.0), 1.0);
}
