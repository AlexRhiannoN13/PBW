extends RefCounted
# Junta muchas piezas de color en una sola malla: una casa entera cuesta un dibujado.
# Las medidas son las de box/pod: centro y tamaño. El color viaja en los vértices.
static var formas={}
static var material
var st=[]
var vert=PackedVector3Array()
var norm=PackedVector3Array()
var col=PackedColorArray()
var idx=PackedInt32Array()
# Nombre de archivo sin acentos ni espacios.
static func clave(k):
	k=k.to_lower().replace(" ","_")
	for r in [["á","a"],["é","e"],["í","i"],["ó","o"],["ú","u"],["ñ","n"]]:k=k.replace(r[0],r[1])
	return k
static func forma(k):
	if formas.has(k):return formas[k]
	var m
	match k:
		"caja":m=BoxMesh.new()
		"bola":
			m=SphereMesh.new()
			m.radial_segments=16
			m.rings=8
		"bolita":
			m=SphereMesh.new()
			m.radial_segments=7
			m.rings=4
		"palo":
			m=CylinderMesh.new()
			m.top_radius=.5
			m.bottom_radius=.5
			m.height=1.
			m.radial_segments=8
			m.rings=0
		"tubo","cono":
			m=CylinderMesh.new()
			m.top_radius=.5 if k=="tubo" else 0.
			m.bottom_radius=.5
			m.height=1.
			m.radial_segments=16
			m.rings=0
	formas[k]=m.get_mesh_arrays()
	return formas[k]
func pieza(k,pos,size,c,rot=Vector3.ZERO):
	var a=forma(k)
	var basis=Basis.from_euler(rot)*Basis.from_scale(size)
	var normal=basis.inverse().transposed()
	var start=vert.size()
	var tint=Color(c)
	for i in a[0].size():
		vert.append(basis*a[0][i]+pos)
		norm.append((normal*a[1][i]).normalized())
		col.append(tint)
	for i in a[12]:idx.append(start+i)
func caja(x,y,z,w,h,d,c,rot=Vector3.ZERO):pieza("caja",Vector3(x,y,z),Vector3(w,h,d),c,rot)
func bolita(x,y,z,w,h,d,c,rot=Vector3.ZERO):pieza("bolita",Vector3(x,y,z),Vector3(w,h,d),c,rot)
# Barra redonda entre dos puntos.
func barra(a,b,r,c,cuadrada=false):
	var dir=(b-a).normalized()
	var side=dir.cross(Vector3.FORWARD if absf(dir.z)<.9 else Vector3.RIGHT).normalized()
	pieza("caja" if cuadrada else "palo",(a+b)*.5,Vector3(r*2.,a.distance_to(b),r*2.),c,Basis(side,dir,side.cross(dir)).get_euler())
func palo_v(x,y,z,r,h,c):pieza("palo",Vector3(x,y,z),Vector3(r*2.,h,r*2.),c)
func bola(x,y,z,w,h,d,c,rot=Vector3.ZERO):pieza("bola",Vector3(x,y,z),Vector3(w,h,d),c,rot)
func tubo(x,y,z,r,h,c,rot=Vector3.ZERO):pieza("tubo",Vector3(x,y,z),Vector3(r*2.,h,r*2.),c,rot)
func cono(x,y,z,r,h,c,rot=Vector3.ZERO):pieza("cono",Vector3(x,y,z),Vector3(r*2.,h,r*2.),c,rot)
func cara(points,c):
	var start=vert.size()
	var n=(points[2]-points[0]).cross(points[1]-points[0]).normalized()
	for p in points:
		vert.append(p)
		norm.append(n)
		col.append(Color(c))
	for i in range(1,points.size()-1):
		idx.append(start)
		idx.append(start+i)
		idx.append(start+i+1)
# Techo a dos aguas con la cumbrera a lo largo de z. "y" es el alero.
func techo(x,y,z,w,h,d,c,front="fff0ce"):
	var a=Vector3(x-w*.5,y,z-d*.5)
	var b=Vector3(x+w*.5,y,z-d*.5)
	var t=Vector3(x,y+h,z-d*.5)
	var far=Vector3(0,0,d)
	cara([a,t,b],front)
	cara([a+far,b+far,t+far],front)
	var len_now=Vector2(w*.5,h).length()
	var tilt=atan2(h,w*.5)
	for s in [-1,1]:
		caja(x+s*w*.25,y+h*.5+.05,z,len_now+.34,.16,d+.5,c,Vector3(0,0,-s*tilt))
	for j in int(d*1.2):
		for s in [-1,1]:caja(x+s*w*.25,y+h*.5+.14,z-d*.5+.4+j/1.2,len_now+.3,.05,.07,Color(c).lightened(.16),Vector3(0,0,-s*tilt))
