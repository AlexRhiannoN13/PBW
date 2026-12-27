shader_type sky;
// Cielo completo: degradé por hora, sol, luna con fases, estrellas, nubes, cerros y arcoíris.
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform vec3 alto : source_color;
uniform vec3 medio : source_color;
uniform vec3 bajo : source_color;
uniform vec3 nube_luz : source_color;
uniform vec3 nube_sombra : source_color;
uniform vec3 cerro : source_color;
uniform vec3 campo : source_color;
uniform vec3 sol_color : source_color;
uniform vec3 sol_dir;
uniform vec3 luna_dir;
uniform float fase = .5;
uniform float estrellas = 0.0;
uniform float cubierto = 0.0;
uniform float arcoiris = 0.0;
uniform float viento = 0.0;

float azar(vec3 p) {
	p = fract(p * vec3(.1031, .1030, .0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}
float densidad(vec2 p) {
	float grande = texture(ruido, p + vec2(viento, viento * .3)).r;
	float chico = texture(ruido, p * 3.1 + vec2(viento * 1.8, 0.0)).g;
	return grande * .8 + chico * .2;
}
vec3 campo_de_estrellas(vec3 d, float escala, float corte, float grosor, float reloj) {
	vec3 q = d * escala;
	vec3 celda = floor(q);
	float n = azar(celda);
	if (n < corte) { return vec3(0.0); }
	vec3 centro = celda + .3 + .4 * vec3(azar(celda + 7.0), azar(celda + 13.0), azar(celda + 29.0));
	float lejos = length(cross(q - centro, d));
	float brillo = (n - corte) / (1.0 - corte);
	float titila = .72 + .28 * sin(reloj * (1.5 + 3.0 * brillo) + n * 90.0);
	float punto = (1.0 - smoothstep(0.0, grosor * (.5 + brillo), lejos));
	return mix(vec3(.75, .84, 1.0), vec3(1.0, .9, .72), azar(celda + 3.0)) * punto * titila * (.45 + brillo);
}
void sky() {
	vec3 d = EYEDIR;
	float h = d.y;
	float arriba = max(h, 0.0);
	vec3 c = mix(bajo, medio, smoothstep(0.0, .2, arriba));
	c = mix(c, alto, smoothstep(.12, .75, arriba));
	// El lado del sol se tiñe al amanecer y al atardecer.
	float al_sol = max(dot(d, sol_dir), 0.0);
	float ras = 1.0 - smoothstep(.05, .5, abs(sol_dir.y));
	float hay_sol = smoothstep(-.12, .03, sol_dir.y);
	c = mix(c, sol_color, ras * smoothstep(-.3, .0, sol_dir.y) * pow(al_sol, 3.0) * (1.0 - smoothstep(0.0, .55, arriba)) * .75);
	float libre = 1.0 - cubierto * .92;
	if (estrellas > .01 && h > 0.0) {
		float visible = estrellas * libre * smoothstep(.02, .22, h);
		vec3 e = campo_de_estrellas(d, 42.0, .78, .11, TIME) + campo_de_estrellas(d, 90.0, .72, .13, TIME) * .7;
		// Vía láctea.
		float eje = dot(d, normalize(vec3(.55, .42, -.72))) * 4.2;
		float banda = exp(-eje * eje);
		float polvo = texture(ruido, d.xz * .9 + d.y * .4).b;
		c += (vec3(.34, .3, .62) * banda * (.25 + polvo * .75) * .55 + campo_de_estrellas(d, 150.0, .55, .16, TIME) * banda * .6) * visible;
		c += e * visible;
		// Una estrella fugaz cada tanto.
		float turno = floor(TIME / 11.0);
		float u = fract(TIME / 11.0) * 11.0;
		if (u < .9) {
			vec3 desde = normalize(vec3(azar(vec3(turno, 1.0, 2.0)) - .5, .55, azar(vec3(turno, 5.0, 3.0)) - .5));
			vec3 rumbo = normalize(cross(desde, vec3(.3, .2, azar(vec3(turno)) - .5)));
			vec3 cabeza = normalize(desde + rumbo * u * .7);
			vec3 r = d - cabeza;
			float atras = -dot(r, rumbo);
			float ancho = length(r + rumbo * atras);
			c += vec3(1.0, .96, .85) * (1.0 - smoothstep(0.0, .006, ancho)) * (1.0 - smoothstep(0.0, .28, atras)) * step(-.003, atras) * visible * (1.0 - u / .9);
		}
	}
	// Luna con relieve, manchas y fase.
	float ml = dot(d, luna_dir);
	if (luna_dir.y > -.1 && ml > .9) {
		vec3 lx = normalize(cross(vec3(0.0, 1.0, 0.0), luna_dir));
		vec3 ly = cross(luna_dir, lx);
		vec2 q = vec2(dot(d, lx), dot(d, ly)) / .062;
		float r = length(q);
		float ver = estrellas * libre;
		c += vec3(.55, .62, 1.0) * exp(-r * .85) * .42 * ver;
		float disco = 1.0 - smoothstep(.97, 1.02, r);
		if (disco > 0.0) {
			float z = sqrt(max(0.0, 1.0 - r * r));
			vec3 n = vec3(q, z);
			float mar = smoothstep(.42, .68, texture(ruido, q * .16 + .3).b);
			float pozos = 0.0;
			for (int i = 0; i < 7; i++) {
				float f = float(i);
				vec2 o = vec2(sin(f * 2.4), cos(f * 2.4)) * (.2 + .1 * f);
				float t = .09 + .05 * fract(f * .618);
				float k = length(q - o) / t;
				pozos += (1.0 - smoothstep(.7, 1.0, k)) * .12 - (1.0 - smoothstep(0.0, .22, abs(k - 1.05))) * .07;
			}
			vec3 piel = mix(vec3(1.0, .97, .86), vec3(.8, .78, .82), mar * .75) - pozos;
			float ang = (fase - .5) * 6.2832;
			float luz = smoothstep(-.12, .22, dot(n, vec3(sin(ang), 0.0, cos(ang))));
			c = mix(c, piel * mix(.2, 1.0, luz), disco * ver);
		}
	}
	// Sol con halo.
	float grado = acos(clamp(dot(d, sol_dir), -1.0, 1.0));
	c += sol_color * (exp(-grado * 9.0) * .5 + exp(-grado * 2.6) * .16) * hay_sol * libre;
	c = mix(c, vec3(1.0, .97, .84), (1.0 - smoothstep(.054, .062, grado)) * hay_sol * libre);
	// Nubes: masas redondeadas, iluminadas del lado del sol o de la luna.
	if (h > .015) {
		vec2 p = d.xz / (h + .3) * .15;
		vec3 foco = sol_dir.y > -.08 ? sol_dir : luna_dir;
		float a = densidad(p);
		float b = densidad(p + normalize(foco.xz + .001) * .016);
		float umbral = mix(.55, .26, cubierto);
		float masa = smoothstep(umbral, umbral + .09, a) * smoothstep(.015, .13, h);
		float luz = clamp(.62 + (a - b) * 5.0 - (a - umbral) * .9, 0.0, 1.0);
		vec3 n = mix(nube_sombra, nube_luz, luz);
		n += sol_color * pow(al_sol, 6.0) * hay_sol * (1.0 - masa * .6) * .45 * libre;
		c = mix(c, n, masa * mix(.93, 1.0, cubierto));
		// Velo alto y fino.
		float velo = smoothstep(.5, .85, texture(ruido, d.xz / (h + .3) * vec2(.06, .16) + viento * .4).b);
		c = mix(c, nube_luz, velo * .2 * (1.0 - masa) * smoothstep(.1, .3, h));
	}
	// Arcoíris del lado opuesto al sol.
	if (arcoiris > .01 && h > 0.0) {
		float a = (acos(clamp(dot(d, normalize(vec3(-sol_dir.x, .02, -sol_dir.z))), -1.0, 1.0)) - .62) / .075;
		if (a > 0.0 && a < 1.0) {
			vec3 tono = clamp(abs(fract(vec3(.8) - a * .8 + vec3(0.0, .667, .333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
			c = mix(c, tono, .5 * arcoiris * sin(a * 3.1416));
		}
	}
	// Cerros en dos planos y campo hasta el horizonte.
	float az = atan(d.x, d.z) / 6.2832;
	float lomas = .03 + .055 * texture(ruido, vec2(az * 2.0, .21)).r + .012 * texture(ruido, vec2(az * 9.0, .4)).r;
	float cerca = .008 + .036 * texture(ruido, vec2(az * 3.0, .63)).r + .006 * texture(ruido, vec2(az * 24.0, .7)).g;
	c = mix(c, mix(bajo, cerro, .5), 1.0 - smoothstep(lomas - .002, lomas + .002, h));
	c = mix(c, mix(bajo, cerro, .85), 1.0 - smoothstep(cerca - .002, cerca + .002, h));
	c = mix(c, mix(campo, bajo, exp(min(h, 0.0) * 14.0) * .55), 1.0 - smoothstep(-.012, .004, h));
	COLOR = c;
}
