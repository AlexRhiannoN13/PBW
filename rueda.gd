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
	if k=="Luma":_abrir("Luma",[["Acariciar",accion.bind("Acariciar"),"f07fb4"],["Llamar",accion.bind("Llamar"),"f0a544"],["Jugar",accion.bind("Jugar"),"58c0a0"],["Siesta",accion.bind("Siesta"),"7f9cf0"]])
	elif k in Acciones.GENTE:g.amigos.meet(k)
	else:abrir()

# Los ocho pétalos de la lámina oficial, en el mismo orden y color.
func _de_mora():
	var rico=["Comer y\nbeber",comer_beber,"f0a544"]
	var tipos=[]
	for s in comidas():
		if s not in tipos:tipos.append(s)
	if g.held=="Pera":rico=["Comer",comer_mano,"f0a544"]
	elif g.held in BEBIDAS:rico=["Beber",beber_mano,"f0a544"]
	elif tipos.size()==1:rico=[verbo(tipos[0])+"\n"+tipos[0],comer_mochila.bind(tipos[0]),"f0a544"]
	return [["Interactuar",interactuar,"a873e8"],["Vestir",accion.bind("Ropa"),"7f9cf0"],["Decorar",accion.bind("Decorar"),"74c97c"],["Actividades",actividades,"c87be8"],["Acciones",mas,"a262dc"],["Mascotas",mascotas,"f07fb4"],["Jugar",jugar_solo,"58c0a0"],rico]

func interactuar():
	var cerca=g.vida.nearest()
	if cerca!="" and not g.house.upper:tocar(cerca)
	else:accion("Amigos")

func comer_beber():
	var lista=[]
	for s in comidas():
		if lista.size()<7 and not lista.any(func(l):return l[0].ends_with("\n"+s)):lista.append([verbo(s)+"\n"+s,comer_mochila.bind(s)])
	if lista.is_empty():buscar_comida();return
	lista.append(["Buscar más",buscar_comida])
	otra("Comer",lista)

func otra(titulo,lista):
	cerrar()
	_abrir(titulo,lista)

func buscar_comida():
	cerrar()
	if g.mora.position.z<3.25 and not g.house.upper:g.vida.fridge()
	else:g.vida.bag()

func tocar(k):
	cerrar()
	g.tapped(k,Vector2.ZERO)

func mascotas():
	otra("Luma",[["Acariciar",accion.bind("Acariciar")],["Llamar",accion.bind("Llamar")],["Jugar",accion.bind("Jugar")],["Siesta",accion.bind("Siesta")]])

func jugar_solo():
	otra("Jugar",[["Pelota",accion.bind("Pelota")],["Osito",accion.bind("Osito")],["Playroom",ir.bind("Playroom")],["Cine",ir.bind("Cine")],["Música",ir.bind("Música")],["Canchita",ir.bind("Canchita")],["Plaza",ir.bind("Plaza")]])

func actividades():
	otra("Actividades",[["Cocinar",recetario],["Invernadero",ir.bind("Invernadero")],["Taller",ir.bind("Taller")],["Terraza",ir.bind("Terraza")],["Pintar",accion.bind("Pintar")],["TV",accion.bind("TV")],["Lavadero",ir.bind("Lavadero")],["Pileta",ir.bind("Pileta")],["Gimnasio",ir.bind("Gimnasio")],["Súper",ir.bind("Súper")]])

func recetario():
	cerrar()
	g.vida.afternoon.book()

func ir(k):
	cerrar()
	g.vida.go(k)

const Arte=preload("res://arte.gd")
const COLORES=["a873e8","7f9cf0","74c97c","c87be8","f07fb4","58c0a0","f0a544"]
# Con la rueda abierta Mora queda en el centro, de frente, y saluda.
var saludo=0.
var antes=[]
func mirando():return g!=null and g.sheet!=null and g.sheet.has_meta("rueda")
func encuadrar():
	if g.vida.first or g.free_cam or g.sitting or g.world.swimming:return false
	if antes.is_empty():
		antes=[g.yaw,g.pitch,g.radius,g.follow,g.center]
		g.mora.path.clear()
		g.mora.rotation.y=g.yaw
		if not g.house.upper and g.luma.position.distance_to(g.mora.position)<14. and g.luma.state!="Dormir":
			g.luma.go(g.mora.position+Vector3(cos(g.yaw),0,-sin(g.yaw))*.95+Vector3(sin(g.yaw),0,cos(g.yaw))*.25,true)
	return true
