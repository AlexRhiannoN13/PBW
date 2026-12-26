extends SceneTree
func _initialize():call_deferred("run")
func run():
	create_timer(22).timeout.connect(quit.bind(1))
	var g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.act("Inicio")
	g.house.upper=true
	g.mora.position=g.house.goals.Caballete
	g.house.use("Caballete")
	var s=g.studio
	for size in [Vector2i(390,844),Vector2i(844,390),Vector2i(1024,768),Vector2i(768,1024)]:
		root.size=size
		for i in 4:await process_frame
		g._process(.02)
		print(size," ",g.sheet.size," ",s.paper.get_global_rect())
		for b in s.tools:
			assert(s.panel.get_global_rect().encloses(b.get_global_rect()))
			assert(not b.get_global_rect().intersects(s.paper.get_global_rect()))
			if b.tooltip_text!="":assert(b.icon)
		assert(s.scene_rect.has_point(g.cam.unproject_position(g.mora.position+Vector3.UP)))
		s.stroke(s.paper.get_global_rect().get_center(),true)
		g._process(.02)
		assert(g.mora.limbs[0].rotation.x< -1.4)
		assert(s.image.get_pixel(640,400).g<.6)
	s.command("Colgar")
	assert(s.frame.visible and s.painting!="" and g.store.read_save().cuadro==s.painting)
	s.command("Listo")
	assert(g.sheet==null and not s.active())
	print("DIBUJO OK")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.45).timeout
	g.free()
	quit()
