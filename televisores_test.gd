extends SceneTree

var g

func _initialize():
	call_deferred("run")

# Toca de verdad el control remoto dibujado.
func press(label):
	var m=g.remoto
	assert(m.active(),label)
	var i=m.PROGRAMAS.find(label)
	var spot=m.tile(i) if i>=0 else m.key(["Volumen","Luces","","Apagar"].find(label))
	for down in [true,false]:
		var e=InputEventScreenTouch.new()
		e.pressed=down
		e.position=m.at(spot.get_center())
		g._input(e)

func run():
	create_timer(15).timeout.connect(quit.bind(1))
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.act("Inicio")
	g.house.upper=false
	g.cinema.channel=0
	g.cinema.volume=.5
	g.cinema.leds=true
	g.channel.leds=true
	g.channel.volume=.5
	g.rooms.room="Living"
	g.act("TV")
	press("Mini Chef")
	assert(g.rooms.channel==4 and g.cinema.channel==0)
	g.house.upper=true
	g.mora.position=g.house.goals.Cine
	var origin=g.mora.position
	for program in ["Luma TV","El tiempo","Mini Chef","Galería","Noticias"]:
		g.act("TV")
		press(program)
		assert(g.house.upper and g.mora.position==origin and g.rooms.channel==4)
		assert(g.house.screen.material_override==g.cinema.mat)
		assert(g.rooms.screen.material_override==g.channel.mat)
	assert(g.cinema.channel==6 and g.cinema.light.visible)
	g.act("TV")
	press("Luces")
	g.act("TV")
	press("Volumen")
	assert(not g.cinema.light.visible and g.channel.light.visible)
	assert(g.cinema.volume==.75 and g.channel.volume==.5)
	var state={}
	g.house.save_into(state)
	g.act("TV")
	press("Apagar")
	assert(g.cinema.channel==0 and g.rooms.channel==4)
	g.house.restore(state)
	assert(g.cinema.channel==6 and not g.cinema.leds and g.cinema.volume==.75)
	g.house.upper=false
	g.act("TV")
	press("Apagar")
	assert(g.cinema.channel==6 and g.rooms.channel==0)
	g.act("TV")
	press("El tiempo")
	assert(g.cinema.channel==6 and g.rooms.channel==3)
	g.house.restore({})
	assert(g.cinema.leds and g.cinema.volume==.5)
	print("TV OK")
	for player in [g.sound.music,g.sound.fx,g.sound.weather,g.channel.audio,g.cinema.audio]:player.stop()
	await create_timer(.45).timeout
	g.free()
	quit()