func tick(dt):
	if g==null:return
	if mirando() and not antes.is_empty():
		saludo=minf(1.,saludo+dt*2.6)
		var u=smoothstep(0.,1.,saludo)
		var share=.455*minf(g.hud.size.x,g.hud.size.y)/g.hud.size.y
		g.pitch=lerpf(antes[1],.1,u)
		g.radius=lerpf(antes[2],1.72/(share*2.*tan(deg_to_rad(g.vida.fov*.5))),u)
		g.center=g.center.lerp(g.mora.position+Vector3.UP*.86,1.-exp(-dt*9.))
		g.follow=false
		if g.luma.path.is_empty() and g.luma.position.distance_to(g.mora.position)<1.6:g.luma.rotation.y=lerp_angle(g.luma.rotation.y,g.yaw,1.-exp(-dt*6.))
	elif not antes.is_empty():
		g.pitch=antes[1]
		g.radius=antes[2]
		g.follow=antes[3]
		antes=[]
		saludo=0.

func _abrir(titulo,lista):
	if g.sheet!=null:return
	g.modal("2a164a1c")
	g.sheet.set_meta("reabrir",_abrir.bind(titulo,lista))
	g.sheet.set_meta("rueda",true)
	g.sheet.gui_input.connect(func(e):
		if (e is InputEventMouseButton or e is InputEventScreenTouch) and not e.pressed:cerrar())
	var vista=g.hud.size
	g.sound.play("clic")
	var corto=minf(vista.x,vista.y)
	var radio=corto*.363
	var n=lista.size()
	var ancho=minf(corto*.243,2.*radio*sin(PI/n)*.9)
	if n>8:ancho=minf(ancho,corto*.2)
	var centro=vista*.5
	if not encuadrar():centro=g.cam.unproject_position(g.mora.position+Vector3.UP*.6)
	var borde=Vector2.ONE*(radio+ancho*.5+4.)
	centro=centro.clamp(borde,(vista-borde).max(borde))
	var ring=Control.new()
	ring.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ring.position=centro
	g.sheet.add_child(ring)
	var u=corto/720.
	ring.draw.connect(func():
		ring.draw_arc(Vector2.ZERO,radio,0,TAU,128,Color("e0a94c66"),104*u,true)
		ring.draw_arc(Vector2.ZERO,radio,0,TAU,128,Color("f7cf7a88"),70*u,true)
		for j in 5:ring.draw_arc(Vector2.ZERO,radio-(54-j*2.4)*u,0,TAU,128,Color(1.,.93,.66,.2+.16*j),(9-j*1.6)*u,true)
		ring.draw_arc(Vector2.ZERO,radio+51*u,0,TAU,128,Color("fff0c0cc"),4*u,true))
	for i in n:
		var title=lista[i][0]
		var b=g.button(g.sheet,title,lista[i][1])
		var chico=ancho*(.9 if title=="Acciones" else 1.)
		b.custom_minimum_size=Vector2.ONE*chico
		b.clip_text=true
		b.size=b.custom_minimum_size
		b.position=centro+Vector2.from_angle(-PI/2+TAU*i/n)*radio-b.custom_minimum_size*.5
		Arte.burbuja(b,lista[i][2] if lista[i].size()>2 else COLORES[i%COLORES.size()],illustration(title),title,g.face.letter,centro if n<=8 else Vector2.ZERO,title=="Acciones")
		b.pivot_offset=b.size*.5
		b.scale=Vector2.ONE*.6
		b.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(b,"scale",Vector2.ONE,.2+.03*i)
	var x=g.face.round_button(g.sheet,"Cerrar",cerrar,"ffc4cf",int(76*(1.35 if g.face.tall() else 1.)))
	x.size=x.custom_minimum_size
	x.position=(centro+Vector2(-x.size.x*.5,radio+ancho*.5+26*u)) if g.face.tall() else (centro+Vector2(radio+ancho*.5+34*u,-x.size.y*.5))
	if titulo=="Mora":costado()

