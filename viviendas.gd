extends RefCounted
# Casas del barrio, modeladas a partir de los diseños oficiales de disenos/3d/casas.
# Marco de trabajo: el frente mira a +z, x crece hacia la derecha de quien mira, z=0 es la pared.
const Molde=preload("res://molde.gd")
const MODELOS=["Glicinas","Toldo violeta","Porche de madera","Tejas violetas","Balcón"]
const ORDEN=[0,3,1,4,2, 4,2,0,3,1]
const FICHA=[
	{"muro":"f7dcc0","teja":"d9694a","tipo":"teja","puerta":"3f9488","marco":"3f9488","madera":"7a4a34","claro":"f3d9bf","piedra":"dcb894"},
	{"muro":"f9dfb8","teja":"c9583f","tipo":"teja","puerta":"2f8f8a","marco":"4a4c5c","madera":"8f5a36","claro":"fbeedd","piedra":"e3c197"},
	{"muro":"fbdda6","teja":"5b5580","tipo":"pizarra","puerta":"9a5a34","marco":"7a452f","madera":"b56f3f","claro":"f1d8ab","piedra":"e6c896"},
	{"muro":"f0dcc2","teja":"6a559c","tipo":"pizarra","puerta":"8a55b5","marco":"7a5a9c","madera":"fdf4ea","claro":"fff6ec","piedra":"cfae98"},
	{"muro":"f8e4cb","teja":"4f5a86","tipo":"pizarra","puerta":"8a5cb0","marco":"57506e","madera":"b56f3f","claro":"fff0dd","piedra":"dcc3a4"}]
const VERDES=["5fa84f","78bf57","93d163","4c9148"]
const ROSAS=["ff8fcb","ff74b8","ffb3dc"]
const VIOLETAS=["a57be8","8a66d9","c3a0f4"]
static var luz_mat
static var cristal_mat
static var m
static var l
static var v
# Huecos de la pared que se está armando: cada ventana y cada vidriera anota el suyo.
static var huecos=[]
static var f
static var choques=[]
static func choca(x,z,w,d):choques.append([x,z,w,d])

static func luz(energy):
	if luz_mat:luz_mat.emission_energy_multiplier=energy
static func brillo():
	if luz_mat==null:
		luz_mat=StandardMaterial3D.new()
		luz_mat.vertex_color_use_as_albedo=true
		luz_mat.vertex_color_is_srgb=true
		luz_mat.emission_enabled=true
		luz_mat.emission=Color("ffc163")
		luz_mat.emission_energy_multiplier=.16
		luz_mat.roughness=.35
	return luz_mat
static func cristal():
	if cristal_mat==null:
		cristal_mat=ShaderMaterial.new()
		cristal_mat.shader=load("res://cristal.gdshader")
	return cristal_mat
# Una pared menos sus huecos, en rectángulos (x, y desde abajo).
static func trozos(area,holes):
	var cuts=[area.position.x,area.end.x]
	for r in holes:
		for x in [r.position.x,r.end.x]:
			if x>area.position.x and x<area.end.x and not x in cuts:cuts.append(x)
	cuts.sort()
	var out=[]
	for i in cuts.size()-1:
		var mid=(cuts[i]+cuts[i+1])*.5
		var y=area.position.y
		var here=holes.filter(func(r):return r.position.x<mid and r.end.x>mid)
		here.sort_custom(func(a,b):return a.position.y<b.position.y)
		for r in here:
			if r.position.y>y+.001:out.append(Rect2(cuts[i],y,cuts[i+1]-cuts[i],r.position.y-y))
			y=maxf(y,r.end.y)
		if y<area.end.y-.001:out.append(Rect2(cuts[i],y,cuts[i+1]-cuts[i],area.end.y-y))
	return out
static func pared(x,y,z,w,h,d,c):
	for r in trozos(Rect2(x-w*.5,y-h*.5,w,h),huecos):
		var p=r.get_center()
		m.caja(p.x,p.y,z,r.size.x,r.size.y,d,c)
static func marco(x,y,z,w,h,t,d,c):
	for s in [-1,1]:
		m.caja(x+s*(w+t)*.5,y,z,t,h+t*2.,d,c)
		m.caja(x,y+s*(h+t)*.5,z,w,t,d,c)
# Hoja de vidrio con dos brillos en diagonal, vista de los dos lados.
static func vidrio(x,y,z,w,h,o=null):
	var out=o if o else v
	out.caja(x,y,z,w,h,.02,"d9f2fb2b")
	var lean=minf(w*.3,h*.4)
	for r in [[-.36,.1],[-.2,.035]]:
		var x0=x+w*r[0]
		var t=w*r[1]
		for s in [-1,1]:
			var q=[Vector3(x0,y-h*.4,z+s*.016),Vector3(x0+t,y-h*.4,z+s*.016),Vector3(x0+lean+t,y+h*.4,z+s*.016),Vector3(x0+lean,y+h*.4,z+s*.016)]
			if s>0:q.reverse()
			out.cara(q,"ffffff52")
static func empezar(ficha):
	choques=[]
	huecos=[]
	m=Molde.new()
	l=Molde.new()
	v=Molde.new()
	f=ficha.duplicate()
static func terminar(parent,tag=""):
	for n in [m.poner(parent),l.poner(parent,Vector3.ZERO,brillo())]:
		if n and tag!="":n.set_meta("parte",tag)

# ---- Piezas ----
static func faldon(a,b,c,d,color,kind):
	# a-b alero, d-c cumbrera (izquierda a derecha). Tejas curvas en columnas o pizarras en hiladas.
	var ex=(b-a).normalized()
	var up=((c+d)-(a+b)).normalized()
	var n=up.cross(ex).normalized()
	if n.y<0.:n=-n
	var rot=Basis(ex,n,ex.cross(n)).get_euler()
	var slope=((c+d)*.5).distance_to((a+b)*.5)
	var light=Color(color).lightened(.1).to_html(false)
	var dark=Color(color).darkened(.13).to_html(false)
	var rows=maxi(2,int(slope/.42))
	if kind=="teja":
		for i in 1:
			var p=(a+b+c+d)*.25-n*.05
			m.pieza("caja",p,Vector3((a.distance_to(b)+c.distance_to(d))*.5,.08,slope),dark,rot)
		var cols=maxi(2,int(a.distance_to(b)/.34))
		for i in cols+1:
			var u=i/float(cols)
			var low=a.lerp(b,u)
			var high=d.lerp(c,u)
			for j in rows:
				var p0=low.lerp(high,j/float(rows))
				var p1=low.lerp(high,(j+1.18)/float(rows) if j<rows-1 else 1.)
				m.barra(p0+n*.075,p1+n*.02,.125,[color,light,color,dark][(i*3+j*5)%4])
	else:
		for j in rows:
			var u0=j/float(rows)
			var u1=(j+1)/float(rows)
			var p0=a.lerp(d,u0)
			var p1=b.lerp(c,u0)
			var q0=a.lerp(d,u1)
			var q1=b.lerp(c,u1)
			var mid=(p0+p1+q0+q1)*.25+n*.04
			var wide=(p0.distance_to(p1)+q0.distance_to(q1))*.5
			m.pieza("caja",mid,Vector3(wide,.11,slope/rows+.05),[color,light,color][j%3],(Basis(ex,n,ex.cross(n))*Basis(Vector3.RIGHT,.05 if ex.cross(n).y<0. else -.05)).get_euler())
			var bricks=int(wide/.75)
			for i in bricks:
				var x=(i+.5+(.5 if j%2 else 0.)-bricks*.5)*.75
				if absf(x)<wide*.5-.1:m.pieza("caja",mid+ex*x+n*.062,Vector3(.035,.02,slope/rows*.95),dark,rot)
static func aguas_frente(x,y,z0,z1,w,h,kind="",over=.35,timber=true):
	# Techo a dos aguas con el triángulo mirando al frente, de z0 (atrás) a z1 (adelante).
	var c=f.teja
	var t=Vector3(x,y+h,0)
	var s=Vector2(w*.5,h).normalized()
	for side in [-1,1]:
		var low=Vector3(x+side*(w*.5+s.x*over),y-s.y*over,0)
		var A=low+Vector3(0,0,z1+over)
		var B=low+Vector3(0,0,z0-over*.3)
		var C=t+Vector3(0,0,z0-over*.3)
		var D=t+Vector3(0,0,z1+over)
		faldon(A,B,C,D,c,f.tipo)
		m.barra(low+Vector3(0,-.1,z1+over*.8),t+Vector3(0,-.1,z1+over*.8),.1,f.madera,true)
		if timber:
			for u in [.18,.62]:
				var p=low.lerp(t,u)
				m.caja(p.x,p.y-.3,z1+over*.35,.13,.24,over*.9,f.madera)
	m.barra(t+Vector3(0,.09,z0-over*.3),t+Vector3(0,.09,z1+over+.06),.13,Color(c).lightened(.06).to_html(false))
	if timber:m.caja(x,y+h-.42,z1+over*.4,.15,.42,over,f.madera)
	m.cara([Vector3(x-w*.5,y,z1),Vector3(x,y+h,z1),Vector3(x+w*.5,y,z1)],f.muro)
	m.cara([Vector3(x+w*.5,y,z0),Vector3(x,y+h,z0),Vector3(x-w*.5,y,z0)],f.muro)
