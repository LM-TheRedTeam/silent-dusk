shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene_tex : hint_screen_texture, repeat_disable, filter_nearest;
uniform float strength : hint_range(0.0, 1.0) = 0.72;
void fragment() {
	vec3 original = texture(scene_tex, SCREEN_UV).rgb;
	float lum = dot(original, vec3(0.2126, 0.7152, 0.0722));
	vec3 graded = mix(vec3(lum), original, 0.78);
	float shadows = 1.0 - smoothstep(0.05, 0.57, lum);
	float highlights = smoothstep(0.37, 0.88, lum);
	graded *= mix(vec3(0.82, 1.02, 1.09), vec3(1.08, 0.99, 0.83), highlights);
	graded = mix(graded, graded * 0.89 + vec3(0.008, 0.018, 0.023), shadows * 0.55);
	vec2 p = (SCREEN_UV - 0.5) * vec2(1.15, 0.85);
	graded *= 1.0 - smoothstep(0.26, 0.68, length(p)) * 0.13;
	COLOR = vec4(mix(original, clamp(graded, 0.0, 1.0), strength), 1.0);
}
