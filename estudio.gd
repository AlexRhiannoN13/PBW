extends RefCounted
var prefix="obra_"
var image
var tex
var previous=[]
var redo=[]
var tool="Pincel"
var ink=Color("8544b7")
var width=8
var symmetry=false
var last=Vector2i(-1,-1)
var ids=[]
var current=""
var dirty=false
var paper
var label
var g
var serial=0

func init(parent):
	g=parent
	if parent.store.slot:prefix="perfil%d_"%parent.store.slot
	var dir=DirAccess.open("user://")
	for f in dir.get_files():
		if f.begins_with(prefix) and f.ends_with(".png"):ids.append(f)
	ids.sort()
	if not parent.store.slot and FileAccess.file_exists("user://arte.png"):ids.push_front("arte.png")
	if not ids.is_empty():open_art(ids.back())
	if not image:blank()

func setup(im):
	image=im
	image.convert(Image.FORMAT_RGBA8)
	if image.get_size()!=Vector2i(1280,800):
		var size=Vector2(image.get_size())
		var factor=minf(1280./size.x,800./size.y)
		var scaled=Vector2i((size*factor).round())
		image.resize(maxi(1,scaled.x),maxi(1,scaled.y))
		var page=Image.create(1280,800,false,Image.FORMAT_RGBA8)
		page.fill(Color("fff7e8"))
		page.blit_rect(image,Rect2i(Vector2i.ZERO,image.get_size()),(page.get_size()-image.get_size())/2)
		image=page
	if tex==null:tex=ImageTexture.create_from_image(image)
	else:tex.update(image)
	previous.clear()
	redo.clear()
	dirty=false

func blank():
	commit()
	current=""
	var im=Image.create(1280,800,false,Image.FORMAT_RGBA8)
	im.fill(Color("fff7e8"))
	setup(im)

func open_art(file):
	if not file in ids:return
	var im=Image.load_from_file("user://"+file)
	if im and not im.is_empty():
		commit()
		current=file
		setup(im)

func commit():
	if not dirty:return true
	serial+=1
	var id=prefix+"%016d_%03d.png"%[int(Time.get_unix_time_from_system()*1000000),serial]
	var dir=DirAccess.open("user://")
	if image.save_png("user://pendiente.png")!=OK or dir.rename("pendiente.png",id)!=OK:
		g.say("Falta espacio para guardar")
		return false
	ids.append(id)
	current=id
	dirty=false
	return true

func face(parent,w,h,at):
	var pane=MeshInstance3D.new()
	var quad=QuadMesh.new()
	quad.size=Vector2(minf(w,h*1.6),minf(h,w/1.6))
	pane.mesh=quad
	pane.position=at
	var m=StandardMaterial3D.new()
	m.albedo_texture=tex
	# Recibe la luz del cuarto: de noche una hoja blanca no puede brillar sola.
	m.roughness=1.
	pane.material_override=m
	parent.add_child(pane)
	return pane

func snapshot(stack):
	stack.append(image.duplicate())
	if stack.size()>9:stack.pop_front()

func undo(back=true):
	var src=previous if back else redo
	if src.is_empty():return
	snapshot(redo if back else previous)
	image=src.pop_back()
	dirty=true
	tex.update(image)

func disc(p,r,c):
	for y in range(-r,r+1):
		if p.y+y<0 or p.y+y>=800:continue
		var half=int(sqrt(r*r-y*y))
		var left=maxi(0,p.x-half)
		var right=mini(1279,p.x+half)
		if right>=left:image.fill_rect(Rect2i(left,p.y+y,right-left+1,1),c)

func dot(p):
	if tool=="Flor":
		for j in 6:disc(p+Vector2i(Vector2.from_angle(j*PI/3)*35),23,ink)
		disc(p,20,Color("ffbf35"))
	elif tool=="Corazón":
		for j in 120:
			var a=TAU*j/120
			disc(p+Vector2i(43*pow(sin(a),3),-2.7*(13*cos(a)-5*cos(2*a)-2*cos(3*a)-cos(4*a))),7,ink)
	else:disc(p,width,Color("fff7e8") if tool=="Goma" else ink)

