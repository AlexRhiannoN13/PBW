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

var rooms=preload("res://ambientes.gd").new()
var studio=preload("res://estudio.gd").new()
var look=preload("res://vestidor.gd").new()
var decor=preload("res://decoracion.gd").new()
var signs=preload("res://signos.gd").new()
var frames=[]
var ambient=.65
var quality=1
var hold_time=0.
var strokes=0.
var bouquet=0
var carry_motion
var instruction=0.
var garden=false
var before_move=[]
var after_move=[]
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
	studio.init(self)
	home.art.material_override=home.paint("ffebcc")
	studio.face(home.art.get_parent(),1.08,.675,home.art.position+Vector3(0,0,.023))
	look.init(self)
	rooms.init(self)
	decor.init(self)
	heart=Label3D.new()
	heart.text="♥"
	heart.modulate=Color("ff477f")
	heart.font_size=92
	heart.pixel_size=.004
	heart.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	add_child(heart)
	load_state()
	decor.tint=color
	decor.draft=decor.shape
	decor.draw_rug()
	rooms.switch_to(rooms.room,true)
	rooms.show_food()
	rooms.update_tv()
	decor.root.visible=rooms.room=="Dormitorio"
	style()
	ui()
	camera(1.)
	home.atmosphere(time,hour,rain,lamp)
	ready_game=true

func style():
	if not look.opened:look.build_outfit(mora,look.outfit)
	sound.levels(tune,fx,rain)
	sound.weather.volume_db=linear_to_db(maxf(.00001,ambient*.65))
	Engine.max_fps=[30,60,60,30][quality]
	get_viewport().msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X,Viewport.MSAA_4X][quality]
	get_viewport().scaling_3d_scale=[.76,1.,1.,1.15][quality]
	home.sun.shadow_enabled=quality>0

var slow=false
func vec(p):return [p.x,p.y,p.z]
func from_vec(a):return Vector3(a[0],a[1],a[2])
func save():
	if not ready_game:return
	var loc={}
	for k in MOVABLE:loc[k]=vec(home.items[k].position)
	if studio.dirty:studio.commit()
	var data={"version":3,"art":studio.current,"room":rooms.room,"objects":rooms.prop_room,"stage":rooms.stage,"food":rooms.food,"tv":rooms.channel,"rug":decor.shape,"look":look.outfit,"favorite":look.favorite,"quality":quality,"ambient":ambient,"blooms":bouquet,"custom":custom,"previous":previous,"active":active,"items":loc,"mora":vec(mora.position),"luma":vec(luma.position),"dress":dress,"bow":bow,"color":color,"hour":hour,"lamp":lamp,"rain":rain,"tune":tune,"fx":fx,"held":held,"count":count,"slow":slow,"sitting":sitting,"rest":rest,"cat_rest":cat_rest}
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
	if d.version==3:
		look.outfit=d.look
		look.favorite=d.favorite
		rooms.room=d.room
		rooms.prop_room=d.objects
		rooms.stage=int(d.stage)
		rooms.food=int(d.food)
		rooms.channel=int(d.tv)
		decor.shape=int(d.rug)
		quality=int(d.quality)
		ambient=d.ambient
		bouquet=int(d.blooms)
		studio.open_art(d.art)
	else:
		look.outfit.bow=bow
		look.outfit.primary=dress
		look.outfit.kind=0 if dress==0 else 1
		quality=3 if slow else 1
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
	if not ready_game:return
	if opening.visible:
		mora.head.rotation.z=.065*sin(Time.get_ticks_msec()*.002)
		luma.hat.rotation.z=.58*sin(Time.get_ticks_msec()*.004)
		return
	frames.append(raw_dt*1000)
	if frames.size()>180:frames.pop_front()
	rooms.flow-=dt
	rooms.water.visible=rooms.flow>0
	decor.root.visible=rooms.room=="Dormitorio"
	for lamp_node in decor.marks:lamp_node.visible=lamp
	look.tick(dt)
	if rooms.channel==2 and rooms.room=="Living":
		rooms.backlight.light_color=Color.from_hsv(fmod(time*.14,1),.7,1)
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
		if choice==0 and rooms.room=="Dormitorio" and luma.position.distance_to(home.cushion.position)<.8:nap()
		elif choice==1:luma.go(home.cushion.position if rooms.room=="Dormitorio" else Vector3(1,0,1))
		elif choice==2 and home.items.Pelota.visible:luma.go(home.items.Pelota.global_position+Vector3(.36,0,.25),true)
		elif rain and choice==4:luma.go(Vector3(0,0,-1.37))
		elif choice==3:luma.go(Vector3(randf_range(-3,3),0,randf_range(-2,2)))
		else:luma.go(mora.position+Vector3(.79 if mora.position.x<2.7 else -.79,0,.28))
	if not mora.path.is_empty() and time>next_step:
		next_step=time+.54/mora.speed
		if not sound.fx.playing:sound.play("paso")
	heart.visible=luma.state=="Mimos"
	heart.position=luma.position+Vector3(0,1.25-.2*luma.timer,0)
	camera(dt)
	if show_stats:
		var f=frames.duplicate()
		f.sort()
		info.text="%d FPS · p95 %.1f · p99 %.1f ms · %.0f MiB · %d llamadas"%[Engine.get_frames_per_second(),f[int(.95*f.size())],f[int(.99*f.size())],Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.,Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)]
	elif time>tips:info.text="%02d:%02d   •   %s"%[int(hour),int(fmod(hour,1)*60),"Lluvia" if rain else rooms.room]

