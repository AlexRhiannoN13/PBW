extends Node3D
const Actor=preload("res://amiga.gd")
const MOVABLE=["Mesa","Puf","Pelota","Pera","Osito","Nido"]
const TOYS=["Pelota","Pera","Osito"]
var home=preload("res://taller.gd").new()
var sound=preload("res://sonido.gd").new()
var store=preload("res://memoria.gd").new()
var mora=Actor.new()
var luma=Actor.new()
var cam=Camera3D.new()
var center=Vector3(0,1.18,0)
var yaw=-.115
var pitch=.48
var radius=13.1
var follow=false
var time=0.
var hour=9.0
var lamp=true
var rain=false
var tune=.6
var fx=.76
var dress=0
var bow=false
var color=0
var held=""
var busy=""
var next_cat=0.
var next_step=0.
var rest=false
var sitting=false
var cat_rest=false
var tray
var info
var hud
var top
var actions
var canvas
var tex
var pen=Color("843cab")
var last=Vector2.ZERO
var sheet
var show_stats=false
var tips=0.
var last_save=0.
var last_tap=-2.
var touch={}
var start=Vector2.ZERO
var target=""
var dragged=false
var multi=false
var ready_game=false
var opening
var heart
var count=0
var run=false
var custom=[]
var previous=[]
var active=false
var palette=["ed85ae","68cfc3","ac95e8","ffc878","81afe9"]

func _ready():
	randomize()
	add_child(home)
	home.build()
	add_child(mora)
	add_child(luma)
	mora.setup(home,false,Vector3(0,.055,.58))
	luma.setup(home,true,Vector3(-.97,.055,.91))
	add_child(cam)
	cam.fov=34
	cam.current=true
	add_child(sound)
	sound.setup()
	canvas=Image.create(640,400,false,Image.FORMAT_RGBA8)
	canvas.fill(Color("fff7e8"))
	if FileAccess.file_exists("user://arte.png"):
		var pic=Image.load_from_file("user://arte.png")
		if pic and pic.get_size()==canvas.get_size():canvas=pic
	tex=ImageTexture.create_from_image(canvas)
	var mat=StandardMaterial3D.new()
	mat.albedo_texture=tex
	home.art.material_override=mat
	heart=Label3D.new()
	heart.text="♥"
	heart.modulate=Color("ff477f")
	heart.font_size=92
	heart.pixel_size=.004
	heart.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	add_child(heart)
	load_state()
	style()
	ui()
	camera(1.)
	home.atmosphere(time,hour,rain,lamp)
	ready_game=true

func style():
	mora.dress(dress,bow)
	home.rug.material_override=home.paint(custom[color] if active else palette[color])
	sound.levels(tune,fx,rain)
	Engine.max_fps=30 if slow else 60
	get_viewport().msaa_3d=Viewport.MSAA_4X if slow else Viewport.MSAA_2X

var slow=false
func vec(p):return [p.x,p.y,p.z]
func from_vec(a):return Vector3(a[0],a[1],a[2])
func save():
	if not ready_game:return
	var loc={}
	for k in MOVABLE:loc[k]=vec(home.items[k].position)
	var data={"version":2,"custom":custom,"previous":previous,"active":active,"items":loc,"mora":vec(mora.position),"luma":vec(luma.position),"dress":dress,"bow":bow,"color":color,"hour":hour,"lamp":lamp,"rain":rain,"tune":tune,"fx":fx,"held":held,"count":count,"slow":slow,"sitting":sitting,"rest":rest,"cat_rest":cat_rest}
	if not store.write_save(data):say("No se pudo guardar")
	last_save=time

func load_state():
	var d=store.read_save()
	if d.is_empty():return
	for k in MOVABLE:
		if d.items.has(k):home.items[k].position=from_vec(d.items[k])
	mora.position=from_vec(d.mora)
	luma.position=from_vec(d.luma)
	mora.rebuild()
	luma.rebuild()
	dress=clampi(int(d.dress),0,4)
	color=clampi(int(d.color),0,4)
	bow=d.bow
	tune=d.tune
	fx=d.fx
	hour=d.hour
	lamp=d.lamp
	rain=d.rain
	slow=d.slow
	custom=d.get("custom",[])
	previous=d.get("previous",[])
	active=d.get("active",false) and custom.size()==5
	count=int(d.count)
	if d.held in TOYS:hold(d.held)
	if d.rest:
		if d.get("sitting",false):sit_now()
		else:sleep_now()
	if d.cat_rest:nap()

