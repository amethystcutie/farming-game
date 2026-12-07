#define FLT_MAX 3.402823466e+38

shader_type canvas_item;
render_mode unshaded;

// Annoyingly, since this is set at compile, it seems you need to manually
// set this array size to match the number of colors in your array. Otherwise
// it will disregard the 'extra' colors
uniform vec4[64] colors : source_color;

uniform float pixel_size = 1.0;

uniform float brightness : hint_range(-1.0, 1.0) = 0.0;
uniform float contrast : hint_range(0.0, 2.0) = 1.0;
uniform float saturation : hint_range(0.0, 2.0) = 1.0;
uniform vec4 tint : source_color = vec4(1.0);

uniform bool outline_enabled = true;
uniform int outline_index : hint_range(0, 63) = 0;
uniform float offset: hint_range(0.0, 10.0);

varying vec2 world_pos;
varying vec2 sprite_scale;

// RGB to LAB implementation from
// https://github.com/sv3/gift/blob/master/RGB2Lab.glsl
vec3 rgb_to_lab(vec4 rgb){
	float R = rgb.x;
	float G = rgb.y;
	float B = rgb.z;
	// threshold
	float T = 0.008856;

	float X = R * 0.412453 + G * 0.357580 + B * 0.180423;
	float Y = R * 0.212671 + G * 0.715160 + B * 0.072169;
	float Z = R * 0.019334 + G * 0.119193 + B * 0.950227;

	// Normalize for D65 white point
	X = X / 0.950456;
	Y = Y;
	Z = Z / 1.088754;

	bool XT, YT, ZT;
	XT = false; YT=false; ZT=false;
	if(X > T) XT = true;
	if(Y > T) YT = true;
	if(Z > T) ZT = true;

	float Y3 = pow(Y,1.0/3.0);
	float fX, fY, fZ;
	if(XT){ fX = pow(X, 1.0/3.0);} else{ fX = 7.787 * X + 16.0/116.0; }
	if(YT){ fY = Y3; } else{ fY = 7.787 * Y + 16.0/116.0 ; }
	if(ZT){ fZ = pow(Z,1.0/3.0); } else{ fZ = 7.787 * Z + 16.0/116.0; }

	float L; if(YT){ L = (116.0 * Y3) - 16.0; }else { L = 903.3 * Y; }
	float a = 500.0 * ( fX - fY );
	float b = 200.0 * ( fY - fZ );

	return vec3(L,a,b);
}

void vertex() {
	sprite_scale = vec2(length(MODEL_MATRIX[0].xy), length(MODEL_MATRIX[1].xy));
	vec2 margin = max(round(pixel_size / sprite_scale), vec2(1.0)) + 1.0;
	vec2 dir = sign(UV - 0.5);
	VERTEX += dir * margin;
	UV += dir * margin * TEXTURE_PIXEL_SIZE;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

float alpha_at(sampler2D tex, vec2 p) {
	vec2 inside = step(vec2(0.0), p) * step(p, vec2(1.0));
	return texture(tex, p).a * inside.x * inside.y;
}

void fragment() {
	vec2 snapped = (floor(world_pos / pixel_size) + 0.5) * pixel_size;
	vec2 grid_uv = UV + (snapped - world_pos) / sprite_scale * TEXTURE_PIXEL_SIZE;
	grid_uv = (floor(grid_uv / TEXTURE_PIXEL_SIZE) + 0.5) * TEXTURE_PIXEL_SIZE;
		
	vec2 uv = grid_uv;
	//uv = clamp(grid_uv, TEXTURE_PIXEL_SIZE * 0.5, vec2(1.0) - TEXTURE_PIXEL_SIZE * 0.5);
	
	vec2 halfpixel = TEXTURE_PIXEL_SIZE / 2.0;
	vec4 sum = texture(TEXTURE, uv + vec2(-halfpixel.x * 2.0, 0.0) * offset);
	sum += texture(TEXTURE, uv + vec2(-halfpixel.x, halfpixel.y) * offset) * 2.0;
	sum += texture(TEXTURE, uv + vec2(0.0, halfpixel.y * 2.0) * offset);
	sum += texture(TEXTURE, uv + vec2(halfpixel.x, halfpixel.y) * offset) * 2.0;
	sum += texture(TEXTURE, uv + vec2(halfpixel.x * 2.0, 0.0) * offset);
	sum += texture(TEXTURE, uv + vec2(halfpixel.x, -halfpixel.y) * offset) * 2.0;
	sum += texture(TEXTURE, uv + vec2(0.0, -halfpixel.y * 2.0) * offset);
	sum += texture(TEXTURE, uv + vec2(-halfpixel.x, -halfpixel.y) * offset) * 2.0;
	
	vec4 color = sum / 12.0;
	vec2 in_bounds = step(vec2(0.0), grid_uv) * step(grid_uv, vec2(1.0));
	color.a *= in_bounds.x * in_bounds.y;
	
	vec3 rgb = color.rgb;
	rgb += brightness;
	rgb = (rgb - 0.5) * contrast + 0.5;
	float grey = dot(rgb, vec3(0.3, 0.6, 0.1));
	rgb = mix(vec3(grey), rgb, saturation);
	rgb *= tint.rgb;
	color.rgb = clamp(rgb, 0.0, 1.0);
	
	vec3 lab = rgb_to_lab(color);
	float min_dist = FLT_MAX;
	int best = 0;
	for (int i = 0; i < colors.length(); i++) {
		float dist = distance(lab, rgb_to_lab(colors[i]));
		if (dist < min_dist) {
			min_dist = dist;
			best = i;
		}
	}

	vec2 pixel_step = max(round(pixel_size / sprite_scale), vec2(1.0)) * TEXTURE_PIXEL_SIZE;
	float n = alpha_at(TEXTURE, grid_uv + vec2(pixel_step.x, 0.0));
	n += alpha_at(TEXTURE, grid_uv - vec2(pixel_step.x, 0.0));
	n += alpha_at(TEXTURE, grid_uv + vec2(0.0, pixel_step.y));
	n += alpha_at(TEXTURE, grid_uv - vec2(0.0, pixel_step.y));

	float inside = step(0.5, color.a);
	float edge = step(0.5, n) * (1.0 - inside) * float(outline_enabled);

	int oi = clamp(outline_index, 0, colors.length() - 1);
	COLOR = vec4(mix(colors[best].rgb, colors[oi].rgb, edge), max(inside, edge));
}
