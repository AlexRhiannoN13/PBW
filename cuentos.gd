extends "res://tarjeta.gd"
# Biblioteca: cuentos cortos con dibujos que se tocan y una decisión que cambia la historia.
const CUENTOS={
	"El dragón Achís":[
		{"t":"Dragui estornuda fueguitos","n":4},
		{"t":"¿Cómo lo ayudamos?","op":["Sopa","Bufanda"]},
		{"t":"¡Qué rico calorcito!","n":3},
		{"t":"¡Ahora estornuda burbujas!","n":6}],
	"La semilla viajera":[
		{"t":"El viento la lleva","n":4},
		{"t":"¿Dónde cae?","op":["Jardín","Luna"]},
		{"t":"Un poquito de agua","n":4},
		{"t":"¡Mirá qué grande!","n":4}],
	"Luma busca su moño":[
		{"t":"¿Estará en el arbusto?","n":3},
		{"t":"¿Y ahora?","op":["Cama","Pileta"]},
		{"t":"¡Acá hay algo!","n":3},
		{"t":"¡Lo encontró!","n":5}]}
var book=""
var page=0
var taps=0
var choice=0
var turning=0.
var read=[]
var art
func setup(game):
	g=game
	art=preload("res://paginas.gd").new()
	art.g=g
	art.clip_contents=true
	art.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(art)

var away=false
func virtual():
	away=true
	shelf()
func use(k):
	if k!="Biblioteca":return false
	away=false
	shelf()
	return true

func shelf():
	g.vida.panel("¿Qué leemos?")
	var r=g.vida.row(1)
	for i in CUENTOS.size():
		var name_now=CUENTOS.keys()[i]
		var b=g.vida.btn(r,name_now,start.bind(name_now),["ffd6e2","d9f4cf","ffe9b8"][i])
		b.text=""
		b.custom_minimum_size=Vector2(272,240)
		var cover=art.get_script().new()
		cover.g=g
		cover.book=i
		cover.page=3
		cover.t=3.
		cover.unit=1.55
		cover.clip_contents=true
		cover.mouse_filter=Control.MOUSE_FILTER_IGNORE
		b.add_child(cover)
		cover.position=Vector2(12,12)
		cover.size=Vector2(248,120)
		var words=Label.new()
		b.add_child(words)
		words.text=name_now
		words.position=Vector2(8,140)
		words.size=Vector2(256,92)
		words.autowrap_mode=TextServer.AUTOWRAP_WORD
		words.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		words.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		words.add_theme_font_size_override("font_size",28)
		words.add_theme_color_override("font_color",Color("6a3f8c"))
	g.vida.btn(g.vida.row(4),"Cerrar",g.vida.close)

func start(k):
	g.vida.close()
	book=k
	page=0
	taps=0
	choice=0
	if away:open_card(k);return
	g.house.last_room=g.house.goals.Biblioteca
	g.house.activity="Leer"
	g.mora.pose("Sentarse",999.)
	g.mora.position=g.house.stations.Biblioteca.global_position+Vector3(1.05,.34,1.5)
	g.mora.rotation.y=.2
	g.look_at_mora(6.)
	g.yaw=.35
	open_card(k)

func now():return CUENTOS[book][page]
func option(i):return Rect2(10+i*75,28,65,48)
func toca(p,_id):
	if turning>0.:return
	if now().has("op"):
		for i in 2:
			if option(i).has_point(p):
				choice=i
				burst(option(i).get_center(),12)
				g.sound.play("timbre")
				turn_page()
		return
	if p.y>78.:return
	taps+=1
	g.sound.play("clic")
	burst(p,8)
	art.poke=1.
	if taps>=now().n:turn_page()

func turn_page():turning=1.

func late(dt):
	for i in 2:g.mora.limbs[i].rotation.x=-1.25
	g.mora.head.rotation.x=.16
	if turning>0.:
		turning-=dt*1.1
		if turning<=0.:
			turning=0.
			taps=0
			if page<3:
				page+=1
				g.sound.play("madera")
			else:
				if book not in read:read.append(book)
				g.world.fun=1.
				g.sound.play("timbre")
				leave()
				g.say("¡Colorín, colorado!")
				return
	art.book=CUENTOS.keys().find(book)
	art.page=page
	art.choice=choice
	art.done=float(taps)/now().get("n",1)
	art.t=clock
	art.poke=maxf(0.,art.poke-dt*2.)
	art.queue_redraw()

func closed():
	if g.house.activity=="Leer":g.house.end_action()
	g.autofocus()

func pinta():
	art.unit=unit
	art.position=at(Vector2(0,0))
	art.size=Vector2(160,77)*unit
	rect(-2,-2,164,81,"8a4f36",3)
	text(now().t,Vector2(80,85),8.6)
	for i in 4:dot(Vector2(68+i*8,95),2.2,"ffbe4d" if i<=page else "e6d7f7")

func _draw():
	super()
	if not active():return
	art.show()

func save():return read
func restore(d):
	read.clear()
	if d is Array:
		for k in d:
			if k in CUENTOS and k not in read:read.append(k)
