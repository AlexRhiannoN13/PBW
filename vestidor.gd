extends RefCounted
const Modelo=preload("res://mora.gd")
var g
var h
var doors=[]
var outfit={"kind":0,"primary":0,"trim":1,"bow":false,"glasses":false,"printed":false,"boots":false,"pack":true}
var draft={}
var favorite={}
var sets=[{},{},{}]
var group=0
var slot_button
var mirror
var saved=[]
var colors=["ff86ae","8154c9","ffde80","75dace","6ba0eb","fff9ed","ec6066"]
var light
var opened=false
var closing=false
var mix=0.
var panel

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
	Modelo.ropa(a.body,int(d.kind),colors[int(d.primary)],d.get("hat",false)==true or d.get("corona",false)==true)
	var color=colors[int(d.primary)]
	var trim=colors[int(d.trim)]
	var kind=int(d.kind)
	if kind!=0:
		a.cloth.material_override=h.paint(color)
		h.pod(root,0,.16,0,.524,.399,.406,color)
		h.pod(root,0,.315,0,.428,.091,.36,trim)
		if kind in [1,3]:
			h.pod(root,0,-.033,0,.72,.305,.54,trim)
			h.pod(root,0,.011,0,.69,.29,.535,color)
			for i in 12:
				var t=TAU*i/12
				h.pod(root,.316*cos(t),-.091,.235*sin(t),.09,.08,.08,trim)
		if kind==2:
			for s in [-1,1]:h.pod(root,.114*s,-.055,0,.233,.224,.32,trim)
		if kind==3:h.pod(root,0,.288,-.123,.58,.38,.36,color)
		if kind==4:
			for s in [-1,1]:
				h.pod(root,.125*s,-.087,0,.247,.33,.34,color)
				h.pod(root,.125*s,-.195,0,.251,.068,.35,trim)
				h.box(root,.125*s,.21,.2,.12,.105,.04,trim)
		if kind==5:
			h.pod(root,0,-.04,0,.88,.18,.68,trim)
			for i in 14:h.pod(root,.37*cos(i*TAU/14),-.09,.28*sin(i*TAU/14),.18,.14,.13,color)
		if kind==6:
			h.pod(root,0,.03,-.26,.72,.88,.16,trim).rotation.x=.22
			h.box(root,0,.18,.225,.15,.15,.04,trim).rotation.z=PI/4
		if kind==7:
			for s in [-1,1]:
				h.pod(root,.12*s,-.065,0,.27,.24,.35,trim)
				h.box(root,.132*s,.244,.188,.065,.26,.06,trim)
			h.box(root,0,.087,.201,.36,.22,.08,trim)
		for i in 3:h.pod(root,0,.1+i*.067,.201,.031,.031,.02,trim)
	if kind==8:
		h.pod(root,0,-.016,0,.54,.25,.42,color)
		for i in 3:h.pod(root,0,.09+.061*i,.004,.537,.035,.418,trim)
	if kind==9:
		for s in [-1,1]:
			h.pod(root,s*.13,-.04,0,.27,.23,.35,trim)
			h.box(root,s*.16,.2,.16,.038,.22,.069,trim)
		h.pod(root,0,.24,.196,.12,.13,.06,"fff2cd")
	if kind==10:
		h.pod(root,0,.08,0,.67,.65,.55,color)
		h.pod(root,0,.35,-.085,.72,.23,.54,trim)
		for j in 3:h.pod(root,0,.22-j*.115,.269,.056,.052,.035,"ffdc6e")
	if kind==11:
		h.pod(root,0,-.047,0,.66,.22,.48,trim)
		for j in 12:
			var angle=TAU*j/12.
			h.pod(root,.3*cos(angle),-.068,.224*sin(angle),.14,.23,.14,trim).rotation.z=.15*cos(angle)
	if d.get("pack",false):
		h.pod(root,0,.14,-.238,.55,.58,.29,trim)
		h.pod(root,0,.037,-.358,.45,.25,.14,color)
		for s in [-1,1]:h.pod(root,s*.18,.255,.14,.051,.31,.068,trim)
	if d.printed:
		var stamp=g.studio.face(root,.304,.19,Vector3(0,.166,.226))
		stamp.material_override=stamp.material_override.duplicate()
	for n in a.head.get_children():
		if n.has_meta("wear"):n.free()
	if d.get("hat",false)==true:
		h.pod(a.head,0,.37,0,1.13,.095,.99,trim).set_meta("wear",true)
		h.pod(a.head,0,.46,0,.8,.44,.77,color).set_meta("wear",true)
	if d.get("corona",false)==true:
		var ring=MeshInstance3D.new()
		ring.mesh=TorusMesh.new()
		ring.mesh.outer_radius=.27
		ring.mesh.inner_radius=.21
		ring.position=Vector3(0,.34,0)
		ring.material_override=h.paint("ffcf3f",.3)
		a.head.add_child(ring)
		ring.set_meta("wear",true)
		for i in 6:
			h.pod(a.head,.24*cos(i*TAU/6.),.43,.24*sin(i*TAU/6.),.09,.2,.09,"ffcf3f").set_meta("wear",true)
			h.pod(a.head,.24*cos(i*TAU/6.),.54,.24*sin(i*TAU/6.),.07,.07,.07,["ff6f96","8fe0ff"][i%2]).set_meta("wear",true)
	if d.get("alas",false)==true:
		for s in [-1,1]:
			h.pod(root,s*.42,.36,-.24,.56,.62,.06,"dff6ff").rotation.z=-s*.5
			h.pod(root,s*.36,.02,-.24,.4,.44,.06,"ffd9ec").rotation.z=s*.45
	if d.glasses:
		for s in [-1,1]:
			var ring=MeshInstance3D.new()
			ring.mesh=TorusMesh.new()
			ring.mesh.outer_radius=.114
			ring.mesh.inner_radius=.092
			ring.rotation.x=PI/2
			ring.material_override=h.paint(trim)
			ring.position=Vector3(.138*s,0,.37)
			a.head.add_child(ring)
			ring.set_meta("wear",true)
		h.box(a.head,0,0,.37,.08,.02,.019,trim).set_meta("wear",true)
	for i in [2,3]:
		var leg=a.limbs[i]
		for n in leg.get_children():
			if n.has_meta("boot"):n.free()
		if d.boots:h.pod(leg,0,-.383,.033,.22,.236,.307,trim).set_meta("boot",true)

