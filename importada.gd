extends RefCounted
# Casas modeladas afuera (Blender, Meshy…) y traídas en un .glb.
# El archivo se separa en partes que el juego entiende: techo, cuatro paredes, puerta, cerco, jardín y árboles.
# Para sumar otra casa: guardar el .glb en modelos/, describirla en CASAS, sumarla a qa/hornear.gd y hornear.
const Molde=preload("res://molde.gd")
const V=preload("res://viviendas.gd")
const CASAS={"azul":{
	"archivo":"res://modelos/casa_azul.glb",
	"escala":1.2,
	# Bloque macizo que se cambia por paredes con hueco, en medidas del archivo.
	"cuerpo":AABB(Vector3(-4.5,.54,-3.6),Vector3(9.,2.28,5.2)),
	"piso":.645,"suelo":.215,
	"vano":[-.04,1.05,2.55],
	"muro":"e9d3ac","claro":"fff1d6","marco":"9a5a3a","zocalo":"d9ab84",
	# Pilares, troncos, cerco, banco y canteros: x, z, ancho y fondo ya en medidas del juego.
	"choques":[[-.78,4.9,.75,.9],[1.98,4.9,.75,.9],[-6.2,4.5,.5,.5],[6.6,4.4,.5,.5],[-7.2,-1.6,.2,9.],[7.2,-1.6,.2,9.],[0,-5.05,14.5,.2],[-3.3,4.,4.,.9],[4.,4.,3.4,.9]],
	"buzon":[5.98,7.2],"banco":[-3.9,6.77,2.2,.7],
	"vidrios":["vidrio","ambar","visillo","luz"]}}
const PARTES=["techo","frente","izquierda","derecha","fondo","hoja","suelo","cerco_i","cerco_d","cerco_f","jardin_i","jardin_d","jardin_li","jardin_ld","jardin_f","cerezo","arce","banco","buzon"]
static var armadas={}
static func ancho(k):return CASAS[k].cuerpo.size.x*CASAS[k].escala
static func hondo(k):return CASAS[k].cuerpo.size.z*CASAS[k].escala
static func alto(k):return (CASAS[k].cuerpo.end.y-CASAS[k].piso)*CASAS[k].escala
static func vano(k):
	var f=CASAS[k]
	return [(f.vano[0]+f.vano[1])*.5*f.escala,(f.vano[1]-f.vano[0])*f.escala,(f.vano[2]-f.piso)*f.escala]
# El render original suaviza los colores. Acá se acercan a la paleta del juego.
static func tono(c):
	var s=c.linear_to_srgb()
	return Color.from_hsv(s.h,s.s*.9,pow(s.v,.68))
static func pieza(k,parte,parent):
	return V.pieza(parent,"importada_%s_%s"%[k,parte],func():
		if not armadas.has(k):armadas[k]=armar(k)
		V.choques=[]
		V.m=armadas[k][parte][0]
		V.l=armadas[k][parte][1]
		V.v=armadas[k][parte][2])
# Cada trozo suelto del modelo: triángulos que se tocan entre sí.
static func trozos(node,vidrios):
	var out=[]
	var mesh=node.mesh
	var parent={}
	var tris=[]
	var root=func(x):
		while parent[x]!=x:
			parent[x]=parent[parent[x]]
			x=parent[x]
		return x
	for s in mesh.get_surface_count():
		var a=mesh.surface_get_arrays(s)
		var glass=mesh.surface_get_material(s).resource_name in vidrios
		var ids=[]
		for p in a[Mesh.ARRAY_VERTEX]:
			var key=Vector3i((p*500.).round())
			ids.append(key)
			if not parent.has(key):parent[key]=key
		var idx=a[Mesh.ARRAY_INDEX]
		for i in range(0,idx.size(),3):
			var t=[idx[i],idx[i+1],idx[i+2]]
			for j in [1,2]:
				var u=root.call(ids[t[0]])
				var v=root.call(ids[t[j]])
				if u!=v:parent[v]=u
			tris.append([ids[t[0]],glass,a,t])
	var groups={}
	for r in tris:
		var key=root.call(r[0])
		if not groups.has(key):
			groups[key]={"box":AABB(r[2][Mesh.ARRAY_VERTEX][r[3][0]],Vector3.ZERO),"tris":[]}
			out.append(groups[key])
		var g=groups[key]
		for i in r[3]:g.box=g.box.expand(r[2][Mesh.ARRAY_VERTEX][i])
		g.tris.append(r)
	return out
# Lo que iba pegado al vidrio y taparía la vista: el fondo macizo, los reflejos y las varillas finas.
static func sobra(t,q):
	var side=0 if q.box.size.x<q.box.size.z else 2
	var across=2-side
	if absf(t.box.get_center()[side]-q.box.get_center()[side])>.2:return false
	if t.box.position[across]>q.box.end[across]-.02 or t.box.end[across]<q.box.position[across]+.02 or t.box.position.y>q.box.end.y or t.box.end.y<q.box.position.y:return false
	if t.tris[0][1]:return absf(t.box.get_center()[across]-q.box.get_center()[across])<q.box.size[across]*.34
	if t.box.size[across]>q.box.size[across]*.97 and t.box.size.y>q.box.size.y*.97:return true
	return t.box.size[across]<.035
