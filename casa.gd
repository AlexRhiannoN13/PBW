extends Node3D
var sight=preload("res://visibilidad.gd").new()
const Bounds=preload("res://limites.gd")
const Actor=preload("res://amiga.gd")
const MOVABLE=["Mesa","Puf","Pelota","Pera","Osito","Nido","Maceta"]
const TOYS=["Pelota","Pera","Osito"]
var city=preload("res://ciudad.gd").new()
var vida=preload("res://vida.gd").new()
var house=preload("res://hogar.gd").new()
var rueda=preload("res://rueda.gd").new()
var vecinos=preload("res://vecinos.gd").new()
var world=preload("res://barrio.gd").new()
var cinema=preload("res://canal.gd").new()
var channel=preload("res://canal.gd").new()
var furniture=preload("res://muebles.gd").new()
var pad=preload("res://mando.gd").new()
var menu=preload("res://inicio.gd").new()
var sensitivity=1.
var free_cam=false
var flight

var scene_clock=0.
var last_ok=true
var home=preload("res://taller.gd").new()
var sound=preload("res://sonido.gd").new()
var store=preload("res://memoria.gd").new()
var mora=Actor.new()
var luma=Actor.new()
var cam=Camera3D.new()
var center=Vector3(0,1.18,0)
var yaw=-.115
var pitch=.48
var radius=10.4
var follow=true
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
var pear_spent=false
var bite_time=0.
var bites=0
var pear_scale=Vector3.ONE
var busy=""
var next_cat=0.
var next_step=0.
var rest=false
var sitting=false
var rise=null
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
var face=preload("res://interfaz.gd").new()
var chef=preload("res://cocina.gd").new()
var salon=preload("res://salon.gd").new()
var sala=preload("res://sala.gd").new()
var musica=preload("res://musica.gd").new()
var huerta=preload("res://huerta.gd").new()
var terraza=preload("res://terraza.gd").new()
var obras=preload("res://obras.gd").new()
var pasarela=preload("res://pasarela.gd").new()
var cuentos=preload("res://cuentos.gd").new()
var cielo=preload("res://cielo.gd").new()
var gente=preload("res://gente.gd").new()
var amigos=preload("res://amigos.gd").new()
var fiesta=preload("res://fiesta.gd").new()
var plaza=preload("res://plaza.gd").new()
var vivo=preload("res://vivo.gd").new()
var vete=preload("res://veterinaria.gd").new()
var casas=preload("res://casas.gd").new()
var calles=preload("res://calles.gd").new()
var luces=preload("res://luces.gd").new()
var fuente=preload("res://fuente.gd").new()
var turno=preload("res://turno.gd").new()
var gondola=preload("res://gondola.gd").new()
var caja=preload("res://caja.gd").new()
var mostrador=preload("res://mostrador.gd").new()
var remoto=preload("res://remoto.gd").new()
var compu=preload("res://compu.gd").new()
# Lo que se juega encima de la pantalla y vive entre un cuadro y otro.
var overlays=[chef,salon,sala,musica,pasarela,cuentos,cielo,remoto,compu,amigos,fiesta,turno,gondola,caja,mostrador,plaza,vete]
var decorado=preload("res://decorado.gd").new()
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
	face.g=self
	face.theme(get_window())
	chef.g=self
	salon.g=self
	for overlay in overlays.slice(2):overlay.setup(self)
	get_window().size_changed.connect(fit_view)
	fit_view()
	randomize()
	if FileAccess.file_exists("user://perfil.txt"):store.select(clampi(FileAccess.get_file_as_string("user://perfil.txt").to_int(),0,3))
	add_child(home)
	home.build()
	add_child(mora)
	add_child(luma)
	mora.setup(home,false,Vector3(0,.055,.58))
	luma.setup(home,true,Vector3(-.97,.055,.91))
	add_child(cam)
	cam.near=.055
	cam.fov=34
	cam.current=true
	add_child(sound)
	sound.setup()
	studio.init(self)
	home.art.material_override=home.paint("ffebcc")
	studio.face(home.art.get_parent(),1.08,.675,home.art.position+Vector3(0,0,.023))
	look.init(self)
	rooms.init(self)
	pear_scale=rooms.pear.scale
	decor.init(self)
	add_child(world)
	world.build(self)
	add_child(city)
	city.build(self)
	add_child(vida)
	vida.setup(self)
	vecinos.setup(self)
	gente.setup(self)
	rueda.g=self
	channel.install(self)
	add_child(house)
	house.setup(self)
	cinema.install(self,true)
	plaza.build()
	vivo.setup(self)
	vivo.build()
	casas.build(self)
	calles.build(self)
	luces.build(self)
	fuente.build(self)
	furniture.install(self)
	decorado.install(self)
	mora.rebuild()
	luma.rebuild()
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
	decor.root.show()
	style()
	ui()
	vida.ui()
	face.install(self)
	camera(1.)
	home.atmosphere(time,hour,rain,lamp)
	ready_game=true
	if get_tree().has_meta("continuar"):
		get_tree().remove_meta("continuar")
		act("Inicio")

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
	for k in MOVABLE:loc[k]=vec(mora.position if k==held else home.items[k].position)
	if studio.dirty and not studio.commit():last_ok=false;return
	var data={"plano":18,"version":4,"art":studio.current,"room":rooms.room,"objects":rooms.prop_room,"stage":rooms.stage,"food":rooms.food,"tv":rooms.channel,"rug":decor.shape,"look":look.outfit,"favorite":look.favorite,"quality":quality,"ambient":ambient,"blooms":bouquet,"custom":custom,"previous":previous,"active":active,"items":loc,"mora":vec(rise if rise!=null else mora.position),"luma":vec(luma.position),"dress":dress,"bow":bow,"color":color,"hour":hour,"lamp":lamp,"rain":rain,"tune":tune,"fx":fx,"held":held,"count":count,"slow":slow,"sitting":sitting and rise==null,"rest":rest and rise==null,"cat_rest":cat_rest}
	house.save_into(data)
	data["conjuntos"]=look.sets
	data["conjunto"]=look.group
	data["city"]=vida.state
	data["amistades"]=vecinos.conocidos
	data["cocina16"]=furniture.layout
	data["tarde"]=vida.afternoon.d
	data["added"]=furniture.data
	data["weather"]=world.mode
	data["care"]=[world.care,world.energy,world.food,world.fun]
	data["unlocked"]=world.unlocked
	data["settings"]=[pad.left,pad.mult,sensitivity,channel.leds,channel.volume]
	data["cuadro"]=studio.painting
	data["pera_consumida"]=pear_spent
	data["rot"]={}
	for k in MOVABLE:data.rot[k]=home.items[k].rotation.y
	last_ok=store.write_save(data)
	if not last_ok:say("No se pudo guardar")
	last_save=time

