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
static func forma(k):
	if formas.has(k):return formas[k]
	var m
	match k:
		"caja":m=BoxMesh.new()
		"bola":
			m=SphereMesh.new()
			m.radial_segments=16
			m.rings=8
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
