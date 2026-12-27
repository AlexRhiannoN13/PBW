extends SceneTree
# Los cuerpos modelados: que cada pose del juego llegue de verdad a los huesos, la ropa y la cara.
var bad=0
func _initialize():call_deferred("run")
func check(ok,what):
	if not ok:
		bad+=1
		print("FALLA ",what)
func hueso(t,k):return t.sk.global_transform*t.sk.get_bone_global_pose(t.sk.find_bone(k))
func run():
	create_timer(90).timeout.connect(quit.bind(1))
	var g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.act("Inicio")
	g.set_process(false)
	var paso=func(n):for i in n:g._process(.04)
	var m=g.mora
	var t=m.get_node("Titere")
	m.position=Vector3(-14,.055,26.4)
	m.rotation.y=0
	paso.call(20)
	# Parada: pies en el piso, manos colgando, ojos abiertos.
	for e in ["_I","_D"]:
		var foot=hueso(t,"Pie"+e).origin.y-m.global_position.y
		check(foot>.02 and foot<.2,"los pies no apoyan "+str(foot))
		check(hueso(t,"Mano"+e).origin.y<hueso(t,"Brazo"+e).origin.y-.25,"el brazo no cuelga")
	check(absf(hueso(t,"Cabeza").origin.y-m.head.global_position.y)<.06,"la cabeza no acompaña al cuello")
	# Caminar alterna las piernas y dobla la rodilla.
	var low=INF
	var high=-INF
	m.stick=Vector2(0,1)
	var knee=0.
	for i in 30:
		m.tick(.04,g.time,false)
		m.acomodar(.04)
		var gap=(hueso(t,"Pie_I").origin-hueso(t,"Pie_D").origin).dot(m.global_basis.z)
		low=minf(low,gap)
		high=maxf(high,gap)
		var a=hueso(t,"Pierna_I").origin.direction_to(hueso(t,"Pantorrilla_I").origin)
		var b=hueso(t,"Pantorrilla_I").origin.direction_to(hueso(t,"Pie_I").origin)
		knee=maxf(knee,a.angle_to(b))
	m.stick=Vector2.ZERO
	m.velocity=Vector2.ZERO
	check(low<-.1 and high>.1,"no alterna los pasos %s %s"%[low,high])
	check(knee>.4,"no dobla las rodillas")
	# Una pose puesta al final del cuadro también llega al cuerpo: colgada de la hamaca.
	g.interact("Hamacas")
	paso.call(20)
	for e in ["_I","_D"]:check(hueso(t,"Mano"+e).origin.y>hueso(t,"Brazo"+e).origin.y+.15,"no se agarra de la hamaca")
	var seat=g.plaza.hamacas[0].to_global(Vector3(0,-1.91,0))
	var hip=hueso(t,"Cadera").origin.y-seat.y
	check(hip>.0 and hip<.3,"no apoya en la hamaca "+str(hip))
	g.close_panel()
	paso.call(3)
	# Cara: parpadea y sonríe.
	m.pose("Dormir",99.)
	paso.call(12)
	check(t.gesto.Parpadeo>.9,"no cierra los ojos")
	m.pose("Bailar",99.)
	paso.call(20)
	check(t.gesto.Feliz>.9,"no sonríe al bailar")
	m.pose("",0.)
	# Cada conjunto viste el torso y las piernas, sin nada de otro conjunto.
	for k in 12:
		g.look.build_outfit(m,{"kind":k,"primary":1,"trim":2,"bow":false,"glasses":false,"printed":false,"boots":k==4,"pack":k==0})
		var top=t.piezas.Buzo_violeta.visible or t.puestas.any(func(n):return n.mesh.get_faces().size()>300 and String(n.name).begins_with("Prenda"))
		check(top,"conjunto sin prenda "+str(k))
		check(t.piezas.Mochila.visible==(k==0),"mochila en conjunto "+str(k))
		check(t.piezas.Medias.visible!=(k==4),"botas en conjunto "+str(k))
		for n in t.puestas:if n.skin:check(n.get_node(n.skeleton)==t.sk,"prenda sin esqueleto")
	# Los conjuntos modelados comparten huesos y reposo con el cuerpo, y tienen su miniatura.
	var P=g.look.Prenda
	for i in P.MODELADOS.size():
		g.look.build_outfit(m,{"kind":P.PRIMERO+i,"primary":1,"trim":2,"bow":true,"glasses":false,"printed":false,"boots":true,"pack":false,"hat":true})
		check(t.puestas.size()==1 and not t.piezas.Buzo_violeta.visible and not t.piezas.Zapatillas_rosas.visible,"ropa encimada "+P.MODELADOS[i])
		var piece=t.puestas[0]
		for j in piece.skin.get_bind_count():
			var bone=t.sk.find_bone(piece.skin.get_bind_name(j))
			check(bone>=0,"hueso perdido "+P.MODELADOS[i])
			var gap=(t.sk.get_bone_global_rest(bone)*piece.skin.get_bind_pose(j)).origin
			check(gap.length()<.01,"reposo distinto %s %s %s"%[P.MODELADOS[i],piece.skin.get_bind_name(j),gap])
		check(m.hat.visible!=(P.MODELADOS[i] in P.CON_GORRO),"moño con gorro")
	for k in g.look.CONJUNTOS:check(ResourceLoader.exists("res://arte/ropa/%d.png"%k),"sin miniatura "+str(k))
	g.look.build_outfit(m,g.look.outfit)
	# El vestidor: tocar una miniatura viste, los colores no estorban y Mora entra en la parte libre.
	g.look.enter()
	paso.call(30)
	for size in [Vector2i(1280,720),Vector2i(720,1560)]:
		root.size=size
		await process_frame
		await process_frame
		g.look.reacomodar()
		paso.call(30)
		for k in g.look.CONJUNTOS:
			g.look.fichas[k].pressed.emit()
			check(int(g.look.draft.kind)==k,"la miniatura no viste "+str(k))
		var area=g.sheet.get_global_rect()
		for b in g.look.fichas.values()+g.look.tonos+g.look.perchas+g.look.extras.values():
			check(area.encloses(b.get_global_rect()) and b.size.x>=33,"botón afuera %s"%b.get_global_rect())
		var ratio=Vector2(g.get_viewport().get_visible_rect().size)/area.size
		for part in [Vector3(0,.05,0),Vector3(0,1.9,0)]:
			check(g.look.libre.grow(8).has_point(g.cam.unproject_position(m.position+part)/ratio),"Mora tapada %s %s"%[size,part])
	g.look.modelo("bruja")
	g.look.choose("Listo")
	check(g.store.outfit_valid(g.look.outfit) and g.look.outfit.kind==18,"no se guarda el conjunto nuevo")
	# Luma: se sienta sola al esperar, se acuesta a dormir y se para para caminar.
	var l=g.luma
	var d=l.get_node("Titere")
	check(d.sk.find_bone("Mandibula")>=0,"Luma no es la perrita nueva")
	l.path.clear()
	g.next_cat=g.time+9999.
	l.pose("",0.)
	paso.call(90)
	check(d.sentada>.95,"Luma no se sienta")
	var up=hueso(d,"Cabeza").origin.y-l.global_position.y
	check(hueso(d,"Cadera").origin.y-l.global_position.y<.2,"Luma sentada con la cola en el aire")
	l.pose("Dormir",99.)
	paso.call(40)
	check(d.echada>.95 and hueso(d,"Cabeza").origin.y-l.global_position.y<up-.08,"Luma no se acuesta")
	check(d.gesto.Parpadeo>.9,"Luma duerme con los ojos abiertos")
	l.pose("Mimos",99.)
	paso.call(20)
	check(d.gesto.Feliz>.9,"Luma no se alegra")
	# Un collar nuevo reemplaza al de siempre y viaja con el cuello.
	g.vete.puesto["cat"]={"cuello":3}
	g.vete.vestir("cat")
	check(not d.piezas.Collar.visible and g.vete.vestidos.cat[0].global_position.distance_to(hueso(d,"Cuello").origin)<.15,"el collar no acompaña")
	g.vete.puesto["cat"]={}
	g.vete.vestir("cat")
	check(d.piezas.Collar.visible,"no vuelve su collar")
	if bad==0:print("CUERPOS OK")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.3).timeout
	g.free()
	quit(1 if bad else 0)
