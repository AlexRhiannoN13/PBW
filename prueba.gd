extends SceneTree
var g
func _initialize():call_deferred("test")
func tap(b):
	for n in 2:
		var e=InputEventScreenTouch.new()
		e.position=b.get_global_rect().get_center()
		e.pressed=n==0
		root.push_input(e,true)
		await process_frame
func guard():
	await create_timer(24).timeout
	quit(1)
func test():
	guard()
	if FileAccess.file_exists("user://mora2.json") or FileAccess.file_exists("user://mora2.json.old") or FileAccess.file_exists("user://arte.png"):
		quit(2)
		return
	assert(preload("res://paleta.gd").new().read_pack("res://Aurora.zip").size()==5)
	root.size=Vector2i(1280,720)
	root.content_scale_size=Vector2i(1280,720)
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	await tap(g.opening.get_child(0).get_child(2))
	assert(g.hud.visible)
	await tap(g.actions.get_child(0))
	assert(g.tray.visible)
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
		assert(g.pick(pos)==k)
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
	for name in ["mora2.json","mora2.json.old","arte.png"]:
		DirAccess.open("user://").remove(name)
	print("PBW OK 594 s")
	g.set_process(false)
	g.sound.music.stop()
	g.sound.fx.stop()
	g.sound.weather.stop()
	await create_timer(.55).timeout
	g.queue_free()
	await process_frame
	quit()
