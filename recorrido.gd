extends SceneTree
var g
func _initialize():call_deferred("run")
func tap(btn):
	await process_frame
	for i in 2:
		var e=InputEventScreenTouch.new()
		e.position=btn.get_global_rect().get_center()
		e.pressed=i==0
		root.push_input(e,true)
		await process_frame
func walk():
	for j in 1200:
		g._process(.033)
		if g.mora.path.is_empty():break
	assert(g.mora.path.is_empty())
func run():
	root.size=Vector2i(1280,720)
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.act("Inicio")
	await process_frame
	var v=g.vida
	print("HUD ",v.pause_button.get_global_rect(),v.bag_button.get_global_rect())
	for n in g.mora.body.find_children("*","MeshInstance3D",true,false):
		if n.name=="Cara":assert(n.mesh is ArrayMesh)
	print("faces ",v.faces.size())
	await tap(v.pause_button)
	assert(paused)
	var t=g.time
	await process_frame
	assert(g.time==t)
	await tap(g.sheet.find_children("*","Button",true,false)[0])
	assert(not paused)
	g.set_process(false)
	g.act("Editar")
	v.tint(0,4)
	# La cara queda exactamente del tono elegido.
	var tone=g.mora.head.get_node("Cara").mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR][0]
	assert(absf(tone.r-Color(v.SKIN[4]).r)<.02 and absf(tone.g-Color(v.SKIN[4]).g)<.02)
	v.finish_editor()
	g.act("Primera")
	g._process(.033)
	# Desde 0.10.0 en primera persona no se ve ninguna parte de Mora.
	assert(not g.mora.head.is_visible_in_tree() and not g.mora.limbs[0].is_visible_in_tree())
	g.act("Primera")
	g._process(.033)
	assert(g.mora.head.is_visible_in_tree() and g.mora.limbs[0].is_visible_in_tree())
	for k in ["Calle","Plaza","Heladería","Café","Veterinaria","Súper"]:
		v.mapa()
		v.go(k)
		walk()
		print(k," ",g.mora.position)
		assert(g.mora.position.distance_to(g.city.DEST[k])<.7)
	for key in g.city.SECTORES:
		g.tapped(key,Vector2.ZERO)
		walk()
		assert(g.sheet and g.mora.position.distance_to(g.city.sections[key])<.5)
		v.add(key,g.city.SECTORES[key][0])
		v.close()
	v.cash()
	walk()
	for j in 1200:
		if v.scanning:break
		g._process(.05)
	assert(v.scanning)
	scan_all()
	assert(v.afternoon.d.due and not v.state.paid)
	v.afternoon.pay(0)
	assert(v.state.paid)
	v.receive(false)
	assert(v.state.bag.size()==9)
	g.act("Cocina")
	walk()
	assert(g.rooms.room=="Cocina")
	v.bag()
	v.unpack()
	v.close()
	g.interact("Heladera")
	v.kitchen()
	v.ingredient("Pera")
	v.ingredient("Leche")
	v.start_cook()
	for j in 90:g._process(.033)
	v.serve()
	g.interact("Comedor")
	for j in 130:g._process(.033)
	assert(v.state.plate=="sucio")
	g.interact("Bacha")
	v.store_dish()
	assert(g.store.read_save().city.stock.size()==13)
	for player in [g.sound.music,g.sound.fx,g.sound.weather,g.channel.audio]:player.stop()
	await create_timer(.7).timeout
	print("CIUDAD OK")
	quit()

# Pasa cada producto por el lector con el dedo.
func scan_all():
	for i in 400:
		if g.caja.fase()!="cinta":break
		g._process(.05)
		if g.caja.pos.x>124.:continue
		for step in 3:
			var e=InputEventScreenTouch.new() if step!=1 else InputEventScreenDrag.new()
			if step!=1:e.pressed=step==0
			e.position=g.caja.at(g.caja.pos if step==0 else Vector2(40,54))
			g._input(e)
