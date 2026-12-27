extends SceneTree
# Una partida con objetos encimados, dentro de paredes o en puertas se acomoda sin perder datos.
var fails=0
func _initialize():call_deferred("run")
func check(ok,text):
	if not ok:
		fails+=1
		print("FALLA ",text)
func open():
	var g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	return g
func close(g):
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.4).timeout
	g.free()
func run():
	create_timer(60).timeout.connect(quit.bind(1))
	var file="user://mora6_0.json"
	var g=open()
	g.act("Inicio")
	g.furniture.data=[{"k":1,"x":13.,"y":0.,"z":-1.,"r":0.,"c":2,"finish":1,"upper":false},{"k":5,"x":13.,"y":.83,"z":-1.,"r":0.,"c":1,"upper":false}]
	g.furniture.refresh()
	g.save()
	var data=JSON.parse_string(FileAccess.get_file_as_string(file))
	await close(g)
	# Partida sana: nada se mueve, ni siquiera un poco.
	g=open()
	g.act("Inicio")
	for k in g.MOVABLE:check(g.home.items[k].position.distance_to(Vector3(data.items[k][0],data.items[k][1],data.items[k][2]))<.001,k+" se movió sin motivo")
	check(absf(g.furniture.data[0].x-13.)<.001 and absf(g.furniture.data[0].z+1.)<.001,"mueble válido se movió")
	check(not FileAccess.file_exists("user://mora6_0_original_plano18.json"),"copia innecesaria")
	var oven=g.home.items.Horno.position
	var door=g.world.doors[3][0].global_position
	await close(g)
	# Partida dañada.
	var bad=data.duplicate(true)
	bad.items.Maceta=[oven.x,.034,oven.z]
	bad.items.Puf=[6.,.034,-6.]
	bad.items.Nido=[door.x,.034,door.z]
	bad.items.Pelota=[90.,.034,-90.]
	bad.mora=[24.,.055,-11.9]
	bad.added[0].x=oven.x
	bad.added[0].z=oven.z
	bad.added[1].x=oven.x
	bad.added[1].z=oven.z
	var f=FileAccess.open(file,FileAccess.WRITE)
	f.store_string(JSON.stringify(bad))
	f.close()
	var hash=FileAccess.get_sha256(file)
	g=open()
	g.act("Inicio")
	for k in ["Maceta","Puf","Nido","Pelota"]:
		var n=g.home.items[k]
		check(g.home.allowed(n.position,n,.6 if k!="Pelota" else .19),k+" quedó en un lugar inválido "+str(n.position))
	check(g.home.items.Maceta.position.distance_to(oven)<4.5,"la maceta se fue lejos")
	check(g.home.items.Maceta.position.x>18. and g.home.items.Maceta.position.z<3.2,"la maceta salió de la cocina")
	check(g.home.allowed(g.mora.position,null,.28),"Mora quedó trabada")
	check(g.furniture.data.size()==2 and int(g.furniture.data[0].c)==2 and int(g.furniture.data[0].finish)==1,"se perdieron datos del mueble")
	check(absf(g.furniture.data[0].x-g.furniture.data[1].x)<.001,"lo apoyado no acompañó a la mesa")
	check(FileAccess.get_sha256("user://mora6_0_original_plano18.json")==hash,"no se guardó la partida original intacta")
	# Desde donde quedó, se llega a los lugares de la cocina.
	for k in ["Heladera","Horno","Bacha"]:
		check(not g.mora.graph.get_id_path(g.mora.near(g.mora.position),g.mora.near(g.city.sections[k])).is_empty(),"no se llega a "+k)
	g.save()
	check(g.last_ok,"no guardó")
	await close(g)
	print("RESTAURACIÓN OK" if fails==0 else "FALLA total %d"%fails)
	quit(1 if fails else 0)
