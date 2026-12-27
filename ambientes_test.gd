extends SceneTree
# Invernadero, torta, cine y música: se llega caminando, se juega entero y se guarda.
const Gestos=preload("res://qa/gestos.gd")
var g
var bad=0
func check(ok,why):
	if not ok:bad+=1;print("FALLA ",why)
func steps(n):
	for i in n:g._process(.05)
func walk_to(k):
	g.mora.path=PackedVector3Array()
	g.tapped(k,Vector2(1,1))
	for i in 900:
		g._process(.05)
		if g.mora.path.is_empty() and g.busy=="":return
func press(card,p,id=0):
	for down in [true,false]:
		var e=InputEventScreenTouch.new()
		e.index=id
		e.pressed=down
		e.position=card.at(p)
		card.handle(e)
func _initialize():call_deferred("run")
func run():
	create_timer(100).timeout.connect(quit.bind(1))
	seed(7)
	root.size=Vector2i(780,1688)
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.act("Inicio")
	greenhouse()
	cake()
	film()
	band()
	saved()
	for i in 3:await process_frame
	print("AMBIENTES OK" if bad==0 else "AMBIENTES MAL")
	quit(bad)

func greenhouse():
	var v=g.vida
	v.go("Invernadero")
	for i in 900:
		g._process(.05)
		if g.mora.path.is_empty():break
	check(g.mora.position.distance_to(Vector3(27,.055,11.2))<1.,"no llega al invernadero "+str(g.mora.position))
	v.state.stock.clear()
	v.state.bag.clear()
	for i in 4:
		var k="Cantero %d"%(i+1)
		walk_to(k)
		check(g.mora.position.distance_to(g.city.sections[k])<.7,"no llega a "+k+" "+str(g.mora.position))
		check(g.sheet!=null,k+" no ofrece semillas")
		g.huerta.plant(g.huerta.CULTIVOS.keys()[i])
		check(Gestos.finish(g) and g.huerta.plots[i].e==1,"plantar "+k)
		walk_to(k)
		check(Gestos.finish(g) and g.huerta.plots[i].e==2,"regar "+k)
	# Crecen solas mientras Mora hace otra cosa.
	for i in 900:g.huerta.tick(.05)
	for i in 4:
		check(g.huerta.plots[i].e==3,"no aparecen los bichos")
		walk_to("Cantero %d"%(i+1))
		check(g.chef.doing("Cuidar la planta"),"no se puede cuidar")
		Gestos.finish(g)
	for i in 900:g.huerta.tick(.05)
	for i in 4:
		walk_to("Cantero %d"%(i+1))
		check(g.chef.doing("Cosechar"),"no se puede cosechar")
		Gestos.finish(g)
	for k in g.huerta.CULTIVOS:check(v.state.stock.count(k)==3,"cosecha de "+k)
	# El mismo cantero vuelve a estar libre.
	check(g.huerta.plots.all(func(p):return p.e==0),"cantero ocupado")
	print("INVERNADERO")

func cake():
	var a=g.vida.afternoon
	g.vida.state.stock.append_array(["Harina","Huevo","Leche"])
	check(a.missing("Torta de frutillas").is_empty(),"falta algo para la torta")
	a.start("Torta de frutillas")
	g.close_panel()
	g.mora.position=g.city.sections.Tabla
	for i in 4000:
		if a.d.recipe=="":break
		if g.chef.active():g.chef.assist()
		elif a.d.wait<=0 and g.house.practice<=0 and g.busy=="":g.house.prepare()
		g._process(.05)
	check(g.vida.round_food()=="Torta de frutillas" and g.vida.state.slices==6,"torta sin terminar "+a.d.recipe+str(a.d.stage))
	g.close_panel()
	g.mora.position=g.city.sections.Comedor
	g.interact("Comedor")
	g.chef.tareas.take(2)
	steps(60)
	g.chef.leave()
	check(g.vida.state.slices==5 and g.vida.state.plate=="servido","las porciones no esperan")
	check(g.vida.dish.get_children().filter(func(n):return n.has_meta("porcion")).size()==5,"porciones a la vista")
	g.interact("Comedor")
	Gestos.finish(g)
	check(g.vida.state.plate=="sucio","la torta no se termina")
	print("TORTA")