func camera(dt):
	if follow:center=center.lerp(mora.position+Vector3.UP*.8,minf(1,dt*5))
	center.x=clampf(center.x,-4,4)
	center.z=clampf(center.z,-2.5,2.5)
	cam.position=center+Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))*radius
	cam.look_at(center)
	home.wall.visible=cam.position.z> -2.75
	if rooms.room!="Dormitorio":return
	home.items.Flor.scale=Vector3.ONE*(1.+minf(.36,bouquet*.07))
	for k in ["Ropa","Dibujo","Flor","Cama"]:
		var obj=home.items[k]
		var rel=obj.position+Vector3.UP-mora.position-Vector3.UP*.82
		var axis=(cam.position-mora.position-Vector3.UP*.82).normalized()
		obj.visible=look.opened or not (rel.dot(axis)>.4 and rel.cross(axis).length()<1.08)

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
		if k=="Ropa":dst=Vector3(-2.55,0,1.35)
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
	if k in rooms.key_room and rooms.key_room[k]!="Dormitorio":
		rooms.interact(k)
		save()
		return
	match k:
		"Cama":options("Buenas noches",["Dormir","Sábanas","Siesta","Luz"])
		"Puf":sit_now()
		"Luz":act("Luz")
		"Cajón":
			var n=home.items[k]
			create_tween().tween_property(n,"position:z",-2.46 if n.position.z> -2.3 else -2.13,.3)
			options("Tesoros",["Moño","Alfombra","Ropa"])
		"Ropa":look.enter()
		"Dibujo":draw_panel()
		"Flor":options("Mi jardín",["Regar","Lluvia"])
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
	rooms.prop_room[k]=rooms.room
	var o=home.items[k]
	o.show()
	var old=o.global_position
	o.reparent(mora,false)
	o.position=mora.to_local(old)
	carry_motion=create_tween()
	carry_motion.tween_property(o,"position",Vector3(0,.41,.37),.32).set_trans(Tween.TRANS_SINE)
	say("Tocá el juguete para soltarlo" if k!="Pera" else "Tocá la pera para comer")
func drop(p):
	if carry_motion:carry_motion.kill()
	if held=="":return
	var n=home.items[held]
	n.reparent(home,false)
	n.position=p
	rooms.prop_room[held]=rooms.room
	held=""

