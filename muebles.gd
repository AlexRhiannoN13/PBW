extends RefCounted
const Bounds=preload("res://limites.gd")
const LIST=["Butaca","Mesita","Planta","Lámpara","Peluche","Taza","Biblioteca","Banco","Maceta","Velador","Cama","Puf","Tostadora","Silla","Monitor","Canasto","Pesas","Patito","Casita","Bloques","Jarrón","Espejo","Farol","Perchero","Mesada","Alfombra redonda","Alfombra larga","Cómoda","Mesa ratona","Isla","Toallero","Cucha","Sillón","Baúl","Barra","Banqueta"]
const GROUPS={
	"Cocina":[34,35,24,29,12,20],"Comedor":[13,35,1,5,20,25],"Living":[32,0,28,25,6,3],"Dormitorio":[10,27,9,11,26,23],
	"Baño":[30,21,15,17,25,8],"Lavadero":[15,23,30,27,6],"Playroom":[19,33,4,11,25,14],"Gimnasio":[16,21,7,26],
	"Jardín":[7,8,22,2,13],"Piscina":[17,7,15,22],"Iluminación":[3,9,22],"Tecnología":[12,14],
	"Juguetes":[4,17,19],"Mascotas":[31,18,4,15],"Adornos":[2,8,20,21],"Accesorios":[23,21,15]}

const SIZES=[1.36,1.34,.65,.54,.42,.26,1.68,1.9,.58,.39,2.,.98,.81,.91,1.16,.83,1.,.44,1.45,.84,.42,.96,.56,1.4,1.34,3.,3.2,1.5,1.35,1.9,1.1,.95,2.05,1.15,3.7,.54]
# Fondo real de los que no son cuadrados. El resto usa su ancho.
const DEPTHS={6:.84,7:.84,24:1.,26:1.7,27:.72,28:.95,29:1.05,30:.5,32:1.05,33:.72,34:1.2}
# Se pisan: no frenan a nadie ni ocupan lugar para otros muebles.
const FLAT=[25,26]
# Altura del asiento y si mira hacia adelante: un toque corto se sienta.
const SEATS={0:.55,7:.55,10:.55,11:.6,13:.62,32:.58,35:.86}
const LIGHTS=[3,9,22]
# Muebles que invitan a una tarea de tareas.gd.
const CHORES={33:"Ordenar",15:"Ordenar",2:"Regar",8:"Regar",21:"Peinarse"}
var chore=""
# Cómo recibe la casa a Mora la primera vez: clase, x, z, giro en cuartos de vuelta, color.
const STARTER=[
	[25,13.9,-3.5,0,0],[32,9.0,-5.9,1,4],[0,16.1,-3.4,3,1],[28,13.9,-3.5,0,1],[3,16.9,-7.9,0,1],[6,16.6,-10.6,0,3],[8,7.2,.9,0,0],[33,16.7,.4,3,4],
	[34,24.,-8.,0,1],[35,22.8,-6.98,2,0],[35,23.6,-6.98,2,1],[35,24.4,-6.98,2,2],[35,25.2,-6.98,2,0],[26,24.,-9.9,0,1],
	[13,22.75,-3.16,0,1],[13,25.25,-3.16,0,2],[13,22.75,-.84,2,2],[13,24.,-.84,2,1],[13,25.25,-.84,2,0],[13,21.78,-2.,1,0],[13,26.22,-2.,3,1],
	[27,18.55,-3.6,1,1],[6,29.05,-2.2,3,2],[8,29.35,.4,0,0],
	[25,-12.,-7.4,0,1],[30,-9.,-11.6,0,3],[27,-6.9,-8.6,3,3],[15,-16.6,-10.6,0,1],[8,-7.1,-11.6,0,0],[11,-13.9,1.7,0,4],[21,-17.1,2.,1,3],
	[26,-24.,-8.2,0,3],[27,-29.0,-6.,1,1],[15,-27.6,-9.9,0,3],[30,-19.1,-6.6,3,4],[8,-19.0,-9.4,0,0],[7,-24.,-2.2,2,1],
	[27,4.7,-6.6,3,0],[33,4.6,-9.1,3,4],[31,2.1,-9.9,0,1],[9,-5.1,-9.2,0,1],[11,-4.2,.6,0,4]]
