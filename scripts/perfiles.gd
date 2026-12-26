extends SceneTree
func _initialize():call_deferred("run")
func run():
	for i in [0,1,2,3,0,1,2,3]:
		var f=FileAccess.open("user://perfil.txt",FileAccess.WRITE)
		f.store_string(str(i))
		f.close()
		var g=load("res://principal.tscn").instantiate()
		root.add_child(g)
		await process_frame
		assert(g.store.slot==i)
		g.act("Inicio")
		if g.count==0:
			assert(g.studio.ids.is_empty())
			g.count=100+i
			g.studio.disc(Vector2i(50,50),15,Color.RED)
			g.studio.dirty=true
			g.save()
			assert(g.last_ok)
		else:
			assert(g.count==100+i)
			assert(g.studio.ids.size()==1)
			assert(g.studio.image.get_pixel(50,50).g<.1)
			print("Perfil OK ",i)
		for a in [g.sound.music,g.sound.fx,g.sound.weather]:a.stop()
		await create_timer(.25).timeout
		g.queue_free()
		await process_frame
	quit()