func _exit_tree():
	ready_game=false

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_CLOSE_REQUEST]:
		save()

func _process(dt):
	var raw_dt=dt
	if not ready_game or opening.visible:return
	dt=minf(dt,.06)
	time+=dt
	hour=fmod(hour+dt/48.,24.)
	if time-last_save>6:save()
	home.atmosphere(time,hour,rain,lamp)
	mora.tick(dt,time,held!="")
	luma.tick(dt,time,false)
	if busy!="" and mora.path.is_empty():
		var k=busy
		busy=""
		interact(k)
	if time>next_cat and luma.path.is_empty():
		cat_rest=false
		next_cat=time+randf_range(2.4,6.5)
		var choice=randi()%6
		if choice==0 and luma.position.distance_to(home.cushion.position)<.8:nap()
		elif choice==1:luma.go(home.cushion.position)
		elif choice==2:luma.go(home.items.Pelota.global_position+Vector3(.36,0,.25),true)
		elif choice==3:luma.go(Vector3(randf_range(-3,3),0,randf_range(-2,2)))
		else:luma.go(mora.position+Vector3(.79 if mora.position.x<2.7 else -.79,0,.28))
	if not mora.path.is_empty() and time>next_step:
		next_step=time+.54/mora.speed
		if not sound.fx.playing:sound.play("paso")
	heart.visible=luma.state=="Mimos"
	heart.position=luma.position+Vector3(0,1.25-.2*luma.timer,0)
	camera(dt)
	if show_stats:
		info.text="%d FPS   ·   %.1f ms entre cuadros   ·   %.1f MiB (estática)"%[Engine.get_frames_per_second(),raw_dt*1000,Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.]
	elif time>tips:info.text="%02d:%02d   •   %s"%[int(hour),int(fmod(hour,1)*60),"Lluvia" if rain else "Casa de Mora"]

func camera(dt):
	if follow:center=center.lerp(mora.position+Vector3.UP*.8,minf(1,dt*5))
	center.x=clampf(center.x,-4,4)
	center.z=clampf(center.z,-2.5,2.5)
	cam.position=center+Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))*radius
	cam.look_at(center)
	home.wall.visible=cam.position.z> -2.75
	for k in ["Ropa","Dibujo","Flor","Cama"]:
		var obj=home.items[k]
		var rel=obj.position+Vector3.UP-mora.position-Vector3.UP*.82
		var axis=(cam.position-mora.position-Vector3.UP*.82).normalized()
		obj.visible=not (rel.dot(axis)>.4 and rel.cross(axis).length()<1.08)

func screen_floor(p):
	var point=Plane(Vector3.UP,0).intersects_ray(cam.project_ray_origin(p),cam.project_ray_normal(p))
	if point==null:return Vector3(99,0,99)
	return point

func pick(p):
	var winner=""
	var best=INF
	var origin=cam.project_ray_origin(p)
	var dir=cam.project_ray_normal(p)
	var all=home.items.duplicate()
	all["Luma"]=luma
	all["Mora"]=mora
	var close=44.
	var alt=""
	for k in all:
		var obj=all[k]
		if not obj.is_visible_in_tree():continue
		if held!="" and k=="Mora":continue
		for part in obj.find_children("*","MeshInstance3D",true,false):
			if not part.is_visible_in_tree():continue
			var inv=part.global_transform.affine_inverse()
			var hit=part.get_aabb().intersects_ray(inv*origin,inv.basis*dir)
			if hit!=null:
				var dist=origin.distance_to(part.global_transform*hit)
				if dist<best:
					winner=k
					best=dist
		var focus=obj.global_position+Vector3.UP*(.35 if k in TOYS+["Luma"] else .7)
		var gap=cam.unproject_position(focus).distance_to(p)
		if gap<close:
			alt=k
			close=gap
	return winner if winner!="" else alt

