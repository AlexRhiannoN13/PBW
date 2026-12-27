extends SceneTree
func _initialize():call_deferred("run")
func run():
	root.size=Vector2i(540,700)
	var g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.act("Inicio")
	g.follow=false
	g.hour=12
	g.yaw=-1.12
	g.pitch=.55
	g.radius=6
	g.center=g.home.items.Horno.position+Vector3(0,1.7,0)
	g.mora.position=g.city.sections.Horno
	g.mora.rotation.y=PI/2
	var a=g.vida.afternoon
	for k in ["sarten","campana","olla","panel"]:
		match k:
			"sarten":
				g.vida.state.bag.append_array(a.missing("Hamburguesa"))
				a.start("Hamburguesa")
				for i in 3:a.advance()
			"campana":
				g.house.stove.toggle(4)
				g.close_panel()
			"olla":
				a.cancel()
				g.vida.state.bag.append_array(a.missing("Fideos"))
				a.start("Fideos")
				for i in 6:a.advance()
				a.tick(5.)
			"panel":g.interact("Horno")
		for i in 10:g._process(.04)
		for frame in 4:await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/pbw-"+k+".png")
	for player in g.sound.motors.values():player.stop()
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.6).timeout
	g.free()
	quit()
