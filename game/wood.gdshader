shader_type spatial;
uniform vec3 oak : source_color = vec3(0.59, 0.34, 0.18);
varying vec3 local_pos;
void vertex() {
	local_pos = VERTEX;
}
void fragment() {
	vec2 p = local_pos.xz * 4.2;
	float grain = p.y * 94.0 + sin(p.x * 2.0 + p.y * 7.0) + sin(p.y * 27.0);
	float pattern = sin(grain) * 0.05 + sin(grain * 2.7) * 0.024 + sin(p.y * 31.0) * 0.08;
	ALBEDO = oak * (1.0 + pattern);
	ROUGHNESS = 0.62;
}