static func aguas_lado(x0,x1,y,z0,z1,h,over=.3):
	# Cumbrera de izquierda a derecha.
	var mid=(z0+z1)*.5
	faldon(Vector3(x0-over,y-.12,z1+over),Vector3(x1+over,y-.12,z1+over),Vector3(x1+over,y+h,mid),Vector3(x0-over,y+h,mid),f.teja,f.tipo)
	faldon(Vector3(x1+over,y-.12,z0-over),Vector3(x0-over,y-.12,z0-over),Vector3(x0-over,y+h,mid),Vector3(x1+over,y+h,mid),f.teja,f.tipo)
	m.barra(Vector3(x0-over,y+h+.1,mid),Vector3(x1+over,y+h+.1,mid),.13,Color(f.teja).lightened(.06).to_html(false))
	for s in [0,1]:
		var x=[x0,x1][s]
		var pts=[Vector3(x,y,z0),Vector3(x,y+h,mid),Vector3(x,y,z1)]
		if s==0:pts.reverse()
		m.cara(pts,f.muro)
	m.caja((x0+x1)*.5,y-.1,z1+over*.6,x1-x0+over*1.6,.13,.14,f.madera)
static func alero(x0,x1,y,depth,h=.75):
	# Tejadito apoyado sobre la planta baja.
	faldon(Vector3(x0-.2,y,depth),Vector3(x1+.2,y,depth),Vector3(x1,y+h,0),Vector3(x0,y+h,0),f.teja,f.tipo)
	m.caja((x0+x1)*.5,y-.09,depth-.06,x1-x0+.4,.15,.14,f.madera)
static func ventana(x,y,z,w,h,cols=2,arch=false,rows=2):
	var frame=f.marco
	m.caja(x,y,z+.02,w+.32,h+.32,.1,f.claro)
	m.caja(x,y,z+.05,w+.12,h+.12,.1,frame)
	l.caja(x,y,z+.075,w,h,.09,"ffdc92")
	if arch:
		var r=w*.5
		m.tubo(x,y+h*.5,z+.02,r+.16,.1,f.claro,Vector3(PI/2,0,0))
		m.tubo(x,y+h*.5,z+.05,r+.06,.1,frame,Vector3(PI/2,0,0))
		l.tubo(x,y+h*.5,z+.075,r,.09,"ffdc92",Vector3(PI/2,0,0))
		m.caja(x,y+h*.5+r*.5,z+.13,.05,r,.04,frame)
	# Cortinas, lámpara y sillón se adivinan adentro.
	for s in [-1,1]:
		m.caja(x+s*(w*.5-w*.09),y,z+.125,w*.17,h*.97,.03,"fff6ee")
		m.caja(x+s*(w*.5-w*.2),y+h*.27,z+.123,w*.1,h*.4,.03,"ffeede")
	l.bolita(x+w*.12,y+h*.12,z+.12,w*.22,h*.2,.05,"fff6c4")
	m.caja(x+w*.12,y-h*.16,z+.12,.035,h*.4,.03,"a8673f")
	m.bolita(x-w*.1,y-h*.42,z+.11,w*.5,h*.3,.07,"e88f9f")
	for i in range(1,cols):m.caja(x-w*.5+w*i/cols,y,z+.14,.055,h,.04,frame)
	for i in range(1,rows):m.caja(x,y-h*.5+h*i/rows,z+.14,w,.05,.04,frame)
	m.caja(x,y-h*.5-.14,z+.12,w+.42,.1,.26,f.claro)
# Ventana de verdad: hueco en la pared, marco, vidrio y cortinas a los costados.
static func ventana_real(x,y,z,w,h,cols=2,rows=2,back=-.1):
	huecos.append(Rect2(x-w*.5,y-h*.5,w,h))
	marco(x,y,z+.04,w,h,.09,.14,f.marco)
	marco(x,y,z+.02,w+.18,h+.18,.08,.1,f.claro)
	marco(x,y,back-.02,w,h,.09,.08,f.marco)
	vidrio(x,y,z,w,h)
	for i in range(1,cols):m.caja(x-w*.5+w*i/cols,y,z+.03,.045,h,.05,f.marco)
	for i in range(1,rows):m.caja(x,y-h*.5+h*i/rows,z+.03,w,.045,.05,f.marco)
	for s in [-1,1]:
		m.caja(x+s*w*.43,y,back-.09,w*.16,h+.1,.05,"fff6ee")
		m.caja(x+s*w*.36,y+h*.28,back-.09,w*.1,h*.5,.05,"ffeede")
	m.barra(Vector3(x-w*.58,y+h*.5+.08,back-.1),Vector3(x+w*.58,y+h*.5+.08,back-.1),.025,"c98a4a")
	m.caja(x,y-h*.5-.12,z+.12,w+.42,.1,.26,f.claro)
	m.caja(x,y-h*.5-.06,back-.08,w+.2,.06,.2,f.claro)
static func postigos(x,y,z,w,h,c,heart=false):
	for s in [-1,1]:
		var px=x+s*(w*.5+.36)
		m.caja(px,y+.05,z+.08,.46,h+.25,.09,c)
		for i in 6:m.caja(px,y-h*.42+i*h*.18,z+.135,.35,.055,.03,Color(c).darkened(.16).to_html(false))
		if heart:for t in [-1,1]:m.bolita(px+t*.045,y+.25,z+.15,.12,.12,.04,"5a3a34")
static func mata(x,y,z,w,colors,density=1.):
	# Flores apretadas con hojas: canteros, jardineras y guirnaldas.
	var n=maxi(3,int(w*4.*density))
	for i in n:
		var px=x-w*.5+w*(i+.5)/n
		m.bolita(px,y,z+.05*sin(i*2.),.34,.3,.32,VERDES[i%4])
		m.bolita(px+.05,y+.17+.05*sin(i*1.7),z+.07*cos(i*1.3),.23,.2,.22,colors[i%colors.size()])
		m.bolita(px-.07,y+.1,z+.15,.17,.15,.15,colors[(i+1)%colors.size()])
static func jardinera(x,y,z,w,colors,wood=""):
	if y<1.:choca(x,z+.2,w,.4)
	m.caja(x,y,z+.2,w,.24,.34,wood if wood else f.madera)
	mata(x,y+.2,z+.22,w,colors)
	for i in int(w*2.5):m.bolita(x-w*.5+.15+i*.4,y-.12-.07*(i%2),z+.38,.13,.3,.1,VERDES[i%4])
static func hortensia(x,z,r,colors,y=0.):
	for i in 6:m.bolita(x+cos(i*1.05)*r*.6,y+r*.45,z+sin(i*1.05)*r*.5,r*.9,r*.8,r*.9,VERDES[i%4])
	for i in 7:
		var a=i*2.4
		var d=r*.62*sqrt(i/7.)
		m.bola(x+cos(a)*d,y+r*(1.05-.35*d/r),z+sin(a)*d+r*.12,r*.55,r*.48,r*.55,colors[i%colors.size()])
static func lavanda(x,z,n=7,y=0.):
	for i in n:
		var px=x+(i-n*.5)*.12
		var pz=z+.1*sin(i*2.1)
		m.barra(Vector3(px,y,pz),Vector3(px*1.+.05*(i-n*.5)*.3,y+.55+.12*sin(i*1.9),pz),.022,"5fa84f")
		for j in 4:m.bolita(px+.015*(i-n*.5),y+.38+.1*j+.12*sin(i*1.9),pz,.12-.018*j,.12,.12-.018*j,VIOLETAS[(i+j)%3])
	m.bolita(x,y+.1,z,n*.13,.26,.3,"4c9148")
static func maceta(x,z,kind=0,y=0.,s=1.):
	if y<.1:choca(x,z,.44*s,.44*s)
	m.tubo(x,y+.24*s,z,.23*s,.46*s,"fbeede" if kind!=1 else "d9774f")
	m.tubo(x,y+.47*s,z,.26*s,.08*s,"fff8ee" if kind!=1 else "e58b62")
	if kind==2:
		m.barra(Vector3(x,y+.45*s,z),Vector3(x,y+.9*s,z),.04*s,"8f5a36")
		for i in 9:m.bolita(x+cos(i*2.4)*.2*s,y+(1.02+.16*sin(i*1.7))*s,z+sin(i*2.4)*.2*s,.42*s,.4*s,.42*s,VERDES[i%4])
	else:hortensia(x,z,.36*s,ROSAS if kind==0 else VIOLETAS,y+.42*s)