var fabrica={}
const EQUIPMENT={"Microondas":Vector2(1.34,1.),"Heladera":Vector2(1.51,1.48),"Bacha":Vector2(2.1,1.18),"Tabla":Vector2(2.1,1.18),"Batidora":Vector2(2.1,1.18),"Horno":Vector2(1.36,1.15)}
# Muebles de la casa que también se mueven y giran. Tamaño, frente y lugar original
# se miden al empezar, así que sumar otro es agregar su nombre.
const FIXED=["Cama","Sofá","Tele","Libros","Comedor","Bañera","Tocador","Lavadora"]
var fixed={}
var picking=false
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
var seat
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
		fabrica[k]=layout[k].duplicate()
	for k in FIXED:
		if not h.items.has(k):continue
		var n=h.items[k]
		var size=Vector2(1.6,1.)
		for pair in h.blocks:
			if pair[0]==n:size=pair[1].rotated(-n.global_rotation.y).abs()
		var front={"Cama":g.house.BED_HOME}.get(k,g.city.sections.get(k))
		if front==null:front=n.global_transform*Vector3(0,.055,size.y*.5+.54)
		fixed[k]={"size":size,"home":n.global_transform,"spot":[n.global_position.x,n.global_position.z,n.global_rotation.y],"front":front}
	apply_layout(layout)

# Lleva un punto pensado para el lugar original al lugar actual del mueble.
func at(k,p):
	if not fixed.has(k):return p
	return h.items[k].global_transform*(fixed[k].home.affine_inverse()*p)
func turn(k,angle):
	if not fixed.has(k):return angle
	return angle+h.items[k].global_rotation.y-fixed[k].spot[2]
func size_of(k):return EQUIPMENT[k] if EQUIPMENT.has(k) else fixed[k].size
func room_of(k):
	if EQUIPMENT.has(k):return Rect2(18.13,-12.68,11.74,15.7)
	var x=roundi(fixed[k].spot[0]/12.)*12.
	return Rect2(x-5.87,-12.68,11.74,15.7)
func front_of(k):
	if EQUIPMENT.has(k):return g.city.sections[k]
	return at(k,fixed[k].front)

func place_fixed(saved):
	var chosen=saved.get("fijos",{})
	if not chosen is Dictionary:chosen={}
	layout.fijos={}
	for k in fixed:
		var a=chosen.get(k)
		var fine=a is Array and a.size()==3 and a.all(func(x):return typeof(x) in [TYPE_FLOAT,TYPE_INT] and is_finite(x)) and room_of(k).has_point(Vector2(a[0],a[1]))
		if fine:layout.fijos[k]=a.duplicate()
		else:a=fixed[k].spot
		var n=h.items[k]
		var before=n.global_transform
		n.global_position=Vector3(a[0],n.global_position.y,a[1])
		n.global_rotation.y=a[2]
		if n.global_transform.is_equal_approx(before) and not fine:continue
		for pair in h.blocks:
			if pair[0]==n:pair[1]=fixed[k].size.rotated(a[2]).abs()
		g.city.sections[k]=front_of(k)

func apply_layout(saved):
	if not saved is Dictionary:return
	restore_surfaces(saved)
	saved=modern(saved)
	if fixed:place_fixed(saved)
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
		place_equipment(k,a)
	if g.decorado.h:g.decorado.fit()

