extends SceneTree
# Plaza, función según la hora, veterinaria, casas de los vecinos y faroles.
const Gestos=preload("res://qa/gestos.gd")
var g
var fallas=0
func _initialize():call_deferred("run")
func check(ok_now,label):
	if not ok_now:
		fallas+=1
		print("FALLA ",label)
func touch(c,p,down):
	var e=InputEventScreenTouch.new()
	e.pressed=down
	e.position=c.at(p)
	g._input(e)
func press(c,p):
	touch(c,p,true)
	touch(c,p,false)
func steps(n,dt=.05):for i in n:g._process(dt)
func walk_to(k):
	g.rain=false
	g.tapped(k,Vector2.ZERO)
	for i in 2400:
		g._process(.05)
		if g.mora.path.is_empty() and g.busy=="":break
	steps(3)
func run():
	create_timer(110).timeout.connect(quit.bind(124))
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.act("Inicio")
	g.set_process(false)
	games()
	stage()
	vet()
	homes()
	lights()
	print("PLAZA ","OK" if fallas==0 else "CON FALLAS")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.4).timeout
	quit(mini(fallas,100))

func games():
	var p=g.plaza
	g.hour=11.
	g.mora.position=Vector3(-18,.055,25.6)
	walk_to("Hamacas")
	check(p.active() and p.modo=="Hamacas","hamacas "+str(g.mora.position))
	var high=0.
	for i in 900:
		if p.puntos>=8:break
		steps(1)
		high=maxf(high,g.mora.position.y)
		if p.veloz>0. and absf(p.angulo)<.2:press(p,Vector2(80,50))
	check(p.puntos>=8 and high>.45,"no se hamaca "+str(p.puntos)+" "+str(high))
	p.leave()
	check(g.mora.position.y<.1 and g.gente.sitios.hamacas[0].de==null,"no baja de la hamaca")
	walk_to("Subibaja")
	for i in 900:
		if p.puntos>=8:break
		steps(1)
		if p.angulo<-.2 and p.aviso<=0.:press(p,Vector2(40,60))
	check(p.puntos>=8,"subibaja "+str(p.puntos))
	p.leave()
	walk_to("Calesita")
	press(p,Vector2(120,40))
	var turned=p.rueda.rotation.y
	for i in 1500:
		if p.puntos>=5:break
		steps(1)
		if absf(p.sortija-1.)<.12:press(p,Vector2(120,40))
	check(p.puntos>=5 and p.rueda.rotation.y>turned+3.,"sortija "+str(p.puntos))
	p.leave()
	check(g.mora.graph.is_point_solid(g.mora.near(g.mora.position))==false,"queda dentro de la calesita")
	walk_to("Arenero")
	check(g.chef.doing("Castillo de arena"),"arenero")
	check(Gestos.finish(g) and p.castillo.visible,"castillo")
	print("JUEGOS")

func stage():
	var p=g.plaza
	for test in [[10.,"Taller"],[15.,"Títeres"],[18.5,"Banda"],[22.,""]]:
		g.hour=test[0]
		steps(2)
		var now=p.funcion()
		check((now.is_empty() and test[1]=="") or (now.size() and now[2]==test[1]),"agenda "+str(test))
		check(p.asientos.shows.filter(func(n):return n.visible).size()==(0 if test[1]=="" else 1),"escenario "+test[1])
		g.interact("Escenario")
		check(g.sheet!=null or g.chef.active(),"no pasa nada en "+str(test))
		if g.chef.active():g.chef.leave()
		g.close_panel()
		steps(2)
	# Los vecinos van a ver la función.
	g.hour=15.
	var seen=0
	for i in 4000:
		if i%40==0:g.hour=15.
		g.gente.tick(.05)
		seen=maxi(seen,g.gente.sitios.funcion.filter(func(s):return s.de!=null and s.de.estado=="hace").size())
	check(seen>=2,"nadie mira la función "+str(seen))
	print("FUNCIÓN público ",seen)

func vet():
	var v=g.vete
	g.hour=12.
	for f in g.gente.filas.values():f.gente.clear()
	g.mora.position=Vector3(19,.055,35)
	walk_to("Veterinaria")
	check(v.active() and v.modo=="lista","veterinaria")
	press(v,v.casilla(2).get_center())
	check(v.quien=="Perro" and v.modo=="ficha","ficha")
	steps(2)
	var dog=v.cuerpo("Perro")
	check(dog.visible and dog.global_position.distance_to(g.mora.position)<1.4,"el animal no está al lado")
	v.leave()
	steps(2)
	check(not dog.visible,"sigue ahí sin adoptarlo")
	v.abrir("Perro")
	press(v,v.boton(0).get_center())
	for i in 400:
		if v.modo!="revisar":break
		steps(1)
		if fmod(v.latido,1.)>.8:press(v,Vector2(80,46))
	check(v.carino.get("Perro",0)==1,"revisar")
	press(v,v.boton(1).get_center())
	for i in 400:
		if v.modo!="jugar":break
		steps(1)
	check(v.carino.Perro==2,"jugar")
	press(v,v.boton(2).get_center())
	for i in 4:press(v,Vector2(24,60))
	check(v.carino.Perro==3,"comer "+str(v.carino))
	check(not v.en_casa("Perro"),"adoptado antes de tiempo")
	press(v,v.boton(3).get_center())
	check(v.en_casa("Perro") and v.modo=="nombre","adopción")
	press(v,v.chapita(5).get_center())
	check(v.nombre("Perro")=="Kiwi","nombre")
	v.leave()
	steps(4)
	check(g.vida.games.pets.Perro.visible,"no acompaña")
	g.save()
	var copy=JSON.parse_string(JSON.stringify(v.save()))
	v.restore({})
	v.restore(copy)
	check(v.carino.Perro>=3,"cariño guardado")
	print("VETERINARIA")

func homes():
	var c=g.casas
	for k in c.RINCON:
		var key="Casa de "+k
		var home=g.city.residents[k]
		g.mora.position=home.door
		g.mora.path.clear()
		g.hour=12.
		walk_to(key)
		check(g.mora.position.distance_to(g.city.sections[key])<.6,"no entra a lo de "+k)
		check(g.sheet!=null or g.chef.active(),"no hay nada para hacer en lo de "+k)
		if g.chef.active():g.chef.leave()
		elif g.salon.active():g.salon.leave()
		else:g.close_panel()
		steps(2)
	g.gente.regalos.Teo=["Robot","Jarrón"]
	c.refresh()
	check(c.repisas.Teo.get_child_count()==2,"los regalos no se ven")
	print("CASAS")

func lights():
	var c=g.calles
	g.mora.position=Vector3(5,.055,31)
	g.hour=12.
	steps(20)
	var near=func():return g.luces.reales.filter(func(r):return r.p!=null and r.p.lugar=="" and r.n.visible and r.n.position.distance_to(g.mora.position)<9.)
	check(near.call().is_empty() and not c.foco_mat.emission_enabled,"faroles prendidos de día")
	g.hour=21.
	steps(20)
	check(not near.call().is_empty() and c.foco_mat.emission_enabled,"faroles apagados de noche")
	print("FAROLES")
