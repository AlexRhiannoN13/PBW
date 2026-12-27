extends RefCounted
const RECIPES={
	"Pizza de Mora":[["Harina","Huevo","Sal","Levadura","Agua","Aceite","Tomate","Queso"],["Harina","Agua y levadura","Sal, aceite y huevo","Mezclar","Amasar","Dejar levar","Estirar","Salsa","Queso","A la bandeja","Abrir horno","Meter pizza","Cerrar horno","Hornear","Retirar","Cortar y servir"]],
	"Panqueques":[["Harina","Huevo","Leche"],["Batir","A la sartén","Dar vuelta","Servir"]],
	"Ensalada":[["Pera","Banana","Frutilla"],["Lavar","Cortar","Mezclar","Servir"]],
	"Licuado":[["Banana","Leche"],["Retirar fruta","Lavar","Cortar","Abrir tapa","Volcar fruta","Agregar líquido","Cerrar tapa","Licuar","Servir en vaso"]],
	"Helado":[["Leche","Frutilla"],["Batir","Congelar","Servir"]],
	"Hamburguesa":[["Pan","Carne","Queso","Tomate"],["Cortar tomate","Colocar sartén","Dorar","Dar vuelta","Cocinar el otro lado","Armar el pan","Queso","Tomate y salsa","Servir"]],
	"Fideos":[["Harina","Huevo","Agua","Tomate"],["Amasar","Cortar","Llenar olla","Colocar olla","Encender fuego","Hervir","Agregar fideos","Cocer","Escurrir","Salsa","Servir"]],
	"Torta de frutillas":[["Harina","Huevo","Leche","Frutilla"],["Masa de torta","Batir","Al molde","Hornear torta","Crema","Frutillas","Cortar la torta"]]}
const TIMES={"Hornear torta":8,"Licuar":4,"Dorar":4,"Cocinar el otro lado":4,"Cocer":7,"Dejar levar":9,"Hornear":12,"Congelar":8,"Hervir":7,"A la sartén":5}
var v
var g
var d={"schema":4,"oven_off":false,"fires":[false,false,false,false],"hood":false,"blend":["Banana","Leche"],"dirty_jar":false,"over":0.,"reserved":[],"due":false,"recipe":"","last":"","stage":0,"wait":0.,"open":false,"doses":6,"wash":"","garment":"","left":0.,"cat":"Luma","friend":"Coco","races":0,"Loro":"Pipo","Tortuga":"Menta","hasLoro":false,"hasTortuga":false,"goals":0,"baskets":0}
var lid
var cloth
var bottle
var drops=[]
var drum
var laundry
var oven
var hatch
var heat
var label
var scanner
var card_mesh
func setup(owner):
	v=owner
	g=v.g
	var c=v.c
	var m=g.home.items.Lavadora
	c.sections.Lavadora=m.position+Vector3(0,.055,1.42)
	lid=c.node(m,-.55,.83,1.09)
	for i in 32:
		var a=TAU*i/32
		c.b(lid,.55+.55*cos(a),.55*sin(a),0,.105,.12,.09,"a1d7dd").rotation.z=a
	var pane=c.e(lid,.55,0,0,1.,1.,.08,"a3d8fc")
	pane.material_override=c.h.paint("a3d8fc55",.1)
	pane.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	c.b(lid,1.04,0,.09,.1,.3,.1,"ffe8be")
	bottle=c.fruit(m,"Detergente",.43,1.82,.45,1.45)
	drum=c.node(m,0,.83,.83)
	c.e(drum,0,0,0,1.08,1.08,.14,"f9eee3")
	c.e(drum,0,0,.05,.89,.89,.15,"477b9d")
	for i in 5:c.e(drum,.28*cos(i*TAU/5),.28*sin(i*TAU/5),.14,.24,.21,.08,["96d8f7","fff4da"][i%2])
	var line=c.prop("Tendedero",-17,6,3.,.23)
	c.sections.Tendedero=line.position+Vector3(0,.055,.79)
	for s in [-1,1]:c.b(line,s*1.5,1,0,.09,2,.09,"935b58")
	c.b(line,0,1.76,0,3,.05,.06,"ffe3be")
	laundry=c.node(line,0,.79,0)
	for i in [-1,1]:c.b(laundry,i*.24,.97,0,.06,.17,.09,"ffb64e")
	for i in 5:drops.append(c.e(laundry,.15*(i-2),0,0,.049,.095,.049,"70cde8"))
	oven=c.prop("Horno",28.09,-11.95,1.36,1.15)
	c.sections.Horno=Vector3(28.09,.055,-10.83)
	c.b(oven,0,.65,-.45,1.36,1.3,.14,"47506b")
	for s in [-1,1]:
		c.b(oven,s*.625,.65,0,.11,1.3,1.05,"47506b")
		c.b(oven,0,.65+s*.53,0,1.18,.24,1.05,"47506b")
	heat=c.b(oven,0,.53,-.36,1.14,.72,.06,"f38b44")
	hatch=c.node(oven,0,.19,.55)
	var glass=c.b(hatch,0,.41,0,1.17,.82,.06,"8cbfda")
	var mat=c.h.paint("8cbfda48",.14)
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.material_override=mat
	c.b(hatch,0,.78,.09,1.16,.07,.1,"f4d7bc")
	for i in 4:c.e(oven,-.45+.3*i,1.15,.56,.15,.15,.09,"fff1d6")
	scanner=c.b(c.h.items.Caja,0,1.122,0,.19,.015,1.14,"ffdb74")
	scanner.hide()
	card_mesh=c.node(c.h.items.Caja,1.12,1.44,-.38)
	c.b(card_mesh,0,0,0,.42,.035,.27,"75dfd5")
	c.b(card_mesh,-.1,.02,0,.09,.018,.09,"ffcd62")
	card_mesh.hide()
	label=Label3D.new()
	c.h.items.Caja.add_child(label)
	label.position=Vector3(-1.49,2.12,-.21)
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.rotation.y=PI
	label.pixel_size=.004
	label.font_size=43
	label.outline_size=14
	for a in [g.mora,g.luma]:a.rebuild()
