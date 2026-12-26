extends SceneTree
func _initialize():call_deferred("run")
func run():
	root.size=Vector2i(420,760)
	var g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.act("Inicio")
	g.set_process(false)
	g.follow=true
	g.mora.position=Vector3(8.3,.055,25)
	for i in 6:
		g.hour=11 if i<3 else 21
		g.home.atmosphere(1,g.hour,false,true)
		g.yaw=PI*.5+[0.,.23,-.21][i%3]
		g.radius=[9.,11.,7.][i%3]
		g.pitch=.33
		g.camera(1.)
		for j in 2:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://evidencia/giro%d.png"%i)
	for player in [g.sound.music,g.sound.fx,g.sound.weather,g.channel.audio]:player.stop()
	await create_timer(.8).timeout
	quit()