func wake():
	if rest:
		mora.position=Vector3(0,.055,0) if sitting else Vector3(-2.8,.055,.2)
		rest=false
	mora.pose("",0)
	busy=""

func tapped(k,p):
	tray.hide()
	if k=="Mora":
		options("Mora",["Saltar","Bailar","Sentarse","Ropa","Moño"])
		return
	if k==held and held!="":
		options(k,["Soltar","Comer"] if k=="Pera" else ["Soltar","Jugar"])
		return
	wake()
	var dst=screen_floor(p)
	if k!="":
		if k=="Ventana":act("Lluvia");return
		dst=luma.position if k=="Luma" else home.items[k].global_position
		dst.z+=.53
		if k=="Cama":dst.z+=.95
		if k=="Luma":
			cat_rest=false
			luma.pose("Espera",4)
			next_cat=time+4
		busy=k
	elif not home.allowed(dst):return
	mora.go(dst,run or time-last_tap<.33)
	last_tap=time

func sit_now():
	sitting=true
	rest=true
	mora.position=home.items.Puf.position+Vector3.UP*.53
	mora.rotation.y=0
	mora.pose("Sentarse",999999)

func sleep_now():
	sitting=false
	rest=true
	mora.pose("Dormir",999999)
	mora.rotation.y=0
	mora.position=home.items.Cama.position+Vector3(0,.64,.32)

func nap():
	cat_rest=true
	luma.position=home.cushion.position+Vector3.UP*.25
	next_cat=time+12
	luma.pose("Dormir",12)

func interact(k):
	sound.play("madera")
	match k:
		"Cama":sleep_now();say("Dulces sueños")
		"Puf":sit_now()
		"Luz":act("Luz")
		"Cajón":
			var n=home.items[k]
			create_tween().tween_property(n,"position:z",-2.46 if n.position.z> -2.3 else -2.13,.3)
			options("Tesoros",["Moño","Alfombra","Ropa"])
		"Ropa":act("Ropa")
		"Dibujo":draw_panel()
		"Flor":
			var n=home.items[k]
			n.scale=Vector3.ONE*(1.22 if n.scale.x<1.1 else 1.)
			say("¡Floreció!")
		"Luma":
			luma.pose("Mimos",2)
			sound.play("gato")
			next_cat=time+2
			count+=1
			say("Mimos para Luma   ♥   "+str(count))
		"Nido":luma.go(home.cushion.position);next_cat=time+5
		"Mesa":
			if held!="":drop(home.items.Mesa.position+Vector3.UP*.5)
			else:options("Merendar",["Pera","Llamar"])
		_:if k in TOYS:hold(k)
	save()

func hold(k):
	if held!="":drop(mora.position+Vector3(.49,.03,0))
	held=k
	var o=home.items[k]
	o.reparent(mora,false)
	o.position=Vector3(0,.36,.48)
	say("Tocá el juguete para soltarlo" if k!="Pera" else "Tocá la pera para comer")
func drop(p):
	if held=="":return
	var n=home.items[held]
	n.reparent(home,false)
	n.position=p
	held=""

func move_prop(k,p):
	if not k in MOVABLE or held==k:return
	p.y=.034
	var large=k in ["Puf","Mesa","Nido"]
	if not home.allowed(p,home.items[k],.61 if large else .19):return
	if large and (p.distance_to(mora.position)<.88 or p.distance_to(luma.position)<.78):return
	var o=home.items[k]
	if k=="Mesa":
		for toy in TOYS:
			if toy!=held and home.items[toy].position.distance_to(o.position+Vector3.UP*.5)<.2:home.items[toy].position=p+Vector3.UP*.5
	o.position=p
	if large:
		mora.rebuild()
		luma.rebuild()
		mora.path.clear()
		luma.path.clear()
		busy=""

func _unhandled_input(e):
	if (e is InputEventMouse) and e.device==-1:return
	if not ready_game or opening.visible or sheet!=null:return
	if e is InputEventScreenTouch and e.pressed:
		for bar in [actions,top,tray]:
			if bar.is_visible_in_tree() and bar.get_global_rect().has_point(e.position):return
	if e is InputEventScreenTouch:press(e.index,e.position,e.pressed)
	elif e is InputEventScreenDrag:drag(e.index,e.position)
	elif e is InputEventMouseButton:
		if e.button_index==1:press(0,e.position,e.pressed)
		elif e.pressed:radius=clampf(radius+(-1 if e.button_index==4 else 1),3.5,15)
	elif e is InputEventMouseMotion and touch.has(0):drag(0,e.position)

