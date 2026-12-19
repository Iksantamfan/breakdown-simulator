shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec2 dimensions;
uniform float radius = 19.0;
uniform bool black = false;
uniform bool backdrop = false;

void fragment() {
	vec2 p = (UV - 0.5) * dimensions;
	vec2 q = abs(p) - dimensions * 0.5 + radius;
	float d = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - radius;
	vec3 blurred = textureLod(scene, SCREEN_UV, backdrop ? 4.3 : 3.6).rgb;
	float luma = dot(blurred, vec3(0.2126, 0.7152, 0.0722));
	vec3 frost = mix(vec3(luma), blurred, 0.72);
	vec3 tint = black ? vec3(0.030,0.072,0.066) : vec3(0.085,0.155,0.145);
	vec3 glass = tint + frost * (black ? 0.137 : 0.184);
	glass += 0.069 * pow(1.0-UV.y, 3.0) - 0.027 * UV.y;
	float edge = 1.0 - smoothstep(0.3, 1.45, abs(d+0.95));
	float sheen = pow(abs(UV.y*2.0-1.0), 14.0);
	float shine = 0.16 + 0.29*sheen + 0.42*pow(0.5+0.5*cos(UV.x*13.0-UV.y*4.0), 5.0);
	glass = mix(glass, vec3(0.80,0.97,0.89), edge*shine);
	COLOR = backdrop ? vec4(frost*0.28+0.025,1.0) : vec4(glass,1.0-smoothstep(-1.0,0.0,d));
}