func preview():
	build_outfit(g.mora,draft)
	if mirror:build_outfit(mirror,draft)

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
	g.modal("00000000")
	panel=g.sheet
	mirror_setup()
	var col=VBoxContainer.new()
	panel.add_child(col)
	col.position=Vector2(panel.size.x-410,(panel.size.y-515)*.5)
	col.add_theme_constant_override("separation",10)
	var extra=VBoxContainer.new()
	panel.add_child(extra)
	extra.position=Vector2(344,48)
	for k in ["Pijama","Tutú","Capa","Jardinero","Sombrero"]:
		var item=g.button(extra,k,choose.bind(k),"ffdfae")
		item.custom_minimum_size=Vector2(137,54)
		item.add_theme_font_size_override("font_size",18)
		item.icon=g.signs.get_icon(k)
		item.add_theme_constant_override("icon_max_width",38)
	var sport=VBoxContainer.new()
	panel.add_child(sport)
	sport.position=Vector2(55,382)
	for k in ["Malla","Deporte","Abrigo","Pollera","Mochilita"]:
		var row=HBoxContainer.new() if k in ["Malla","Abrigo","Mochilita"] else sport.get_child(-1)
		if row.get_parent()==null:sport.add_child(row)
		var item=g.button(row,k,choose.bind(k),"d8f9f0")
		item.custom_minimum_size=Vector2(128,45)
		item.add_theme_font_size_override("font_size",17)
		item.icon=g.signs.get_icon("Mochila" if k=="Mochilita" else k)
		item.add_theme_constant_override("icon_max_width",28)
	slot_button=g.button(sport.get_child(-1),"Set "+str(group+1),choose.bind("Set"),"ffd585")
	slot_button.custom_minimum_size=Vector2(110,45)
	slot_button.add_theme_font_size_override("font_size",18)
	for keys in [["Vestido","Short"],["Buzo","Original"],["Moño","Botas"],["Lentes","Dibujo"],["Girar","Favorito"],["Guardar","Quitar diseño"],["Cancelar","Listo"]]:
		var row=HBoxContainer.new()
		col.add_child(row)
		for k in keys:
			var b=g.button(row,k,choose.bind(k),"ffdb8c" if k=="Listo" else "fff5f1")
			if k in ["Vestido","Short","Buzo","Original","Moño","Botas","Lentes"]:b.icon=g.vida.icon(k)
			b.custom_minimum_size=Vector2(162,65)
	for i in 2:
		var row=HBoxContainer.new()
		panel.add_child(row)
		row.position=Vector2(80,panel.size.y-188+i*83)
		g.button(row,"Tela" if i==0 else "Borde",pick.bind(i,5))
		for j in colors.size():
			g.button(row," ",pick.bind(i,j),colors[j]).custom_minimum_size=Vector2(74,74)
	preview()

