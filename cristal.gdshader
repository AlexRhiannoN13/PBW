shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_never, shadows_disabled;
// Vidrio de todo el mundo. De cerca se ve el interior. De lejos refleja el cielo, y de noche queda encendido.
global uniform float noche;
global uniform vec4 reflejo : source_color;
uniform float nivel = 1.0;
void fragment() {
	float lejos = smoothstep(17.0, 38.0, length(VERTEX));
	float borde = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 3.0);
	ALBEDO = mix(COLOR.rgb, reflejo.rgb, max(lejos, borde * .6));
	EMISSION = vec3(1.0, .74, .38) * noche * lejos * .85;
	ALPHA = clamp(COLOR.a + borde * .3 + lejos * mix(.3, .6, noche), 0.0, .92) * nivel;
	ROUGHNESS = .12;
	SPECULAR = .6;
}
