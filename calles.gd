extends RefCounted
# Mobiliario de las veredas: faroles, cestos, canteros, carteles y luces de noche.
# Cada pieza repetida es una sola malla con muchas copias: agregar otra esquina no cuesta dibujado.
var g
var foco_mat
var faroles=[]
var luces=[]
var prendido=false
func build(game):
	g=game
	foco_mat=g.home.paint("fff3c4").duplicate()
	for z in [16.5,33.2,45.,60.,69.5]:
		faroles.append(Vector3(7.3,0,z))
		faroles.append(Vector3(13.9,0,z+(4.6 if z<60 else 0.)))
	for x in [-26.,-8.,2.]:faroles.append(Vector3(x,0,69.4))
	for x in [-25.,-12.5,-5.6]:faroles.append(Vector3(x,0,33.6))
	serie(faroles,[["box",Vector3(0,.12,0),Vector3(.34,.24,.34),"7a5cd0"],["box",Vector3(0,1.5,0),Vector3(.1,2.7,.1),"7a5cd0"],["pod",Vector3(0,3.,0),Vector3(.5,.56,.5),foco_mat],["pod",Vector3(0,3.3,0),Vector3(.62,.2,.62),"7a5cd0"]])
	for p in faroles:g.world.solid(p.x,p.z,.3,.3)
	var cestos=[Vector3(7.2,0,24.),Vector3(14.,0,29.8),Vector3(7.2,0,40.6),Vector3(14.,0,41.4),Vector3(-20.6,0,33.6),Vector3(-1.6,0,24.2),Vector3(7.2,0,68.4)]
	serie(cestos,[["box",Vector3(0,.4,0),Vector3(.44,.74,.44),"8fd3b6"],["box",Vector3(0,.8,0),Vector3(.5,.1,.5),"fff6de"],["pod",Vector3(0,.45,-.22),Vector3(.24,.24,.06),"fff6de"]])
	for p in cestos:g.world.solid(p.x,p.z,.4,.4)
	var canteros=[Vector3(7.2,0,28.4),Vector3(7.2,0,49.6),Vector3(14.,0,44.),Vector3(-17.6,0,36.2),Vector3(-12.2,0,36.2),Vector3(-4.,0,36.2),Vector3(2.4,0,36.2)]
	serie(canteros,[["box",Vector3(0,.24,0),Vector3(1.,.46,.5),"ff9d6b"],["pod",Vector3(-.28,.58,0),Vector3(.44,.42,.44),"6fbf72"],["pod",Vector3(.06,.62,.02),Vector3(.44,.46,.44),"8fd07a"],["pod",Vector3(.34,.58,0),Vector3(.4,.4,.42),"6fbf72"],["pod",Vector3(-.26,.82,-.06),Vector3(.2,.18,.2),"ff8fb7"],["pod",Vector3(.08,.88,.03),Vector3(.2,.18,.2),"ffd257"],["pod",Vector3(.34,.8,-.03),Vector3(.2,.18,.2),"fff6de"]])
	for p in canteros:g.world.solid(p.x,p.z,.96,.5)
	super_mercado()
	for data in [["Plaza",-1.4,21.9,PI],["Súper",4.4,33.9,PI],["Heladería",14.,19.4,PI],["Veterinaria",14.,30.,PI],["Café",14.,42.6,PI],["Jacarandás",7.2,74.6,PI],["Rosales",7.2,91.6,PI]]:
		var n=g.city.node(g.city,data[1],0,data[2])
		n.rotation.y=data[3]
		g.city.b(n,0,.95,0,.09,1.9,.09,"8a4f36")
		g.city.signboard(n,data[0],0,1.95,.08,1.5)
		g.world.solid(data[1],data[2],.3,.3)
	for i in 2:
		var light=OmniLight3D.new()
		g.city.add_child(light)
		light.light_color=Color("ffe2a0")
		light.omni_range=8.
		light.light_energy=1.5
		light.shadow_enabled=false
		light.hide()
		luces.append(light)
# Súper: cada sector tiene su alfombra de color y en los cruces hay islas de ofertas.
func super_mercado():
	var tones=["bfe8a8","bfe3f5","ffd9a0","ffcdb8","d9ccff","b8efe2","ffc7dc","ffe89a","cfd8ff"]
	var i=0
	for k in g.city.SECTORES:
		var p=g.city.sections[k]
		g.city.b(g.city,p.x,.035,p.z+.25,4.4,.02,3.3,tones[i])
		g.city.b(g.city,p.x,.04,p.z-1.22,4.4,.02,.12,"fffaf0")
		i+=1
	var islas=[Vector3(-13,0,50.2),Vector3(-7,0,50.2),Vector3(-1,0,50.2),Vector3(-14,0,60.),Vector3(-2,0,60.)]
	serie(islas,[["box",Vector3(0,.12,0),Vector3(1.5,.2,1.1),"c98354"],
		["box",Vector3(-.4,.46,0),Vector3(.62,.48,.86),"ff9d6b"],["box",Vector3(.36,.46,0),Vector3(.7,.48,.86),"8fd3b6"],
		["box",Vector3(-.05,.9,0),Vector3(.8,.4,.7),"ffd257"],["pod",Vector3(-.05,1.2,0),Vector3(.44,.36,.44),"ff6f86"],
		["box",Vector3(0,1.6,.3),Vector3(.05,1.2,.05),"8a4f36"],["pod",Vector3(0,2.25,.3),Vector3(.72,.72,.1),"ff5f86"],["pod",Vector3(0,2.25,.24),Vector3(.46,.46,.08),"fff6de"]])
	for p in islas:g.world.solid(p.x,p.z,1.5,1.1)
func serie(places,parts):
	for part in parts:
		var m=MultiMesh.new()
		m.transform_format=MultiMesh.TRANSFORM_3D
		if part[0]=="box":m.mesh=BoxMesh.new()
		else:
			m.mesh=SphereMesh.new()
			m.mesh.radial_segments=16
			m.mesh.rings=8
		m.instance_count=places.size()
		for i in places.size():m.set_instance_transform(i,Transform3D(Basis.from_scale(part[2]),places[i]+part[1]))
		var n=MultiMeshInstance3D.new()
		n.multimesh=m
		n.material_override=part[3] if part[3] is Material else g.home.paint(part[3])
		g.city.add_child(n)
func tick(_dt):
	var night=g.hour<6.8 or g.hour>18.2
	if night!=prendido:
		prendido=night
		foco_mat.emission_enabled=night
		preload("res://viviendas.gd").luz(1.35 if night else .16)
		foco_mat.emission=Color("ffd98a")
		foco_mat.emission_energy_multiplier=1.6
	# Dos luces alcanzan: siempre alumbran los dos faroles más cercanos a Mora.
	var p=g.mora.position
	var on=night and p.z>13. and not g.house.upper
	for l in luces:l.visible=on
	if not on:return
	var near=faroles.duplicate()
	near.sort_custom(func(a,b):return a.distance_squared_to(p)<b.distance_squared_to(p))
	for i in 2:luces[i].position=near[i]+Vector3(0,2.7,0)
