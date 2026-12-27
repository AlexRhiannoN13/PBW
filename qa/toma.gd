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
