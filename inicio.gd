extends RefCounted
var g
var root
var card
var status
var names=["Mora","Mariposa","Estrella","Caramelo"]
const BUILD=preload("res://version.gd")
func label(n,txt,font,c):
	var l=Label.new()
	l.text=txt
	l.add_theme_font_size_override("font_size",font)
	l.add_theme_color_override("font_color",Color(c))
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	n.add_child(l)
	return l
func install(game):
	g=game
	root=g.opening
	root.color=Color("33234c26")
	card=VBoxContainer.new()
	root.add_child(card)
	card.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	card.offset_left=76
	card.grow_vertical=Control.GROW_DIRECTION_BOTH
	card.add_theme_constant_override("separation",12)
	var stamp=label(root,BUILD.TEXT,19,"fff9eb")
	stamp.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	stamp.grow_horizontal=Control.GROW_DIRECTION_BEGIN
	stamp.grow_vertical=Control.GROW_DIRECTION_BEGIN
	stamp.offset_right=-34
	stamp.offset_bottom=-20
	stamp.add_theme_stylebox_override("normal",g.skin("493555df"))
	main()
func clear():
	for child in card.get_children():
		card.remove_child(child)
		child.queue_free()
func title(s):
	var l=label(card,s,47,"fff7e4")
	l.add_theme_color_override("font_outline_color",Color("663659"))
	l.add_theme_constant_override("outline_size",13)
func main():
	clear()
	title("El mundo de Mora")
	var sub=label(card,"✦    "+names[g.store.slot]+"    •    Una tarde en el barrio    ✦",22,"fff5da")
	sub.add_theme_stylebox_override("normal",g.skin("57395be5"))
	g.button(card,"Continuar" if FileAccess.file_exists(g.store.FILE) or g.store.read_save().size()>0 else "¡A jugar!",g.act.bind("Inicio"),"ffdd89")
	g.button(card,"Mis mundos",profiles,"fbc9d9")
	g.button(card,"Mi personaje",dress,"c2f1e1")
	g.button(card,"Ajustes",settings,"e9dfff")
	g.button(card,"Novedades y créditos",notes,"fff6e9")
func dress():
	g.act("Inicio")
	g.act("Ropa")
func profiles():
	clear()
	title("Mis mundos")
	for i in 4:
		var path="user://mora6_%d.json"%i
		if not FileAccess.file_exists(path):path="user://mora5_%d.json"%i
		if not FileAccess.file_exists(path):path="user://mora4_%d.json"%i
		var exists=FileAccess.file_exists(path) or (i==0 and (FileAccess.file_exists("user://mora3.json") or FileAccess.file_exists("user://mora2.json")))
		var text=names[i]+("   •   Jugar" if exists else "   •   Crear")
		g.button(card,text,select.bind(i),["ffd399","bedde9","efc0dd","beebca"][i])
	g.button(card,"Volver",main)
func select(i):
	if g.store.slot==i:g.act("Inicio");return
	g.save()
	var f=FileAccess.open("user://perfil.txt",FileAccess.WRITE)
	if not f:return
	f.store_string(str(i))
	f.close()
	g.get_tree().set_meta("continuar",true)
	g.get_tree().call_deferred("reload_current_scene")
func settings():
	clear()
	title("Ajustes")
	for pair in [["Gráficos   •   "+["Eco 30","Alta 60","Ultra 60","Cine 30"][g.quality],"Calidad"],["Música   •   %d %%"%int(g.tune*100),"Música"],["Efectos   •   %d %%"%int(g.fx*100),"Efectos"],["Mando   •   "+("Izquierda" if g.pad.left else "Derecha"),"Lado"],["Tamaño   •   %d %%"%int(g.pad.mult*100),"Tamaño"],["Cámara   •   %d %%"%int(g.sensitivity*100),"Sensibilidad"]]:
		g.button(card,pair[0],adjust.bind(pair[1]),"fff1dc").custom_minimum_size.y=66
	g.button(card,"Volver",main,"b2efcf")
func adjust(k):
	match k:
		"Lado":g.pad.left=not g.pad.left
		"Tamaño":g.pad.mult=.8 if g.pad.mult>1.11 else g.pad.mult+.2
		"Sensibilidad":g.sensitivity=.6 if g.sensitivity>=1.39 else g.sensitivity+.2
		_:g.act(k)
	g.pad.layout()
	g.save()
	settings()
func notes():
	clear()
	title("Una tarde en el barrio")
	for line in ["Caminá con el mando. Arrastrá el cielo para girar.","Tocá un objeto para acercarte y usarlo.","Poné muebles y tocá uno para volver a editarlo.","Tocá Mochila → Recetario para preparar pizza.","Para Mora, con amor de tu tío Alex  ♥","PBW   •   Godot Engine   •   godotengine.org/license"]:
		var l=label(card,line,20,"fff2e1")
		l.add_theme_stylebox_override("normal",g.skin("49355bef"))
	g.button(card,"Volver",main)
