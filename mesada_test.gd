extends SceneTree
var g
func _initialize():call_deferred("run")
func load_game():
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.act("Inicio")

func run():
	create_timer(30).timeout.connect(quit.bind(1))
	load_game()
	var f=g.furniture
	var micro=g.home.items.Microondas
	var original=micro.position
	var target=Vector3(16.4,0,1.55)
	f.begin(24)
	f.command("Girar")
	f.command("Girar")
	f.move(target)
	assert(f.valid)
	f.command("Listo")
	g.vida.state.plate="servido"
	g.vida.state.meal=["Pizza de Mora","Pizza de Mora"]
	g.vida.refresh()
	g.interact("Microondas")
	g.interact("Microondas")
	g.house.heat_for(12)
	for i in 20:g._process(.04)
	var remaining=g.house.remaining
	f.start_fixture("Microondas",true)
	f.move(Vector3(20.,0,1.))
	assert(not f.valid)
	f.move(target)
	assert(f.valid)
	f.command("Listo")
	assert(micro.position.distance_to(target)<.02)
	assert(f.nodes[0].position.distance_to(original)<.02)
	f.history(true)
	assert(micro.position.distance_to(original)<.02)
	f.history(false)
	assert(micro.position.distance_to(target)<.02)
	f.start_fixture("Microondas")
	f.move(Vector3(16.4,0,.3))
	assert(f.valid)
	f.command("Listo")
	assert(f.preview==null and g.last_ok)
	var location=micro.position
	assert(location.distance_to(target)>1.)
	g.free()
	load_game()
	assert(g.home.items.Microondas.position.distance_to(location)<.01)
	assert(g.furniture.nodes[0].position.distance_to(original)<.01)
	assert(g.home.items.Microondas.has_node("Base"))
	assert(g.vida.tray.get_parent()==g.house.turntable and g.house.microwave==3)
	assert(absf(remaining-g.house.remaining)<.01)
	for i in 320:g._process(.04)
	assert(g.house.microwave==4)
	g.interact("Microondas")
	assert(g.house.warm>0 and g.vida.tray.get_parent()==g.home.items.Comedor)
	print("MESADA OK")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.5).timeout
	g.free()
	quit()