func press(id,p,down):
	if not hud.visible:
		if down:hud.show()
		return
	if down:
		touch[id]=p
		if touch.size()==1:
			start=p
			target=pick(p)
			dragged=false
			multi=false
		else:multi=true
	elif touch.has(id):
		touch.erase(id)
		if not dragged and not multi:tapped(target,p)
		if dragged:save()

func drag(id,p):
	if not touch.has(id):return
	var prev=touch[id]
	touch[id]=p
	if touch.size()==2:
		var other=touch.values()[0] if touch.keys()[0]!=id else touch.values()[1]
		radius=clampf(radius*maxf(1,prev.distance_to(other))/maxf(1,p.distance_to(other)),3.5,15)
		center+=(screen_floor(prev)-screen_floor(p))*.5
		follow=false
	elif not multi:
		if start.distance_to(p)>10:dragged=true
		if not dragged:return
		if target in MOVABLE and held!=target:
			move_prop(target,screen_floor(p))
		else:
			yaw-=(p.x-prev.x)*.007
			pitch=clampf(pitch-(p.y-prev.y)*.005,.22,1.35)

func say(msg):
	if not is_instance_valid(info):return
	info.text=msg
	tips=time+3.2

func skin(c):
	var box=StyleBoxFlat.new()
	box.bg_color=Color(c)
	box.set_corner_radius_all(28)
	box.content_margin_left=19
	box.content_margin_right=19
	box.shadow_color=Color("47235933")
	box.shadow_size=5
	box.shadow_offset=Vector2(0,4)
	return box

func button(parent,title,fn,c="fffbf5"):
	var b=Button.new()
	b.text=title
	b.custom_minimum_size=Vector2(92,72)
	b.add_theme_font_size_override("font_size",24)
	for mode in ["normal","hover","pressed","focus"]:
		b.add_theme_stylebox_override(mode,skin("ffdaa9" if mode=="pressed" else c))
		b.add_theme_color_override("font_"+mode+"_color",Color("492c5a"))
	b.add_theme_color_override("font_color",Color("492c5a"))
	b.focus_mode=Control.FOCUS_NONE
	b.pressed.connect(fn)
	parent.add_child(b)
	return b

func line(parent,top_y):
	var bar=HBoxContainer.new()
	parent.add_child(bar)
	bar.anchor_left=.5
	bar.anchor_right=.5
	bar.offset_left=0
	bar.offset_right=0
	bar.grow_horizontal=Control.GROW_DIRECTION_BOTH
	bar.offset_top=top_y
	bar.offset_bottom=top_y+72
	bar.add_theme_constant_override("separation",13)
	return bar

func ui():
	var layer=CanvasLayer.new()
	add_child(layer)
	hud=Control.new()
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	top=line(hud,18)
	button(top,"Casa",act.bind("Casa"),"ffdae1")
	info=Label.new()
	info.add_theme_stylebox_override("normal",skin("452f61e6"))
	info.add_theme_font_size_override("font_size",23)
	info.custom_minimum_size=Vector2(260,60)
	info.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(info)
	button(top,"Vista",act.bind("Vista"),"c4f1e5")
	tray=line(hud,0)
	tray.anchor_top=1
	tray.anchor_bottom=1
	tray.set_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	tray.offset_top=-190
	tray.offset_bottom=-118
	tray.hide()
	actions=line(hud,0)
	actions.anchor_top=1
	actions.anchor_bottom=1
	actions.offset_top=-101
	actions.offset_bottom=-29
	for k in ["Mora","Luma","Manos","Pintar","Clima"]:
		button(actions,k,act.bind(k),"ffdbeb" if k=="Mora" else "fff9eb")
	opening=ColorRect.new()
	layer.add_child(opening)
	opening.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	opening.color=Color("40315491")
	var card=VBoxContainer.new()
	opening.add_child(card)
	card.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	card.grow_horizontal=Control.GROW_DIRECTION_BOTH
	card.grow_vertical=Control.GROW_DIRECTION_BOTH
	card.add_theme_constant_override("separation",16)
	var img=TextureRect.new()
	img.texture=load("res://icono.png")
	img.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img.custom_minimum_size=Vector2(320,320)
	card.add_child(img)
	var title=Label.new()
	title.text="El mundo de Mora"
	title.add_theme_font_size_override("font_size",46)
	title.add_theme_color_override("font_shadow_color",Color("523763"))
	title.add_theme_constant_override("shadow_offset_y",4)
	card.add_child(title)
	button(card,"¡A jugar!",act.bind("Inicio"),"ffdd95")
	hud.hide()

