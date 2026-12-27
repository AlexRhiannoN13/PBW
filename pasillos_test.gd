extends SceneTree
func _initialize():call_deferred("run")
func run():
	var g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.act("Inicio")
	g.set_process(false)
	var ok=true
	for actor in [g.mora,g.luma]:
		for pair in g.world.doors:
			var p=pair[0].global_position
			var axis=Vector3.RIGHT if abs(p.z)<.1 else Vector3.BACK
			for s in [-1,1]:
				var from=p+axis*s*1.15+Vector3.UP*.055
				var to=p-axis*s*1.15+Vector3.UP*.055
				actor.position=from
				for b in g.home.blocks:
					var d=to-b[0].global_position
					if abs(d.x)<b[1].x*.5+.32 and abs(d.z)<b[1].y*.5+.32:print("bloqueo ",to," ",b[0].global_position," ",b[1])
				var walked=actor.go(to,true)
				for frame in 45:
					g.world.tick(.03)
					actor.tick(.03,.03*frame,false)
					if actor.path.is_empty():break
				walked=walked and actor.position.distance_to(to)<.18
				print("Luma " if actor.cat else "Mora ",p," ",s," ",walked," ",actor.position)
				ok=ok and walked
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.45).timeout
	g.free()
	quit(0 if ok else 1)