func film():
	g.house.upper=true
	g.mora.position=g.house.goals.Bajar
	walk_to("Pochoclera")
	check(g.chef.doing("Pochoclos"),"no hay pochoclos")
	Gestos.finish(g)
	check(g.sala.popcorn==1,"balde vacío")
	walk_to("Butacas")
	check(g.sheet!=null,"no hay cartelera")
	for i in g.sala.FILMS.size():
		g.sala.watch(i)
		steps(60)
		check(g.sala.active() and g.sala.dim>.9,"las luces no bajan")
		for j in 1200:
			if not g.sala.active():break
			g._process(.05)
		check(not g.sala.active() and g.house.activity=="" and g.sheet==null,"no termina "+g.sala.FILMS[i])
		steps(60)
		check(g.sala.dim==0.,"las luces no vuelven")
	check(g.sala.seen.size()==4 and g.sala.popcorn==0,"películas vistas")
	g.sala.watch(0)
	# Otra ventana que cierra la lámina no deja a Mora trabada.
	g.close_panel()
	steps(2)
	check(g.house.activity=="" and g.sala.film==-1 and is_instance_valid(g.sala),"cine trabado")
	print("CINE")

func band():
	for k in g.musica.INSTRUMENTOS:
		walk_to(k)
		var m=g.musica
		check(m.active() and m.instrument==k,"no abre "+k)
		if not m.active():continue
		for i in m.pads():
			press(m,m.pad_rect(i).get_center())
			check(m.glow[i]==1.,k+" no suena "+str(i))
		var list=m.songs()
		check(list.size()>=2,k+" sin canciones")
		for j in list.size():
			press(m,Vector2(2+(j+1.5)*156./(list.size()+1),10))
			check(m.song==list[j],"no elige "+list[j])
			# Una nota equivocada no avanza ni castiga.
			press(m,m.pad_rect((m.notes()[0]+1)%m.pads()).get_center())
			check(m.index==0,"avanza con otra nota")
			for i in m.notes().size():
				press(m,m.pad_rect(m.notes()[m.index]).get_center())
				steps(1)
			check(m.party>0. and m.song in m.learned,"no festeja "+list[j])
		m.leave()
		steps(3)
		check(g.house.activity=="" and g.sheet==null and g.musica.guitar.get_parent()==g.house.stations.Guitarra,"no se cierra "+k)
	check(g.sound.voices.size()==10,"voces")
	print("MUSICA")

func saved():
	g.huerta.plots[1]={"k":"Tomate","e":4,"t":12.}
	g.sala.popcorn=1
	var data={"sala":g.sala.save(),"musica":g.musica.save(),"huerta":g.huerta.save()}
	data=JSON.parse_string(JSON.stringify(data))
	g.sala.restore(null)
	g.musica.restore({})
	g.huerta.restore([])
	check(g.sala.seen.is_empty() and g.huerta.plots[1].e==0,"no se borra")
	g.sala.restore(data.sala)
	g.musica.restore(data.musica)
	g.huerta.restore(data.huerta)
	check(g.sala.popcorn==1 and g.sala.seen.size()==4,"cine sin guardar")
	check(g.musica.learned.size()==5,"canciones sin guardar "+str(g.musica.learned))
	check(g.huerta.plots[1].k=="Tomate" and g.huerta.plots[1].e==4 and g.huerta.plots[1].t<=12.,"huerta sin guardar")
	# Crece también con el juego cerrado; datos rotos no rompen.
	data.huerta.cuando-=3600.
	g.huerta.restore(data.huerta)
	check(g.huerta.plots[1].e==5,"no creció con el juego cerrado")
	g.huerta.restore({"canteros":[{"k":"Roca","e":9},{"k":"Pera","e":"x"},7],"cuando":"hoy"})
	check(g.huerta.plots.all(func(p):return p.e==0),"acepta datos rotos")
	print("GUARDADO")