func move_prop(k,p):
	if not k in MOVABLE or held==k:return
	p.y=.034
	var large=k in ["Puf","Mesa","Nido"]
	if k in TOYS and rooms.room=="Dormitorio" and p.distance_to(home.items.Mesa.position)<.47:
		home.items[k].position=home.items.Mesa.position+Vector3.UP*.5
		return
	if not home.allowed(p,home.items[k],.61 if large else .19):return
	if large and (p.distance_to(mora.position)<.88 or p.distance_to(luma.position)<.78):return
	var o=home.items[k]
	if k=="Mesa":
		for toy in TOYS:
			if toy!=held and rooms.prop_room[toy]=="Dormitorio" and home.items[toy].position.distance_to(o.position+Vector3.UP*.5)<.2:home.items[toy].position=p+Vector3.UP*.5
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
			hold_time=time
			strokes=0.
			start=p
			target=pick(p)
			if target in MOVABLE:before_move=[target,home.items[target].position]
			dragged=false
			multi=false
		else:multi=true
	elif touch.has(id):
		touch.erase(id)
		if not dragged and not multi:
			if time-hold_time>.48 and target in MOVABLE:options("Decoración",["Girar","Deshacer","Rehacer"])
			else:tapped(target,p)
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
		if target=="Luma":
			strokes+=prev.distance_to(p)
			if strokes>34 and time>instruction and p.distance_to(cam.unproject_position(luma.position+Vector3.UP*.31))<94:
				interact("Luma")
				luma.head.rotation.x=signf(p.y-prev.y)*.23
				instruction=time+1
		elif target in MOVABLE and held!=target:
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
	var icon=signs.get_icon(title)
	if icon:
		b.icon=icon
		b.add_theme_constant_override("icon_max_width",46)
		if title in ["Casa","Mora","Luma","Vista","Clima","Mapa","Manos","Pintar","Alfombra"]:
			b.text=""
			b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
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
	for k in ["Mora","Luma","Manos","Pintar","Mapa","Clima"]:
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
	img.pivot_offset=Vector2(200,160)
	var pulse=create_tween().set_loops()
	pulse.tween_property(img,"rotation",.034,1.7)
	pulse.tween_property(img,"rotation",-.034,1.7)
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
		"Calidad":quality=(quality+1)%4;say(["Eco · 30","Alta · 60","Ultra · 60","Cine · 30"][quality])
		"Sonido":options("Volumen",["Música","Efectos","Fondo"])
		"Música":tune=fmod(floor(tune*4)+1,5)/4;say("Música %d %%"%int(tune*100))
		"Efectos":fx=fmod(floor(fx*4)+1,5)/4;say("Efectos %d %%"%int(fx*100))
		"Alfombra":rooms.switch_to("Dormitorio");decor.panel()
		"Mapa":options("Mi casa",["Dormitorio","Ropa","Cocina","Living"])
		"Dormitorio","Cocina","Living":rooms.switch_to(k)
		"Sábanas":decor.blankets.material_override=home.paint(palette[randi()%5])
		"Girar":
			if target in MOVABLE:home.items[target].rotate_y(PI/2)
		"Deshacer","Rehacer":
			var a=before_move if k=="Deshacer" else after_move
			if a.size()==2:
				var other=[a[0],home.items[a[0]].position]
				move_prop(a[0],a[1])
				if k=="Deshacer":after_move=other
				else:before_move=other
		"Regar":
			bouquet+=1
			home.items.Flor.scale=Vector3.ONE*(1.+minf(.36,bouquet*.07))
			say("¡Floreció!" if bouquet!=13 else "Con amor, tu tío Alex  ♥  13")
		"Servir":
			if held=="Pera" and rooms.stage==2:rooms.stage=3;rooms.show_food();say("¡A merendar!")
		"Batidora":tapped(k,Vector2.ZERO)
		"Apagar","Mi arte","Cielo":
			rooms.channel=["Apagar","Mi arte","Cielo"].find(k)
			rooms.update_tv()
		"Ambiente":rooms.backlight.light_color=Color(palette[randi()%5])
		"Fondo":ambient=fmod(floor(ambient*4)+1,5)/4;say("Ambiente %d %%"%int(ambient*100))
		"Ropa":
			if rooms.room!="Dormitorio":rooms.switch_to("Dormitorio")
			tapped("Ropa",Vector2.ZERO)
		"Moño":bow=not bow;look.outfit.bow=bow
		"Correr":run=not run;say("A correr" if run else "Pasito a paso")
		"Día":hour=12
		"Ocaso":hour=17.8
		"Noche":hour=22;lamp=true
		"Luz":lamp=not lamp
		"Lluvia":rain=not rain
		"Dormir":
			if rooms.room!="Dormitorio":rooms.switch_to("Dormitorio")
			sleep_now()
			say("Dulces sueños")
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
		"Siesta":
			if rooms.room=="Dormitorio":nap()
			else:luma.pose("Dormir",10);next_cat=time+10
		"Pelota","Pera","Osito","Licuado","Helado":
			if rooms.room=="Cocina" and rooms.open and k in rooms.recipes:
				rooms.food=rooms.recipes.find(k)
				rooms.open=false
				if rooms.fridge_anim:rooms.fridge_anim.kill()
				rooms.fridge_anim=create_tween()
				rooms.fridge_anim.tween_property(rooms.fridge,"rotation:y",0.,.45)
				rooms.stage=0
				rooms.show_food()
				hold("Pera")
				say("A lavar en la bacha")
			elif k in TOYS:
				if rooms.prop_room[k]!=rooms.room:rooms.switch_to(rooms.prop_room[k])
				tapped(k,Vector2.ZERO)
		"Soltar":drop(mora.position+Vector3(.29,.0,.42))
		"Comer":
			if held=="Pera":
				mora.pose("Comer",1.2)
				sound.play("comer")
				if rooms.stage==3:
					rooms.stage=4
					rooms.show_food()
					say("¡A lavar el plato!")
				elif rooms.stage==4:say("A la bacha")
				else:
					drop(Vector3(.58,.04,.15))
					say("¡Otra pera para después!")
		"Jugar":
			var toy=held if held!="" else "Pelota"
			var dst=Vector3(1.65 if mora.position.x<0 else -1.65,.035,1.84)
			if held!="":drop(mora.position+Vector3.UP*.44)
			rooms.prop_room[toy]=rooms.room
			home.items[toy].show()
			var tw=create_tween()
			tw.tween_property(home.items[toy],"position",dst,.75).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			luma.go(dst,true)
			cat_rest=false
			next_cat=time+3
	style()
	save()

func modal(bg="382347ea"):
	touch.clear()
	tray.hide()
	sheet=ColorRect.new()
	hud.add_child(sheet)
	sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sheet.color=Color(bg)

func close_panel():
	if sheet:sheet.queue_free()
	sheet=null
func draw_panel():
	if not sheet:studio.show_panel()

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
				var paper=studio.paper
				if is_instance_valid(paper) and paper.get_parent()==sheet and paper.get_global_rect().has_point(e.position):
					ui_fingers[e.index]=paper
					last=Vector2(-1,-1)
					studio.stroke(e.position,true)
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
				studio.stroke(e.position,false)
			else:last=Vector2(-1,-1)
		get_viewport().set_input_as_handled()
