extends SceneTree
func _initialize():call_deferred("run")
func run():
	var g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.act("Inicio")
	var ok=true
	var oven=g.home.items.Horno
	for n in g.rooms.roots.Cocina.find_children("*","MeshInstance3D",true,false):
		var bounds=n.global_transform*n.get_aabb()
		assert(not bounds.intersects(AABB(oven.position+Vector3(-.53,1.32,-.67),Vector3(1.06,.26,1.34))))
	print("Hornallas sin vegetación superpuesta")
	for x in g.world.X:
		var p=Vector3(g.world.X[x],.055,-4.)
		var reachable=g.world.zone(p)==x and g.mora.go(p) and g.mora.path[-1].distance_to(p)<.6
		print(x," ",p," ",reachable," ",g.mora.path[-1] if g.mora.path.size() else null)
		ok=ok and reachable
	for k in ["Lavadora","Tendedero","Bacha","Tabla","Batidora","Heladera","Microondas","Horno"]:
		var p=g.city.sections[k]
		var reachable=g.mora.go(p) and g.mora.path[-1].distance_to(p)<.46
		print(k," ",p," ",reachable)
		ok=ok and reachable
	for k in g.house.goals:
		var p=g.house.goals[k]
		var route=g.house.graph.get_id_path(Vector2i(48,12),Vector2i(roundi(p.x*5),roundi(p.z*5)))
		print(k," ",p," ",route.size())
		ok=ok and not route.is_empty()
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.5).timeout
	g.free()
	quit(0 if ok else 1)