func restore(save):
	if not save is Dictionary:return
	for k in d:
		var x=save.get(k)
		if typeof(x)==typeof(d[k]):d[k]=x
		elif d[k] is int and x is float:d[k]=int(x)
	if not save.has("schema"):
		if d.recipe=="Pizza de Mora":d.stage=[3,4,5,6,7,10,14][clampi(d.stage,0,6)]
		if d.recipe=="Licuado":d.stage=[0,3,5][clampi(d.stage,0,2)]
		if d.recipe=="Fideos":
			d.reserved=["Harina","Huevo","Agua"]
			d.stage=[0,1,2,4][clampi(d.stage,0,3)]
	if int(save.get("schema",1))<3 and d.recipe=="Licuado":d.stage+=3
	if int(save.get("schema",1))<4:
		if d.recipe=="Hamburguesa" and d.stage>=4:d.stage+=2
		if d.recipe=="Fideos" and d.stage>=4:d.stage+=2
		var old_burner=g.house.stove.burner(d)
		if old_burner>=0:d.fires[old_burner]=true
	d.schema=4
	if d.fires.size()!=4 or not d.fires.all(func(on):return on is bool):d.fires=[false,false,false,false]
	if d.blend.size()<2 or d.blend.size()>6 or d.blend[-1] not in ["Agua","Leche"] or not d.blend.slice(0,-1).all(func(x):return x in FRUITS):d.blend=["Banana","Leche"]
	if d.recipe not in RECIPES:d.recipe=""
	if d.recipe=="":d.wait=0.
	if d.recipe!="":d.stage=clampi(d.stage,0,RECIPES[d.recipe][1].size()-1)
	d.due=d.due and not v.state.paid and not v.state.basket.is_empty()
func price(s):return 2+absi(s.hash())%8
func total(n=32):
	var sum=0
	for s in v.state.basket.slice(0,n):sum+=price(s)
	return sum
