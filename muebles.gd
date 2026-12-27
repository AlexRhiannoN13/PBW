extends RefCounted
const LIST=["Butaca","Mesita","Planta","Lámpara","Peluche","Taza","Biblioteca","Banco","Maceta","Velador","Cama","Puf","Tostadora","Silla","Monitor","Canasto","Pesas","Patito","Casita","Bloques","Jarrón","Espejo","Farol","Perchero","Mesada"]
const GROUPS={
	"Cocina":[12,5,20,1,24],"Comedor":[13,1,5,20],"Living":[0,1,2,6,9,14],"Dormitorio":[10,9,11,4,23],
	"Baño":[21,15,8,17],"Lavadero":[15,23,6],"Playroom":[19,4,11,14,6],"Gimnasio":[16,21,7],
	"Jardín":[7,8,22,2,13],"Piscina":[17,7,15,22],"Iluminación":[3,9,22],"Tecnología":[12,14],
	"Juguetes":[4,17,19],"Mascotas":[18,4,15],"Adornos":[2,8,20,21],"Accesorios":[23,21,15]}

const SIZES=[1.36,1.34,.65,.54,.42,.26,1.68,1.9,.58,.39,2.,.98,.81,.91,1.16,.83,1.,.44,1.45,.84,.42,.96,.56,1.4,1.34]
const EQUIPMENT={"Microondas":Vector2(1.34,1.),"Heladera":Vector2(1.51,1.48),"Bacha":Vector2(2.1,1.18),"Tabla":Vector2(2.1,1.18),"Batidora":Vector2(2.1,1.18),"Horno":Vector2(1.36,1.15)}
var equipment=""
var layout={}
var data=[]
var nodes=[]
var undo=[]
var redo=[]
var g
var h
var current=-1
var preview
var draft
var valid=false
var grid=false
var page=0
var bar
var marker
var solo=false
var support=-1
var original_base

func counter(parent,color,finish):
	var home=h
	var base=Node3D.new()
	base.name="Base"
	parent.add_child(base)
	home.box(base,0,.48,0,1.3,.96,.96,color)
	home.box(base,0,.97,0,1.34,.10,1.,["fff0cb","bfdce6","ce9366"][finish])
	for side in [-1,1]:
		home.box(base,.315*side,.49,.48,.59,.81,.035,color)
		home.box(base,.123*side,.55,.51,.055,.23,.045,"fff1ca")
	return base

func base_style():
	return layout.get("base_micro",{"c":-1,"finish":0})

func install(game):
	g=game
	h=g.home
	for k in EQUIPMENT:
		var n=h.items[k]
		var rear=k in ["Heladera","Bacha","Tabla","Batidora"]
		layout[k]=[n.position.x,n.position.z-(9.6 if rear else 0.),n.rotation.y]
	apply_layout(layout)

func apply_layout(saved):
	if not saved is Dictionary:return
	restore_surfaces(saved)
	var style=saved.get("base_micro")
	if style is Dictionary and typeof(style.get("c")) in [TYPE_FLOAT,TYPE_INT] and typeof(style.get("finish")) in [TYPE_FLOAT,TYPE_INT]:
		layout.base_micro={"c":clampi(int(style.c),0,4),"mint":style.get("mint",false)==true,"finish":clampi(int(style.get("finish",0)),0,2)}
	else:layout.erase("base_micro")
	var micro=h.items.Microondas
	var look=base_style()
	if micro.has_node("Base"):micro.get_node("Base").free()
	counter(micro,"85bdb1" if look.get("mint",look.c<0) else g.palette[look.c],look.finish)
	for k in EQUIPMENT:
		var a=saved.get(k)
		if not a is Array or a.size()!=3:continue
		if not a.all(func(x):return typeof(x) in [TYPE_FLOAT,TYPE_INT] and is_finite(x)):continue
		if not Rect2(18.,-12.8,12.,16.).has_point(Vector2(a[0],a[1])):continue
		layout[k]=a.duplicate()
		var n=h.items[k]
		n.position=Vector3(a[0],0,a[1])
		n.rotation.y=a[2]
		for pair in h.blocks:
			if pair[0]==n:pair[1]=EQUIPMENT[k].rotated(a[2]).abs()
		g.city.sections[k]=n.to_global(Vector3(0,.055,EQUIPMENT[k].y*.5+.54))

