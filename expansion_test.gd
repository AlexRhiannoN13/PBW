extends SceneTree
var g
func _initialize():call_deferred("run")
func run():
	create_timer(50).timeout.connect(quit.bind(1))
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.act("Inicio")
	var life=g.vida
	life.state.bag=["Pera","Pera","Leche"]
	var original=life.state.stock.size()
	life.bag()
	life.toggle_choose()
	life.pick_stack("Pera")
	life.pick_stack("Leche")
	life.transfer()
	life.transfer()
	assert(life.state.bag==["Pera"] and life.state.stock.size()==original+2)
	g.close_panel()
	var c=g.city
	assert(c.bells.size()==10)
	for street in c.bells:
		var k=c.bells[street]
		var r=c.residents[k]
		var m=g.mora
		m.go(r.home)
		assert(m.path.size()>0 and m.path[-1].distance_to(r.home)<.25)
		for v in m.path:assert(not m.graph.is_point_solid(Vector2i(roundi(v.x*5),roundi(v.z*5))))
		m.position=m.path[-1]
		m.path.clear()
		c.call_home(street)
		# Si había salido, vuelve caminando hasta su puerta.
		for i in 4000:
			c.tick(.05,g.vida)
			if r.actor[0].position.distance_to(r.door)<.3:break
		assert(r.actor[0].position.distance_to(r.door)<.3)
	g.rueda.saludar("Paz")
	g.save()
	assert(g.last_ok)
	g.vecinos.conocidos.clear()
	g.load_state()
	assert(g.vecinos.conocidos.has("Paz") and g.mora.position.z>90)
	for size in [Vector2i(1280,720),Vector2i(720,1280)]:
		root.size=size
		await process_frame
		g.vida.state.bag=["Pera","Leche","Banana","Frutilla"]
		g.rueda.abrir()
		for i in 20:await process_frame
		var rects=[]
		for b in g.sheet.get_children():
			if not b is Button:continue
			var rect=b.get_global_rect()
			if not g.hud.get_global_rect().encloses(rect):print(b.text," ",rect," ",g.hud.get_global_rect())
			assert(g.hud.get_global_rect().encloses(rect))
			for other in rects:if rect.intersects(other):print("CHOCA ",b.text," ",rect," ",other)
			for other in rects:assert(not rect.intersects(other))
			rects.append(rect)
		assert(rects.size()==9)
		g.close_panel()
	print("EXPANSIÓN OK")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.4).timeout
	quit()
