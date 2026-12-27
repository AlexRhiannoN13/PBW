extends SceneTree
var g
func _initialize():call_deferred("run")
func walk(v,axis,target):
	g.mora.velocity=Vector2.ZERO
	g.pad.value=v
	var start=g.mora.position[axis]
	for i in 160:
		g._process(.025)
		if (g.mora.position[axis]-target)*(start-target)<=0:break
	print(g.mora.position)
	g.pad.value=Vector2.ZERO
	g.mora.velocity=Vector2.ZERO
	assert(abs(g.mora.position[axis]-target)<.12)
func run():
	create_timer(20).timeout.connect(quit.bind(1))
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.act("Inicio")
	g.yaw=0
	g.mora.position=Vector3(16,.055,4.5)
	walk(Vector2.LEFT,0,9.65)
	walk(Vector2.UP,2,2.35)
	assert(g.house.upper)
	walk(Vector2.DOWN,2,4.5)
	walk(Vector2.RIGHT,0,16.)
	assert(not g.house.upper)
	g.vida.first=true
	g.camera(1)
	assert(not g.mora.visible)
	g.vida.first=false
	g.camera(1)
	assert(g.mora.visible)
	g.rooms.channel=4
	g.house.use("Cine")
	assert(g.rooms.channel==4 and g.cinema.channel==2)
	for i in 5:g.house.use("Cine")
	assert(g.cinema.channel==0 and g.rooms.channel==4)
	g.house.upper=true
	g.mora.position=g.house.goals.Pesas
	g.house.use("Pesas")
	g._process(.05)
	assert(g.house.dumbbells[0].visible)
	g.wake()
	g.house.upper=false
	g.mora.position=Vector3(19.2,.055,0)
	g.rooms.room="Cocina"
	var f=g.furniture
	f.start_fixture("Tabla")
	f.move(g.home.items.Heladera.position)
	assert(not f.valid)
	f.command("Girar")
	f.move(Vector3(21.25,0,1.64))
	print("mesa ",f.valid)
	assert(f.valid)
	f.command("Listo")
	assert(f.preview==null)
	var spot=g.city.sections.Tabla
	f.history(true)
	assert(spot!=g.city.sections.Tabla)
	f.history(false)
	assert(spot==g.city.sections.Tabla)
	g.save()
	assert(g.last_ok)
	g.free()
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.act("Inicio")
	assert(spot.distance_to(g.city.sections.Tabla)<.001)
	print("EDITOR OK")
	var chef=g.vida.afternoon
	var state=g.vida.state
	for recipe in ["Licuado","Hamburguesa","Fideos","Pizza de Mora"]:
		state.bag.append_array(chef.missing(recipe))
		chef.start(recipe)
		assert(chef.d.recipe==recipe)
		for i in chef.RECIPES[recipe][1].size():
			g.house.prepare()
			for j in 400:
				g._process(.05)
				g.chef.assist()
				if chef.d.stage>i or chef.d.recipe=="":break
			assert(chef.d.stage==i+1)
			if recipe=="Pizza de Mora" and chef.d.stage==14:
				for j in 660:g._process(.05)
				assert(chef.d.over>=20)
				chef.advance()
				assert(chef.d.recipe=="" and state.plate=="guardado")
				break
			while chef.d.wait>0:g._process(.05)
		if recipe!="Pizza de Mora":
			assert(state.plate=="servido")
			for j in 2:g.interact("Microondas")
			assert(g.sheet and g.house.microwave==2)
			g.house.heat_for(6)
			for j in 130:g._process(.05)
			assert(g.house.microwave==4)
			g.interact("Microondas")
			assert(g.house.warm>0)
			g.interact("Comedor")
			for j in 90:g._process(.05)
			assert(state.plate=="sucio")
			g.interact("Bacha")
			assert(preload("res://qa/gestos.gd").finish(g))
			assert(state.plate=="limpio")
			g.vida.store_dish()
			assert(g.vida.state.plate=="limpio" and g.vida.state.drying>0)
			g.tapped("Bacha",Vector2.ZERO)
			for frame in 250:g._process(.05)
			if not g.vida.state.collected:g.interact("Bacha")
			assert(g.vida.state.collected and g.vida.tray.get_parent()==g.mora)
			g.interact("Bacha")
			assert(g.vida.state.plate=="guardado")
		print(recipe," OK")
	print("16 OK")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.4).timeout
	quit()
