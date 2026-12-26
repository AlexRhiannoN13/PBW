extends RefCounted
# Rueda de dos toques. El verbo principal nunca queda detrás de Más.
const Acciones=preload("res://acciones.gd")
const BEBIDAS=Acciones.BEBIDAS
const COMIDAS=Acciones.COMIDAS
var g
var usado=-10000
var reservado=""
var cola=[]

static func verbo(s): return Acciones.verbo(s)

func comidas():
	var sabores=g.world.get("flavors")
	if sabores==null:sabores=[]
	return g.vida.state.bag.filter(func(s):return Acciones.es_comida(s,sabores))

func abrir():
	_abrir("Mora",_de_mora())

func abrir_objetivo(k):
	if k=="Luma":_abrir("Luma",[["Acariciar",accion.bind("Acariciar"),"ffd0ea"],["Llamar",accion.bind("Llamar"),"fff6eb"],["Jugar",accion.bind("Jugar"),"b6f0c2"]])
	elif k in Acciones.GENTE:_abrir(k,[["Saludar",saludar.bind(k),"ffe08a"],["Jugar",jugar.bind(k),"b6f0c2"],["Charlar",charlar.bind(k),"ffd0ea"]])
	else:abrir()

func _de_mora():
	var lista=[]
	if g.held=="Pera":lista.append(["Comer",comer_mano,"ffdf9b"])
	elif g.held in BEBIDAS:lista.append(["Beber",beber_mano,"c9ecff"])
	var vistas=[]
	for s in comidas():
		if s in vistas or lista.size()>=4:continue
		vistas.append(s)
		lista.append([verbo(s)+"\n"+s,comer_mochila.bind(s),"c9ecff" if verbo(s)=="Beber" else "ffdf9b"])
	if lista.is_empty():lista.append(["Buscar\ncomida",mochila,"fff6eb"])
	lista.append(["Bailar",accion.bind("Bailar"),"fff6eb"])
	lista.append(["Más",mas,"fff6eb"])
	return lista

func _abrir(titulo,lista):
	if g.sheet!=null:return
	g.modal("38234766")
	var vista=g.hud.size
	var radio=170.
	var borde=Vector2(radio+80,radio+80)
	var centro=vista*.5
	if titulo=="Mora" and not g.vida.first:
		centro=g.cam.unproject_position(g.mora.position+Vector3.UP*.6)
	elif titulo in Acciones.GENTE:
		var a=g.vecinos.actor()
		if a.size():centro=g.cam.unproject_position(a[0].global_position+Vector3.UP*1.2)
	elif titulo=="Luma":
		centro=g.cam.unproject_position(g.luma.position+Vector3.UP*.8)
	centro=centro.clamp(borde,(vista-borde).max(borde))
	var marca=Label.new()
	marca.text=titulo
	marca.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	marca.position=centro-Vector2(70,36)
	marca.size=Vector2(140,44)
	marca.add_theme_font_size_override("font_size",28)
	marca.add_theme_color_override("font_color",Color("fff6eb"))
	g.sheet.add_child(marca)
	for i in lista.size():
		var b=g.button(g.sheet,lista[i][0],lista[i][1],lista[i][2] if lista[i].size()>2 else "fff6eb")
		b.custom_minimum_size=Vector2(148,112)
		b.size=Vector2(148,112)
		b.position=centro+Vector2.from_angle(-PI/2+TAU*i/(lista.size()+1))*radio-b.size*.5
	var x=g.button(g.sheet,"Cerrar",cerrar,"ffdbeb")
	x.custom_minimum_size=Vector2(120,96)
	x.size=Vector2(120,96)
	x.position=centro+Vector2.from_angle(-PI/2+TAU*lista.size()/(lista.size()+1))*radio-x.size*.5
	if not cola.is_empty():
		var q=Label.new()
		q.text="Cola  "+str(cola.size())
		q.position=Vector2(24,24)
		q.size=Vector2(220,40)
		g.sheet.add_child(q)

func libre():
	var ahora=Time.get_ticks_msec()
	if ahora-usado<1500:return false
	usado=ahora
	return true

func reservar(s):
	if reservado!="" or s not in g.vida.state.bag:return false
	g.vida.state.bag.erase(s)
	reservado=s
	return true

func cancelar():
	cola.clear()
	if reservado!="":
		g.vida.state.bag.append(reservado)
		reservado=""
	cerrar()

func comer_mano():
	cerrar()
	if g.held=="Pera" and libre():g.act("Comer")

func beber_mano():
	cerrar()
	if g.held in BEBIDAS and libre():
		g.held=""
		g.world.food=1.
		g.mora.pose("Comer",1.2)
		g.sound.play("comer")

func comer_mochila(s):
	cerrar()
	if reservado==s:reservado=""
	if s in g.vida.state.bag and libre():g.vida.consume(s)

func mochila():
	cerrar()
	g.vida.bag()

func accion(k):
	cerrar()
	g.act(k)

func mas():
	cerrar()
	g.options("¿Qué hacemos?",["Editar","Saltar","Bailar","Sentarse","Ropa","Moño","Correr"])

func saludar(k):
	cerrar()
	var nueva=not g.vecinos.conocidos.has(k)
	if nueva:g.vecinos.conocidos.append(k)
	g.say(k+(" · Hola, me llamo "+k if nueva else " · ¡Te reconocí!"))
	g.mora.pose("Bailar",1.)

func jugar(k):
	cerrar()
	if k not in g.vecinos.conocidos:g.vecinos.conocidos.append(k)
	g.world.fun=1.
	g.mora.pose("Saltar",.6)
	g.say(k+" te pasa la pelota")

func charlar(k):
	cerrar()
	g.say(k+" · ¿Vamos a la plaza después?")

func cerrar():
	g.close_panel()
