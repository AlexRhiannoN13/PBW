extends SceneTree
func _initialize():call_deferred("run")
func run():
	create_timer(80).timeout.connect(quit.bind(1))
	root.size=Vector2i(500,800)
	var g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.act("Inicio")
	g.follow=false
	g.hour=12
	g.yaw=.17
	g.pitch=.21
	g.radius=6
	var mirrors=g.house.mirrors
	for i in 4:
		# El de la pasarela, el corrido del gimnasio (en una punta), el del estudio y el del baño.
		g.house.upper=i in [1,2]
		g.mora.position=[Vector3(-8.4,.055,-2.4),Vector3(14.2,4.175,-11.4),Vector3(26.5,4.175,-11.4),Vector3(-12.,.055,-10.75)][i]
		g.mora.rotation.y=PI
		g.center=g.mora.position+Vector3(0,1.61,-.52)
		for j in 6:g._process(.04)
		print("Reflejo ",i," ",mirrors.active," ",mirrors.pairs.size())
		assert(mirrors.active==i and mirrors.pairs.size()>10)
		if DisplayServer.get_name()!="headless":
			for frame in 5:await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("/tmp/espejo%d.png"%i)
		# Una parte que se ve: las ocultas no se actualizan.
		var shown=mirrors.pairs.filter(func(p):return p[1].visible and g.mora.is_ancestor_of(p[0]))
		assert(shown.size()>8)
		var before=shown.map(func(p):return p[1].transform)
		g.mora.rotation.y=PI*.5
		g._process(.09)
		for j in shown.size():assert(shown[j][1].transform!=before[j])
		# Las mallas con huesos usan el mismo esqueleto que Mora.
		var skinned=shown.filter(func(p):return p[0].skin)
		assert(skinned.size()>=8 and skinned.all(func(p):return p[1].get_node_or_null(p[1].skeleton)==p[0].get_node(p[0].skeleton)))
	g.center=Vector3(1,0,8)
	for delta in [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
		g.house.ride=true
		for j in 45:
			g.mora.position=Vector3(1,.055,8)+delta*.1*j
			g.house.pool_tick(.03)
			var p=g.house.floatie.position
			assert(absf(p.x-1)<2.55 and absf(p.z-8)<1.72)
		assert(not g.house.ride)
	print("ESPEJOS Y FLOTADOR OK")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.45).timeout
	g.free()
	quit()