func payment():
	if not d.due:return
	v.panel("Caja de Vera   •   "+str(v.state.basket.size())+" productos   •   $"+str(total()))
	var amount=(int(total()/10)+1)*10
	v.btn(v.row(0),"Tarjeta de juguete",pay.bind(0),"9eead6")
	v.btn(v.row(1),"Billetes y monedas   $"+str(amount)+"   •   Vuelto $"+str(amount-total()),pay.bind(amount),"ffdc9e")
	v.btn(v.row(3),"Pagar después",v.close)
func pay(amount):
	if not d.due:return
	d.due=false
	v.state.paid=true
	label.text="✓   $"+str(total())
	g.sound.play("clic")
	g.save()
	if amount==0:
		card_mesh.position.z=-.88
		card_mesh.show()
		var swipe=g.create_tween()
		swipe.tween_property(card_mesh,"position:z",-.12,.37)
		swipe.tween_callback(card_mesh.hide)
	v.checkout()
	g.say("Vuelto $"+str(amount-total()) if amount else "¡Tarjeta aceptada!")
const FRUITS=["Banana","Frutilla","Pera","Manzana","Naranja"]
func ingredients(name):
	return d.blend if name=="Licuado" else RECIPES[name][0]

func choose_drink():
	if d.recipe!="":return
	v.panel("Mi bebida   •   Elegí las frutas")
	for i in 2:
		var r=v.row(i)
		for fruit in FRUITS.slice(i*3,i*3+3):
			var b=v.btn(r,fruit,toggle_fruit.bind(fruit),"91e8bc" if fruit in d.blend else "fff8eb")
			b.icon=v.icon(fruit)
	var row=v.row(2)
	for liquid in ["Agua","Leche"]:
		v.btn(row,"Jugo" if liquid=="Agua" else "Licuado",toggle_fruit.bind(liquid),"91e8bc" if liquid in d.blend else "fff8eb").icon=v.icon(liquid)
	v.btn(v.row(3),"Ver ingredientes",detail.bind("Licuado"))
	v.btn(v.row(4),"Volver",book)

func toggle_fruit(item):
	if d.recipe!="":return
	if item in ["Leche","Agua"]:d.blend[-1]=item
	elif item in FRUITS:
		if item not in d.blend:d.blend.insert(d.blend.size()-1,item)
		elif d.blend.size()>2:d.blend.erase(item)
	choose_drink()

func book():
	if d.recipe!="":detail(d.recipe);return
	v.panel("Mini Chef   •   Mi recetario")
	g.sheet.set_meta("reabrir",book)
	for i in 4:
		if i%2:continue
		var r=v.row(i)
		for name in RECIPES.keys().slice(i*2,i*2+4):
			var left=missing(name).size()
			var card=v.btn(r,name,choose_drink if name=="Licuado" else detail.bind(name),"fff1dc" if left else "b9f2d2")
			card.icon=v.icon(name)
			g.face.tile(card,Vector2(186,176),96,19)
			var badge=Label.new()
			card.add_child(badge)
			badge.text="−"+str(left) if left else "✓"
			badge.position=Vector2(card.custom_minimum_size.x-50,6)
			badge.size=Vector2(42,42)
			badge.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			badge.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
			badge.add_theme_font_size_override("font_size",24)
			badge.add_theme_color_override("font_color",Color.WHITE)
			badge.add_theme_stylebox_override("normal",g.face.pill("ff8fa8" if left else "3fbf83"))
	var footer=v.row(4)
	v.btn(footer,"Mezcla libre",v.kitchen)
	v.btn(footer,"Cerrar",v.close)
func missing(name):
	var stock=v.state.stock+v.state.bag
	var out=[]
	for s in ingredients(name):
		if s in stock:stock.erase(s)
		else:out.append(s)
	return out
