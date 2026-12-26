extends SceneTree
func _initialize():call_deferred("test")
func test():
	var file="user://mora5_0.json"
	assert(OS.get_cmdline_user_args().has("--perfil-vacio") and FileAccess.file_exists(file) and not FileAccess.file_exists("user://mora6_0.json"))
	var original=FileAccess.get_sha256(file)
	for i in 2:
		var g=load("res://principal.tscn").instantiate()
		root.add_child(g)
		assert(g.held=="Osito" and g.look.outfit.bow and g.look.outfit.printed and g.rain)
		assert(g.studio.image.get_pixel(1279,799).g<.6)
		assert(g.decor.shape==2 and g.home.items.Mesa.position.x>2)
		g.save()
		assert(g.last_ok and FileAccess.get_sha256(file)==original)
		for a in [g.sound.music,g.sound.fx,g.sound.weather]:a.stop()
		await create_timer(.6).timeout
		g.free()
	print("MIGRACION OK")
	quit()