func stroke(p,first):
	paint_time=.52
	var uv=(p-paper.global_position)/paper.size
	var pt=Vector2i(clampi(int(uv.x*1280),0,1279),clampi(int(uv.y*800),0,799))
	if first:
		snapshot(previous)
		redo.clear()
		last=pt
	elif tool in ["Flor","Corazón"]:return
	var n=maxi(1,ceili(Vector2(pt-last).length()/maxf(1,width*.5)))
	for i in range(1,n+1):
		var q=Vector2i(Vector2(last).lerp(Vector2(pt),float(i)/n))
		dot(q)
		if symmetry:dot(Vector2i(1279-q.x,q.y))
	last=pt
	dirty=true
	tex.update(image)

func command(k):
	match k:
		"Guardar","Colgar":
			if not commit():return
			if k=="Colgar":hang(current)
			g.save()
			label.text="¡Cuadro en el playroom!" if k=="Colgar" and painting!="" else "Guardá un dibujo" if current=="" else "¡Guardado!"
			return
		"Deshacer":undo()
		"Rehacer":undo(false)
		"Espejo":symmetry=not symmetry
		"Grosor":width=3 if width==19 else (8 if width==3 else 19)
		"Nueva":blank()
		"Galería":
			commit()
			if not ids.is_empty():open_art(ids[(ids.find(current)+1)%ids.size()])
		"Listo","Estampar":
			if not commit():return
			g.close_panel()
			g.save()
			if k=="Estampar":
				if g.rooms.room!="Dormitorio":g.rooms.switch_to("Dormitorio")
				g.look.enter()
				g.look.draft.printed=true
				g.look.preview()
			return
		_:tool=k
	label.text=tool+"   •   "+str(width)+("   + espejo" if symmetry else "")+"   •   "+str(ids.find(current)+1)+" / "+str(ids.size())

var tools=[]
var panel
var scene_rect=Rect2()
var paint_time=0.
var brush
var brush_tip
var painting=""
var frame
var framed_art

func active():
	return is_instance_valid(paper) and paper.get_parent()==g.sheet and g.sheet!=null

func hang(file):
	if not file in ids:return
	var saved=Image.load_from_file("user://"+file)
	if not saved or saved.is_empty():return
	if not is_instance_valid(frame):
		frame=Node3D.new()
		g.house.loft.add_child(frame)
		frame.position=Vector3(1.94,1.95,-12.54)
		g.home.box(frame,0,0,0,1.54,1.05,.09,"ae6044")
		g.home.box(frame,0,0,.05,1.43,.94,.04,"fff5d8")
		framed_art=face(frame,1.32,.83,Vector3(0,0,.08))
	painting=file
	framed_art.material_override.albedo_texture=ImageTexture.create_from_image(saved)

func layout():
	if not active():return
	var size=g.sheet.size
	var tall=size.y>size.x
	var area=Vector2(size.x,minf(size.y*.56,size.x*1.055)) if tall else Vector2(size.x*.58,size.y)
	panel.size=area
	scene_rect=Rect2(Vector2(0,area.y),Vector2(size.x,size.y-area.y)) if tall else Rect2(Vector2(area.x,0),Vector2(size.x-area.x,size.y))
	var cell=minf((area.x-32)/8.,area.y*.119)
	var width_px=minf(area.x-36,(area.y-3*cell-68)*1.6)
	paper.size=Vector2(width_px,width_px/1.6)
	paper.position=Vector2((area.x-width_px)*.5,cell+18)
	for i in tools.size():
		var row=0 if i<8 else 1+int((i-8)/7.)
		var col=i if row==0 else (i-8)%7
		var count=8 if row==0 else 7
		var b=tools[i]
		b.custom_minimum_size=Vector2.ONE*(cell-9)
		b.size=b.custom_minimum_size
		b.position=Vector2((area.x-count*cell)*.5+col*cell+4,10 if row==0 else paper.position.y+paper.size.y+12+(row-1)*cell)
		b.add_theme_constant_override("icon_max_width",int(cell*.7))
	label.size=Vector2(area.x,36)
	label.position=Vector2(0,paper.position.y+paper.size.y+2*cell+11)

