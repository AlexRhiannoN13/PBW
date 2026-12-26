extends SceneTree
func _initialize():call_deferred("run")
func run():
	var g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.act("Inicio")
	var chef=g.vida.afternoon
	assert("Banana" in g.vida.state.bag)
	assert(chef.d.recipe=="Pizza de Mora" and chef.d.stage==6 and chef.d.wait>0)
	chef.cancel()
	assert(chef.missing("Pizza de Mora").is_empty())
	g.save()
	assert(g.last_ok)
	print("PARTIDA 15 OK")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.4).timeout
	quit()
