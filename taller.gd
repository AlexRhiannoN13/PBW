extends Node3D
const Bounds=preload("res://limites.gd")

var items={}
var blocks=[]
var mat_cache={}
var wall
var finishes={}
func finish_part(part,key):
	if not finishes.has(key):finishes[key]=[]
	finishes[key].append([part,part.material_override])
	return part
var rug
var bulb
var drops=[]
var art
var shade
var sky
var door
var snow
var trim
var panes=[]
var day
var sun
var mood
const Firmamento=preload("res://firmamento.gd")
var wind=[]
var stars=[]
var dresser
var cushion

func paint(hex,rough=0.72):
	var key=str(hex)+str(rough)
	if not mat_cache.has(key):
		var m=StandardMaterial3D.new()
		m.albedo_color=Color(hex)
		m.roughness=rough
		mat_cache[key]=m
	return mat_cache[key]

var sphere=SphereMesh.new()
var cube=BoxMesh.new()
func _init():
	sphere.radial_segments=16
	sphere.rings=8

func shape(parent,p,sz,c,rounding=false):
	var a=MeshInstance3D.new()
	a.mesh=sphere if rounding else cube
	a.scale=sz
	a.position=p
	a.material_override=paint(c)
	parent.add_child(a)
	return a

func pod(parent,x,y,z,w,h,d,c):
	return shape(parent,Vector3(x,y,z),Vector3(w,h,d),c,true)

func box(parent,x,y,z,w,h,d,c):
	return shape(parent,Vector3(x,y,z),Vector3(w,h,d),c)

func register(key,n,p,w=0.0,d=0.0):
	n.position=p
	items[key]=n
	if w>0:
		blocks.append([n,Vector2(w,d)])
	return n

func group(key,p,w=0.0,d=0.0):
	var g=Node3D.new()
	add_child(g)
	return register(key,g,p,w,d)

func original(k):
	var root=load("res://modelos/"+k+".glb").instantiate()
	var n=root.get_child(0)
	root.remove_child(n)
	root.free()
	add_child(n)
	for part in n.find_children("*","MeshInstance3D",true,false):
		var m=StandardMaterial3D.new()
		m.vertex_color_use_as_albedo=true
		m.vertex_color_is_srgb=false
		m.roughness=0.84
		part.material_override=m
	return n