func fixtures():
	g.close_panel()
	g.vida.panel("Mi cocina")
	g.vida.btn(g.vida.row(3),"Solo microondas",start_fixture.bind("Microondas",true))
	for i in 2:
		var r=g.vida.row(i+1)
		for k in EQUIPMENT.keys().slice(i*3,i*3+3):
			g.vida.btn(r,k,start_fixture.bind(k))
	g.vida.btn(g.vida.row(4),"Volver",toggle.bind(0))

func start_fixture(k,separate=false):
	solo=separate and k=="Microondas"
	support=-1
	g.close_panel()
	g.wake()
	g.free_cam=false
	g.follow=false
	g.center=Vector3(24.,.5,-4.8)
	g.pitch=1.21
	g.yaw=0
	g.radius=20.
	equipment=k
	var source=h.items[k]
	preview=source.duplicate(0)
	h.add_child(preview)
	if solo:
		preview.get_node("Base").hide()
		for player in preview.find_children("*","AudioStreamPlayer3D",true,false):player.stop()
		original_base=source.get_node("Base").duplicate(0)
		h.add_child(original_base)
		original_base.global_transform=source.global_transform
		g.say("Elegí una mesada libre de la cocina")
	source.hide()
	marker=h.box(preview,0,.06,0,EQUIPMENT[k].x+.12,.04,EQUIPMENT[k].y+.12,"93efb4")
	for n in [g.pad,g.actions,g.top,g.tray]:n.hide()
	bar=g.line(g.hud,610)
	for key in ["Girar","Grilla","Cancelar","Listo"]:g.button(bar,key,command.bind(key))
	move(preview.position)

func place_fixture(p):
	p.y=0
	if solo:
		support=-1
		for i in nodes.size():
			if data[i].k!=24 or data[i].get("upper",false):continue
			if p.distance_to(nodes[i].position)>.7:continue
			support=i
			p=nodes[i].position
			p.y=0
			preview.rotation.y=nodes[i].rotation.y
			break
	preview.position=p
	var size=EQUIPMENT[equipment].rotated(preview.rotation.y).abs()
	var footprint=Rect2(Vector2(p.x,p.z)-size*.5,size)
	valid=Rect2(18.13,-12.68,11.74,15.7).encloses(footprint)
	var goal=preview.to_global(Vector3(0,.055,EQUIPMENT[equipment].y*.5+.54))
	if not h.allowed(goal,h.items[equipment],.31):valid=false
	if solo:
		if support<0:valid=false
		elif g.mora.graph.get_id_path(g.mora.near(g.mora.position),g.mora.near(goal)).is_empty():valid=false
	for pair in h.blocks:
		if pair[0]==h.items[equipment] or (solo and support>=0 and pair[0]==nodes[support]):continue
		var q=pair[0].global_position
		if footprint.intersects(Rect2(Vector2(q.x,q.z)-pair[1]*.5,pair[1])):valid=false
	for key in EQUIPMENT:
		if key==equipment:continue
		var q=g.city.sections[key]
		if footprint.grow(.35).has_point(Vector2(q.x,q.z)):valid=false
	for q in [g.mora.position,g.luma.position,Vector3(18.5,0,0),Vector3(24.,0,2.65)]:
		if footprint.grow(.5).has_point(Vector2(q.x,q.z)):valid=false
	marker.material_override=h.paint("65e998" if valid else "ff435f")

