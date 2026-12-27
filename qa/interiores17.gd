extends SceneTree
func _initialize():call_deferred("run")
func run():
	root.size=Vector2i(390,844)
	var g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.act("Inicio")
	g.follow=false
	g.hour=12.
	g.yaw=.09
	g.pitch=.41
	g.radius=8
	g.mora.position=g.city.sections.Batidora
	g.center=g.mora.position+Vector3(0,1,-1)
	var chef=g.vida.afternoon
	for k in ["piso","catalogo","frutas","licuadora","secado","heladera"]:
		match k:
			"heladera":
				g.mora.position=g.city.sections.Heladera
				g.center=g.mora.position+Vector3(0,1,-1)
				g.rooms.interact("Heladera")
				g.vida.begin_take()
				g.vida.take_stack("Tomate")
			"piso":
				g.furniture.design("Piso")
				g.furniture.preview_style(3,1)
			"catalogo":
				g.furniture.save_style(false)
				g.furniture.catalog()
			"frutas":
				g.close_panel()
				chef.choose_drink()
			"licuadora":
				g.close_panel()
				chef.d.blend=["Frutilla","Pera","Leche"]
				g.vida.state.stock.append("Frutilla")
				chef.start("Licuado")
				g.close_panel()
				chef.d.stage=8
				chef.d.wait=3.
			"secado":
				g.mora.position=g.city.sections.Bacha+Vector3(.6,0,0)
				g.center=g.mora.position+Vector3(-.75,1,-1)
				g.vida.state.plate="limpio"
				g.vida.state.drying=5.
				g.vida.refresh()
		for j in 10:g._process(.04)
		for frame in 4:await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/escena"+k+".png")
	for player in g.sound.motors.values():player.stop()
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.5).timeout
	g.free()
	quit()
