extends Node
var games=preload("res://juegos.gd").new()
const SKIN=["ffbd97","ffe0c6","e39c70","b36f50","824a38","522f29"]
const HAIR=["6d3829","302338","d78344","f6ce7b","9f65ba","ed709b"]
const EYES=["402639","347888","427452","815038","52488c","242333"]
const SEASONS=["Primavera","Verano","Otoño","Invierno"]
var afternoon=preload("res://tarde.gd").new()
var sponge
var rack
var cupboard
var drips=[]
var state={"drying":0.,"collected":false,"sink":0,"season":1,"pet":false,"umbrella":false,"cart":false,"bag":[],"basket":[],"stock":["Pera","Leche","Tomate","Huevo","Harina","Queso"],"skin":0,"hair":0,"eyes":0,"mix":[],"meal":[],"slices":6,"plate":"guardado","paid":false}
var g
var c
var first=false
var tilt=-.12
var fov
var travel=0
var scanning=false
var elapsed=0.
var step=0
var cook=-1.
var glass
var juice
var eating=0.
var tray
var dish
var faces=[]
var icons={}
var pause_button
var bag_button
var needs
var meters=[]
var saved_view=[]
var page=0
var place=""
var cart_goods
var old_count=-1
var speaker
var watching=false
func setup(game):
	process_mode=Node.PROCESS_MODE_ALWAYS
	g=game
	c=g.city
	fov=g.cam.fov
	afternoon.setup(self)
	games.setup(self)
	var h=g.home
	var n=h.group("Maceta",Vector3(18.85,0,1.7),.57,.57)
	h.pod(n,0,.34,0,.6,.73,.56,"e89a84")
	for i in 6:h.pod(n,.18*cos(i),.96,.18*sin(i),.27,.96,.27,"65b69f").rotation.z=cos(i)*.52
	for a in [g.mora,g.luma]:a.rebuild()
	for part in h.items.Pera.get_children():
		if part!=g.rooms.dish:part.free()
	c.sections.Comedor=h.items.Comedor.global_transform*Vector3(0,.055,-1.95)
	c.fruit(h.items.Pera,"Pera",0,0,0,1.13)
	for m in g.mora.body.find_children("*","MeshInstance3D",true,false):
		if m.name in ["Cara","Peinado","Ojos","Brazo","Brazo2","Pierna","Pierna2"] and m.mesh is ArrayMesh:
			faces.append([m,m.mesh])
	cart_goods=c.node(c.cart,0,.78,0)
	tray=c.node(h.items.Comedor,0,1.01,0)
	h.pod(tray,0,0,0,.95,.08,.82,"fff5dd")
	dish=c.node(tray,0,.035,0)
	h.box(tray,.36,.054,.04,.028,.024,.38,"9fbaca")
	h.pod(tray,.36,.057,-.14,.106,.036,.13,"cedae8")
	var sink=h.items.Bacha
	cupboard=sink.get_node("Puerta")
	sync_fridge()
	sponge=c.node(sink,.73,1.17,.15)
	h.box(sponge,0,0,0,.33,.12,.21,"ffd755")
	h.box(sponge,0,.073,0,.33,.034,.21,"62b49c")
	rack=c.node(sink,-.74,1.14,0)
	for i in 8:drips.append(h.pod(rack,.09*cos(i),.35,.26*sin(i),.034,.07,.035,"69caf3"))
	for i in 5:h.box(rack,0,0,i*.16-.32,.4,.06,.035,"91aabe")
	for side in [-1,1]:h.box(rack,side*.18,.11,0,.03,.23,.76,"70919f")
	refresh()
func restore(data):
	if data is Dictionary:
		for key in state:
			var v=data.get(key)
			if state[key] is Array and v is Array and v.all(func(i):return i is String):state[key]=v
			elif v is bool and state[key] is bool:state[key]=v
			elif key=="slices":state.slices=clampi(int(v),0,6) if v is float or v is int else 6
			elif state[key] is int and (v is float or v is int):state[key]=clampi(int(v),0,3 if key=="season" else 5)
			elif key=="drying" and v is float:state.drying=clampf(v,0.,5.)
			elif key=="plate" and v in ["guardado","servido","sucio","limpio"]:state.plate=v
	paint()
	sync_fridge()
	refresh()
# El dibujo usa el mismo tono con que se ve Mora en la casa.
func skin_color():return Color(SKIN[state.skin]).srgb_to_linear().lightened(.12)
func hair_color():return Color(HAIR[state.hair]).srgb_to_linear().lightened(.1)
func paint():
	for pair in faces:
		var m=pair[0]
		var a=pair[1].surface_get_arrays(0)
		var colors=a[Mesh.ARRAY_COLOR]
		if colors==null:continue
		for i in colors.size():
			var col=colors[i]
			var lin=col
			if m.name=="Peinado":colors[i]=Color(HAIR[state.hair]).srgb_to_linear().darkened(clampf(1.-lin.r/.154,0,.18))
			elif m.name=="Ojos":
				if lin.r<.2:colors[i]=Color(EYES[state.eyes]).srgb_to_linear()
			elif lin.r>.72 and abs(lin.g/lin.r-.52)<.05 and abs(lin.b/lin.r-.31)<.05:
				colors[i]=Color(SKIN[state.skin]).srgb_to_linear().darkened((1.-lin.r)*.5)
		a[Mesh.ARRAY_COLOR]=colors
		var mesh=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
		m.mesh=mesh
func ui():
	speaker=g.button(g.hud,"Usar",nearby,"b5f5df")
	speaker.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	speaker.position.x-=38
	speaker.hide()
	g.face.g=g
	pause_button=g.face.round_button(g.hud,"Ajustes",pause_game,"fff6ff",84)
	pause_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	pause_button.position=Vector2(g.hud.size.x-106,18)
	bag_button=g.face.round_button(g.hud,"Mochila",bag,"ffdf9b",118)
	bag_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	bag_button.position-=Vector2(38,30)
	needs=PanelContainer.new()
	g.hud.add_child(needs)
	needs.position=Vector2(20,18)
	needs.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var frame=g.skin(g.face.LILA)
	frame.set_corner_radius_all(40)
	frame.content_margin_top=8
	frame.content_margin_bottom=8
	needs.add_theme_stylebox_override("panel",frame)
	var whole=HBoxContainer.new()
	needs.add_child(whole)
	var face_art=TextureRect.new()
	face_art.texture=g.signs.get_icon("Mora")
	face_art.custom_minimum_size=Vector2(104,104)
	face_art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	face_art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	whole.add_child(face_art)
	var row=VBoxContainer.new()
	row.alignment=BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation",2)
	whole.add_child(row)
	for i in 3:
		var box=HBoxContainer.new()
		row.add_child(box)
		var t=TextureRect.new()
		t.texture=icon(["Sueño","Pera","Juego"][i])
		t.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.custom_minimum_size=Vector2(38,36)
		t.tooltip_text=["Sueño","Comida","Juego"][i]
		t.pivot_offset=Vector2(19,18)
		t.add_theme_font_size_override("font_size",17)
		t.add_theme_color_override("font_outline_color",Color("432c5f"))
		t.add_theme_constant_override("outline_size",6)
		box.add_child(t)
		var p=ProgressBar.new()
		p.custom_minimum_size=Vector2(118,20)
		p.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		p.show_percentage=false
		for key in ["background","fill"]:
			var style=StyleBoxFlat.new()
			style.bg_color=Color("5b3a96" if key=="background" else ["c5a5ff","ffbb64","62dfbe"][i])
			style.set_corner_radius_all(10)
			p.add_theme_stylebox_override(key,style)
		box.add_child(p)
		meters.append(p)