# Lugares de fábrica de todas las versiones anteriores: builds 15 y 16 (tal cual y ya corridos
# por ampliar_partida) y builds 17 y 18. Si la cocina vuelve a cambiar, se suma acá el lugar viejo.
const OLD_KITCHEN={
	"Heladera":[[15.51,-2.16],[20.31,-2.16],[20.31,-11.76]],
	"Bacha":[[17.64,-2.33],[22.44,-2.33],[22.44,-11.93]],
	"Tabla":[[19.74,-2.33],[24.54,-2.33],[24.54,-11.93]],
	"Batidora":[[21.84,-2.33],[26.64,-2.33],[26.64,-11.93]],
	"Horno":[[23.38,-.95],[28.18,-.95],[29.18,-8.55]],
	"Microondas":[[17.83,2.49],[22.63,2.49]]}
# Cada equipo se mira por separado: lo que nadie movió pasa al lugar nuevo, lo movido se respeta.
func modern(saved):
	var fresh=saved.duplicate(true)
	for k in OLD_KITCHEN:
		var a=saved.get(k)
		if not a is Array or a.size()!=3 or not a.all(func(x):return typeof(x) in [TYPE_FLOAT,TYPE_INT]):continue
		if OLD_KITCHEN[k].any(func(p):return absf(a[0]-p[0])<.03 and absf(a[1]-p[1])<.03):fresh[k]=fabrica[k].duplicate()
	return fresh
func place_equipment(k,a):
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

# Tocar cualquier mueble para levantarlo.
func pick_mode():
	g.close_panel()
	picking=true
	g.say("Tocá el mueble que querés mover")

func movable(k):return EQUIPMENT.has(k) or fixed.has(k)

# Devuelve true si había un mueble para levantar en ese punto.
func lift(p,k):
	var chosen=picking
	picking=false
	var i=pick(p)
	if i<0 and k=="" and chosen:i=pick(p,true)
	if i>=0:begin(int(data[i].k),i);return true
	if not g.house.upper and movable(k):start_fixture(k);return true
	return false

# Barra de edición: solo dibujos, abajo, al alcance del pulgar.
func tools(keys,fn):
	bar=GridContainer.new()
	g.hud.add_child(bar)
	var big=g.face.tall()
	bar.columns=(3 if keys.size()==6 else 4) if big else keys.size()
	bar.add_theme_constant_override("h_separation",16)
	bar.add_theme_constant_override("v_separation",16)
	for k in keys:
		var b=g.face.round_button(bar,k,fn.bind(k),{"Listo":"a9ecc9","Cancelar":"ffc4cf","Girar":"d2f7e2"}.get(k,"ffffff"),150 if big else 98)
		b.set_meta("clave",k)
	var size=bar.get_combined_minimum_size()
	bar.anchor_left=.5
	bar.anchor_right=.5
	bar.anchor_top=1.
	bar.anchor_bottom=1.
	bar.offset_left=-size.x*.5
	bar.offset_right=size.x*.5
	bar.offset_bottom=-34
	bar.offset_top=-34-size.y
	g.vida.pause_button.hide()
	g.face.tick()

func tool(k):
	for b in bar.get_children():
		if b.get_meta("clave")==k:return b
	return null
func mark_grid():
	if tool("Grilla"):tool("Grilla").modulate=Color("9be8c0") if grid else Color.WHITE

