extends Node3D
# Base de todo personaje modelado con huesos: carga el .glb, guarda la pose de reposo,
# gira ramas en ejes del cuerpo y mezcla las expresiones.
var sk
var talla=1.
var piezas={}
var reposo={}
var padre={}
var orden=[]
var ramas={}
var caras=[]
var gesto={}
var meta={}
func cargar(ruta,k):
	talla=k
	var scene=load(ruta).instantiate()
	add_child(scene)
	scene.scale=Vector3.ONE*k
	sk=scene.find_children("*","Skeleton3D",true,false)[0]
	for n in scene.find_children("*","MeshInstance3D",true,false):
		piezas[String(n.name)]=n
		var mat=n.mesh.surface_get_material(0).duplicate()
		mat.roughness=.8
		mat.metallic_specular=.25
		n.material_override=mat
		n.set_meta("original",mat.albedo_texture)
		if n.get_blend_shape_count()>0:
			caras.append(n)
			for i in n.get_blend_shape_count():
				gesto[String(n.mesh.get_blend_shape_name(i))]=0.
	for g in gesto:meta[g]=0.
	for i in sk.get_bone_count():
		var b=sk.get_bone_name(i)
		orden.append(b)
		reposo[b]=sk.get_bone_global_rest(i)
		var p=sk.get_bone_parent(i)
		padre[b]=sk.get_bone_name(p) if p>=0 else ""
func nodo(parent,k,at):
	var n=Node3D.new()
	n.name=k
	parent.add_child(n)
	n.position=at
	return n
func hijos(k):
	var out=[]
	for q in orden:
		var p=padre[q]
		while p!="" and p!=k:p=padre[p]
		if p==k:out.append(q)
	return out
func girar(g,k,by):
	var o=g[k].origin
	if not ramas.has(k):ramas[k]=[k]+hijos(k)
	for q in ramas[k]:g[q]=Transform3D(by*g[q].basis,o+by*(g[q].origin-o))
# Gira toda la rama para que el hueso quede en "basis_now" respecto de su reposo.
func poner(g,k,basis_now):girar(g,k,basis_now*reposo[k].basis*g[k].basis.inverse())
func doblar(g,k,axis,angle):girar(g,k,Basis(axis.normalized(),angle))
func aplicar(g):
	var top=sk.global_transform.affine_inverse()*global_transform*Transform3D(Basis.from_scale(Vector3.ONE*talla),Vector3.ZERO)
	for k in orden:
		var p=padre[k]
		var local=g[p].affine_inverse()*g[k] if p!="" else top*g[k]
		var i=sk.find_bone(k)
		sk.set_bone_pose_position(i,local.origin)
		sk.set_bone_pose_rotation(i,local.basis.get_rotation_quaternion())
func mezclar(dt):
	for k in meta:
		var now=move_toward(gesto[k],meta[k],dt*(26. if k=="Parpadeo" else 9.))
		if now==gesto[k]:continue
		gesto[k]=now
		for n in caras:
			var i=n.find_blend_shape_by_name(k)
			if i>=0:n.set_blend_shape_value(i,now)
