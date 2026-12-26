extends SceneTree
func _initialize():call_deferred("test")
func guard():
	await create_timer(25).timeout
	quit(1)
func test():
	guard()
	if not OS.get_cmdline_user_args().has("--perfil-vacio"):
		quit(2)
		return
	for i in 2:
		if i:
			var f=FileAccess.open("user://mora5_0.json",FileAccess.WRITE)
			f.store_string("{}")
			f.close()
		var g=load("res://principal.tscn").instantiate()
		root.add_child(g)
		await process_frame
		assert(g.held=="Osito" and g.look.outfit.bow and g.look.outfit.printed and g.rain)
		assert(g.studio.image.get_pixel(1279,799).g<.6)
		assert(g.decor.shape==2 and g.home.items.Mesa.position.x>2)
		print("PBW guardado ",i)
		g.set_process(false)
		for a in [g.sound.music,g.sound.fx,g.sound.weather]:a.stop()
		await create_timer(.55).timeout
		g.queue_free()
		await process_frame
	quit()