func load_state():
	var d=store.read_save()
	if d.is_empty():
		if not OS.get_cmdline_user_args().has("--sin-muebles"):furniture.furnish()
		return
	if d.version==4 and int(d.get("plano",17))<18:ampliar_partida(d)
	vida.restore(d.get("city",{}))
	vecinos.conocidos.clear()
	if d.get("amistades") is Array:
		for k in d.amistades:
			if k in rueda.Acciones.GENTE and k not in vecinos.conocidos:vecinos.conocidos.append(k)
	vida.afternoon.restore(d.get("tarde",{}))
	if vida.afternoon.d.dirty_jar:vida.refresh()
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
	if d.version>=3:
		look.outfit=d.look
		look.favorite=d.favorite
		look.sets=[look.favorite.duplicate(),{},{}]
		if d.get("conjuntos") is Array and d.conjuntos.size()==3:
			for i in 3:
				if store.outfit_valid(d.conjuntos[i]):look.sets[i]=d.conjuntos[i]
			look.group=clampi(int(d.get("conjunto",0)),0,2)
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
	if d.version==3:
		mora.position.x+=world.X[d.room]
		luma.position.x+=world.X[d.room]
		for k in TOYS:home.items[k].position.x+=world.X[d.objects[k]]
	if d.version==4:
		furniture.apply_layout(d.get("cocina16",{}))
		furniture.data=d.added
		furniture.refresh()
		pad.left=d.settings[0]
		pad.mult=d.settings[1]
		sensitivity=d.settings[2]
		channel.leds=d.settings[3]
		channel.volume=d.settings[4]
		world.mode=int(d.weather)
		world.care=d.care[0]
		world.energy=d.care[1]
		world.food=d.care[2]
		world.fun=d.care[3]
		world.unlocked=d.unlocked
		world.gift.visible=not d.unlocked
		for k in MOVABLE:home.items[k].rotation.y=d.rot.get(k,0.)
	if not d.has("tarde"):
		for actor in [mora,luma]:
			if actor.position.z>36 and not home.allowed(actor.position):
				var cell=actor.near(actor.position)
				actor.position=Vector3(cell.x*.2,.055,cell.y*.2)
	pear_spent=d.get("pera_consumida",false)==true and d.held!="Pera"
	rooms.pear.visible=not pear_spent
	if d.held=="Pera" and rooms.stage==4:
		put_dish_away()
	elif d.held in TOYS:
		hold(d.held)
		carry_motion.kill()
		home.items[held].position=Vector3(0,.41,.37)
	house.restore(d)
	studio.hang(d.get("cuadro",""))
	if d.rest:
		if d.get("sitting",false):
			if rooms.room=="Living":rooms.interact("Sofá")
			else:sit_now()
		else:sleep_now()
	if d.cat_rest:nap()
	accommodate()

# Una partida vieja puede traer cosas donde ahora hay una pared u otro mueble.
func accommodate():
	var moved=preload("res://ubicador.gd").new().review(self)
	if moved.is_empty():return
	store.keep_original("plano18")
	print("PARTIDA ACOMODADA ",", ".join(moved))

