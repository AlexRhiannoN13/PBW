extends SceneTree
# Capturas sueltas de momentos del juego. Argumentos: carpeta, alto|ancho, momentos...
var g
func _initialize():call_deferred("run")
func shot(path):
	RenderingServer.render_loop_enabled=true
	for j in 4:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	RenderingServer.render_loop_enabled=false
func look(x,y,z,dist,pitch=.62,yaw=0.):
	g.free_cam=true
	g.follow=false
	g.center=Vector3(x,y,z)
	g.radius=dist
	g.pitch=pitch
	g.yaw=yaw
func steps(n):
	for i in n:g._process(.05)
func run():
	var a=Array(OS.get_cmdline_user_args()).filter(func(s):return not s.begins_with("--"))
	root.size=Vector2i(780,1688) if a[1]=="alto" else Vector2i(1688,780)
	RenderingServer.render_loop_enabled=false
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.act("Inicio")
	g.hour=11.
	for k in a.slice(2):
		if g.sheet:g.chef.leave() if g.chef.active() else g.close_panel()
		await call(k)
		await shot("%s/%s_%s.png"%[a[0],k,a[1]])
	quit()
func cocina():
	g.mora.position=Vector3(21.,.055,-4.6)
	steps(20)
	look(24,.9,-6.4,17.,.55)
	steps(30)
	g.hud.hide()
func cocina_cerca():
	g.hud.hide()
	g.mora.position=g.city.sections.Tabla
	look(24.4,1.4,-9.6,9.,.3)
	steps(30)
func pizza():
	g.hud.show()
	g.free_cam=false
	g.vida.state.plate="servido"
	g.vida.state.meal=["Pizza de Mora","Pizza de Mora"]
	g.vida.state.slices=6
	g.vida.refresh()
	g.mora.position=g.city.sections.Comedor
	g.interact("Comedor")
	steps(40)
func porcion():
	await pizza()
	g.chef.tareas.take(1)
	steps(13)
func bocado():
	await pizza()
	g.chef.tareas.take(1)
	steps(26)

func arriba(p=Vector3(0,4.175,-1)):
	g.house.upper=true
	g.mora.position=p
	g.mora.rotation.y=0
	steps(20)
	g.hud.hide()
func playroom():
	arriba(Vector3(-9,4.175,-1.5))
	look(-7.,4.9,-7.,17.,.62)
	steps(40)
func fichines():
	arriba(Vector3(-15,4.175,-9.4))
	look(-13.8,5.3,-11.,8.,.3)
	steps(40)
func mesas():
	arriba(Vector3(-9.5,4.175,-2.4))
	look(-6.4,4.9,-4.6,11.,.7)
	steps(40)
func gimnasio():
	arriba(Vector3(12,4.175,-5.))
	look(12.,5.1,-8.,13.5,.42)
	steps(40)
func estudio():
	arriba(Vector3(24,4.175,-9.))
	look(24.,5.2,-8.6,12.,.35)
	steps(40)
func aparato(k):
	g.house.upper=true
	g.hud.show()
	g.free_cam=false
	g.mora.position=g.house.goals[k]
	g.interact(k)
	steps(20)
	g.chef.assist()
	steps(45)
func cinta():aparato("Cinta")
func pesas():aparato("Pesas")
func bolsa():aparato("Bolsa")
func yoga():aparato("Yoga")
func baile():aparato("Baile")
func rebote():aparato("Rebote")
func pedales():aparato("Pedales")
func jugar(k,n=30):
	g.house.upper=true
	g.hud.show()
	g.mora.position=g.house.goals[k]
	g.interact(k)
	steps(n)
func pool():
	jugar("Pool")
	g.salon.aim=Vector2(50,100)
	g.salon.point=Vector2(47,124)
	g.salon.fingers[0]=g.salon.point
	g.salon.queue_redraw()