func show_panel():
	g.modal("00000000")
	panel=Panel.new()
	panel.add_theme_stylebox_override("panel",g.skin("ffe5d9"))
	g.sheet.add_child(panel)
	paper=TextureRect.new()
	g.sheet.add_child(paper)
	paper.texture=tex
	paper.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	paper.gui_input.connect(mouse)
	tools.clear()
	for c in ["852ebe","ec447c","f47e35","ffcc35","51c58b","317fb5","522f41","ffffff"]:
		tools.append(g.button(g.sheet,"",select.bind(c),c))
	for k in ["Pincel","Goma","Grosor","Flor","Corazón","Espejo","Nueva","Deshacer","Rehacer","Galería","Estampar","Colgar","Guardar","Listo"]:
		var btn=g.button(g.sheet,"",command.bind(k),"aeedd8" if k=="Listo" else "fffcf5")
		btn.icon=g.signs.get_icon({"Pincel":"Pintar","Corazón":"Acariciar","Estampar":"Ropa"}.get(k,k))
		btn.expand_icon=true
		btn.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		btn.tooltip_text=k
		tools.append(btn)
	for b in tools:
		for mode in ["normal","hover","pressed","focus"]:
			var box=b.get_theme_stylebox(mode)
			box.content_margin_left=5
			box.content_margin_right=5
	label=Label.new()
	g.sheet.add_child(label)
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color",Color("51365e"))
	label.add_theme_font_size_override("font_size",27)
	g.sheet.resized.connect(layout)
	layout()
	command("Pincel")
	if g.house.upper:
		g.mora.rotation.y=PI
		brush=Node3D.new()
		g.mora.limbs[0].add_child(brush)
		brush.position=Vector3(0,-.43,0)
		g.home.box(brush,0,-.18,0,.046,.48,.046,"f6b84a")
		brush_tip=g.home.pod(brush,0,-.46,0,.083,.15,.083,"7c4674")

func finish():
	if is_instance_valid(brush):brush.queue_free()
	brush=null
	tools.clear()
	paint_time=0.

func paint_view(dt):
	var actor=g.mora
	paint_time=maxf(0.,paint_time-dt)
	var lift=clampf(paint_time*4.,0.,1.)
	if g.house.upper:
		actor.rotation.y=PI
		actor.limbs[0].rotation.x=-1.36-lift*(.55+.26*sin(g.time*13))
		actor.limbs[0].rotation.z=-.17+.26*lift*sin(g.time*8)
		if is_instance_valid(brush):
			var uv=Vector2(last)/Vector2(1280,800)-Vector2(.5,.5)
			var target=g.house.stations.Caballete.to_global(Vector3(uv.x*1.46,1.42-uv.y*.91,.17))
			target=brush.global_position.lerp(target,lift)+Vector3.UP*.24*(1.-lift)
			brush.look_at(target,Vector3.RIGHT if absf(brush.global_position.direction_to(target).y)>.99 else Vector3.UP)
			brush.rotate_object_local(Vector3.RIGHT,PI*.5)
			brush.scale.y=maxf(.5,brush.global_position.distance_to(target)/.51)
			brush_tip.material_override=g.home.paint(ink.to_html(false))
		actor.head.rotation.z=.09*sin(g.time*4)
	var aim=actor.position+Vector3(0,1.,-.5)
	var span=minf(scene_rect.size.x/3.6,scene_rect.size.y/2.9)
	var distance=g.sheet.size.y/(2.*span*tan(deg_to_rad(g.cam.fov*.5)))
	g.cam.position=aim+Vector3(1.35,.38,1.).normalized()*distance
	g.cam.look_at(aim)
	var delta=scene_rect.get_center()-g.sheet.size*.5
	g.cam.position+=(-g.cam.basis.x*delta.x+g.cam.basis.y*delta.y)/span

func select(c):
	ink=Color(c)
	if tool=="Goma":command("Pincel")
func mouse(e):
	if e is InputEventMouseButton and e.pressed:stroke(paper.global_position+e.position,true)
	elif e is InputEventMouseMotion and e.button_mask&1:stroke(paper.global_position+e.position,false)