func panel(title,bg="4a2f6a8c"):
	if g.sheet:g.close_panel()
	g.modal(bg)
	g.sheet.process_mode=Node.PROCESS_MODE_ALWAYS
	var high=970. if g.face.tall() else 636.
	var y=g.hud.size.y*.5-high*.5-2.
	g.sheet.set_meta("title",title)
	var box=Panel.new()
	g.sheet.add_child(box)
	box.size=Vector2(944,high)
	g.sheet.set_meta("caja",Rect2(Vector2(g.hud.size.x*.5-472.,y),box.size))
	box.position=Vector2(g.hud.size.x*.5-472,y)
	var kind="bolso" if title.begins_with("Mochila de Mora") else ("frio" if title.begins_with("Heladera  ") else "")
	if title.begins_with("Mini Chef") or title.get_slice("    •",0) in afternoon.RECIPES:kind="chef"
	var style=g.face.panel_box(g.face.LILA)
	box.add_theme_stylebox_override("panel",style)
	if kind:
		var art=preload("res://panel_casa.gd").new()
		art.kind=kind
		art.scale.y=high/584.
		art.mouse_filter=Control.MOUSE_FILTER_IGNORE
		box.add_child(art)
		box.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
		box.pivot_offset=Vector2(472,high*.9)
		box.scale=Vector2(.94,.73)
		box.create_tween().tween_property(box,"scale",Vector2.ONE,.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	g.sheet.modulate.a=.64
	g.sheet.create_tween().tween_property(g.sheet,"modulate:a",1.,.12)
	var label=Label.new()
	label.text=title
	label.add_theme_font_size_override("font_size",44 if g.face.tall() else 32)
	label.add_theme_color_override("font_color",Color.WHITE)
	g.line(g.sheet,y+17).add_child(label)
func row(i):return g.line(g.sheet,g.hud.size.y*.5-(355-i*158 if g.face.tall() else 226-i*109))
func btn(bar,k,fn,color="fff6eb"):
	if k in ["Cerrar","Volver"] and g.sheet.has_meta("caja"):return g.face.corner(k,fn)
	var b=g.button(bar,k,fn,color)
	b.text=k
	b.add_theme_font_size_override("font_size",32 if g.face.tall() else 22)
	if g.face.tall():b.custom_minimum_size=Vector2(96,104)
	if b.icon and k.length()<15:g.face.tile(b,Vector2(116,84),44,17)
	return b
func close():
	if g.rooms.open:g.rooms.interact("Heladera")
	g.close_panel()
	g.save()
func pause_game(msg="En pausa"):
	get_tree().paused=true
	panel(msg)
	btn(row(0),"Seguir jugando",resume,"89e2bd")
	var r=row(1)
	btn(r,"Guardar",manual)
	btn(r,"Opciones",settings)
	btn(r,"Respaldo",g.backup)
	btn(row(2),"Guardar y volver al inicio",leave,"ffda95")
	var label=Label.new()
	label.text=preload("res://version.gd").TEXT
	row(4).add_child(label)
func resume():
	get_tree().paused=false
	g.close_panel()
func manual():
	g.save()
	pause_game("¡Guardado!" if g.last_ok else "No se pudo guardar")
func leave():
	g.save()
	if not g.last_ok:pause_game("No se pudo guardar");return
	resume()
	g.act("Inicio ▸")
func settings():
	panel("Opciones")
	var r=row(0)
	for k in ["Música","Efectos","Calidad","Rutinas"]:
		var val={"Música":str(roundi(g.tune*100))+"%","Efectos":str(roundi(g.fx*100))+"%","Calidad":str(g.quality+1),"Rutinas":"Sí" if g.world.care else "No"}
		btn(r,k+" · "+val[k],change.bind(k))
	var adjust=row(1)
	for k in ["Ambiente","Mando","Sensibilidad"]:btn(adjust,k,change.bind(k))
	btn(row(2),"Volver",pause_game)
func change(k):
	match k:
		"Ambiente":g.ambient=fmod(floor(g.ambient*4)+1,5)/4.
		"Mando":g.pad.left=not g.pad.left;g.pad.layout()
		"Sensibilidad":g.sensitivity=.6 if g.sensitivity>1.39 else g.sensitivity+.2
		"Música":g.tune=fmod(floor(g.tune*4)+1,5)/4.
		"Efectos":g.fx=fmod(floor(g.fx*4)+1,5)/4.
		"Calidad":g.quality=(g.quality+1)%4
		"Rutinas":g.world.care=not g.world.care
	g.style()
	g.save()
	settings()
func action(k):
	if k=="Con Luma":
		if g.rooms.room!="Living":g.say("Primero, al living")
		else:
			watching=true
			g.luma.go(Vector3(8.8,.05,.38),true)
			g.act("Luma TV")
			g.say("¡Cine con Luma!")
		return true
	if k=="Servir ahora":serve();return true
	match k:
		"Mapa":mapa()
		"Primera":
			first=not first
			g.free_cam=false
			g.follow=true
			g.yaw=g.mora.rotation.y+PI if first else -.09
			g.say("Arrastrá para mirar" if first else "Tercera persona")
		"Editar":editor()
		"Estación":
			panel("El año en mi barrio")
			var r=row(1)
			for i in 4:btn(r,SEASONS[i],season.bind(i),["ffbed3","bfe791","ffbc70","c8eeff"][i])
			btn(row(3),"Cerrar",close)
		_:
			if k in ["Inicio ▸","Centrar","Libre","Ropa","Decorar"]:first=false
			if k in g.rooms.recipes and g.sheet and g.rooms.open:g.close_panel()
			return false
	return true
func season(i):
	state.season=i
	g.world.mode=1 if i==3 else 0
	g.rain=false
	close()
func mapa():
	panel("¿A dónde vamos?")
	g.sheet.set_meta("reabrir",mapa)
	var i=0
	# Casa, aire libre y barrio: un color por zona.
	for keys in [["Dormitorio","Living","Cocina","Baño","Lavadero","Vestidor"],["Taller","Playroom","Cine","Gimnasio","Música","Terraza"],["Invernadero","Jardín","Pileta","Canchita","Plaza","Calle"],["Súper","Heladería","Café","Veterinaria","Jacarandás","Rosales"]]:
		var r=row(i)
		for k in keys:btn(r,k,go.bind(k),["ffe3ee","e6dcff","dff6e0","ffe9c2"][i]).custom_minimum_size=Vector2(143,146) if g.face.tall() else Vector2(134,86)
		i+=1
	var r=row(4)
	for j in 3:btn(r,["Caminar","Bici","Pedir auto"][j],ride.bind(j),"9eead6" if travel==j else "ffefda")
	btn(r,"Cerrar",close)
func ride(j):
	travel=j
	mapa()
# Ambientes de la planta alta y el lugar donde se llega.
const ARRIBA={"Playroom":"Cine","Gimnasio":"Cinta","Cine":"Pochoclera","Música":"Micrófono","Terraza":"Biblioteca"}
func go(k):
	if g.house.climbing:return
	if k in ARRIBA:
		close()
		var target=ARRIBA[k]
		if g.house.upper:g.house.go_top("",g.house.goals[target])
		else:g.house.travel(target)
		return
	if g.house.upper:
		close()
		g.house.travel(k)
		return
	if k=="Canchita":close();g.autofocus();g.mora.go(Vector3(-24,0,10),true);return
	close()
	g.wake()
	g.autofocus()
	if k in c.DEST:
		g.yaw=PI if k in ["Plaza","Calle","Súper","Jacarandás","Rosales"] else -PI/2
		g.mora.go(c.DEST[k],true)
		g.say("Vamos a "+k)
	else:g.rooms.switch_to(k)
func editor():
	first=false
	g.wake()
	saved_view=[g.yaw,g.pitch,g.radius,g.mora.rotation.y]
	g.follow=false
	g.free_cam=false
	g.center=g.mora.position+Vector3.UP*1.15
	g.mora.rotation.y=g.yaw
	g.pitch=.06
	g.radius=2.85
	g.modal("35214418")
	for j in 3:
		var r=g.line(g.sheet,g.hud.size.y-310+j*75)
		btn(r,["Piel","Pelo","Ojos"][j],randomize_one.bind(j))
		for i in 6:btn(r," ",tint.bind(j,i),[SKIN,HAIR,EYES][j][i]).custom_minimum_size=Vector2(68,65)
	btn(g.line(g.sheet,15),"Listo",finish_editor,"adedd6")
func randomize_one(j):tint(j,randi()%6)
func tint(j,i):
	state[["skin","hair","eyes"][j]]=i
	paint()
func finish_editor():
	g.yaw=saved_view[0]
	g.pitch=saved_view[1]
	g.radius=saved_view[2]
	g.mora.rotation.y=saved_view[3]
	g.follow=true
	close()
# Hay dibujo propio para este nombre.
func known(k):
	return signs_art(k)!=null or k in ["Sueño","Juego","Pizza de Mora","Torta de frutillas","Hamburguesa","Carne","Fideos","Ensalada","Panqueques","Manzana","Naranja","Pera","Vestido","Buzo","Original","Short","Moño","Lentes","Botas","Licuado","Helado","Frutilla","Tomate","Queso"]
func signs_art(k):return g.signs.get_icon(k) if g.signs.Dibujos.ICONS.has(k) else null
func icon(k):
	if icons.has(k):return icons[k]
	var drawn=signs_art(k)
	if drawn:return drawn
	var path=""
	match k:
		"Sueño":path='<path fill="#ffdf76" d="M39 4C-6 3 -4 60 32 59Q54 58 60 37C32 49 20 19 39 4Z"/><path d="M12 31Q16 37 21 31"/><path fill="#fff" d="M47 7L51 16L60 17L53 23L54 31L47 27L39 31L41 22L34 16L44 15Z"/>'
		"Juego":path='<circle cx="32" cy="32" r="28" fill="#fff3da"/><path fill="#f07e66" d="M30 22Q4 18 4 36Q4 7 30 4Z"/><path fill="#54bfbd" d="M30 22Q48 26 59 42Q54 59 37 59Q45 37 30 22Z"/><circle cx="30" cy="22" r="7" fill="#ffd465"/>'
		"Torta de frutillas":path='<path fill="#f0bd72" d="M6 30H58V54Q58 58 54 58H10Q6 58 6 54Z"/><path fill="#ff9fbe" d="M6 41H58V47H6Z"/><path fill="#fff8f0" d="M5 30Q5 22 32 22Q59 22 59 30Q59 38 53 37Q47 36 45 33Q41 39 36 35Q31 31 27 35Q20 39 17 33Q12 38 8 36Q5 34 5 30Z"/><path fill="#ef385a" d="M32 4Q43 5 40 14Q37 24 32 25Q27 24 24 14Q21 5 32 4Z"/>'
		"Pizza de Mora":path='<circle cx="32" cy="32" r="28" fill="#eda05b"/><circle cx="32" cy="32" r="22" fill="#ffdd72"/><g fill="#e35a48" stroke="none"><circle cx="22" cy="21" r="6"/><circle cx="42" cy="28" r="6"/><circle cx="27" cy="43" r="6"/></g>'
		"Hamburguesa":path='<rect x="6" y="31" width="52" height="17" rx="8" fill="#995241"/><path fill="#ffc060" d="M6 27C6 1 58 1 58 27ZM7 45H57Q57 56 47 56H17Q7 56 7 45Z"/><path fill="#86bb61" d="M5 28H59L53 37L43 32L27 40L14 33L6 36Z"/>'
		"Carne":path='<ellipse cx="32" cy="34" rx="27" ry="16" fill="#ee8275"/><ellipse cx="23" cy="31" rx="8" ry="6" fill="#fff1db"/>'
		"Fideos":path='<path d="M22 19Q18 13 22 6M33 17Q29 11 33 4M44 19Q40 13 44 6"/><path fill="#ffd96b" d="M9 34Q9 20 32 20Q55 20 55 34Z"/><path stroke="#d79a2b" d="M15 32Q18 23 24 32M24 32Q30 22 36 32M36 32Q42 23 49 32"/><circle fill="#ef5a4a" cx="32" cy="22" r="6"/><path fill="#ff9fbe" d="M3 33H61Q56 57 32 57Q8 57 3 33Z"/>'
		"Ensalada":path='<path fill="#8fd06c" d="M8 32Q5 17 18 17Q22 6 33 11Q44 4 48 16Q60 18 56 32Z"/><circle fill="#ef5a4a" cx="22" cy="26" r="7"/><circle fill="#ffb74a" cx="42" cy="25" r="6"/><path fill="#6ec4ba" d="M3 30H61Q54 56 32 56Q10 56 3 30Z"/>'
		"Panqueques":path='<g fill="#ffbf5e"><ellipse cx="32" cy="43" rx="27" ry="12"/><ellipse cx="32" cy="33" rx="27" ry="12"/><ellipse cx="32" cy="23" rx="27" ry="12"/></g><rect x="22" y="17" width="18" height="10" fill="#ffef98"/>'
		"Manzana","Naranja":path='<circle cx="32" cy="36" r="23"/><path d="M31 15Q30 3 18 6Q18 15 31 15L36 4" fill="#73ac48"/><path d="M14 37Q14 28 21 25" stroke="#fff4c7"/>'
		"Pera":path='<path d="M33 18Q31 10 38 4M32 14Q16 14 16 5Q28 4 32 14" fill="#569851"/><path d="M21 24Q23 13 32 14Q42 15 43 26C47 36 60 41 50 54C42 64 19 62 13 53C4 40 19 36 21 24Z"/>'
		"Vestido":path='<path d="M20 5Q32 17 44 5L54 18L44 23L40 19L56 54Q32 65 8 54L24 19L20 23L10 18Z"/><path d="M21 28H43"/>'
		"Buzo","Original":path='<path d="M20 9Q32 20 44 9L60 19L53 34L46 30V55H18V30L11 34L4 19Z"/>'
		"Short":path='<path d="M12 11H52L57 51H37L32 31L27 51H7Z"/><path d="M12 19H52"/>'
		"Moño":path='<path d="M30 28Q2 -2 7 31Q2 64 30 36H34Q62 64 57 31Q62 -2 34 28Z"/><circle cx="32" cy="32" r="8"/>'
		"Lentes":path='<path d="M4 29Q32 19 60 29"/><circle cx="17" cy="33" r="13"/><circle cx="47" cy="33" r="13"/>'
		"Botas":path='<path d="M11 7H35V34Q60 34 54 55H11Z"/>'
		"Agua","Aceite","Leche","Licuado","Yogur","Champú","Detergente":path='<path d="M22 6H42V18L50 26V56H14V26L22 18Z"/><path fill="#fff6df" d="M14 28H50V46H14Z"/>'
		"Banana","Medialuna","Pan":path='<path d="M5 24Q32 54 57 9Q64 46 36 51Q9 55 5 24Z"/>'
		"Helado":path='<path fill="#e8ac5c" d="M15 26L32 60L49 26Z"/><circle cx="32" cy="20" r="16" fill="#ff8ead"/>'
		"Frutilla","Tomate":path='<path d="M32 59Q-7 30 18 16L32 18L46 16Q71 30 32 59Z"/><path fill="#55a15d" d="M32 23L15 9L28 11L32 4L37 11L48 9Z"/>'
		"Queso":path='<path d="M6 30L41 10L57 28V51H6Z"/><circle cx="21" cy="38" r="5"/>'
		"Galleta","Alfajor","Huevo":path='<ellipse cx="32" cy="33" rx="21" ry="26"/><circle cx="24" cy="28" r="3" fill="white"/>'
		_:path='<rect x="10" y="10" width="44" height="44" rx="8"/><path stroke="#fff4cd" stroke-width="9" d="M12 32H52"/>'
	var img=Image.new()
	if img.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64"><g stroke="#673f50" stroke-width="3" stroke-linejoin="round" fill="#'+c.color(k)+'">'+path+'</g></svg>',3.)==OK:
		icons[k]=ImageTexture.create_from_image(img)
		return icons[k]
	return null
func card(r,k,fn):
	var b=btn(r,k,fn)
	if k in c.SECTORES.get(g.sheet.get_meta("sector",""),[]):b.text+=" $"+str(afternoon.price(k))
	b.icon=icon(k)
	g.face.tile(b,Vector2(164,86),52,17)
func nearest():
	var pick=""
	var best=2.88
	for k in g.home.items:
		var obj=g.home.items[k]
		if not obj.is_visible_in_tree() or k==g.held:continue
		var d=obj.global_position.distance_to(g.mora.position)
		if d<best:
			best=d
			pick=k
	return pick
func nearby():
	var key=nearest()
	if key!="":g.tapped(key,Vector2.ZERO)
func interact(k):
	if (afternoon.d.recipe=="Licuado" or (afternoon.d.recipe=="Fideos" and k=="Bacha")) and k==g.house.workstation():
		if afternoon.d.wait<=0:g.house.prepare()
		else:afternoon.detail("Licuado")
		return true
	if k=="Sofá":
		g.rueda.sofa()
		return true
	if k in c.bells:
		c.call_home(k)
		return true
	if k in g.rueda.Acciones.GENTE:
		g.rueda.abrir_objetivo(k)
		return true
	if k in c.SECTORES:
		if scanning or state.paid or afternoon.d.due:checkout()
		else:g.rueda.gondola(k)
		return true
	if k.begins_with("Banco") or k in ["Café-1","Café1","Heladería1","Heladería-1"]:
		g.mora.pose("Sentarse",5.)
		g.world.energy=1.
		bag()
		return true
	match k:
		"Compu":games.desktop()
		"Consola":games.console()
		"Fútbol","Básquet":games.court(k)
		"Horno":g.house.stove.panel()
		"Lavadora","Tendedero":afternoon.wash_menu()
		"Carritos":state.cart=true;g.say("¡A llenar el carrito! Tocá una góndola")
		"Caja","Vera":checkout()
		"Lola","Heladería":counter("Heladería")
		"Bruno","Café":counter("Café")
		"Ada","Veterinaria","Coco","Veterinaria-1","Veterinaria1":
			panel(afternoon.d.friend+" y "+afternoon.d.cat)
			btn(row(2),"Nombres y adopciones",games.pet_menu)
			var r=row(1)
			for s in ["Curar","Bañar","Mimos" if state.pet else "Adoptar a Coco"]:btn(r,s,pet.bind(s))
			btn(row(3),"Cerrar",close)
		"Nina","Leo","Sol","Fuente":
			g.mora.pose("Bailar",3.)
			g.world.fun=1.
			g.say({"Sol":"Sol · ¡Bailemos!","Leo":"Leo · ¿Conocés a Coco?","Nina":"Nina · La caja está al lado de la entrada","Fuente":"¡Pedí un deseo!"}[k])
		"Tabla","Batidora":
			if g.held=="Pera":return false
			if afternoon.d.recipe!="" and afternoon.d.wait<=0:g.house.prepare()
			elif not state.mix and state.plate=="guardado":afternoon.book()
			else:kitchen()
		"Comedor":
			if g.house.microwave!=0:g.say("Tocá el microondas")
			elif state.plate=="servido":eat()
			elif state.plate=="sucio":g.say("Tocá la bacha para lavar")
			else:return false
		"Bacha":
			if state.plate=="limpio":store_dish();return true
			if state.plate!="sucio":return false
			# Se lava jugando. Si se cierra antes, el plato vuelve a la mesa.
			state.sink=1
			refresh()
			g.chef.play("Lavar platos",wash_done,func(i):state.sink=mini(4,i+2);g.rooms.flow=1.4 if i==1 else 0.,func():state.sink=0;g.rooms.flow=0.;refresh())
		_:return false
	return true
func wash_done():
	g.rooms.flow=0.
	afternoon.d.dirty_jar=false
	state.drying=5.
	state.plate="limpio"
	state.sink=0
	refresh()
	g.save()
	g.say("¡Limpio! A secar al escurridor")

func pet(s):
	if s=="Adoptar a Coco":state.pet=true
	g.world.fun=1.
	g.luma.go(g.mora.position+Vector3.RIGHT,true)
	g.next_cat=g.time+5
	g.sound.play("lluvia" if s=="Bañar" else "gato")
	close()
	g.say({"Adoptar a Coco":"¡Coco viene a casa!","Curar":"¡Revisión completa!","Bañar":"¡Burbujas!","Mimos":"¡Amigos!"}[s])
	for i in 16:
		var n=g.home.pod(g.luma,randf_range(-.34,.34),.25,randf_range(-.32,.32),.14,.14,.14,"9defff" if s=="Bañar" else "ff8fa9")
		var t=g.create_tween()
		t.tween_property(n,"position:y",1.6,randf_range(.8,2.))
		t.tween_callback(n.queue_free)
func counter(k):
	panel("Lola · ¿Qué gusto querés?" if k=="Heladería" else "Bruno · La merienda")
	var choices=g.world.flavors if k=="Heladería" else ["Medialuna","Leche","Galleta"]
	for i in 4:
		var r=row(i)
		for s in choices.slice(i*2,i*2+2):btn(r,s,order.bind(s))
	btn(row(4),"Cerrar",close)
func order(s):
	panel(s)
	var r=row(1)
	btn(r,"Comer acá",snack.bind(s))
	btn(r,"Para llevar",take.bind(s))
	btn(row(3),"Cerrar",close)
func take(s):
	state.bag.append(s)
	close()
	g.say("¡Está en tu mochila!")
func snack(s):
	close()
	if s in g.world.flavors:g.world.treat(s)
	else:
		g.mora.pose("Comer",2.)
		g.world.food=1.
		g.sound.play("comer")
		var n=c.fruit(g.mora,s,.27,.92,.4,.8)
		var t=g.create_tween()
		t.tween_property(n,"scale",Vector3.ONE*.01,1.75)
		t.tween_callback(n.queue_free)
func department(k):
	if scanning or state.paid or afternoon.d.due:checkout();return
	panel(k+"  ·  Carrito "+str(state.basket.size()))
	var r=row(1)
	g.sheet.set_meta("sector",k)
	for i in c.SECTORES[k].size():
		var s=c.SECTORES[k][i]
		if i==4:r=row(2)
		card(r,s,add.bind(k,s))
	var a=row(3)
	if state.basket.size():
		btn(a,"Quitar último",undo.bind(k))
		btn(a,"Ir a caja",cash,"96ebce")
	btn(a,"Seguir",close)
func add(k,s):
	if state.paid or afternoon.d.due or scanning:return
	state.cart=true
	if state.basket.size()<32:
		state.basket.append(s)
		g.save()
	else:g.say("Carrito lleno")
	g.sound.play("clic")
	department(k)
func undo(k):
	if state.paid or afternoon.d.due or scanning:return
	state.basket.pop_back()
	g.save()
	department(k)
func cash():
	close()
	g.tapped("Caja",Vector2.ZERO)
func checkout():
	if scanning:return
	if afternoon.d.due:afternoon.payment();return
	if state.paid:
		if state.basket.is_empty():state.paid=false;return
		panel("¡Tus compras están listas!")
		var r=row(1)
		btn(r,"Recoger bolsas",receive.bind(false),"ffda95")
		btn(r,"Enviar a casa",receive.bind(true),"a0e5d6")
		btn(row(3),"Cerrar",close)
	elif state.basket.is_empty():g.say("Elegí productos en las góndolas")
	else:
		g.mora.rotation.y=0.
		scanning=true
		elapsed=0.
		step=0
		g.yaw=PI-.99
		g.pitch=.41
		g.radius=7.6
		scan_item()
func scan_item():
	for n in c.checkout.get_children():n.free()
	if step>=state.basket.size():
		scanning=false
		afternoon.d.due=true
		g.save()
		checkout()
		return
	var s=state.basket[step]
	c.checkout.position.x=1.48
	c.fruit(c.checkout,s,0,0,0,1.2)
	afternoon.label.text=s+"   $"+str(afternoon.price(s))+"   •   $"+str(afternoon.total(step+1))
	g.say("Vera · "+s+"   "+str(step+1)+" / "+str(state.basket.size()))
	g.sound.play("clic")
func receive(delivery):
	if not state.paid:return
	afternoon.label.text=""
	if delivery:state.stock.append_array(state.basket)
	else:state.bag.append_array(state.basket)
	state.basket.clear()
	state.paid=false
	state.cart=false
	g.radius=9.
	close()
	g.say("Compras guardadas en casa" if delivery else "¡Bolsas en la mochila!")
func dest(s):
	if s in c.SECTORES.Despensa or s in ["Harina","Pan","Galleta"]:return "Alacena"
	if s in c.SECTORES["Ropa nueva"]:return "Placard"
	if s in c.SECTORES.Higiene or s in c.SECTORES.Limpieza:return "Baño"
	if s in c.SECTORES.Electro:return "Cocina"
	if s in g.world.flavors:return "Freezer"
	return "Heladera"
var chosen=[]
var category="Todo"
var choosing=false
func bag():
	sync_fridge()
	chosen.clear()
	category="Todo"
	choosing=false
	inventory("Mochila",0)
	if g.sheet:g.sheet.set_meta("reabrir",bag)

func filter_bag(k):
	category=k
	inventory("Mochila",0)

func toggle_choose():
	choosing=not choosing
	chosen.clear()
	inventory("Mochila",page)

func pick_stack(s):
	if not choosing:
		select(s)
		return
	if s in chosen:chosen.erase(s)
	else:chosen.append(s)
	inventory("Mochila",page)

func transfer():
	if not choosing or g.mora.position.z>=3.25:return
	for s in chosen:
		if s in state.bag:
			state.bag.erase(s)
			state.stock.append(s)
	g.save()
	bag()

# Dibujo grande y cantidad en una burbuja, sin leer.
func stack_look(b,s,amount):
	b.icon=icon(s)
	g.face.tile(b,Vector2(176,84),52,17)
	if amount<2:return
	var badge=Label.new()
	b.add_child(badge)
	badge.text="×"+str(amount)
	badge.size=Vector2(46,36)
	badge.position=Vector2(b.custom_minimum_size.x-54,6)
	badge.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	badge.add_theme_font_size_override("font_size",24)
	badge.add_theme_color_override("font_color",Color.WHITE)
	badge.add_theme_stylebox_override("normal",g.face.pill("ef6f95"))

func backpack():
	var counts={}
	for s in state.bag:
		var group="Comida" if dest(s) in ["Heladera","Alacena","Freezer"] else ("Ropa" if dest(s)=="Placard" else "Otros")
		if category=="Todo" or group==category:counts[s]=counts.get(s,0)+1
	page=clampi(page,0,maxi(0,ceili(counts.size()/8.)-1))
	panel("Mochila de Mora   ·   "+str(state.bag.size()),"361e51ad")
	var bar=row(0)
	for k in ["Todo","Comida","Ropa","Otros"]:
		var tab=btn(bar,k,filter_bag.bind(k),"ffdb83" if category==k else "ffeaf9")
		tab.icon=icon({"Todo":"Mochila","Comida":"Comer y beber","Ropa":"Vestir","Otros":"Juguetes"}[k])
		g.face.tile(tab,Vector2(130,78),42,16)
	if counts.is_empty():
		var empty=Label.new()
		empty.text="Este bolsillo está vacío"
		empty.add_theme_font_size_override("font_size",24)
		row(1).add_child(empty)
	for j in 2:
		bar=row(j+1)
		for s in counts.keys().slice(page*8+j*4,page*8+j*4+4):
			var b=btn(bar,s,pick_stack.bind(s),"a6f4d5" if s in chosen else "fff6ec")
			stack_look(b,s,counts[s])
	bar=row(3)
	if page>0:btn(bar,"‹",inventory.bind("Mochila",page-1))
	if g.mora.position.z<3.25:
		btn(bar,"Cancelar" if choosing else "Elegir varios",toggle_choose,"cfeaff")
		if choosing:
			btn(bar,"Guardar uno de cada · "+str(chosen.size()),transfer,"a6f4d5").disabled=chosen.is_empty()
		else:btn(bar,"Guardar todo",unpack)
	else:
		btn(bar,"Paraguas",umbrella,"ffcae1")
		if state.basket.size():btn(bar,"Caja",cash)
	if counts.size()>(page+1)*8:btn(bar,"›",inventory.bind("Mochila",page+1))
	bar=row(4)
	btn(bar,"Recetario",afternoon.book,"ffda95")
	if g.mora.position.z<3.25:
		btn(bar,"Lavadero",afternoon.wash_menu,"acf1df")
		btn(bar,"Heladera",fridge)
		btn(bar,"Paraguas",umbrella)
	btn(bar,"Cerrar",close,"b7f0d9")

var withdrawing=false
var selected_food=[]
var products
var stocked=[]
func sync_fridge():
	if not products:
		products=c.node(g.home.items.Heladera,0,0,0)
	var items=[]
	for food in state.stock:
		if dest(food)=="Heladera":items.append(food)
		if items.size()==12:break
	if stocked==items:return
	stocked=items
	for child in products.get_children():child.free()
	for i in items.size():
		c.fruit(products,items[i],(i%3-1)*.4,.25+floori(i/3.)*.52,.35,.78)

func begin_take():
	withdrawing=true
	selected_food.clear()
	inventory("Heladera",page)

func take_stack(food):
	if not withdrawing:
		select(food)
		return
	if food in selected_food:selected_food.erase(food)
	elif food in state.stock:selected_food.append(food)
	inventory("Heladera",page)

func withdraw():
	if not withdrawing:return
	var items=selected_food.duplicate()
	withdrawing=false
	selected_food.clear()
	for food in items:
		if food not in state.stock or dest(food)!="Heladera":continue
		state.stock.erase(food)
		state.bag.append(food)
		if g.rooms.open and g.mora.position.distance_to(c.sections.Heladera)<1.6:
			var unit=c.fruit(g.home.items.Heladera,food,0,1.4,.54,.82)
			var t=g.create_tween()
			t.tween_interval(.12*items.find(food))
			t.tween_property(unit,"position:z",1.02,.2)
			t.tween_property(unit,"global_position",g.mora.to_global(Vector3(0,.64,.42)),.38)
			t.tween_property(unit,"scale",Vector3.ONE*.02,.18)
			t.tween_callback(unit.queue_free)
	sync_fridge()
	g.save()
	if g.rooms.open:
		g.close_panel()
		g.get_tree().create_timer(.82+.12*items.size()).timeout.connect(close_fridge)
	else:fridge()

func close_fridge():
	if g.rooms.open:g.rooms.interact("Heladera")

func fridge():
	withdrawing=false
	selected_food.clear()
	sync_fridge()
	inventory("Heladera",0)
	if g.sheet:g.sheet.set_meta("reabrir",fridge)
func inventory(k,p):
	if k!="Heladera":withdrawing=false
	place=k
	if k=="Mochila":
		page=p
		backpack()
		return
	var all=state.stock.filter(func(s):return dest(s)==k)
	var a=[]
	for food in all:
		if food not in a:a.append(food)
	page=clampi(p,0,maxi(0,ceili(a.size()/8.)-1))
	panel(k+"  ·  "+str(all.size())+("   ·   Tocá para retirar" if k!="Mochila" else "   ·   Elegí un objeto"))
	for j in 2:
		var r=row(j)
		for s in a.slice(page*8+j*4,page*8+j*4+4):
			card(r,s,take_stack.bind(s) if k=="Heladera" else select.bind(s))
			stack_look(r.get_child(-1),s,all.count(s))
			if withdrawing and s in selected_food:r.get_child(-1).text+=" ✓"
	var bar=row(2)
	if page>0:btn(bar,"‹",inventory.bind(k,page-1))
	if k=="Heladera":
		if withdrawing:
			btn(bar,"Cancelar",fridge)
			btn(bar,"Retirar · "+str(selected_food.size()),withdraw,"a1edc6").disabled=selected_food.is_empty()
		else:
			for s in g.rooms.recipes:btn(bar,s,g.act.bind(s))
			btn(bar,"Mezclar",kitchen)
			btn(bar,"Elegir varios",begin_take,"9ee9c9")
			if state.plate=="limpio":btn(bar,"Guardar plato",store_dish)
	if a.size()>(page+1)*8:btn(bar,"›",inventory.bind(k,page+1))
	bar=row(3)
	if g.mora.position.z<3.25:
		for s in ["Mochila","Heladera","Freezer","Placard","Baño","Cocina","Alacena"]:
			if s!=k:btn(bar,s,inventory.bind(s,0))
	var end=row(4)
	btn(end,"Recetario",afternoon.book,"ffda95")
	if g.mora.position.z<3.25:btn(end,"Lavadero",afternoon.wash_menu,"acf1df")
	btn(end,"Cerrar",close,"b7f0d9")
func collect_dish():
	if state.plate!="limpio" or state.drying>0:return
	if afternoon.carrying() or g.held!="":
		g.say("Primero dejá lo que tenés en la mano")
		return
	if not beside_sink():
		close()
		g.tapped("Bacha",Vector2.ZERO)
		return
	state.collected=true
	refresh()
	g.save()
	g.say("Tocá la mesada para guardar")
	close()

func beside_sink():
	return not g.house.upper and g.mora.position.distance_to(c.sections.Bacha)<.83

func store_dish():
	if state.plate!="limpio":return
	if state.drying>0:
		g.say("Secando · "+str(ceili(state.drying))+" s")
		return
	if not state.collected:
		collect_dish()
		return
	if not beside_sink():
		close()
		g.tapped("Bacha",Vector2.ZERO)
		return
	close()
	state.plate="guardado"
	state.collected=false
	tray.reparent(c.h.items.Bacha)
	var motion=g.create_tween()
	motion.tween_property(cupboard,"position:x",.98,.32)
	motion.tween_property(tray,"position",Vector3(.51,.62,.74),.35)
	motion.parallel().tween_property(tray,"scale",Vector3.ONE*.62,.35)
	motion.tween_property(tray,"position:z",.24,.24)
	motion.tween_callback(refresh)
	motion.tween_property(cupboard,"position:x",.51,.32)
	g.save()
	g.say("¡Plato en la alacena!")

func drying_tick(dt):
	if state.drying>0:
		state.drying=maxf(0.,state.drying-dt)
		if state.drying==0:
			g.say("¡Vajilla seca! Tocá el escurridor")
			g.sound.play("clic")
			g.save()
	for i in drips.size():
		drips[i].visible=state.drying>i*.57
		if drips[i].visible:drips[i].position.y=.53-fposmod(g.time*.56+.12*i,.54)
	if state.collected:
		for arm in g.mora.limbs.slice(0,2):arm.rotation.x=-1.27

func umbrella():
	state.umbrella=not state.umbrella
	close()
func unpack():
	if g.mora.position.z>=3.25:return
	state.stock.append_array(state.bag)
	state.bag.clear()
	g.save()
	bag()
func select(s):
	if place!="Mochila":
		if s not in state.stock:return
		state.stock.erase(s)
		sync_fridge()
		state.bag.append(s)
		g.save()
		inventory(place,page)
		return
	panel(s)
	var shown=TextureRect.new()
	shown.texture=icon(s)
	shown.custom_minimum_size=Vector2(150,150)
	shown.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	shown.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row(0).add_child(shown)
	var r=row(2)
	var actions=[]
	if dest(s) in ["Heladera","Freezer"] or preload("res://acciones.gd").es_comida(s,g.world.flavors):actions.append([preload("res://acciones.gd").verbo(s),consume.bind(s),"ffdf9b"])
	if dest(s)=="Placard":actions.append(["Vestir",wear.bind(s),"ffcfe2"])
	if g.mora.position.z<3.25:actions.append(["Guardar",put.bind(s),"c8f0d2"])
	for a in actions:
		var b=btn(r,a[0],a[1],a[2])
		g.face.tile(b,Vector2(170,130),76,22)
	btn(row(4),"Volver",bag)
func wear(s):
	close()
	g.look.enter()
	g.look.choose(s)
func put(s):
	if s not in state.bag:return
	state.bag.erase(s)
	state.stock.append(s)
	g.save()
	bag()
func consume(s):
	if s not in state.bag:return
	state.bag.erase(s)
	g.save()
	snack(s)
func kitchen(p=0):
	if afternoon.d.recipe!="":afternoon.book();return
	if state.plate!="guardado":
		close()
		g.say({"servido":"¡A la mesa!","sucio":"Primero lavá el plato","limpio":"Guardá el plato desde la heladera"}[state.plate])
		return
	if cook>=0:return
	panel("Mi receta   ·   "+("Elegí dos ingredientes" if state.mix.is_empty() else " + ".join(state.mix)))
	var foods=state.stock.filter(func(s):return dest(s) in ["Heladera","Alacena"])
	for j in 2:
		var r=row(j)
		for s in foods.slice(p*8+j*4,p*8+j*4+4):card(r,s,ingredient.bind(s))
	var a=row(2)
	if p>0:btn(a,"‹",kitchen.bind(p-1))
	if foods.size()>(p+1)*8:btn(a,"›",kitchen.bind(p+1))
	if state.mix.size()==2:btn(a,"Cocinar",start_cook,"ffcc80")
	if state.mix.size():btn(a,"Devolver",cancel_mix)
	btn(row(3),"Recetario",afternoon.book)
	btn(row(4),"Cerrar",close)
func ingredient(s):
	if state.mix.size()<2:
		state.stock.erase(s)
		state.mix.append(s)
	kitchen()
func cancel_mix():
	state.stock.append_array(state.mix)
	state.mix.clear()
	kitchen()
func start_cook():
	close()
	cook=0.
	g.options("Revolvé y esperá el verde",["Servir ahora"])
	g.mora.pose("Comer",4.)
func serve():
	if cook<0:return
	g.tray.hide()
	if cook<2.:
		g.options("¡Un poquito más!",["Servir ahora"])
		return
	cook=-1.
	state.meal=state.mix.duplicate()
	state.mix.clear()
	state.plate="servido"
	refresh()
	g.say("¡A la mesa! Tocá el comedor")
	g.save()
func refresh():
	tray.rotation.y=0
	if state.plate!="limpio":state.drying=0.;state.collected=false
	tray.visible=state.plate!="guardado"
	var whole=state.plate=="servido" and round_food()!=""
	for n in tray.get_children():
		if n!=dish:n.visible=not whole
	if state.plate!="sucio":state.sink=0
	var target=rack if state.plate=="limpio" else (g.home.items.Bacha if state.sink else g.home.items.Comedor)
	if state.collected:target=g.mora
	if tray.get_parent()!=target:tray.reparent(target,false)
	tray.position=Vector3(0,.35,0) if target==rack else Vector3(0,1.16 if state.sink else .94,0)
	tray.rotation.z=1.32 if target==rack else 0.
	tray.scale=Vector3.ONE*(.73 if target==rack or state.sink else 1.)
	if state.collected:
		tray.position=Vector3(0,.54,.45)
		tray.scale=Vector3.ONE*.68
	for n in dish.get_children():n.free()
	if whole:
		# Una comida redonda entera, cortada en seis. Cada porción es una pieza aparte.
		var board=g.home.pod(dish,0,-.035,0,1.3,.06,1.3,"c98354")
		board.name="Tabla"
		for i in 6:
			if i>=6-state.slices:portion(dish,i).rotation.y=-i*TAU/6.
	elif afternoon.d.dirty_jar and state.plate in ["servido","sucio"]:
		glass=c.node(dish,0,0,0)
		var wall=g.home.box(glass,0,.23,0,.32,.46,.32,"96d7ed")
		wall.material_override=g.home.paint("99ddee55",.13)
		wall.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		g.home.box(glass,0,.026,0,.31,.052,.31,"92ced4")
		if state.plate=="servido":
			juice=g.home.box(glass,0,.22,0,.29,.35,.29,c.color(afternoon.d.blend[0]))
		elif state.sink>0:
			var jar=g.home.items.Batidora.get_node("Jarra")
			var duplicate_jar=jar.duplicate()
			dish.add_child(duplicate_jar)
			duplicate_jar.position=Vector3(-.34,.33,0)
			glass.position.x=.29
	elif state.plate=="servido" and state.meal.size()==2:
		for j in 4:c.fruit(dish,state.meal[j%2],.19*cos(j*PI/2),0,.18*sin(j*PI/2),.71)
	if state.plate=="sucio" and state.sink<4:
		for j in 6:g.home.pod(dish,.24*cos(j),.015,.24*sin(j),.085,.025,.093,"b36c40")
func eat():
	if slicing>0. or g.chef.active():return
	g.rise=g.furniture.front_of("Comedor")
	g.rest=true
	g.sitting=true
	g.mora.pose("Sentarse",999999.)
	g.mora.rotation.y=g.furniture.turn("Comedor",0.)
	g.mora.position=g.furniture.at("Comedor",Vector3(24.,.62,-3.12))
	if round_food()!="":
		g.look_at_mora(7.2)
		g.pitch=.52
		g.sight.keep=g.home.items.Comedor
		g.chef.play("Comer pizza",finish_pizza,Callable(),finish_pizza)
		return
	eating=4.

# La pizza se come de a una porción. Las que quedan esperan en la mesa.
var slicing=0.
var slice
var slice_from
func take_slice(i):
	for n in dish.get_children():
		if n.has_meta("porcion") and n.get_meta("porcion")==i:
			slice=n
			slice_from=n.global_position
			n.reparent(g.mora)
	slicing=2.2
	state.slices=maxi(0,state.slices-1)
	g.sound.play("madera")
	g.save()

func slice_tick(dt):
	if slicing<=0.:return
	var before=slicing
	slicing=maxf(0.,slicing-dt)
	var u=1.-slicing/2.2
	var m=g.mora
	var hand=Vector3(.0,.8+.02*sin(u*40.),.44)
	var lift=smoothstep(0.,.36,u)
	if is_instance_valid(slice):
		slice.position=m.to_local(slice_from).lerp(hand,lift)+Vector3.UP*.16*sin(PI*lift)
		# La punta queda hacia la boca.
		slice.rotation=Vector3(lerpf(0.,-.35,lift),lerp_angle(slice.rotation.y,TAU/12.-PI*.5,lift),0.)
		var bites=clampi(int((u-.4)/.18)+1,0,3) if u>.4 else 0
		slice.scale=Vector3.ONE*(1.-.24*bites)*lerpf(1.,.82,lift)
		if u>.4 and int((u-.4)/.18)!=int((1.-before/2.2-.4)/.18) or (u>=.4 and 1.-before/2.2<.4):
			g.sound.play("comer")
			g.world.food=minf(1.,g.world.food+.07)
	for i in 2:m.limbs[i].rotation.x=lerpf(-1.,-1.95,lift)
	for i in 2:m.limbs[i].rotation.z=(-.3 if i else .3)*lift
	m.head.rotation.x=.12+.1*sin(u*34.) if u>.4 else 0.
	for i in 4:
		if i>=cheese_threads.size():cheese_threads.append(c.h.box(self,0,0,0,.02,1.,.02,"ffe27a"))
		var thread=cheese_threads[i]
		thread.visible=u<.34 and round_food()=="Pizza de Mora" and is_instance_valid(slice)
		if thread.visible:
			var a=slice_from+Vector3(.05*(i-1.5),.05,.04*cos(i*2.))
			var b=slice.global_position+Vector3(.05*(i-1.5),0,0)
			var way=b-a
			thread.global_position=(a+b)*.5
			thread.scale=Vector3(.024-u*.05,maxf(.01,way.length()),.024-u*.05)
			if way.length()>.02:thread.quaternion=Quaternion(Vector3.UP,way.normalized())
	if slicing<=0. and is_instance_valid(slice):slice.queue_free();slice=null

var cheese_threads=[]
func finish_pizza():
	slicing=0.
	g.sight.keep=null
	for t in cheese_threads:t.hide()
	if is_instance_valid(slice):slice.queue_free();slice=null
	g.wake()
	g.autofocus()
	if state.slices<=0:
		state.plate="sucio"
		state.meal.clear()
		state.slices=6
		g.world.food=1.
		g.say("¡A lavar el plato!")
	else:g.say("Quedan "+str(state.slices)+" porciones")
	refresh()
	g.save()

# Porción triangular con borde, queso y salsa. Sirve para cualquier comida redonda.
var sectors={}
func sector(radius,low,high):
	var key=[radius,low,high]
	if sectors.has(key):return sectors[key]
	var tool=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rim=[]
	for i in 9:
		var a=.03+i*(TAU/6.-.06)/8.
		rim.append(Vector3(cos(a),0,sin(a))*radius)
	var top=Vector3(0,high,0)
	var low_v=Vector3(0,low,0)
	for i in 8:
		for v in [top,rim[i]+top,rim[i+1]+top]:tool.set_normal(Vector3.UP);tool.add_vertex(v)
	var loop=[Vector3.ZERO]+rim+[Vector3.ZERO]
	for i in loop.size()-1:
		var p=loop[i]
		var q=loop[i+1]
		var n=(q-p).cross(Vector3.UP).normalized()
		for v in [p+top,p+low_v,q+top,q+top,p+low_v,q+low_v]:tool.set_normal(n);tool.add_vertex(v)
	sectors[key]=tool.commit()
	return sectors[key]

# Capas de cada comida que se corta en triángulos: radio, piso, techo y color.
const REDONDAS={
	"Pizza de Mora":[[.6,0.,.085,"e09a4c"],[.51,.085,.1,"d5493c"],[.485,.1,.118,"ffd766"]],
	"Torta de frutillas":[[.52,0.,.14,"f0bd72"],[.525,.14,.18,"ff9fbe"],[.52,.18,.31,"f0bd72"],[.54,.31,.36,"fff4e6"]]}
func round_food():
	return state.meal[0] if state.meal.size()==2 and state.meal[0]==state.meal[1] and state.meal[0] in REDONDAS else ""

func portion(parent,i):
	var n=c.node(parent,0,0,0)
	n.set_meta("porcion",i)
	var kind=round_food()
	for part in REDONDAS.get(kind,REDONDAS["Pizza de Mora"]):
		var m=MeshInstance3D.new()
		m.mesh=sector(part[0],part[1],part[2])
		m.material_override=c.h.paint(part[3]).duplicate()
		m.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
		n.add_child(m)
	if kind=="Torta de frutillas":
		c.fruit(n,"Frutilla",.36*cos(.52),.33,.36*sin(.52),.62)
		for j in 3:c.h.pod(n,.47*cos(.2+j*.32),.38,.47*sin(.2+j*.32),.1,.08,.1,"ffb9cf")
		return n
	for j in 5:
		var a=.09+j*.215
		c.h.pod(n,.565*cos(a),.075,.565*sin(a),.13,.1,.13,"eaa95d")
	for j in 3:
		var a=[.3,.75,.52][j]
		var r=[.35,.37,.19][j]
		c.h.pod(n,r*cos(a),.122,r*sin(a),.125,.03,.125,"c93f34")
	c.h.pod(n,.42*cos(.52),.128,.42*sin(.52),.06,.02,.09,"6fae55")
	return n

func tick(dt):
	drying_tick(dt)
	if state.sink>=2:
		g.rooms.flow=.16
		g.rooms.water.scale.x=.061+.012*sin(g.time*17)
	sponge.position=Vector3(.23*sin(g.time*7),1.27,.13*cos(g.time*5)) if state.sink==3 else Vector3(.73,1.17,.15)
	c.tick(dt,self)
	afternoon.tick(dt)
	games.tick(dt)
	var p=g.mora.position
	var drive=travel!=0 and p.z>13.5 and not c.indoors(p)
	g.mora.boost=[1.,1.52,2.1][travel] if drive else 1.
	if g.mora.path.size() and (drive or g.mora.speed>4.2):g.mora.speed=3.65*g.mora.boost
	pause_button.visible=g.sheet==null and not g.furniture.preview
	bag_button.visible=pause_button.visible
	bag_button.position.x=g.hud.size.x-bag_button.size.x-35 if g.pad.left else 35
	bag_button.position.y=g.hud.size.y-bag_button.size.y-32
	speaker.visible=pause_button.visible and p.z>13.5 and not scanning
	if speaker.visible:
		var key=nearest()
		speaker.visible=key!=""
		if key!="":
			speaker.text=key if not key.begins_with("Banco") else "Banco"
			speaker.reset_size()
			speaker.position.x=g.hud.size.x-speaker.size.x-34
	if watching:
		if g.rooms.room!="Living" or g.rooms.channel==0:watching=false
		else:
			g.world.fun=minf(1.,g.world.fun+dt*.035)
			g.next_cat=g.time+2.
			g.luma.rotation.y=PI
	needs.visible=pause_button.visible and g.world.care
	for i in 3:
		var level=[g.world.energy,g.world.food,g.world.fun][i]
		meters[i].value=move_toward(meters[i].value,level*100,dt*99)
		var badge=meters[i].get_parent().get_child(0)
		badge.rotation=.1*sin(g.time*4+i) if level<.3 else 0.
		badge.scale=Vector2.ONE*(1.+(.12 if level<.3 else .027)*sin(g.time*3+i))
	if old_count!=state.basket.size():
		old_count=state.basket.size()
		for n in cart_goods.get_children():n.free()
		for i in mini(6,old_count):c.fruit(cart_goods,state.basket[i],.16*(i%3-1),0,.28*floori(i/3.)-.14,.67)
	if scanning and p.distance_to(c.sections.Caja)>2.2:
		scanning=false
		for item in c.checkout.get_children():item.free()
		afternoon.label.text=""
	if scanning and g.sheet==null:
		g.mora.rotation.y=0.
		elapsed+=dt
		c.checkout.position.x=1.48-elapsed*3.7
		if elapsed>=.8:
			elapsed=0.
			step+=1
			scan_item()
	if cook>=0 and g.sheet==null:
		if not g.tray.visible:g.options("Revolvé y esperá el verde",["Servir ahora"])
		cook+=dt
		if cook>9:
			cook=-1.
			state.stock.append_array(state.mix)
			state.mix.clear()
			g.tray.hide()
			g.say("¡Se pasó! Probemos otra vez")
		elif cook>2 and g.tray.visible and g.tray.get_child(0).text=="Servir ahora":
			g.tray.get_child(0).add_theme_stylebox_override("normal",g.skin("8cedb8" if cook<7 else "ffab83"))
			g.say("¡Listo! Serví antes de "+str(ceili(9.-cook)))
	slice_tick(dt)
	if eating>0:
		eating-=dt
		g.mora.limbs[0].rotation.x=-1.2-.77*sin(eating*TAU)
		g.mora.head.rotation.x=.19+.11*sin(eating*TAU)
		if afternoon.d.dirty_jar and is_instance_valid(glass) and is_instance_valid(juice):
			var sip=sin(PI*clampf((4.-eating)/4.,0.,1.))
			glass.global_position=dish.global_position.lerp(g.mora.to_global(Vector3(.06,.71,.42)),sip)
			glass.rotation.x=-.76*sip
			juice.scale.y=.35*maxf(.01,eating*.25)
			juice.position.y=.05+juice.scale.y*.5
			if ceili(eating)!=ceili(eating+dt):g.sound.play("agua")
		elif dish.get_child_count()>ceili(eating):
			dish.get_child(0).free()
			g.sound.play("comer")
		if eating<=0:
			state.plate="sucio"
			g.wake()
			state.meal.clear()
			g.world.food=1.
			refresh()
			g.say("¡A lavar el plato!")
			g.save()
func _input(e):
	if get_tree().paused and e is InputEventScreenTouch:g._input(e)
