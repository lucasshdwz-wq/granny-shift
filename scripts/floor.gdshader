shader_type spatial;
uniform vec3 c1 : source_color = vec3(0.55, 0.36, 0.22);
uniform vec3 c2 : source_color = vec3(0.66, 0.45, 0.28);
uniform float plank_w = 0.36;
varying vec3 wp;
varying vec3 wn;
float h1(float n) { return fract(sin(n * 12.9898) * 43758.5453); }
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}
void fragment() {
	if (wn.y < 0.5) {
		ALBEDO = c1 * 0.45;
		ROUGHNESS = 0.8;
	} else {
		float row = floor(wp.z / plank_w);
		float off = h1(row) * 3.0;
		float seg = floor((wp.x + off) / 2.2);
		float h = h1(row * 7.31 + seg * 3.17);
		vec3 c = mix(c1, c2, h);
		float fz = fract(wp.z / plank_w);
		float fx = fract((wp.x + off) / 2.2);
		float edge = smoothstep(0.0, 0.035, fz) * smoothstep(1.0, 0.965, fz) * smoothstep(0.0, 0.008, fx) * smoothstep(1.0, 0.992, fx);
		float grain = sin(wp.x * 23.0 + sin(wp.x * 3.0 + h * 20.0) * 2.0 + h * 40.0) * 0.035;
		ALBEDO = c * (0.62 + 0.38 * edge) + grain;
		ROUGHNESS = 0.45 + h * 0.2;
		SPECULAR = 0.4;
	}
}