static func arbol(x,z,pink=true,s=1.,tones=[]):
	choca(x,z,.5,.5)
	for t in [[0.,0.,.0],[.5,.35,.1],[-.5,.3,-.1],[.1,-.45,.3]]:
		m.tira([Vector3(x,0,z),Vector3(x+.06*s,.8*s,z),Vector3(x+t[0]*.55*s,1.6*s,z+t[2]*s),Vector3(x+t[0]*1.3*s,2.4*s+t[1]*s*.4,z+t[2]*2.*s)],.17*s,.05*s,"8a5638",1.,7,3)
	if tones.is_empty():tones=COPAS[0 if pink else 1]
	for i in 34:
		var a=i*2.4
		var h=1.-i/33.
		var r=sqrt(maxf(0.,1.-pow(h*1.7-.75,2.)))*1.15*s
		m.bolita(x+cos(a)*r,(2.05+h*1.75)*s,z+sin(a)*r*.85,(.72+.12*(i%3))*s,(.56+.1*(i%2))*s,.7*s,tones[i%4],Vector3(0,a,.2*(i%3)))
	m.bola(x,2.85*s,z,1.7*s,1.5*s,1.5*s,tones[2])
static func farolito(x,y,z,wall=true):
	if wall:m.tira([Vector3(x,y+.1,z),Vector3(x,y+.36,z+.05),Vector3(x,y+.36,z+.2),Vector3(x,y+.24,z+.22)],.022,.022,"3b3444",1.,6,3)
	var pz=z+(.22 if wall else 0.)
	m.cono(x,y+.21,pz,.15,.13,"3b3444")
	l.caja(x,y+.02,pz,.17,.26,.17,"ffe28a")
	for a in [[-1,-1],[1,-1],[-1,1],[1,1]]:m.caja(x+a[0]*.09,y+.02,pz+a[1]*.09,.025,.28,.025,"3b3444")
	m.caja(x,y-.13,pz,.23,.05,.23,"3b3444")
static func farol_bajo(x,z):
	choca(x,z,.2,.2)
	m.palo_v(x,.25,z,.05,.5,"3b3444")
	farolito(x,.64,z,false)
static func piedra(x,y,z,w,h,d):
	m.caja(x,y,z,w,h,d,f.piedra)
	var rows=maxi(1,int(h/.3))
	for j in rows:
		var n=maxi(1,int(w/.42))
		for i in n:
			var px=x-w*.5+w*(i+.5+(.25 if j%2 else -.25)*.8)/n
			m.caja(clampf(px,x-w*.5+.16,x+w*.5-.16),y-h*.5+h*(j+.5)/rows,z+d*.5,minf(w*.95,w/n*.86),h/rows*.84,.05,Color(f.piedra).lightened(.1*((i+j*2)%3)-.05).to_html(false))
static func pilar(x,z,h=1.05):
	choca(x,z,.6,.6)
	piedra(x,h*.5,z,.52,h,.52)
	m.caja(x,h+.06,z,.64,.14,.64,f.claro)
static func chimenea(x,z,y0,y1,brick=""):
	var old=f.piedra
	if brick!="":f.piedra=brick
	piedra(x,(y0+y1)*.5,z,.8,y1-y0,.7)
	f.piedra=old
	m.caja(x,y1+.09,z,1.,.2,.9,f.claro)
	for s in [-1,1]:m.caja(x+s*.28,y1+.33,z,.1,.3,.5,"4a4c62")
	m.caja(x,y1+.5,z,.84,.1,.74,"4a4c62")
static func baranda(x0,x1,y,z,c,h=.85):
	var w=x1-x0
	m.caja((x0+x1)*.5,y+h,z,w+.1,.1,.14,c)
	m.caja((x0+x1)*.5,y+.12,z,w,.08,.1,c)
	var n=maxi(2,int(w/.24))
	for i in n+1:m.caja(x0+w*i/n,y+h*.5,z,.06,h-.1,.06,c)
	for x in [x0,x1]:m.caja(x,y+h*.52,z,.14,h+.12,.14,c)
static func mirador(x,z,w,sill=.85,top=2.75):
	choca(x,z+.3,w,.6)
	# Ventanal saliente de tres caras, con zócalo de piedra.
	piedra(x,sill*.5,z+.3,w,sill,.6)
	m.caja(x,sill+.04,z+.34,w+.2,.12,.76,f.claro)
	huecos.append(Rect2(x-w*.5+.06,sill+.08,w-.12,top-sill-.08))
	for s in [-1,1]:
		m.caja(x+s*(w*.5-.04),(sill+top)*.5,z+.56,.09,top-sill,.09,f.marco)
		m.caja(x+s*(w*.5-.04),(sill+top)*.5,z+.06,.09,top-sill,.12,f.marco)
		v.caja(x+s*(w*.5-.04),(sill+top)*.5,z+.31,.02,top-sill-.1,.42,"d9f2fb2b")
		m.caja(x+s*(w*.5-.16),(sill+top)*.5,z+.46,.18,top-sill-.15,.04,"fff6ee")
	vidrio(x,(sill+top)*.5,z+.56,w-.14,top-sill-.1)
	for i in [1,2]:m.caja(x-w*.5+w*i/3.,(sill+top)*.5,z+.56,.045,top-sill,.06,f.marco)
	m.caja(x,top-.45,z+.57,w,.05,.05,f.marco)
	# Banco con almohadones del lado de adentro.
	m.caja(x,sill-.02,z+.18,w-.1,.14,.66,"d99a68")
	for i in 2:m.bola(x+(i-.5)*w*.45,sill+.2,z+.3,w*.36,.3,.22,["f0a08a","a57be8"][i],Vector3(-.3,0,0))
	m.caja(x,top+.05,z+.32,w+.2,.14,.7,f.claro)
static func toldo(x,y,z,w,c,d=1.,light="fff6ee"):
	var n=maxi(5,int(w/.32))
	if n%2==0:n+=1
	for i in n:
		var px=x-w*.5+w*(i+.5)/n
		var tint=c if i%2==0 else light
		m.caja(px,y,z+d*.5,w/n+.01,.08,d*1.12,tint,Vector3(.48,0,0))
		m.tubo(px,y-d*.27-.12,z+d*1.,w/n*.5,.07,tint,Vector3(PI/2,0,0))
		m.caja(px,y-d*.27-.04,z+d*1.,w/n+.01,.18,.07,tint)
static func enredadera(points,colors,hang=true):
	m.tira(points,.05,.03,"6a8a45",1.,5,3)
	for i in points.size()-1:
		for j in 5:
			var p=points[i].lerp(points[i+1],j/5.)
			for t in 2:m.bolita(p.x+.14*sin(j*3.+t*2.),p.y+.12*cos(j*2.+t*3.),p.z+.07+.05*t,.3,.26,.16,VERDES[(i+j+t)%4])
			if (i*5+j)%3==0:
				if hang:for t in 5:m.bolita(p.x+.05*sin(t*2.),p.y-.16-.12*t,p.z+.2,.23-.03*t,.17,.2-.025*t,colors[t%colors.size()])
				else:
					for t in 3:m.bolita(p.x+.1*cos(t*2.1),p.y+.1*sin(t*2.1),p.z+.2,.2,.19,.14,colors[t%colors.size()])
static func pergola(x0,x1,z0,z1,h=2.75):
	for x in [x0,x1]:choca(x,z1,.2,.2)
	for x in [x0,x1]:
		for z in [z0,z1]:m.caja(x,h*.5,z,.17,h,.17,f.madera)
	for z in [z0,z1]:m.caja((x0+x1)*.5,h,z,x1-x0+.5,.18,.16,f.madera)
	for i in 6:m.caja(lerpf(x0,x1,i/5.),h+.15,(z0+z1)*.5,.12,.14,z1-z0+.7,f.madera)
	enredadera([Vector3(x0-.1,h+.28,z1+.1),Vector3((x0+x1)*.5,h+.36,z1+.12),Vector3(x1+.1,h+.28,z1+.1),Vector3(x1+.15,h*.6,z1+.05),Vector3(x1+.12,.3,z1)],VIOLETAS)
	for i in 7:l.bolita(lerpf(x0+.2,x1-.2,i/6.),h-.24-.08*sin(i*PI/6.),z1-.05,.12,.14,.12,"fff0a8")
static func mesita(x,z,c="fff0dd",chair="e0a35f",seat="f7d9c0",y=0.):
	choca(x,z,2.,.8)
	m.tubo(x,y+.72,z,.42,.07,c)
	m.palo_v(x,y+.36,z,.05,.7,"4a4352")
	m.tubo(x,y+.03,z,.24,.05,"4a4352")
	maceta(x,z,0,y+.75,.42)
	for s in [-1,1]:
		var px=x+s*.78
		m.tubo(px,y+.42,z,.25,.09,seat)
		for a in [[-1,-1],[1,-1],[-1,1],[1,1]]:m.palo_v(px+a[0]*.17,y+.2,z+a[1]*.17,.03,.4,chair)
		m.tira([Vector3(px+s*.2,y+.42,z-.22),Vector3(px+s*.27,y+.86,z-.17),Vector3(px+s*.28,y+.98,z),Vector3(px+s*.27,y+.86,z+.17),Vector3(px+s*.2,y+.42,z+.22)],.032,.032,chair,1.,6,3)
		m.bola(px+s*.23,y+.7,z,.06,.42,.34,seat)
static func buzon(x,z,c):
	choca(x,z,.3,.4)
	m.caja(x,.5,z,.12,1.,.12,"fff6ee" if c!="4a3a44" else "7a452f")
	m.caja(x,1.08,z,.3,.24,.46,c)
	m.pieza("tubo",Vector3(x,1.2,z),Vector3(.3,.46,.28),c,Vector3(PI/2,0,0))
	for t in [-1,1]:m.bolita(x+t*.04,1.16,z+.235,.1,.1,.03,"ffb3dc")
	m.caja(x+.18,1.25,z,.03,.24,.06,"ff6f6f")
