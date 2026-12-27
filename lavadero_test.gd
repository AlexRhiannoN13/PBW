extends SceneTree
var g
func _initialize():call_deferred("run")
func approach(a):
	a.walk_to_load()
	assert(not g.mora.path.is_empty())
	for i in 1000:
		g._process(.05)
		if g.busy=="":break
	print(a.destination()," ",g.mora.position," ",a.nearby())
	assert(g.sheet and a.nearby())
func run():
	create_timer(45).timeout.connect(quit.bind(1))
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.act("Inicio")
	var a=g.vida.afternoon
	approach(a)
	a.door()
	a.load_wash("Pijama")
	a.cycle()
	a.door()
	a.cycle()
	a.tick(23)
	g.interact("Lavadora")
	a.door()
	a.cycle()
	approach(a)
	a.cycle()
	a.tick(50)
	g.interact("Tendedero")
	a.cycle()
	a.cycle()
	approach(a)
	a.cycle()
	assert(a.d.garment=="" and not is_instance_valid(a.cloth))
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.5).timeout
	g.free()
	print("RUTA LAVADERO OK")
	quit()
