shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque, unshaded, shadows_disabled;
// Agua de la fuente. UV.x da la vuelta y UV.y baja con la corriente; en el espejo del plato UV.y es el radio.
global uniform float noche;
uniform bool plano = false;
uniform float fiesta = 0.;
uniform float ritmo = 1.;
uniform float hilos = 24.;
vec3 arco(float h) { return clamp(abs(mod(h * 6. + vec3(0., 4., 2.), 6.) - 3.) - 1., 0., 1.); }
void fragment() {
	float t = TIME * ritmo;
	vec3 agua = mix(vec3(.42, .80, .93), vec3(.36, .50, .95), noche);
	vec3 espuma = mix(vec3(1.), vec3(.80, .92, 1.), noche);
	float a;
	float f;
	if (plano) {
		float onda = sin(UV.y * 34. - t * 5. + sin(UV.x * 25.13) * .8);
		f = smoothstep(.72, 1., onda) * .5;
		f += smoothstep(.5, 1., sin(UV.x * 62.8 + t * 1.3) * sin(UV.y * 19. - t * 2.1)) * .4;
		f += smoothstep(.93, 1., UV.y) * .7;
		a = .84;
	} else {
		float hilo = sin(UV.x * 6.2832 * hilos + sin(UV.y * 7. - t * 6.) * 1.2);
		float corre = sin(UV.y * 16. - t * 11. + sin(UV.x * 62.8) * 2.4);
		f = smoothstep(.1, 1., hilo * .5 + corre * .6) + smoothstep(.86, 1., UV.y) * .8;
		a = .46 + .4 * f;
	}
	agua = mix(agua, mix(vec3(1.), arco(fract(UV.x * 2. + t * .15)), .62), fiesta);
	ALBEDO = mix(agua, espuma, clamp(f, 0., 1.)) * mix(1., .92, noche);
	ALPHA = clamp(a, 0., .95);
}