static func cerco(x0,x1,z,c="fffaf2"):
	choca((x0+x1)*.5,z,x1-x0,.14)
	var n=maxi(1,int((x1-x0)/.32))
	for i in n+1:
		var x=lerpf(x0,x1,i/float(n))
		m.caja(x,.36,z,.17,.66,.06,c)
		m.cono(x,.76,z,.1,.16,c)
	for y in [.24,.52]:m.caja((x0+x1)*.5,y,z-.04,x1-x0,.07,.05,c)
static func bici(x,z,c):
	choca(x,z,1.4,.4)
	for s in [-1,1]:
		for i in 14:
			var a=TAU*i/14.
			m.barra(Vector3(x+s*.46+cos(a)*.29,.32+sin(a)*.29,z),Vector3(x+s*.46+cos(a+TAU/14.)*.29,.32+sin(a+TAU/14.)*.29,z),.03,"4a4352")
		for i in 4:m.barra(Vector3(x+s*.46-cos(i*PI/4.)*.27,.32-sin(i*PI/4.)*.27,z),Vector3(x+s*.46+cos(i*PI/4.)*.27,.32+sin(i*PI/4.)*.27,z),.008,"e8e4f0")
	for p in [[-.46,.32,-.16,.72],[-.46,.32,0,.32],[0,.32,.36,.74],[-.16,.72,0,.32],[-.13,.62,.36,.72],[.46,.32,.34,.92],[-.16,.72,-.19,.84]]:m.barra(Vector3(x+p[0],p[1],z),Vector3(x+p[2],p[3],z),.028,c)
	m.bola(x-.19,.88,z,.26,.09,.17,"8a5638")
	m.barra(Vector3(x+.33,.95,z-.2),Vector3(x+.33,.95,z+.2),.022,"8a5638")
	m.caja(x+.56,.82,z,.28,.2,.26,"d99a55")
	mata(x+.56,.95,z,.26,["ffd3e6","fff6de","ff9ec7"],1.6)
static func banco(x,z,c="c9773f"):
	choca(x,z-.1,1.7,.6)
	for i in 3:m.caja(x,.46,z-.12+i*.14,1.7,.06,.11,c)
	for i in 3:m.caja(x,.66+i*.15,z-.27-i*.03,1.7,.11,.05,c)
	for s in [-1,1]:
		m.caja(x+s*.75,.23,z-.02,.08,.46,.46,"3b3444")
		m.caja(x+s*.75,.75,z-.3,.08,.6,.06,"3b3444")
static func guirnalda(x0,x1,y,z,n=7):
	for i in n:
		var u=i/float(n-1)
		l.bolita(lerpf(x0,x1,u),y-.12*sin(u*PI),z,.12,.14,.12,"fff0a8")
	m.tira([Vector3(x0,y+.08,z),Vector3((x0+x1)*.5,y-.05,z),Vector3(x1,y+.08,z)],.012,.012,"4a3a44",1.,4,4)

# ---- Casa completa ----
# techo: todo lo que está arriba de la planta baja (se aparta al entrar).
static func armar_arriba(kind,w,d):
	empezar(FICHA[kind])
	var hw=w*.5
	var top=6.55
	var split=.35
	# Cuerpo izquierdo al frente, cuerpo derecho retirado con balcón.
	m.caja((-hw+split)*.5,5.3,-d*.5,hw+split,2.5,d-.1,f.muro)
	m.caja((split+hw)*.5,5.3,-d*.5-.55,hw-split,2.5,d-1.2,f.muro)
	m.caja(0,4.08,-d*.5,w+.16,.16,d+.16,f.claro)
	aguas_lado(-hw+.4,hw,top,-d,-1.15,1.5)
	aguas_frente((-hw+split)*.5,top,-d*.6,0.,hw+split,1.75,"",.34,true)
	var gx=(-hw+split)*.5
	match kind:
		0:
			ventana(gx,5.4,0.,1.25,1.1,2,true)
			postigos(gx,5.4,0.,1.35,1.2,"3f9488")
			jardinera(gx,4.62,0.02,1.75,ROSAS)
			ventana(1.75,5.35,-1.15,1.35,1.75,2,false,3)
			chimenea(2.1,-2.6,7.,9.2)
			enredadera([Vector3(.55,4.2,-.98),Vector3(.7,5.2,-1.),Vector3(.55,6.3,-1.)],VERDES,false)
			farolito(.95,6.,-1.15)
		1:
			ventana(gx,5.4,0.,1.5,1.1,2,true)
			postigos(gx,5.4,0.,1.6,1.25,"2f9a96",true)
			jardinera(gx,4.62,.02,1.9,ROSAS)
			chimenea(2.2,-2.7,7.,9.)
			# Torrecita vidriada.
			m.tubo(1.75,5.35,-.65,1.02,2.3,f.claro)
			for i in 5:
				var a=lerpf(-1.25,1.25,i/4.)
				l.caja(1.75+sin(a)*1.,5.5,-.65+cos(a)*1.,.46,1.15,.06,"ffdc92",Vector3(0,a,0))
				m.caja(1.75+sin(a)*1.02,5.5,-.65+cos(a)*1.02,.04,1.15,.07,f.marco,Vector3(0,a,0))
				m.caja(1.75+sin(a)*1.02,5.5,-.65+cos(a)*1.02,.46,.05,.07,f.marco,Vector3(0,a,0))
			m.cono(1.75,6.95,-.65,1.3,.95,"6f8fc0")
			m.bola(1.75,7.45,-.65,.16,.2,.16,"4a5a80")
			for i in 8:m.barra(Vector3(1.75+cos(i*PI/4.)*1.28,6.5,-.65+sin(i*PI/4.)*1.28),Vector3(1.75,7.42,-.65),.03,"54709c")
			enredadera([Vector3(2.92,1.,.12),Vector3(3.02,3.,.12),Vector3(2.9,4.6,.1),Vector3(3.,6.,-.5)],VIOLETAS,false)
			for i in 3:m.caja(gx,7.1-.0*i,.34,1.6,.09,.07,f.madera)
		2:
			ventana(gx,5.4,0.,1.3,1.05,2,true)
			postigos(gx,5.4,0.,1.4,1.15,"8a5548")
			jardinera(gx,4.62,.02,1.85,ROSAS)
			ventana(1.75,5.3,-1.15,1.5,1.8,2,false,3)
			chimenea(-2.5,-3.2,6.4,9.3)
			guirnalda(.5,2.95,6.35,.02)
		3:
			ventana(gx,5.45,0.,1.35,1.05,3,true,3)
			postigos(gx,5.45,0.,1.45,1.15,"8a62b8")
			jardinera(gx,4.62,.02,1.85,ROSAS,"fdf4ea")
			ventana(1.75,5.3,-1.15,1.4,1.75,2,false,3)
			chimenea(-2.4,-3.2,6.4,9.,"d9774f")
			guirnalda(.5,2.95,6.35,.02)
			enredadera([Vector3(2.9,4.6,.1),Vector3(2.98,5.5,.05),Vector3(2.75,6.35,.05)],VIOLETAS,false)
		4:
			ventana(gx,5.35,0.,2.1,.95,3,true)
			jardinera(gx,4.6,.02,2.3,ROSAS)
			ventana(1.75,5.3,-1.15,1.45,1.8,2,false,3)
			chimenea(-3.3,-2.2,.0,8.9)
			for x in [-2.85,.2]:farolito(x,5.6,0.)
			farolito(2.75,5.7,-1.15)
	if kind!=1:
		# Balcón con baranda y macetas.
		m.caja((split+hw)*.5,4.2,-.5,hw-split,.16,1.35,f.madera if kind!=3 else "fff6ec")
		baranda(split+.12,hw-.05,4.28,.1,f.madera if kind!=3 else "fffaf2")
		m.caja(hw-.1,5.4,.02,.14,2.3,.14,f.madera)
		jardinera(split+.6,4.98,.06,.8,[["ff8fcb","ffb3dc"],[],["8a86d9","b0a4f0"],VIOLETAS,["78bf57","ff8fcb"]][kind])
		jardinera(hw-.55,4.98,.06,.75,[["ffffff","ffd3e6"],[],["78bf57","8a86d9"],VIOLETAS,["78bf57","93d163"]][kind])