func pong():jugar("Ping pong",50)
func metegol():jugar("Metegol",40)
func pinball():jugar("Pinball",60)
func estrellas():jugar("Estrellas",70)
func topos():jugar("Topos",70)
func ladrillos():jugar("Ladrillos",70)
func casero(k):
	if g.house.upper:g.house.upper=false
	g.hud.show()
	g.free_cam=false
	g.mora.position=Vector3(0,.055,-2)
	steps(10)
	g.chef.play(k)
	steps(10)
	g.chef.progress=.0
	steps(12)
func bañarse():
	casero("Bañarse")
	g.chef.task.i=2
	g.chef.next_step()
	g.chef.assist()
	steps(30)
func platos():
	casero("Lavar platos")
	g.chef.task.i=1
	g.chef.next_step()
	g.chef.assist()
	steps(25)
func ordenar():casero("Ordenar")
func dormir():
	casero("Dormir")
	g.chef.task.i=2
	g.chef.next_step()
	steps(20)
func regar():
	casero("Regar")
	g.chef.assist()
	steps(30)

func cuarto(x,z,dist,pitch):
	if g.house.upper:g.house.upper=false
	g.mora.position=Vector3(x,.055,-6.6)
	steps(20)
	g.hud.hide()
	g.follow=true
	g.free_cam=false
	g.yaw=0.
	g.pitch=pitch
	g.radius=dist
	steps(40)
func fondo_baño():cuarto(-12,-6.,16.,.6)
func fondo_lavadero():cuarto(-24,-6.,16.,.6)

func consola():
	g.hud.show()
	g.vida.games.console()
	steps(4)
func compu():
	g.hud.show()
	g.vida.games.desktop()
	steps(4)
func tele():
	g.hud.show()
	g.act("TV")
	steps(4)
func tocador():
	g.hud.show()
	g.mora.position=Vector3(-12,.055,-10.6)
	steps(20)
	g.interact("Tocador")
	steps(6)

func con(k,n=30):
	g.hud.show()
	g.free_cam=false
	g.follow=true
	g.vida.close()
	if k in g.house.goals:
		g.house.upper=true
		g.mora.position=g.house.goals[k]
	elif k in g.city.sections:
		g.house.upper=false
		g.mora.position=g.city.sections[k]
	g.interact(k)
	steps(n)
func piano():
	con("Piano")
	g.musica.song="Estrellita"
	for i in 5:
		g.musica.strike(g.musica.notes()[g.musica.index])
		steps(2)
func bateria():
	con("Batería")
	g.musica.strike(1)
	g.musica.strike(2)
	steps(1)
func guitarra():
	con("Guitarra")
	g.musica.strike(2)
	steps(1)
func canto():
	con("Micrófono")
	g.musica.song="Que los cumplas"
	g.musica.strike(0)
	steps(2)
func xilofono():con("Xilófono")
func musica():
	subir()
	look(24,Y+.8,-6.,15.,.6)
	steps(20)
const Y=4.12
func subir():
	g.vida.close()
	g.house.upper=true
	g.mora.position=g.house.goals.Bajar
	g.hud.hide()
	steps(3)
func cine():
	subir()
	g.mora.position=g.house.goals.Pochoclera
	look(2.5,Y+.8,-7.,14.5,.6)
	steps(20)
func cartelera():con("Cartelera")
func pelicula(i=0,when=20.):
	con("Butacas")
	g.sala.popcorn=1
	g.sala.watch(i)
	g.sala.t=when
	steps(20)
func pelicula2():pelicula(1,20.)
func pelicula3():pelicula(2,13.)
func pelicula4():pelicula(0,4.)
func pelicula5():pelicula(3,6.)
func pelicula6():pelicula(1,31.)
func pochoclos(i=2):
	con("Pochoclera",4)
	g.chef.task.i=i
	g.chef.next_step()
	steps(6)
func balde():pochoclos(3)
func huerta():
	g.vida.close()
	g.house.upper=false
	for i in 4:
		g.huerta.plots[i]={"k":["Frutilla","Tomate","Manzana","Pera"][i],"e":[5,5,4,2][i],"t":[0.,0.,10.,20.][i]}
	g.huerta.redraw_all()
	g.mora.position=Vector3(27,.055,11.)
	g.hud.hide()
	look(27,.9,8.,13.,.6)
	steps(20)
