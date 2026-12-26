extends SceneTree

func _initialize():
	call_deferred("test")

func test():
	create_timer(20).timeout.connect(quit.bind(1))
	var g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.act("Inicio")
	for stage in [0,3]:
		g.pear_spent=false
		g.rooms.stage=stage
		g.rooms.show_food()
		g.hold("Pera")
		g.world.food=0
		g.act("Comer")
		for i in 40:g._process(.01)
		assert(g.bites==1 and g.world.food>0 and g.world.food<.5)
		g.act("Comer")
		g.act("Soltar")
		g.hold("Osito")
		assert(g.held=="Pera" and g.bites==1)
		for i in 150:g._process(.01)
		assert(g.bites==3 and g.world.food>.97 and g.held=="")
		assert(g.rooms.pear.get_parent()==g.home)
		if stage==3:
			assert(g.rooms.stage==4 and g.rooms.dish.is_visible_in_tree())
			g.hold("Osito")
			g.rooms.interact("Bacha")
			assert(g.held=="Osito" and g.rooms.stage==0)
			g.act("Soltar")
		assert(not g.rooms.pear.visible)
		g.save()
		assert(g.last_ok and g.store.read_save().pera_consumida)
	print("PERA OK")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.45).timeout
	g.free()
	quit()