func start_fixture(k,separate=false):
	solo=separate and k=="Microondas"
	support=-1
	g.close_panel()
	g.wake()
	g.free_cam=false
	g.follow=false
	var area=room_of(k)
	g.center=Vector3(area.get_center().x,.5,area.get_center().y)
	g.pitch=1.08
	g.yaw=0
	g.radius=30. if g.face.tall() else 20.
	equipment=k
	var source=h.items[k]
	preview=source.duplicate(0)
	h.add_child(preview)
	preview.global_transform=source.global_transform
	if solo:
		preview.get_node("Base").hide()
		for player in preview.find_children("*","AudioStreamPlayer3D",true,false):player.stop()
		original_base=source.get_node("Base").duplicate(0)
		h.add_child(original_base)
		original_base.global_transform=source.global_transform
		g.say("Elegí una mesada libre de la cocina")
	source.hide()
	marker=h.box(preview,0,.06,0,size_of(k).x+.12,.04,size_of(k).y+.12,"93efb4")
	for n in [g.pad,g.actions,g.top,g.tray]:n.hide()
	tools(["Girar","Grilla","Cancelar","Listo"],command)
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
	var size=size_of(equipment).rotated(preview.global_rotation.y).abs()
	var area=room_of(equipment)
	if fixed.has(equipment):
		# Se apoya contra la pared en vez de atravesarla.
		p.x=clampf(p.x,area.position.x+size.x*.5+.01,area.end.x-size.x*.5-.01)
		p.z=clampf(p.z,area.position.y+size.y*.5+.01,area.end.y-size.y*.5-.01)
		p.y=fixed[equipment].home.origin.y
		preview.position=p
	var footprint=Rect2(Vector2(p.x,p.z)-size*.5,size)
	valid=area.encloses(footprint)
	var goal=preview.global_transform*(fixed[equipment].home.affine_inverse()*fixed[equipment].front) if fixed.has(equipment) else preview.to_global(Vector3(0,.055,EQUIPMENT[equipment].y*.5+.54))
	if not h.allowed(goal,h.items[equipment],.31):valid=false
	if solo:
		if support<0:valid=false
		elif g.mora.graph.get_id_path(g.mora.near(g.mora.position),g.mora.near(goal)).is_empty():valid=false
	for pair in h.blocks:
		if pair[0]==h.items[equipment] or (solo and support>=0 and pair[0]==nodes[support]):continue
		var q=pair[0].global_position
		if footprint.intersects(Rect2(Vector2(q.x,q.z)-pair[1]*.5,pair[1])):valid=false
	for key in EQUIPMENT.keys()+fixed.keys():
		if key==equipment:continue
		var q=front_of(key)
		if footprint.grow(.35).has_point(Vector2(q.x,q.z)):valid=false
	for q in [g.mora.position,g.luma.position]:
		if footprint.grow(.3).has_point(Vector2(q.x,q.z)):valid=false
	for door in g.world.doors:
		var q=door[0].global_position
		if footprint.grow(.75).has_point(Vector2(q.x,q.z)):valid=false
	marker.material_override=h.paint("65e998" if valid else "ff435f")

