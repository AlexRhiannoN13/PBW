extends SceneTree

var g
func _initialize():call_deferred("run")
func load_game():
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.act("Inicio")

func step(count):
	for i in count:g._process(.04)

func press(k):
	for button in g.sheet.find_children("*","Button",true,false):
		if button.text==k:
			button.pressed.emit()
			return
	assert(false,k)

func run():
	create_timer(45).timeout.connect(quit.bind(1))
	load_game()
	g.mora.position=g.city.sections.Microondas
	g.interact("Microondas")
	step(15)
	assert(g.house.microwave_door.rotation.y< -1.5)
	g.interact("Microondas")
	step(15)
	assert(g.house.microwave==0)
	g.vida.state.plate="servido"
	g.vida.state.meal=["Pizza de Mora","Pizza de Mora"]
	g.vida.refresh()
	g.interact("Microondas")
	step(15)
	g.interact("Microondas")
	assert(g.vida.tray.get_parent()==g.house.turntable)
	press("12 s")
	step(6)
	assert(g.house.remaining==12. and not g.house.light_panel.visible)
	step(35)
	assert(g.house.remaining<12. and g.house.light_panel.visible and g.house.hum.playing)
	assert(g.house.display.text=="0:11")
	g.save()
	var left=g.house.remaining
	g.free()
	load_game()
	assert(abs(g.house.remaining-left)<.01 and g.house.microwave==3 and g.vida.tray.get_parent()==g.house.turntable)
	g.interact("Microondas")
	press("Detener")
	step(14)
	g.interact("Microondas")
	press("3 s")
	step(110)
	assert(g.house.microwave==4 and not g.house.hum.playing)
	g.interact("Microondas")
	step(10)
	assert(g.house.warm>0 and g.house.steam[0].visible and g.vida.tray.get_parent()==g.home.items.Comedor)
	print("MICROONDAS OK")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.45).timeout
	g.free()
	quit()