func cantero():
	await huerta()
	g.free_cam=false
	g.follow=true
	g.mora.position=g.city.sections["Cantero 1"]
	g.autofocus()
	steps(30)
func plantar(i=0):
	g.hud.show()
	g.huerta.plots[0]={"k":"Frutilla","e":5,"t":0.}
	g.mora.position=g.city.sections["Cantero 1"]
	g.chef.play("Plantar")
	g.chef.task.i=i
	g.chef.next_step()
	steps(6)
	if i==0:
		for m in g.chef.marks.slice(0,3):m.ok=true
func bichos():
	plantar()
	g.chef.play("Cuidar la planta")
	steps(5)
func cosecha():
	plantar()
	g.chef.play("Cosechar")
	steps(5)
func torta():
	await pizza()
	g.chef.leave()
	g.vida.state.plate="servido"
	g.vida.state.meal=["Torta de frutillas","Torta de frutillas"]
	g.vida.state.slices=6
	g.vida.refresh()
	g.interact("Comedor")
	steps(30)
func porcion_torta():
	await torta()
	g.chef.tareas.take(1)
	steps(16)
func receta(stage):
	g.vida.close()
	g.hud.show()
	var a=g.vida.afternoon
	a.d.recipe="Torta de frutillas"
	a.d.stage=stage
	a.d.wait=0.
	g.mora.position=g.city.sections[g.house.workstation()]
	g.autofocus()
	g.chef.open_step(a.RECIPES[a.d.recipe][1][stage],func():pass)
	steps(4)
	for i in 14:g.chef.auto(.05);g.chef.beat(.05)
func crema():receta(4)
func frutillas():receta(5)
func cortar_torta():receta(6)
func mapa():
	g.vida.close()
	g.hud.show()
	g.vida.mapa()
	steps(4)

func terraza():
	subir()
	g.mora.position=Vector3(-24.,Y+.055,-3.)
	look(-24,Y+.8,-6.5,17.,.62)
	steps(20)
func terraza_afuera():
	g.house.upper=false
	g.hud.hide()
	g.mora.position=Vector3(-20,.055,9.)
	look(-20,3.,2.,24.,.42)
	steps(20)
func biblioteca():con("Biblioteca")
func cuento(k="El dragón Achís",p=0):
	con("Biblioteca")
	g.cuentos.start(k)
	g.cuentos.page=p
	g.cuentos.taps=1
	steps(30)
func cuento2():cuento("La semilla viajera",3)
func cuento3():cuento("Luma busca su moño",1)
func telescopio():
	con("Telescopio")
	g.cielo.figure="Gatita"
	g.cielo.linked=5
	steps(2)
func telescopio2():
	con("Telescopio")
	g.cielo.figure="Gatita"
	g.cielo.linked=9
	g.cielo.reveal=1.
	steps(4)
func paraguaya():con("Hamaca paraguaya")
func taller():
	g.vida.close()
	g.house.upper=false
	g.hud.hide()
	g.obras.made=[["Jarrón",0],["Collar",2],["Robot",3],["Barrilete",4],["Jarrón",1]]
	g.obras.refresh()
	g.mora.position=Vector3(-24,.055,-1.)
	look(-24,.9,-2.6,14.,.6)
	steps(20)
func torno(i=1,k="Jarrón"):
	taller()
	g.hud.show()
	g.free_cam=false
	g.mora.position=g.city.sections.Torno
	g.autofocus()
	g.chef.play(k)
	g.chef.task.i=i
	g.chef.next_step()
	for j in 12:g.chef.auto(.05);g.chef.beat(.05)