func fixture_command(k):
	match k:
		"Girar":
			if solo:g.say("El frente sigue a la mesada");return
			preview.rotate_y(PI/2);move(preview.position);return
		"Grilla":grid=not grid;bar.get_child(1).text="Grilla ✓" if grid else "Grilla";move(preview.position);return
		"Listo":
			if not valid:g.say("Buscá un lugar libre");return
			var old=layout.duplicate(true)
			var next=layout.duplicate(true)
			next[equipment]=[preview.position.x,preview.position.z,preview.rotation.y]
			if solo:
				var prior=base_style()
				var former=old.Microondas
				var destination=data[support]
				next.base_micro={"c":destination.c,"finish":destination.get("finish",0),"mint":destination.get("mint",false)}
				snapshot(old)
				data[support]={"k":24,"x":former[0],"y":0.,"z":former[1],"r":former[2],"c":maxi(0,prior.c),"finish":prior.finish,"mint":prior.get("mint",prior.c<0),"upper":false}
				apply_layout(next)
				finish_fixture()
				return
			apply_layout(next)
			g.mora.rebuild()
			for target in EQUIPMENT:
				var end=g.mora.near(g.city.sections[target])
				if g.mora.graph.get_id_path(g.mora.near(g.mora.position),end).is_empty():
					apply_layout(old)
					g.mora.rebuild()
					g.say("Dejá un pasillo libre")
					return
			snapshot(old)
	finish_fixture()

func finish_fixture():
	if is_instance_valid(original_base):original_base.free()
	solo=false
	support=-1
	h.items[equipment].show()
	equipment=""
	preview.free()
	preview=null
	bar.queue_free()
	for n in [g.pad,g.actions,g.top]:n.show()
	g.autofocus()
	refresh()
	g.save()

