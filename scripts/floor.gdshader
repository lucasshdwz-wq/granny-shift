shader_type spatial;
uniform vec3 c1 : source_color = vec3(0.55, 0.36, 0.22);
uniform vec3 c2 : source_color = vec3(0.66, 0.45, 0.28);
uniform float plank_w = 0.36;
varying vec3 wp;
varying vec3 wn;
float h1(float n) { return fract(sin(n * 12.9898) * 43758.5453); }
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1.0, 0.0)), f.x), mix(h2(i + vec2(0.0, 1.0)), h2(i + vec2(1.0, 1.0)), f.x), f.y);
}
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
		// long streaky wood grain with soft knots, different per plank
		vec2 gp = vec2((wp.x + off) * 1.2, (wp.z + h * 9.0) * 18.0);
		float streak = vnoise(gp) * 0.6 + vnoise(gp * vec2(2.3, 2.1)) * 0.4;
		float rings = sin(wp.z * 90.0 + vnoise(vec2(wp.x * 0.8, row + h * 5.0) * 2.0) * 9.0) * 0.5 + 0.5;
		float grain = (streak - 0.5) * 0.16 + (rings - 0.5) * 0.05;
		float blotch = vnoise(wp.xz * 0.7 + h * 13.0) * 0.12 - 0.06;
		vec3 wood = c * (1.0 + grain + blotch);
		ALBEDO = wood * (0.6 + 0.4 * edge);
		// varnish: smoother on the planks, matte in the gaps
		ROUGHNESS = mix(0.85, 0.32 + h * 0.12 + streak * 0.1, edge);
		SPECULAR = 0.5;
	}
}