func build():
	var old=original("dormitorio")
	var parts=old.get_children()
	for i in range(1,parts.size()):
		parts[i].reparent(self,false)
	old.free()
	var env=WorldEnvironment.new()
	mood=Environment.new()
	mood.background_mode=Environment.BG_COLOR
	mood.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	mood.ambient_light_color=Color("fff0f2")
	env.environment=mood
	add_child(env)
	sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-52,-32,0)
	sun.shadow_enabled=true
	sun.light_color=Color("ffe6cb")
	sun.directional_shadow_max_distance=32
	sun.shadow_blur=1.6
	add_child(sun)
	box(self,0,-.19,-4.8,12.,.29,16.2,"ad6f61")
	for j in range(-24,16):
		for i in 4:
			var x=-6.+i*3.
			finish_part(box(self,x+1.5,-.034,j*.4-3,2.994,.066,.395,["f2c79e","edbe97","f6d0aa","f2c69e"][(j*7+i*i+j*i)%4]),"Piso")
	wall=Node3D.new()
	add_child(wall)
	wall.position.z=-9.6
	finish_part(box(wall,0,1.95,-3.28,12.,3.94,.15,"f4c2bf"),"Pared")
	for i in 32:
		box(wall,i*.3-4.65,2.42,-3.198,.13,2.84,.012,"ffdad1")
	finish_part(box(wall,0,.5,-3.14,12.,1,.14,"b6dcd1"),"Pared")
	for i in 25:
		box(wall,i*.4-4.8,.51,-3.055,.024,.99,.026,"93bfbc")
	for y in [.09,1.02,3.93]:
		box(wall,0,y,-3.105,12.,.12,.25,"fff0d5")
	parts[1].reparent(wall,false)
	parts[1].scale=Vector3(1.72,1.26,1)
	parts[1].position=Vector3(0,.13,-.89)
	parts[2].reparent(wall,false)
	register("Ventana",parts[2],Vector3(0,2.28,-3.02)).scale=Vector3(1.5,1.46,1)
	for i in 48:
		drops.append(box(wall,0,0,-2.78,.012,.11,.016,"ccedff"))
	register("Cama",parts[3],Vector3(-3.47,0,-11.14),2,2.5).scale=Vector3.ONE*1.16
	register("Cajón",parts[4],Vector3(-1.84,0,-11.92),.87,.85)
	register("Luz",parts[5],Vector3(-1.84,.75,-11.92))
	bulb=OmniLight3D.new()
	bulb.position=Vector3(-1.84,1.48,-11.54)
	bulb.light_color=Color("ffba66")
	bulb.omni_range=4
	add_child(bulb)
	register("Dibujo",parts[6],Vector3(3.21,0,-11.73),2.52,1.35).scale=Vector3(1.24,1.12,1)
	register("Flor",parts[7],Vector3(4.21,.96,-11.88))
	art=box(parts[6],0,1.79,.04,1.1,.77,.035,"fff5db")
	register("Mesa",parts[8],Vector3(3.28,0,1.63),1,1)
	register("Pera",parts[9],Vector3(3.28,.5,1.63))
	register("Osito",parts[10],Vector3(-2.4,.02,1.1))
	var closet=group("Ropa",Vector3(-5.18,0,-5.4),.98,1.88)
	closet.rotation.y=1.39
	box(closet,0,1.16,0,1.8,2.32,.79,"906782")
	pod(closet,0,2.31,0,1.81,.5,.78,"cf97ba")
	for side in [-1,1]:
		box(closet,.436*side,1.19,.41,.841,2.16,.08,"f2b7d0")
		box(closet,.436*side,1.19,.46,.695,1.94,.025,"ffdcda")
		pod(closet,.15*side,1.05,.52,.125,.125,.135,"e7a540")
		pod(closet,.43*side,1.72,.483,.38,.38,.07,"fff2c7")
	rug=pod(self,0,.012,.47,4.28,.047,2.88,"ee93aa")
	for i in 44:
		var a=i*TAU/44
		pod(self,2.1*cos(a),.015,.47+1.4*sin(a),.36,.032,.32,"fff0dc")
	pod(self,0,.028,.47,3.84,.038,2.5,"ffdde3")
	for i in 5:
		pod(self,.29*cos(i*TAU/5),.045,.47+.29*sin(i*TAU/5),.47,.019,.47,"fffcdf")
	pod(self,0,.053,.47,.38,.02,.38,"efb340")
	cushion=group("Nido",Vector3(1.12,0,-2.25))
	pod(cushion,0,.12,0,1.16,.31,.88,"8fc5bd")
	pod(cushion,0,.21,.04,1,.19,.74,"f6eee0")
	var b=group("Pelota",Vector3(1.78,.02,1.55))
	pod(b,0,.213,0,.43,.43,.43,"ff896c")
	pod(b,0,.213,0,.447,.123,.447,"fff1bd")
	var stool=group("Puf",Vector3(3.45,0,-4.8),.95,.92)
	pod(stool,0,.24,0,1,.54,1,"b482bc")
	pod(stool,0,.43,0,1.02,.31,1.02,"e9bcdf")
	for j in 7:
		var leaf=pod(self,-4.34+.24*cos(j*2),1.78+.18*sin(j*3),-2.79,.34,.79,.24,["67a88a","87caaa"][j%2])
		leaf.rotation.z=cos(j*2)
		wind.append(leaf)
	for x in [-3.48,3.28]:
		for i in 5:
			var t=i*TAU/5
			pod(wall,x+.22*cos(t),2.97+.22*sin(t),-3.04,.31,.31,.12,"fff1cf")
		pod(wall,x,2.97,-2.98,.29,.29,.14,"efb445")