func _exit_tree():
	gente.apagar()
	ready_game=false
	# La cocina entra y sale de los cuadros: si quedó afuera, se libera acá.
	for overlay in overlays:
		if is_instance_valid(overlay) and overlay.get_parent()==null:overlay.free()

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_CLOSE_REQUEST]:
		pad.reset()
		touch.clear()
		ui_fingers.clear()
		save()

func _process(dt):
	var raw_dt=dt
	if not ready_game:return
	if opening.visible:
		scene_clock+=dt
		var offset=-.65 if get_window().size.y>get_window().size.x else -1.29
		center=mora.position+Vector3(offset,.89,0)
		yaw=-.18+.09*sin(scene_clock*.27)
		pitch=.31
		radius=8.3
		follow=false
		camera(dt)
		home.atmosphere(scene_clock,hour,rain,lamp)
		luma.tick(dt,scene_clock,false)
		mora.head.rotation.z=.065*sin(Time.get_ticks_msec()*.002)
		mover_cuerpos(dt)
		return
	frames.append(raw_dt*1000)
	if frames.size()>180:frames.pop_front()
	rooms.flow-=dt
	rooms.water.visible=rooms.flow>0
	decor.root.show()
	for lamp_node in decor.marks:lamp_node.visible=lamp
	look.tick(dt)
	rueda.g=self
	rueda.tick(dt)
	dt=minf(dt,.06)
	time+=dt
	hour=fmod(hour+dt/48.,24.)
	if time-last_save>8 and not furniture.preview:save()
	home.atmosphere(time,hour,rain,lamp)
	var v=pad.value if sheet==null and hud.visible and not furniture.preview else Vector2.ZERO
	if v==Vector2.ZERO and sheet==null and not furniture.preview:
		v=Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	v=v.rotated(-yaw)
	if free_cam:
		center+=Vector3(v.x,0,v.y)*dt*6.
		center.y=clampf(center.y,.55,9.)
	flight.visible=free_cam and sheet==null and not furniture.preview and not tray.visible
	if free_cam:
		v=Vector2.ZERO
	if house.climbing or house.playing():v=Vector2.ZERO
	if v.length_squared()>.001 and world.shower<=0.:
		wake()
		follow=true
		mora.stick=v
	else:mora.stick=Vector2.ZERO
	if house.climbing or not house.locked():mora.tick(dt,time,held!="" or vida.afternoon.carrying())
	update_bites(dt)
	luma.tick(dt,time,false)
	if busy!="" and mora.path.is_empty() and (not house.locked() or busy=="Llegada"):
		var k=busy
		busy=""
		interact(k)
	world.tick(dt)
	vida.tick(dt)
	house.tick(dt)
	channel.tick(self)
	cinema.tick(self)
	if not house.upper and not house.climbing and time>next_cat and luma.path.is_empty():
		cat_rest=false
		next_cat=time+randf_range(2.4,5.)
		var choice=randi()%7
		if luma.position.distance_to(mora.position)>4 or choice>3:luma.go(mora.position+Vector3(.76,0,.37),true)
		elif choice==0 and rooms.room=="Dormitorio":luma.go(home.cushion.position)
		elif choice==1 and luma.position.distance_to(home.items.Pelota.global_position)<4:luma.go(home.items.Pelota.global_position+Vector3(.36,0,.25),true)
		else:luma.go(mora.position+Vector3(randf_range(-2,2),0,randf_range(-2,2)))
	if (not mora.path.is_empty() or mora.velocity.length()>.2) and time>next_step:
		next_step=time+maxf(.25,.64/maxf(mora.speed,.2))
		if not sound.fx.playing and not world.swimming and mora.boost==1.:sound.play("paso" if city.indoors(mora.position) else "pasto")
	heart.visible=luma.state=="Mimos"
	heart.position=luma.position+Vector3(0,1.25-.2*luma.timer,0)
	camera(dt)
	for overlay in overlays:overlay.beat(dt)
	mover_cuerpos(dt)
	face.tick()
	info.visible=time<=tips or show_stats
	if show_stats:
		var f=frames.duplicate()
		f.sort()
		info.text="%d FPS · p95 %.1f · p99 %.1f ms · %.0f MiB · %d llamadas"%[Engine.get_frames_per_second(),f[int(.95*f.size())],f[int(.99*f.size())],Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.,Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)]
		info.text+="\n"+preload("res://version.gd").TEXT+"   "+str(mora.position.snapped(Vector3.ONE*.1))+"   "+("OK" if last_ok else "Error")
		info.text+="\n"+vecinos.informe()
	elif time>tips and world.care:
		info.text="%02d:%02d   •   %s"%[int(hour),int(fmod(hour,1)*60),"Barrio" if mora.position.z>13.4 else (house.ambiente(mora.position.x) if house.upper else rooms.room)]
	elif time>tips:info.text="%02d:%02d   •   %s"%[int(hour),int(fmod(hour,1)*60),"Lluvia" if rain else rooms.room]

