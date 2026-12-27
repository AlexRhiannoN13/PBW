extends SceneTree
# La cocina de cualquier versión anterior se recupera al fondo y sin superposiciones.
var g
var fallas=0
func _initialize():call_deferred("run")
func check(ok_now,label):
	if not ok_now:
		fallas+=1
		print("FALLA ",label)
func encimados(f):
	var out=[]
	var keys=f.EQUIPMENT.keys()
	for i in keys.size():
		var a=g.home.items[keys[i]]
		var half=f.EQUIPMENT[keys[i]].rotated(a.rotation.y).abs()*.5
		for pair in g.home.blocks:
			if pair[0]==a:continue
			var q=pair[0].global_position-a.global_position
			if absf(q.x)<half.x+pair[1].x*.5-.16 and absf(q.z)<half.y+pair[1].y*.5-.16:out.append(keys[i]+" con "+str(pair[0].name))
	return out
func cargar(places,plano=18):
	g.save()
	var d=g.store.read_save()
	d.plano=plano
	for k in places:d.cocina16[k]=[places[k][0],places[k][1],places[k][2] if places[k].size()>2 else 0.]
	g.store.write_save(d)
	g.queue_free()
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
func run():
	create_timer(55).timeout.connect(quit.bind(124))
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.act("Inicio")
	var f=g.furniture
	var home=f.fabrica.duplicate(true)
	for version in 3:
		var places={}
		for k in f.OLD_KITCHEN:
			var list=f.OLD_KITCHEN[k]
			places[k]=list[mini(version,list.size()-1)]
		cargar(places,17 if version==0 else 18)
		await process_frame
		f=g.furniture
		for k in places:check(Vector2(g.home.items[k].position.x-home[k][0],g.home.items[k].position.z-home[k][1]).length()<.02,"%s de la disposición %d quedó en %s"%[k,version,g.home.items[k].position])
		check(encimados(f).is_empty(),"encimados "+str(encimados(f)))
	# Una sola cosa movida a mano: se respeta y las demás van al fondo.
	var mixed={}
	for k in f.OLD_KITCHEN:mixed[k]=f.OLD_KITCHEN[k][1]
	mixed.Microondas=[29.2,-8.4,-PI/2]
	cargar(mixed)
	await process_frame
	check(g.home.items.Microondas.position.distance_to(Vector3(29.2,0,-8.4))<.05,"no respeta lo movido "+str(g.home.items.Microondas.position))
	check(g.home.items.Horno.position.z<-11. and g.home.items.Bacha.position.z<-11.,"lo demás no fue al fondo")
	# Algo encima de la mesa del comedor vuelve a su lugar.
	mixed.Tabla=[24.2,-2.1]
	cargar(mixed)
	await process_frame
	check(g.home.items.Tabla.position.z<-11.,"queda sobre la mesa")
	print("COCINAS ","OK" if fallas==0 else "CON FALLAS")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.4).timeout
	quit(mini(fallas,100))
