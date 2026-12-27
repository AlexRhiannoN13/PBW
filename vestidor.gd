extends RefCounted
const Modelo=preload("res://mora.gd")
const Prenda=preload("res://prenda.gd")
const Arte=preload("res://arte.gd")
# Orden en que se ofrecen los conjuntos y colores con que se muestran.
const CONJUNTOS=[0,12,13,14,15,16,17,18,1,2,3,4,5,6,7,8,9,10,11]
const MUESTRA={1:[1,2],2:[2,4],3:[3,5],4:[4,5],5:[0,5],6:[6,2],7:[3,0],8:[4,2],9:[6,2],10:[3,5],11:[2,6]}
const EXTRAS=["Moño","Sombrero","Lentes","Botas","Mochilita","Dibujo"]
var g
var h
var doors=[]
var outfit={"kind":0,"primary":0,"trim":1,"bow":false,"glasses":false,"printed":false,"boots":false,"pack":true}
var draft={}
var favorite={}
var sets=[{},{},{}]
var group=0
var fichas={}
var tonos=[]
var perchas=[]
var extras={}
var libre=Rect2()
var saved=[]
var colors=["ff86ae","8154c9","ffde80","75dace","6ba0eb","fff9ed","ec6066"]
var light
var opened=false
var closing=false
var mix=0.
var panel
var aim=[Vector3.ZERO,5.]

func init(game):
	g=game
	h=g.home
	var c=h.items.Ropa
	for n in c.get_children():n.free()
	h.box(c,0,1.21,-.36,1.86,2.42,.12,"bd739c")
	for y in [.1,.56,2.35]:h.box(c,0,y,0,1.86,.12,.82,"ffdebb")
	h.pod(c,0,2.39,0,1.9,.37,.84,"e694bb")
	for s in [-1,1]:
		h.box(c,.89*s,1.2,0,.09,2.35,.79,"ffc8d6")
		var hinge=Node3D.new()
		c.add_child(hinge)
		hinge.position=Vector3(.89*s,1.2,.43)
		doors.append(hinge)
		h.box(hinge,-.44*s,0,0,.86,2.28,.08,"e08eb3")
		h.box(hinge,-.44*s,0,.05,.74,2.12,.06,"ffd4d8")
		h.pod(hinge,-.76*s,-.08,.15,.15,.15,.15,"f9bd48")
		for i in 5:
			var a=TAU*i/5
			h.pod(hinge,-.44*s+cos(a)*.14,.43+sin(a)*.14,.18,.18,.18,.09,"fff2d6")
		h.pod(hinge,-.44*s,.43,.20,.15,.15,.09,"ffbe41")
		h.box(c,s*.42,.33,.032,.8,.34,.74,"e998b3")
		h.pod(c,s*.42,.33,.41,.13,.13,.13,"ffdf76")
	h.box(c,0,2.13,0,1.75,.036,.04,"f4be63")
	for i in 5:
		var x=-.64+.32*i
		h.box(c,x,2,0,.025,.26,.025,"f4bc6c")
		h.box(c,x,1.86,0,.28,.047,.27,"e8b47f")
		h.pod(c,x,1.47,0,.285,.86,.46,colors[i])
		h.pod(c,x,1.36,.217,.13,.13,.04,"fff3db")
		h.pod(c,x,.72,.1,.27,.19,.42,colors[4-i])
	light=OmniLight3D.new()
	c.add_child(light)
	light.position=Vector3(0,1.8,.48)
	light.omni_range=2
	light.light_color=Color("ffebcb")
	light.visible=false

