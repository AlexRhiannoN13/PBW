extends Control
# Cocinar con las manos. Cada paso de cualquier receta se juega con un gesto.
# PASOS traduce el nombre del paso a un gesto. Un paso desconocido usa "llevar",
# así que una receta nueva funciona sin tocar este archivo.
const PASOS={
	"Harina":{"g":"echar","cosas":["Harina"]},
	"Agua y levadura":{"g":"echar","cosas":["Agua","Levadura"]},
	"Sal, aceite y huevo":{"g":"echar","cosas":["Sal","Aceite","Huevo"]},
	"Volcar fruta":{"g":"echar","cosas":["*fruta"],"en":"jarra"},
	"Agregar líquido":{"g":"echar","cosas":["*líquido"],"en":"jarra"},
	"Agregar fideos":{"g":"echar","cosas":["Fideos","Fideos","Fideos"],"en":"olla"},
	"Armar el pan":{"g":"echar","cosas":["Pan","Carne"],"en":"plato"},
	"Masa de torta":{"g":"echar","cosas":["Harina","Huevo","Leche"]},"Al molde":{"g":"llevar","cosa":"masa","a":"bandeja"},"Hornear torta":{"g":"perilla","con":"horno"},
	"Crema":{"g":"pintar","base":"torta"},"Frutillas":{"g":"espolvorear","con":"Frutilla"},"Cortar la torta":{"g":"cortar","cosa":"torta"},
	"Mezclar":{"g":"revolver"},"Batir":{"g":"revolver"},
	"Amasar":{"g":"amasar"},"Estirar":{"g":"estirar"},
	"Dejar levar":{"g":"llevar","cosa":"trapo","a":"masa"},
	"Salsa":{"g":"pintar"},"Tomate y salsa":{"g":"pintar","base":"Hamburguesa"},
	"Queso":{"g":"espolvorear"},
	"Cortar":{"g":"cortar"},"Cortar tomate":{"g":"cortar","cosa":"Tomate"},"Cortar y servir":{"g":"cortar","cosa":"pizza"},
	"Lavar":{"g":"frotar"},"Dar vuelta":{"g":"voltear"},
	"Abrir horno":{"g":"puerta","abre":true},"Cerrar horno":{"g":"puerta","abre":false},
	"Abrir tapa":{"g":"llevar","cosa":"tapa","a":"mesa"},"Cerrar tapa":{"g":"llevar","cosa":"tapa","a":"jarra"},
	"Hornear":{"g":"perilla","con":"horno"},"Encender fuego":{"g":"perilla","con":"fuego"},"Hervir":{"g":"perilla","con":"olla"},
	"Cocer":{"g":"revolver","en":"olla"},"Licuar":{"g":"perilla","con":"jarra"},
	"Dorar":{"g":"llevar","cosa":"Carne","a":"sarten"},"Cocinar el otro lado":{"g":"perilla","con":"sarten"},
	"A la sartén":{"g":"llevar","cosa":"jarra","a":"sarten"},"Congelar":{"g":"llevar","cosa":"fuente","a":"heladera"},
	"A la bandeja":{"g":"llevar","cosa":"pizza","a":"bandeja"},"Meter pizza":{"g":"llevar","cosa":"pizza","a":"horno"},"Retirar":{"g":"llevar","cosa":"pizza","a":"mesa"},
	"Retirar fruta":{"g":"llevar","cosa":"*fruta","a":"mesa"},
	"Colocar sartén":{"g":"llevar","cosa":"sarten","a":"fuego"},"Llenar olla":{"g":"llevar","cosa":"Agua","a":"olla"},"Colocar olla":{"g":"llevar","cosa":"olla","a":"fuego"},
	"Escurrir":{"g":"llevar","cosa":"olla","a":"colador"},
	"Servir":{"g":"llevar","cosa":"*plato","a":"plato"},"Servir en vaso":{"g":"llevar","cosa":"jarra","a":"vaso"}}
var tareas=preload("res://tareas.gd").new()
var task=null
var effort=0.
var g
var step=""
var info={}
var done
var progress=0.
var finished=0.
var idle=0.
var clock=0.
var finger=-1
var point=Vector2.ZERO
var before=Vector2.ZERO
var grabbed=-1
var things=[]
var sparks=[]
var marks=[]
var turn=0.
var squash=0.
var travel=0.
var fly=-1.
var stroke=0.
var helper=false
var card=Rect2()
var center=Vector2.ZERO
var unit=1.
var sheet

func open_step(name,after):
	task=null
	begin(name,PASOS.get(name,{"g":"llevar","cosa":"*plato","a":"plato"}),after)

# Juega una tarea completa de tareas.gd. "each" recibe el número de paso terminado.
func play(name,after=Callable(),each=Callable(),dropped=Callable()):
	task={"name":name,"steps":tareas.TAREAS[name].pasos,"i":0,"after":after,"each":each,"dropped":dropped,"low":tareas.TAREAS[name].get("abajo",false)}
	next_step()

