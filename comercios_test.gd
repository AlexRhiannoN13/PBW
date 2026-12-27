extends SceneTree
# Comprar, hacer la fila, pasar los productos, pagar, y comer en la heladería y el café.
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
func drag(c,a,b):
	touch(c,a,true)
	for i in 6:
		var e=InputEventScreenDrag.new()
		e.position=c.at(a.lerp(b,(i+1)/6.))
		g._input(e)
	touch(c,b,false)
func steps(n,dt=.05):for i in n:g._process(dt)
func walk_to(k):
	g.hour=12.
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
	g.hour=12.
	market()
	icecream()
	cafe()
	print("COMERCIOS ","OK" if fallas==0 else "CON FALLAS")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.4).timeout
	quit(mini(fallas,100))

func market():
	var v=g.vida
	v.state.stock=[]
	v.state.bag=[]
	v.state.basket=[]
	g.gondola.receta="Pizza de Mora"
	var need=g.gondola.lista()
	check(need.size()>=4,"la lista está vacía")
	g.mora.position=Vector3(-8,.055,41)
	for s in need:
		for k in g.city.SECTORES:
			if not s in g.city.SECTORES[k]:continue
			walk_to(k)
			check(g.gondola.active() and g.gondola.sector==k,"no abre la góndola "+k)
			press(g.gondola,g.gondola.puesto(g.city.SECTORES[k].find(s)).get_center())
			break
	check(v.state.basket.size()==need.size(),"carrito "+str(v.state.basket))
	var n=v.state.basket.size()
	press(g.gondola,g.gondola.puesto(0).get_center())
	check(v.state.basket.size()==n+1,"no suma")
	press(g.gondola,Vector2(137,66))
	check(v.state.basket.size()==n,"no devuelve")
	g.gondola.leave()
	# Dos vecinos adelante: Mora espera su turno.
	var life=g.gente
	for f in life.filas.values():f.gente.clear()
	var two=["Ana","Max"]
	for i in 2:
		var a=life.todos[two[i]]
		life.soltar(a)
		a.path=[]
		a.pide=null
		a.plan=[]
		a.n.position=life.filas.caja.puntos[i]
		life.filas.caja.entrar(a)
		a.fila=life.filas.caja
		a.estado="fila"
	g.mora.position=Vector3(-3,.055,42.4)
	walk_to("Caja")
	check(g.turno.active() and life.filas.caja.puesto(g.turno.yo)>0,"no espera su turno")
	var waited=0
	while not g.caja.active() and waited<900:
		g._process(.05)
		waited+=1
	print("espera ",waited*.05," s")
	check(g.caja.active() and waited>60,"no llega su turno")
	check(g.mora.position.distance_to(life.filas.caja.puntos[0])<.5,"no avanza hasta la caja")
	var total=v.afternoon.total()
	for i in 600:
		if g.caja.fase()!="cinta":break
		steps(1)
		if g.caja.pos.x<124.:drag(g.caja,g.caja.pos,Vector2(36,54))
	check(g.caja.fase()=="pago","no termina de pasar")
	g.save()
	press(g.caja,g.caja.billete(3).get_center())
	check(g.caja.plata==5,"billete")
	for i in 40:
		if g.caja.fase()!="pago":break
		press(g.caja,g.caja.billete(2).get_center())
	check(v.state.paid and g.caja.fase()=="bolsas","no paga "+str(total))
	press(g.caja,Vector2(40,60))
	check(v.state.bag.size()==n and v.state.basket.is_empty() and not v.state.paid,"bolsas")
	steps(1)
	check(g.sheet==null and life.filas.caja.puesto(g.turno.yo)<0 and not v.scanning,"queda en la fila")
	check(v.afternoon.missing("Pizza de Mora").is_empty(),"la compra no sirve para la receta")
	# Con tarjeta y envío.
	v.state.basket=["Pera"]
	g.mora.position=life.filas.caja2.puntos[0]
	for f in life.filas.values():f.gente.clear()
	walk_to("Caja 2")
	for i in 200:
		if g.caja.fase()!="cinta":break
		steps(1)
		if g.caja.pos.x<124.:press(g.caja,g.caja.pos)
	press(g.caja,Vector2(25,80))
	steps(20)
	check(v.state.paid,"tarjeta")
	press(g.caja,Vector2(120,60))
	check("Pera" in v.state.stock,"envío")
	print("SÚPER")

func icecream():
	for f in g.gente.filas.values():f.gente.clear()
	var m=g.mostrador
	g.mora.position=Vector3(13,.055,25)
	walk_to("Heladería")
	check(m.active() and m.local=="Heladería","heladería")
	press(m,Vector2(105,89))
	check(m.fase=="armar","se come sin helado")
	for i in 3:press(m,m.gusto(i).get_center())
	press(m,m.toque(0).get_center())
	press(m,Vector2(60,86))
	check(m.bolas==[0,1,2] and m.toques==[0] and m.vaso==1,"armado")
	press(m,Vector2(105,89))
	check(m.fase=="comer" and m.silla!=null,"no se sienta")
	check(g.gente.filas.helado.puesto(g.turno.yo)<0,"ocupa la fila sentada")
	g.world.food=.2
	steps(5)
	for i in 6:press(m,Vector2(80,40))
	check(g.world.food==1. and not m.active() and g.gente.sitios.helado.all(func(s):return s.de==null or s.de.k!="Mora"),"no termina el helado")
	walk_to("Heladería")
	press(m,m.gusto(4).get_center())
	press(m,Vector2(142,89))
	check(g.world.flavors[4] in g.vida.state.bag,"para llevar")
	print("HELADERÍA")

func cafe():
	var m=g.mostrador
	g.mora.position=Vector3(13,.055,48)
	walk_to("Café")
	if g.turno.active():
		for i in 900:
			steps(1)
			if m.active():break
	check(m.active() and m.local=="Café","café")
	press(m,m.taza(0).get_center())
	touch(m,Vector2(40,43),true)
	steps(40)
	touch(m,Vector2(40,43),false)
	check(m.lleno>.9,"no se sirve")
	press(m,m.dulce(0).get_center())
	press(m,m.dulce(1).get_center())
	check(m.plato==["Medialuna","Galleta"],"plato")
	press(m,Vector2(105,89))
	for i in 6:press(m,Vector2(80,40))
	check(g.sheet==null and g.mora.position.y<.1,"no se levanta de la mesa")
	print("CAFÉ")