static func armar(k):
	var f=CASAS[k]
	var made={}
	for p in PARTES:made[p]=[Molde.new(),Molde.new(),Molde.new()]
	var vanos=[]
	var body=f.cuerpo
	var mid=body.get_center()
	var top=body.end.y
	var scene=load(f.archivo).instantiate()
	for n in scene.get_children():
		var what=String(n.name).substr(3)
		var pieces=trozos(n,f.vidrios)
		# Paños de vidrio de la planta baja: son las ventanas por las que se mira.
		var panes=[]
		if what=="Ventanas":
			for t in pieces:
				if t.tris[0][1] and t.tris.size()>12 and t.box.end.y<top:panes.append(t)
		for t in pieces:
			if t in panes:
				vanos.append(t)
				continue
			if panes.any(func(q):return sobra(t,q)):continue
			var c=t.box.get_center()
			var side="izquierda" if c.x<body.position.x+.2 else "derecha" if c.x>body.end.x-.2 else "fondo" if c.z<body.position.z+.2 else "frente"
			var bed="jardin_f" if c.z<body.position.z else "jardin_li" if c.x<body.position.x-.05 and c.z<body.end.z else "jardin_ld" if c.x>body.end.x+.05 and c.z<body.end.z else "jardin_i" if c.x<.5 else "jardin_d"
			var part=side
			var ground=false
			var squash=1.
			match what:
				"Muros":
					# El cuerpo macizo y su base se arman de nuevo, con hueco.
					if t.box.size.x>body.size.x-.1 and t.box.position.y<body.position.y+.1:continue
					if t.box.end.y>top:part="techo"
				"Cubiertas","Balcon":part="techo"
				"Porche","Ventanas","Jardineras":
					if t.box.position.y>top-.32:part="techo"
				"Puerta":
					if t.box.size.x>1.05:continue
					part="hoja"
				"Luminarias":
					if t.box.position.y>top-.32:part="techo"
					elif c.z>3.6:
						part=bed
						ground=true
				"Parcela":
					part="suelo"
					ground=true
				"Vallado":
					part="cerco_f" if c.z<-5. else "cerco_i" if c.x<0. else "cerco_d"
					ground=true
				"Jardin":
					part=bed
					ground=true
					squash=.72
				"Cerezo","Arce","Banco","Buzon":
					part=what.to_lower()
					ground=true
			var base=f.suelo if ground else f.piso
			for r in t.tris:
				var m=made[part][1 if r[1] else 0]
				for i in r[3]:
					var p=r[2][Mesh.ARRAY_VERTEX][i]
					m.idx.append(m.vert.size())
					m.vert.append(Vector3(p.x-mid.x,(p.y-base)*squash,p.z-mid.z)*f.escala)
					m.norm.append(r[2][Mesh.ARRAY_NORMAL][i])
					m.col.append(tono(r[2][Mesh.ARRAY_COLOR][i]))
	scene.free()
	paredes(k,made,vanos)
	return made
static func muro(m,holes,at,z,wide,h,thick,c,turn):
	for r in V.trozos(Rect2(at-wide*.5,0,wide,h),holes):
		var p=r.get_center()
		if turn:m.caja(z,p.y,p.x,thick,r.size.y,r.size.x,c)
		else:m.caja(p.x,p.y,z,r.size.x,r.size.y,thick,c)
