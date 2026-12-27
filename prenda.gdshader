shader_type spatial;
render_mode cull_disabled;
// La posición de reposo viaja en UV y UV2: el borde de la tela queda recto aunque la malla sea gruesa.
uniform vec4 tela : source_color = vec4(1.0);
uniform vec2 alto = vec2(-9.0, 9.0);
uniform vec2 ancho = vec2(-1.0, 9.0);
uniform float frente = -9.0;
void fragment() {
	float x = abs(UV.x);
	if (UV.y < alto.x || UV.y > alto.y || x < ancho.x || x > ancho.y || UV2.x < frente) discard;
	ALBEDO = tela.rgb;
	ROUGHNESS = 0.85;
	SPECULAR = 0.25;
}