func pick(i,j):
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
			slot_button.text="Set "+str(group+1)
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
			mirror=null
			g.close_panel()
			light.hide()
			for hinge in doors:h.create_tween().tween_property(hinge,"rotation:y",0.,.38)
			g.follow=saved[4]
			g.mora.rotation.y=saved[1]
			closing=true
			g.bow=outfit.bow
			g.style()
			g.save()
			return
	preview()

func tick(dt):
	if not opened and not closing:return
	if opened and is_instance_valid(mirror):
		mirror.rotation.y=g.mora.rotation.y-.56
		mirror.tick(dt,g.time,false)
	mix=move_toward(mix,1 if opened else 0,dt*1.85)
	var v=smoothstep(0,1,mix)
	g.center=saved[0].lerp(place+Vector3(-.44,.645,-.57),v)
	g.yaw=lerp_angle(saved[1],.59,v)
	g.pitch=lerpf(saved[2],.21,v)
	g.radius=lerpf(saved[3],4.94,v)
	if closing and mix==0:closing=false

func mirror_setup():
	var view=SubViewport.new()
	view.size=Vector2i(264,340)
	view.own_world_3d=true
	view.transparent_bg=true
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	panel.add_child(view)
	mirror=preload("res://amiga.gd").new()
	view.add_child(mirror)
	mirror.setup(h,false,Vector3.ZERO)
	for pair in g.vida.faces:
		var match_part=mirror.body.get_node_or_null(g.mora.body.get_path_to(pair[0]))
		if match_part:match_part.mesh=pair[0].mesh
	var lens=Camera3D.new()
	view.add_child(lens)
	lens.position=Vector3(0,.82,3.55)
	lens.fov=31
	lens.current=true
	var lamp=DirectionalLight3D.new()
	view.add_child(lamp)
	lamp.rotation_degrees=Vector3(-25,25,0)
	lamp.light_energy=.92
	var edge=Panel.new()
	panel.add_child(edge)
	edge.position=Vector2(98,51)
	edge.size=Vector2(229,310)
	edge.add_theme_stylebox_override("panel",g.skin("f9d898"))
	var glass=Panel.new()
	edge.add_child(glass)
	glass.position=Vector2(9,9)
	glass.size=Vector2(211,292)
	glass.add_theme_stylebox_override("panel",g.skin("d1f5fd"))
	var photo=TextureRect.new()
	edge.add_child(photo)
	photo.texture=view.get_texture()
	photo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	photo.flip_h=true
	photo.position=Vector2(6,12)
	photo.size=Vector2(217,278)
