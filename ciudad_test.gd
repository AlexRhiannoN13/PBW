extends SceneTree
# Ciudad viva: casas y comercios oficiales, rueda, paseantes, vendedores, parque, tienda de mascotas y sonido.
var g
var bad=0
func check(ok,text):
	if not ok:
		bad+=1
		print("FALLA ",text)
func _initialize():call_deferred("run")
func steps(n,dt=.05):for i in n:g._process(dt)
func touch(c,p,down):
	var e=InputEventScreenTouch.new()
	e.pressed=down
	e.position=c.at(p)
	g._input(e)
func press(c,p):
	touch(c,p,true)
	touch(c,p,false)
func run():
	root.size=Vector2i(780,1688)
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.act("Inicio")
	g.hour=12.
	casas()
	puertas()
	importada()
	vendedor()
	paseo()
	parque()
	tienda()
	noche()
	sonido()
	await rueda()
	print("CIUDAD VIVA OK" if bad==0 else "CIUDAD VIVA CON FALLAS %d"%bad)
	quit(1 if bad else 0)
func casas():
	var V=preload("res://viviendas.gd")
	var kinds={}
	var last=-1
	for i in 10:
		kinds[V.ORDEN[i]]=true
		check(V.ORDEN[i]!=last,"dos casas iguales seguidas")
		last=V.ORDEN[i]
	check(kinds.size()==5,"no están los cinco modelos")
	# Las mallas guardadas son las mismas que arma el código: si alguien toca los modelos y no hornea, salta acá.
	V.horneando=true
	for r in [["casa_2_frente",func():V.armar_abajo(2,6.)],["cafe_techo",func():V.armar_cumbre("Café",9.,11.)],["mora_alto",func():V.armar_mora_alto()]]:
		r[1].call()
		var saved=load("res://mallas/"+r[0]+".res").surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		check(saved.size()==V.m.vert.size(),"mallas viejas: correr qa/hornear.gd "+r[0])
	V.horneando=false
	print("CASAS")
# A cada casa y a cada comercio se entra caminando por la puerta.
func puertas():
	var goals=[]
	for k in g.city.residents:goals.append([k,g.city.residents[k].home])
	for k in ["Heladería","Café","Veterinaria","Caja"]:goals.append([k,g.city.sections[k]])
	for k in ["Patos","Glorieta","Picnic","Picnic 2"]:goals.append([k,g.city.sections[k]])
	for r in goals:
		g.mora.position=Vector3(9.6,.055,16.)
		check(g.mora.go(r[1]) and g.mora.path[-1].distance_to(Vector3(r[1].x,.055,r[1].z))<1.2,"no se llega a "+r[0])
	# El puente se cruza de punta a punta sin rodear la laguna.
	g.mora.position=Vector3(-46.,.055,21.6)
	g.mora.go(Vector3(-46.,.055,34.4))
	check(g.mora.path.size()<75,"el puente no se cruza")
	g.mora.path.clear()
	print("CAMINOS")
# La casa modelada afuera se comporta como las demás: hueco, puerta, techo que se corre, luces y banco.
func importada():
	var c=g.city
	var k=c.ESPECIALES.keys()[0]
	var lot=c.ESPECIALES[k]
	var I=c.Importada
	var who=c.residents.keys()[k]
	var home=c.residents[who]
	g.mora.position=Vector3(lot[1],.055,lot[2]-9.5)
	check(g.mora.go(home.home),"no se entra a la casa importada")
	var crossed=false
	for i in 900:
		steps(1)
		for p in c.fronts:
			if p.size()>3 and absf(g.mora.position.z-p[2].global_position.z)<.2:
				crossed=absf(g.mora.position.x-p[2].global_position.x)<I.vano(lot[0])[1]*.5 and absf(p[0].rotation.y)>1.
		if g.mora.path.is_empty():break
	check(crossed,"no pasó por la puerta abierta")
	check(c.indoors(g.mora.position),"no quedó adentro")
	# Las paredes son macizas: desde el costado no se entra derecho.
	for side in [-1,1]:check(g.mora.graph.is_point_solid(Vector2i(floori((lot[1]+side*(I.ancho(lot[0])*.5-.08))/.2),floori(lot[2]/.2))),"pared atravesable")
	var key="Banco de "+who
	g.mora.path.clear()
	g.mora.position=c.sections[key]
	g.world.energy=.2
	g.interact(key)
	check(g.world.energy>.9,"el banco no se usa")
	if g.sheet:g.close_panel()
	var tris=0
	for part in I.PARTES:tris+=load("res://mallas/importada_%s_%s.res"%[lot[0],part]).surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3
	check(tris<45000,"pesa demasiado "+str(tris))
	print("IMPORTADA ",tris)
func vendedor():
	var life=g.gente
	g.mora.position=Vector3(21.,.055,27.)
	for f in life.filas.values():f.gente.clear()
	var a=life.todos.Ana
	life.soltar(a)
	a.n.position=Vector3(22.5,.055,25.)
	life.planear(a,"helado")
	var stand=g.vivo.mostradores.helado
	var most=0
	for i in 400:
		steps(1)
		if stand.n.visible:most=maxi(most,stand.partes.filter(func(n):return n.visible).size())
		if g.vivo.ricos.has("Ana"):break
	check(most==3,"Lola no sirvió las tres bolas "+str(most))
	check(g.vivo.ricos.has("Ana"),"Ana se fue sin el helado")
	# Con Mora, en el mostrador aparece lo que ella elige.
	for f in life.filas.values():f.gente.clear()
	g.mora.position=g.city.sections["Heladería"]
	g.mostrador.abrir("Heladería")
	press(g.mostrador,g.mostrador.gusto(0).get_center())
	press(g.mostrador,g.mostrador.gusto(3).get_center())
	steps(3)
	check(stand.n.visible and stand.partes[1].visible and not stand.partes[2].visible,"no se ven los gustos elegidos")
	g.mostrador.leave()
	print("VENDEDOR")