func fixture_command(k):
	match k:
		"Girar":
			if solo:g.say("El frente sigue a la mesada");return
			preview.rotate_y(PI/2);move(preview.position);return
		"Grilla":grid=not grid;mark_grid();move(preview.position);return
		"Listo":
			if not valid:g.say("Buscá un lugar libre");return
			var old=layout.duplicate(true)
			var next=layout.duplicate(true)
			var place=[preview.global_position.x,preview.global_position.z,preview.global_rotation.y]
			if fixed.has(equipment):next.fijos[equipment]=place
			else:next[equipment]=place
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
			for target in EQUIPMENT.keys()+fixed.keys():
				var end=g.mora.near(front_of(target))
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
		25:
			h.pod(n,0,.012,0,3.,.05,3.,c).set_meta("alfombra",true)
			h.pod(n,0,.022,0,2.55,.05,2.55,cream)
			h.pod(n,0,.032,0,2.1,.05,2.1,c)
			for i in 14:h.pod(n,1.46*cos(i*TAU/14),.012,1.46*sin(i*TAU/14),.26,.05,.26,cream)
			h.pod(n,0,.045,0,.62,.05,.62,cream)
		26:
			h.box(n,0,.014,0,3.,.03,1.66,c)
			for i in 5:h.box(n,(i-2)*.58,.022,0,.2,.03,1.66,cream)
			for s in [-1,1]:
				for i in 8:h.box(n,1.55*s,.013,(i-3.5)*.21,.12,.02,.07,cream)
		27:
			h.box(n,0,.5,0,1.46,.82,.62,c)
			h.box(n,0,.94,0,1.56,.08,.7,wood)
			for s in [-1,1]:
				for t in [-1,1]:h.pod(n,.6*s,.06,.2*t,.12,.16,.12,wood)
				for i in 2:
					h.box(n,.36*s,.33+i*.36,.315,.64,.29,.03,cream)
					h.pod(n,.36*s,.33+i*.36,.35,.09,.09,.07,"f5b554")
			h.pod(n,-.45,1.1,0,.2,.26,.2,g.palette[(int(d.c)+2)%5])
			for i in 3:h.pod(n,-.45+.09*(i-1),1.31,0,.13,.14,.13,g.palette[(int(d.c)+i+1)%5])
			h.box(n,.32,1.12,-.05,.34,.3,.05,wood).rotation.x=-.16
			h.box(n,.32,1.12,-.02,.26,.22,.05,"b9e6f2").rotation.x=-.16
		28:
			for s in [-1,1]:
				for t in [-1,1]:h.box(n,.48*s,.17,.27*t,.09,.34,.09,wood)
			h.pod(n,0,.38,0,1.35,.13,.95,wood)
			h.pod(n,0,.42,0,1.22,.1,.84,cream)
			h.box(n,-.25,.49,.05,.34,.05,.26,c).rotation.y=.3
			h.box(n,-.24,.54,.05,.31,.05,.24,g.palette[(int(d.c)+1)%5]).rotation.y=-.1
			h.pod(n,.3,.53,-.05,.2,.18,.2,g.palette[(int(d.c)+3)%5])
			h.pod(n,.3,.66,-.05,.24,.18,.24,"81be84")
		29:
			h.box(n,0,.46,0,1.66,.86,.8,c)
			h.box(n,0,.93,0,1.9,.1,1.02,wood)
			for i in 3:
				h.box(n,(i-1)*.53,.47,.41,.46,.66,.03,cream)
				h.pod(n,(i-1)*.53,.7,.44,.13,.05,.05,"f5b554")
			h.pod(n,.52,1.03,0,.56,.18,.5,cream)
			for i in 4:h.pod(n,.52+.12*cos(i*1.7),1.13,.12*sin(i*1.7),.19,.19,.19,["f0644f","ffc94d","93cf6a","f79b4b"][i])
			h.box(n,-.42,1.,.05,.5,.04,.34,"e7b06d")
		30:
			for s in [-1,1]:h.box(n,.48*s,.75,0,.08,1.5,.4,wood)
			for i in 4:
				h.box(n,0,.18+i*.42,0,1.,.05,.42,wood)
				for j in 3:h.pod(n,-.3+j*.3,.3+i*.42,0,.27,.2,.36,g.palette[(i+j+int(d.c))%5] if (i+j)%4 else cream)
		31:
			h.pod(n,0,.14,0,.95,.3,.86,c)
			h.pod(n,0,.22,.03,.66,.2,.58,cream)
			for s in [-1,1]:
				h.pod(n,.3*s,.31,-.27,.22,.26,.12,c)
				h.pod(n,.3*s,.32,-.22,.12,.15,.08,cream)
		32:
			for s in [-1,1]:
				for t in [-1,1]:h.box(n,.82*s,.12,.32*t,.12,.24,.12,wood)
			h.pod(n,0,.36,0,2.,.42,1.,c)
			h.pod(n,0,.74,-.38,1.96,.86,.36,c)
			for s in [-1,1]:
				h.pod(n,.9*s,.56,.02,.3,.5,.96,c)
				h.pod(n,.42*s,.53,.08,.84,.24,.72,cream)
				h.pod(n,.55*s,.74,-.16,.42,.4,.18,g.palette[(int(d.c)+2)%5]).rotation.z=.2*s
		34:
			# Isla con mesada tipo barra: el vuelo de adelante deja lugar a las banquetas.
			h.box(n,0,.46,-.16,3.4,.88,.72,c)
			h.box(n,0,.06,-.16,3.3,.12,.66,wood)
			h.box(n,0,.95,0,3.7,.11,1.2,wood)
			h.box(n,0,1.015,0,3.62,.03,1.12,cream)
			for i in 5:
				h.box(n,(i-2)*.67,.47,-.53,.6,.68,.03,cream)
				h.pod(n,(i-2)*.67,.72,-.56,.14,.05,.05,"f5b554")
				h.box(n,(i-2)*.67,.49,.21,.6,.66,.03,cream)
			for s in [-1,1]:h.box(n,1.66*s,.46,.38,.14,.92,.14,wood)
			h.pod(n,-1.3,1.11,-.1,.6,.2,.5,g.palette[(int(d.c)+2)%5])
			for i in 5:h.pod(n,-1.3+.14*cos(i*1.3),1.22,-.1+.12*sin(i*1.3),.19,.19,.19,["f0644f","ffc94d","93cf6a","f79b4b","ffe07a"][i])
			h.box(n,-.35,1.05,-.1,.62,.04,.4,"e7b06d")
			for i in 3:h.pod(n,-.48+i*.14,1.12,-.1,.13,.15,.22,"f2b760")
			h.pod(n,1.35,1.13,-.1,.36,.26,.36,cream)
			h.pod(n,1.35,1.28,-.1,.4,.06,.4,g.palette[(int(d.c)+3)%5])
		35:
			for s in [-1,1]:
				for t in [-1,1]:h.box(n,.17*s,.37,.17*t,.055,.74,.055,wood)
			for t in [-1,1]:h.box(n,0,.26,.17*t,.36,.045,.045,cream)
			h.pod(n,0,.78,0,.54,.17,.54,c)
			h.pod(n,0,1.,-.21,.5,.4,.1,c)
		33:
			h.box(n,0,.28,0,1.1,.5,.64,c)
			h.pod(n,0,.55,0,1.15,.36,.7,wood)
			h.box(n,0,.5,.33,.16,.2,.05,"f5b554")
			for s in [-1,1]:h.box(n,.38*s,.29,.33,.1,.5,.04,cream)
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
			l.light_energy=.45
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
	if k!=24:weld(n)
	n.position=Vector3(d.x,d.y,d.z)
	n.rotation.y=d.r
	return n