func build(d,parent):
	var n=Node3D.new()
	parent.add_child(n)
	var c=g.palette[int(d.c)]
	var k=int(d.k)
	var wood=["b87c60","805142","c9a677"][int(d.get("finish",0))%3]
	var cream="fff0cb"
	match k:
		24:counter(n,"85bdb1" if d.get("mint",false) else c,int(d.get("finish",0)))
		0,7,10:
			var w=[1.34,1.84,1.92][[0,7,10].find(k)]
			var length=1.96 if k==10 else .84
			for a in [-1,1]:
				for b in [-1,1]:h.box(n,w*.39*a,.18,b*.37*length,.11,.36,.11,wood)
			h.box(n,0,.37,0,w,.2,length,wood)
			h.pod(n,0,.51,0,w*1.08,.4,length*1.2,c)
			h.pod(n,0,.86,-length*.43,w*1.1,1.08,.44,c)
			if k==10:h.pod(n,0,.73,-.49,1.25,.32,.6,cream)
			if k==0:
				for a in [-1,1]:h.pod(n,.57*a,.64,0,.29,.55,1.03,c)
				h.pod(n,0,.91,-.15,.59,.54,.24,cream).rotation.z=.36
		1:
			h.pod(n,0,.09,0,.86,.15,.86,wood)
			h.box(n,0,.37,0,.23,.68,.23,wood)
			h.pod(n,0,.72,0,1.45,.19,1.42,c)
			h.pod(n,0,.76,0,1.36,.14,1.36,cream)
		2,8:
			h.pod(n,0,.25,0,.63,.65,.63,c)
			h.pod(n,0,.46,0,.67,.17,.67,cream)
			for i in 7:
				var a=i*TAU/7.
				h.pod(n,.18*cos(a),.81,.18*sin(a),.26,.93,.24,["539e89","81be84"][i%2]).rotation.z=-.5*cos(a)
				if k==8:h.pod(n,.25*cos(a),1.17,.25*sin(a),.24,.24,.24,c)
		3,9:
			var y=1.68 if k==3 else .48
			h.pod(n,0,.08,0,.53,.15,.53,c)
			h.box(n,0,y*.5,0,.07,y,.07,wood)
			h.pod(n,0,y,0,.64,.62,.64,c)
			h.pod(n,0,y-.14,0,.66,.14,.66,cream)
			var l=OmniLight3D.new()
			l.position.y=y-.24
			l.light_color=Color(c)
			l.omni_range=2.6
			n.add_child(l)
		4:
			h.pod(n,0,.24,0,.39,.45,.34,c)
			for a in [-1,1]:
				h.pod(n,.16*a,.63,0,.16,.17,.13,c)
				h.pod(n,.14*a,.11,.11,.19,.2,.17,cream)
			h.pod(n,0,.48,0,.48,.42,.42,c)
			for a in [-1,1]:h.pod(n,.092*a,.52,.19,.045,.05,.06,"462743")
			h.pod(n,0,.43,.19,.16,.12,.09,cream)
		5:
			h.box(n,0,.14,0,.25,.28,.25,c)
			h.pod(n,0,.28,0,.25,.03,.25,"805447")
			h.pod(n,.14,.14,0,.15,.13,.058,c)
		6:
			h.box(n,0,1,0,1.62,2,.54,c)
			for i in 3:
				h.box(n,0,.23+i*.62,.28,1.69,.09,.4,cream)
				for j in 7:h.box(n,-.61+j*.2,.49+i*.62,.31,.17,.44-j%3*.05,.25,g.palette[(j+i)%5])
		11:
			h.pod(n,0,.32,0,1.06,.67,1,c)
			h.pod(n,0,.54,0,.94,.33,.92,cream)
		12:
			h.box(n,0,.22,0,.78,.43,.52,c)
			for s in [-1,1]:
				h.box(n,0,.443,.115*s,.56,.024,.086,wood)
				h.pod(n,0,.48,.115*s,.51,.28,.077,"f2b760")
			h.pod(n,.29,.21,.28,.11,.11,.04,cream)
		13:
			for s in [-1,1]:
				for t in [-1,1]:h.box(n,.31*s,.33,.31*t,.09,.66,.09,wood)
			h.pod(n,0,.68,0,.91,.19,.91,c)
			h.pod(n,0,1.04,-.36,.84,.77,.14,c)
		14:
			h.box(n,0,.35,0,.093,.7,.12,wood)
			h.pod(n,0,.08,0,.58,.12,.38,wood)
			h.box(n,0,.73,0,1.15,.72,.12,c)
			h.box(n,0,.73,.07,1.03,.61,.03,"454364")
			for i in 4:h.pod(n,i*.24-.36,.73,.11,.14,.14,.04,g.palette[i])
		15:
			for i in 5:h.pod(n,0,.1+i*.13,0,.76+i*.02,.17,.71+i*.02,wood if i%2 else c)
			for j in 3:h.pod(n,.19*j-.19,.72,0,.29,.29,.59,g.palette[j])
		16:
			for j in [-1,1]:
				h.box(n,0,.18,j*.24,.69,.12,.12,wood)
				for t in [-1,1]:h.pod(n,.34*t,.18,.24*j,.26,.36,.36,c)
		17:
			h.pod(n,0,.14,0,.45,.26,.43,c)
			h.pod(n,0,.32,.102,.29,.28,.32,"ffda57")
			h.pod(n,0,.28,.27,.23,.09,.15,"ff8245")
			for s in [-1,1]:h.pod(n,.089*s,.35,.225,.046,.047,.036,"391e39")
		18:
			h.box(n,0,.49,0,1.29,.97,1.15,wood)
			for t in [-1,1]:h.box(n,.37*t,1.09,0,.93,.15,1.32,c).rotation.z=-t*.59
			h.pod(n,0,.36,.58,.75,.86,.05,"42293b")
			h.pod(n,0,.13,.52,.94,.22,.35,cream)
		19:
			for i in 3:
				var p=Vector3(0,.21 if i else .63,0)
				p.x=[0.,-.21,.21][i]
				h.box(n,p.x,p.y,0,.405,.41,.41,c if i==0 else g.palette[i])
				h.pod(n,p.x,p.y,.211,.22,.22,.04,cream)
		20:
			h.pod(n,0,.24,0,.42,.5,.41,c)
			for i in 3:
				h.box(n,.116*(i-1),.57,0,.023,.57,.024,"578559")
				h.pod(n,.116*(i-1),.84-.07*abs(i-1),0,.17,.17,.18,g.palette[i])
		21:
			h.pod(n,0,.89,0,.97,1.8,.27,c)
			h.pod(n,0,.91,.05,.86,1.63,.26,"a1e0ef")
			h.pod(n,0,.08,0,.8,.15,.48,wood)
		22:
			h.box(n,0,.76,0,.11,1.53,.11,wood)
			h.pod(n,0,1.56,0,.49,.61,.49,"ffdf8b")
			h.pod(n,0,1.82,0,.58,.23,.58,c)
		23:
			for s in [-1,1]:h.box(n,.61*s,.92,0,.09,1.84,.12,wood)
			h.box(n,0,1.77,0,1.36,.087,.09,wood)
			for i in 5:h.pod(n,(i-2)*.21,1.19,0,.23,1.08,.5,c if i%2 else g.palette[i])
	if d.get("finish",0)!=0:
		for part in n.get_children():
			if part is MeshInstance3D:
				var material=part.material_override.duplicate()
				material.roughness=.21 if int(d.finish)==1 else .96
				material.metallic=.33 if int(d.finish)==1 else 0.
				part.material_override=material
	n.position=Vector3(d.x,d.y,d.z)
	n.rotation.y=d.r
	return n
