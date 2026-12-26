extends SceneTree
var g
func _initialize():call_deferred("run")
func foto(k):
	for j in 3:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://"+k+".png")
	print(k)
func run():
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	await foto("inicio")
	g.act("Inicio")
	g.hour=12
	g.hud.hide()
	g.sleep_now()
	for i in 60:g._process(.05)
	g.radius=5
	g.pitch=.68
	g.yaw=.52
	g.camera(1.)
	await foto("cama")
	g.wake()
	for i in 28:g._process(.05)
	g.mora.position=Vector3(1,.055,8)
	g.radius=12
	g.pitch=.78
	g.yaw=-.22
	for i in 15:g._process(.05)
	g.camera(1.)
	await foto("pileta")
	g.mora.position=Vector3(6,.055,7.25)
	g.yaw=.18
	g.pitch=.35
	g.radius=23.
	g.follow=false
	g.center=Vector3(5,4.57,2.8)
	for i in 20:g._process(.05)
	g.camera(1.)
	await foto("exterior")
	g.mora.position=g.house.goals.Bajar
	g.house.upper=true
	g.follow=true
	g.yaw=-.13
	g.pitch=.52
	g.radius=13
	for k in ["Cine","Pedales"]:
		g.mora.position=g.house.goals[k]
		g.house.use(k)
		for i in 12:g._process(.05)
		g.camera(1.)
		await foto(k)
		g.house.end_action()
	g.house.upper=false
	g.mora.position=Vector3(9,.055,-1.23)
	g.house.use("Compu")
	g.yaw=-.95
	g.radius=5.8
	for i in 12:g._process(.05)
	g.camera(1.)
	await foto("compu")
	g.house.end_action()
	g.mora.position=Vector3(19.74,.055,-1.28)
	g.mora.rotation.y=PI
	g.yaw=.47
	g.radius=7.6
	g.pitch=.52
	var recipe=g.vida.afternoon
	g.vida.state.stock.append_array(recipe.missing("Pizza de Mora"))
	recipe.start("Pizza de Mora")
	for i in 5:
		recipe.advance()
		g.close_panel()
		while recipe.d.wait>0:g._process(.05)
	g._process(.05)
	g.camera(1.)
	await foto("pizza")
	recipe.cancel()
	g.house.end_action()
	g.hud.show()
	g.furniture.catalog()
	await foto("catalogo")
	g.close_panel()
	g.look.enter()
	g.look.choose("Deporte")
	for j in 20:g._process(.05)
	await foto("vestidor")
	g.look.choose("Cancelar")
	for a in [g.sound.music,g.sound.fx,g.sound.weather]:a.stop()
	await create_timer(.4).timeout
	quit()
