extends RefCounted
# Luces de verdad de toda la ciudad. Cada farol, porche o lámpara anota un punto.
# Unas pocas luces reales van siempre a los puntos más cercanos a Mora: sumar otro local no pesa en el teléfono.
const CUPO=[3,6,7,8]
var g
var puntos=[]
var reales=[]
var apagado={}
var focos={}
var noche=-1.
var adentro=false
var prendida
var apagada
var charcos
var charco_mat
const Viviendas=preload("res://viviendas.gd")
var oscuro_mat
func oscuro():
	if oscuro_mat==null:
		oscuro_mat=Viviendas.cristal().duplicate()
		oscuro_mat.set_shader_parameter("prendido",0.)
	return oscuro_mat
# De 0 (día) a 1 (noche), con amanecer y atardecer graduales.
static func oscuridad(h):return maxf(1.-smoothstep(5.6,7.3,h),smoothstep(17.6,19.3,h))
func punto(pos,lugar="",fuerza=1.,alcance=7.,color="ffdc9c"):
	puntos.append({"pos":pos,"lugar":lugar,"fuerza":fuerza,"alcance":alcance,"color":Color(color)})
func build(game):
	g=game
	prendida=StandardMaterial3D.new()
	prendida.albedo_color=Color("fff3cf")
	prendida.emission_enabled=true
	prendida.emission=Color("ffdf9a")
	prendida.emission_energy_multiplier=.9
	apagada=StandardMaterial3D.new()
	apagada.albedo_color=Color("d9d2dc")
	for p in g.calles.faroles:punto(p+Vector3(0,2.6,0),"",1.25,8.5)
	for l in g.city.locales:local(l)
	for i in CUPO.max():
		var n=OmniLight3D.new()
		g.city.add_child(n)
		n.shadow_enabled=false
		n.light_energy=0.
		n.omni_attenuation=1.15
		n.light_specular=.25
		n.hide()
		reales.append({"n":n,"p":null,"e":0.})
	piso()
# Lámparas colgantes, llave de luz junto a la puerta y farol del porche.
func local(l):
	var c=g.city
	var k=l.nombre
	focos[k]=[]
	var lamps=[]
	match l.tipo:
		"casa":
			for x in ([-3.,3.] if l.ancho>8. else [0.]):lamps.append(Vector3(x,0,0.))
		"Súper":
			for x in [-8.,0.,8.]:
				for z in [-10.,-3.5,3.,9.5]:lamps.append(Vector3(x,0,z))
		_:
			for z in [-2.7,2.7]:
				for x in [-3.2,0.]:lamps.append(Vector3(x,0,z))
	for p in lamps:
		# Cuelga del techo: cuando el techo se abre para ver a Mora, la lámpara también.
		var n=c.node(l.techo,p.x,0,p.z)
		var bulb
		if l.tipo=="Súper":
			for s in [-1,1]:c.b(n,s*1.1,3.62,0,.035,.62,.035,"8a8496")
			c.b(n,0,3.3,0,2.9,.12,.46,"f4f1f8")
			bulb=c.b(n,0,3.22,0,2.7,.07,.3,"fff3cf")
		else:
			c.b(n,0,3.45,0,.035,1.,.035,"75495b")
			var shade=MeshInstance3D.new()
			shade.mesh=CylinderMesh.new()
			shade.mesh.top_radius=.1
			shade.mesh.bottom_radius=.36
			shade.mesh.height=.32
			shade.mesh.radial_segments=18
			shade.material_override=g.home.paint({"casa":"ff9d6b","Heladería":"ff8fc4","Veterinaria":"8a5fd0","Café":"c96f4a"}[l.tipo])
			n.add_child(shade)
			shade.position.y=2.95
			bulb=c.e(n,0,2.8,0,.34,.28,.34,"fff3cf")
		bulb.material_override=prendida
		bulb.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		focos[k].append(bulb)
		punto(l.base.to_global(p+Vector3(0,2.55,0)),k,1. if l.tipo!="Súper" else 1.15,7. if l.tipo!="Súper" else 8.5,"fff0cf" if l.tipo=="Súper" else "ffd9a0")
	punto(l.frente.to_global(Vector3(0,2.5,1.5)),"",.7,5.5,"ffcf8a")
	# La llave: una estrella grande que se toca.
	var at=l.frente.to_global(Vector3(l.vano+.14,0,-.16))
	var key="Luz de "+k
	var sw=g.home.group(key,at,.0,.0)
	sw.global_rotation.y=l.frente.global_rotation.y+PI
	c.b(sw,0,1.3,0,.34,.42,.05,"fff6ee")
	var star=c.e(sw,0,1.3,.04,.2,.2,.07,"ffd257")
	star.material_override=prendida
	focos[k].append(star)
	c.sections[key]=l.frente.to_global(Vector3(l.vano*.55,.055,-.95))
