shader_type canvas_item;

varying float rope_distance;

void vertex() {
	rope_distance = VERTEX.y;
}

void fragment() {
	float tile_height = 1.0 / TEXTURE_PIXEL_SIZE.y;
	COLOR = texture(TEXTURE, vec2(UV.y, rope_distance / tile_height));
}
