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
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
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

func show_panel():
	g.modal()
	paper=TextureRect.new()
	g.sheet.add_child(paper)
	paper.texture=tex
	paper.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	paper.size=Vector2(832,520)
	paper.position=(g.sheet.size-paper.size)/2
	paper.gui_input.connect(mouse)
	var row=g.line(g.sheet,paper.position.y-86)
	for c in ["852ebe","ec447c","f47e35","ffcc35","51c58b","317fb5","522f41","ffffff"]:
		g.button(row," ",select.bind(c),c).custom_minimum_size.x=68
	for k in ["Deshacer","Rehacer","Listo"]:g.button(row,k,command.bind(k))
	for i in 2:
		var col=VBoxContainer.new()
		g.sheet.add_child(col)
		col.position=Vector2(paper.position.x-161 if not i else paper.position.x+849,paper.position.y+35)
		col.add_theme_constant_override("separation",12)
		for k in (["Pincel","Goma","Grosor","Flor","Corazón"] if not i else ["Espejo","Galería","Nueva","Estampar"]):g.button(col,k,command.bind(k))
	label=Label.new()
	g.line(g.sheet,paper.position.y+paper.size.y+9).add_child(label)
	label.add_theme_font_size_override("font_size",25)
	command("Pincel")

func select(c):
	ink=Color(c)
	if tool=="Goma":command("Pincel")
func mouse(e):
	if e is InputEventMouseButton and e.pressed:stroke(paper.global_position+e.position,true)
	elif e is InputEventMouseMotion and e.button_mask&1:stroke(paper.global_position+e.position,false)
