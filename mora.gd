extends RefCounted
# Mora modelada en Blender (modelos/mora_nueva.glb): un esqueleto, nueve expresiones y ropa en capas.
# El juego sigue moviendo los mismos nodos de siempre (Cadera, Cabeza, Brazo, Brazo2, Pierna, Pierna2).
# "Titere" copia esas poses al esqueleto y agrega lo que antes no existía: codos, rodillas, cuello, cola de pelo y gestos.
const MODELO="res://modelos/mora_nueva.glb"
const K=1.12
# Diferencia de altura de cadera con el primer modelo. Sentarse la descuenta.
const ALTO=.264
const PIEL="ffbd97"
const PELO="6d3829"
const OJOS="6b4028"
const GESTOS=["Feliz","Sorpresa","Curiosa","Triste","Enojada","Asombro","Guino","Parpadeo","Boca_abierta"]
# Dónde queda la cabeza del modelo respecto del cuello, para apoyar gorros y anteojos.
const GORRO=Vector3(0,.255,0)
const CAJA=AABB(Vector3(-.33,-.02,-.36),Vector3(.66,.57,.66))
static var grises={}
static var ojos={}
static func crear(parent):
	var body=Node3D.new()
	body.name="Cadera"
	parent.add_child(body)
	var t=Titere.new()
	t.name="Titere"
	parent.add_child(t)
	t.montar(body)
	return body
static func titere(body):return body.get_parent().get_node("Titere")
static func ropa(body,kind,color="",trim="",hat=false,pack=true,boots=false):
	titere(body).vestir(int(kind),color,trim,hat,pack,boots)
static func gris(tex):
	# Copia sin color de una textura, para teñir la tela sin perder costuras ni sombras.
	if not grises.has(tex):
		var i=tex.get_image()
		if i.is_compressed():i.decompress()
		i.clear_mipmaps()
		i.convert(Image.FORMAT_RGBA8)
		i.adjust_bcs(1.45,1.,0.)
		i.generate_mipmaps()
		grises[tex]=ImageTexture.create_from_image(i)
	return grises[tex]
