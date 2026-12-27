extends SceneTree
func _initialize():call_deferred("run")
func run():
	root.size=Vector2i(760,640)
	var g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.act("Inicio")
	g.follow=false
	g.hour=12
	var a=g.vida.afternoon
	for k in ["Lavadora","Tabla","Yoga","Caballete","Fachada"]:
		g.house.upper=k in g.house.goals
		g.mora.position=g.house.goals.get(k,g.city.sections.get(k,Vector3(9.6,.055,10.)))
		g.mora.rotation.y=PI
		g.radius=8 if k=="Lavadora" else (35 if k=="Fachada" else 13)
		g.pitch=.53
		g.yaw=.25
		g.center=g.mora.position+Vector3(0,1,-1) if k!="Fachada" else Vector3(0,3,0)
		if k=="Lavadora":
			a.door()
			a.load_wash("Pijama")
			g.vida.close()
		for j in 18:g._process(.04)
		for frame in 4:await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/sala"+k+".png")
	for player in g.sound.motors.values():player.stop()
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.5).timeout
	g.free()
	quit()
