shader_type spatial;
uniform vec3 paper_a : source_color = vec3(0.42, 0.55, 0.5);
uniform vec3 paper_b : source_color = vec3(0.47, 0.6, 0.55);
uniform vec3 panel : source_color = vec3(0.86, 0.8, 0.68);
uniform vec3 cap : source_color = vec3(0.93, 0.88, 0.78);
uniform float panel_h = 0.95;
varying vec3 wp;
varying vec3 wn;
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
		if (wp.y < panel_h) {
			float g = fract(u / 0.6);
			float groove = smoothstep(0.0, 0.03, g) * smoothstep(1.0, 0.97, g);
			c = panel * (0.82 + 0.18 * groove);
			if (wp.y < 0.14) c = panel * 0.7;
			if (abs(wp.y - panel_h) < 0.035) c = panel * 1.08;
		} else {
			float s = fract(u * 1.1);
			c = mix(paper_a, paper_b, smoothstep(0.35, 0.5, s) * smoothstep(1.0, 0.85, s));
			vec2 d = vec2(fract(u * 2.2) - 0.5, fract(wp.y * 2.2 + floor(u * 2.2) * 0.5) - 0.5);
			c = mix(c, paper_b * 1.15, smoothstep(0.12, 0.08, length(d)) * 0.5);
		}
		ALBEDO = c;
		ROUGHNESS = 0.85;
	}
}
