shader_type canvas_item;

uniform float strength : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float luminance = dot(COLOR.rgb, vec3(0.299, 0.587, 0.114));
	vec3 red = vec3(1.0, 0.12, 0.17) * mix(0.50, 1.0, luminance);
	COLOR.rgb = mix(COLOR.rgb, red, strength);
}
