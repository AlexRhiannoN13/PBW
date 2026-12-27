extends "res://tarjeta.gd"
# La compu de Mora: un escritorio con íconos grandes, una carpeta de juegos y fondos.
const APPS=["Pintar","Galería","Recetario","Juegos","Piano","Cuentos","Tele","Fondo"]
const JUEGOS=["Parejas","Autitos","Estrellas","Topos","Ladrillos","Pinball","Volver"]
const FONDOS=[["8fd8f7","b8f0c8"],["ffc6dc","fff0c4"],["4a3f98","c98fd8"],["9be8d4","e6dcff"]]
var folder=false
var wall=0
var pressed_on=-1
func setup(game):g=game
func desktop(games=false):
	folder=games
	pressed_on=-1
	open_card("Mi compu")
func list():return JUEGOS if folder else APPS
func spot(i):return Rect2(7+(i%4)*37.5,9+floori(i/4.)*38,33.5,35)
func toca(p,_id):
	pressed_on=-1
	for i in list().size():
		if spot(i).has_point(p):pressed_on=i
func suelta(p,_id):
	var i=pressed_on
	pressed_on=-1
	if i<0 or i>=list().size() or not spot(i).has_point(p):return
	g.sound.play("tecla")
	launch(list()[i])
func launch(k):
	match k:
		"Fondo":wall=(wall+1)%FONDOS.size();g.save();return
		"Juegos":folder=true;clock=0.;return
		"Volver":folder=false;clock=0.;return
	leave()
	var games=g.vida.games
	match k:
		"Pintar","Galería":games.app(k)
		"Recetario":g.vida.afternoon.book()
		"Piano":g.musica.virtual("Piano")
		"Cuentos":g.cuentos.virtual()
		"Tele":g.remoto.open_tv()
		"Parejas":games.memory()
		"Autitos":games.race()
		_:g.salon.open(k)
func pinta():
	# Monitor con fondo de colinas.
	rect(-2,-2,164,96,"5a3f8c",6)
	rect(1,1,158,90,FONDOS[wall][0],4)
	dot(Vector2(136,16),8,"fff6c8")
	for i in 3:rect(1+i*52.7,78-i%2*4,52.6,13+i%2*4,Color(FONDOS[wall][1]).lerp(Color.WHITE,.12*i),2)
	rect(62,94,36,5,"5a3f8c",2)
	for i in list().size():
		var r=spot(i)
		var k=list()[i]
		var on=pressed_on==i
		var grow=minf(1.,maxf(0.,clock*5.-i*.35))
		var p=r.get_center()+Vector2(0,-4)
		var s=13.*grow*(.92 if on else 1.)
		rect(p.x-s,p.y-s,s*2,s*2,"ffffff",5,on)
		icon({"Piano":"Música","Cuentos":"Libros","Tele":"TV","Parejas":"Jugar","Juegos":"Playroom"}.get(k,k),p,s*1.65)
		if grow>=1.:
			rect(r.position.x,r.end.y-7.6,r.size.x,7.2,Color(1,1,1,.85),3)
			text(k,Vector2(p.x,r.end.y-4),5.3)
func save():return wall
func restore(d):wall=clampi(int(d),0,FONDOS.size()-1) if (d is float or d is int) and is_finite(d) else 0
