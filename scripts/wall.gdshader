shader_type spatial;
uniform vec3 paper_a : source_color = vec3(0.42, 0.55, 0.5);
uniform vec3 paper_b : source_color = vec3(0.47, 0.6, 0.55);
uniform vec3 panel : source_color = vec3(0.86, 0.8, 0.68);
uniform vec3 cap : source_color = vec3(0.93, 0.88, 0.78);
uniform float panel_h = 0.95;
varying vec3 wp;
varying vec3 wn;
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
	if (wn.y > 0.5) {
		ALBEDO = cap;
		ROUGHNESS = 0.9;
	} else {
		float u = abs(wn.x) > 0.5 ? wp.z : wp.x;
		vec3 c;
		float rough = 0.85;
		if (wp.y < panel_h) {
			float g = fract(u / 0.6);
			float groove = smoothstep(0.0, 0.03, g) * smoothstep(1.0, 0.97, g);
			// inset panel frame + painted wood grain
			float fy = (wp.y - 0.14) / (panel_h - 0.2);
			float inset = smoothstep(0.08, 0.11, g) * smoothstep(0.92, 0.89, g) * smoothstep(0.1, 0.16, fy) * smoothstep(0.9, 0.84, fy);
			float paint = vnoise(vec2(u * 3.0, wp.y * 40.0)) * 0.05;
			c = panel * (0.82 + 0.18 * groove) * (0.93 + 0.07 * inset + paint);
			if (wp.y < 0.14) c = panel * 0.7;
			if (abs(wp.y - panel_h) < 0.035) c = panel * 1.08;
			rough = 0.55;
		} else {
			float s = fract(u * 1.1);
			c = mix(paper_a, paper_b, smoothstep(0.35, 0.5, s) * smoothstep(1.0, 0.85, s));
			vec2 d = vec2(fract(u * 2.2) - 0.5, fract(wp.y * 2.2 + floor(u * 2.2) * 0.5) - 0.5);
			c = mix(c, paper_b * 1.15, smoothstep(0.12, 0.08, length(d)) * 0.5);
			// paper fibre and a soft aged tint
			float fib = vnoise(vec2(u, wp.y) * 60.0) * 0.5 + vnoise(vec2(u, wp.y) * 9.0) * 0.5;
			c *= 0.94 + fib * 0.1;
			c *= 0.97 + vnoise(vec2(u, wp.y) * 0.8) * 0.06;
		}
		// soft shadow just above the skirting and under the panel cap
		c *= 1.0 - 0.18 * smoothstep(0.32, 0.14, wp.y) * step(0.14, wp.y);
		c *= 1.0 - 0.12 * smoothstep(panel_h + 0.15, panel_h + 0.035, wp.y) * step(panel_h + 0.035, wp.y);
		ALBEDO = c;
		ROUGHNESS = rough;
	}
}
