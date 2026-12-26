extends SceneTree
var g
var fallas=0
func _initialize():call_deferred("start")
func ok(c,n):
	print(("OK " if c else "FALLA ")+n)
	if not c:fallas+=1
func tap(p):
	for n in 2:
		var e=InputEventScreenTouch.new()
		e.position=p
		e.pressed=n==0
		root.push_input(e,true)
		await process_frame
	await process_frame
func petalo(t):
	if g.sheet==null:return null
	for b in g.sheet.get_children():
		if b is Button and b.text.begins_with(t):return b
	return null
func foto(n):
	if DisplayServer.get_name()=="headless":return
	for i in 20:await process_frame
	root.get_texture().get_image().save_png("/home/claude/"+n+".png")
func start():
	create_timer(100).timeout.connect(quit.bind(1))
	root.size=Vector2i(1560,720)
	root.content_scale_size=Vector2i(1280,720)
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	await tap(g.opening.get_child(0).get_child(2).get_global_rect().get_center())
	ok(g.hud.visible,"entra al juego")
	g.hold("Pera")
	g.world.food=0.
	for i in 30:await process_frame
	await tap(g.cam.unproject_position(g.mora.position+Vector3.UP*.6))
	ok(petalo("Comer")!=null,"toque 1 sobre Mora muestra Comer")
	await foto("rueda")
	var b=petalo("Comer")
	if b:await tap(b.get_global_rect().get_center())
	ok(g.world.food<.9 and g.bite_time>0,"consumo progresivo")
	await create_timer(2.1).timeout
	ok(g.held=="" and not g.rooms.pear.visible,"sin pera tras masticar")
	print("food=",g.world.food," held=",g.held," sheet=",g.sheet)
	ok(g.world.food>.9 and g.sheet==null,"toque 2 come")
	g.close_panel()
	g.vida.state.bag.assign(["Leche","Leche"])
	g.rueda.usado=-10000
	g.rueda.g=g
	g.rueda.abrir()
	ok(petalo("Beber")!=null,"mochila ofrece Beber")
	g.rueda.comer_mochila("Leche")
	g.rueda.comer_mochila("Leche")
	ok(g.vida.state.bag.size()==1,"doble toque consume una vez")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.4).timeout
	quit(fallas)