func next_step():
	var s=task.steps[task.i]
	begin(s[0],s[1],func():
		if task.each.is_valid():task.each.call(task.i)
		task.i+=1
		if task.i<task.steps.size():next_step();return
		var after=task.after
		task=null
		if after.is_valid():after.call())

func low():return active() and task!=null and task.low
func doing(name):return active() and task!=null and task.name==name

func begin(name,recipe,after):
	var d=g.vida.afternoon.d
	tareas.c=self
	tareas.g=g
	step=name
	done=after
	info=recipe.duplicate(true)
	effort=0.
	progress=0.
	finished=0.
	idle=.9
	finger=-1
	grabbed=-1
	things.clear()
	sparks.clear()
	marks.clear()
	turn=0.
	squash=0.
	travel=0.
	fly=-1.
	helper=false
	if get_parent():get_parent().remove_child(self)
	g.close_panel()
	g.modal("4a2f6a00" if task!=null and task.low else "4a2f6a96")
	sheet=g.sheet
	sheet.set_meta("cocina",true)
	sheet.add_child(self)
	place()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	match info.g:
		"echar":
			var list=[]
			for s in info.cosas:
				if s=="*prenda":list.append(garment())
				elif s=="*fruta":list.append_array(d.blend.slice(0,-1))
				elif s=="*líquido":list.append(d.blend[-1])
				else:list.append(s)
			for i in list.size():things.append({"k":list[i],"p":Vector2((i-(list.size()-1)*.5)*50.,-62.) if list.size()<5 else Vector2((i%3-1)*54.,-76.+48.*floori(i/3.)),"in":false})
		"pintar":
			for x in range(-3,4):
				for y in range(-3,4):
					if Vector2(x,y).length()<3.3:marks.append({"p":Vector2(x,y)*17.,"ok":false})
		"cortar":
			for i in 4:marks.append({"p":Vector2((i-1.5)*24.,0),"ok":false})
		"frotar":
			for i in 9:marks.append({"p":Vector2.from_angle(i*2.4)*(12.+i*4.6),"ok":false})
		"llevar":things.append({"k":garment() if info.cosa=="*prenda" else info.cosa,"p":Vector2(-56,18),"in":false})
	tareas.begin()
	queue_redraw()

func active():return is_instance_valid(sheet) and sheet==g.sheet and step!=""

func leave():
	var dropped=task.dropped if task!=null and finished<=0 else Callable()
	if finished<=0:task=null
	step=""
	if get_parent():get_parent().remove_child(self)
	sheet=null
	g.close_panel()
	if dropped.is_valid():dropped.call()

func garment():
	var k=g.vida.afternoon.d.garment
	return "Buzo" if k in ["","Pijama"] else k

func subject():
	# Dibujo de lo que se está preparando.
	var d=g.vida.afternoon.d
	var k=info.get("cosa","")
	if k=="*fruta" or k=="":k=d.blend[0] if d.recipe=="Licuado" else ("Frutilla" if d.recipe=="Ensalada" else "masa")
	if k=="*plato":k=d.recipe
	if k=="*cosecha":k=tareas.crop()
	return k

func gain(amount):
	if finished>0:return
	progress=minf(1.,progress+amount)
	idle=0.
	if progress>=.999:win()

func win():
	progress=1.
	finished=.001
	finger=-1
	grabbed=-1
	g.sound.play("timbre")
	for i in 22:sparks.append({"p":Vector2(randf_range(-20,20),randf_range(-10,20)),"v":Vector2.from_angle(randf()*TAU)*randf_range(50,130),"t":randf_range(.5,.9),"c":["ffd257","ff8fb7","8be0c4","b39cf5"][i%4]})

func puff(p,color,n=6):
	for i in n:sparks.append({"p":p,"v":Vector2.from_angle(randf()*TAU)*randf_range(15,45),"t":randf_range(.25,.5),"c":color})

# Luma termina el paso si cuesta.
func assist():
	if active() and finished<=0:helper=true

func to_local_point(p):return (p-center)/unit

func handle(e):
	if not active():return false
	var mouse=e is InputEventMouseButton or e is InputEventMouseMotion
	if mouse and e.device==-1:return true
	var moving=e is InputEventScreenDrag or e is InputEventMouseMotion
	if not mouse and not moving and not e is InputEventScreenTouch:return false
	var id=999 if mouse else e.index
	if not moving and e.pressed:
		if finished>0:return true
		if close_button().distance_to(e.position)<46.:leave();return true
		if luma_button().distance_to(e.position)<62.:assist();return true
		if finger>=0:return true
		finger=id
		point=to_local_point(e.position)
		before=point
		stroke=0.
		down()
	elif id==finger:
		if moving:
			before=point
			point=to_local_point(e.position)
			drag()
		else:
			up()
			finger=-1
	return true