func detail(name):
	var active=d.recipe!=""
	var needs=ingredients(name)
	var left=missing(name)
	v.panel(name+("    •    Paso "+str(d.stage+1)+" de "+str(RECIPES[name][1].size()) if active else "    •    "+("¡Tenemos todo!" if not left else "En rosa, lo que falta")))
	for i in 2:
		var r=v.row(i)
		for s in needs.slice(i*4,i*4+4):
			var b=v.btn(r,s,locate.bind(s),"ffa9bd" if not active and s in left else "c0efda")
			b.icon=v.icon(s)
			g.face.tile(b,Vector2(150,88),50,17)
	if active:
		if d.wait>0:v.btn(v.row(2),"Esperar   "+str(ceili(d.wait))+" s   ·   Actualizar",detail.bind(name))
		elif g.house.stove.paused(d):v.btn(v.row(2),"Volver a encender",g.house.stove.panel)
		else:
			var go=v.btn(v.row(2),"¡A cocinar!",g.house.prepare,"ffcf7f")
			go.icon=v.icon("Cocinar")
			g.face.tile(go,Vector2(230,88),44,20)
		v.btn(v.row(3),"Cancelar y devolver",cancel)
	elif not left and v.state.plate=="guardado" and not v.state.mix.size() and g.rooms.room=="Cocina" and g.mora.position.z<3.25:
		v.btn(v.row(2),"Preparar",start.bind(name),"ffcf7f")
	elif v.state.plate=="limpio":v.btn(v.row(2),"Guardar plato",v.store_dish)
	elif v.state.plate!="guardado" or v.state.mix:v.btn(v.row(2),"Terminar lo anterior",v.kitchen)
	elif left:
		var label=Label.new()
		label.text="Falta comprar lo rosa"
		label.add_theme_font_size_override("font_size",24)
		v.row(2).add_child(label)
	else:v.btn(v.row(2),"Ir a la cocina",v.go.bind("Cocina"))
	var r=v.row(4)
	if not active:v.btn(r,"Recetas",book)
	v.btn(r,"Cerrar",v.close)
func locate(s):
	for k in v.c.SECTORES:
		if s in v.c.SECTORES[k]:g.say(s+"   •   "+k)
func start(name):
	if d.recipe!="" or missing(name).size() or v.state.mix.size() or v.state.plate!="guardado":return
	d.reserved=ingredients(name).duplicate()
	d.over=0.
	d.oven_off=false
	for s in d.reserved:
		if s in v.state.stock:v.state.stock.erase(s)
		else:v.state.bag.erase(s)
	d.recipe=name
	v.sync_fridge()
	d.stage=0
	g.save()
	detail(name)
func cancel():
	if d.recipe=="":return
	var hot=g.house.stove.burner(d)
	if hot>=0:d.fires[hot]=false
	if d.over<20:v.state.stock.append_array(d.reserved if d.reserved else RECIPES[d.recipe][0])
	d.reserved=[]
	v.sync_fridge()
	d.over=0.
	d.oven_off=false
	d.recipe=""
	d.wait=0.
	v.close()
func advance():
	if d.recipe=="" or d.wait>0:return
	if d.over>=20:
		cancel()
		g.say("Se tostó demasiado. ¡Probemos otra vez!")
		return
	if g.house.stove.paused(d):g.house.stove.panel();return
	if d.recipe=="Hamburguesa":
		if d.stage==2:d.fires[3]=true
		if d.stage==5:d.fires[3]=false
	if d.recipe=="Fideos":
		if d.stage==4:d.fires[2]=true
		if d.stage==8:d.fires[2]=false
	var steps=RECIPES[d.recipe][1]
	d.wait=float(TIMES.get(steps[d.stage],0))
	d.stage+=1
	g.sound.play("clic")
	g.mora.pose("Comer",1.)
	if d.stage==steps.size():
		d.dirty_jar=d.recipe=="Licuado"
		d.last=d.recipe
		v.state.meal=[d.recipe,d.recipe]
		v.state.plate="servido"
		v.state.slices=6
		d.recipe=""
		v.refresh()
		v.close()
		g.say("¡A comer! Tocá el comedor")
	elif d.wait>0:
		v.close()
		g.say(steps[d.stage-1]+"   •   "+str(int(d.wait))+" s")
	else:
		g.save()
		detail(d.recipe)
