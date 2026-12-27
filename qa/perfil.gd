extends SceneTree
func _initialize():call_deferred("run")
func run():
	var g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.act("Inicio")
	if OS.get_cmdline_user_args().has("5"):
		g.hold("Osito")
		g.look.outfit.bow=true
		g.look.outfit.printed=true
		g.rain=true
		g.studio.image.set_pixel(1279,799,Color.RED)
		g.studio.dirty=true
		g.decor.shape=2
		g.home.items.Mesa.position.x=2.5
	else:
		var chef=g.vida.afternoon
		g.vida.state.bag.append("Banana")
		g.vida.state.stock.assign(chef.RECIPES["Pizza de Mora"][0])
		chef.start("Pizza de Mora")
		for i in 3:chef.advance()
	g.save()
	print("SAVE ",g.last_ok)
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.5).timeout
	g.free()
	quit()
