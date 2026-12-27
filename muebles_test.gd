extends SceneTree
# Cada mueble fijo se levanta, se gira, se apoya, se usa y se recupera al volver a entrar.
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
func walk(p):
	var m=g.mora
	m.path.clear()
	return not m.graph.get_id_path(m.near(m.position),m.near(p)).is_empty() and m.go(p)
func place(k,turns):
	var f=g.furniture
	f.start_fixture(k)
	for i in turns:f.command("Girar")
	var area=f.room_of(k)
	var from=Vector2(g.home.items[k].global_position.x,g.home.items[k].global_position.z)
	# Primer lugar libre a más de 80 cm del original.
	for x in range(1,23):
		for z in range(1,31):
			var p=Vector3(area.position.x+x*.5,0,area.position.y+z*.5)
			if Vector2(p.x,p.z).distance_to(from)<.8:continue
			f.move(p)
			if f.valid:
				f.command("Listo")
				if f.preview==null:return true
				if not f.preview:return true
	f.command("Cancelar")
	return false
func run():
	create_timer(110).timeout.connect(quit.bind(1))
	load_game()
	var f=g.furniture
	check(f.fixed.size()==f.FIXED.size(),"faltan muebles: "+str(f.FIXED.filter(func(k):return not f.fixed.has(k))))
	var spots={}
	for k in f.fixed:
		g.mora.position=Vector3(f.room_of(k).get_center().x,.055,1.8)
		g.luma.position=g.mora.position+Vector3(.5,0,.3)
		check(place(k,1),"no hay lugar para "+k)
		var n=g.home.items[k]
		spots[k]=[n.global_position,n.global_rotation.y,f.front_of(k)]
		check(absf(angle_difference(n.global_rotation.y,f.fixed[k].spot[2]+PI/2))<.01,"no gira "+k)
		check(walk(f.front_of(k)),"no se llega a "+k)
		check(g.city.sections[k].distance_to(f.front_of(k))<.01,"el uso quedó en el lugar viejo: "+k)
		print(k," movido y girado OK")
	# Deshacer y rehacer.
	var last=f.fixed.keys()[-1]
	f.history(true)
	check(g.home.items[last].global_position.distance_to(spots[last][0])>.5,"deshacer")
	f.history(false)
	check(g.home.items[last].global_position.distance_to(spots[last][0])<.01,"rehacer")
	# Dormir ocurre donde está la cama ahora.
	check(g.house.BED_EXIT.distance_to(f.front_of("Cama"))<.01,"la cama nueva no se usa")
	# No se puede apoyar encima de otro mueble ni tapar una puerta.
	f.start_fixture("Sofá")
	f.move(g.home.items.Tele.global_position)
	check(not f.valid,"dos muebles encimados")
	for door in g.world.doors:
		if f.room_of("Sofá").grow(.6).has_point(Vector2(door[0].global_position.x,door[0].global_position.z)):
			f.move(door[0].global_position)
			check(not f.valid,"puerta tapada")
	f.command("Cancelar")
	g.save()
	check(g.last_ok,"no guarda")
	g.free()
	load_game()
	for k in spots:
		var n=g.home.items[k]
		check(n.global_position.distance_to(spots[k][0])<.01 and absf(angle_difference(n.global_rotation.y,spots[k][1]))<.01,"no se recupera "+k)
		check(g.city.sections[k].distance_to(spots[k][2])<.02,"uso no recuperado "+k)
	# Un dato roto vuelve al lugar original sin romper la partida.
	g.furniture.apply_layout({"fijos":{"Cama":["x",2,3],"Sofá":[9999,0,0]}})
	check(g.home.items.Cama.global_transform.is_equal_approx(g.furniture.fixed.Cama.home),"dato roto en Cama")
	check(g.home.items["Sofá"].global_transform.is_equal_approx(g.furniture.fixed["Sofá"].home),"dato fuera de la casa")
	# Un dedo apretado sobre el mueble lo levanta; un toque corto no.
	for hold in [.1,.8]:
		g.mora.position=Vector3(0,.055,1.8)
		g.autofocus()
		for i in 60:g._process(.05)
		var goal=null
		for off in [Vector3(0,.7,0),Vector3(0,.5,.5),Vector3(.4,.6,.4),Vector3(-.4,.6,.4)]:
			var p=g.cam.unproject_position(g.home.items.Cama.global_transform*off)
			if g.pick(p)=="Cama":goal=p;break
		check(goal!=null,"la cama no se puede tocar")
		if goal==null:break
		for down in [true,false]:
			var e=InputEventScreenTouch.new()
			e.position=goal
			e.pressed=down
			root.push_input(e,true)
			if down:g.time+=hold
		check((g.furniture.equipment=="Cama" and is_instance_valid(g.furniture.preview))==(hold>.5),"apretar %.1f s"%hold)
	if is_instance_valid(g.furniture.preview):g.furniture.command("Cancelar")
	print("MUEBLES MOVIBLES OK")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.4).timeout
	g.free()
	quit()
