extends SceneTree
var g
func _initialize():call_deferred("run")
func boot():
	if g:
		g.save()
		g.free()
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.act("Inicio")
	g.set_process(false)
	g.mora.position=g.city.sections.Horno
	return g.house.stove
func run():
	create_timer(40).timeout.connect(quit.bind(1))
	var stove=boot()
	g.interact("Horno")
	assert(g.sheet)
	for i in 4:
		stove.toggle(i)
		g._process(.03)
		for j in 4:assert(stove.fires[j].visible==(j<=i))
	stove.toggle(5)
	var chef=g.vida.afternoon
	g.vida.state.bag.append_array(chef.missing("Hamburguesa"))
	chef.start("Hamburguesa")
	for i in 3:chef.advance()
	g._process(.05)
	assert(stove.pan.visible and stove.fires[3].visible and stove.clouds[8].visible)
	stove.toggle(4)
	stove.toggle(3)
	var wait=chef.d.wait
	chef.tick(5.)
	assert(chef.d.wait==wait)
	stove=boot()
	chef=g.vida.afternoon
	assert(chef.d.hood and not chef.d.fires[3] and chef.d.wait==wait)
	stove.toggle(3)
	g._process(.04)
	assert(stove.clouds[0].visible and not stove.clouds[8].visible)
	chef.tick(6.)
	g.house.prepare()
	for i in 60:
		g._process(.05)
		g.chef.assist()
		if g.house.practice>.45 and g.house.practice<.65:break
	assert(g.house.sandwich[1].position.y>.48)
	for i in 18:g._process(.05)
	assert(chef.d.stage==4 and absf(g.house.sandwich[1].rotation.x)>3.)
	chef.cancel()
	print("Cuatro fuegos, pausa, persistencia, extracción y vuelta OK")
	chef.restore({"recipe":"Fideos","schema":3,"stage":4,"wait":1.})
	g._process(.03)
	assert(chef.d.stage==6 and stove.bubbles[0].visible)
	chef.cancel()
	chef.restore({"recipe":"Pizza de Mora","schema":4,"stage":14,"wait":5.})
	stove.toggle(6)
	chef.tick(12.)
	assert(chef.d.wait==5 and not chef.heat.visible)
	stove.toggle(6)
	chef.tick(6.)
	stove.toggle(6)
	chef.tick(23.)
	assert(chef.d.wait==0 and chef.d.over==0)
	print("Migración de hervor y apagado de horno OK")
	for player in g.sound.motors.values():player.stop()
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.5).timeout
	g.free()
	quit()