# Tira redonda que sigue una curva: mechones, enredaderas, arcos, manijas.
func tira(points,r0,r1,c,flat=1.,seg=8,steps=5):
	var path=[]
	var n=points.size()
	for i in n-1:
		var a=points[maxi(0,i-1)]
		var d=points[mini(n-1,i+2)]
		for j in steps:path.append(points[i].cubic_interpolate(points[i+1],a,d,j/float(steps)))
	path.append(points[n-1])
	var start=vert.size()
	var tint=Color(c)
	var side=Vector3.RIGHT
	for i in path.size():
		var dir=(path[mini(i+1,path.size()-1)]-path[maxi(0,i-1)]).normalized()
		var up=dir.cross(side)
		if up.length()<.05:up=dir.cross(Vector3.FORWARD)
		up=up.normalized()
		side=up.cross(dir).normalized()
		var u=i/float(path.size()-1)
		var r=lerpf(r0,r1,u)*(1. if r1>.012 else sqrt(maxf(0.,1.-u*u)) if r1>0. else 1.)
		for k in seg:
			var a=TAU*k/seg
			var out=side*cos(a)+up*sin(a)*flat
			vert.append(path[i]+out*r)
			norm.append((side*cos(a)*flat+up*sin(a)).normalized())
			col.append(tint)
	for i in path.size()-1:
		for k in seg:
			var a=start+i*seg+k
			var b=start+i*seg+(k+1)%seg
			for v in [a,a+seg,b,b,a+seg,b+seg]:idx.append(v)
	for end in [0,path.size()-1]:
		var mid=vert.size()
		vert.append(path[end])
		norm.append((path[end]-path[1 if end==0 else end-1]).normalized())
		col.append(tint)
		for k in seg:
			var a=start+end*seg+k
			var b=start+end*seg+(k+1)%seg
			for v in ([mid,a,b] if end==0 else [mid,b,a]):idx.append(v)
# Pieza torneada: un perfil (radio, altura) que gira alrededor del eje, de abajo hacia arriba por fuera.
func torno(profile,c,seg=36,at=Vector3.ZERO):
	var tint=Color(c)
	for i in profile.size()-1:
		var a=profile[i]
		var b=profile[i+1]
		var d=(b-a).normalized()
		var start=vert.size()
		for j in seg+1:
			var out=Vector3(cos(j*TAU/seg),0,sin(j*TAU/seg))
			for p in [a,b]:
				vert.append(at+out*p.x+Vector3.UP*p.y)
				norm.append(out*d.y-Vector3.UP*d.x)
				col.append(tint)
		for j in seg:
			var q=start+j*2
			for v in [q,q+2,q+1,q+1,q+2,q+3]:idx.append(v)
func estrella(x,y,z,r,c,depth=.04):
	var ring=[]
	for i in 10:
		var a=PI/2+TAU*i/10.
		ring.append(Vector3(x+cos(a)*r*(1. if i%2==0 else .48),y+sin(a)*r*(1. if i%2==0 else .48),z))
	var top=Vector3(x,y,z+depth)
	for i in 10:cara([top,ring[(i+1)%10],ring[i]],c)
func flor(pos,r,c,heart="ffd257",rot=Vector3.ZERO):
	var basis=Basis.from_euler(rot)
	for i in 5:
		var a=TAU*i/5.
		pieza("bola",pos+basis*Vector3(cos(a)*r*.62,sin(a)*r*.62,0),Vector3(r*.9,r*.9,r*.36),c,rot)
	pieza("bola",pos+basis*Vector3(0,0,r*.12),Vector3(r*.55,r*.55,r*.36),heart,rot)
func malla():
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vert
	arrays[Mesh.ARRAY_NORMAL]=norm
	arrays[Mesh.ARRAY_COLOR]=col
	arrays[Mesh.ARRAY_INDEX]=idx
	var m=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return m
static func pintura():
	if material==null:
		material=StandardMaterial3D.new()
		material.vertex_color_use_as_albedo=true
		material.vertex_color_is_srgb=true
		material.roughness=.78
	return material
func poner(parent,pos=Vector3.ZERO,mat=null):
	if vert.is_empty():return null
	var n=MeshInstance3D.new()
	n.mesh=malla()
	n.material_override=mat if mat else pintura()
	parent.add_child(n)
	n.position=pos
	return n
