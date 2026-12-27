extends RefCounted
const RECIPES={
	"Pizza de Mora":[["Harina","Huevo","Sal","Levadura","Agua","Aceite","Tomate","Queso"],["Harina","Agua y levadura","Sal, aceite y huevo","Mezclar","Amasar","Dejar levar","Estirar","Salsa","Queso","A la bandeja","Abrir horno","Meter pizza","Cerrar horno","Hornear","Retirar","Cortar y servir"]],
	"Panqueques":[["Harina","Huevo","Leche"],["Batir","A la sartén","Dar vuelta","Servir"]],
	"Ensalada":[["Pera","Banana","Frutilla"],["Lavar","Cortar","Mezclar","Servir"]],
	"Licuado":[["Banana","Leche"],["Abrir tapa","Banana","Leche","Cerrar tapa","Licuar","Servir"]],
	"Helado":[["Leche","Frutilla"],["Batir","Congelar","Servir"]],
	"Hamburguesa":[["Pan","Carne","Queso","Tomate"],["Cortar tomate","A la plancha","Dorar","Armar el pan","Queso","Tomate y salsa","Servir"]],
	"Fideos":[["Harina","Huevo","Agua","Tomate"],["Amasar","Cortar","Llenar olla","Hervir","Agregar fideos","Cocer","Escurrir","Salsa","Servir"]]}
const TIMES={"Licuar":4,"Dorar":6,"Cocer":7,"Dejar levar":9,"Hornear":12,"Congelar":8,"Hervir":7,"A la sartén":5}
var v
var g
var d={"schema":2,"over":0.,"reserved":[],"due":false,"recipe":"","last":"","stage":0,"wait":0.,"wash":"","garment":"","left":0.,"cat":"Luma","friend":"Coco","races":0,"Loro":"Pipo","Tortuga":"Menta","hasLoro":false,"hasTortuga":false,"goals":0,"baskets":0}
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
	oven=c.prop("Horno",23.38,-.95,1.1,1.)
	oven.rotation.y=-PI/2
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
func book():
	if d.recipe!="":detail(d.recipe);return
	v.panel("Mini Chef   •   Mi recetario")
	for i in 4:
		var r=v.row(i)
		for name in RECIPES.keys().slice(i*2,i*2+2):
			var left=missing(name).size()
			var card=v.btn(r,name+("   −"+str(left) if left else "   ✓"),detail.bind(name),"ffdfae" if left else "9eead6")
			card.icon=v.icon(name)
			card.custom_minimum_size=Vector2(347,78)
	var footer=v.row(4)
	v.btn(footer,"Mezcla libre",v.kitchen)
	v.btn(footer,"Cerrar",v.close)
func missing(name):
	var stock=v.state.stock+v.state.bag
	var out=[]
	for s in RECIPES[name][0]:
		if s in stock:stock.erase(s)
		else:out.append(s)
	return out
func detail(name):
	var active=d.recipe!=""
	var needs=RECIPES[name][0]
	var left=missing(name)
	v.panel(name+("    •    Paso "+str(d.stage+1)+" de "+str(RECIPES[name][1].size()) if active else "    •    "+("¡Tenemos todo!" if not left else "En rosa, lo que falta")))
	for i in 2:
		var r=v.row(i)
		for s in needs.slice(i*4,i*4+4):
			var b=v.btn(r,s,locate.bind(s),"ffa9bd" if not active and s in left else "c0efda")
			b.icon=v.icon(s)
	if active:
		if d.wait>0:v.btn(v.row(2),"Esperar   "+str(ceili(d.wait))+" s   ·   Actualizar",detail.bind(name))
		else:v.btn(v.row(2),RECIPES[name][1][d.stage],g.house.prepare,"ffcf7f")
		v.btn(v.row(3),"Cancelar y devolver",cancel)
	elif not left and v.state.plate=="guardado" and not v.state.mix.size() and g.rooms.room=="Cocina" and g.mora.position.z<3.25:
		v.btn(v.row(2),"Preparar",start.bind(name),"ffcf7f")
	elif v.state.plate=="limpio":v.btn(v.row(2),"Guardar plato",v.store_dish)
	elif v.state.plate!="guardado" or v.state.mix:v.btn(v.row(2),"Terminar lo anterior",v.kitchen)
	elif left:v.btn(v.row(2),"Ir al súper",v.go.bind("Súper"))
	else:v.btn(v.row(2),"Ir a la cocina",v.go.bind("Cocina"))
	var r=v.row(4)
	if not active:v.btn(r,"Recetas",book)
	v.btn(r,"Cerrar",v.close)
