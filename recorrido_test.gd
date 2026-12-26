extends SceneTree

func _initialize():
	call_deferred("test")

func test():
	create_timer(30).timeout.connect(quit.bind(1))
	var g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.act("Inicio")
	for actor in [g.mora,g.luma]:
		for x in [-14.,0.,6.,19.]:
			actor.position=Vector3(x,.055,12.8)
			actor.stick=Vector2.DOWN
			actor.tick(.4,0,false)
			assert(actor.position.z<13.4)
			actor.stick=Vector2.ZERO
			assert(actor.go(Vector3(x,.055,14.4),true))
			var crossed=false
			for i in 1800:
				var before=actor.position
				g.house.entrance.tick(.04)
				actor.tick(.04,i*.04,false)
				if before.z<=13.4 and actor.position.z>13.4:
					assert(abs(actor.position.x-9.6)<1.4)
					crossed=true
				if actor.path.is_empty():break
			assert(crossed and actor.position.z>14.)
	print("CERCAS OK")
	g.house.upper=true
	g.mora.position=g.house.goals.Bajar
	g.tapped("Pesas",Vector2.ZERO)
	assert(g.busy=="Pesas")
	for i in 300:
		g._process(.025)
		var pos=g.mora.position
		assert(Vector2(pos.x,pos.z).distance_to(Vector2(12.26,1.84))>.88)
		if g.house.activity=="Pesas":break
		assert(not g.house.dumbbells[0].visible)
	assert(g.house.activity=="Pesas" and g.mora.position.distance_to(g.house.goals.Pesas)<.15)
	print("PESAS OK")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.45).timeout
	g.free()
	quit()
