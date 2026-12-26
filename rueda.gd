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
	g.sound.play("clic")
	var radio=202.
	var borde=Vector2(radio+80,radio+80)
	var centro=vista*.5
	if titulo=="Mora" and not g.vida.first:
		centro=g.cam.unproject_position(g.mora.position+Vector3.UP*.6)
	elif titulo in Acciones.GENTE:
		centro=g.cam.unproject_position(g.home.items[titulo].global_position+Vector3.UP*1.2)
	elif titulo=="Luma":
		centro=g.cam.unproject_position(g.luma.position+Vector3.UP*.8)
	centro=centro.clamp(borde,(vista-borde).max(borde))
	var ring=Control.new()
	ring.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ring.position=centro
	g.sheet.add_child(ring)
	ring.draw.connect(func():
		ring.draw_arc(Vector2.ZERO,radio,0,TAU,112,Color("78416999"),24,true)
		ring.draw_arc(Vector2.ZERO,radio,0,TAU,112,Color("ffcf79"),15,true)
		ring.draw_arc(Vector2.ZERO,radio-6,0,TAU,112,Color("fff8dc"),3,true))
	var x=g.button(g.sheet,"Cerrar",cerrar)
	x.text=titulo+"  ×"
	x.add_theme_font_size_override("font_size",21)
	x.size=Vector2(150,58)
	x.position=centro+Vector2(-75,50)
	var colors=["ffdf94","a4ecdf","f9b8db","b9d6ff","e2bdff","f8d1a4"]
	for i in lista.size():
		var title=lista[i][0]
		var b=g.button(g.sheet,title,lista[i][1])
		b.text=title
		b.icon=illustration(title)
		b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
		b.add_theme_constant_override("icon_max_width",54)
		b.add_theme_font_size_override("font_size",18)
		for mode in ["normal","hover","pressed"]:
			var style=g.skin(colors[i%colors.size()])
			style.set_corner_radius_all(65)
			style.corner_radius_bottom_left=36
			style.set_content_margin_all(6)
			style.content_margin_top=15
			style.border_color=Color("fff9ee")
			style.set_border_width_all(4)
			style.shadow_color=Color("55235e77")
			if mode=="hover":style.bg_color=style.bg_color.lightened(.23)
			if mode=="pressed":style.bg_color=Color("ffba68")
			b.add_theme_stylebox_override(mode,style)
		b.custom_minimum_size=Vector2(148,140)
		b.size=b.custom_minimum_size
		b.position=centro+Vector2.from_angle(-PI/2+TAU*i/lista.size())*radio-b.size*.5
		b.pivot_offset=b.size*.5
		b.scale=Vector2.ONE*.76
		b.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(b,"scale",Vector2.ONE,.22)
	if not cola.is_empty():
		var q=Label.new()
		q.text="Cola  "+str(cola.size())
		q.position=Vector2(24,24)
		q.size=Vector2(220,40)
		g.sheet.add_child(q)

func illustration(title):
	if "  $" in title:return g.vida.icon(title.get_slice("  $",0))
	var parts=title.split("\n")
	var key={"Buscar":"Manos","Llamar":"Luma","Comer":"Pera","Beber":"Leche","Sentarse":"Decorar","Con Luma":"Luma","Caja":"Carrito","Ver todo":"Manos"}.get(parts[0],parts[0])
	if parts.size()>1 and parts[0]!="Buscar":return g.vida.icon(parts[1])
	var icon=g.signs.get_icon(key)
	return icon if icon else g.vida.icon(key)

func sofa():
	_abrir("Sofá",[["Sentarse",sentar.bind("Sentarse")],["Descansar",sentar.bind("Descansar")],["TV",sentar.bind("TV")],["Con Luma",sentar.bind("Con Luma")]])

func sentar(k):
	cerrar()
	g.rooms.interact("Sofá")
	if k=="Descansar":g.world.energy=1.
	elif k=="TV":g.act("Luma TV")
	elif k=="Con Luma":g.act(k)

func gondola(k):
	var items=[]
	for s in g.city.SECTORES[k]:
		items.append([s+"  $"+str(g.vida.afternoon.price(s)),g.vida.add.bind(k,s)])
	items.append(["Ver todo",g.vida.department.bind(k)])
	if g.vida.state.basket.size():items.append(["Caja",g.vida.cash])
	_abrir(k,items)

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