func locate(s):
	for k in v.c.SECTORES:
		if s in v.c.SECTORES[k]:g.say(s+"   •   "+k)
func start(name):
	if d.recipe!="" or missing(name).size() or v.state.mix.size() or v.state.plate!="guardado":return
	d.reserved=RECIPES[name][0].duplicate()
	d.over=0.
	for s in d.reserved:
		if s in v.state.stock:v.state.stock.erase(s)
		else:v.state.bag.erase(s)
	d.recipe=name
	d.stage=0
	g.save()
	detail(name)
func cancel():
	if d.recipe=="":return
	if d.over<20:v.state.stock.append_array(d.reserved if d.reserved else RECIPES[d.recipe][0])
	d.reserved=[]
	d.over=0.
	d.recipe=""
	d.wait=0.
	v.close()
func advance():
	if d.recipe=="" or d.wait>0:return
	if d.over>=20:
		cancel()
		g.say("Se tostó demasiado. ¡Probemos otra vez!")
		return
	var steps=RECIPES[d.recipe][1]
	d.wait=float(TIMES.get(steps[d.stage],0))
	d.stage+=1
	g.sound.play("clic")
	g.mora.pose("Comer",1.)
	if d.stage==steps.size():
		d.last=d.recipe
		v.state.meal=[d.recipe,d.recipe]
		v.state.plate="servido"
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
func wash_menu():
	v.panel("Lavadero   •   "+d.garment+"   "+d.wash)
	if d.wash=="":
		var r=v.row(1)
		for s in v.c.SECTORES["Ropa nueva"]:
			if s in v.state.stock:v.card(r,s,load_wash.bind(s))
		if r.get_child_count()==0:v.btn(r,"Buscar ropa en el súper",v.go.bind("Súper"))
		v.btn(v.row(2),"Pijama rápido",quick)
	elif d.left>0:v.btn(v.row(1),str(ceili(d.left))+" segundos   ·   Actualizar",wash_menu)
	else:v.btn(v.row(1),{"Lista":"Jabón e iniciar","Húmeda":"Colgar afuera","Seca":"Guardar en placard"}.get(d.wash,"Seguir"),cycle)
	if d.wash!="":v.btn(v.row(3),"Devolver al placard",finish)
	var footer=v.row(4)
	v.btn(footer,"Mezcla libre",v.kitchen)
	v.btn(footer,"Cerrar",v.close)
func quick():
	v.close()
	g.world.interact("Lavadora")
func load_wash(s):
	if d.wash!="" or s not in v.state.stock:return
	v.state.stock.erase(s)
	d.garment=s
	d.wash="Lista"
	g.save()
	wash_menu()
func cycle():
	match d.wash:
		"Lista":d.wash="Lavando";d.left=22.;g.sound.play("lluvia")
		"Húmeda":d.wash="Secando";d.left=16.
		"Seca":finish();return
	v.close()
func finish():
	if d.garment!="":v.state.stock.append(d.garment)
	d.garment=""
	d.wash=""
	d.left=0.
	v.close()
func tick(dt):
	scanner.visible=v.scanning and absf(v.c.checkout.position.x)<.39
	var pizza=d.recipe=="Pizza de Mora"
	heat.visible=pizza and d.stage==14 and d.wait>0
	hatch.rotation.x=move_toward(hatch.rotation.x,1.47 if pizza and d.stage in [11,12,15] else 0.,dt*3.)
	if pizza and d.stage==14 and d.wait<=0:
		var was=d.over
		d.over+=dt
		if was<20 and d.over>=20:g.say("¡Uy, se tostó! Tocá el horno para retirar")
	laundry.visible=d.wash in ["Secando","Seca"]
	if laundry.visible and laundry.get_child_count()==2:v.c.fruit(laundry,d.garment,0,0,0,2.4)
	if not laundry.visible and laundry.get_child_count()>2:laundry.get_child(2).free()
	if d.wash=="Lavando":drum.rotate_z(dt*5.)
	if d.left>0:
		d.left=maxf(0,d.left-dt*(.38 if g.rain and d.wash=="Secando" else 1.))
		if d.left==0:
			d.wash="Húmeda" if d.wash=="Lavando" else "Seca"
			g.say(d.garment+"   •   "+d.wash)
			g.sound.play("clic")
			g.save()
	if d.wait>0:
		d.wait=maxf(0,d.wait-dt)
		if d.wait==0:
			g.say("¡Listo!   •   "+d.recipe)
			g.sound.play("clic")
			g.save()
