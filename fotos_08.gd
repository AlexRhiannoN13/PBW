extends SceneTree
var g
func _initialize():call_deferred("run")
func photo(id):
	for j in 5:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://"+id+".png")
	print(ProjectSettings.globalize_path("user://"+id+".png"))
func run():
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.act("Inicio")
	g.hour=12
	g.vida.state.bag=["Pera","Leche","Banana","Frutilla","Queso","Pera","Leche","Vestido","Galleta","Pan"]
	g.rueda.abrir()
	await create_timer(.4).timeout
	await photo("rueda")
	g.close_panel()
	g.mora.position=Vector3(-3,.055,74)
	g.yaw=PI
	g.pitch=.51
	g.radius=17.
	g.camera(1.)
	await photo("barrio")
	g.vida.bag()
	await photo("mochila")
	g.close_panel()
	root.size=Vector2i(540,960)
	for i in 3:await process_frame
	g.rueda.abrir()
	await create_timer(.4).timeout
	await photo("vertical")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.4).timeout
	quit()