func snapshot(previous=layout):
	undo.append([data.duplicate(true),previous.duplicate(true)])
	if undo.size()>24:undo.pop_front()
	redo.clear()
func refresh():
	for n in nodes:
		h.blocks=h.blocks.filter(func(b):return b[0]!=n)
		n.free()
	nodes.clear()
	for d in data:
		var n=build(d,g.house.loft if d.get("upper",false) else h)
		nodes.append(n)
		var w=SIZES[int(d.k)]
		if w>.5 and not d.get("upper",false):h.blocks.append([n,Vector2(w,1. if d.k==24 else (w if int(d.k) not in [6,7] else .84)).rotated(d.r).abs()])
	g.house.update_navigation()
	for a in [g.mora,g.luma]:
		a.path.clear()
		a.rebuild()
	g.busy=""
func history(back):
	var src=undo if back else redo
	if src.is_empty():return
	(redo if back else undo).append([data.duplicate(true),layout.duplicate(true)])
	var saved=src.pop_back()
	data=saved[0]
	apply_layout(saved[1])
	refresh()
	g.save()
func catalog():
	g.modal("39264294")
	var y=g.hud.size.y*.5-326
	var row
	for j in 4:
		row=g.line(g.sheet,y+j*81)
		for i in range(j*4,j*4+4):
			var tab=g.button(row,GROUPS.keys()[i],toggle.bind(i),"ffce79" if page==i else "f4e4fd")
			tab.text=GROUPS.keys()[i]
			tab.custom_minimum_size=Vector2(212,64)
			tab.add_theme_font_size_override("font_size",21)
	row=g.line(g.sheet,y+334)
	for i in GROUPS.values()[page]:
		var b=g.button(row,"",begin.bind(i),"fff4db")
		b.custom_minimum_size=Vector2(176,202)
		var vp=SubViewport.new()
		vp.size=Vector2i(168,156)
		vp.own_world_3d=true
		vp.transparent_bg=true
		vp.render_target_update_mode=SubViewport.UPDATE_ONCE
		b.add_child(vp)
		build({"k":i,"x":0,"y":0,"z":0,"c":i%5,"r":0},vp)
		var light=DirectionalLight3D.new()
		vp.add_child(light)
		light.rotation_degrees=Vector3(-43,30,0)
		light.light_energy=1.65
		var cam=Camera3D.new()
		vp.add_child(cam)
		var elevation=[.68,.4,.6,1.,.35,.15,1.,.67,.67,.4,.6,.35,.31,.69,.54,.43,.23,.23,.74,.4,.47,.89,.95,.93,.51][i]
		cam.position=Vector3(2.,1.46,4.)
		cam.look_at(Vector3.UP*elevation)
		cam.projection=Camera3D.PROJECTION_ORTHOGONAL
		cam.size=maxf(SIZES[i]*1.45,elevation*2.55)
		var img=TextureRect.new()
		b.add_child(img)
		img.mouse_filter=Control.MOUSE_FILTER_IGNORE
		img.texture=vp.get_texture()
		img.position=Vector2(4,4)
		img.size=vp.size
		var label=Label.new()
		b.add_child(label)
		label.text=LIST[i]
		label.position=Vector2(0,157)
		label.size=Vector2(176,36)
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size",23)
		label.add_theme_color_override("font_color",Color("583457"))
	row=g.line(g.sheet,y+560)
	g.button(row,"Alfombra",rug)
	g.button(row,"Casa",design,"f9c5cf")
	if not g.house.upper:g.button(row,"Mover cocina",fixtures,"99e0cc")
	for k in ["Deshacer","Rehacer","Listo"]:g.button(row,k,finish_menu.bind(k))