func jarron():torno(2)
func collar():torno(0,"Collar")
func robot():torno(0,"Robot")
func barrilete():torno(1,"Barrilete")
func vestidor():
	g.vida.close()
	g.house.upper=false
	g.hud.hide()
	g.mora.position=Vector3(-12,.055,-1.)
	look(-12,.9,-2.6,14.,.6)
	steps(20)
func desfile(k="Princesa"):
	con("Pasarela",10)
	g.pasarela.wear(k)
	g.pasarela.strike(0)
	steps(8)
func de_cerca(k,dist=9.):
	con("nada",1)
	g.house.upper=false
	g.mora.position=g.city.sections[k]
	g.autofocus()
	g.radius=dist
	steps(40)
func taller2():
	taller()
	de_cerca("Torno")
func taller3():
	taller()
	de_cerca("Obras")
func vestidor2():de_cerca("Vestidor")
func vestidor3():de_cerca("Pasarela")
func desfile2():
	desfile("Hada")
	g.pasarela.strike(4)
	steps(8)
func control():
	g.house.upper=false
	g.mora.position=Vector3(14,.055,-6.)
	g.hud.show()
	steps(3)
	g.act("TV")
	g.act("Luma TV")
	steps(30)
func escritorio():
	g.hud.show()
	g.compu.desktop()
	steps(30)

func barrio(secs=2400):
	g.house.upper=false
	g.hour=12.
	g.gente.rng.seed=7
	g.mora.position=Vector3(-8,.055,33.4)
	for i in secs:
		if i%40==0:g.hour=12.
		g.gente.tick(.05)
		g.city.tick(.05,g.vida)
	g.hud.hide()
	look(-14,.6,27.,19.,.72,0.)
	steps(6)
func charla(k="Ana",mode="menu"):
	g.house.upper=false
	g.hour=12.
	g.hud.show()
	var a=g.gente.todos[k]
	a.n.position=Vector3(-8,.055,31.)
	a.path=[]
	a.pide=null
	a.estado="pasea"
	a.t=99.
	g.mora.position=Vector3(-9.4,.055,31.4)
	g.gente.sumar(k,12)
	g.gente.aprender(k,"Pintar")
	g.amigos.meet(k)
	g.amigos.clock=2.
	if mode!="menu":g.amigos.elegir(mode)
	steps(24)
func charla2():charla("Dante","Charlar")
func charla3():charla("Leo","Jugar")
func charla4():charla("Nina","Merienda")
func amigos():
	g.hud.show()
	for i in 7:g.gente.sumar(g.gente.PERSONAS.keys()[i],[1,12,30][i%3])
	g.amigos.album()
	steps(6)
func ficha():
	amigos()
	g.gente.aprender("Alma","Libros")
	g.amigos.modo="ficha"
	g.amigos.cosa="Alma"
	steps(2)
func fiesta(phase=0):
	g.hud.show()
	for i in 6:g.gente.sumar(g.gente.PERSONAS.keys()[i],12)
	g.fiesta.empezar()
	for i in 700:g.gente.tick(.05)
	steps(50)
	g.fiesta.fase=phase
	if phase==2:g.fiesta.fin=9.
	steps(12)
func fiesta2():fiesta(1)
func fiesta3():fiesta(2)
func compra(k="Verdulería"):
	g.house.upper=false
	g.hour=12.
	g.hud.show()
	g.gondola.receta="Torta de frutillas"
	g.vida.state.basket=["Leche","Huevo","Pera"]
	g.mora.position=g.city.sections[k]
	g.vida.department(k)
	g.radius=9.
	steps(40)
func compra2():compra("Lácteos")
func caja(phase=0):
	g.house.upper=false
	g.hour=12.
	g.hud.show()
	g.vida.state.basket=["Leche","Huevo","Pera","Queso","Frutilla"]
	g.mora.position=g.city.sections.Caja
	g.turno.pedir(g.gente.filas.caja,g.caja.abrir.bind(0))
	if phase:g.vida.afternoon.d.due=true;g.vida.scanning=false
	if phase==2:g.vida.state.paid=true
	for i in 2:g.caja.pasar()
	steps(40)
