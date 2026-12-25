extends SceneTree
var g
func _initialize():call_deferred("test")
func test():
	root.size=Vector2i(1280,720)
	root.content_scale_size=Vector2i(1280,720)
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.act("Inicio")
	await process_frame
	print(g.hud.size,g.top.anchor_left,g.top.offset_left)
	print("UI ",g.actions.get_global_rect()," ",g.top.get_global_rect())
	for key in ["Mora","Luma","Casa","Vista","Manos","Sonido","Clima"]:
		g.act(key)
		await process_frame
		print(key,g.tray.get_global_rect())
	for k in ["Mora","Luma","Osito","Pera","Cama","Ropa"]:
		var obj=g.mora if k=="Mora" else (g.luma if k=="Luma" else g.home.items[k])
		var pos=g.cam.unproject_position(obj.global_position+Vector3.UP*(.3 if k in ["Pera","Luma","Osito"] else .87))
		print(k,pos,g.pick(pos))
	for k in ["Día","Ocaso","Noche","Lluvia","Luz","Alfombra","Ropa","Moño","Saltar","Bailar","Dormir","Osito","Soltar","Pera","Comer","Llamar","Acariciar","Siesta","Pintar","Foto","Centrar"]:
		g.act(k)
		if k=="Pintar":g.finish_art()
		for i in 150:g._process(.033)
		if k=="Dormir":assert(g.rest)
		if k in ["Pera","Osito"]:assert(g.held==k)
		if k=="Acariciar":assert(g.count>0)
	g.save()
	assert(g.store.read_save().dress==g.dress)
	for i in 18000:g._process(.033)
	print("PBW OK 594 s")
	g.sound.music.stop()
	g.sound.fx.stop()
	g.sound.weather.stop()
	await create_timer(.15).timeout
	g.queue_free()
	await process_frame
	quit()