# Al final del cuadro, cuando todos terminaron de posar.
func mover_cuerpos(dt):
	mora.acomodar(dt,minf(world.food,minf(world.energy,world.fun)))
	luma.acomodar(dt)
func camera(dt):
	if follow:
		var aim=mora.position+Vector3.UP*.8
		# Con una lámina chica abierta, Mora se corre a la parte libre de la pantalla.
		if overlays.any(func(o):return o.low()):aim+=Vector3.DOWN*radius*.13 if face.tall() else Vector3(cos(yaw),0,-sin(yaw))*radius*.17
		# Una actividad de a dos encuadra el punto medio.
		for o in overlays:
			if o.low() and o.has_method("foco") and o.foco()!=null:aim+=o.foco()-mora.position
		center=center.lerp(aim,minf(1,dt*5))
	center.x=clampf(center.x,Bounds.WEST,Bounds.EAST)
	center.z=clampf(center.z,Bounds.NORTH,Bounds.SOUTH)
	# Al caminar, la vista baja sola del cielo a la calle.
	if pitch<.22 and follow and mora.velocity.length()>.3:pitch=move_toward(pitch,.22,dt*.8)
	var view_pitch=maxf(pitch,.1)
	if vida.scanning and not free_cam:
		view_pitch=maxf(pitch,.41+.52*smoothstep(-.1,.78,cos(yaw)))
	cam.position=center+Vector3(sin(yaw)*cos(view_pitch),sin(view_pitch),cos(yaw)*cos(view_pitch))*radius
	cam.look_at(center)
	# Más abajo que el horizonte, la cámara levanta la mirada en vez de hundirse en el piso.
	if pitch<.1 and vida.travel==0:cam.rotation.x+=.1-pitch
	var eyes=not studio.active() and vida.first and not opening.visible and not free_cam and not look.opened
	mora.visible=not eyes
	mora.head.visible=not eyes
	cam.fov=73. if eyes else vida.fov
	if eyes:
		cam.position=mora.position+Vector3.UP*(.79 if world.swimming or sitting else 1.38)
		cam.rotation=Vector3(vida.tilt,yaw,0)
	if studio.active():studio.paint_view(dt)
	world.cutaway(cam.position,center,dt,eyes)
	home.items.Flor.scale=Vector3.ONE*(1.+minf(.36,bouquet*.07))
	house.cut()
	sight.update(self,eyes,dt)
	house.mirrors.update(self)

func screen_floor(p):
	var point=Plane(Vector3.UP,house.Y if house.upper else 0).intersects_ray(cam.project_ray_origin(p),cam.project_ray_normal(p))
	if point==null:return Vector3(99,0,99)
	return point

func pick(p):
	var winner=""
	var best=INF
	var origin=cam.project_ray_origin(p)
	var dir=cam.project_ray_normal(p)
	var all=house.stations.duplicate() if house.upper else home.items.duplicate()
	if not house.upper:all["Luma"]=luma
	all["Mora"]=mora
	var close=44.
	var alt=""
	for k in all:
		var obj=all[k]
		if not obj.is_visible_in_tree() or cam.is_position_behind(obj.global_position+Vector3.UP*.6):continue
		if vida.first and k=="Mora":continue
		for part in obj.find_children("*","MeshInstance3D",true,false):
			if part.layers==0 or not part.is_visible_in_tree() or not sight.solid(part):continue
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
	house.cancel()
	if rest and rise!=null:
		mora.position=rise
		rest=false
		sitting=false
	rise=null
	if rest:
		mora.position=Vector3(mora.position.x,.055,minf(2.61,mora.position.z+1.36)) if sitting else Vector3(-2.8,.055,.2)
		rest=false
	mora.pose("",0)
	busy=""