func destination():
	if d.wash=="Doblada":return "Ropa"
	if d.wash in ["En brazos","Secando","Seca","Recogida"]:return "Tendedero"
	return "Lavadora"

func nearby():
	var target=destination()
	var p=Vector3(-3.65,.055,-5.4) if target=="Ropa" else v.c.sections[target]
	return not g.house.upper and g.mora.position.distance_to(p)<1.05

func walk_to_load():
	v.close()
	g.tapped(destination(),Vector2.ZERO)

func wash_menu():
	v.panel("Lavadero   •   "+d.garment+"   "+d.wash)
	var r=v.row(1)
	if not nearby():
		v.btn(r,"Ir a "+destination(),walk_to_load)
	elif d.left>0:
		v.btn(r,str(ceili(d.left))+" segundos   ·   Actualizar",wash_menu)
	elif d.wash in ["","Lista","Con jabón","Húmeda"]:
		v.btn(r,"Cerrar puerta" if d.open else "Abrir puerta",door)
		if d.open and d.wash=="":
			var clothes=v.row(2)
			for s in v.c.SECTORES["Ropa nueva"]:
				if s in v.state.stock:v.card(clothes,s,load_play.bind(s))
			v.btn(v.row(3),"Pijama",load_play.bind("Pijama"))
		elif d.wash=="Lista":v.btn(v.row(2),"Agregar detergente",cycle_play)
		elif not d.open and d.wash=="Con jabón":v.btn(v.row(2),"Iniciar lavado",cycle_play)
		elif d.open and d.wash=="Húmeda":v.btn(v.row(2),"Retirar ropa",cycle_play)
	else:
		v.btn(r,{"En brazos":"Tender","Seca":"Recoger","Recogida":"Doblar","Doblada":"Guardar en placard"}[d.wash],cycle_play)
	v.btn(v.row(4),"Cerrar",v.close)

# Cada paso del lavado se juega; recién al terminar cambia la ropa.
const GESTOS={"Lista":"Detergente","Con jabón":"Lavado","Húmeda":"Sacar ropa","En brazos":"Tender","Seca":"Recoger ropa","Recogida":"Doblar","Doblada":"Guardar ropa"}
func load_play(s):
	d.garment=s
	g.chef.play("Cargar ropa",func():load_wash(s),Callable(),func():d.garment="";sync_cloth(0.))
func cycle_play():
	if d.wash=="Lista" and d.doses==0 and "Detergente" not in v.state.stock and "Detergente" not in v.state.bag:cycle();return
	g.chef.play(GESTOS[d.wash],cycle)

func door():
	if not nearby() or d.wash not in ["","Lista","Con jabón","Húmeda"]:return
	d.open=not d.open
	g.sound.play("madera")
	g.save()
	wash_menu()

func load_wash(s):
	if not nearby() or not d.open or d.wash!="":return
	if s!="Pijama":
		if s not in v.c.SECTORES["Ropa nueva"] or s not in v.state.stock:return
		v.state.stock.erase(s)
	d.garment=s
	d.wash="Lista"
	g.save()
	wash_menu()

func cycle():
	if not nearby() or d.left>0:return
	match d.wash:
		"Lista":
			if d.doses==0:
				if "Detergente" in v.state.stock:v.state.stock.erase("Detergente")
				elif "Detergente" in v.state.bag:v.state.bag.erase("Detergente")
				else:
					g.say("Buscá detergente en Limpieza")
					return
				d.doses=6
			d.doses-=1
			d.wash="Con jabón"
			var pour=g.create_tween()
			pour.tween_property(bottle,"rotation:z",1.9,.42)
			pour.tween_property(bottle,"rotation:z",0.,.42)
			g.sound.play("clic")
		"Con jabón":
			if d.open:return
			d.wash="Lavando"
			d.left=22.
			g.sound.play("clic")
		"Húmeda":
			if not d.open or g.held!="":return g.say("Abrí la puerta con las manos libres")
			d.wash="En brazos"
			d.open=false
		"En brazos":
			d.wash="Secando"
			d.left=16.
		"Seca":
			if g.held!="":return g.say("Dejá el objeto para recoger la ropa")
			d.wash="Recogida"
		"Recogida":d.wash="Doblada"
		"Doblada":finish();return
		_:return
	sync_cloth(0.)
	g.save()
	if d.wash in ["Con jabón","Recogida"]:wash_menu()
	else:
		v.close()
		g.say(d.garment+" · "+d.wash+" · "+destination())