func options(msg,keys):
	say(msg)
	for b in tray.get_children():
		tray.remove_child(b)
		b.queue_free()
	for k in keys:button(tray,k,act.bind(k),"fff0c6")
	tray.reset_size()
	tray.show()

func act(k):
	tray.hide()
	sound.play("clic")
	match k:
		"Inicio":
			opening.hide()
			hud.show()
			say("Tocá el piso para caminar")
		"Mora":options("¿Qué hacemos?",["Saltar","Bailar","Sentarse","Ropa","Moño","Correr"])
		"Luma":options("Mi gatita",["Llamar","Acariciar","Jugar","Siesta"])
		"Manos":
			if held=="":options("Elegí algo para llevar",TOYS)
			else:options(held,["Soltar","Comer"] if held=="Pera" else ["Soltar","Jugar"])
		"Casa":options("Mi dormitorio",["Alfombra","Luz","Dormir","Sonido","Calidad","Datos","Packs"])
		"Vista":options("Arrastrá para girar · Dos dedos para mover y acercar",["Centrar","Seguir","Foto","Acercar","Alejar"])
		"Clima":options("Miremos el cielo",["Día","Ocaso","Noche","Lluvia"])
		"Foto":hud.hide()
		"Centrar":
			follow=false
			center=Vector3(0,1.18,0)
			yaw=-.115
			pitch=.48
			radius=13.1
		"Seguir":follow=not follow
		"Acercar":radius=maxf(3.5,radius-2)
		"Alejar":radius=minf(15,radius+2)
		"Packs":options("Paletas para la alfombra",["Importar","Original","Activar","Anterior"])
		"Importar":
			var colors=preload("res://paleta.gd").new().read_pack("user://Aurora.zip")
			if colors.size()==5:
				previous=custom
				custom=colors
				active=true
				say("¡Paleta nueva!")
			else:say("Falta Aurora.zip o el paquete es inválido")
		"Original":active=false
		"Activar":
			active=custom.size()==5
			if not active:say("Importá una paleta primero")
		"Anterior":
			if previous.size()==5:
				var tmp=previous
				previous=custom
				custom=tmp
				active=true
			else:say("Todavía no hay otra paleta")
		"Datos":show_stats=not show_stats;say("Datos")
		"Calidad":slow=not slow;say("Detalle · 30" if slow else "Fluido · 60")
		"Sonido":options("Volumen",["Música","Efectos"])
		"Música":tune=fmod(floor(tune*4)+1,5)/4;say("Música %d %%"%int(tune*100))
		"Efectos":fx=fmod(floor(fx*4)+1,5)/4;say("Efectos %d %%"%int(fx*100))
		"Alfombra":color=(color+1)%5
		"Ropa":dress=(dress+1)%5
		"Moño":bow=not bow
		"Correr":run=not run;say("A correr" if run else "Pasito a paso")
		"Día":hour=12
		"Ocaso":hour=17.8
		"Noche":hour=22;lamp=true
		"Luz":lamp=not lamp
		"Lluvia":rain=not rain
		"Dormir":tapped("Cama",Vector2.ZERO)
		"Pintar":draw_panel()
		"Saltar","Bailar","Sentarse":
			wake()
			mora.rotation.y=yaw
			mora.pose(k,.64 if k=="Saltar" else 5.)
		"Llamar":
			cat_rest=false
			luma.go(mora.position+Vector3(.61,0,.31),true)
			sound.play("gato")
			next_cat=time+5
		"Acariciar":tapped("Luma",Vector2.ZERO)
		"Siesta":nap()
		"Pelota","Pera","Osito":tapped(k,Vector2.ZERO)
		"Soltar":drop(mora.position+Vector3(.29,.0,.42))
		"Comer":
			if held=="Pera":
				mora.pose("Comer",1.2)
				sound.play("comer")
				drop(home.items.Mesa.position+Vector3.UP*.5)
				say("¡Otra pera para después!")
		"Jugar":
			var toy=held if held!="" else "Pelota"
			var dst=Vector3(1.65 if mora.position.x<0 else -1.65,.035,1.84)
			if held!="":drop(mora.position+Vector3.UP*.44)
			var tw=create_tween()
			tw.tween_property(home.items[toy],"position",dst,.75).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			luma.go(dst,true)
			cat_rest=false
			next_cat=time+3
	style()
	save()