func tapped(k,p):
	if house.on_steps: say("Seguí con el mando hasta el descanso");return
	if house.climbing or house.playing() or house.practice>0:return
	if house.upper and k=="":
		var ix=furniture.pick(p)
		if ix>=0:
			furniture.begin(int(furniture.data[ix].k),ix)
			return
	if house.upper and k!="Mora":
		if k=="" or k in house.goals:house.go_top(k,screen_floor(p))
		return
	tray.hide()
	var index=furniture.pick(p) if k=="" else -1
	if furniture.usable(index):furniture.use(index);return
	if index>=0:
		furniture.begin(int(furniture.data[index].k),index)
		return
	if k=="Mora" or (held!="" and k==held):
		rueda.g=self
		rueda.abrir()
		return
	if (k in rueda.Acciones.GENTE or k=="Luma") and p!=Vector2.ZERO:
		rueda.g=self
		rueda.abrir_objetivo(k)
		return
	if k==held and held!="":
		options(k,["Soltar","Comer"] if k=="Pera" else ["Soltar","Jugar"])
		return
	wake()
	var dst=screen_floor(p)
	if k!="":
		if k=="Escalerilla" and world.swimming:house.use(k);return
		if k=="Ventana":act("Ventanas");return
		dst=luma.position if k=="Luma" else home.items[k].global_position
		dst.z+=.53
		if city.sections.has(k):dst=city.sections[k]
		if k=="Portón" and mora.position.z>13.4:dst=Vector3(9.6,0,14.55)
		if k=="Vera":dst=city.sections.Caja
		if k=="Cama":dst=house.BED_EXIT
		if k=="Ropa":dst=Vector3(-3.65,0,-5.4)
		if k=="Luma":
			cat_rest=false
			luma.pose("Espera",4)
			next_cat=time+4
		busy=k
	elif not home.allowed(dst):return
	follow=true
	free_cam=false
	if not mora.go(dst,run or time-last_tap<.33):busy=""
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
	mora.rotation.y=furniture.turn("Cama",0.)
	mora.position=house.BED_EXIT
	mora.velocity=Vector2.ZERO

func nap():
	cat_rest=true
	luma.position=home.cushion.position+Vector3.UP*.25
	next_cat=time+12
	luma.pose("Dormir",12)

func interact(k):
	if k=="Asiento":furniture.sit();return
	if k=="Ropa" and vida.afternoon.d.wash=="Doblada":vida.afternoon.wash_menu();return
	sound.play("madera")
	if house.use(k):return
	if k=="Acostarse":
		chef.play("Dormir",func():lamp=false;sleep_now())
		return
	if k=="Tarea":
		mora.rotation.y=atan2(furniture.seat.global_position.x-mora.position.x,furniture.seat.global_position.z-mora.position.z) if is_instance_valid(furniture.seat) else mora.rotation.y
		var chore=furniture.chore
		chef.play(chore,func():world.fun=1.;say({"Ordenar":"¡Todo en su lugar!","Regar":"¡Qué linda!","Peinarse":"¡Divina!"}.get(chore,"¡Listo!")))
		return
	if vida.interact(k):save();return
	if world.interact(k):save();return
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
			create_tween().tween_property(n,"position:z",-11.92 if n.position.z> -11.76 else -11.59,.3)
			options("Tesoros",["Moño","Alfombra","Ropa"])
		"Ropa":look.enter()
		"Dibujo":draw_panel()
		"Flor":options("Mi jardín",["Regar","Lluvia"])
		"Luma":
			luma.pose("Mimos",2)
			sound.play("guau")
			next_cat=time+2
			count+=1
			say("Mimos para "+vida.afternoon.d.cat+"   ♥   "+str(count))
		"Nido":luma.go(home.cushion.position);next_cat=time+5
		"Mesa":
			if held!="":drop(home.items.Mesa.position+Vector3.UP*.5)
			else:options("Merendar",["Pera","Llamar"])
		_:if k in TOYS:hold(k)
	save()

func put_dish_away():
	if held=="Pera":drop(home.items.Comedor.global_position+Vector3.UP*.93)
	rooms.pear.position=home.items.Comedor.global_position+Vector3.UP*.93
	rooms.prop_room.Pera="Cocina"
	rooms.stage=4
	rooms.show_food()

func update_bites(dt):
	if bite_time<=0:return
	bite_time=maxf(0.,bite_time-dt)
	var phase=(1.8-bite_time)/.6
	var lift=sin(PI*fmod(phase,1.))
	var fruit=rooms.pear
	fruit.position=Vector3(0,.7+.45*lift,.41-.02*lift)
	for arm in mora.limbs.slice(0,2):arm.rotation.x=-1.17-.85*lift
	mora.head.rotation.x=.16+.12*lift+.04*sin(phase*TAU*3)
	if phase>=bites+.48 and bites<3:
		bites+=1
		sound.play("comer")
		world.food=lerpf(world.food,1.,1./(4-bites))
		if rooms.stage==3:
			var parts=rooms.dish.get_children().slice(2)
			for i in parts.size():
				if rooms.food==0:parts[i].visible=i>=bites
				else:parts[i].scale.y*=.57
		else:fruit.scale=pear_scale*(1.-.29*bites)
	if bite_time>0:return
	fruit.scale=pear_scale
	if rooms.stage==3:
		put_dish_away()
		say("¡A lavar el plato!")
	else:
		drop(mora.position)
		fruit.hide()
		pear_spent=true
		rooms.stage=0

