extends SceneTree
func _initialize():call_deferred("run")
func run():
	var g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.act("Inicio")
	var start=Time.get_ticks_msec()
	var p=g.mora.position
	for j in 10:
		while Time.get_ticks_msec()-start<(j+1)*30000:await process_frame
		print(Time.get_ticks_msec()-start," ms ",g.vecinos.informe()," memoria ",OS.get_static_memory_usage()," nodos ",get_node_count())
		assert(g.mora.position.distance_to(p)<.1)
	assert(g.vecinos.pagado and g.vecinos.bolsas==1 and not g.vecinos.activa)
	print("AUTONOMÍA OK")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.4).timeout
	quit()
