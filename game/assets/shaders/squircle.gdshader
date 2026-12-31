shader_type canvas_item;
render_mode blend_mix;

// Скругление по SDF: иконки и фото получают честный «сквиркл» без масок-текстур.
uniform float radius : hint_range(0.0, 0.5) = 0.22;
uniform float softness : hint_range(0.0, 0.02) = 0.0035;

void fragment() {
	vec2 p = UV - vec2(0.5);
	vec2 half_box = vec2(0.5) - vec2(radius);
	vec2 q = abs(p) - half_box;
	float dist = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - radius;
	float alpha = 1.0 - smoothstep(-softness, softness, dist);
	vec4 src = texture(TEXTURE, UV);
	COLOR = vec4(src.rgb, src.a * alpha * COLOR.a);
}