func hold(k):
	if bite_time>0:return
	if k=="Pera" and pear_spent:
		say("Buscá otra fruta en la heladera")
		return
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
	if bite_time>0:return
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
	var large=k in ["Puf","Mesa","Nido","Maceta"]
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
	if furniture.preview:
		if down:touch[id]=p;furniture.move(screen_floor(p))
		else:touch.erase(id)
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
		# Modo mover, o dejar apretado un mueble: se levanta para cambiarlo de lugar.
		if not dragged and not multi and (furniture.picking or time-hold_time>.55) and target not in MOVABLE:
			if furniture.lift(p,target):
				touch.clear()
				return
		if not dragged and not multi:
			if time-hold_time>.48 and target in MOVABLE:options("Decoración",["Girar","Deshacer","Rehacer"])
			else:tapped(target,p)
		if dragged:save()

func drag(id,p):
	if not touch.has(id):return
	if furniture.preview:furniture.move(screen_floor(p));return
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
			yaw-=(p.x-prev.x)*.007*sensitivity
			if vida.first:
				vida.tilt=clampf(vida.tilt-(p.y-prev.y)*.005*sensitivity,-1.22,1.05)
				return
			pitch=clampf(pitch-(p.y-prev.y)*.005*sensitivity,-.6 if world.outside_house() and not city.indoors(mora.position) else .22,1.35)

func say(msg):
	if not is_instance_valid(info):return
	info.text=msg
	tips=time+3.2

func skin(c):
	var box=StyleBoxFlat.new()
	box.bg_color=Color(c)
	box.set_corner_radius_all(30)
	box.border_color=Color("ffffff")
	box.set_border_width_all(4)
	box.content_margin_left=16
	box.content_margin_right=16
	box.shadow_color=Color("3a1f5c4d")
	box.shadow_size=5
	box.shadow_offset=Vector2(0,4)
	return box

func button(parent,title,fn,c="fffbf5"):
	var b=Button.new()
	b.text=title
	var icon=signs.get_icon(title)
	b.add_theme_constant_override("icon_max_width",46)
	if icon:
		b.icon=icon
		b.add_theme_constant_override("icon_max_width",46)
		if title in ["Decorar","Casa","Mora","Luma","Vista","Clima","Mapa","Manos","Pintar","Alfombra"]:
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

func step_height(d):
	center.y=clampf(center.y+d,.55,9.)
func ui():
	var layer=CanvasLayer.new()
	add_child(layer)
	hud=Control.new()
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	# Los avisos van abajo del tablero y desaparecen solos.
	top=line(hud,150)
	info=Label.new()
	info.add_theme_stylebox_override("normal",skin("8a63d2"))
	info.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	info.add_theme_font_size_override("font_size",28)
	info.custom_minimum_size=Vector2(260,60)
	info.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(info)
	tray=GridContainer.new()
	hud.add_child(tray)
	tray.add_theme_constant_override("h_separation",12)
	tray.add_theme_constant_override("v_separation",12)
	tray.anchor_top=1
	tray.anchor_bottom=1
	tray.hide()
	actions=line(hud,0)
	actions.anchor_top=1
	actions.anchor_bottom=1
	actions.offset_top=-146
	actions.offset_bottom=-28
	for k in ["Mora","Manos","Clima"]:
		face.g=self
		face.round_button(actions,k,act.bind(k),{"Mora":"ffcfe2","Manos":"ffe0b0","Clima":"c9ecff"}[k],118 if k=="Mora" else 92)
	opening=ColorRect.new()
	layer.add_child(opening)
	opening.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu.install(self)
	flight=line(hud,111)
	button(flight,"Subir",step_height.bind(1.25),"fff0c9")
	button(flight,"Bajar",step_height.bind(-1.25),"fff0c9")
	button(flight,"Volver",act.bind("Centrar"))
	flight.hide()
	pad.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hud.add_child(pad)
	pad.layout()
	hud.resized.connect(pad.layout)
	hud.hide()

func options(msg,keys):
	say(msg)
	for b in tray.get_children():
		tray.remove_child(b)
		b.queue_free()
	face.g=self
	var drawn=keys.all(func(k):return signs.get_icon(k)!=null or vida.known(k))
	for k in keys:
		var b=button(tray,k,act.bind(k),"fff6ff")
		b.text=k
		if b.icon==null and vida.known(k):b.icon=vida.icon(k)
		if drawn:face.tile(b,Vector2(150,106) if face.tall() else Vector2(124,112))
		elif face.tall():
			b.add_theme_font_size_override("font_size",32)
			b.custom_minimum_size.y=104
	var limit=4 if hud.size.x<hud.size.y else 8
	tray.columns=keys.size() if keys.size()<=limit else ceili(keys.size()/ceilf(keys.size()/float(limit)))
	tray.show()
	tray.reset_size()
	var box=tray.get_combined_minimum_size()
	tray.anchor_left=.5
	tray.anchor_right=.5
	tray.offset_left=-box.x*.5
	tray.offset_right=box.x*.5
	tray.offset_bottom=-(262 if hud.size.x<hud.size.y else 170)
	tray.offset_top=tray.offset_bottom-box.y

# De frente y cerca, para ver qué hace Mora con las manos.
func look_at_mora(near=6.6):
	free_cam=false
	follow=true
	yaw=wrapf(mora.rotation.y+.3,-PI,PI)
	pitch=.42
	radius=near
