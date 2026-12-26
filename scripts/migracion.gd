extends SceneTree
func _initialize():call_deferred("run")
func run():
	var g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	assert(g.held=="Osito" and g.look.outfit.bow and g.look.outfit.printed and g.rain)
	assert(g.studio.image.get_pixel(1279,799).g<.6)
	assert(g.decor.shape==2 and g.home.items.Mesa.position.x>2)
	g.act("Inicio")
	g.save()
	assert(g.store.read_save().version==4)
	print("Migración 3 a 4 OK")
	for a in [g.sound.music,g.sound.fx,g.sound.weather]:a.stop()
	await create_timer(.6).timeout
	quit()
