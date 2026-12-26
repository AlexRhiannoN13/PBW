extends SceneTree
var g
func _initialize():call_deferred("run")
func shot(id):
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://evidencia/"+id+".png")
func run():
	root.size=Vector2i(1024,768)
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await shot("01-inicio")
	g.act("Inicio")
	g.set_process(false)
	g.mora.position=Vector3(1,.055,38.3)
	g.center=g.mora.position+Vector3.UP
	var v=g.vida
	v.state.basket=["Pera","Leche"]
	v.state.cart=true
	v.checkout()
	for i in 12:g._process(.033)
	await shot("21-caja")
	g.yaw=.88
	for i in 5:g._process(.033)
	await shot("22-Vera")
	for i in 44:g._process(.033)
	await shot("23-pago")
	v.afternoon.pay(0)
	await shot("24-bolsas")
	for player in [g.sound.music,g.sound.fx,g.sound.weather,g.channel.audio]:player.stop()
	await create_timer(.8).timeout
	print("CAJA OK")
	quit()