# frente: planta baja, porche y jardín. "abierta" deja el hueco de la puerta de verdad.
static func armar_abajo(kind,w):
	empezar(FICHA[kind])
	var hw=w*.5
	for s in [-1,1]:
		var x=s*(hw+1.5)*.5
		piedra(x,.42,.1,hw-1.5,.84,.12)
		m.caja(s*1.58,1.5,.06,.2,3.05,.26,f.claro)
	m.caja(0,3.5,0,3.1,1.,.2,f.muro)
	m.caja(0,3.08,.06,3.36,.18,.26,f.claro)
	for s in [-1,1]:farolito(s*1.86,2.25,.1)
	# Escalones y camino de lajas.
	for i in 2:m.caja(0,.05-.02*i,.35+.4*i,3.2+.25*i,.1-.04*i,.5,Color(f.piedra).lightened(.18).to_html(false))
	for i in 4:
		for j in 3:m.caja((j-1)*.85+(.2 if i%2 else -.1),.018,1.2+i*.42,.78,.035,.38,["ecc9b4","e2bba8","f2d6c2"][(i+j)%3])
	match kind:
		0:
			mirador(-2.3,.0,1.5)
			alero(-3.05,-1.55,2.85,1.,.7)
			ventana_real(2.3,1.75,.1,1.05,1.7,2)
			pergola(1.9,4.3,.25,2.1)
			mesita(3.2,1.2)
			aguas_frente(0,3.05,.0,1.05,3.7,1.05,"",.22,true)
			arbol(-4.1,.4,true,.95)
			for s in [-1,1]:
				pilar(s*4.45,2.7)
				farolito(s*4.45,1.36,2.7,false)
			baranda(1.75,4.15,.0,2.7,f.madera,.62)
			lavanda(-3.75,2.45,9)
			hortensia(-2.4,2.4,.42,ROSAS)
			m.bola(-3.05,.14,2.55,.62,.4,.46,"d8bfae")
			buzon(-1.75,2.5,"3f9488")
		1:
			toldo(-2.28,2.95,.1,1.75,"a259d0",1.05)
			ventana_real(-2.28,1.75,.1,1.15,1.4,3)
			jardinera(-2.28,.78,.1,1.45,VIOLETAS)
			ventana_real(2.3,1.8,.1,.95,1.4,2)
			aguas_frente(0,3.05,.0,1.05,3.7,1.1,"",.22,true)
			arbol(-4.15,.5,true,.9)
			farolito(-3.55,1.7,.95,false)
			cerco(-4.4,-1.7,2.65)
			cerco(1.75,4.4,2.65)
			for i in 3:hortensia(-3.9+i*.9,2.25,.36,ROSAS)
			for i in 5:m.bolita(4.05+.25*cos(i*1.3),.6+.2*sin(i),1.2,.7,.75,.7,VERDES[i%4])
			bici(3.2,3.,"ec86a8")
			buzon(-1.6,2.85,"3fa79c")
			for i in 5:m.caja(-1.1+i*.55,.1,.57,.45,.08,.02,["6f9fe0","fff6ee"][i%2])
		2:
			ventana_real(-2.3,1.85,.1,1.15,1.35,3)
			ventana_real(2.3,1.85,.1,1.15,1.35,3)
			alero(-3.2,-1.7,3.1,1.,.75)
			alero(1.7,3.2,3.1,1.,.75)
			aguas_frente(0,3.15,.0,1.35,3.9,1.15,"",.24,true)
			for s in [-1,1]:
				piedra(s*1.78,.5,1.3,.5,1.,.5)
				m.caja(s*1.78,2.05,1.3,.26,2.1,.26,f.madera)
				maceta(s*2.3,1.35,0,.0,1.)
			enredadera([Vector3(.3,4.1,1.5),Vector3(1.2,3.6,1.55),Vector3(1.95,3.1,1.5)],VIOLETAS)
			arbol(-4.2,.6,true,1.05)
			arbol(4.2,.4,false,1.)
			banco(-3.1,2.35)
			lavanda(-2.2,1.7,7)
			lavanda(3.1,1.6,8)
			hortensia(3.9,1.7,.4,["ffffff","fff0f6"])
			for x in [-4.4,-1.75,1.75,4.4]:farol_bajo(x,2.75)
			buzon(3.55,2.7,"4a3a44")
		3:
			mirador(2.3,.0,1.5)
			alero(1.5,3.15,2.85,1.,.7)
			alero(-3.2,1.6,3.1,1.75,.85)
			for x in [-3.,-1.72,1.35]:
				piedra(x,.5,1.55,.44,1.,.44)
				m.caja(x,2.05,1.55,.26,2.1,.26,"fdf4ea")
				m.caja(x,3.,1.55,.4,.14,.4,"fdf4ea")
			ventana_real(-2.3,1.85,.1,.9,1.3,2)
			maceta(-2.35,.85,0)
			arbol(-4.2,.5,false,1.)
			arbol(4.25,.4,true,.85)
			cerco(3.4,4.5,2.4)
			bici(3.85,2.85,"ff6fae")
			hortensia(2.2,1.75,.5,["a57be8","7f9cf0","c3a0f4"])
			hortensia(3.1,1.8,.36,["ffffff","fff6c4"])
			for x in [-1.75,1.75,3.05]:farol_bajo(x,2.7)
			buzon(-3.2,2.6,"e2483f")
			m.bola(-3.8,.16,2.5,.6,.42,.46,"d8bfae")
		4:
			mirador(-2.3,.0,1.55)
			alero(-3.25,-1.5,2.9,1.05,.75)
			ventana_real(2.3,1.85,.1,1.2,1.4,3)
			jardinera(2.3,.86,.1,1.3,["ff8f6a","ffb3dc"])
			aguas_frente(0,3.1,.0,1.2,3.8,1.25,"",.24,true)
			for s in [-1,1]:
				piedra(s*1.8,.3,1.15,.56,.6,.56)
				maceta(s*1.8,1.15,1,.6,1.05)
			arbol(4.1,.9,true,.95)
			piedra(-3.1,.2,1.6,2.1,.4,.5)
			hortensia(-3.4,1.65,.4,ROSAS,.35)
			for i in 4:m.bolita(-2.6+i*.2,.62,1.65,.3,.6,.3,VERDES[i%4],Vector3(0,0,(i-1.5)*-.4))
			bici(-3.7,2.6,"a566cf")
			for x in [-1.75,1.75]:farol_bajo(x,2.6)
			hortensia(3.1,2.,.36,VIOLETAS)
			m.bola(3.75,.18,2.2,.55,.46,.44,"c9bcc4")
	for s in [-1,1]:pared(s*(hw+1.5)*.5,2.,0,hw-1.5,4.,.2,f.muro)
	# Césped del frente con borde de piedra.
	for s in [-1,1]:
		m.caja(s*3.15,.0,1.62,3.,.05,2.9,"8fd06a")
		m.caja(s*3.15,.03,3.1,3.1,.1,.14,"ecd3c2")
# Hoja de puerta con vidrio repartido, corona y picaporte.
static func hoja(x,z,c,s,corona=true):
	var dark=Color(c).darkened(.12).to_html(false)
	huecos=[Rect2(x-.51,1.5,1.02,1.1)]
	pared(x,1.45,z,1.46,2.9,.12,c)
	vidrio(x,2.05,z,1.02,1.1)
	for i in 2:m.caja(x-.17+i*.34,2.05,z+.03,.05,1.1,.1,c)
	for i in 2:m.caja(x,1.87+i*.36,z+.03,1.02,.05,.1,c)
	for i in 2:m.caja(x-.3+i*.6,.78,z+.07,.46,.9,.04,dark)
	m.barra(Vector3(x-s*.58,1.1,z+.14),Vector3(x-s*.58,1.42,z+.14),.035,"f0c060")
	for i in 10 if corona else 0:
		var a=TAU*i/10.
		m.bolita(x+cos(a)*.24,2.05+sin(a)*.24,z+.12,.17,.17,.1,VERDES[i%4] if i%3 else "ff8fcb")
# ---- Colocación ----
# Cada pieza se arma una sola vez y se comparte. En mallas/ quedan ya armadas (qa/hornear.gd) para que el juego abra rápido.
static var listas={}
static var horneando=false
static func pieza(parent,clave,armar,tag=""):
	if not listas.has(clave):
		var path="res://mallas/"+clave
		if not horneando and ResourceLoader.exists(path+".res"):
			var solid=load(path+".res")
			listas[clave]=[solid,load(path+"_luz.res") if ResourceLoader.exists(path+"_luz.res") else null,load(path+"_vidrio.res") if ResourceLoader.exists(path+"_vidrio.res") else null,solid.get_meta("choques",[])]
		else:
			armar.call()
			listas[clave]=[m.malla(),l.malla() if not l.vert.is_empty() else null,v.malla() if not v.vert.is_empty() else null,choques.duplicate()]
	var ready=listas[clave]
	for i in 3:
		if ready[i]==null:continue
		var n=MeshInstance3D.new()
		n.mesh=ready[i]
		n.material_override=[Molde.pintura,brillo,cristal][i].call()
		if i==2:n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(n)
		if tag!="":n.set_meta("parte",tag)
	return ready[3]
static func centros(span):
	var many=maxi(1,int(span/3.4))
	return range(many).map(func(i):return -span*.5+span*(i+.5)/many)
# Pared lateral o de fondo con sus ventanas, igual para casas y comercios.
static func medianera(ficha,parent,clave,span,centros):
	return pieza(parent,"muro_%s_%d_%d"%[clave,int(span),centros.size()],func():
		empezar(ficha)
		for x in centros:ventana_real(x,2.05,.06,1.36,1.26,2,1,-.08)
		pared(0,2.,0,span,3.96,.16,f.muro)
		m.caja(0,1.13,.1,span,.1,.1,"ffefd9"))