func caja2():caja(1)
func caja3():caja(2)
func turno():
	g.house.upper=false
	g.hour=12.
	g.hud.show()
	g.vida.state.basket=["Leche"]
	var f=g.gente.filas.caja
	for i in 2:
		var a=g.gente.todos[["Ana","Max"][i]]
		g.gente.soltar(a)
		a.path=[]
		a.n.position=f.puntos[i]
		f.entrar(a)
		a.fila=f
		a.estado="fila"
	g.mora.position=f.puntos[2]
	g.yaw=PI-.9
	g.vida.turno_caja(0)
	steps(30)
func mercado():
	g.house.upper=false
	g.hour=12.
	g.hud.hide()
	g.mora.position=Vector3(-8,.055,46)
	g.autofocus()
	g.yaw=PI-.3
	g.pitch=.62
	g.radius=17.
	steps(60)
func heladeria(eat=false,k="Heladería"):
	g.house.upper=false
	g.hour=12.
	g.hud.show()
	g.mora.position=g.city.sections[k]
	var m=g.mostrador
	m.abrir(k)
	m.bolas=[1,4,0]
	m.toques=[0,3]
	m.bebida=0
	m.lleno=.8
	m.plato=["Medialuna","Alfajor"]
	if eat:
		var a=g.gente.todos.Dante
		var s=g.gente.sitios["helado" if k=="Heladería" else "cafe"][0]
		g.gente.soltar(a)
		a.path=[]
		a.sitio=s
		s.de=a
		a.estado="hace"
		a.dur=0.
		a.t=99.
		a.n.position=s.p
		m.sentarse()
		m.mordidas=2
	steps(40)
func heladeria2():heladeria(true)
func cafe():heladeria(false,"Café")
func cafe2():heladeria(true,"Café")

func plaza(k="",pts=3):
	g.house.upper=false
	g.hour=15.
	g.hud.hide()
	g.mora.position=Vector3(-14,.055,26.4)
	if k=="":
		g.mora.position=Vector3(-13.,.055,26.)
		g.autofocus()
		g.yaw=PI-.2
		g.pitch=.5
		g.radius=15.
		steps(60)
		return
	g.hud.show()
	var a=g.gente.todos.Leo
	g.gente.soltar(a)
	a.path=[]
	a.n.position=g.plaza.LUGAR[k]+Vector3(1.4,.055,-1.4)
	a.estado="pasea"
	a.t=99.
	g.interact(k)
	for i in 120:g.gente.tick(.05)
	g.plaza.puntos=pts
	g.plaza.veloz=1.
	g.plaza.sortija=.8
	steps(24)
func hamacas():plaza("Hamacas")
func subibaja():plaza("Subibaja")
func calesita():plaza("Calesita")
func arenero():
	plaza()
	g.hud.show()
	g.mora.position=g.city.sections.Arenero
	g.chef.play("Castillo de arena")
	g.chef.task.i=2
	g.chef.next_step()
	for j in 30:g.chef.auto(.05);g.chef.beat(.05)
func vete(mode="lista"):
	g.house.upper=false
	g.hour=12.
	g.hud.show()
	g.mora.position=g.city.sections.Veterinaria
	g.vete.carino={"friend":2,"Perro":3,"Conejo":1}
	g.vete.abrir("" if mode=="lista" else "Perro")
	g.vete.modo=mode
	steps(24)
func vete2():vete("ficha")
func vete3():vete("revisar")
func vete4():vete("jugar")
func casa_de(k):
	g.house.upper=false
	g.hour=12.
	g.hud.hide()
	g.gente.regalos[k]=["Jarrón","Robot","Collar"]
	g.casas.refresh()
	var a=g.gente.todos[k]
	g.gente.soltar(a)
	a.path=[]
	a.n.position=a.home+Vector3(.9,0,0)
	a.estado="casa"
	a.t=99.
	g.mora.position=a.home+Vector3(-.7,0,.4)
	g.free_cam=false
	g.autofocus()
	g.yaw=PI-.25
	g.pitch=.5
	g.radius=11.
	steps(60)
