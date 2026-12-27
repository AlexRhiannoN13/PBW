extends SceneTree

func _initialize():
	call_deferred("test")

func test():
	create_timer(20).timeout.connect(quit.bind(1))
	var g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.act("Inicio")
	var w=g.world
	var tree=w.close_trees[0]
	g.mora.position=tree.global_position+Vector3(0,.055,-3.)
	var camera=tree.global_position+Vector3(0,5,3)
	var mats={}
	for mesh in tree.find_children("*","MeshInstance3D",true,false):mats[mesh]=mesh.material_override
	var look=func(eye):
		g.cam.position=eye
		g.cam.look_at(g.mora.position+Vector3.UP*.8)
		for i in 20:g.sight.update(g,false,.05)
	look.call(camera)
	assert(g.sight.opacity(tree)<.1)
	look.call(g.mora.position+Vector3(0,3,-5))
	assert(g.sight.opacity(tree)==1.)
	for mesh in mats:assert(mesh.material_override==mats[mesh])
	for p in [Vector3(0,.055,3.21),Vector3(0,.055,-12.81),Vector3(-31,.055,0),Vector3(31,.055,0)]:
		g.mora.position=p
		g.center=p+Vector3.UP*.8
		for angle in 8:
			g.yaw=angle*PI/4
			g.camera(.2)
			assert(g.house.shell.visible)
			for n in w.canopy:
				assert(n.visible)
				for m in n.find_children("*","MeshInstance3D",true,false):assert(m.layers!=0)
	for k in ["Mesa","Comedor","Tabla"]:
		var table=g.home.items[k]
		g.mora.position=table.global_position+Vector3(0,.055,1. if table.global_position.z<0 else -1.)
		g.center=g.mora.position+Vector3.UP*.8
		for angle in 8:
			g.yaw=angle*PI/4
			g.camera(.2)
			assert(not g.house.shell.visible)
			for mesh in table.find_children("*","MeshInstance3D",true,false):assert(mesh.layers!=0)
	print("CÁMARA OK")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.45).timeout
	g.free()
	quit()