func finish_menu(k):
	if k!="Listo":history(k=="Deshacer")
	g.close_panel()
func toggle(i):
	g.close_panel()
	page=i
	catalog()
func rug():
	g.close_panel()
	g.act("Alfombra")
func begin(i,index=-1):
	g.close_panel()
	g.tray.hide()
	current=index
	var p=g.mora.position+Vector3(1.3,0,.5)
	draft=data[index].duplicate(true) if index>=0 else {"k":i,"x":p.x,"y":0.,"z":p.z,"r":0.,"c":i%5}
	draft.upper=g.house.upper
	if index>=0:nodes[index].hide()
	g.actions.hide()
	g.top.hide()
	g.pad.hide()
	bar=g.line(g.hud,610)
	for k in ["Color","Girar","Grilla","Copiar","Quitar","Acabado","Cancelar","Listo"]:
		if index<0 and k in ["Copiar","Quitar"]:continue
		g.button(bar,k,command.bind(k),"abebcb" if k=="Listo" else "fff2dd")
	remake()
func remake():
	if is_instance_valid(preview):preview.free()
	preview=build(draft,g.house.loft if g.house.upper else h)
	var w=SIZES[int(draft.k)]
	marker=h.pod(preview,0,.03,0,w+.26,.045,w+.26,"88f4bf")
	move(preview.position)
func move(p):
	if grid:p=p.snapped(Vector3(.5,1,.5))
	if equipment!="":place_fixture(p);return
	p.y=.01
	var w=SIZES[int(draft.k)]
	var skip=nodes[current] if current>=0 else null
	valid=h.allowed(p,skip,w*.5) and p.distance_to(g.mora.position)>w*.5+.29 and p.distance_to(g.luma.position)>w*.5+.23
	if g.house.upper:
		var footprint=Rect2(p.x-w*.5,p.z-w*.5,w,w)
		valid=Rect2(-17.4,-12.39,46.75,15.17).encloses(footprint)
		for r in g.house.solids:
			if r.intersects(footprint):valid=false
		for goal in g.house.goals.values()+[g.mora.position]:
			if footprint.grow(.48).has_point(Vector2(goal.x,goal.z)):valid=false
		if abs(p.x-6.)<1. and abs(p.z)<1.8:valid=false
		if abs(p.x-9.6)<1.4 and p.z>1.6:valid=false
	if w<.5:
		for j in nodes.size():
			var n=nodes[j]
			if n!=skip and data[j].get("upper",false)==g.house.upper and int(data[j].k) in [1,10] and p.distance_to(n.position)<.56:
				p.y=.83 if data[j].k==1 else .71
				valid=true
	for j in nodes.size():
		if j==current or data[j].get("upper",false)!=g.house.upper:continue
		if p.distance_to(nodes[j].position)<.27:valid=false
		if g.house.upper and abs(p.y-nodes[j].position.y)<.5:
			var margin=(w+SIZES[int(data[j].k)])*.5
			if abs(p.x-data[j].x)<margin and abs(p.z-data[j].z)<margin:valid=false
	if abs(p.x-1)<3.75+w*.5 and abs(p.z-8)<2.77+w*.5:valid=false
	for door in g.world.doors:
		var delta=p-door[0].global_position
		if not g.house.upper and abs(delta.z)<1.05+w*.5 and abs(delta.x)<.86+w*.5:valid=false
	if abs(p.z)<.95 and abs(wrapf(p.x,-6.,6.))>4.9:valid=false
	if int(draft.k)==24:
		var approach=p+Vector3(0,0,1.04).rotated(Vector3.UP,draft.r)
		valid=valid and h.allowed(approach,skip,.31) and not g.house.upper and Rect2(18.75,-12.09,10.5,14.5).has_point(Vector2(p.x,p.z))
		for key in EQUIPMENT:
			var dest=g.city.sections[key]
			if abs(dest.x-p.x)<1. and abs(dest.z-p.z)<1.:valid=false
	marker.material_override=h.paint("65e998" if valid else "ff435f")
	preview.position=p
	draft.x=p.x
	draft.y=p.y
	draft.z=p.z
