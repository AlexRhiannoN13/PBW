extends SceneTree
# Oclusión por silueta y toque a través de lo atenuado, para cualquier objeto del mundo.
var g
var fails=0
func _initialize():call_deferred("test")
func check(ok,text):
	if not ok:
		fails+=1
		print("FALLA ",text)
func look(eye,rounds=24):
	g.cam.position=eye
	g.cam.look_at(g.mora.position+Vector3.UP*.8)
	for i in rounds:g.sight.update(g,false,.05)
func test():
	create_timer(90).timeout.connect(quit.bind(1))
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.act("Inicio")
	var s=g.sight
	var spot=Vector3(-7,.055,21.6)
	g.mora.position=spot
	look(spot+Vector3(0,2.4,7))
	# Un objeto nuevo, sin registro ni nombre conocido, con cada forma de armarlo.
	var crate=Node3D.new()
	g.home.add_child(crate)
	crate.global_position=spot+Vector3(0,0,1.8)
	g.home.box(crate,0,1.,0,2.2,2.,.4,"cc8844")
	var knob=g.home.pod(crate,.9,1.9,0,.3,.3,.3,"ffffff")
	look(spot+Vector3(0,2.4,7))
	check(s.opacity(crate)<.1,"objeto nuevo tapa y no se atenúa")
	check(knob.material_override.albedo_color.a<.2,"una parte del objeto quedó opaca")
	check(not s.solid(knob),"objeto atenuado sigue recibiendo el toque")
	# Pintar un objeto atenuado conserva el color nuevo.
	var red=g.home.paint("ff0000")
	knob.material_override=red
	look(spot+Vector3(0,2.4,7),4)
	look(spot+Vector3(0,2.4,-7))
	check(s.opacity(crate)==1. and knob.material_override==red,"no recuperó su material")
	check(s.solid(knob),"objeto opaco dejó de recibir el toque")
	# Mover un objeto actualiza la oclusión.
	crate.global_position=spot+Vector3(9,0,1.8)
	look(spot+Vector3(0,2.4,7),80)
	check(s.opacity(crate)==1.,"objeto movido sigue atenuado")
	crate.global_position=spot+Vector3(0,0,1.8)
	look(spot+Vector3(0,2.4,7),80)
	check(s.opacity(crate)<.1,"objeto movido delante no se atenúa")
	crate.free()
	look(spot+Vector3(0,2.4,7))
	# MultiMesh: solo se atenúa la instancia que tapa y vuelve a su lugar exacto.
	# Sin pantalla el motor no guarda las instancias: ese caso corre con xvfb.
	if DisplayServer.get_name()=="headless":print("OMITIDO MultiMesh, necesita pantalla")
	else:await multimesh(spot)
	# Tocar a Mora desde cualquier lado de la casa: nada atenuado se interpone.
	for p in [Vector3(4.5,.055,4.),Vector3(24.,.055,4.4),Vector3(20.37,.055,6.6),Vector3(0,.055,-4.),Vector3(12,.055,-3.),Vector3(24,.055,-5.)]:
		for angle in 8:
			g.mora.position=p
			g.mora.path.clear()
			g.center=p+Vector3.UP*.8
			g.follow=false
			g.free_cam=false
			g.yaw=angle*PI/4
			g.pitch=.4
			g.radius=9.
			for i in 24:g.camera(.05)
			var hit=str(g.pick(g.cam.unproject_position(g.mora.head.global_position)))
			check(hit=="Mora","toque sobre Mora en %s ángulo %d da %s"%[p,angle,hit])
	# Caminando no parpadea: cada objeto cambia de estado pocas veces.
	var flips={}
	var state={}
	g.yaw=PI
	for i in 200:
		g.mora.position=Vector3(-6.+i*.09,.055,4.3)
		g.center=g.mora.position+Vector3.UP*.8
		g.camera(.05)
		for u in s.active:
			var on=u.target<.5
			if state.get(u,false)!=on:
				flips[u]=flips.get(u,0)+1
				state[u]=on
	var most=0
	for u in flips:most=maxi(most,flips[u])
	check(most<=4,"parpadeo: %d cambios"%most)
	debajo()
	# Primera persona y vista libre dejan todo como estaba.
	for i in 30:s.update(g,true,.05)
	check(s.active.is_empty(),"quedaron objetos atenuados")
	print("OCLUSIÓN OK" if fails==0 else "FALLA total %d"%fails)
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.45).timeout
	g.free()
	quit(1 if fails else 0)

