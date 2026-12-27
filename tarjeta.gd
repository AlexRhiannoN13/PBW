extends Control
# Base de toda actividad con una lámina chica: Mora queda a la vista y se juega al lado.
# Quien la usa define pinta(), y si quiere late(dt), toca(p,id), arrastra(p,id), suelta(p,id).
# Los puntos llegan en unidades de lámina: el ancho útil va de 0 a ANCHO y el alto de 0 a ALTO.
const ANCHO=160.
const ALTO=100.
var g
var sheet
var card=Rect2()
var unit=1.
var origin=Vector2.ZERO
var clock=0.
var fingers={}
var sparks=[]
var title=""
var opened=false

func active():return is_instance_valid(sheet) and sheet==g.sheet
func low():return active()

func open_card(name_now):
	title=name_now
	if get_parent():get_parent().remove_child(self)
	g.close_panel()
	g.modal("4a2f6a00")
	sheet=g.sheet
	sheet.set_meta("lamina",true)
	sheet.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	fingers.clear()
	sparks.clear()
	clock=0.
	opened=true
	place()

func leave():
	if not active():return
	if get_parent():get_parent().remove_child(self)
	sheet=null
	g.close_panel()
	opened=false
	closed()
	g.save()

func closed():pass
func late(_dt):pass
func pinta():pass
func toca(_p,_id):pass
func arrastra(_p,_id):pass
func suelta(_p,_id):pass

func place():
	var room=g.hud.size
	if g.face.tall():
		# Alta sólo lo que hace falta: el resto de la pantalla es para Mora.
		var high=minf(room.y*.47-18,(room.x-72)*ALTO/ANCHO+116)
		card=Rect2(18,room.y-high-18,room.x-36,high)
	else:card=Rect2(room.x*.5,18,room.x*.5-18,room.y-36)
	var inside=Rect2(card.position+Vector2(18,86),card.size-Vector2(36,104))
	unit=minf(inside.size.x/ANCHO,inside.size.y/ALTO)
	origin=inside.position+(inside.size-Vector2(ANCHO,ALTO)*unit)*.5

func cross():return card.position+Vector2(card.size.x-46,44)
func to_card(p):return (p-origin)/unit

func handle(e):
	if not active():return false
	var mouse=e is InputEventMouseButton or e is InputEventMouseMotion
	if mouse and e.device==-1:return true
	var moving=e is InputEventScreenDrag or e is InputEventMouseMotion
	if not mouse and not moving and not e is InputEventScreenTouch:return false
	var id=999 if mouse else e.index
	var p=to_card(e.position)
	if moving:
		if fingers.has(id):
			arrastra(p,id)
			fingers[id]=p
		return true
	if e.pressed:
		if cross().distance_to(e.position)<54.:leave();return true
		fingers[id]=p
		toca(p,id)
	elif fingers.has(id):
		fingers.erase(id)
		suelta(p,id)
	return true

func beat(dt):
	# Si otra ventana cerró la lámina, también termina la actividad.
	if not active():
		if opened:opened=false;closed()
		return
	dt=minf(dt,.05)
	clock+=dt
	for i in range(sparks.size()-1,-1,-1):
		var s=sparks[i]
		s.p+=s.v*dt
		s.v.y+=50.*dt
		s.t-=dt
		if s.t<=0.:sparks.remove_at(i)
	late(dt)
	queue_redraw()

func burst(p,n=8,colors=["ffd257","ff8fb7","8be0c4","b39cf5"]):
	for i in n:sparks.append({"p":p,"v":Vector2.from_angle(randf()*TAU)*randf_range(8,34),"t":randf_range(.35,.8),"c":colors[randi()%colors.size()]})

# Dibujo en unidades de lámina
func at(p):return origin+p*unit
func rect(x,y,w,h,c,r=0.,edge=false):
	var s=StyleBoxFlat.new()
	s.bg_color=Color(c)
	s.set_corner_radius_all(int(r*unit))
	if edge:
		s.border_color=Color("5a3168")
		s.set_border_width_all(maxi(2,int(.7*unit)))
	draw_style_box(s,Rect2(at(Vector2(x,y)),Vector2(w,h)*unit))
func dot(p,r,c,squish=1.):
	draw_set_transform(at(p),0.,Vector2(1,squish))
	draw_circle(Vector2.ZERO,r*unit,Color(c),true,-1.,true)
	draw_set_transform(Vector2.ZERO)
func ring(p,r,c,squish=1.):
	dot(p,r+.7,"5a3168",squish)
	dot(p,r,c,squish)
func line(a,b,c,w):draw_line(at(a),at(b),Color(c),w*unit,true)
func poly(points,c):
	var out=PackedVector2Array()
	for p in points:out.append(at(p))
	draw_colored_polygon(out,Color(c))
func star(p,r,c):
	var pts=[]
	for i in 10:pts.append(p+Vector2.from_angle(i*PI/5.-PI/2)*(r if i%2==0 else r*.48))
	poly(pts,c)
func text(t,p,size_now,c="6a3f8c"):
	draw_string(get_theme_default_font(),at(p)+Vector2(-400,size_now*unit*.36),t,HORIZONTAL_ALIGNMENT_CENTER,800,int(size_now*unit),Color(c))
func icon(k,p,size_now):
	var tex=g.signs.get_icon(k)
	if tex==null:tex=g.vida.icon(k)
	if tex:draw_texture_rect(tex,Rect2(at(p)-Vector2.ONE*size_now*.5*unit,Vector2.ONE*size_now*unit),false)

func _draw():
	if not active():return
	place()
	draw_style_box(g.face.panel_box("fff7ff"),card)
	draw_string(get_theme_default_font(),card.position+Vector2(0,60),title,HORIZONTAL_ALIGNMENT_CENTER,card.size.x,34,Color("6a3f8c"))
	pinta()
	for s in sparks:dot(s.p,.7+1.2*s.t,s.c)
	var x=cross()
	draw_circle(x,34,Color("ff8fa8"),true,-1.,true)
	draw_arc(x,34,0,TAU,40,Color.WHITE,4.,true)
	for s in [-1,1]:draw_line(x+Vector2(-12,-12*s),x+Vector2(12,12*s),Color.WHITE,7.,true)