func draw_panel():
	if sheet!=null:return
	touch.clear()
	sheet=ColorRect.new()
	hud.add_child(sheet)
	sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sheet.color=Color("342143df")
	var row=line(sheet,30)
	for c in ["7939b5","e54b74","229681","efa036","367aca","fff7e8"]:
		button(row," " if c!="fff7e8" else "Goma",choose.bind(Color(c)),c)
	button(row,"Listo",finish_art)
	var paper=TextureRect.new()
	sheet.add_child(paper)
	paper.texture=tex
	paper.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	paper.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	paper.offset_left=-432
	paper.offset_right=432
	paper.offset_top=-228
	paper.offset_bottom=312
	paper.gui_input.connect(stroke)
	last=Vector2(-1,-1)

func choose(c):pen=c
func stroke(e):
	if not (e is InputEventMouse):return
	if e is InputEventMouseButton and not e.pressed:last=Vector2(-1,-1);return
	if not (e.button_mask & MOUSE_BUTTON_MASK_LEFT):return
	paint_point(e.position/1.35)

func paint_point(pos):
	if last.x<0:last=pos
	var steps=int(last.distance_to(pos))+1
	for i in steps:
		var q=pos.lerp(last,float(i)/steps)
		for y in range(-4,5):
			var w=int(sqrt(16-y*y))
			canvas.fill_rect(Rect2i(int(q.x)-w,int(q.y)+y,2*w+1,1).intersection(Rect2i(0,0,640,400)),pen)
	last=pos
	tex.update(canvas)
func finish_art():
	sheet.queue_free()
	sheet=null
	if canvas.save_png("user://arte.png")==OK:say("Tu dibujo está en el escritorio")

var ui_fingers={}
func _input(e):
	if not ready_game:return
	if e is InputEventScreenTouch:
		if e.pressed:
			var panel=opening if opening.visible else (sheet if sheet!=null else hud)
			for b in panel.find_children("*","Button",true,false):
				if b.is_visible_in_tree() and b.get_global_rect().has_point(e.position):
					ui_fingers[e.index]=b
					b.scale=Vector2(.97,.97)
					get_viewport().set_input_as_handled()
					return
			if sheet!=null:
				var paper=sheet.get_child(1)
				if paper.get_global_rect().has_point(e.position):
					ui_fingers[e.index]=paper
					last=Vector2(-1,-1)
					paint_point((e.position-paper.global_position)/1.35)
				get_viewport().set_input_as_handled()
		elif ui_fingers.has(e.index):
			var btn=ui_fingers[e.index]
			ui_fingers.erase(e.index)
			if is_instance_valid(btn) and btn is Button:
				btn.scale=Vector2.ONE
				if btn.is_visible_in_tree() and btn.get_global_rect().grow(12).has_point(e.position):
					btn.pressed.emit()
			get_viewport().set_input_as_handled()
	elif e is InputEventScreenDrag and ui_fingers.has(e.index):
		var paper=ui_fingers[e.index]
		if is_instance_valid(paper) and paper is TextureRect:
			if paper.get_global_rect().has_point(e.position):
				paint_point((e.position-paper.global_position)/1.35)
			else:last=Vector2(-1,-1)
		get_viewport().set_input_as_handled()