func multimesh(spot):
	var s=g.sight
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.mesh=BoxMesh.new()
	mm.instance_count=2
	var one=Transform3D(Basis.from_scale(Vector3(1.6,2,.3)),spot+Vector3(0,1,1.8))
	var two=Transform3D(Basis.from_scale(Vector3(1.6,2,.3)),spot+Vector3(6,1,1.8))
	mm.set_instance_transform(0,one)
	mm.set_instance_transform(1,two)
	for i in 2:mm.set_instance_color(i,Color.RED)
	var batch=MultiMeshInstance3D.new()
	batch.multimesh=mm
	batch.material_override=StandardMaterial3D.new()
	g.home.add_child(batch)
	one=mm.get_instance_transform(0)
	look(spot+Vector3(0,2.4,7))
	check(mm.get_instance_transform(0).basis.get_scale().length()<.01 and batch.get_child_count()==1,"instancia de MultiMesh no se atenúa")
	check(mm.get_instance_transform(1).basis.get_scale().length()>1.,"se atenuó una instancia que no tapa")
	look(spot+Vector3(0,2.4,-7))
	await process_frame
	check(mm.get_instance_transform(0).is_equal_approx(one) and batch.get_child_count()==0,"instancia de MultiMesh no volvió")
	batch.free()

# Lo que está debajo de Mora nunca se vuelve transparente: laguna, puente, cancha, mantel, cama.
func vuelta(p,label,distance=9.,tilt=.45):
	var worst=1.
	var who=""
	var most=0.
	g.mora.path.clear()
	g.follow=false
	g.free_cam=false
	g.center=p+Vector3.UP*.8
	g.pitch=tilt
	g.radius=distance
	for angle in 8:
		g.yaw=angle*PI/4
		for i in 26:
			var t=Time.get_ticks_usec()
			g.camera(.05)
			most=maxf(most,(Time.get_ticks_usec()-t)/1000.)
		for u in g.sight.active:
			if u.batch or u.target>.5:continue
			# Piso, agua o apoyo: su caja contiene los pies de Mora.
			if u.box.position.y<p.y+.1 and u.box.grow(.05).has_point(Vector3(p.x,u.box.position.y+.01,p.z)) and not u.structure:
				worst=0.
				who=str(u.root.name)+" "+str(u.box)
	check(worst==1.,"%s: se transparenta lo que está debajo (%s)"%[label,who])
	return most
func debajo():
	var most=0.
	for r in [[Vector3(-46.,.055,28.5),"puente"],[Vector3(-46.,.055,24.),"puente, entrada"],[Vector3(-47.,.055,61.),"cancha"],[Vector3(-40.,.055,59.5),"cancha, borde"],[Vector3(-46.,.055,35.1),"sendero"]]:
		g.mora.position=r[0]
		most=maxf(most,vuelta(r[0],r[1]))
	g.vivo.use("Picnic")
	most=maxf(most,vuelta(g.mora.position,"mantel"))
	check(g.mora.en_piso,"no se sienta en el suelo")
	g.mora.pose("",0.)
	g.rest=true
	g.sitting=false
	g.mora.position=g.home.items.Cama.to_global(Vector3(0,.68,.09))
	g.mora.pose("Dormir",99.)
	most=maxf(most,vuelta(g.mora.position,"cama"))
	g.rest=false
	g.mora.pose("",0.)
	# Y lo que sí la tapa se sigue abriendo, sin dejar un velo.
	for l in g.city.locales:
		g.mora.position=l.base.global_position+Vector3(0,.055,0)
		g.center=g.mora.position+Vector3.UP*.8
		g.pitch=.45
		for angle in 4:
			g.yaw=angle*PI/2
			for i in 26:g.camera(.05)
			check(g.sight.opacity(l.techo)<.01,"el techo de %s deja un velo"%l.nombre)
	print("cámara más lenta ",snappedf(most,.1)," ms")