# Una casa llena de muebles no puede costar cientos de dibujos por cuadro:
# las piezas del mismo material se sueldan en una sola malla.
func weld(n):
	var groups={}
	for part in n.get_children():
		if part is MeshInstance3D and part.get_child_count()==0 and part.material_override:
			groups.get_or_add([part.material_override,part.cast_shadow],[]).append(part)
	for key in groups:
		if groups[key].size()<2:continue
		var tool=SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		for part in groups[key]:
			for i in part.mesh.get_surface_count():tool.append_from(part.mesh,i,part.transform)
			part.free()
		var one=MeshInstance3D.new()
		one.mesh=tool.commit()
		one.material_override=key[0]
		one.cast_shadow=key[1]
		n.add_child(one)

func footprint(d):
	var w=SIZES[int(d.k)]
	return Vector2(w,DEPTHS.get(int(d.k),w)).rotated(d.r).abs()

# Sólo en partidas nuevas. Lo que no entre en un mundo distinto se saltea.
func furnish():
	data.clear()
	for s in STARTER:data.append({"k":s[0],"x":s[1],"y":.01,"z":s[2],"r":s[3]*PI/2,"c":s[4],"upper":false})
	refresh()

# Un toque usa el mueble. Dejarlo apretado lo levanta.
func usable(i):return i>=0 and (SEATS.has(int(data[i].k)) or int(data[i].k) in LIGHTS or CHORES.has(int(data[i].k))) and not g.house.upper
func use(i):
	var n=nodes[i]
	var k=int(data[i].k)
	if k in LIGHTS:
		for l in n.find_children("*","OmniLight3D",true,false):l.visible=not l.visible
		g.sound.play("clic")
		return
	g.wake()
	var front=n.global_transform*Vector3(0,0,footprint(data[i]).rotated(-n.rotation.y).abs().y*.5+.4)
	front.y=.055
	if not g.mora.go(front):g.say("Despejá el camino");return
	seat=n
	chore=CHORES.get(k,"")
	g.busy="Tarea" if chore!="" else "Asiento"

