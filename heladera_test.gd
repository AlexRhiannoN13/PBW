extends SceneTree
func _initialize():call_deferred("run")
func run():
	create_timer(26).timeout.connect(quit.bind(1))
	var g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.act("Inicio")
	var v=g.vida
	g.mora.position=g.city.sections.Heladera
	g.rooms.interact("Heladera")
	await create_timer(.55).timeout
	assert(g.rooms.fridge.rotation.y< -1.6)
	var count=v.products.get_child_count()
	assert(count==5)
	v.begin_take()
	v.take_stack("Pera")
	v.take_stack("Tomate")
	v.take_stack("Leche")
	v.take_stack("Tomate")
	v.withdraw()
	v.withdraw()
	assert(v.state.bag==["Pera","Leche"] and v.products.get_child_count()==count-2)
	await create_timer(2.).timeout
	assert(not g.rooms.open and abs(g.rooms.fridge.rotation.y)<.01)
	assert(g.store.read_save().city.bag==["Pera","Leche"])
	v.put("Pera")
	v.put("Pera")
	assert(v.state.stock.count("Pera")==1 and v.products.get_child_count()==count-1)
	assert(g.store.read_save().city.bag==["Leche"])
	print("HELADERA OK · abrir, seleccionar, desmarcar, retirar, cerrar, devolver y persistir")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.5).timeout
	g.free()
	quit()