func build_outfit(a,d):
	var root=a.body.get_node_or_null("Costura")
	if root:root.free()
	root=Node3D.new()
	root.name="Costura"
	a.body.add_child(root)
	a.dress(0,d.bow)
	var color=colors[int(d.primary)]
	var trim=colors[int(d.trim)]
	var kind=int(d.kind)
	Modelo.ropa(a.body,kind,color,trim,d.get("hat",false)==true or d.get("corona",false)==true,d.get("pack",false)==true,d.boots)
	# Botones, moños y broches: detalles chicos apoyados sobre la tela.
	if kind in [4,10]:
		for i in 3:h.pod(root,0,.16+i*.085,.158 if kind==4 else .2,.034,.034,.02,trim)
	if kind==7:
		for s in [-1,1]:
			h.pod(root,s*.085,.355,.155,.045,.045,.03,"ffd257")
			h.pod(root,s*.085,.43,.11,.04,.17,.05,color).rotation.x=-.45
		h.pod(root,0,.2,.165,.13,.1,.03,trim)
	if kind==6:h.pod(root,0,.5,.13,.07,.07,.05,"ffd257")
	if kind==1:h.pod(root,0,.12,.17,.09,.07,.05,"ffd257")
	if kind==5:
		for s in [-1,1]:h.pod(root,s*.05,.12,.17,.09,.06,.04,color)
	if d.printed:
		var stamp=g.studio.face(root,.304,.19,Vector3(0,.27,.232 if kind>=12 else .205 if kind in [0,3,6,10] else .165))
		stamp.material_override=stamp.material_override.duplicate()
	var crown=a.head.get_node("Gorro")
	for n in crown.get_children():
		if n.has_meta("wear"):n.free()
	var own=Prenda.modelado(kind) in Prenda.CON_GORRO
	a.hat.visible=d.bow and not own
	if d.get("hat",false)==true and not own:
		h.pod(crown,0,.37,0,1.13,.095,.99,trim).set_meta("wear",true)
		h.pod(crown,0,.46,0,.8,.44,.77,color).set_meta("wear",true)
	if d.get("corona",false)==true and not own:
		var ring=MeshInstance3D.new()
		ring.mesh=TorusMesh.new()
		ring.mesh.outer_radius=.27
		ring.mesh.inner_radius=.21
		ring.position=Vector3(0,.34,0)
		ring.material_override=h.paint("ffcf3f",.3)
		crown.add_child(ring)
		ring.set_meta("wear",true)
		for i in 6:
			h.pod(crown,.24*cos(i*TAU/6.),.43,.24*sin(i*TAU/6.),.09,.2,.09,"ffcf3f").set_meta("wear",true)
			h.pod(crown,.24*cos(i*TAU/6.),.54,.24*sin(i*TAU/6.),.07,.07,.07,["ff6f96","8fe0ff"][i%2]).set_meta("wear",true)
	if d.get("alas",false)==true:
		for s in [-1,1]:
			h.pod(root,s*.42,.36,-.24,.56,.62,.06,"dff6ff").rotation.z=-s*.5
			h.pod(root,s*.36,.02,-.24,.4,.44,.06,"ffd9ec").rotation.z=s*.45
	if d.glasses:
		for s in [-1,1]:
			var ring=MeshInstance3D.new()
			ring.mesh=TorusMesh.new()
			ring.mesh.outer_radius=.135
			ring.mesh.inner_radius=.112
			ring.rotation.x=PI/2
			ring.material_override=h.paint(trim)
			ring.position=Vector3(.158*s,-.075,.385)
			crown.add_child(ring)
			ring.set_meta("wear",true)
		h.box(crown,0,-.075,.385,.09,.02,.019,trim).set_meta("wear",true)

func preview():
	build_outfit(g.mora,draft)
	marcar()

# Se puede abrir desde cualquier perchero: la cámara se acomoda a ese lugar.
var place=Vector3(-3.65,.055,-5.4)
func enter(at=Vector3(-3.65,.055,-5.4)):
	if opened:return
	g.wake()
	g.mora.path.clear()
	saved=[g.center,g.yaw,g.pitch,g.radius,g.follow]
	g.follow=false
	place=at
	g.mora.position=at
	g.mora.rotation.y=.56
	opened=true
	mix=0.
	light.show()
	for i in 2:h.create_tween().tween_property(doors[i],"rotation:y",(-1 if i==0 else 1)*1.73,.48)
	draft=outfit.duplicate()
	# Luma acompaña sentada al lado, sin tapar a Mora.
	if not g.luma.position.distance_to(at)>9.:
		g.cat_rest=false
		g.luma.path.clear()
		g.luma.pose("",0.)
		g.luma.position=at+Vector3(cos(.59),0,-sin(.59))*.78
		g.luma.rotation.y=.35
	g.next_cat=g.time+99999.
	g.modal("00000000")
	panel=g.sheet
	armar()
	panel.resized.connect(func():reacomodar.call_deferred())
	preview()

