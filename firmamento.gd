extends RefCounted
# El cielo y la luz que baja de él: una sola paleta por hora para fondo, sol, luna, ambiente y niebla.
const HORAS=[0.,4.8,6.1,7.6,12.,16.4,17.9,18.9,20.2,24.]
const TONOS={
	"alto":["0c1036","141648","4660b4","4ba6ec","2f93ec","3f98e4","4d5cb4","2c2a72","121548","0c1036"],
	"medio":["20245e","3a357c","e59bb0","a4d8f7","86ccf8","a2d2f2","ee9488","9c5596","332e70","20245e"],
	"bajo":["454286","7a5f9e","ffc48c","ffe9cb","dcf2fb","ffeccd","ffb263","f98a62","65508f","454286"],
	"nube_luz":["5a5c9c","7a6aa8","ffd2b8","fffaf0","ffffff","fff8ea","ffc79c","e88f94","6a5fa0","5a5c9c"],
	"nube_sombra":["23265c","3c3878","a87ba8","b9cfe6","c3dcf0","c6cfe2","a4699a","63427e","2a2a64","23265c"],
	"cerro":["1c2550","2a2f64","6d6f9c","7fb9a4","78bd96","86b893","84618e","45396f","202754","1c2550"],
	"campo":["1f3a4e","2c4460","8f9f78","93d082","92cf7c","a0cb7c","a08a6a","4e4a66","24405a","1f3a4e"],
	"sol":["9fb0ff","c0a8e8","ffa56a","ffe0b0","fff0d2","ffe3b4","ff8f4e","ff7a55","b0a0f0","9fb0ff"],
	"ambiente":["b4b6f2","bdb4f0","f8d8e0","fff0ea","f8f8ff","fff4ea","ffdccf","dfbcdc","b9b4f2","b4b6f2"]}
var g
var mat
var lluvia=0.
var arco=0.
var espera=0.
static func color(k,h):
	h=fposmod(h,24.)
	var i=0
	while i<HORAS.size()-2 and h>=HORAS[i+1]:i+=1
	return Color(TONOS[k][i]).lerp(Color(TONOS[k][i+1]),(h-HORAS[i])/(HORAS[i+1]-HORAS[i]))
# El sol sale por un lado, cruza alto y se pone por el otro. La luna hace el mismo camino de noche.
static func arco_de(u):
	var side=lerpf(-1.25,1.25,u)
	var up=sin(PI*u)*.95
	return Vector3(sin(side)*cos(up),sin(up),cos(side)*cos(up)).normalized()
static func sol(h):
	var u=(h-6.)/12.7
	if u>=0. and u<=1.:return arco_de(u)
	var below=minf(absf(h-6.),absf(h-18.7)) if h>5. and h<20. else 1.
	var edge=arco_de(0. if h<12. else 1.)
	return Vector3(edge.x,-minf(1.,below*.24),edge.z).normalized()
static func luna(h):
	var u=fposmod(h-18.6,24.)/11.4
	return arco_de(u) if u<=1. else Vector3(0,-1,0)
func build(game,mood):
	g=game
	mat=ShaderMaterial.new()
	mat.shader=load("res://cielo.gdshader")
	mat.set_shader_parameter("ruido",load("res://arte/cielo/nubes.png"))
	var sky=Sky.new()
	sky.sky_material=mat
	sky.radiance_size=Sky.RADIANCE_SIZE_32
	mood.sky=sky
	mood.background_mode=Environment.BG_SKY
	# La luz ambiente es un color: no hace falta recalcular reflejos del cielo en cada cambio.
	mood.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	mood.fog_enabled=true
	mood.fog_density=.0035
	mood.fog_sky_affect=0.
	return sky
func tick(dt):
	var rain=1. if g.rain else 0.
	if lluvia>.6 and rain==0. and arco<=0. and g.hour>7. and g.hour<18.:arco=60.
	lluvia=move_toward(lluvia,rain,dt*.35)
	arco=maxf(0.,arco-dt)
	espera-=dt
	if espera>0.:return
	espera=.1
	var h=g.hour
	var gray=Color("8d9db4").lerp(Color("23284a"),oscuro(h))
	for k in ["alto","medio","bajo","nube_luz","nube_sombra","cerro","campo"]:
		var c=color(k,h)
		if lluvia>0.:c=c.lerp(gray.lightened({"alto":0.,"medio":.12,"bajo":.25,"nube_luz":.18}.get(k,0.)),lluvia*(.72 if k in ["alto","medio","bajo","nube_luz","nube_sombra"] else .35))
		mat.set_shader_parameter(k,c)
	mat.set_shader_parameter("sol_color",color("sol",h))
	mat.set_shader_parameter("sol_dir",sol(h))
	mat.set_shader_parameter("luna_dir",luna(h))
	mat.set_shader_parameter("fase",.5+fposmod(g.gente.dia,8)/8.-(1. if int(g.gente.dia)%8>4 else 0.))
	mat.set_shader_parameter("estrellas",oscuro(h))
	mat.set_shader_parameter("cubierto",lluvia)
	mat.set_shader_parameter("arcoiris",minf(1.,arco/6.)*(1.-lluvia))
	mat.set_shader_parameter("viento",fposmod(g.time*.0011,1.))
	g.home.mood.fog_light_color=color("bajo",h).lerp(gray.lightened(.2),lluvia*.7)
	RenderingServer.global_shader_parameter_set("reflejo",color("medio",h).lerp(gray,lluvia*.6))
static func oscuro(h):return maxf(1.-smoothstep(4.8,6.4,h),smoothstep(18.4,20.,h))
