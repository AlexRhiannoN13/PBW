extends SceneTree
var g
func _initialize():call_deferred("run")
func photo(name):
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	assert(img and not img.is_empty())
	assert(img.save_png("res://evidencia/"+name+".png")==OK)
func run():
	root.size=Vector2i(1280,720)
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await photo("01-inicio")
	g.act("Inicio")
	await photo("02-cuarto")
	g.act("Decorar")
	await photo("03-muebles")
	g.close_panel()
	g.act("Living")
	for i in 145:g._process(.033)
	g.act("Luma TV")
	g.center=Vector3(11,1,0)
	g.follow=false
	g.radius=9.
	g.pitch=.31
	await photo("04-tele")
	g._process(.056)
	g._process(.056)
	await photo("05-tele")
	g.act("Jardín")
	for i in 110:g._process(.033)
	g.center=Vector3(6,1,5)
	g.radius=19
	g.pitch=.49
	g.yaw=.11
	g.follow=false
	await photo("06-jardin")
	g.act("Mapa")
	await process_frame
	print("Mapa ",g.tray.get_global_rect())
	await photo("07-mapa")
	g.act("Noche")
	g.act("Lluvia")
	await photo("08-noche")
	print("FOTOS OK")
	quit()