func use(key):
	if not key.begins_with("Luz de "):return false
	var k=key.trim_prefix("Luz de ")
	if not focos.has(k):return false
	tocar(k)
	return true
func tocar(k):
	if apagado.has(k):apagado.erase(k)
	else:apagado[k]=true
	for n in focos[k]:n.material_override=apagada if apagado.has(k) else prendida
	# Desde la calle también se nota: sus vidrios dejan de brillar.
	for l in g.city.locales:
		if l.nombre!=k:continue
		for n in vidrios(l):n.material_override=oscuro() if apagado.has(k) else Viviendas.cristal()
	g.sound.play("madera")
# Cada farol deja además su redondel de luz en el piso, aunque esté lejos.
func piso():
	var tex=GradientTexture2D.new()
	tex.gradient=Gradient.new()
	tex.gradient.offsets=PackedFloat32Array([0.,.45,1.])
	tex.gradient.colors=PackedColorArray([Color(1,1,1,.75),Color(1,1,1,.28),Color(1,1,1,0)])
	tex.fill=GradientTexture2D.FILL_RADIAL
	tex.fill_from=Vector2(.5,.5)
	tex.fill_to=Vector2(1.,.5)
	tex.width=64
	tex.height=64
	charco_mat=StandardMaterial3D.new()
	charco_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	charco_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	charco_mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	charco_mat.albedo_texture=tex
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=PlaneMesh.new()
	mm.mesh.size=Vector2(6.4,6.4)
	mm.instance_count=g.calles.faroles.size()
	for i in mm.instance_count:mm.set_instance_transform(i,Transform3D(Basis(),g.calles.faroles[i]+Vector3(0,.075,0)))
	charcos=MultiMeshInstance3D.new()
	charcos.multimesh=mm
	charcos.material_override=charco_mat
	charcos.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.city.add_child(charcos)
# Los vidrios que pertenecen a un local, por el lugar que ocupan.
func vidrios(l):
	return g.city.find_children("*","MeshInstance3D",true,false).filter(func(n):
		if n.material_override!=Viviendas.cristal() and n.material_override!=oscuro():return false
		var q=l.base.to_local(n.global_transform*n.get_aabb().get_center())
		return absf(q.x)<l.ancho*.5+.8 and absf(q.z)<l.hondo*.5+.8)
# En qué local está parada Mora.
func lugar(p):
	for l in g.city.locales:
		var q=l.base.to_local(p)
		if absf(q.x)<l.ancho*.5 and absf(q.z)<l.hondo*.5:return l.nombre
	return ""
func fuerza(p):
	if p.lugar=="":return p.fuerza*noche
	if apagado.has(p.lugar):return 0.
	# De día la lámpara acompaña; de madrugada en las casas queda el velador.
	var e=lerpf(.1 if adentro else .32,1.,noche)
	if focos[p.lugar].size()<4 and (g.hour>22.5 or g.hour<6.):e=.45
	return p.fuerza*e
func tick(dt):
	var now=snappedf(oscuridad(g.hour),.01)
	if now!=noche:
		noche=now
		RenderingServer.global_shader_parameter_set("noche",noche)
		charco_mat.albedo_color=Color(1.,.78,.42,.34*noche)
		charcos.visible=noche>.01
	var p=g.mora.position
	adentro=g.city.indoors(p)
	var here=lugar(p) if not g.house.upper else ""
	g.home.interior=move_toward(g.home.interior,1. if here!="" and not apagado.has(here) else 0.,dt*2.2)
	var cupo=CUPO[g.quality]
	var list=[]
	if not g.house.upper and p.z>-14.:
		for q in puntos:
			var d=q.pos.distance_squared_to(p)
			if d<900. and (p.z>12. or q.lugar=="") and fuerza(q)>.01:list.append([d,q])
		list.sort_custom(func(a,b):return a[0]<b[0])
	# Las últimas del cupo entran y salen de a poco: nunca se ve un salto.
	var edge=sqrt(list[cupo][0]) if list.size()>cupo else 30.
	var want={}
	for i in mini(cupo,list.size()):want[list[i][1]]=clampf((edge-sqrt(list[i][0]))/2.5,0.,1.)
	for r in reales:
		if r.p!=null and not want.has(r.p):
			r.e=move_toward(r.e,0.,dt*3.)
			if r.e<=0.:r.p=null
	for q in want:
		if reales.any(func(r):return r.p==q):continue
		for r in reales:
			if r.p==null:
				r.p=q
				r.n.position=q.pos
				r.n.light_color=q.color
				r.n.omni_range=q.alcance
				break
	for r in reales:
		if r.p!=null and want.has(r.p):r.e=move_toward(r.e,fuerza(r.p)*want[r.p],dt*3.)
		r.n.light_energy=r.e
		r.n.visible=r.e>.005