static func arriba(kind,parent,w,d):return pieza(parent,"casa_%d_techo_%d"%[kind,int(d)],func():armar_arriba(kind,w,d),"techo")
static func abajo(kind,parent,w):return pieza(parent,"casa_%d_frente"%kind,func():armar_abajo(kind,w),"frente")
static func llano(k):return {"Café":"cafe","Heladería":"heladeria","Veterinaria":"veterinaria","Súper":"super"}[k]
static func negocio(kind,parent,w):return pieza(parent,llano(kind)+"_frente",func():armar_negocio(kind,w),"frente")
static func cumbre(kind,parent,w,d):return pieza(parent,llano(kind)+"_techo",func():armar_cumbre(kind,w,d),"techo") if kind in ["Café","Veterinaria"] else []
static func puerta(ficha,parent,s,corona,clave):
	return pieza(parent,"puerta_"+clave+("_i" if s<0 else "_d"),func():
		empezar(ficha)
		hoja(0.,0.,f.puerta,s,corona))
# Mesas de afuera de cada comercio.
const JUEGOS={"Café":["8a5fc0","c3a0f4","f7e6d0","c98a4a","ff9ecb"],"Heladería":["ff79bd","ffd3e6","ff9ecb","fff6ee","ff8fc4"],"Veterinaria":["8a5fd0","ffd9e6","f3e6ff","fff6ee","a57be8"]}
static func terraza(kind,parent):
	return pieza(parent,"mesa_"+llano(kind),func():
		empezar(NEGOCIO[kind])
		var c=JUEGOS[kind]
		sombrilla(0,0,c[0],c[1])
		mesita(0,0,c[2],c[3],c[4]))
static func muestra(parent,what):
	var turn=Node3D.new()
	parent.add_child(turn)
	turn.rotation.y=PI
	var shop=NEGOCIO.has(what)
	var ficha=NEGOCIO[what] if shop else FICHA[int(what)]
	if shop:
		var w=26. if what=="Súper" else 9.
		negocio(what,turn,w)
		cumbre(what,turn,w,11.)
	else:
		arriba(int(what),turn,6.,6.)
		abajo(int(what),turn,6.)
	for s in [-1,1]:
		var n=Node3D.new()
		turn.add_child(n)
		n.position.x=s*.74
		puerta(ficha,n,s,not shop,"muestra")

# ---- Comercios ----
const NEGOCIO={
	"Café":{"muro":"f6d6a4","teja":"d9785a","tipo":"teja","puerta":"8a5fc0","marco":"8a5fc0","madera":"a8643a","claro":"f7e2c4","piedra":"dfc29c"},
	"Heladería":{"muro":"f79ac6","teja":"b58ae6","tipo":"pizarra","puerta":"8a5fc0","marco":"8a5fc0","madera":"b58ae6","claro":"fff0dc","piedra":"f3d3bd"},
	"Veterinaria":{"muro":"f8e0c0","teja":"8a55cf","tipo":"pizarra","puerta":"7d4fbd","marco":"7d4fbd","madera":"b56f3f","claro":"f1d3c6","piedra":"e3bf94"},
	"Súper":{"muro":"f0cfa6","teja":"a35fd6","tipo":"pizarra","puerta":"7d3fb5","marco":"7d3fb5","madera":"a35fd6","claro":"e6c7dc","piedra":"e3bf94"}}
static func letrero(x,y,z,w,h,edge,fill):
	# Cartel de bordes redondeados: marco y fondo.
	for i in 2:
		var g=.0 if i==0 else .1
		var c=edge if i==0 else fill
		m.caja(x,y,z+i*.05,w-h,h-g*2.,.16,c)
		for s in [-1,1]:m.tubo(x+s*(w-h)*.5,y,z+i*.05,(h-g*2.)*.5,.16,c,Vector3(PI/2,0,0))
static func huella(x,y,z,s,c):
	m.bola(x,y-.1*s,z,.62*s,.5*s,.08,c)
	for i in 4:m.bola(x+(i-1.5)*.27*s,y+(.27 if i in [1,2] else .12)*s,z,.22*s,.3*s,.08,c,Vector3(0,0,-(i-1.5)*.2))
static func cucurucho(x,y,z,s):
	m.cono(x,y-.45*s,z,.42*s,1.1*s,"e8a552",Vector3(PI,0,0))
	for t in [-1,1]:for i in 3:m.barra(Vector3(x+t*(.3-.12*i)*s,y-.02*s,z+.3*s),Vector3(x+t*(-.14+.04*i)*s,y-(.45+.15*i)*s,z+.28*s),.02*s,"c98336")
	m.bola(x-.28*s,y+.25*s,z,.72*s,.66*s,.62*s,"8fe0cc")
	m.bola(x+.28*s,y+.25*s,z,.72*s,.66*s,.62*s,"ffdf7a")
	m.bola(x,y+.68*s,z,.76*s,.7*s,.66*s,"ff6fb4")
	for i in 7:m.bolita(x-.45*s+i*.15*s,y+(.3+.5*sin(i*PI/6.))*s,z+.33*s,.08*s,.08*s,.05*s,["7a4530","fff6de","7fd6ff"][i%3])
static func taza(x,y,z,s,c="fff0d8"):
	m.tubo(x,y,z,.36*s,.4*s,c)
	m.bola(x,y-.18*s,z,.7*s,.4*s,.7*s,c)
	m.tubo(x,y-.36*s,z,.52*s,.06*s,c)
	m.tubo(x,y+.2*s,z,.32*s,.03*s,"7a4530")
	m.tira([Vector3(x+.32*s,y+.12*s,z),Vector3(x+.6*s,y+.08*s,z),Vector3(x+.54*s,y-.18*s,z),Vector3(x+.28*s,y-.2*s,z)],.05*s,.05*s,c,1.,6,4)
	for i in 3:m.tira([Vector3(x+(i-1)*.18*s,y+.34*s,z),Vector3(x+(i-1)*.18*s+.07*s,y+.5*s,z),Vector3(x+(i-1)*.18*s-.05*s,y+.66*s,z),Vector3(x+(i-1)*.18*s,y+.8*s,z)],.035*s,.012*s,"fffaf0",1.,5,3)
static func foco(x,y,z):
	m.tira([Vector3(x,y,z),Vector3(x,y+.34,z+.1),Vector3(x,y+.36,z+.42),Vector3(x,y+.14,z+.5)],.035,.035,"4a3f5a",1.,6,4)
	m.cono(x,y+.03,z+.5,.27,.26,"4a3f5a")
	l.bolita(x,y-.1,z+.5,.26,.18,.26,"fff0a8")
static func pizarron(x,z,kind):
	choca(x,z,.86,.6)
	for s in [-1,1]:
		m.caja(x,.62,z+s*.16,.86,1.24,.06,"c98a4a",Vector3(-s*.2,0,0))
		m.caja(x,.66,z+s*.2,.7,1.,.05,"3a3444",Vector3(-s*.2,0,0))
	match kind:
		"taza":taza(x,.72,z+.24,.42)
		"helado":
			m.cono(x,.52,z+.27,.13,.36,"f0c48a",Vector3(PI,0,0))
			m.bola(x,.8,z+.21,.3,.28,.08,"ff9ecb")
		"huella":huella(x,.72,z+.22,.62,"fff6ee")
		"oferta":
			m.caja(x,1.02,z+.15,.6,.2,.04,"e8445a",Vector3(-.2,0,0))
			for i in 3:m.bola(x-.15,.8-.2*i,z+.2+.04*i,.17,.14,.05,["ffd257","9fd8f5","e0a35f"][i])
			for i in 3:m.caja(x+.15,.8-.2*i,z+.2+.04*i,.2,.12,.04,"e8445a",Vector3(-.2,0,0))
static func sombrilla(x,z,c,edge):
	m.palo_v(x,1.45,z,.045,2.6,"b5763f")
	m.cono(x,2.72,z,1.3,.55,c)
	for i in 8:
		var a=(i+.5)*TAU/8.
		m.bolita(x+cos(a)*1.14,2.45,z+sin(a)*1.14,.62,.12,.62,edge)
	m.bolita(x,3.04,z,.14,.18,.14,"b5763f")
static func vidriera(x,z,w,sill=.8,top=2.85):
	# Caja saliente: lo que se exhibe queda detrás del vidrio, y por atrás se ve el local.
	piedra(x,sill*.5,z+.15,w+.2,sill,.42)
	m.caja(x,sill+.03,z+.2,w+.3,.1,.62,f.claro)
	m.caja(x,top+.04,z+.18,w+.24,.12,.52,f.marco)
	huecos.append(Rect2(x-w*.5,sill+.08,w,top-sill-.1))
	for s in [-1,1]:
		m.caja(x+s*(w*.5+.03),(sill+top)*.5,z+.38,.1,top-sill,.1,f.marco)
		m.caja(x+s*(w*.5+.03),(sill+top)*.5,z+.0,.1,top-sill,.12,f.marco)
		v.caja(x+s*(w*.5+.03),(sill+top)*.5,z+.2,.02,top-sill-.1,.28,"d9f2fb2b")
	vidrio(x,(sill+top)*.5,z+.39,w,top-sill-.06)
	m.caja(x,top-.4,z+.4,w,.05,.05,f.marco)
	m.caja(x,(sill+top)*.5,z+.4,.05,top-sill,.05,f.marco)
	# Tira de focos que alumbra lo exhibido.
	m.caja(x,top-.07,z+.2,w-.2,.06,.14,f.claro)
	for i in 4:l.bolita(x+(i-1.5)*w*.24,top-.13,z+.2,.13,.1,.13,"fff0b0")