# Bandeja con dibujos: conjuntos, accesorios y colores. Va abajo con el teléfono parado y al costado acostado.
func armar():
	fichas={}
	tonos=[]
	perchas=[]
	extras={}
	var area=panel.size
	var tall=area.y>area.x
	var tray=Panel.new()
	panel.add_child(tray)
	tray.add_theme_stylebox_override("panel",g.skin("efe7ff"))
	var cols=7 if tall else 5
	var tile=Vector2((area.x-32-36-(cols-1)*8)/cols,150) if tall else Vector2(106,92)
	var rows=ceili(CONJUNTOS.size()/float(cols))
	var small=78 if tall else 60
	var width=area.x-32 if tall else cols*tile.x+(cols-1)*8+36.
	var high=rows*tile.y+(rows-1)*8+small*(3 if tall else 2)+(20 if tall else 16)+8*3+34+(78 if tall else 62)
	tray.size=Vector2(width,minf(high,area.y-20))
	tray.position=Vector2(16,area.y-tray.size.y-22) if tall else Vector2(area.x-width-14,(area.y-tray.size.y)*.5)
	libre=Rect2(0,0,area.x,tray.position.y) if tall else Rect2(0,0,tray.position.x,area.y)
	var col=VBoxContainer.new()
	tray.add_child(col)
	col.position=Vector2(18,16)
	col.add_theme_constant_override("separation",8)
	var grid=GridContainer.new()
	grid.columns=cols
	col.add_child(grid)
	grid.add_theme_constant_override("h_separation",8)
	grid.add_theme_constant_override("v_separation",8)
	for k in CONJUNTOS:
		var b=ficha(grid,tile,modelo.bind(k),Arte.ver("res://arte/ropa/%d.png"%k))
		fichas[k]=b
	var line=fila(col)
	for k in EXTRAS:extras[k]=ficha(line,Vector2(small,small),choose.bind(k),g.signs.get_icon(k) if k=="Sombrero" else g.vida.icon("Mochila" if k=="Mochilita" else "Pintar" if k=="Dibujo" else k))
	if tall:line=fila(col)
	# Con el teléfono acostado entran en dos renglones con las perchas.
	for i in 2:
		var row=line if tall and i==0 else fila(col) if i==0 or tall else line
		if not tall:
			line=row
			row.add_theme_constant_override("separation",5)
		for j in colors.size():
			var dot=ficha(row,Vector2(small if tall else 33,small if tall else 60),pick.bind(i,j),null,colors[j])
			dot.set_meta("tono",[i,j])
			tonos.append(dot)
		if i==0 and not tall:
			var gap=Control.new()
			gap.custom_minimum_size=Vector2(6,1)
			row.add_child(gap)
	var foot=fila(col)
	var big=78 if tall else 62
	for i in 3:
		var b=ficha(foot,Vector2(big,big),percha.bind(i),null,"fff5fb")
		perchas.append(b)
	for k in ["Guardar","Girar"]:ficha(foot,Vector2(big,big),choose.bind(k),g.signs.get_icon(k) if g.signs.get_icon(k) else g.vida.icon(k))
	ficha(foot,Vector2(big,big),choose.bind("Cancelar"),g.signs.get_icon("Cancelar"),"ffd9df")
	ficha(foot,Vector2(big*1.5,big),choose.bind("Listo"),g.signs.get_icon("Listo"),"ffdb8c")

# Si se gira el teléfono con el vestidor abierto, la bandeja se rehace.
func reacomodar():
	if not opened or not is_instance_valid(panel):return
	for n in panel.get_children():n.free()
	armar()
	marcar()
func fila(parent):
	var row=HBoxContainer.new()
	parent.add_child(row)
	row.add_theme_constant_override("separation",8)
	return row
func ficha(parent,box,fn,art=null,c="ffffff"):
	var b=g.button(parent,"",fn,c)
	b.icon=art
	b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
	b.expand_icon=true
	b.add_theme_constant_override("icon_max_width",0)
	b.add_theme_stylebox_override("disabled",g.skin(c))
	b.custom_minimum_size=box
	b.set_meta("fondo",c)
	for mode in ["normal","hover","pressed","focus","disabled"]:
		var s=b.get_theme_stylebox(mode)
		s.set_corner_radius_all(int(minf(24,minf(box.x,box.y)*.3)))
		for side in ["left","right","top","bottom"]:s.set("content_margin_"+side,4)
	return b
func elegida(b,on):
	for mode in ["normal","hover","focus"]:
		var s=b.get_theme_stylebox(mode)
		s.border_color=Color("ff8a3c") if on else Color.WHITE
		s.set_border_width_all(6 if on else 3)
