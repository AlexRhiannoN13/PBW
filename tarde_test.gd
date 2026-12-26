extends SceneTree
var g
func _initialize():call_deferred("run")
func reload_game():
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
	assert(not FileAccess.file_exists("user://mora6_0.json"))
	var a=reload_game()
	var v=g.vida
	var name="Pizza de Mora"
	assert(a.missing(name).size()==4)
	a.start(name)
	assert(a.d.recipe=="")
	v.state.basket=a.missing(name)+["Short","Sal"]
	g.mora.position=Vector3(1,.055,38.3)
	v.checkout()
	for i in 180:g._process(.033)
	assert(a.d.due)
	a=reload_game()
	assert(a.d.due)
	a.pay(50)
	a=reload_game()
	v=g.vida
	assert(v.state.paid)
	v.receive(true)
	v.receive(true)
	assert(v.state.stock.size()==12)
	a.start(name)
	for i in 3:a.advance()
	a.advance()
	a.advance()
	a.advance()
	assert(a.d.wait>0)
	a=reload_game()
	assert(a.d.stage==6 and a.d.wait>0)
	a.cancel()
	a.cancel()
	assert(g.vida.state.stock.size()==12)
	a.start(name)
	for i in a.RECIPES["Pizza de Mora"][1].size():
		a.advance()
		a.tick(15.)
	assert(g.vida.state.plate=="servido" and g.vida.state.stock.size()==4)
	a.load_wash("Short")
	a.cycle()
	a.tick(23)
	a=reload_game()
	assert(a.d.wash=="Húmeda")
	a.cycle()
	g.rain=true
	a.tick(10.)
	assert(a.d.left>6)
	a=reload_game()
	a.tick(60)
	a.finish()
	a.finish()
	assert(g.vida.state.stock.count("Short")==1)
	for i in 2:
		g.vida.games.shoot(i,true)
		for j in 155:g.vida.games.tick(.02)
	assert(a.d.goals==1 and a.d.baskets==1)
	g.mora.position=Vector3(-8,.055,66)
	g.luma.position=Vector3(-7,.055,66)
	g.vida.state.cart=true
	g.furniture.data=[{"k":1,"x":-6.,"y":.01,"z":65.,"c":1,"r":0.}]
	a=reload_game()
	assert(g.mora.position.z>65 and g.luma.position.z>65 and g.vida.state.cart and g.furniture.nodes.size()==1)
	g.mora.position=Vector3(8.3,.055,25.)
	for h in [11,21]:
		g.hour=h
		for r in [6,9,11]:
			g.radius=r
			for i in 36:
				g.yaw=TAU*i/36
				g.camera(1.)
				assert(g.mora.visible and not g.cam.is_position_behind(g.mora.position))
	g.vida.games.race()
	g.vida.games.tick(.2)
	g.vida.close()
	for player in [g.sound.music,g.sound.fx,g.sound.weather,g.channel.audio]:player.stop()
	await create_timer(.8).timeout
	print("TARDE OK")
	quit()
