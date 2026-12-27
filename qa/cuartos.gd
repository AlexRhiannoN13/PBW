extends SceneTree
# Vista general de cada ambiente, para ver qué tan vacío o lleno está.
# Argumentos: carpeta, parte, total.
const SPOTS={"dormitorio":Vector3(0,0,-4.8),"living":Vector3(12,0,-4.8),"cocina":Vector3(24,0,-4.8),"banio":Vector3(-12,0,-4.8),"lavadero":Vector3(-24,0,-4.8),"playroom":Vector3(9,3.9,-4.8)}
func _initialize():call_deferred("run")
func run():
	var a=OS.get_cmdline_user_args()
	root.size=Vector2i(900,640)
	# Solo se dibuja para capturar: si el juego sumara partículas de GPU, quitar este interruptor.
	RenderingServer.render_loop_enabled=false
	var g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.act("Inicio")
	g.hour=11.
	for i in SPOTS.size():
		if i%int(a[3])!=int(a[2]):continue
		var k=SPOTS.keys()[i]
		var c=SPOTS[k]
		if k=="playroom":g.act("Playroom")
		else:g.mora.position=Vector3(c.x,.055,c.z)
		for j in 60:g._process(.05)
		g.hud.hide()
		if k=="lavadero":
			for r in g.city.roofs if "roofs" in g.city else []:r.hide()
		g.cam.position=c+Vector3(0,13.5,12.5)
		g.cam.look_at(c+Vector3(0,.3,.3))
		g.cam.fov=52
		if g.sight:
			for j in 30:g.sight.update(g,g.cam.position,.05)
		RenderingServer.render_loop_enabled=true
		for j in 5:await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s.png"%[a[1],k])
		RenderingServer.render_loop_enabled=false
		g.hud.show()
	quit()