# Abre un hueco detrás de cada paño y rellena lo que queda por encima del arco.
static func ventanas(k,made,vanos):
	var f=CASAS[k]
	var mid=f.cuerpo.get_center()
	var out={"frente":[],"izquierda":[],"derecha":[],"fondo":[]}
	var limit=Vector2(ancho(k),hondo(k))*.5-Vector2(.08,.08)
	for t in vanos:
		var turn=t.box.size.x<t.box.size.z
		var side=("izquierda" if t.box.position.x<mid.x else "derecha") if turn else ("fondo" if t.box.position.z<mid.z else "frente")
		var m=made[side][0]
		var glass=made[side][2]
		var deep=(limit.x if side=="derecha" else -limit.x) if turn else (limit.y if side=="frente" else -limit.y)
		var to=func(p):return Vector3(p.x-mid.x,p.y-f.piso,p.z-mid.z)*f.escala
		var lo=to.call(t.box.position)
		var hi=to.call(t.box.end)
		var a=lo.z if turn else lo.x
		var b=hi.z if turn else hi.x
		out[side].append(Rect2(a,lo.y,b-a,hi.y-lo.y))
		# El contorno de arriba sale de los vértices del propio paño.
		var peak={}
		for r in t.tris:
			for i in r[3]:
				var p=to.call(r[2][Mesh.ARRAY_VERTEX][i])
				var u=snappedf(p.z if turn else p.x,.01)
				peak[u]=maxf(peak.get(u,0.),p.y)
		var keys=peak.keys().filter(func(u):return peak[u]>lo.y+(hi.y-lo.y)*.3)
		keys.sort()
		var put=func(u,y,z):return Vector3(z,y,u) if turn else Vector3(u,y,z)
		for i in keys.size()-1:
			var u=(keys[i]+keys[i+1])*.5
			var y=(peak[keys[i]]+peak[keys[i+1]])*.5
			var span=keys[i+1]-keys[i]
			if hi.y-y>.01:m.caja(deep if turn else u,(hi.y+y)*.5,u if turn else deep,.16 if turn else span+.004,hi.y-y,span+.004 if turn else .16,f.muro)
			m.barra(put.call(keys[i],peak[keys[i]],deep),put.call(keys[i+1],peak[keys[i+1]],deep),.1,f.marco,true)
		for u in [a,b]:
			var top=peak[keys[0 if u==a else -1]]
			m.barra(put.call(u,lo.y,deep),put.call(u,top,deep),.1,f.marco,true)
		m.barra(put.call(a-.1,lo.y,deep),put.call(b+.1,lo.y,deep),.11,f.marco,true)
		var pane=Molde.new()
		V.vidrio((a+b)*.5,(lo.y+hi.y)*.5,0,b-a,hi.y-lo.y,pane)
		for i in pane.vert.size():
			var p=pane.vert[i]
			var q=pane.norm[i]
			pane.vert[i]=Vector3(deep+p.z,p.y,p.x) if turn else Vector3(p.x,p.y,deep+p.z)
			pane.norm[i]=Vector3(q.z,q.y,q.x) if turn else q
		if turn:
			for i in range(0,pane.idx.size(),3):
				var x=pane.idx[i+1]
				pane.idx[i+1]=pane.idx[i+2]
				pane.idx[i+2]=x
		var start=glass.vert.size()
		glass.vert.append_array(pane.vert)
		glass.norm.append_array(pane.norm)
		glass.col.append_array(pane.col)
		for i in pane.idx:glass.idx.append(start+i)
	return out
static func paredes(k,made,vanos):
	var f=CASAS[k]
	var w=ancho(k)
	var d=hondo(k)
	var h=alto(k)
	var hole=vano(k)
	var thick=.16
	var m=made.frente[0]
	var holes=ventanas(k,made,vanos)
	var z=d*.5-thick*.5
	for s in [-1,1]:
		var from=-w*.5 if s<0 else hole[0]+hole[1]*.5
		var to=hole[0]-hole[1]*.5 if s<0 else w*.5
		muro(m,holes.frente,(from+to)*.5,z,to-from,h,thick,f.muro,false)
		m.caja((from+to)*.5,.1,z,to-from,.2,thick+.08,f.zocalo)
		m.caja(hole[0]+s*(hole[1]*.5-.03),hole[2]*.5-.2,z,.1,hole[2]-.4,thick+.14,f.marco)
	m.caja(hole[0],(h+hole[2])*.5,z,hole[1],h-hole[2],thick,f.muro)
	# Arco de la puerta.
	var r=hole[1]*.5
	var spring=hole[2]-.42
	for i in 12:
		var a=PI*i/12.
		var b=PI*(i+1)/12.
		var p=Vector3(hole[0]+cos(a)*r,spring+sin(a)*.42,0)
		var q=Vector3(hole[0]+cos(b)*r,spring+sin(b)*.42,0)
		for s in [-1,1]:
			var off=Vector3(0,0,z+s*thick*.5)
			var ring=[p+off,Vector3(p.x,hole[2]+.01,off.z),Vector3(q.x,hole[2]+.01,off.z),q+off]
			if s<0:ring.reverse()
			m.cara(ring,f.muro)
		m.barra(p+Vector3(0,0,z),q+Vector3(0,0,z),.055,f.marco,true)
	for s in [-1,1]:
		var side=made["izquierda" if s<0 else "derecha"][0]
		muro(side,holes["izquierda" if s<0 else "derecha"],0,s*(w*.5-thick*.5),d,h,thick,f.muro,true)
		side.caja(s*(w*.5-thick*.5),.1,0,thick+.08,.2,d,f.zocalo)
	muro(made.fondo[0],holes.fondo,0,-d*.5+thick*.5,w-.02,h,thick,f.muro,false)
	made.fondo[0].caja(0,.1,-d*.5+thick*.5,w,.2,thick+.08,f.zocalo)
	# La hoja se dibuja desde su bisagra.
	for q in 3:
		var o=made.hoja[q]
		for i in o.vert.size():o.vert[i]-=Vector3(hole[0]-hole[1]*.5+.08,0,d*.5-.02)
