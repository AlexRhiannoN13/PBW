extends SceneTree
var g
func _initialize():call_deferred("run")
func restart():
	if g:
		g.save()
		assert(g.last_ok)
		g.free()
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.act("Inicio")
	g.set_process(false)
	return g.vida
func run():
	create_timer(35).timeout.connect(quit.bind(1))
	var v=restart()
	g.mora.position=g.city.sections.Bacha
	g.furniture.design("Piso")
	g.furniture.preview_style(3,1)
	g.furniture.save_style(false)
	v.state.plate="sucio"
	v.refresh()
	for i in 5:g.interact("Bacha")
	for i in 40:g._process(.04)
	v=restart()
	assert(g.home.finishes.Piso[0][0].material_override==g.furniture.sample(3,1))
	assert(v.state.drying>3 and v.state.drying<4 and v.tray.get_parent()==v.rack)
	print("Acabado y vajilla húmeda recuperados ",v.state.drying)
	for i in 130:g._process(.04)
	v.collect_dish()
	v=restart()
	assert(v.state.collected and v.tray.get_parent()==g.mora)
	v.store_dish()
	await create_timer(1.6).timeout
	assert(not v.tray.visible and abs(v.cupboard.position.x-.51)<.01)
	print("Vajilla en mano recuperada, guardada, puerta cerrada")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.5).timeout
	g.free()
	quit()