# Accesos rápidos a la izquierda, como en la lámina; con el teléfono parado van arriba.
func costado():
	var tall=g.face.tall()
	var box=GridContainer.new()
	g.sheet.add_child(box)
	box.columns=6 if tall else 1
	box.add_theme_constant_override("h_separation",12)
	box.add_theme_constant_override("v_separation",10)
	var lado=104 if tall else 92
	for k in ["Mochila","Mapa","Casa","Ropa","Editar","Luma"]:
		var b=g.face.round_button(box,k,func():
			cerrar()
			if k=="Mochila":g.vida.bag()
			else:g.act(k),"e4dcff",lado)
		b.icon=Arte.icono(k)
	box.reset_size()
	var full=Vector2(lado*box.columns+12*(box.columns-1),lado*ceili(6./box.columns)+10*(ceili(6./box.columns)-1))
	box.position=Vector2((g.hud.size.x-full.x)*.5,190.) if tall else Vector2(28.,(g.hud.size.y-full.y)*.5)

func illustration(title):
	if Arte.icono(title):return Arte.icono(title)
	if "  $" in title:return g.vida.icon(title.get_slice("  $",0))
	if title=="Comer y beber" or title=="Comer y\nbeber":return g.signs.get_icon("Comer y beber")
	var parts=title.split("\n")
	var key={"Buscar":"Mochila","Llamar":"Luma","Comer":"Pera","Beber":"Leche","Con Luma":"Luma","Caja":"Carrito","Ver todo":"Mochila"}.get(parts[0],parts[0])
	if parts.size()>1 and parts[0]!="Buscar":return g.vida.icon(parts[1])
	var icon=g.signs.get_icon(key)
	return icon if icon else g.vida.icon(key)

func sofa():
	objeto("Sofá",[["Sentarse",sentar.bind("Sentarse")],["Descansar",sentar.bind("Descansar")],["TV",sentar.bind("TV"),"Ver tele"],["Con Luma",sentar.bind("Con Luma"),"Mimar a Luma"]])

# Tarjeta «acciones de este objeto»: sirve para cualquier mueble con más de un uso.
func objeto(titulo,lista):
	if g.sheet!=null:return
	g.modal("2a164a22")
	g.sheet.set_meta("reabrir",objeto.bind(titulo,lista))
	g.sheet.gui_input.connect(func(e):
		if (e is InputEventMouseButton or e is InputEventScreenTouch) and not e.pressed:cerrar())
	g.sound.play("clic")
	var z=1.4 if g.face.tall() else 1.
	var w=400.*z
	var h=(96.+lista.size()*84.)*z
	var card=Panel.new()
	g.sheet.add_child(card)
	card.size=Vector2(w,h)
	card.position=Vector2((g.hud.size.x-w)*.5,g.hud.size.y-h-60.) if g.face.tall() else Vector2(g.hud.size.x-w-40.,(g.hud.size.y-h)*.5)
	card.add_theme_stylebox_override("panel",g.face.panel_box("f4eeff","cbb8f5"))
	g.sheet.set_meta("caja",Rect2(card.position,card.size))
	var head=Label.new()
	card.add_child(head)
	head.text=titulo
	head.size=Vector2(w,78*z)
	head.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	head.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	head.add_theme_font_size_override("font_size",int(32*z))
	head.add_theme_color_override("font_color",Color("4c2b69"))
	for i in lista.size():
		var b=g.button(g.sheet,lista[i][0],lista[i][1],"e4dcff")
		b.text=lista[i][2] if lista[i].size()>2 else lista[i][0]
		b.icon=illustration(lista[i][0])
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.icon_alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_constant_override("icon_max_width",int(54*z))
		b.add_theme_constant_override("h_separation",int(16*z))
		b.add_theme_font_size_override("font_size",int(27*z))
		b.custom_minimum_size=Vector2(w-44*z,74*z)
		b.size=b.custom_minimum_size
		b.position=card.position+Vector2(22*z,(80+i*84)*z)
	g.face.corner("Cerrar",cerrar)

func sentar(k):
	cerrar()
	g.rooms.interact("Sofá")
	if k=="Descansar":g.world.energy=1.
	elif k=="TV":g.act("Luma TV")
	elif k=="Con Luma":g.act(k)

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
	g.options("¿Qué hacemos?",["Saltar","Bailar","Sentarse","Correr","Moño","Editar"])

func saludar(k):
	cerrar()
	var nueva=g.gente.nivel(k)==0
	if nueva:g.gente.sumar(k,1)
	g.say(k+(" · Hola, me llamo "+k if nueva else " · ¡Te reconocí!"))
	g.mora.pose("Bailar",1.)

func cerrar():
	g.close_panel()
