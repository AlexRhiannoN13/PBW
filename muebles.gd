extends RefCounted
const LIST=["Butaca","Mesita","Planta","Lámpara","Peluche","Taza","Biblioteca","Banco","Maceta","Velador","Cama","Puf"]
const SIZES=[1.36,1.34,.65,.54,.42,.26,1.68,1.9,.58,.39,2.,.98]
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
func install(game):
	g=game
	h=g.home
func build(d,parent):
	var n=Node3D.new()
	parent.add_child(n)
	var c=g.palette[int(d.c)]
	var k=int(d.k)
	var wood="b87c60"
	var cream="fff0cb"
	match k:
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
	n.position=Vector3(d.x,d.y,d.z)
	n.rotation.y=d.r
	return n
func snapshot():
	undo.append(data.duplicate(true))
	if undo.size()>24:undo.pop_front()
	redo.clear()
func refresh():
	g.sight.dirty=true
	for n in nodes:
		h.blocks=h.blocks.filter(func(b):return b[0]!=n)
		n.free()
	nodes.clear()
	for d in data:
		var n=build(d,h)
		nodes.append(n)
		var w=SIZES[int(d.k)]
		if w>.5:h.blocks.append([n,Vector2(w,w if int(d.k) not in [6,7] else .84).rotated(d.r).abs()])
	for a in [g.mora,g.luma]:
		a.path.clear()
		a.rebuild()
	g.busy=""
func history(back):
	var src=undo if back else redo
	if src.is_empty():return
	(redo if back else undo).append(data.duplicate(true))
	data=src.pop_back()
	refresh()
	g.save()
func catalog():
	g.modal("39264294")
	var row=g.line(g.sheet,114)
	g.button(row,"Muebles",toggle.bind(0),"ffd887" if page==0 else "fff4de")
	g.button(row,"Más cosas",toggle.bind(1),"ffd887" if page==1 else "fff4de")
	g.button(row,"Alfombra",rug)
	g.button(row,"Cancelar",g.close_panel)
	row=g.line(g.sheet,230)
	for i in range(page*6,page*6+6):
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
		var y=[.68,.4,.6,1.,.35,.15,1.,.67,.67,.4,.6,.35][i]
		cam.position=Vector3(2.,1.46,4.)
		cam.look_at(Vector3.UP*y)
		cam.projection=Camera3D.PROJECTION_ORTHOGONAL
		cam.size=maxf(SIZES[i]*1.45,y*2.55)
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
	row=g.line(g.sheet,471)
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
	if index>=0:nodes[index].hide()
	g.actions.hide()
	g.top.hide()
	g.pad.hide()
	bar=g.line(g.hud,610)
	for k in ["Color","Girar","Grilla","Copiar","Quitar","Cancelar","Listo"]:
		if index<0 and k in ["Copiar","Quitar"]:continue
		g.button(bar,k,command.bind(k),"abebcb" if k=="Listo" else "fff2dd")
	remake()
func remake():
	if is_instance_valid(preview):preview.free()
	preview=build(draft,h)
	var w=SIZES[int(draft.k)]
	marker=h.pod(preview,0,.03,0,w+.26,.045,w+.26,"88f4bf")
	move(preview.position)
func move(p):
	if grid:p=p.snapped(Vector3(.5,1,.5))
	p.y=.01
	var w=SIZES[int(draft.k)]
	var skip=nodes[current] if current>=0 else null
	valid=h.allowed(p,skip,w*.5) and p.distance_to(g.mora.position)>w*.5+.29 and p.distance_to(g.luma.position)>w*.5+.23
	if w<.5:
		for j in nodes.size():
			var n=nodes[j]
			if n!=skip and int(data[j].k) in [1,10] and p.distance_to(n.position)<.56:
				p.y=.83 if data[j].k==1 else .71
				valid=true
	for j in nodes.size():
		if j!=current and p.distance_to(nodes[j].position)<.27:valid=false
	if abs(p.z-3.2)<1.1 and abs(wrapf(p.x,-4.8,4.8))<1.15:valid=false
	if abs(p.z)<.95 and abs(wrapf(p.x,-4.8,4.8))>3.7:valid=false
	marker.material_override=h.paint("65e998" if valid else "ff435f")
	preview.position=p
	draft.x=p.x
	draft.y=p.y
	draft.z=p.z
func command(k):
	match k:
		"Color":draft.c=(int(draft.c)+1)%5;remake();return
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
			snapshot()
			if current>=0:
				shift_top(data[current],draft)
				data[current]=draft
			else:data.append(draft)
		"Quitar":snapshot();data.remove_at(current)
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
		for child in nodes[i].get_children():
			if child is MeshInstance3D and child.layers!=0 and child.is_visible_in_tree():
				var inv=child.global_transform.affine_inverse()
				var hit=child.get_aabb().intersects_ray(inv*ray,inv.basis*dir)
				if hit!=null:
					var d=ray.distance_to(child.global_transform*hit)
					if d<best:best=d;result=i
	return result

func shift_top(old,next):
	if int(old.k) not in [1,10]:return
	for d in data:
		if d.y<.5 or SIZES[int(d.k)]>=.5:continue
		var offset=Vector2(d.x-old.x,d.z-old.z)
		if offset.length()>.57:continue
		offset=offset.rotated(old.r-next.r)
		d.x=next.x+offset.x
		d.z=next.z+offset.y
		d.r+=next.r-old.r