func autofocus():
	free_cam=false
	follow=true
	center=mora.position+Vector3.UP*.8
	yaw=-.09
	pitch=.51 if city.indoors(mora.position) or house.upper else .33
	radius=10.4
func set_program(number, upstairs=house.upper):
	if upstairs:
		cinema.channel=number
		cinema.last=-1.
		cinema.tick(self)
	else:
		rooms.channel=number
		rooms.update_tv()
		channel.last=-1.
		channel.tick(self)

func act(k):
	if house.climbing or house.playing() or house.on_steps:return
	if house.upper and k in ["Dormir","Dormitorio","Cocina","Living","Baño","Jardín","Pileta","Heladería","Ropa","Luma","Manos"]:
		house.travel(k)
		return
	tray.hide()
	sound.play("clic")
	if vida.action(k):return
	if k in world.flavors:world.treat(k);return
	match k:
		"Inicio ▸":
			pad.reset()
			hud.hide()
			opening.show()
			menu.main()
		"Más":options("Herramientas",["Calidad","Datos","Packs","Rutinas","Guardar","Respaldo"])
		"Rutinas":world.care=not world.care;say("Rutinas activadas" if world.care else "Juego libre")
		"Guardar":save();say("¡Guardado!" if last_ok else "Sin espacio");return
		"Respaldo":backup();return
		"Libre":free_cam=not free_cam;follow=not free_cam;say("Mando para volar" if free_cam else "Seguir a Mora")
		"Decorar":furniture.catalog()
		"Ventanas":garden=not garden
		"Nieve":world.mode=1-world.mode;rain=false
		"TV":
			remoto.open_tv()
		"Luma TV","El tiempo","Mini Chef","Galería","Noticias":
			set_program(2+["Luma TV","El tiempo","Mini Chef","Galería","Noticias"].find(k))
			if not house.upper and rooms.room!="Living":rooms.switch_to("Living")
		"Luces","Volumen":
			var receiver=cinema if house.upper else channel
			if k=="Luces":receiver.leds=not receiver.leds
			else:
				receiver.volume=fmod(receiver.volume+.25,1.25)
				say("TV %d %%"%int(receiver.volume*100))
			receiver.tick(self)
		"Inicio":
			opening.hide()
			hud.show()
			autofocus()
			say("Mové el mando o tocá el piso")
		"Más…":options("Mis cosas",["Luma","Manos","Pintar","Decorar"])
		"Mora":
			rueda.g=self
			rueda.abrir()
		"Luma":options(vida.afternoon.d.cat,["Llamar","Acariciar","Jugar","Siesta"])
		"Manos":
			if held=="":options("Elegí algo para llevar",TOYS)
			else:options(held,["Soltar","Comer"] if held=="Pera" else ["Soltar","Jugar"])
		"Casa":options("Mi casa",["Dormir","Recetario","Lavadero","Luz","TV","Pintar","Sonido","Inicio ▸"])
		"Recetario":vida.afternoon.book()
		"Lavadero":vida.go("Lavadero")
		"Vista":options("Arrastrá para girar · Dos dedos para mover y acercar",["Primera","Centrar","Libre","Foto","Acercar","Alejar"])
		"Clima":options("Miremos el cielo",["Día","Ocaso","Noche","Lluvia","Nieve","Estación","Ventanas"])
		"Foto":hud.hide()
		"Centrar":autofocus()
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
		"Alfombra":follow=false;center=Vector3(0,.9,.5);pitch=.89;radius=9.;decor.panel()
		"Amigos":amigos.album()
		"Mapa":options("Mi casa",["Baño","Dormitorio","Living","Cocina","Jardín","Pileta","Heladería"])
		"Dormitorio","Cocina","Living","Baño","Jardín","Pileta","Heladería":rooms.switch_to(k)
		"Sábanas":
			house.bed_color=(house.bed_color+1)%5
			decor.blankets.material_override=home.paint(house.accent[house.bed_color])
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
			set_program(["Apagar","Mi arte","Cielo"].find(k))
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
		"Lluvia":world.mode=0;rain=not rain
		"Dormir":
			wake()
			autofocus()
			mora.go(house.BED_EXIT,true)
			busy="Acostarse"
			say("Dulces sueños")
		"Pintar":draw_panel()
		"Vestir":act("Ropa")
		"Dientes","Peinarse":chef.play(k,func():world.fun=1.;say("¡Divina!"))
		"Saltar","Bailar","Sentarse":
			wake()
			mora.rotation.y=yaw
			mora.pose(k,.64 if k=="Saltar" else 5.)
		"Llamar":
			cat_rest=false
			luma.go(mora.position+Vector3(.61,0,.31),true)
			sound.play("guau")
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
				if bite_time>0:return
				if k=="Licuado":vida.afternoon.choose_drink();return
				pear_spent=false
				rooms.stage=0
				rooms.show_food()
				hold("Pera")
				say("A lavar en la bacha")
			elif k in TOYS:
				if rooms.prop_room[k]!=rooms.room:rooms.switch_to(rooms.prop_room[k])
				tapped(k,Vector2.ZERO)
		"Soltar":drop(mora.position+Vector3(.29,.0,.42))
		"Comer":
			if held=="Pera" and bite_time<=0:
				if rooms.stage==4:
					say("A la bacha")
					return
				if carry_motion:carry_motion.kill()
				bites=0
				bite_time=1.8
				mora.pose("Comer",bite_time)
		"Jugar":
			var toy=held if held!="" else "Pelota"
			var dst=mora.position+Vector3(1.58,.04,1.09)
			if not home.allowed(dst):dst=mora.position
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
	pad.reset()
	top.hide()
	actions.hide()
	pad.hide()
	touch.clear()
	tray.hide()
	sheet=ColorRect.new()
	hud.add_child(sheet)
	sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sheet.color=Color(bg)
	face.tick()