func down():
	idle=0.
	tareas.down()
	match info.g:
		"echar","llevar":
			for i in things.size():
				if not things[i]["in"] and things[i].p.distance_to(point)<30.:grabbed=i;return
		"amasar":
			if point.length()<72.:
				squash=1.
				puff(point,"fff4d8")
				g.sound.play("clic")
				gain(1./9.)
		"espolvorear":sprinkle()

func drag():
	var delta=point-before
	stroke+=delta.length()
	tareas.drag()
	match info.g:
		"echar","llevar":
			if grabbed>=0:things[grabbed].p=point
		"revolver","perilla":
			if point.length()>9. and before.length()>9.:
				var a=angle_difference(before.angle(),point.angle())
				turn+=a
				gain(absf(a)/(TAU*(4.5 if info.g=="revolver" else .8)))
				if fmod(travel+absf(a),1.6)<travel:g.sound.play("clic")
				travel=fmod(travel+absf(a),1.6)
		"estirar":
			travel+=delta.length()
			gain(delta.length()/760.)
		"pintar":
			for m in marks:
				if not m.ok and m.p.distance_to(point)<23.:
					m.ok=true
					gain(1.12/marks.size())
		"espolvorear":
			if stroke>16.:stroke=0.;sprinkle()
		"cortar":
			if stroke>46.:
				var best=null
				for m in marks:
					if not m.ok and (best==null or absf(m.p.x-point.x)<absf(best.p.x-point.x)):best=m
				if best:
					best.ok=true
					squash=1.
					stroke=-1000.
					g.sound.play("madera")
					puff(best.p,"ffffff",4)
					gain(1.001/marks.size())
		"frotar":
			for m in marks:
				if not m.ok and m.p.distance_to(point)<20.:
					m.ok=true
					puff(m.p,"c8f3ff",5)
					gain(1.001/marks.size())
			if randf()<.4:puff(point,"e9fbff",1)
		"voltear":
			if before.y-point.y>0:travel+=before.y-point.y
			if travel>42. and fly<0.:fly=0.;g.sound.play("madera")
		"puerta":
			var way=1. if info.abre else -1.
			gain(maxf(0.,delta.y*way)/75.)

func up():
	if grabbed>=0:
		var thing=things[grabbed]
		var goal=Vector2(0,34) if info.g=="echar" else Vector2(54,18)
		# Un toque alcanza: el ingrediente salta solo. Arrastrarlo también vale.
		if thing.p.distance_to(goal)<52. or stroke<7.:
			thing["in"]=true
			thing.from=thing.p
			thing.t=0.
		grabbed=-1
	if stroke<0.:stroke=0.

func sprinkle():
	if point.length()>58.:return
	for m in marks:
		if m.p.distance_to(point)<9.:return
	marks.append({"p":point,"ok":true,"a":randf()*TAU})
	g.sound.play("clic")
	gain(1./14.)

func auto(dt):
	# Repite el gesto real, con un dedo imaginario.
	idle=0.
	if tareas.own():tareas.auto(dt);return
	match info.g:
		"echar","llevar":
			for t in things:
				if not t["in"]:t["in"]=true;t.from=t.p;t.t=0.;return
		"voltear":
			if fly<0.:fly=0.
		"pintar","frotar","cortar":
			for m in marks:
				if not m.ok:m.ok=true;point=m.p;gain(1.13/marks.size());return
		"espolvorear":
			point=Vector2.from_angle(marks.size()*2.4)*(8.+marks.size()*3.3)
			sprinkle()
		_:
			turn+=dt*9.
			squash=absf(sin(clock*8.))
			gain(dt*1.3)

# Lo llama el juego, para que cocina y mundo compartan el mismo reloj.
func beat(dt):
	if not active():return
	dt=minf(dt,.06)
	clock+=dt
	idle+=dt
	squash=move_toward(squash,0.,dt*3.6)
	if helper and finished<=0:auto(dt)
	if finished<=0:tareas.tick(dt)
	for t in things:
		if t["in"] and t.t<1.:
			t.t=minf(1.,t.t+dt*2.6)
			if t.t>=1.:
				g.sound.play("clic")
				puff(goal_point(),"fff4d8",8)
				gain(1.001/things.size())
	if fly>=0. and finished<=0:
		fly+=dt*1.5
		if fly>=1.:gain(1.)
	for i in range(sparks.size()-1,-1,-1):
		var s=sparks[i]
		s.p+=s.v*dt
		s.v.y+=90.*dt
		s.t-=dt
		if s.t<=0:sparks.remove_at(i)
	queue_redraw()
	if finished>0:
		finished+=dt
		if finished>.8:
			var after=done
			leave()
			after.call()

func goal_point():return Vector2(0,34) if info.g=="echar" else Vector2(54,18)
func close_button():return card.position+Vector2(card.size.x-46,46)
func luma_button():return card.position+Vector2(76,card.size.y-72)

# Dibujo

