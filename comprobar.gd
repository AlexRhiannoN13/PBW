extends SceneTree
var g
func _initialize():call_deferred("run")
func run():
	root.size=Vector2i(1560,720)
	root.content_scale_size=Vector2i(1280,720)
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	var menu=g.opening.get_child(0)
	print("Inicio ",menu.get_global_rect())
	g.act("Inicio")
	await process_frame
	print("Acciones ",g.actions.get_global_rect()," pad ",g.pad.get_global_rect())
	for k in ["Baño","Dormitorio","Living","Cocina","Jardín","Pileta","Heladería"]:
		g.act(k)
		var old=g.mora.position
		var steps=0
		while not g.mora.path.is_empty() and steps<700:
			g._process(.033)
			assert(old.distance_to(g.mora.position)<.14)
			old=g.mora.position
			steps+=1
		print(k," ",steps," ",g.mora.position)
		assert(steps<700 and g.mora.position.distance_to(g.world.DEST[k])<1.65)
		if k=="Living":
			for ch in ["Luma TV","Mini Chef","Noticias","El tiempo","Galería"]:
				g.act(ch)
				g._process(.06)
				g._process(.06)
				assert(g.rooms.channel>=2 and g.rooms.screen.material_override==g.channel.mat)
	g.world.treat("Marroc")
	g.autofocus()
	g.act("Dormitorio")
	for i in 380:g._process(.033)
	g.act("Decorar")
	await process_frame
	g.furniture.begin(1)
	g.furniture.move(Vector3(-1.6,0,2.03))
	assert(g.furniture.valid)
	g.furniture.command("Listo")
	g.furniture.begin(5)
	g.furniture.move(Vector3(-1.6,0,2.03))
	assert(g.furniture.valid and g.furniture.draft.y>.8)
	g.furniture.command("Listo")
	g.furniture.history(true)
	assert(g.furniture.data.size()==1)
	g.furniture.history(false)
	g.save()
	assert(g.store.read_save().added.size()==2)
	var oldpos=g.mora.position
	var e=InputEventScreenTouch.new()
	e.index=4
	e.pressed=true
	e.position=g.pad.global_position+g.pad.size*.5+Vector2.RIGHT*62
	g._input(e)
	for i in 15:g._process(.033)
	e.pressed=false
	g._input(e)
	assert(g.mora.position.distance_to(oldpos)>1.2 and g.pad.finger==-1)
	g.backup()
	for a in [g.sound.music,g.sound.fx,g.sound.weather,g.channel.audio]:a.stop()
	await create_timer(.7).timeout
	print("MUNDO OK")
	quit()