static func frutero(x,y,z,k,s=1.):
	m.caja(x,y,z,.5*s,.16*s,.3*s,"c98a4a")
	for i in 6:m.bolita(x+((i%3)-1)*.15*s,y+.13*s+.07*s*floori(i/3.),z+.04*s,.18*s,.17*s,.18*s,["ff5f50","8fd04f","ffb03a","ffd257"][k%4])
static func armar_cumbre(kind,w,depth):
	# Lo que está por encima de la pared: techo, chimenea y cartel del frontón.
	empezar(NEGOCIO[kind])
	var hw=w*.5
	match kind:
		"Café":
			aguas_frente(0,4.,-depth,.1,w+.1,1.95,"",.45,true)
			chimenea(hw-1.2,-2.4,4.6,7.1)
			letrero(0,4.45,.24,4.9,.95,"8a5fc0","8f5a3a")
			m.tubo(0,4.95,.24,.78,.16,"8a5fc0",Vector3(PI/2,0,0))
			m.tubo(0,4.95,.29,.68,.16,"8f5a3a",Vector3(PI/2,0,0))
			taza(0,5.05,.48,.62)
			for s in [-1,1]:foco(s*1.7,5.,.2)
		"Veterinaria":
			aguas_frente(0,4.,-depth,.1,w+.1,2.05,"",.45,true)
			chimenea(-hw+1.1,-2.6,4.6,7.)
			letrero(0,4.35,.28,5.3,.95,"7d4fbd","fff0dc")
			m.tubo(0,5.15,.24,.86,.16,"7d4fbd",Vector3(PI/2,0,0))
			m.tubo(0,5.15,.29,.76,.16,"fff0dc",Vector3(PI/2,0,0))
			huella(0,5.15,.4,1.15,"7d4fbd")
			m.caja(0,5.03,.46,.26,.08,.05,"4fd0c8")
			m.caja(0,5.03,.46,.08,.26,.05,"4fd0c8")
			for s in [-1,1]:foco(s*2.35,4.75,.2)
static func armar_negocio(kind,w):
	empezar(NEGOCIO[kind])
	var hw=w*.5
	# Pared del frente con el hueco de la puerta y dos vidrieras.
	for s in [-1,1]:
		m.caja(s*1.6,1.5,.08,.24,3.05,.3,f.claro)
		m.caja(s*(hw-.02),2.05,.1,.5,4.1,.42,f.claro if kind=="Heladería" else f.muro)
		piedra(s*(hw-.02),.55,.14,.56,1.1,.46)
		vidriera(s*(hw+1.62)*.5,.1,minf(hw-2.35,3.4))
		farolito(s*(hw-.02),2.35,.34)
	m.caja(0,3.6,0,3.1,1.2,.2,f.muro)
	m.caja(0,3.1,.08,3.5,.18,.3,f.claro)
	for s in [-1,1]:pared(s*(hw+1.5)*.5,2.,0,hw-1.5,4.,.2,f.muro)
	var vx=(hw+1.62)*.5
	m.caja(0,.025,1.05,2.1,.04,.95,"8a5fc0" if kind!="Súper" else "e0486a")
	match kind:
		"Café":
			toldo(0,3.32,.1,5.,"f07fc0",1.1,"fff0d8")
			for s in [-1,1]:
				enredadera([Vector3(s*1.9,4.6,.34),Vector3(s*3.1,4.,.36),Vector3(s*(hw-.15),3.2,.42),Vector3(s*(hw-.05),1.4,.45)],VIOLETAS)
				jardinera(s*vx,.62,.25,2.1,ROSAS,"b06f3f")
				maceta(s*1.95,.75,2,0,1.05)
				taza(s*vx-.4,1.75,.27,.3)
			pizarron(-1.9,1.75,"taza")
		"Heladería":
			m.caja(0,4.55,.0,w+.2,1.,.3,"f583bb")
			for s in [-1,1]:
				m.caja(s*(hw-.05),4.75,.05,.8,1.3,.6,f.claro)
				m.caja(s*(hw-.05),5.4,.05,1.,.14,.8,f.claro)
				mata(s*(hw-.05),5.6,.0,.95,ROSAS,1.4)
				for i in 5:m.bolita(s*(hw+.05)+.1*sin(i*2.),5.3-.24*i,.5,.28,.3,.2,VERDES[i%4])
				m.bola(s*3.1,4.6,.2,.7,.7,.06,"fff6de")
				m.cono(s*3.1,4.45,.24,.13,.3,"e8a552",Vector3(PI,0,0))
				m.bola(s*3.1,4.68,.24,.26,.24,.06,"ff8fc4")
				maceta(s*(hw-.55),.95,2,0,1.15)
				cucurucho(s*vx,1.95,.3,.42)
			# Frontón curvo.
			var arch=[]
			for i in 9:
				var a=PI*i/8.
				arch.append(Vector3(-cos(a)*2.9,4.95+sin(a)*1.75,.12))
			for i in 8:m.barra(arch[i],arch[i+1],.16,"b58ae6",true)
			var pts=[]
			for i in 9:pts.append(arch[i])
			m.cara(pts,"f98fc2")
			pts.reverse()
			m.cara(pts,"f98fc2")
			toldo(0,3.4,.1,w-1.1,"f571b8",1.15,"fff0d8")
			letrero(0,4.7,.3,5.4,1.05,"fff0dc","f0559f")
			cucurucho(0,6.15,.42,1.05)
			for s in [-1,1]:m.bola(s*2.35,4.7,.42,.26,.24,.06,"ffb3dc")
			m.barra(Vector3(hw,3.9,.3),Vector3(hw,3.9,1.5),.04,"4a3f5a")
			m.caja(hw,3.25,.95,.06,1.2,.9,"ff9ecb")
			pizarron(-1.95,1.6,"helado")
		"Veterinaria":
			m.caja(0,3.62,.12,w-.5,.72,.12,"7d4fbd")
			for s in [-1,1]:
				toldo(s*vx,3.2,.1,2.7,"8a5fd0",1.,"ffd9e6")
				jardinera(s*vx,.5,.25,2.2,["fff6ee","ff9ecb","a57be8"],"e6c3b4")
				maceta(s*1.98,.8,0,0,1.15)
				huella(s*1.98,.28,1.1,.3,"7d4fbd")
				for t in [-1,1]:
					m.bola(s*(hw-1.1)+t*.45,3.62,.2,.42,.4,.05,"ffffff")
					for q in [-1,1]:m.cono(s*(hw-1.1)+t*.45+q*.13,3.86,.2,.09,.2,"ffffff")
				enredadera([Vector3(s*(hw-.1),4.4,.5),Vector3(s*(hw-.05),3.5,.5),Vector3(s*(hw-.1),2.8,.48)],["ffb3dc","fff6ee"],false)
				# Vidriera: bolsas de alimento, juguetes, camita y transportadora.
				for i in 3:m.caja(s*vx+(i-1)*.52,2.05,.27,.32,.42,.08,["4fbfc4","ff8fc0","ffd257"][i])
				for i in 3:huella(s*vx+(i-1)*.52,2.05,.32,.18,"ffffff")
				m.caja(s*vx,1.8,.27,2.,.05,.12,"d99a55")
			m.bola(-vx-.4,1.2,.32,.75,.5,.16,"8a5fd0")
			m.bola(-vx+.5,1.12,.32,.5,.3,.14,"5fc4f0")
			m.bola(vx-.4,1.12,.32,.85,.36,.18,"a57be8")
			m.bola(vx-.4,1.2,.38,.6,.2,.12,"f3e6ff")
			m.barra(Vector3(vx+.3,1.1,.34),Vector3(vx+.75,1.35,.34),.07,"ffe0a0")
			for i in 2:m.caja(-hw-.1,3.,.95,.12,1.15 if i else .42,.42 if i else 1.15,"2fa79c")
			pizarron(1.95,1.75,"huella")
		"Súper":
			m.caja(0,4.45,.0,w,1.,.34,"a35fd6")
			m.caja(0,4.98,.02,w+.2,.16,.5,"8a48c0")
			var arch=[]
			for i in 9:
				var u=i/8.
				arch.append(Vector3(lerpf(-4.6,4.6,u),4.95+1.15*sin(u*PI)+(.35 if i in [0,8] else .35),.1))
			var board=[Vector3(-4.6,4.6,.14)]+arch+[Vector3(4.6,4.6,.14)]
			m.cara(board,"d98a42")
			board.reverse()
			m.cara(board,"d98a42")
			for i in 8:m.barra(arch[i],arch[i+1],.17,"a35fd6",true)
			toldo(0,3.42,.1,w-.8,"e8445a",1.2)
			letrero(0,5.1,.3,5.6,1.25,"f571c0","c97a38")
			for s in [-1,1]:
				foco(s*3.6,5.9,.1)
				m.caja(s*(hw-.05),4.95,.1,1.1,.7,.8,f.piedra)
				mata(s*(hw-.05),5.4,.1,1.3,ROSAS,1.3)
				for i in 5:m.bolita(s*(hw+.1)+.12*sin(i*2.),5.1-.24*i,.6,.3,.32,.22,VERDES[i%4])
				maceta(s*(hw-.2),1.05,0,0,1.35)
				for i in 4:frutero(s*vx+(i-1.5)*.7,1.05,.3,i if s<0 else i+2,1.1)
				for i in 8:m.caja(s*vx+(i-3.5)*.34,1.95,.27,.2,.34,.08,["ff8fc0","6fc4f0","ffd257","8fd86f"][i%4])
				m.caja(s*vx,1.74,.27,2.9,.05,.12,"d99a55")
			for i in 3:
				var bx=vx+(i-1)*.62
				m.caja(bx,.5,.95,.52,.95,.5,["8a48c0","ffc83a","4fa84f"][i])
				m.caja(bx,1.,.95,.56,.1,.54,["6a35a0","e0a820","3f8a40"][i])
				m.bola(bx,.6,1.21,.26,.26,.04,"ffffff")
			pizarron(-2.35,1.9,"oferta")
			pizarron(2.35,1.9,"oferta")

