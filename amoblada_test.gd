extends SceneTree
# Una partida nueva empieza con la casa amueblada: todo entra, nada tapa puertas,
# se llega a cada lugar y cada cosa se puede usar.
var g
func _initialize():call_deferred("run")
func check(ok,text):
	if ok:return
	print("FALLA ",text)
	quit(1)
func load_game():
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.act("Inicio")
func run():
	create_timer(100).timeout.connect(quit.bind(1))
	load_game()
	var f=g.furniture
	check(f.data.size()==f.STARTER.size(),"no se amuebla la partida nueva")
	var place=load("res://ubicador.gd").new()
	place.g=g
	place.h=g.home
	for i in f.data.size():
		var d=f.data[i]
		var half=f.footprint(d)*.5
		var p=Vector3(d.x,0,d.z)
		var name=f.LIST[int(d.k)]+" "+str(i)
		check(f.LIST.size()==f.SIZES.size(),"tamaños")
		if int(d.k) in f.FLAT:continue
		check(place.free_area(p,half,f.nodes[i]),"encimado: "+name+" mesa "+str(f.fixed.Comedor.size)+str(f.fixed.Comedor.spot))
		check(not place.doorway(p,minf(half.x,half.y)),"tapa una puerta: "+name)
	var m=g.mora
	m.position=Vector3(0,.055,-3)
	for k in g.city.sections:
		check(not m.graph.get_id_path(m.near(m.position),m.near(g.city.sections[k])).is_empty(),"no se llega a "+k)
		if g.city.sections[k].z<3.2 and absf(g.city.sections[k].x)<30:
			var q=g.city.sections[k]
			check(g.home.allowed(q,null,.12),"lugar de uso tapado: "+k)
	# Sentarse en cada asiento, y levantarse en un lugar libre.
	var seats=0
	var asleep=0
	for i in f.nodes.size():
		if not f.usable(i):continue
		if int(f.data[i].k) in f.LIGHTS:
			var lamp=f.nodes[i].find_children("*","OmniLight3D",true,false)[0]
			f.use(i)
			check(not lamp.visible,"la lámpara no se apaga")
			f.use(i)
			check(lamp.visible,"la lámpara no se prende")
			asleep+=1
			continue
		var chore=f.CHORES.get(int(f.data[i].k),"")
		m.position=Vector3(roundi(f.data[i].x/12.)*12.,.055,-1.)
		if not g.home.allowed(m.position):m.position=Vector3(roundi(f.data[i].x/12.)*12.+2.,.055,-1.4)
		f.use(i)
		for j in 700:
			g._process(.05)
			if g.sitting or g.chef.active():break
		if chore!="":
			check(g.chef.doing(chore),"no se usa "+f.LIST[int(f.data[i].k)])
			g.chef.leave()
			continue
		check(g.sitting and Vector2(m.position.x-f.data[i].x,m.position.z-f.data[i].z).length()<.3,"no se sienta en "+f.LIST[int(f.data[i].k)]+" "+str(i))
		g.wake()
		check(not g.sitting and g.home.allowed(m.position,null,.1),"se levanta trabada de "+f.LIST[int(f.data[i].k)])
		seats+=1
	check(seats>=6 and asleep>=2,"faltan asientos o luces")
	# Los muebles soldados siguen mostrándose y atenuándose.
	for n in f.nodes:
		check(n.find_children("*","MeshInstance3D",true,false).size()>0,"mueble vacío")
	var meshes=0
	for n in f.nodes:meshes+=n.find_children("*","MeshInstance3D",true,false).size()
	print(f.nodes.size()," muebles, ",meshes," mallas, ",seats," asientos")
	# Lo que Mora cambia queda; quitar todo no vuelve a amueblar.
	f.data.resize(3)
	f.refresh()
	g.save()
	g.free()
	load_game()
	check(g.furniture.data.size()==3,"se volvió a amueblar una partida guardada")
	print("CASA AMUEBLADA OK")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.4).timeout
	g.free()
	quit()
