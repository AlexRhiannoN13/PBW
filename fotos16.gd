extends SceneTree
var g
func _initialize():call_deferred("run")
func photo(k):
	for i in 6:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://"+k+".png")
func run():
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.act("Inicio")
	g.hour=12
	g.mora.position=Vector3(6,.055,7.25)
	g.yaw=.18
	g.pitch=.35
	g.radius=23.
	g.follow=false
	g.center=Vector3(5,4.57,2.8)
	for i in 20:g._process(.05)
	g.camera(1.)
	await photo("fachada")
	g.vida.afternoon.book()
	await photo("recetas")
	g.vida.fridge()
	await photo("heladera")
	g.vida.state.bag=["Pera","Leche","Frutilla","Huevo","Pan","Queso"]
	g.vida.bag()
	await photo("mochila")
	quit()
