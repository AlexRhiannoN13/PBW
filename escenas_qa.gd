extends SceneTree
var g
func _initialize():call_deferred("run")
func photo(name):
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	assert(img and not img.is_empty())
	assert(img.save_png("res://evidencia/"+name+".png")==OK)
func run():
	root.size=Vector2i(1280,720)
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await photo("01-inicio")
	g.act("Inicio")
	await photo("02-cuarto")
	g.act("Decorar")
	await photo("03-muebles")
	g.close_panel()
	g.act("Living")
	for i in 145:g._process(.033)
	g.act("Luma TV")
	g.center=Vector3(11,1,0)
	g.follow=false
	g.radius=9.
	g.pitch=.31
	await photo("04-tele")
	g._process(.056)
	g._process(.056)
	await photo("05-tele")
	g.act("Jardín")
	for i in 110:g._process(.033)
	g.center=Vector3(6,1,5)
	g.radius=19
	g.pitch=.49
	g.yaw=.11
	g.follow=false
	await photo("06-jardin")
	g.act("Mapa")
	await process_frame
	print("Mapa ",g.tray.get_global_rect())
	await photo("07-mapa")
	g.vida.close()
	g.act("Noche")
	g.act("Lluvia")
	await photo("08-noche")
	root.size=Vector2i(1200,900)
	await process_frame
	g.act("Inicio ▸")
	g.menu.settings()
	await photo("09-tablet-ajustes")
	g.menu.profiles()
	await photo("10-tablet-mundos")
	g.act("Inicio")
	g.act("Dormitorio")
	for i in 180:g._process(.033)
	g.act("Pintar")
	await process_frame
	var paper=g.studio.paper
	var start=paper.global_position
	for corner in [Vector2(7,7),Vector2(824,7),Vector2(824,512),Vector2(7,512),Vector2(7,7)]:
		g.studio.stroke(start+corner,corner==Vector2(7,7) and g.last.x<0)
	await photo("11-tablet-dibujo")
	g.studio.command("Listo")
	g.follow=false
	g.center=Vector3(-2.5,2.42,-2.9)
	g.pitch=.08
	g.radius=2.7
	g.yaw=0
	await photo("12-tablet-cuadro")
	g.autofocus()
	g.act("Ropa")
	for i in 155:g._process(.033)
	await photo("13-tablet-ropa")
	g.look.choose("Listo")
	for i in 52:g._process(.033)
	g.act("Cocina")
	for i in 330:g._process(.033)
	g.interact("Heladera")
	await photo("14-tablet-cocina")
	g.act("Mapa")
	await photo("15-tablet-mapa")
	g.vida.close()
	g.act("Día")
	g.rain=false
	g.vida.pause_game()
	await photo("16-pausa")
	g.vida.resume()
	g.act("Editar")
	g.vida.tint(0,3)
	await photo("17-editar")
	g.vida.finish_editor()
	for k in ["Plaza","Heladería","Veterinaria","Café","Súper"]:
		g.vida.mapa()
		g.vida.go(k)
		for i in 700:
			g._process(.033)
			if g.mora.path.is_empty():break
		for i in 26:g._process(.033)
		await photo("18-"+k)
	g.act("Primera")
	g.yaw=PI
	await photo("19-ojos")
	g.act("Primera")
	g.yaw=PI
	g.tapped("Verdulería",Vector2.ZERO)
	g.run=true
	for i in 220:g._process(.033)
	await photo("20-verduleria")
	g.vida.add("Verdulería","Pera")
	g.vida.add("Lácteos","Leche")
	g.vida.cash()
	for i in 300:
		g._process(.033)
		if g.vida.scanning:break
	for i in 11:g._process(.033)
	await photo("21-caja")
	g.yaw=.88
	await photo("22-Vera")
	for i in 65:g._process(.033)
	await photo("23-pago")
	g.vida.afternoon.pay(0)
	await photo("24-bolsas")
	g.vida.receive(false)
	g.vida.afternoon.detail("Pizza de Mora")
	await photo("25-pizza")
	g.vida.close()
	g.vida.games.race()
	await photo("26-autitos")
	g.vida.close()
	g.vida.travel=1
	g.yaw=1.14
	g.mora.position=Vector3(8,.055,28)
	g.center=g.mora.position+Vector3.UP
	await photo("27-bici")
	g.vida.travel=0
	g.mora.position=Vector3(-24,.055,10)
	g.center=g.mora.position+Vector3.UP
	g.radius=10.
	g.yaw=0.
	await photo("28-patio")
	g.mora.position=Vector3(1,.055,8)
	g.center=g.mora.position+Vector3.UP
	await photo("29-pileta")
	root.size=Vector2i(420,760)
	for j in 3:await process_frame
	g.vida.bag()
	await photo("30-vertical")
	g.vida.close()
	await photo("31-volver")
	g.set_process(false)
	for player in [g.sound.music,g.sound.fx,g.sound.weather,g.channel.audio]:player.stop()
	await create_timer(.85).timeout
	print("FOTOS OK")
	quit()