func casa_alma():casa_de("Alma")
func casa_ines():casa_de("Inés")
func casa_teo():casa_de("Teo")
func casa_uma():casa_de("Uma")
func noche():
	g.house.upper=false
	g.hour=19.4
	g.hud.hide()
	g.mora.position=Vector3(5,.055,31)
	look(5,.8,34.,20.,.4,PI)
	steps(30)
func calle():
	g.house.upper=false
	g.hour=11.
	g.hud.hide()
	g.mora.position=Vector3(5,.055,22)
	look(7,.8,26.,24.,.45,PI)
	steps(30)
# Partida del build 16 recuperada, de noche.
func cocina_noche():
	g.house.upper=false
	g.hour=20.72
	g.hud.show()
	var old={}
	for k in g.furniture.OLD_KITCHEN:old[k]=g.furniture.OLD_KITCHEN[k][1]+[0.]
	g.furniture.data=[]
	g.furniture.refresh()
	g.furniture.apply_layout(old)
	g.mora.position=Vector3(25.5,.055,-5.5)
	g.autofocus()
	g.yaw=.2
	g.pitch=.42
	g.radius=11.
	steps(60)
func vista(x,z,yaw,dist=16.,pitch=.42,hour=11.):
	g.house.upper=false
	g.hour=hour
	g.hud.hide()
	g.mora.position=Vector3(x,.055,z)
	g.mora.path.clear()
	g.autofocus()
	g.yaw=yaw
	g.pitch=pitch
	g.radius=dist
	steps(60)
func vereda():vista(14.6,40.,PI-.35)
func vereda_cafe():vista(14.4,44.,PI-.5,12.)
func casas_a():vista(-4.,73.,PI,25.,.3)
func casas_b():vista(-24.,89.,PI+.4,25.,.3)
func cine_nuevo():
	g.house.upper=true
	g.sala.popcorn=1
	g.sala.watch(0)
	g.sala.t=20.
	steps(40)
# Hoja de personajes: todos juntos, de frente.
func personajes():
	g.house.upper=false
	g.hour=11.
	g.hud.hide()
	var i=0
	for r in g.city.people:
		r[1]=[]
		var a=r[0]
		if g.gente.todos.has(r[4]):
			var who=g.gente.todos[r[4]]
			who.path=[]
			who.estado="pasea"
			who.t=999.
			who.pide=null
			g.gente.soltar(who)
		a.show()
		a.position=Vector3(-22.+(i%7)*1.35,0,24.5-floori(i/7.)*1.7)
		a.rotation.y=PI
		i+=1
	g.vecinos.activa=false
	g.mora.position=Vector3(-20,.055,17.4)
	look(-18.,1.,22.8,10.5,.3,PI)
	steps(1)
func hud_casa():
	g.house.upper=false
	g.hour=11.
	g.hud.show()
	g.mora.position=Vector3(9.,.055,.6)
	g.autofocus()
	steps(40)
func rueda():
	hud_casa()
	g.rueda.abrir()
	steps(50)
func mora_frente():
	hud_casa()
	g.hud.hide()
	g.mora.rotation.y=0.
	g.mora.gesture=-1
	g.mora.rest_time=99.
	look(g.mora.position.x,.85,g.mora.position.z,3.6,.12,.35)
	steps(1)
func mora_espalda():
	mora_frente()
	look(g.mora.position.x,.85,g.mora.position.z,3.6,.2,PI-.5)
	steps(1)
func mora_vestido():
	mora_frente()
	g.look.build_outfit(g.mora,{"kind":1,"primary":1,"trim":2,"bow":true,"glasses":true,"printed":false,"boots":false})
	look(g.mora.position.x,.85,g.mora.position.z,3.6,.12,-.5)
	steps(1)
func sofa():
	hud_casa()
	g.rueda.sofa()
	steps(5)