func close_panel():
	if studio.active():studio.finish()
	for overlay in overlays:
		if sheet and overlay.get_parent()==sheet:sheet.remove_child(overlay)
	if sheet:sheet.hide();sheet.queue_free()
	top.show()
	actions.show()
	pad.show()
	sheet=null
func draw_panel():
	if not sheet:studio.show_panel()

var ui_fingers={}
var touch_start={}
func _input(e):
	if not ready_game:return
	for overlay in overlays:
		if overlay.active() and overlay.handle(e):
			get_viewport().set_input_as_handled()
			return
	if hud.visible and sheet==null and pad.visible and pad.handle(e):
		get_viewport().set_input_as_handled()
		return
	if e is InputEventScreenTouch:
		if e.pressed:
			var panel=opening if opening.visible else (sheet if sheet!=null else hud)
			for b in panel.find_children("*","Button",true,false):
				if b.is_visible_in_tree() and b.get_global_rect().has_point(e.position):
					ui_fingers[e.index]=b
					touch_start[e.index]=e.position
					b.scale=Vector2(.97,.97)
					get_viewport().set_input_as_handled()
					return
			if sheet!=null:
				for edit in sheet.find_children("*","LineEdit",true,false):
					if edit.get_global_rect().has_point(e.position):edit.grab_focus();DisplayServer.virtual_keyboard_show(edit.text);return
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
		if is_instance_valid(paper) and paper is Button and touch_start.get(e.index,e.position).distance_to(e.position)>32:
			paper.scale=Vector2.ONE
			ui_fingers[e.index]=null
		if is_instance_valid(paper) and paper is TextureRect:
			if paper.get_global_rect().has_point(e.position):
				studio.stroke(e.position,false)
			else:last=Vector2(-1,-1)
		get_viewport().set_input_as_handled()

func backup():
	save()
	if not last_ok:return
	var zip=ZIPPacker.new()
	var path="user://Mora-%d-%d.zip"%[store.slot,int(Time.get_unix_time_from_system())]
	if zip.open(path)!=OK:say("No se pudo crear la copia");return
	var ok=true
	for file in [store.FILE.get_file()]+studio.ids:
		var bytes=FileAccess.get_file_as_bytes("user://"+file)
		if bytes.is_empty() or zip.start_file(file)!=OK:ok=false;break
		if zip.write_file(bytes)!=OK:ok=false
		zip.close_file()
	if zip.close()!=OK:ok=false
	if ok and OS.has_feature("web"):
		JavaScriptBridge.download_buffer(FileAccess.get_file_as_bytes(path),path.get_file(),"application/zip")
		say("Copia preparada para descargar")
		return
	say("Copia en Archivos • "+path.get_file() if ok else "Copia incompleta")

func fit_view():
	var win=get_window()
	var size=Vector2i(1080,720) if win.size.y>win.size.x else Vector2i(1280,720)
	if win.content_scale_size!=size:win.content_scale_size=size

# Conserva distancias dentro de cada sala y los grupos de mesada y electrodoméstico.
func ampliar_partida(d):
	var layout=d.get("cocina16",{})
	if layout is Dictionary:
		for key in furniture.EQUIPMENT:
			var a=layout.get(key)
			if a is Array and a.size()==3 and typeof(a[0]) in [TYPE_INT,TYPE_FLOAT]:a[0]+=4.8
	for item in d.added:
		if item.z<=3.2 and not item.get("upper",false):
			item.x+=clampi(roundi(item.x/9.6),-2,2)*2.4
	for key in d.items:
		var p=d.items[key]
		if p[2]<=3.2:p[0]+=clampi(roundi(p[0]/9.6),-2,2)*2.4
	if not d.get("piso",false):
		for actor in [d.mora,d.luma]:
			if actor[2]<=3.2:actor[0]+=clampi(roundi(actor[0]/9.6),-2,2)*2.4