func on_support(old,d):
	if old.get("upper",false)!=d.get("upper",false):return false
	if int(old.k) not in [1,10] or d.y<.5 or SIZES[int(d.k)]>=.5:return false
	return Vector2(d.x-old.x,d.z-old.z).length()<=.57

func accessible():
	var width=SIZES[int(draft.k)]
	if width<=.5:return true
	if g.house.upper:
		var previous=data.duplicate()
		if current>=0:data[current]=draft
		else:data.append(draft)
		g.house.update_navigation()
		var graph=g.house.graph
		var start=Vector2i(roundi(g.mora.position.x*5),roundi(g.mora.position.z*5))
		var clear=true
		for p in g.house.goals.values():
			if graph.get_id_path(start,Vector2i(roundi(p.x*5),roundi(p.z*5))).is_empty():
				clear=false
				break
		data=previous
		g.house.update_navigation()
		return clear
	var original=h.blocks
	var skip=nodes[current] if current>=0 else null
	h.blocks=original.filter(func(pair):return pair[0]!=skip)
	var depth=1. if draft.k==24 else (.84 if draft.k in [6,7] else width)
	h.blocks.append([preview,Vector2(width,depth).rotated(draft.r).abs()])
	var points=[g.house.FOOT,Vector3(-3.65,.055,-5.4)]
	for k in EQUIPMENT.keys()+["Lavadora","Tendedero"]:points.append(g.city.sections[k])
	if draft.k==24:points.append(preview.to_global(Vector3(0,.055,1.04)))
	for i in nodes.size():
		if i!=current and data[i].k==24:points.append(nodes[i].to_global(Vector3(0,.055,1.04)))
	var clear=true
	for actor in [g.mora,g.luma]:
		actor.rebuild()
		var start=actor.near(actor.position)
		for p in points:
			var end=actor.near(p)
			if (Vector2(end)*.2).distance_to(Vector2(p.x,p.z))>.43 or actor.graph.get_id_path(start,end).is_empty():
				clear=false
				break
	h.blocks=original
	for actor in [g.mora,g.luma]:actor.rebuild()
	return clear

func command(k):
	if equipment!="":fixture_command(k);return
	match k:
		"Acabado":draft.finish=(int(draft.get("finish",0))+1)%3;remake();return
		"Color":draft.erase("mint");draft.c=(int(draft.c)+1)%5;remake();return
		"Girar":draft.r=wrapf(draft.r+PI/2,0,TAU);remake();return
		"Grilla":grid=not grid;bar.get_child(2).text="Grilla ✓" if grid else "Grilla";move(preview.position);return
		"Copiar":
			nodes[current].show()
			current=-1
			bar.get_child(3).hide()
			bar.get_child(4).hide()
			move(preview.position+Vector3(1.6,0,0))
			return
		"Listo":
			if not valid:return
			if not accessible():
				g.say("Dejá un pasillo libre")
				return
			snapshot()
			if current>=0:
				shift_top(data[current],draft)
				data[current]=draft
			else:data.append(draft)
		"Quitar":
			for d in data:
				if on_support(data[current],d):
					g.say("Primero levantá lo que está encima")
					return
			snapshot()
			data.remove_at(current)
	preview.free()
	preview=null
	bar.queue_free()
	g.actions.show()
	g.top.show()
	g.pad.show()
	refresh()
	g.save()
func pick(p):
	var ray=g.cam.project_ray_origin(p)
	var dir=g.cam.project_ray_normal(p)
	var best=INF
	var result=-1
	for i in nodes.size():
		if data[i].get("upper",false)!=g.house.upper:continue
		for child in nodes[i].find_children("*","MeshInstance3D",true,false):
			if child is MeshInstance3D and child.layers!=0 and child.is_visible_in_tree() and g.sight.solid(child):
				var inv=child.global_transform.affine_inverse()
				var hit=child.get_aabb().intersects_ray(inv*ray,inv.basis*dir)
				if hit!=null:
					var d=ray.distance_to(child.global_transform*hit)
					if d<best:best=d;result=i
	return result