func paseo():
	var v=g.vivo
	g.hour=12.
	g.mora.position=Vector3(9.6,.055,16.)
	var from=v.paseantes.map(func(a):return a.n.position)
	var worst=0.
	var far=from.map(func(_p):return 0.)
	for i in 900:
		v.tick(.05)
		for j in far.size():far[j]=maxf(far[j],v.paseantes[j].n.position.distance_to(from[j]))
		for a in v.paseantes:
			if a.tipo=="perro":worst=maxf(worst,Vector2(a.n.position.x-a.extra.position.x,a.n.position.z-a.extra.position.z).length())
	for i in v.paseantes.size():check(far[i]>3.,"quieto "+str(i))
	check(worst<2.4,"la correa se estira "+str(worst))
	# Nadie atraviesa a Mora parada en el camino.
	g.mora.position=Vector3(6.1,.055,44.)
	var near=9.
	for i in 1600:
		v.tick(.05)
		for a in v.paseantes:near=minf(near,Vector2(a.n.position.x-6.1,a.n.position.z-44.).length())
	check(near>.45,"pasan por encima de Mora "+str(near))
	g.hour=23.
	v.tick(.05)
	check(not v.paseantes.any(func(a):return a.n.visible),"de noche siguen paseando")
	g.hour=12.
	print("PASEANTES ",snappedf(near,.01))
func parque():
	g.mora.position=g.city.sections.Patos
	g.interact("Patos")
	for i in 120:g.vivo.tick(.05)
	check(g.vivo.patos.filter(func(n):return n.position.distance_to(g.mora.position)<6.).size()>=3,"los patos no vienen")
	for k in ["Glorieta","Picnic"]:
		g.mora.position=g.city.sections[k]
		g.world.fun=.2
		g.world.energy=.2
		check(g.vivo.use(k) and maxf(g.world.fun,g.world.energy)==1.,"no se usa "+k)
		if g.sheet:g.close_panel()
	print("PARQUE")
func tienda():
	var v=g.vete
	g.mora.position=Vector3(22.5,.055,35)
	v.abrir("Perro")
	press(v,Vector2(129,91))
	check(v.modo=="tienda","no abre la tienda")
	for i in [0,2,6]:press(v,v.cosa(i).get_center())
	check(v.puesto.Perro=={"cuello":2,"cabeza":6},"un accesorio por lugar "+str(v.puesto))
	check(v.vestidos.Perro.size()==2 and v.vestidos.Perro[0].get_parent()==v.cuerpo("Perro"),"no lo lleva puesto")
	var saved=JSON.parse_string(JSON.stringify(v.save()))
	press(v,v.cosa(6).get_center())
	check(not v.puesto.Perro.has("cabeza"),"no se saca")
	v.leave()
	v.restore(saved)
	check(v.puesto.Perro=={"cuello":2,"cabeza":6} and v.vestidos.Perro.size()==2,"no se guarda")
	v.restore({"puesto":{"Perro":{"cuello":99,"boca":0},"X":{}}})
	check(v.puesto.get("Perro",{}).is_empty(),"acepta datos rotos")
	print("TIENDA")
func noche():
	var V=preload("res://viviendas.gd")
	g.hour=21.
	g.calles.tick(.1)
	check(V.luz_mat.emission_energy_multiplier>1.,"ventanas apagadas de noche")
	g.hour=12.
	g.calles.tick(.1)
	check(V.luz_mat.emission_energy_multiplier<.5,"ventanas prendidas de día")
	print("LUCES")
func sonido():
	g.hour=12.
	g.house.upper=false
	g.mora.position=Vector3(-44.,.055,36.)
	g.vivo.escuchar(g.mora.position)
	check(g.sound.metas.pajaros>.5,"sin pájaros en el parque")
	g.mora.position=Vector3(9.6,.055,-6.)
	g.vivo.escuchar(g.mora.position)
	check(g.sound.metas.murmullo==0. and g.sound.metas.pajaros==0.,"el parque se oye adentro de casa")
	for k in ["murmullo","pajaros","ciudad","risa","rebote","bici","ladrido","pato"]:
		var s=g.sound.onda(k)
		var most=0
		for i in s.data.size()/2:most=maxi(most,absi(s.data.decode_s16(i*2)))
		check(most>600 and most<32000,"nivel de "+k+" "+str(most))
	print("SONIDO")
func rueda():
	for size in [Vector2i(1688,780),Vector2i(780,1688)]:
		root.size=size
		for i in 3:await process_frame
		g.mora.position=Vector3(9.6,.055,-1.)
		var before=[g.pitch,g.radius]
		g.rueda.abrir()
		steps(12)
		for i in 30:await process_frame
		var names=g.sheet.get_children().filter(func(b):return b is Button and b.text!="").map(func(b):return b.text)
		check(names.size()==8,"pétalos "+str(names))
		check(g.rueda.saludo==1. and absf(g.pitch-.1)<.01,"Mora no queda de frente")
		var middle=g.cam.unproject_position(g.mora.position+Vector3.UP*.9)
		check(middle.distance_to(g.hud.size*.5)<g.hud.size[g.hud.size.min_axis_index()]*.12,"Mora no está en el centro "+str(middle)+str(g.hud.size))
		g.rueda.cerrar()
		steps(3)
		check(is_equal_approx(g.pitch,before[0]) and is_equal_approx(g.radius,before[1]),"no vuelve la cámara")
	print("RUEDA")