func blob(p,r,c,squish=1.):
	draw_set_transform(center+p*unit,0.,Vector2(unit,unit*squish))
	draw_circle(Vector2.ZERO,r+2.2,Color("5a3168"),true,-1.,true)
	draw_circle(Vector2.ZERO,r,Color(c),true,-1.,true)
	base()
func disc(p,r,c,squish=1.):
	draw_set_transform(center+p*unit,0.,Vector2(unit,unit*squish))
	draw_circle(Vector2.ZERO,r,Color(c),true,-1.,true)
	base()
func base():draw_set_transform(center,0.,Vector2(unit,unit))
func plank(r,c,round_by=6.,edge=true):
	var s=StyleBoxFlat.new()
	s.bg_color=Color(c)
	s.set_corner_radius_all(int(round_by))
	s.corner_detail=8
	if edge:
		s.border_color=Color("5a3168")
		s.set_border_width_all(2)
	draw_style_box(s,r)
func food(k,p,size):
	var tex=g.vida.icon(k)
	if tex:draw_texture_rect(tex,Rect2(p-Vector2.ONE*size*.5,Vector2.ONE*size),false)

func star(p,r,c):
	var pts=PackedVector2Array()
	for i in 10:pts.append(p+Vector2.from_angle(i*PI/5.-PI/2)*(r if i%2==0 else r*.48))
	draw_colored_polygon(pts,Color(c))
	pts.append(pts[0])
	draw_polyline(pts,Color("5a3168"),1.8,true)

func write(text,p,size,c="6a3f8c"):
	draw_string(get_theme_default_font(),p+Vector2(-60,size*.35),text,HORIZONTAL_ALIGNMENT_CENTER,120,int(size),Color(c))

func prop(k,p,s=1.):
	if tareas.prop(k,p,s):return
	match k:
		"trapo":
			plank(Rect2(p-Vector2(26,18)*s,Vector2(52,36)*s),"ff9fbe",8)
			for i in 3:draw_line(p+Vector2(-22,-9+i*9)*s,p+Vector2(22,-9+i*9)*s,Color("ffe3ec"),2.)
		"masa":blob(p,24.*s,"ffe2ac",.78)
		"tapa":
			blob(p,20.*s,"ef7fa3",.5)
			blob(p+Vector2(0,-10)*s,6.*s,"ffd257")
		"jarra":
			plank(Rect2(p+Vector2(-17,-26)*s,Vector2(34,46)*s),"c7efff",7)
			plank(Rect2(p+Vector2(-14,-6)*s,Vector2(28,23)*s),mix_color(),6,false)
			plank(Rect2(p+Vector2(-20,20)*s,Vector2(40,12)*s),"ef7fa3",5)
			draw_arc(p+Vector2(19,-4)*s,9.*s,-PI/2,PI/2,16,Color("5a3168"),4.,true)
		"vaso":
			plank(Rect2(p+Vector2(-14,-22)*s,Vector2(28,46)*s),"d9f5ff",5)
			if progress>.5:plank(Rect2(p+Vector2(-11,-8)*s,Vector2(22,29)*s),mix_color(),4,false)
		"mesa":plank(Rect2(p+Vector2(-32,-6)*s,Vector2(64,18)*s),"dba06b",6)
		"plato":
			blob(p,31.*s,"ffffff",.55)
			disc(p,21.*s,"e5dcf7",.55)
		"bandeja":
			plank(Rect2(p+Vector2(-34,-16)*s,Vector2(68,34)*s),"a9b4cc",7)
			plank(Rect2(p+Vector2(-28,-10)*s,Vector2(56,22)*s),"cfd7e6",5,false)
		"sarten":
			plank(Rect2(p+Vector2(20,-4)*s,Vector2(34,9)*s),"b3664a",4)
			blob(p,28.*s,"4d4a68",.62)
			disc(p,22.*s,"67648a",.62)
		"olla":
			plank(Rect2(p+Vector2(-37,-6)*s,Vector2(74,9)*s),"4d4a68",4)
			plank(Rect2(p+Vector2(-27,-16)*s,Vector2(54,38)*s),"7f9bd8",8)
			disc(p+Vector2(0,-14)*s,24.*s,"a8dcf5",.35)
		"fuego":
			blob(p+Vector2(0,10)*s,32.*s,"4d4a68",.36)
			for i in 7:
				var a=i*TAU/7.
				disc(p+Vector2(cos(a)*20.,8+sin(a)*6.-3.*sin(clock*9.+i))*s,4.5*s,"6fd0ff" if i%2 else "ffc257",1.5)
		"colador":
			blob(p,30.*s,"c7cfdf",.6)
			for i in 9:disc(p+Vector2.from_angle(i*2.4)*Vector2(5+i*1.8,3+i)*s,2.*s,"6f6b8f")
		"heladera":
			plank(Rect2(p+Vector2(-24,-42)*s,Vector2(48,80)*s),"8fe0d2",8)
			draw_line(p+Vector2(-24,-14)*s,p+Vector2(24,-14)*s,Color("5a3168"),2.)
			plank(Rect2(p+Vector2(12,-34)*s,Vector2(5,14)*s),"fff6d8",2,false)
		"horno":
			plank(Rect2(p+Vector2(-34,-34)*s,Vector2(68,68)*s),"6d6a92",9)
			plank(Rect2(p+Vector2(-26,-12)*s,Vector2(52,38)*s),"ffb05c",6)
			for i in 4:disc(p+Vector2(-21+i*14,-23)*s,4.*s,"ffe9c0")
		"fuente":
			blob(p,28.*s,"9fd8f2",.55)
			disc(p+Vector2(0,-4)*s,22.*s,"ffb9cf",.5)
		"pizza":pizza(p,30.*s)
		"torta":
			disc(p,30.*s+2.4,"5a3168")
			disc(p,30.*s,"f0bd72")
			disc(p,26.*s,"fff8f0")
			for i in 6:food("Frutilla",p+Vector2.from_angle((i+.5)*TAU/6.)*17.*s,13.*s)
		_:food(k,p,56.*s)