func shift_top(old,next):
	if int(old.k) not in [1,10]:return
	for d in data:
		if not on_support(old,d):continue
		var offset=Vector2(d.x-old.x,d.z-old.z)
		offset=offset.rotated(old.r-next.r)
		d.x=next.x+offset.x
		d.z=next.z+offset.y
		d.r+=next.r-old.r

const PATTERNS=["Pintura","Madera","Ladrillo","Azulejo"]
const TINTS=["f7bbbc","98d8c5","ffd89d","a1c9ea","be99d7","d37b67","fff1dd"]
var textures={}
var samples={}
var surface="Pared"
var pattern=0
var swatch=0
func sample(kind,tint):
	var key=kind*10+tint
	if samples.has(key):return samples[key]
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(TINTS[tint])
	mat.roughness=[.77,.58,.89,.22][kind]
	if kind!=0:
		if not textures.has(kind):
			var img=Image.create(128,128,false,Image.FORMAT_RGB8)
			for y in 128:
				for x in 128:
					var shade=1.
					match kind:
						1:
							var grain=sin(.69*y+.57*sin(x*TAU/128.)+sin(.19*y))
							shade=.91+.064*grain if y%32>1 else .69
						2:
							var column=(x+32*(floori(y/32.)%2))%64
							if column>=3 and y%32>=3:shade=.78+.1*sin(y*.31+column*.04)
						3:shade=.68 if x%64<2 or y%64<2 else .96
					img.set_pixel(x,y,Color(shade,shade,shade))
			img.generate_mipmaps()
			textures[kind]=ImageTexture.create_from_image(img)
		mat.albedo_texture=textures[kind]
		mat.uv1_triplanar=true
		mat.uv1_world_triplanar=true
		mat.uv1_scale=Vector3.ONE*.57
	samples[key]=mat
	return mat

func paint_surface(key,choice):
	var mat=null
	if choice is Array and choice.size()==2 and choice.all(func(n):return n is int or n is float):
		mat=sample(clampi(int(choice[0]),0,3),clampi(int(choice[1]),0,6))
	for pair in h.finishes[key]:pair[0].material_override=mat if mat else pair[1]

func restore_surfaces(saved):
	var styles=saved.get("acabados",{})
	if not styles is Dictionary:return
	layout.acabados=styles.duplicate(true)
	for key in h.finishes:paint_surface(key,styles.get(key))

func preview_style(kind,color):
	pattern=kind
	swatch=color
	paint_surface(surface,[pattern,swatch])
	design(surface,false)

func save_style(original):
	snapshot()
	if not layout.has("acabados"):layout.acabados={}
	if original:layout.acabados.erase(surface)
	else:layout.acabados[surface]=[pattern,swatch]
	end_style()

func end_style():
	paint_surface(surface,layout.get("acabados",{}).get(surface))
	g.close_panel()
	g.save()

func design(key="Pared",reset=true):
	if reset:
		paint_surface(surface,layout.get("acabados",{}).get(surface))
		surface=key
		var initial=layout.get("acabados",{}).get(key,[0,0])
		if initial is Array and initial.size()==2:
			pattern=clampi(int(initial[0]),0,3)
			swatch=clampi(int(initial[1]),0,6)
		paint_surface(surface,[pattern,swatch])
	g.close_panel()
	g.modal("34263c15")
	var row=g.line(g.sheet,16)
	for target in ["Pared","Piso","Techo","Fachada","Puerta","Ventana"]:
		g.vida.btn(row,target,design.bind(target),"ffdf89" if surface==target else "fff2de")
	row=g.line(g.sheet,g.hud.size.y-259)
	for i in PATTERNS.size():
		g.vida.btn(row,PATTERNS[i],preview_style.bind(i,swatch),"ace9ca" if i==pattern else "fff2de")
	row=g.line(g.sheet,g.hud.size.y-175)
	for i in TINTS.size():
		var b=g.vida.btn(row,"✓" if swatch==i else " ",preview_style.bind(pattern,i),TINTS[i])
		b.custom_minimum_size=Vector2(86,72)
	row=g.line(g.sheet,g.hud.size.y-89)
	g.vida.btn(row,"Cancelar",end_style)
	g.vida.btn(row,"Original",save_style.bind(true))
	g.vida.btn(row,"Guardar",save_style.bind(false),"9ae5be")
