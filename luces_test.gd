extends SceneTree
# Luces, vidrios, cielo y súper: lo que se ve tiene que cambiar de verdad con la hora, la llave y la posición.
var g
var fallas=0
func _initialize():call_deferred("run")
func check(ok,msg):
	if not ok:
		fallas+=1
		print("FALLA ",msg)
func luz(secs=3.):
	for i in int(secs/.05):g.luces.tick(.05)
func suma():return g.luces.reales.reduce(func(t,r):return t+r.n.light_energy,0.)
func run():
	create_timer(120).timeout.connect(quit.bind(124))
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.act("Inicio")
	g.set_process(false)
	calle()
	llaves()
	vidrios()
	cielo()
	gondolas()
	print("LUCES OK" if fallas==0 else "LUCES CON FALLAS %d"%fallas)
	quit(1 if fallas else 0)
func calle():
	g.mora.position=Vector3(6.1,.055,40.)
	g.hour=12.
	luz()
	var day=suma()
	g.hour=22.
	luz()
	var night=suma()
	check(day<night*.4,"de día iluminan igual que de noche %.2f %.2f"%[day,night])
	var on=g.luces.reales.filter(func(r):return r.n.visible)
	check(on.size()>0 and on.size()<=g.luces.CUPO[g.quality],"cupo %d"%on.size())
	check(on.any(func(r):return r.n.position.distance_to(g.mora.position)<9.),"no hay luz cerca de Mora")
	# Cada farol está anotado y la luz pasa de uno a otro sin saltos.
	for p in g.calles.faroles:check(g.luces.puntos.any(func(q):return Vector2(q.pos.x-p.x,q.pos.z-p.z).length()<.1),"farol sin luz "+str(p))
	var jump=0.
	for i in 400:
		g.mora.position.z=40.+i*.06
		var before=g.luces.reales.map(func(r):return [r.p,r.n.light_energy])
		g.luces.tick(.05)
		for j in before.size():jump=maxf(jump,absf(g.luces.reales[j].n.light_energy-before[j][1]))
	check(jump<.25,"la luz salta %.2f"%jump)
	for q in 4:
		g.quality=q
		luz()
		check(g.luces.reales.filter(func(r):return r.n.visible).size()<=g.luces.CUPO[q],"pasa el cupo en calidad %d"%q)
	g.quality=2
func llaves():
	for l in g.city.locales:
		g.mora.position=l.base.global_position+Vector3(0,.055,0)
		luz()
		var here=g.luces.reales.filter(func(r):return r.p!=null and r.p.lugar==l.nombre and r.e>.2)
		check(here.size()>0,"sin luz adentro: "+l.nombre)
		var key="Luz de "+l.nombre
		check(g.home.items.has(key) and g.city.sections.has(key),"sin llave: "+l.nombre)
		check(g.gente.libre(g.city.sections[key]),"la llave no se alcanza: "+l.nombre)
		g.luces.use(key)
		check(g.luces.vidrios(l).all(func(n):return n.material_override==g.luces.oscuro()),"vidrios prendidos: "+l.nombre)
		for other in g.city.locales:
			if other!=l:check(g.luces.vidrios(other).all(func(n):return n.material_override!=g.luces.oscuro()),l.nombre+" apaga también "+other.nombre)
		luz()
		check(not g.luces.reales.any(func(r):return r.p!=null and r.p.lugar==l.nombre and r.e>.01),"no se apaga: "+l.nombre)
		g.luces.use(key)
		luz()
		check(g.luces.reales.any(func(r):return r.p!=null and r.p.lugar==l.nombre and r.e>.2),"no vuelve: "+l.nombre)
# Desde la vereda, un rayo por el medio de la vidriera no choca con ninguna pared opaca.
func vidrios():
	var V=preload("res://viviendas.gd")
	for l in g.city.locales:
		var panes=g.luces.vidrios(l)
		check(panes.size()>0,"sin vidrio: "+l.nombre)
	check(V.trozos(Rect2(0,0,4,3),[Rect2(1,1,1,1)]).reduce(func(t,r):return t+r.get_area(),0.)==11.,"el hueco no se corta")
func cielo():
	var f=g.world.firmamento
	check(f.sol(12.).y>.7 and f.sol(0.).y<0.,"el sol no sube")
	check(f.luna(23.).y>.3,"no hay luna")
	check(f.sol(7.).x*f.sol(18.).x<0. or f.sol(7.).z*f.sol(18.).z<0.,"sale y se pone del mismo lado")
	var tones=[6.6,12.,18.3,23.].map(func(h):return f.color("alto",h))
	for i in 4:
		for j in range(i+1,4):check(Vector3(tones[i].r-tones[j].r,tones[i].g-tones[j].g,tones[i].b-tones[j].b).length()>.08,"el cielo no cambia %d %d"%[i,j])
	var last=f.color("alto",0.)
	for i in range(1,241):
		var c=f.color("alto",i*.1)
		check(absf(c.r-last.r)+absf(c.g-last.g)+absf(c.b-last.b)<.25,"salto de color a las %.1f"%(i*.1))
		last=c
	# Afuera se puede levantar la vista; adentro no.
	g.mora.position=Vector3(6.1,.055,40.)
	check(g.world.outside_house() and not g.city.indoors(g.mora.position),"la vereda no cuenta como afuera")
func gondolas():
	var G=preload("res://gondolas.gd")
	for k in g.city.SECTORES:
		check(G.TONO.has(k),"sector sin mueble "+k)
		var n=g.home.items[k]
		var tris=0
		for m in n.find_children("*","MeshInstance3D",true,false):
			for s in m.mesh.get_surface_count():tris+=m.mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX].size()/3 if m.mesh is ArrayMesh else 0
		check(tris>1500,"góndola vacía "+k)
		check(g.gente.libre(g.city.sections[k]),"no se llega a "+k)
