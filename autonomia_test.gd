extends SceneTree
func _initialize():call_deferred("run")
func run():
	var g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.act("Inicio")
	# Cinco minutos de juego. Con --fixed-fps 60 se simulan los mismos cuadros sin esperar el reloj.
	var start=g.time
	var p=g.mora.position
	for j in 10:
		while g.time-start<(j+1)*30.:await process_frame
		print(int(g.time-start)," s ",g.vecinos.informe()," memoria ",OS.get_static_memory_usage()," nodos ",get_node_count())
		assert(g.mora.position.distance_to(p)<.1)
	assert(g.vecinos.pagado and g.vecinos.bolsas==1 and not g.vecinos.activa)
	print("AUTONOMÍA OK")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.4).timeout
	quit()