func frente_cafe():vista(12.2,48.,-PI/2,16.,.2)
func frente_helado():vista(12.2,25.,-PI/2,16.,.2)
func frente_vete():vista(12.2,35.,-PI/2,16.,.2)
func frente_super():vista(-8.,33.5,PI,20.,.2)
func noche_barrio():vista(-4.,73.,PI,24.,.24,21.)
func noche_helado():vista(12.2,27.,-PI/2-.3,18.,.24,21.)
func fachada():vista(9.6,17.,0.,26.,.22)
func fachada_lejos():vista(0.,17.,.25,40.,.3)
func fachada_noche():vista(9.6,17.,0.,26.,.22,21.)
func parque():
	vista(-46.,37.,.35,24.,.42)
func parque_alto():
	vista(-44.,40.,.1,42.,.62)
func paseo():
	for a in g.vivo.paseantes:a.n.position=Vector3(6.1+g.vivo.paseantes.find(a)*.01,.055,38.+g.vivo.paseantes.find(a)*2.2) if a.tipo!="bici" else a.n.position
	vista(7.,36.,PI,13.,.3)
func heladeria_cola():
	g.house.upper=false
	for i in 3:
		var a=g.gente.todos[["Ana","Paz","Max"][i]]
		a.n.position=Vector3(22.-i,.055,25.)
		g.gente.planear(a,"helado")
	vista(21.,23.,-PI/2+.5,10.,.4)

func tienda():
	g.house.upper=false
	g.mora.position=Vector3(22.5,.055,35.)
	g.free_cam=false
	g.hud.show()
	g.vete.abrir("Perro")
	steps(20)
	g.vete.modo="tienda"
	for i in [2,6,7]:g.vete.llevar(i)
	steps(20)
func rueda_calle():
	vista(9.6,24.,.3)
	g.hud.show()
	g.rueda.abrir()
	steps(30)
func ficha_vete():
	tienda()
	g.vete.modo="ficha"
	steps(4)
func mochila():
	hud_casa()
	g.vida.state.bag=["Leche","Queso","Banana","Manzana","Pan","Medialuna","Huevo","Pera","Pizza de Mora","Helado"]
	g.vida.bag()
	steps(4)
func super_dentro():
	g.house.upper=false
	g.hud.show()
	g.mora.position=g.city.sections["Lácteos"] if g.city.sections.has("Lácteos") else g.city.sections[g.city.SECTORES.keys()[1]]
	g.interact(g.city.SECTORES.keys()[1])
	steps(20)
func azul():vista(21.,92.6,PI-.12,9.,.16)
func azul_lejos():vista(13.6,90.,PI+.55,13.,.35)
func azul_uma():vista(9.8,94.2,PI+1.2,15.,.3)
func azul_adentro():
	vista(22.,99.4,PI,9.,.6)
func azul_noche():
	azul()
	g.hour=21.
	steps(20)
# Mora de cerca en las posturas donde el cuerpo apoya sobre algo.
func apoyada(yaw=.7,dist=4.2,lift=.8):
	steps(24)
	look(g.mora.position.x,g.mora.position.y+lift,g.mora.position.z,dist,.3,yaw)
	steps(6)
func puf():
	g.sit_now()
	apoyada()
func cama():
	g.sleep_now()
	steps(30)
	apoyada(.6,5.,.9)
func bici():
	vista(9.6,24.,PI-.6,6.,.25)
	g.vida.travel=1
	g.look_at_mora(5.)
	steps(10)
func hamaca_cerca():
	hamacas()
	steps(4)
	look(-27.4,1.2,29.9,4.,.15,PI+.5)
	steps(3)
# Luma en sus posturas.
func luma_en(estado,espera=60,yaw=.7,dist=3.2):
	vista(-4.,8.,yaw,9.,.3,15.)
	g.hud.hide()
	g.luma.position=g.mora.position+Vector3(.8,0,.5)
	g.luma.rotation.y=.2
	g.luma.path.clear()
	g.next_cat=g.time+999.
	if estado!="":g.luma.pose(estado,999.)
	look(g.luma.position.x-.3,.65,g.luma.position.z,dist,.22,yaw)
	steps(espera)
