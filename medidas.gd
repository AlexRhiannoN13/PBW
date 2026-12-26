extends SceneTree
func _initialize():call_deferred("run")
func run():
	var g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	var grid=g.mora.graph
	var areas=[0,0,0,0]
	for i in range(grid.region.position.x,grid.region.end.x):
		for j in range(grid.region.position.y,grid.region.end.y):
			if grid.is_point_solid(Vector2i(i,j)):continue
			areas[0]+=1
			if j>=16 and j<67:areas[1]+=1
			if j>=110 and j<170 and i<25:areas[2]+=1
			if j>=185 and j<(335 if grid.region.end.y>300 else 275) and i>=(-105 if grid.region.end.y>300 else -65) and i<25:areas[3]+=1
	for n in areas:print("area ",n*.04)
	for player in [g.sound.music,g.sound.fx,g.sound.weather,g.channel.audio]:player.stop()
	await create_timer(.8).timeout
	quit()