func finish():
	if d.wash!="Doblada" or not nearby():return
	if d.garment!="Pijama":v.state.stock.append(d.garment)
	d.garment=""
	d.wash=""
	d.left=0.
	sync_cloth(0.)
	v.close()
	g.save()
	g.say("¡Ropa limpia en el placard!")

func carrying():return d.wash in ["En brazos","Recogida","Doblada"]

func sync_cloth(dt):
	lid.rotation.y=move_toward(lid.rotation.y,-1.87 if d.open else 0.,dt*4.)
	laundry.visible=d.wash in ["Secando","Seca"]
	if d.wash=="Lavando":drum.rotate_z(dt*5.)
	if d.garment=="":
		if is_instance_valid(cloth):cloth.free()
		return
	var parent=g.mora if carrying() else (laundry if laundry.visible else drum)
	var pos=Vector3(0,.42,.41) if carrying() else (Vector3.ZERO if laundry.visible else Vector3(0,-.26,.16))
	var size=2.4 if laundry.visible else (1. if carrying() else 1.16)
	if not is_instance_valid(cloth):
		cloth=v.c.fruit(parent,"Buzo" if d.garment=="Pijama" else d.garment,pos.x,pos.y,pos.z,size)
		if d.wash=="Lista":cloth.position.z+=.68
	if parent!=cloth.get_parent():cloth.reparent(parent)
	var folded=d.wash=="Doblada"
	cloth.position=cloth.position.lerp(pos,1.-exp(-dt*9.))
	cloth.scale=cloth.scale.lerp(Vector3(1.,.42,1.8) if folded else Vector3.ONE*size,1.-exp(-dt*8.))
	cloth.quaternion=cloth.quaternion.slerp(Quaternion.IDENTITY,1.-exp(-dt*8.))
	for i in drops.size():
		var drop=drops[i]
		drop.visible=d.wash=="Secando" and d.left>i*3.
		drop.position.y=-fposmod(g.time*1.8+i*.2,.72)

func tick(dt):
	scanner.visible=v.scanning and absf(v.c.checkout.position.x)<.39
	var pizza=d.recipe=="Pizza de Mora"
	heat.visible=pizza and not d.oven_off and d.stage==14 and d.wait>0
	hatch.rotation.x=move_toward(hatch.rotation.x,1.47 if pizza and d.stage in [11,12,15] else 0.,dt*3.)
	if pizza and not d.oven_off and d.stage==14 and d.wait<=0:
		var was=d.over
		d.over+=dt
		if was<20 and d.over>=20:g.say("¡Uy, se tostó! Tocá el horno para retirar")
	sync_cloth(dt)
	g.sound.motor("lavadora",d.wash=="Lavando",g.mora.position.distance_to(drum.global_position))
	if d.left>0:
		d.left=maxf(0,d.left-dt*(.38 if g.rain and d.wash=="Secando" else 1.))
		if d.left==0:
			d.wash="Húmeda" if d.wash=="Lavando" else "Seca"
			sync_cloth(0.)
			g.say(d.garment+"   •   "+d.wash)
			g.sound.play("clic")
			g.save()
	if d.wait>0 and not (pizza and d.oven_off) and not g.house.stove.paused(d):
		d.wait=maxf(0,d.wait-dt)
		if d.wait==0:
			g.say("¡Listo!   •   "+d.recipe)
			g.sound.play("clic")
			g.save()