func pizza(p,r):
	disc(p,r+2.4,"5a3168")
	disc(p,r,"e9a75c")
	disc(p,r*.84,"e2553f")
	for i in 11:
		var q=p+Vector2.from_angle(i*2.4)*r*(.1+.058*i)
		disc(q,r*.16,"ffe27a" if i%3 else "b7352f")

func mix_color():
	var d=g.vida.afternoon.d
	if d.recipe=="Licuado":return Color(g.city.color(d.blend[0])).lerp(Color("fff3dd"),.35 if d.blend[-1]=="Leche" else .1)
	return Color({"Torta de frutillas":"ffe9b8","Panqueques":"ffe7a6","Helado":"ffb9cf","Ensalada":"ffd98c"}.get(d.recipe,"ffe2ac"))

func vessel(kind):
	if tareas.vessel(kind):return
	match kind:
		"jarra":prop("jarra",Vector2(0,34),1.6)
		"olla":prop("olla",Vector2(0,36),1.7)
		"plato":prop("plato",Vector2(0,40),1.7)
		_:
			disc(Vector2(0,40),50.,"5a3168",.82)
			disc(Vector2(0,38),47.5,"9fd8f2",.82)
			disc(Vector2(0,33),42.,"e4f7ff",.66)
			if progress>0.:disc(Vector2(0,37),34.*sqrt(progress),mix_color(),.62)

func place():
	var room=g.hud.size
	var w=minf(room.x-36.,940.)
	var h=minf(room.y-30.,1080.)
	card=Rect2((room-Vector2(w,h))*.5,Vector2(w,h))
	unit=minf(w-60.,h-196.)/200.
	center=card.position+Vector2(w*.5,(h-196.)*.5+112.)
	if task==null or not task.low:return
	# Lámina chica: Mora queda a la vista arriba, o al costado si el teléfono está acostado.
	if g.face.tall():card=Rect2(18,room.y*.53,room.x-36,room.y*.47-18)
	else:card=Rect2(room.x*.56,18,room.x*.44-18,room.y-36)
	unit=minf(card.size.x-40.,card.size.y-150.)/190.
	center=card.position+Vector2(card.size.x*.5,(card.size.y-150.)*.5+88.)

func _draw():
	if step=="":return
	place()
	var w=card.size.x
	var h=card.size.y
	var back=g.face.panel_box("fff7ff")
	draw_style_box(back,card)
	var d=g.vida.afternoon.d
	var steps=g.vida.afternoon.RECIPES[d.recipe][1] if d.recipe!="" else [step]
	var now=d.stage
	if task!=null:
		steps=task.steps
		now=task.i
	# Camino de la receta: un punto por paso.
	var gap=minf(40.,(w-250.)/steps.size())
	for i in (steps.size() if steps.size()>1 else 0):
		var q=card.position+Vector2(w*.5+(i-(steps.size()-1)*.5)*gap,46)
		draw_circle(q,gap*.34+(3. if i==now else 0.),Color("5fcf9c" if i<now else ("ffbe4d" if i==now else "ddcdf2")),true,-1.,true)
	var font=get_theme_default_font()
	draw_string(font,card.position+Vector2(0,104 if task==null or not task.low else 62),step,HORIZONTAL_ALIGNMENT_CENTER,w,34,Color("6a3f8c"))
	base()
	scene()
	for s in sparks:disc(s.p,2.2+3.*s.t,s.c)
	hint()
	draw_set_transform(Vector2.ZERO)
	# Avance del paso, cerrar y ayuda de Luma.
	var bar=Rect2(card.position+Vector2(150,h-88),Vector2(w-300,34))
	draw_style_box(g.face.pill("e6d7f7"),bar)
	if progress>.03:draw_style_box(g.face.pill("6fd6a4" if finished>0 else "ffbe4d"),Rect2(bar.position,Vector2(maxf(34,bar.size.x*progress),34)))
	var x=close_button()
	draw_circle(x,34,Color("ff8fa8"),true,-1.,true)
	draw_arc(x,34,0,TAU,40,Color.WHITE,4.,true)
	for s in [-1,1]:draw_line(x+Vector2(-12,-12*s),x+Vector2(12,12*s),Color.WHITE,7.,true)
	var l=luma_button()
	draw_circle(l,52,Color("ffe3a6" if not helper else "a9ecc9"),true,-1.,true)
	draw_arc(l,52,0,TAU,48,Color("b78be0"),4.,true)
	draw_texture_rect(g.signs.get_icon("Luma"),Rect2(l-Vector2(37,39),Vector2(74,74)),false)

