extends RefCounted
# Aspecto común de todos los menús y del tablero principal.
const Arte=preload("res://arte.gd")
const LILA="8a63d2"
const TINTA="4c2b69"
var g
var side
var clock_label
var clock_icon
var timer_badge
var needs
var letter
var toast

func theme(window):
	var base=load("res://fuentes/Fredoka.ttf")
	letter=FontVariation.new()
	letter.base_font=base
	letter.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("wght"):560}
	var plain=ThemeDB.fallback_font
	if plain is FontVariation:plain=plain.fallbacks[0]
	# En la web no hay tipografías del sistema: todo signo usado tiene que venir en el juego.
	letter.fallbacks=[plain,load("res://fuentes/Simbolos.ttf")]
	# Como letra por defecto alcanza a todos los menús y también a los carteles del mundo.
	ThemeDB.fallback_font=letter
	ThemeDB.get_default_theme().default_font=letter

# Con el teléfono parado sobra alto: todo crece para dedos chicos.
func tall():return g!=null and g.hud!=null and g.hud.size.y>g.hud.size.x
func grow(box):return Vector2(box.x*1.2,box.y*1.62) if tall() else box

func pill(c):
	var s=StyleBoxFlat.new()
	s.bg_color=Color(c)
	s.set_corner_radius_all(40)
	return s

func panel_box(c,edge="ffffff"):
	var s=StyleBoxFlat.new()
	s.bg_color=Color(c)
	s.set_corner_radius_all(46)
	s.border_color=Color(edge)
	s.set_border_width_all(6)
	s.shadow_color=Color("3a1f5c66")
	s.shadow_size=14
	s.shadow_offset=Vector2(0,7)
	return s

# Botón con dibujo grande y palabra corta debajo.
func tile(b,box=Vector2(124,112),art=58,font=18):
	if tall():
		box=grow(box)
		art=int(art*1.6)
		font=int(font*1.45)
	b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
	b.add_theme_constant_override("icon_max_width",art)
	b.add_theme_constant_override("h_separation",0)
	b.add_theme_font_size_override("font_size",font)
	b.custom_minimum_size=box
	for mode in ["normal","hover","pressed","focus"]:
		var s=b.get_theme_stylebox(mode)
		if s is StyleBoxFlat:
			s.content_margin_left=8
			s.content_margin_right=8
			s.content_margin_top=8
			s.content_margin_bottom=5
	return b

func round_button(parent,k,fn,c,box=92):
	var b=g.button(parent,k,fn,c)
	b.text=""
	b.tooltip_text=k
	var drawn=Arte.icono(k)
	if drawn:b.icon=drawn
	for mode in ["normal","hover","pressed","focus"]:b.add_theme_stylebox_override(mode,Arte.azulejo(g,"ffdaa9" if mode=="pressed" else ("e4dcff" if k!="Cerrar" and k!="Listo" else c)))
	b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_constant_override("icon_max_width",int(box*.78))
	b.custom_minimum_size=Vector2(box,box)
	for mode in ["normal","hover","pressed","focus"]:
		var s=b.get_theme_stylebox(mode)
		s.set_corner_radius_all(int(box*.29))
		s.content_margin_left=6
		s.content_margin_right=6
	return b

# Cerrar y volver viven siempre en la misma esquina del cuadro, nunca entre las opciones.
func corner(k,fn):
	var b=round_button(g.sheet,k,fn,"ffc4cf" if k=="Cerrar" else "e3d3ff",104 if tall() else 78)
	var box=g.sheet.get_meta("caja")
	b.position=Vector2(box.end.x-b.custom_minimum_size.x*.72,box.position.y-b.custom_minimum_size.y*.28)
	return b

func install(game):
	g=game
	side=GridContainer.new()
	g.hud.add_child(side)
	side.add_theme_constant_override("h_separation",12)
	side.add_theme_constant_override("v_separation",12)
	for item in [["Mapa","Mapa","c8f0d2"],["Decorar","Decorar","ffd9a8"],["Ropa","Ropa","ffcfe2"],["Luma","Luma","ffe6a8"],["Amigos","Amigos","ffd0ea"],["Vista","Vista","c9ecff"],["Casa","Casa","e3d3ff"]]:
		round_button(side,item[0],g.act.bind(item[1]),item[2])
	var time=PanelContainer.new()
	g.hud.add_child(time)
	time.set_meta("reloj",true)
	time.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var box=g.skin(LILA)
	box.content_margin_top=7
	box.content_margin_bottom=7
	time.add_theme_stylebox_override("panel",box)
	var row=HBoxContainer.new()
	time.add_child(row)
	clock_icon=TextureRect.new()
	clock_icon.custom_minimum_size=Vector2(44,44)
	clock_icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	clock_icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(clock_icon)
	clock_label=Label.new()
	clock_label.add_theme_font_size_override("font_size",28)
	clock_label.add_theme_color_override("font_color",Color.WHITE)
	row.add_child(clock_label)
	timer_badge=preload("res://reloj_cocina.gd").new()
	g.hud.add_child(timer_badge)
	timer_badge.setup(g)
	layout()
	g.hud.resized.connect(layout)

var stood=null
# Al girar el teléfono, el menú abierto se rearma para la nueva forma o se cierra.
func turned():
	g.tray.hide()
	if g.furniture.preview:
		var bar=g.furniture.bar
		if is_instance_valid(bar):bar.columns=4 if tall() else bar.get_child_count()
		return
	if g.sheet==null or g.overlays.any(func(o):return o.active()):return
	if g.sheet.has_meta("reabrir"):
		var again=g.sheet.get_meta("reabrir")
		g.close_panel()
		again.call()
	elif g.get_tree().paused:
		g.close_panel()
		g.vida.pause_game()
	elif g.sheet.has_meta("caja"):g.close_panel()

func layout():
	if stood!=null and stood!=tall():
		stood=tall()
		turned.call_deferred()
	stood=tall()
	var wide=g.hud.size.x>g.hud.size.y
	side.columns=2 if wide else 1
	var box=92 if wide else 116
	for b in side.get_children():
		b.custom_minimum_size=Vector2(box,box)
		b.add_theme_constant_override("icon_max_width",int(box*.76))
	var width=side.columns*box+(side.columns-1)*12
	var left=not g.pad.left
	side.position=Vector2(26 if left else g.hud.size.x-width-26,118 if not left or not wide else 232)

func tick():
	if side==null:return
	var show=g.sheet==null and not g.furniture.preview and g.hud.visible and not g.vida.scanning
	side.visible=show
	timer_badge.visible=show and timer_badge.wanted()
	var time=clock_label.get_parent().get_parent()
	time.visible=show
	if not show:return
	layout()
	clock_label.text="%02d:%02d"%[int(g.hour),int(fmod(g.hour,1)*60)]
	clock_icon.texture=g.signs.get_icon("Lluvia" if g.rain else ("Nieve" if g.world.mode==1 else ("Día" if g.hour>=7 and g.hour<17 else ("Ocaso" if g.hour>=17 and g.hour<20 else "Noche"))))
	time.position=Vector2(g.hud.size.x-time.size.x-122,22)
	var wide=g.hud.size.x>g.hud.size.y
	g.top.offset_top=26 if wide else 170
	g.top.offset_bottom=g.top.offset_top+72
	timer_badge.position=Vector2((g.hud.size.x-timer_badge.size.x)*.5,112 if wide else 262)
	timer_badge.queue_redraw()