# Lo puesto se ve marcado. Lo que no va con este conjunto queda apagado.
func marcar():
	if not opened or fichas.is_empty() or not is_instance_valid(fichas[0]):return
	var whole=Prenda.modelado(int(draft.kind))!=""
	for k in fichas:elegida(fichas[k],int(draft.kind)==k)
	for b in tonos:
		var t=b.get_meta("tono")
		b.disabled=whole
		b.modulate.a=.28 if whole else 1.
		elegida(b,not whole and int(draft.primary if t[0]==0 else draft.trim)==t[1])
	var keys={"Moño":"bow","Sombrero":"hat","Lentes":"glasses","Botas":"boots","Mochilita":"pack","Dibujo":"printed"}
	for k in extras:
		var off=whole and (k=="Botas" or k in ["Moño","Sombrero"] and Prenda.modelado(int(draft.kind)) in Prenda.CON_GORRO)
		extras[k].disabled=off
		extras[k].modulate.a=.28 if off else 1.
		elegida(extras[k],not off and draft.get(keys[k],false)==true)
	for i in 3:
		var full=not sets[i].is_empty()
		perchas[i].icon=Arte.ver("res://arte/ropa/%d.png"%int(sets[i].kind)) if full else g.vida.icon("Favorito")
		perchas[i].modulate.a=1. if full else .55
		elegida(perchas[i],i==group)
func modelo(k):
	if k is String:k=Prenda.PRIMERO+Prenda.MODELADOS.find(k)
	draft.kind=k
	if MUESTRA.has(k):
		draft.primary=MUESTRA[k][0]
		draft.trim=MUESTRA[k][1]
	draft.pack=k==0
	draft.hat=false
	draft.corona=false
	draft.alas=false
	alegrar()
	preview()
# Las tres perchas guardan conjuntos: una vacía queda elegida para guardar, una llena se pone.
func percha(i):
	group=i
	favorite=sets[i].duplicate()
	if not favorite.is_empty():
		draft=favorite.duplicate()
		alegrar()
	preview()
func alegrar():
	g.sound.play("timbre")
	g.mora.pose("Saltar",.64)

func pick(i,j):
	if Prenda.modelado(int(draft.kind))!="":return
	draft["primary" if i==0 else "trim"]=j
	if int(draft.kind)==0:draft.kind=1
	preview()

func choose(k):
	match k:
		"Original":draft.kind=0
		"Vestido":draft.kind=1
		"Short":draft.kind=2
		"Buzo":draft.kind=3
		"Pijama","Tutú","Capa","Jardinero":draft.kind=4+["Pijama","Tutú","Capa","Jardinero"].find(k)
		"Malla","Deporte","Abrigo","Pollera":draft.kind=8+["Malla","Deporte","Abrigo","Pollera"].find(k)
		"Mochilita":draft.pack=not draft.get("pack",false)
		"Set":
			group=(group+1)%3
			favorite=sets[group].duplicate()
			if not favorite.is_empty():draft=favorite.duplicate()
		"Sombrero":draft.hat=not draft.get("hat",false)
		"Moño":draft.bow=not draft.bow
		"Botas":draft.boots=not draft.boots
		"Lentes":draft.glasses=not draft.glasses
		"Dibujo":draft.printed=not draft.printed
		"Quitar diseño":draft.printed=false
		"Girar":g.create_tween().tween_property(g.mora,"rotation:y",g.mora.rotation.y+PI/2,.35)
		"Guardar":
			favorite=draft.duplicate()
			sets[group]=favorite.duplicate()
			g.save()
			g.say("Conjunto "+str(group+1)+" guardado")
		"Favorito":
			if not favorite.is_empty():draft=favorite.duplicate()
			else:g.say("Guardá un conjunto primero")
		"Cancelar","Listo":
			if k=="Listo":outfit=draft.duplicate()
			opened=false
			fichas={}
			g.close_panel()
			light.hide()
			for hinge in doors:h.create_tween().tween_property(hinge,"rotation:y",0.,.38)
			g.follow=saved[4]
			g.mora.rotation.y=saved[1]
			closing=true
			g.next_cat=g.time+2.
			g.bow=outfit.bow
			g.style()
			g.save()
			return
	preview()

func tick(dt):
	if not opened and not closing:return
	mix=move_toward(mix,1 if opened else 0,dt*1.85)
	var v=smoothstep(0,1,mix)
	if opened and is_instance_valid(panel):
		# Mora entera en la parte libre de la pantalla, sea cual sea el teléfono.
		var area=panel.size
		var part=libre.size/area
		var half=tan(deg_to_rad(g.vida.fov)*.5)*2.
		var radius=maxf(2.55/(part.y*half),2.15/(part.x*half*area.x/area.y))
		var shift=(libre.get_center()/area-Vector2(.5,.5))*Vector2(area.x/area.y,1.)*half*radius
		var right=Vector3(cos(.59),0,-sin(.59))
		aim=[place+Vector3.UP*(1.0+shift.y)-right*shift.x,radius]
	g.center=saved[0].lerp(aim[0],v)
	g.yaw=lerp_angle(saved[1],.59,v)
	g.pitch=lerpf(saved[2],.12,v)
	g.radius=lerpf(saved[3],aim[1],v)
	if closing and mix==0:closing=false