# El paisaje pintado en la ventana del dormitorio acompaña la hora: cielo del color de afuera y luna de noche.
const CIELO_PINTADO="439ff3"
const SOL_PINTADO="ffb629"
var paisaje_hora=-1.
var paisaje=[]
func pintar_paisaje(h):
	var now=snappedf(h,.25)
	if now==paisaje_hora or not items.has("Ventana"):return
	paisaje_hora=now
	var part=items.Ventana.get_child(0)
	if paisaje.is_empty():
		var a=part.mesh.surface_get_arrays(0)
		var sky=[]
		var disc=[]
		for i in a[Mesh.ARRAY_COLOR].size():
			var c=a[Mesh.ARRAY_COLOR][i].to_html(false)
			if c==CIELO_PINTADO:sky.append(i)
			elif c==SOL_PINTADO:disc.append(i)
		paisaje=[a,sky,disc]
	var arrays=paisaje[0]
	var dark=preload("res://luces.gd").oscuridad(h)
	var air=Firmamento.color("medio",h).lerp(Firmamento.color("alto",h),.5)
	for i in paisaje[1]:arrays[Mesh.ARRAY_COLOR][i]=air
	var disc=Color("ffb629").lerp(Color("fff8e4"),dark)
	for i in paisaje[2]:arrays[Mesh.ARRAY_COLOR][i]=disc
	var m=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	part.mesh=m
# De 0 a 1: Mora está en un local con la luz prendida. La luz de adentro manda sobre la de la calle.
var interior=0.
func atmosphere(t,h,rain,lamp):
	var light=clampf(.5+.65*sin((h-6)*PI/12),0,1)*(0.72 if rain else 1.0)
	pintar_paisaje(h)
	var web=RenderingServer.get_current_rendering_method()=="gl_compatibility"
	# En web no hay curva de tonos: sol y ambiente juntos no deben pasar de 1 sobre un piso claro.
	mood.ambient_light_energy=(.24+.1*light) if web else (.36+.42*light)
	mood.ambient_light_color=Firmamento.color("ambiente",h).lerp(Color("c9d2e6"),.5 if rain else 0.)
	sun.light_energy=(.06+.23*light) if web else (.12+.66*light)
	# De día manda el sol y de noche la luna: la sombra sigue a la que se ve en el cielo.
	var from=Firmamento.sol(h)
	if from.y<=0.:from=Firmamento.luna(h)
	sun.rotation=Vector3(-clampf(asin(clampf(from.y,-1.,1.)),.62,1.02),atan2(from.x,from.z)*.72,0)
	mood.ambient_light_energy=lerpf(mood.ambient_light_energy,.33 if web else .7,interior)
	mood.ambient_light_color=mood.ambient_light_color.lerp(Color("fff0dc"),interior*.85)
	sun.light_energy*=1.-.55*interior
	sun.light_color=Firmamento.color("sol",h).lerp(Color("ffeedd"),.45)
	bulb.light_energy=(.69 if web else 2.3) if lamp else 0
	for i in drops.size():
		drops[i].visible=rain
		if rain:
			drops[i].position.x=-1.12+fmod(i*.371,2.2)
			drops[i].position.y=1.5+fmod(i*.727+10000-fmod(t*2.8,1.62),1.62)
	for i in wind.size():
		wind[i].rotation.z=cos(i*2)+.085*sin(t*2+i)

func allowed(p,skip=null,margin=.22):
	if not Bounds.inside(p,margin):return false
	for pair in blocks:
		if pair[0]==skip:continue
		var delta=p-pair[0].global_position
		if abs(delta.x)<pair[1].x*.5+margin and abs(delta.z)<pair[1].y*.5+margin:return false
	return true