# ---- Árboles y canteros sueltos ----
const COPAS=[["ff8fcd","ffa9da","ff79bd","ffc4e6"],["8fce4f","a5dc62","74b843","bce87a"],["f2a04a","e98a3c","ffc061","dd7440"],["f4faff","dcecf8","ffffff","cfe3f2"],["b79af0","a57be8","cdb6f8","9a6fe0"]]
static func copa(i):
	# Un árbol completo por tono: 0 rosa, 1 verde, 2 otoño, 3 nieve, 4 lila.
	var clave="arbol_%d"%i
	var bin=Node3D.new()
	pieza(bin,clave,func():
		empezar(FICHA[0])
		arbol(0,0,true,1.2,COPAS[i]))
	bin.free()
	return listas[clave][0]
static func plantar(parent,i):
	var n=MeshInstance3D.new()
	n.mesh=copa(i)
	n.material_override=Molde.pintura()
	parent.add_child(n)
	return n

# ---- La casa de Mora ----
# Marco: centro de la planta alta; x de -24 a 24, frente en z=3.2, y=0 es el piso de arriba.
const MORA={"muro":"f8e6cc","teja":"62569e","tipo":"pizarra","puerta":"8a5cb8","marco":"7a55a8","madera":"a8643a","claro":"fff6ea","piedra":"dcc3a6"}
static func hastial(x,w,h,big):
	# Cuerpo saliente con techo a dos aguas, piedra arriba y ventanal con flores.
	var z=3.62
	m.caja(x,1.75,3.4,w,3.55,.44,f.muro)
	for i in 8:m.caja(x,.35+i*.42,z+.01,w-.3,.025,.02,"e6cfb2")
	for s in [-1,1]:m.caja(x+s*(w*.5-.1),1.75,3.42,.24,3.6,.5,f.claro)
	aguas_frente(x,3.5,1.,z,w,h,"",.42,true)
	for i in 3:
		var n=5-i*2
		for j in n:m.caja(x+(j-(n-1)*.5)*.62,4.05+i*.42,z+.02,.55,.35,.07,Color(f.piedra).lightened(.1*((i+j)%3)-.04).to_html(false))
	ventana(x,1.95,z,big,1.7,3,true,2)
	jardinera(x,.82,z,big+.9,ROSAS+VIOLETAS)
	for s in [-1,1]:farolito(x+s*(w*.5-.55),2.5,z)
static func armar_mora_alto():
	empezar(MORA)
	hastial(-14.4,7.4,2.6,2.7)
	hastial(15.6,7.4,2.6,2.7)
	hastial(-3.6,5.6,2.1,2.)
	for x in [-21.,-8.4,9.6,21.6]:
		ventana(x,1.85,3.28,1.9,1.5,3)
		jardinera(x,.84,3.28,2.3,ROSAS)
		if x in [-21.,21.6]:postigos(x,1.85,3.26,2.,1.6,"8a5cb8",true)
	for i in 8:
		var y=.35+i*.42
		for r in [[-24.,-18.1],[-10.7,-6.4],[-.8,3.9],[5.7,11.9],[19.3,24.]]:m.caja((r[0]+r[1])*.5,y,3.3,r[1]-r[0],.025,.02,"e6cfb2")
	# Puerta del balcón, sobre la escalera.
	m.caja(4.8,1.55,3.32,1.75,3.1,.14,f.claro)
	m.caja(4.8,1.47,3.4,1.42,2.92,.12,f.puerta)
	l.caja(4.8,1.98,3.44,1.05,1.2,.1,"ffdc92")
	for i in 2:m.caja(4.8,1.75+i*.42,3.5,1.05,.05,.03,f.puerta)
	m.caja(4.8,1.98,3.5,.05,1.2,.03,f.puerta)
	for i in 14:
		var a=TAU*i/14.
		var r=.26*(1.+.35*absf(cos(a)))
		m.bolita(4.8+sin(a)*r,2.02+cos(a)*r*.95-(.1 if absf(a-PI)<.5 else 0.),3.55,.16,.16,.1,ROSAS[i%3])
	m.bolita(5.32,1.3,3.5,.12,.16,.12,"f0c060")
	for s in [-1,1]:farolito(4.8+s*1.05,2.25,3.3)
	# Alero corrido entre los dos pisos, sin tapar la escalera.
	for r in [[-24.,1.6],[10.4,24.]]:
		var y=-.55
		faldon(Vector3(r[0]-.2,y,4.75),Vector3(r[1]+.2,y,4.75),Vector3(r[1]+.2,y+.75,3.3),Vector3(r[0]-.2,y+.75,3.3),f.teja,f.tipo)
		m.caja((r[0]+r[1])*.5,y-.1,4.7,r[1]-r[0]+.4,.18,.14,f.claro)
		guirnalda(r[0]+.6,r[1]-.6,y-.22,4.55,int((r[1]-r[0])*1.3))
	for x in [-24.,24.]:
		m.barra(Vector3(x,3.3,3.45),Vector3(x,-3.9,3.45),.09,f.marco)
		m.caja(x,3.35,3.5,.4,.3,.3,f.marco)
static func armar_mora_techo():
	# y=0 es el borde del techo (3.6 por encima del piso de arriba).
	empezar(MORA)
	aguas_lado(-24.,24.,0.,-12.8,3.2,3.7,.35)
	m.caja(0,-.12,3.5,48.8,.24,.16,f.claro)
	chimenea(20.,-2.6,1.2,4.9)
	chimenea(-9.,-6.6,2.,5.1)
static func armar_mora_bajo():
	# Planta baja y jardín del frente, en coordenadas del mundo.
	empezar(MORA)
	for x in [-18.,-11.3,-.7,5.3,16.8,24.,29.3]:
		piedra(x,.55,4.72,.52,1.1,.52)
		m.caja(x,1.14,4.72,.64,.14,.64,f.claro)
		m.caja(x,2.35,4.72,.3,2.35,.3,f.claro)
		m.caja(x,3.45,4.72,.46,.16,.46,f.claro)
		choca(x,4.72,.52,.52)
	for x in [8.15,11.05]:farolito(x,2.3,3.3)
	for x in [-27.4,-20.6,-7.4,18.6,27.2]:hortensia(x,4.35,.42,ROSAS if int(absf(x))%2 else VIOLETAS)
	for x in [-16.4,21.2]:lavanda(x,4.3,9)
	# Cartel de la casa, junto al portón.
	for s in [-1,1]:
		m.caja(4.6+s*.95,.85,13.95,.16,1.7,.16,f.claro)
		m.cono(4.6+s*.95,1.8,13.95,.14,.22,f.claro)
	m.caja(4.6,1.2,13.95,1.78,.9,.1,f.claro)
	m.caja(4.6,1.2,14.,1.62,.76,.08,"9a5f3a")
	for s in [-1,1]:m.bolita(5.2+s*.055,1.02,14.05,.15,.15,.04,"ff8fc4")
	m.caja(5.2,.95,14.05,.1,.1,.03,"ff8fc4",Vector3(0,0,PI/4))
	choca(4.6,13.95,2.1,.2)
	for i in 5:
		for s in [-1,1]:farol_bajo(9.6+s*1.75,4.9+i*1.95) if i%2==0 else null
	for x in [-20.,-8.5,17.5,26.6]:
		hortensia(x,12.5,.45,ROSAS)
		hortensia(x+.95,12.6,.36,VIOLETAS)
		hortensia(x-.9,12.65,.34,["fffaf0","fff0c8"])
static func mora_alto(p):return pieza(p,"mora_alto",armar_mora_alto,"techo")
static func mora_techo(p):return pieza(p,"mora_techo",armar_mora_techo,"techo")
static func mora_bajo(p):return pieza(p,"mora_bajo",armar_mora_bajo,"frente")
static func extras(bin):
	for i in COPAS.size():copa(i)
	mora_alto(bin)
	mora_techo(bin)
	mora_bajo(bin)
