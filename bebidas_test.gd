extends SceneTree
var g
func _initialize():call_deferred("run")
func open_game():
	if g:
		g.save()
		assert(g.last_ok)
		g.free()
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.act("Inicio")
	g.set_process(false)
	return g.vida.afternoon
func run():
	create_timer(70).timeout.connect(quit.bind(1))
	var a=open_game()
	a.restore({"schema":2,"recipe":"Licuado","stage":4,"reserved":["Banana","Leche"]})
	assert(a.d.stage==7)
	a.cancel()
	for fruit in a.FRUITS:
		a.d.blend=[fruit,"Agua"]
		g.vida.state.bag.append_array(a.missing("Licuado"))
		var count=g.vida.state.bag.size()+g.vida.state.stock.size()
		a.start("Licuado")
		assert(a.d.reserved==[fruit,"Agua"])
		a.cancel()
		assert(count==g.vida.state.bag.size()+g.vida.state.stock.size())
		print(fruit," + Agua OK")
	a.toggle_fruit("Pera")
	a.toggle_fruit("Frutilla")
	assert(a.d.blend==["Naranja","Pera","Frutilla","Agua"])
	a.start("Licuado")
	g.vida.close()
	for i in 9:
		var key=g.house.workstation()
		g.tapped(key,Vector2.ZERO)
		for j in 600:
			g._process(.05)
			if a.d.stage>i:break
		print(i," ",key," ",a.d.stage," ",a.d.wait)
		assert(a.d.stage==i+1)
		if i==7:
			a=open_game()
			g._process(.1)
			assert(a.d.wait>0 and g.house.pieces.visible)
			var rot=g.house.pieces.rotation.y
			g._process(.1)
			assert(rot!=g.house.pieces.rotation.y)
			for j in 90:g._process(.05)
			assert(not g.house.pieces.visible and g.house.smoothie.visible)
	assert(a.d.dirty_jar and g.vida.state.plate=="servido")
	a=open_game()
	g.interact("Comedor")
	for j in 40:g._process(.05)
	assert(g.vida.juice.scale.y<.2 and g.vida.state.plate=="servido")
	for j in 50:g._process(.05)
	assert(g.vida.state.plate=="sucio")
	for j in 5:
		g.interact("Bacha")
		g._process(.05)
		assert(g.home.items.Batidora.get_node("Jarra").visible==(j==4))
	assert(not a.d.dirty_jar and g.vida.state.plate=="limpio")
	g.vida.store_dish()
	g.hold("Pera")
	g.rooms.interact("Bacha")
	g.rooms.interact("Tabla")
	g.rooms.interact("Batidora")
	assert(g.held=="" and not g.rooms.pear.visible and a.d.stage==3 and a.d.recipe=="Licuado")
	a.cancel()
	assert(g.vida.state.stock.has("Pera"))
	print("BEBIDAS OK")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.5).timeout
	g.free()
	quit()
