extends RefCounted
# Ropa calcada del cuerpo de Mora: cada prenda es la piel, apenas inflada, cortada donde termina la tela.
# Usa los mismos huesos, así que se dobla con ella y nunca se separa.
# Una prenda nueva es una línea en CORTES y su uso en CONJUNTOS.
# torso: [abajo, arriba, manga]   piernas: [abajo, arriba]   frente: pechera   (medidas del modelo, en metros)
const CORTES={
	"remera":{"y":[.57,.985],"x":.27,"infla":.014},
	"manga_larga":{"y":[.57,.985],"x":.415,"infla":.016},
	"musculosa":{"y":[.57,.965],"x":.165,"infla":.013},
	"malla":{"y":[.52,.965],"x":.15,"infla":.007},
	"raya_1":{"y":[.71,.74],"x":.2,"infla":.018},
	"raya_2":{"y":[.79,.82],"x":.2,"infla":.018},
	"cintura":{"y":[.665,.7],"x":.2,"infla":.024},
	"pantalon":{"y":[.13,.69],"x":.3,"infla":.02},
	"calzas":{"y":[.1,.69],"x":.3,"infla":.009},
	"bermuda":{"y":[.33,.69],"x":.3,"infla":.026},
	"botamanga":{"y":[.12,.16],"x":.3,"infla":.027},
	"dobladillo":{"y":[.32,.355],"x":.3,"infla":.032},
	"puno_corto":{"y":[.0,1.1],"x":[.25,.28],"infla":.019},
	"puno_largo":{"y":[.0,1.1],"x":[.395,.425],"infla":.021},
	"pechera":{"y":[.64,.93],"x":.1,"infla":.024,"frente":true},
	"cana":{"y":[.07,.27],"x":.3,"infla":.024},
	"cana_borde":{"y":[.25,.285],"x":.3,"infla":.03}}
# Conjuntos del vestidor. T = tela elegida, B = borde elegido.
const CONJUNTOS={
	1:[["remera","T"],["puno_corto","B"],["cintura","B"]],
	2:[["remera","T"],["puno_corto","B"]],
	3:[],
	4:[["manga_larga","T"],["pantalon","T"],["puno_largo","B"],["botamanga","B"]],
	5:[["musculosa","T"],["cintura","B"],["calzas","fff1f6"]],
	6:[],
	7:[["remera","B"],["bermuda","T"],["dobladillo","B"],["pechera","T"]],
	8:[["malla","T"],["raya_1","B"],["raya_2","B"]],
	9:[["musculosa","T"],["raya_2","B"]],
	10:[["calzas","B"]],
	11:[["remera","T"],["puno_corto","B"]]}
const FALDAS={1:[.68,.36,.165,.31,"T","B",10],5:[.68,.5,.165,.36,"B","T",16],11:[.68,.43,.165,.265,"B","T",12]}
# Conjuntos modelados en Blender sobre el mismo esqueleto (modelos/ropa). Ya traen calzado.
# Sumar uno es copiar el .glb y agregar su nombre al final. El número guardado es PRIMERO más su lugar.
const PRIMERO=12
const MODELADOS=["jardinero","piloto","vestido","pijama","deportivo","invierno","bruja"]
const CON_GORRO=["invierno","bruja"]
static func modelado(kind):return MODELADOS[kind-PRIMERO] if kind>=PRIMERO and kind<PRIMERO+MODELADOS.size() else ""
# Viste un conjunto modelado: sus mallas pasan a usar los huesos del cuerpo.
static func traer(k,body):
	var scene=load("res://modelos/ropa/"+k+".glb").instantiate()
	var bones=scene.find_children("*","Skeleton3D",true,false)[0]
	var ours=body.get_node(body.skeleton)
	var out=[]
	for n in scene.find_children("*","MeshInstance3D",true,false):
		var skin=n.skin.duplicate()
		# Se enlaza por nombre: no depende del orden en que se exportó.
		for i in skin.get_bind_count():
			var bone=skin.get_bind_name(i)
			if bone=="":bone=bones.get_bone_name(skin.get_bind_bone(i))
			assert(ours.find_bone(bone)>=0)
			skin.set_bind_name(i,bone)
		var copy=MeshInstance3D.new()
		copy.name="Prenda_"+k
		copy.mesh=n.mesh
		var mat=n.mesh.surface_get_material(0).duplicate()
		mat.metallic_specular=.25
		copy.material_override=mat
		body.get_parent().add_child(copy)
		copy.skin=skin
		copy.skeleton=body.skeleton
		out.append(copy)
	scene.free()
	return out