func scene():
	if tareas.own() or info.g=="frotar" and info.has("sobre"):tareas.scene();return
	match info.g:
		"echar":
			vessel(info.get("en","bol"))
			for i in things.size():
				var t=things[i]
				if t["in"]:
					if t.t<1.:
						var q=t.from.lerp(goal_point(),t.t)-Vector2(0,sin(PI*t.t)*36.)
						prop(t.k,q,1.-.45*t.t)
				else:prop(t.k,t.p+Vector2(0,2.*sin(clock*3.+i)),1.12 if grabbed==i else 1.)
		"llevar":
			prop(info.a,Vector2(54,18),1.25)
			var t=things[0]
			var k=t.k if not t.k.begins_with("*") else subject()
			if t["in"]:prop(k,t.from.lerp(goal_point(),t.t)-Vector2(0,sin(PI*t.t)*44.),1.15-.3*t.t)
			else:prop(k,t.p+Vector2(0,2.*sin(clock*3.)),1.3 if grabbed>=0 else 1.15)
			if progress<1. and grabbed<0:
				for i in 4:disc(Vector2(-14+i*11,16-14*sin(PI*(i+1)/5.)),2.6,"c9a9ec")
		"revolver":
			if info.get("en","")=="pedal":
				blob(Vector2.ZERO,46.,"d7e2f2")
				for i in 12:disc(Vector2.from_angle(turn+i*TAU/12.)*43.,4.,"8fa6c4")
				var arm=point.limit_length(50) if finger>=0 else Vector2.from_angle(turn)*50.
				arm=arm.normalized()*50.
				for w in [-1,1]:
					draw_line(Vector2.ZERO,arm*w,Color("5a3168"),14.,true)
					draw_line(Vector2.ZERO,arm*w,Color("ff9d8a" if w>0 else "ffc9bd"),9.,true)
					plank(Rect2(arm*w-Vector2(17,8),Vector2(34,16)),"ffd257",6)
				blob(Vector2.ZERO,11.,"ffffff")
				return
			if info.get("en","")=="torno":
				blob(Vector2(0,52),64.,"c7cfdf",.36)
				for i in 6:disc(Vector2(0,52)+Vector2.from_angle(turn+i*TAU/6.)*Vector2(52,18),3.,"8fa6c4")
				var s=lerpf(.45,.86,progress)
				var wide=lerpf(1.5,1.,progress)
				draw_set_transform(center+Vector2(1.5*sin(clock*22.),52.-70.*s)*unit,0.,Vector2(unit*wide,unit))
				tareas.pottery(Vector2.ZERO,s,"e0a479")
				base()
				for i in [-1,1]:blob(Vector2(i*(56.*s*wide),20.-10.*sin(turn+i)),11.,tareas.skin(),.8)
				return
			if info.get("en","")=="olla":
				blob(Vector2(0,6),70.,"7f9bd8",.9)
				disc(Vector2(0,2),61.,"f7dfa0",.86)
			else:
				blob(Vector2(0,6),70.,"9fd8f2",.9)
				disc(Vector2(0,2),61.,mix_color(),.86)
			for i in 3:
				var pts=PackedVector2Array()
				for j in 20:pts.append(Vector2.from_angle(turn+i*TAU/3.+j*.14)*Vector2(10+j*2.1,(10+j*2.1)*.86))
				draw_polyline(pts,Color(1,1,1,.75),3.4,true)
			if g.vida.afternoon.d.recipe=="Ensalada":
				for i in 10:food(["Pera","Banana","Frutilla"][i%3],Vector2.from_angle(turn*.8+i*2.4)*(10.+i*4.),22.)
			var tip=point.limit_length(50) if finger>=0 else Vector2.from_angle(turn)*34.
			draw_line(tip,tip+Vector2(34,-62),Color("5a3168"),11.,true)
			draw_line(tip,tip+Vector2(34,-62),Color("dba06b"),7.,true)
			blob(tip,10.,"dba06b",.8)
		"amasar":
			if info.get("en","")=="pelota":
				disc(Vector2(0,72),60.-squash*8.,Color("5a316833"),.2)
				tareas.prop("pelota",Vector2(0,14+squash*14.),3.3+squash*.4)
				return
			if info.get("en","")=="bolsa":
				var tilt=12.*squash*(1 if int(progress*9.)%2 else -1)
				draw_line(Vector2(0,-92),Vector2(tilt,-52),Color("5a3168"),5.,true)
				plank(Rect2(tilt-30,-56,60,124),"ff6f91",24)
				plank(Rect2(tilt-30,-22,60,12),"fff0d6",3,false)
				star(Vector2(tilt,18),17.,"ffd257")
				return
			prop("mesa",Vector2(0,58),2.4)
			var s=1.+squash*.22
			blob(Vector2(0,24+squash*9.),52.*s,"ffe2ac",.86-squash*.3)
			disc(Vector2(-14,10+squash*12.),13.,"fff3d2",.6)
			for e in [-1,1]:disc(Vector2(e*13.,24+squash*9.),3.2,"6a4a35",1. if squash<.3 else .25)
			draw_arc(Vector2(0,28+squash*9.),7.,.3,PI-.3,16,Color("6a4a35"),2.4,true)
		"estirar":
			plank(Rect2(-88,-62,176,136),"dba06b",9)
			blob(Vector2(0,6),lerpf(34.,62.,progress),"ffe2ac",lerpf(.95,.88,progress))
			var x=clampf(point.x,-46,46) if finger>=0 else 34.*sin(clock*2.)
			for s in [-1,1]:plank(Rect2(x-5,s*66-14+4,10,28),"ef7fa3",5)
			plank(Rect2(x-10,-56,20,122),"f5c98e",9)
			for i in 4:draw_line(Vector2(x-5,-40+i*28),Vector2(x+5,-34+i*28),Color("d59d61"),2.,true)
		"pintar":
			if info.get("base","")=="Hamburguesa":
				blob(Vector2(0,4),66.,"f3b05c")
				disc(Vector2(0,4),58.,"8b4a38")
			else:
				blob(Vector2(0,4),68.,"e9a75c")
				disc(Vector2(0,4),60.,"ffe2ac")
			var spread="fff8f0" if info.get("base","")=="torta" else "e2553f"
			for m in marks:
				if m.ok:disc(m.p*.93+Vector2(0,4),14.5,spread)
			if finished>0:disc(Vector2(0,4),58.,spread)
			var q=point if finger>=0 else Vector2(66,-52)
			draw_line(q,q+Vector2(26,-46),Color("5a3168"),9.,true)
			draw_line(q,q+Vector2(26,-46),Color("c7cfdf"),5.,true)
			blob(q,9.,spread,.8)
		"espolvorear":
			var topping=info.get("con","Queso")
			blob(Vector2(0,4),68.,"e9a75c")
			disc(Vector2(0,4),59.,"e2553f" if topping=="Queso" else "fff8f0")
			for m in marks:
				if topping!="Queso":food(topping,m.p+Vector2(0,4),24.);continue
				draw_set_transform(center+(m.p+Vector2(0,4))*unit,m.a,Vector2(unit,unit))
				plank(Rect2(-9,-3.6,18,7.2),"ffe27a",3,false)
				plank(Rect2(-3.4,-8,6.8,16),"fff0a8",3,false)
				base()
			food(topping,Vector2(74,-70),44.)
		"cortar":
			plank(Rect2(-92,-58,184,120),"dba06b",10)
			var k=subject()
			var cuts=marks.filter(func(m):return m.ok).size()
			if k in ["pizza","torta"]:
				prop(k,Vector2(0,4),1.8)
				for i in cuts:
					var a=i*PI/4.
					draw_line(Vector2(0,4)-Vector2.from_angle(a)*55.,Vector2(0,4)+Vector2.from_angle(a)*55.,Color("fff7e6"),4.,true)
			else:
				for i in 5:
					var spread=(i-2)*2.6*cuts
					var tex=g.vida.icon(k) if k!="masa" else null
					if tex:draw_texture_rect_region(tex,Rect2(-50+i*20+spread,-46,20,100),Rect2(tex.get_width()*i*.2,0,tex.get_width()*.2,tex.get_height()))
					else:plank(Rect2(-60+i*24+spread,-32,22,70),"ffe2ac",5)
				for m in marks:
					if not m.ok:
						for j in 6:draw_line(Vector2(m.p.x,-52+j*18),Vector2(m.p.x,-43+j*18),Color(1,1,1,.85),2.6,true)
			var q=(point if finger>=0 else Vector2(70,-34))+Vector2(0,squash*18.)
			plank(Rect2(q.x-5,q.y-46,10,30),"ef7fa3",4)
			plank(Rect2(q.x-7,q.y-18,14,46),"e8eef8",4)
		"frotar":
			disc(Vector2(0,14),84.,"5a3168",.82)
			disc(Vector2(0,12),81.,"bfeaff",.82)
			disc(Vector2(0,10),70.,"8fd6f7",.8)
			food(subject() if subject()!="masa" else "Manzana",Vector2(0,4),112.)
			for m in marks:
				if not m.ok:disc(m.p,8.5,"8d6246",.8)
			for i in 7:disc(Vector2(-60+i*20,62+3.*sin(clock*3+i)),9.,"ffffffcc")
			if finger>=0:
				plank(Rect2(point-Vector2(16,11),Vector2(32,22)),"ffd257",6)
				plank(Rect2(point-Vector2(16,11),Vector2(32,7)),"6fc79b",3,false)
		"voltear":
			prop("sarten",Vector2(-6,36),2.2)
			var u=clampf(fly,0.,1.)
			var y=26.-sin(PI*u)*84.
			var c="c7745a" if g.vida.afternoon.d.recipe=="Hamburguesa" else "f2b75e"
			blob(Vector2(-6,y),36.,Color(c).darkened(.28 if u>.5 else 0.),maxf(.08,absf(cos(PI*u))*.55))
			if fly<0.:
				for i in 3:draw_polyline(PackedVector2Array([Vector2(-60,-20-i*16+5),Vector2(-52,-28-i*16+5),Vector2(-44,-20-i*16+5)]),Color("b78be0",.4+.3*sin(clock*5-i)),5.,true)
		"puerta":
			if info.has("con"):tareas.curtain();return
			plank(Rect2(-80,-78,160,160),"6d6a92",12)
			for i in 4:disc(Vector2(-48+i*32,-62),7.,"ffe9c0")
			plank(Rect2(-64,-42,128,108),"42304e",8)
			disc(Vector2(0,30),46.,"ffb05c",.35)
			var u=progress if info.abre else 1.-progress
			var hh=lerpf(108.,20.,u)
			plank(Rect2(-64,66-hh,128,hh),"a9dff5",7)
			plank(Rect2(-44,66-hh+7,88,8),"fff0c9",4)
		"perilla":
			var on=progress
			match info.con:
				"canilla":tareas.prop("canilla",Vector2(-14,-40),1.3)
				"robot":tareas.robot(5,Vector2(0,-40+2.*sin(clock*30.)*on),.8)
				"lavarropas":tareas.prop("lavarropas",Vector2(1.5*sin(clock*40.)*on,-44),.82)
				"horno":
					prop("horno",Vector2(0,-46),1.2)
					disc(Vector2(0,-38),24.,Color("ff9a3c",on*.7),.6)
				"jarra":prop("jarra",Vector2(3.*sin(clock*50)*on,-46),1.25)
				"olla":
					prop("olla",Vector2(0,-46),1.2)
					for i in 6:
						if on>i/6.:disc(Vector2(-20+i*8,-66-fposmod(clock*30+i*9,22)),3.6,"ffffffcc")
				"sarten":prop("sarten",Vector2(-6,-46),1.3)
				_:prop("fuego",Vector2(0,-48),1.3)
			blob(Vector2(0,40),42.,"fff0d6")
			draw_arc(Vector2(0,40),50.,-PI*.75,-PI*.75+TAU*.75*maxf(.01,on),40,Color("ff9b52"),6.,true)
			var a=-PI*.75+TAU*.75*on
			draw_line(Vector2(0,40),Vector2(0,40)+Vector2.from_angle(a)*32.,Color("ef7fa3"),10.,true)
			disc(Vector2(0,40),9.,"ef7fa3")