class Titere extends Node3D:
	const M=preload("res://mora.gd")
	var sk
	var body
	var head
	var eyes
	var limbs=[]
	var piezas={}
	var reposo={}
	var padre={}
	var orden=[]
	var ajuste={}
	var caras=[]
	var gesto={}
	var meta={}
	var cola=Vector2.ZERO
	var cola_v=Vector2.ZERO
	var antes
	var giro=0.
	func montar(cadera):
		body=cadera
		var scene=load(M.MODELO).instantiate()
		add_child(scene)
		scene.scale=Vector3.ONE*M.K
		sk=scene.find_children("*","Skeleton3D",true,false)[0]
		for n in scene.find_children("*","MeshInstance3D",true,false):
			piezas[String(n.name)]=n
			var mat=n.mesh.surface_get_material(0).duplicate()
			mat.roughness=.8
			mat.metallic_specular=.25
			n.material_override=mat
			n.set_meta("original",mat.albedo_texture)
			if n.get_blend_shape_count()>0:caras.append(n)
		for g in M.GESTOS:
			gesto[g]=0.
			meta[g]=0.
		for i in sk.get_bone_count():
			var k=sk.get_bone_name(i)
			orden.append(k)
			reposo[k]=sk.get_bone_global_rest(i)
			var p=sk.get_bone_parent(i)
			padre[k]=sk.get_bone_name(p) if p>=0 else ""
		# Los nodos que mueve el juego se paran sobre las articulaciones del modelo.
		var hip=(reposo.Pierna_I.origin.y)*M.K
		body.position=Vector3(0,hip,0)
		head=nodo(body,"Cabeza",reposo.Cabeza.origin*M.K-body.position)
		eyes=nodo(head,"Ojos",Vector3.ZERO)
		nodo(head,"Gorro",M.GORRO).scale=Vector3.ONE*.68
		var skirt=nodo(body,"Falda",Vector3(0,-body.position.y,0))
		skirt.scale=Vector3.ONE*M.K
		var chest=MeshInstance3D.new()
		chest.name="Torso"
		body.add_child(chest)
		for r in [["Brazo","Brazo_D"],["Brazo2","Brazo_I"],["Pierna","Pierna_D"],["Pierna2","Pierna_I"]]:
			var at=reposo[r[1]].origin*M.K-body.position
			if r[0].begins_with("Pierna"):at.y=0.
			limbs.append(nodo(body,r[0],at))
			# Los brazos vienen abiertos: en reposo tienen que colgar.
			var down=(reposo[r[1].replace("Brazo","Mano") if "Brazo" in r[1] else r[1].replace("Pierna","Pie")].origin-reposo[r[1]].origin).normalized()
			var want=Vector3((.2 if r[1].ends_with("I") else -.2),-1.,.04).normalized() if "Brazo" in r[1] else down
			ajuste[r[1]]=Basis(Quaternion(down,want))
	func nodo(parent,k,at):
		var n=Node3D.new()
		n.name=k
		parent.add_child(n)
		n.position=at
		return n
	# Copia la pose del juego al esqueleto. Se llama al final de cada cuadro.
	func acomodar(dt,estado="",marcha=0.,animo=1.):
		var g={}
		var b=body.transform
		var hip=body.transform
		var turn=b.basis.orthonormalized()
		# Cadera: el origen del control está en la unión de las piernas.
		var lower=Transform3D(turn,b.origin/M.K)
		var pivot=Vector3(0,reposo.Pierna_I.origin.y,0)
		var whole=lower*Transform3D(Basis.IDENTITY,-pivot)
		for k in orden:
			var rest=reposo[k]
			g[k]=whole*rest
		# Cabeza y cuello.
		var hr=Basis.from_euler(head.rotation)
		var neck=Basis(Quaternion.IDENTITY.slerp(hr.get_rotation_quaternion(),.35))
		girar(g,"Cuello",turn*neck*turn.inverse())
		girar(g,"Cabeza",turn*hr*neck.inverse()*turn.inverse())
		mover_cola(g,dt)
		for i in 4:
			var limb=limbs[i]
			var right=i%2==0
			var end="_D" if right else "_I"
			var r=Basis.from_euler(limb.rotation)
			if i<2:
				var free=limb.get_child_count()==0
				var bend=.16+.75*marcha*absf(limb.rotation.x)*.6
				var lift=(r*Vector3.DOWN)
				if free and lift.z>.25 and lift.y<.25:
					# Las cosas que lleva en las manos están pensadas para hombros más bajos.
					var w=smoothstep(.25,.7,lift.z)*smoothstep(.25,-.05,lift.y)
					r=Basis(Vector3.RIGHT,.3*w)*r
					bend+=.38*w
				if lift.y>.3:bend=.22
				if not free:bend=0.
				poner(g,"Brazo"+end,turn*r*ajuste["Brazo"+end])
				doblar(g,"Antebrazo"+end,turn*r*Vector3.RIGHT,-bend)
			else:
				var a=limb.rotation.x
				var fold=maxf(0.,a)*1.1+maxf(0.,-a-.12)*.45*(1. if a>-.95 else 0.)
				if a<=-.95 and turn.y.y>.7:
					# Sentada: la rodilla baja el pie hasta el piso, si hay lugar.
					var room=(b.origin.y-.1)/(M.K*(reposo.Pantorrilla_I.origin.y))
					fold=asin(clampf(room,0.,1.))*smoothstep(.95,1.3,-a)
				poner(g,"Pierna"+end,turn*r*ajuste["Pierna"+end])
				doblar(g,"Pantorrilla"+end,turn*r*Vector3.RIGHT,fold)
		for k in orden:
			var p=padre[k]
			var local=g[p].affine_inverse()*g[k] if p!="" else sk.global_transform.affine_inverse()*global_transform*Transform3D(Basis.from_scale(Vector3.ONE*M.K),Vector3.ZERO)*g[k]
			var i=sk.find_bone(k)
			sk.set_bone_pose_position(i,local.origin)
			sk.set_bone_pose_rotation(i,local.basis.get_rotation_quaternion())
		expresar(dt,estado,animo)
	func hijos(k):
		var out=[]
		for q in orden:
			var p=padre[q]
			while p!="" and p!=k:p=padre[p]
			if p==k:out.append(q)
		return out
	var ramas={}
	func girar(g,k,by):
		var o=g[k].origin
		if not ramas.has(k):ramas[k]=[k]+hijos(k)
		for q in ramas[k]:g[q]=Transform3D(by*g[q].basis,o+by*(g[q].origin-o))
	func poner(g,k,basis_now):
		# Gira toda la rama para que el hueso quede en "basis_now" por su reposo.
		girar(g,k,basis_now*reposo[k].basis*g[k].basis.inverse())
	func doblar(g,k,axis,angle):girar(g,k,Basis(axis.normalized(),angle))
	# La cola de pelo queda atrás cuando Mora arranca, frena o gira.
	func mover_cola(g,dt):
		var at=head.global_position
		var yaw=head.global_rotation.y
		var pull=Vector2.ZERO
		if antes!=null and dt>0. and antes.distance_to(at)<.6:
			var v=head.global_basis.inverse()*(at-antes)/dt
			pull=Vector2(clampf(v.z*.1-v.y*.16,-.5,.5),clampf(wrapf(yaw-giro,-PI,PI)/dt*.06+v.x*.08,-.6,.6))
		antes=at
		giro=yaw
		var left=minf(dt,.1)
		while left>0.:
			var h=minf(left,.02)
			cola_v+=((pull-cola)*70.-cola_v*7.)*h
			cola+=cola_v*h
			left-=h
		cola=cola.clamp(Vector2(-.45,-.7),Vector2(.55,.7))
		for i in 3:
			var k="Cola_%d"%(i+1)
			var w=[.3,.45,.6][i]
			var hb=g.Cabeza.basis.orthonormalized()
			girar(g,k,Basis(hb.x.normalized(),cola.x*w)*Basis(hb.z.normalized(),-cola.y*w))
	func expresar(dt,estado,animo):
		for k in meta:meta[k]=0.
		var closed=1.-clampf((eyes.scale.y-.07)/.93,0.,1.)
		match estado:
			"Bailar","Mimos","Saltar","Saludo","Fiesta":meta.Feliz=1.
			"Comer":meta.Boca_abierta=.5+.5*sin(Time.get_ticks_msec()*.012)
			"Mirar":meta.Curiosa=1.
			"Dormir":meta.Parpadeo=1.
			_:
				if animo<.18:meta.Triste=.8
		if closed>.5 and meta.Feliz==0.:meta.Parpadeo=1.
		for k in meta:
			var speed=26. if k=="Parpadeo" else 9.
			gesto[k]=move_toward(gesto[k],meta[k],dt*speed)
			for n in caras:
				var i=n.find_blend_shape_by_name(k)
				if i>=0:n.set_blend_shape_value(i,gesto[k])
	# Tonos elegidos en el editor. El primero de cada lista es el del modelo.
	func pintar(skin,hair,eye):
		for k in ["Cabeza_piel","Cuerpo"]:piezas[k].material_override.albedo_color=razon(skin,M.PIEL)
		for k in ["Pelo","Cola_pelo"]:piezas[k].material_override.albedo_color=razon(hair,M.PELO)
		piezas.Ojos.material_override.albedo_texture=iris(eye)
	func razon(to,from):
		var a=Color(to).srgb_to_linear()
		var b=Color(from).srgb_to_linear()
		return Color(a.r/b.r,a.g/b.g,a.b/b.b).linear_to_srgb() if to!=from else Color.WHITE
	func iris(eye):
		var tex=piezas.Ojos.get_meta("original")
		if eye==M.OJOS:return tex
		if M.ojos.has(eye):return M.ojos[eye]
		# Sólo la zona de los ojos en la textura cambia de color.
		var i=tex.get_image()
		if i.is_compressed():i.decompress()
		i.clear_mipmaps()
		i.convert(Image.FORMAT_RGBA8)
		var size=Vector2(i.get_size())
		var box=null
		for uv in piezas.Ojos.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]:
			box=Rect2(uv,Vector2.ZERO) if box==null else box.expand(uv)
		var from=Vector2i(box.position*size)
		var to=Vector2i(box.end*size).min(i.get_size()-Vector2i.ONE)
		var tone=Color(eye)
		for y in range(from.y,to.y+1):
			for x in range(from.x,to.x+1):
				var c=i.get_pixel(x,y)
				if c.s>.35 and c.v>.16:i.set_pixel(x,y,Color.from_hsv(tone.h,clampf(tone.s*1.1,0.,1.),clampf(c.v*(.55+tone.v),0.,1.)))
		i.generate_mipmaps()
		M.ojos[eye]=ImageTexture.create_from_image(i)
		return M.ojos[eye]
	func tela(k,color):
		var mat=piezas[k].material_override
		var original=piezas[k].get_meta("original")
		mat.albedo_texture=original if color=="" else M.gris(original)
		mat.albedo_color=Color.WHITE if color=="" else Color(color)
	# 0 es el conjunto de la lámina. Los demás se arman con prenda.gd sobre el mismo cuerpo.
	var puestas=[]
	func vestir(kind,color,trim,hat,pack,boots):
		for n in puestas:n.free()
		puestas=[]
		var P=preload("res://prenda.gd")
		var skin=piezas.Cuerpo
		piezas.Buzo_violeta.visible=kind in [0,3,6,10]
		piezas.Short_jean.visible=kind in [0,2,3,6,9]
		tela("Buzo_violeta",color if kind in [3,10] else "")
		tela("Short_jean",trim if kind in [2,9] else "")
		piezas.Mochila.visible=pack
		tela("Zapatillas_rosas",trim if boots else "")
		piezas.Medias.visible=not boots
		for r in P.CONJUNTOS.get(kind,[]):
			puestas.append(P.poner(r[0],{"T":color,"B":trim}.get(r[1],r[1]),skin))
		if boots:
			for k in ["cana","cana_borde"]:puestas.append(P.poner(k,trim if k=="cana" else color,skin))
		var hold=body.get_node("Falda")
		if P.FALDAS.has(kind):
			var f=P.FALDAS[kind]
			for j in 2 if kind==5 else 1:
				colgar(hold,P.falda(f[0],f[1]+.045*j,f[2],f[3]-.05*j,f[6]),{"T":color,"B":trim}[f[4+j]])
			colgar(hold,P.falda(f[1]+.03,f[1]-.004,lerpf(f[2],f[3],.93)+.004,f[3]+.006,f[6]),{"T":color,"B":trim}[f[5]])
		if kind==6:colgar(hold,P.capa(),trim)
	func colgar(hold,mesh,color):
		var n=MeshInstance3D.new()
		n.mesh=mesh
		n.material_override=preload("res://prenda.gd").tela(color)
		hold.add_child(n)
		puestas.append(n)
