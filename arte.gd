extends RefCounted
# Dibujos oficiales (disenos/) usados como iconos. Todo menú pide la imagen por el nombre de la acción.
const TABLA={"Interactuar":"interactuar_amigos","Amigos":"personas","Vestir":"vestir","Ropa":"remera","Decorar":"decorar","Editar":"martillo","Actividades":"actividades","Mascotas":"mascotas_plato","Luma":"huella","Jugar":"jugar","Comer y beber":"comer_beber","Comer y\nbeber":"comer_beber","Mapa":"mapa_pin","Casa":"casa_rosa","Mochila":"mochila","Ajustes":"ajustes","Sentarse":"sentarse","Descansar":"descansar","Siesta":"descansar","Sueño":"sueno","TV":"television","Leer":"leer","Charlar":"conversar","Con Luma":"huella_naranja","Acariciar":"corazon","Pelota":"deportes","Plaza":"juegos_infantiles","Mora":"mora_retrato","Comida":"cubiertos","Juego":"corazon"}
# Objetos dibujados en las láminas: cualquier lista, mochila, receta o góndola los muestra.
const OBJETOS={"Leche":"leche","Queso":"queso","Tomate":"tomates","Banana":"bananas","Manzana":"manzana","Pan":"pan_largo","Medialuna":"medialuna","Huevo":"huevos","Harina":"harina","Sal":"sal","Levadura":"levadura","Aceite":"aceite","Agua":"agua","Yogur":"yogur","Carne":"carne","Ensalada":"ensalada","Licuado":"batido","Pizza de Mora":"pizza","Torta de frutillas":"torta_frutillas","Galleta":"galletitas","Helado":"cucurucho","Champú":"jabon_liquido","Detergente":"limpieza","Osito":"osito","Pelota":"pelota","Libros":"libro","Paraguas":"paraguas","Foto":"camara","Pintar":"paleta_pintura"}
# Las texturas se guardan: un dibujo en pantalla necesita que alguien las conserve.
static var vistas={}
static func ver(path):
	if not vistas.has(path):vistas[path]=load(path)
	return vistas[path]
static func objeto(k):return ver("res://arte/objetos/"+OBJETOS[k]+".png") if OBJETOS.has(k) else null
static func icono(k):
	var parts=String(k)
	if not TABLA.has(parts):return null
	return ver("res://arte/iconos/"+TABLA[parts]+".png")
# Burbuja de la rueda: color con brillo, borde claro, dibujo grande y nombre con contorno.
static func burbuja(b,color,art,label,font,centre=Vector2.ZERO,dots=false):
	b.text=label
	b.icon=null
	for mode in ["normal","hover","pressed","focus","disabled"]:b.add_theme_stylebox_override(mode,StyleBoxEmpty.new())
	for mode in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:b.add_theme_color_override(mode,Color(0,0,0,0))
	b.clip_contents=false
	b.clip_text=true
	b.add_theme_font_size_override("font_size",8)
	var redraw=func():b.queue_redraw()
	b.button_down.connect(redraw)
	b.button_up.connect(redraw)
	b.draw.connect(func():
		var c=b.size*.5
		var r=b.size.x*.535
		var tint=Color(color)
		if b.is_pressed():tint=tint.lightened(.25)
		var toward=(centre-b.position-c).angle() if centre!=Vector2.ZERO else 0.
		var shape=func(rad,shift=Vector2.ZERO):
			var pts=PackedVector2Array()
			for i in 72:
				var a=TAU*i/72.
				var tip=pow(maxf(0.,cos(a-toward)),26.)*.07 if centre!=Vector2.ZERO else 0.
				pts.append(c+shift+Vector2.from_angle(a)*rad*(1.+tip))
			return pts
		b.draw_colored_polygon(shape.call(r*1.02,Vector2(0,r*.07)),Color("3a1f5c55"))
		b.draw_colored_polygon(shape.call(r),Color("ffffff").lerp(tint,.18))
		var inner=shape.call(r*.945)
		var shades=PackedColorArray()
		for p in inner:shades.append(tint.lightened(.24).lerp(tint.darkened(.1),clampf((p.y-c.y)/r*.5+.5,0.,1.)))
		b.draw_polygon(inner,shades)
		# Brillo superior.
		var shine=PackedVector2Array()
		for i in 25:shine.append(c+Vector2.from_angle(PI+PI*i/24.)*r*.86)
		for i in range(1,24):shine.append(c+Vector2(cos(TAU-PI*i/24.)*r*.86,sin(TAU-PI*i/24.)*r*.6))
		b.draw_colored_polygon(shine,Color(1,1,1,.13))
		var lines=label.split("\n")
		var size=int(r*(.29 if label.length()<11 else .25))
		var low=c.y+r*(.6 if lines.size()==1 else .44)
		if dots:
			for i in 3:
				b.draw_circle(c+Vector2((i-1)*r*.34,-r*.12),r*.135,Color("5a2f8a"))
				b.draw_circle(c+Vector2((i-1)*r*.34,-r*.12),r*.1,Color.WHITE)
		elif art:
			var space=Vector2(r*1.62,r*(1.16 if lines.size()==1 else .96))
			var s=minf(space.x/art.get_width(),space.y/art.get_height())
			var d=art.get_size()*s
			b.draw_texture_rect(art,Rect2(c+Vector2(-d.x*.5,-r*(.27 if lines.size()==1 else .34)-d.y*.5),d),false)
		for i in lines.size():
			var w=font.get_string_size(lines[i],HORIZONTAL_ALIGNMENT_LEFT,-1,size)
			var fit=minf(1.,r*1.72/maxf(1.,w.x))
			var fs=int(size*fit)
			var at=Vector2(c.x-w.x*fit*.5,low+i*size*.95)
			b.draw_string_outline(font,at+Vector2(0,2),lines[i],HORIZONTAL_ALIGNMENT_LEFT,-1,fs,int(fs*.42),Color("5a2f8a"))
			b.draw_string(font,at,lines[i],HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color.WHITE))
# Botón cuadrado lavanda de borde claro, como los de los costados de la lámina.
static func azulejo(g,c="e4dcff"):
	var s=g.skin(c)
	s.set_corner_radius_all(26)
	s.border_color=Color("ffffff")
	s.set_border_width_all(5)
	s.shadow_color=Color("4a2f8a66")
	s.shadow_size=7
	s.set_content_margin_all(7)
	return s