func luma_sentada():luma_en("")
func luma_duerme():luma_en("Dormir")
func luma_mimos():luma_en("Mimos",30)
func luma_corre():
	luma_en("",2,1.3)
	g.luma.go(g.luma.position+Vector3(0,0,1.8),true)
	steps(9)
	look(g.luma.position.x-.3,.55,g.luma.position.z,3.2,.2,1.3)
	steps(1)
func luma_vestida():
	g.vete.puesto["cat"]={"cuello":3,"cabeza":5}
	g.vete.vestir("cat")
	luma_en("",8,.3)
func probador(modelo=""):
	g.vida.close()
	g.house.upper=false
	g.look.enter()
	if modelo!="":g.look.modelo(modelo)
	steps(30)
func probador2():probador("bruja")
# El cielo a distintas horas, mirando hacia donde sale y se pone el sol.
func cielo(h,yaw=PI,up=.12):
	vista(9.6,24.,yaw,9.,.3,h)
	g.set_process(false)
	g.cam.position=Vector3(9.6,2.2,24.)
	g.cam.rotation=Vector3(up,yaw,0)
	g.cam.fov=62.
func cielo_amanecer():cielo(6.7,PI-1.05,.2)
func cielo_dia():cielo(11.)
func cielo_tarde():cielo(18.,PI+1.05,.2)
func cielo_noche():cielo(21.6,PI-.72,.5)
func cielo_lluvia():
	g.rain=true
	cielo(14.)
func cielo_arco():
	g.world.firmamento.arco=30.
	cielo(16.,-2.4+PI,.3)
func super_a():
	mercado()
	g.mora.position=Vector3(-11,.055,43.6)
	g.yaw=PI
	g.pitch=.3
	g.radius=9.
	steps(40)
func super_b():
	super_a()
	g.mora.position=Vector3(-11,.055,53.6)
	g.hour=21.
	steps(60)
func fuente_a(h=11.,fiesta=0.):
	vista(-8.,30.6,.6,7.,.3,h)
	g.hud.hide()
	g.fuente.fiesta=fiesta
	steps(70)
	look(-5.,1.05,28.,4.3,.3,PI*.5)
	steps(1)
func fuente_b():fuente_a(21.5,9.)
func peatones_a(lluvia=false,h=12.,secs=900):
	vista(6.4,33.,2.4,12.,.45,h)
	g.hud.hide()
	g.rain=lluvia
	for i in secs:
		g.vivo.tick(.05)
	steps(5)
	var row=0
	for a in g.vivo.peatones.todos:
		if a.con_paraguas!=lluvia or row>3:continue
		# De muestra, cuatro en fila por la vereda.
		a.n.position=Vector3(5.6+.9*(row%2),.055,29.+row*1.3)
		a.path=[Vector3(5.6,.055,40.)]
		a.i=0
		a.pide=null
		a.estado="camina"
		row+=1
	for i in 8:g.vivo.tick(.05)
	look(6.2,1.2,32.,7.5,.3,.5)
	steps(1)
func peatones_b():peatones_a(true,12.,300)
func peatones_c():peatones_a(false,16.,1500)
# Lo que está debajo de Mora no se vuelve transparente.
func bajo_puente():vista(-46.,28.5,PI,8.,.33,15.9)
func bajo_cancha():
	vista(-46.,51.,PI,8.,.45,17.1)
func bajo_mantel():
	vista(-54.5,44.4,2.4,7.5,.55,16.5)
	g.vivo.use("Picnic")
	steps(40)
func bajo_cama():
	g.house.upper=false
	g.hour=.3
	g.act("Dormir")
	g.hud.hide()
	steps(20)
	g.sleep_now()
	steps(80)
	g.hour=.3
	steps(1)
func bajo_helado():vista(23.,25.,-1.9,9.,.5,18.2)