static var mallas={}
static func malla(k,body):
	if mallas.has(k):return mallas[k]
	var cut=CORTES[k]
	var a=body.mesh.surface_get_arrays(0)
	var out=[]
	out.resize(Mesh.ARRAY_MAX)
	var verts=a[Mesh.ARRAY_VERTEX]
	var norms=a[Mesh.ARRAY_NORMAL]
	# Vértices repetidos por la textura comparten normal: así la tela no se abre en las costuras.
	var sum={}
	for i in verts.size():
		var key=Vector3i((verts[i]*2000.).round())
		sum[key]=sum.get(key,Vector3.ZERO)+norms[i]
	var moved=PackedVector3Array()
	var smooth=PackedVector3Array()
	var at=PackedVector2Array()
	var deep=PackedVector2Array()
	for i in verts.size():
		var p=verts[i]
		var n=sum[Vector3i((p*2000.).round())].normalized()
		moved.append(p+n*cut.infla)
		smooth.append(n)
		at.append(Vector2(p.x,p.y))
		deep.append(Vector2(p.z,0))
	out[Mesh.ARRAY_VERTEX]=moved
	out[Mesh.ARRAY_NORMAL]=smooth
	out[Mesh.ARRAY_TEX_UV]=at
	out[Mesh.ARRAY_TEX_UV2]=deep
	out[Mesh.ARRAY_BONES]=a[Mesh.ARRAY_BONES]
	out[Mesh.ARRAY_WEIGHTS]=a[Mesh.ARRAY_WEIGHTS]
	# Sólo viajan los triángulos que tocan la tela.
	var keep=PackedInt32Array()
	var idx=a[Mesh.ARRAY_INDEX]
	var side=borde(cut)
	for i in range(0,idx.size(),3):
		var low=INF
		var high=-INF
		var near=INF
		var far=-INF
		for j in 3:
			var p=verts[idx[i+j]]
			low=minf(low,p.y)
			high=maxf(high,p.y)
			near=minf(near,absf(p.x))
			far=maxf(far,absf(p.x))
		if high>=cut.y[0] and low<=cut.y[1] and far>=side.x and near<=side.y:
			for j in 3:keep.append(idx[i+j])
	out[Mesh.ARRAY_INDEX]=keep
	var m=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,out)
	mallas[k]=m
	return m
static func borde(cut):return Vector2(cut.x[0],cut.x[1]) if cut.x is Array else Vector2(-1,cut.x)
static func tela(color,cut=null):
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://prenda.gdshader")
	mat.set_shader_parameter("tela",Color(color))
	if cut:
		mat.set_shader_parameter("alto",Vector2(cut.y[0],cut.y[1]))
		mat.set_shader_parameter("ancho",borde(cut))
		mat.set_shader_parameter("frente",.01 if cut.get("frente",false) else -9.)
	return mat
static func poner(k,color,body):
	var n=MeshInstance3D.new()
	n.name="Prenda_"+k
	n.mesh=malla(k,body)
	n.material_override=tela(color,CORTES[k])
	body.get_parent().add_child(n)
	n.skin=body.skin
	n.skeleton=body.skeleton
	return n
# Falda con tablas: cuelga de la cadera. Alturas del modelo; "hip" es la altura de la cadera.
static func falda(top,low,r0,r1,pleats,layers=1):
	var key="falda%s%s%s%s"%[top,low,r1,pleats]
	if mallas.has(key):return mallas[key]
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg=pleats*4
	var rows=6
	for y in rows+1:
		var u=y/float(rows)
		for i in seg+1:
			var a=TAU*i/seg
			var wave=1.+.055*u*sin(a*pleats)
			var r=lerpf(r0,r1,sin(u*PI*.5)*.75+u*.25)*wave
			st.add_vertex(Vector3(cos(a)*r,lerpf(top,low,u),sin(a)*r*.86))
	for y in rows:
		for i in seg:
			var q=y*(seg+1)+i
			for v in [q,q+1,q+seg+1,q+1,q+seg+2,q+seg+1]:st.add_index(v)
	st.generate_normals()
	mallas[key]=st.commit()
	return mallas[key]
static func capa():
	if mallas.has("capa"):return mallas.capa
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for y in 9:
		var u=y/8.
		for i in 25:
			var a=lerpf(-1.75,1.75,i/24.)
			var r=lerpf(.135,.3,pow(u,.8))*(1.+.05*u*sin(i*1.6))
			st.add_vertex(Vector3(sin(a)*r,lerpf(1.02,.3,u),-cos(a)*r*(.95+.25*u)-.01))
	for y in 8:
		for i in 24:
			var q=y*25+i
			for v in [q,q+25,q+1,q+1,q+25,q+26]:st.add_index(v)
	st.generate_normals()
	mallas.capa=st.commit()
	return mallas.capa
