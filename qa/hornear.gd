extends SceneTree
# Arma y guarda las mallas de casas, comercios y mobiliario en res://mallas. Correr después de tocar viviendas.gd o molde.gd.
const V=preload("res://viviendas.gd")
func _init():
	var t=Time.get_ticks_msec()
	V.horneando=true
	var bin=Node3D.new()
	for k in 5:
		for d in [6.,7.]:V.arriba(k,bin,6.,d)
		V.abajo(k,bin,6.)
		for span in [6.,7.]:V.medianera(V.FICHA[k],bin,"casa_%d"%k,span,[-span*.26,span*.26])
		for s in [-1,1]:V.puerta(V.FICHA[k],bin,s,true,"casa_%d"%k)
	for k in V.NEGOCIO:
		V.negocio(k,bin,26. if k=="Súper" else 9.)
		V.cumbre(k,bin,9.,11.)
		for span in ([30.,26.] if k=="Súper" else [11.,9.]):
			for full in [true,false]:V.medianera(V.NEGOCIO[k],bin,V.llano(k),span,V.centros(span) if full else [])
		for s in [-1,1]:V.puerta(V.NEGOCIO[k],bin,s,false,V.llano(k))
		if V.JUEGOS.has(k):V.terraza(k,bin)
	for k in preload("res://importada.gd").CASAS:
		for part in preload("res://importada.gd").PARTES:preload("res://importada.gd").pieza(k,part,bin)
	V.extras(bin)
	preload("res://parque.gd").extras(bin)
	preload("res://gondolas.gd").extras(bin)
	preload("res://fuente.gd").extras(bin)
	DirAccess.make_dir_recursive_absolute("res://mallas")
	var total=0
	for key in V.listas:
		var r=V.listas[key]
		r[0].set_meta("choques",r[3])
		for i in 3:
			var path="res://mallas/"+key+["","_luz","_vidrio"][i]+".res"
			if not r[i] and FileAccess.file_exists(path):DirAccess.remove_absolute(path)
			if r[i]:
				total+=r[i].surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3
				ResourceSaver.save(r[i],"res://mallas/"+key+["","_luz","_vidrio"][i]+".res",ResourceSaver.FLAG_COMPRESS)
		print(key," ",r[0].surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3)
	print("triángulos ",total," en ",Time.get_ticks_msec()-t," ms")
	bin.free()
	quit()