func sit():
	if not is_instance_valid(seat) or not nodes.has(seat):return
	var k=int(data[nodes.find(seat)].k)
	g.rise=g.mora.position
	g.sitting=true
	g.rest=true
	g.mora.position=seat.global_transform*Vector3(0,SEATS[k],.08)
	g.mora.rotation.y=seat.global_rotation.y
	g.mora.pose("Sentarse",999999)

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
		if w>.5 and int(d.k) not in FLAT and not d.get("upper",false):h.blocks.append([n,footprint(d)])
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
	g.modal("4a2f6a8c")
	g.sheet.set_meta("reabrir",catalog)
	var big=g.face.tall()
	var high=1080. if big else 640.
	var y=g.hud.size.y*.5-high*.5
	var back=Panel.new()
	g.sheet.add_child(back)
	back.position=Vector2(g.hud.size.x*.5-(520. if big else 610.),y)
	back.size=Vector2(1040. if big else 1220.,high)
	back.add_theme_stylebox_override("panel",g.face.panel_box(g.face.LILA))
	# Un dibujo por ambiente. El nombre del elegido queda arriba.
	var name=Label.new()
	name.text=GROUPS.keys()[page]
	name.add_theme_font_size_override("font_size",46 if big else 32)
	name.add_theme_color_override("font_color",Color.WHITE)
	g.line(g.sheet,y+18).add_child(name)
	var row
	var across=8
	for j in 2:
		row=g.line(g.sheet,y+(104 if big else 78)+j*(118 if big else 96))
		for i in range(j*across,(j+1)*across):
			g.face.round_button(row,GROUPS.keys()[i],toggle.bind(i),"ffce79" if page==i else "ffffff",108 if big else 88)
	var shelf_y=y+(368 if big else 282)
	row=g.line(g.sheet,shelf_y)
	var shown=0
	for i in GROUPS.values()[page]:
		if big and shown==3:row=g.line(g.sheet,shelf_y+254)
		shown+=1
		var b=g.button(row,"",begin.bind(i),"fff6ff")
		var wide=300. if big else 176.
		b.custom_minimum_size=Vector2(wide,236 if big else 202)
		var vp=SubViewport.new()
		vp.size=Vector2i(210,184) if big else Vector2i(168,156)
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
		var elevation=[.68,.4,.6,1.,.35,.15,1.,.67,.67,.4,.6,.35,.31,.69,.54,.43,.23,.23,.74,.4,.47,.89,.95,.93,.51,.1,.1,.62,.35,.6,.8,.25,.55,.4,.6,.55][i]
		cam.position=Vector3(2.,1.46,4.)
		cam.look_at(Vector3.UP*elevation)
		cam.projection=Camera3D.PROJECTION_ORTHOGONAL
		cam.size=maxf(SIZES[i]*1.45,elevation*2.55)
		var img=TextureRect.new()
		b.add_child(img)
		img.mouse_filter=Control.MOUSE_FILTER_IGNORE
		img.texture=vp.get_texture()
		img.position=Vector2((wide-vp.size.x)*.5,6)
		img.size=vp.size
		var label=Label.new()
		b.add_child(label)
		label.text=LIST[i]
		label.position=Vector2(0,188 if big else 157)
		label.size=Vector2(wide,36)
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size",30 if big else 23)
		label.add_theme_color_override("font_color",Color("583457"))
	row=g.line(g.sheet,y+high-(150 if big else 116))
	for item in [["Mover",pick_mode,"99e0cc"],["Paredes",design,"f9c5cf"],["Alfombra",rug,"e9d8ff"],["Deshacer",finish_menu.bind("Deshacer"),"ffffff"],["Rehacer",finish_menu.bind("Rehacer"),"ffffff"],["Listo",finish_menu.bind("Listo"),"a9ecc9"]]:
		g.face.round_button(row,item[0],item[1],item[2],124 if big else 96)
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
	var keys=["Girar","Color","Acabado","Grilla","Copiar","Quitar","Cancelar","Listo"]
	if index<0:keys=keys.filter(func(k):return k not in ["Copiar","Quitar"])
	tools(keys,command)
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
		for x in g.house.PASOS:
			if abs(p.x-x)<1. and abs(p.z)<1.8:valid=false
		if abs(p.x-9.6)<1.4 and p.z>1.6:valid=false
	if w<.5:
		for j in nodes.size():
			var n=nodes[j]
			if n!=skip and data[j].get("upper",false)==g.house.upper and int(data[j].k) in [1,10] and p.distance_to(n.position)<.56:
				p.y=.83 if data[j].k==1 else .71
				valid=true
	for j in nodes.size():
		if j==current or data[j].get("upper",false)!=g.house.upper:continue
		if int(data[j].k) in FLAT:continue
		if p.distance_to(nodes[j].position)<.27:valid=false
		if g.house.upper and abs(p.y-nodes[j].position.y)<.5:
			var margin=(w+SIZES[int(data[j].k)])*.5
			if abs(p.x-data[j].x)<margin and abs(p.z-data[j].z)<margin:valid=false
	if int(draft.k) in FLAT:
		# Una alfombra va debajo de todo: sólo tiene que entrar en el ambiente.
		var size=footprint(draft)
		var x=roundi(p.x/12.)*12.
		valid=Rect2(x-5.87,-12.68,11.74,15.7).encloses(Rect2(Vector2(p.x,p.z)-size*.5,size)) if p.z<3.2 and not g.house.upper else Bounds.inside(p,w*.5)
	if int(draft.k) not in FLAT and abs(p.x-1)<3.75+w*.5 and abs(p.z-8)<2.77+w*.5:valid=false
	for door in g.world.doors:
		var delta=p-door[0].global_position
		if int(draft.k) not in FLAT and not g.house.upper and abs(delta.z)<1.05+w*.5 and abs(delta.x)<.86+w*.5:valid=false
	if int(draft.k) not in FLAT and abs(p.z)<.95 and abs(wrapf(p.x,-6.,6.))>4.9:valid=false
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
	if width<=.5 or int(draft.k) in FLAT:return true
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
	h.blocks.append([preview,footprint(draft)])
	var points=[g.house.FOOT,Vector3(-3.65,.055,-5.4)]
	for k in EQUIPMENT.keys()+["Lavadora","Tendedero"]:points.append(g.city.sections[k])
	for k in fixed:points.append(front_of(k))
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
		"Girar":
			draft.r=wrapf(draft.r+PI/2,0,TAU)
			remake()
			var end=preview.rotation.y
			preview.rotation.y=end-PI/2
			preview.create_tween().tween_property(preview,"rotation:y",end,.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			g.sound.play("clic")
			return
		"Grilla":grid=not grid;mark_grid();move(preview.position);return
		"Copiar":
			nodes[current].show()
			current=-1
			tool("Copiar").hide()
			tool("Quitar").hide()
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
func pick(p,rugs=false):
	var ray=g.cam.project_ray_origin(p)
	var dir=g.cam.project_ray_normal(p)
	var best=INF
	var result=-1
	for i in nodes.size():
		if data[i].get("upper",false)!=g.house.upper:continue
		# Caminar sobre una alfombra no la edita: se levanta apretando o con Mover.
		if int(data[i].k) in FLAT and not rugs:continue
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