func hint():
	if g.vida.slicing>0.:return
	if idle<1.5 or finger>=0 or finished>0 or helper:return
	var u=fmod(clock,1.7)/1.7
	var p=Vector2.ZERO
	if tareas.own():p=tareas.hint(u)
	else:match info.g:
		"echar":
			for t in things:
				if not t["in"]:p=t.p.lerp(goal_point(),smoothstep(0.,1.,u));break
		"llevar":p=things[0].p.lerp(goal_point(),smoothstep(0.,1.,u))
		"revolver":p=Vector2.from_angle(u*TAU)*42.
		"perilla":p=Vector2(0,0)+Vector2.from_angle(-PI*.75+u*TAU*.75)*40.
		"estirar":p=Vector2(44.*sin(u*TAU),20)
		"amasar","espolvorear":p=Vector2(0,20-10.*absf(sin(u*TAU)))
		"cortar":p=Vector2(-36+24*floorf(u*2),lerpf(-40,50,fmod(u*2,1.)))
		"voltear":p=Vector2(0,lerpf(50,-40,u))
		"puerta":p=Vector2(0,lerpf(-20,50,u) if info.abre else lerpf(50,-20,u))
		_:p=Vector2(40.*sin(u*TAU*2.),30.*cos(u*TAU))
	var tex=g.signs.get_icon("Dedo")
	if tex:draw_texture_rect(tex,Rect2(p-Vector2(12,4),Vector2(40,40)),false,Color(1,1,1,.95))
