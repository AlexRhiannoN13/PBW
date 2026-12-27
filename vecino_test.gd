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
func simular(hasta):
	var n=0
	while g.vecinos.fase!=hasta and n<8000:
		g.city.tick(.05,g.vida)
		n+=1
	return n
func start():
	create_timer(120).timeout.connect(quit.bind(1))
	root.size=Vector2i(1560,720)
	root.content_scale_size=Vector2i(1280,720)
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	await tap(g.opening.get_child(0).get_child(2).get_global_rect().get_center())
	ok(g.hud.visible,"entra al juego")
	g.vecinos.empezar()
	ok(not g.vecinos.actor().is_empty(),"Nina existe")
	var pasos=simular("en_casa")
	print("pasos=",pasos," fase=",g.vecinos.fase," pos=",g.vecinos.actor()[0].position)
	ok(g.vecinos.fase=="en_casa","Nina vuelve a su casa")
	ok(g.vecinos.compra==["Pera"] and g.vecinos.bolsas==1 and g.vecinos.pagado,"compra una pera y paga una vez")
	ok(g.vecinos.actor()[0].position.distance_to(g.vecinos.CASA)<1.2,"termina en la casa")
	g.rueda.abrir_objetivo("Nina")
	ok(g.amigos.active() and g.amigos.modo=="menu","se abre la charla con la vecina")
	g.amigos.leave()
	g.rueda.saludar("Nina")
	g.rueda.saludar("Nina")
	ok(g.vecinos.conocidos==["Nina"],"la reconoce sin duplicar")
	g.vida.state.bag=["Pera","Leche"]
	ok(g.rueda.reservar("Pera"),"reserva la pera")
	g.rueda.cancelar()
	ok(g.vida.state.bag.has("Pera") and g.rueda.reservado=="","cancelar devuelve lo reservado")
	g.rain=true
	g.vecinos.empezar()
	ok(g.vecinos.fase=="techo","con lluvia busca techo antes de salir")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.4).timeout
	quit(fallas)
