extends RefCounted
# Boca abierta con dientes y lengua para las caras de los vecinos.
static func sonrisa(m,surface,w,y,big=1.):
	# Media luna abierta pegada a la cara, con dientes y lengua.
	var shape=func(top,bottom,narrow,lift):
		var pts=[]
		for i in 9:
			var x=lerpf(-w,w,i/8.)*narrow
			pts.append(Vector3(x,y+top+.022*pow(i/4.-1.,2.),surface.call(x,y)+lift))
		for i in range(7,0,-1):
			var x=lerpf(-w,w,i/8.)*narrow
			pts.append(Vector3(x,y+top+.022*pow(i/4.-1.,2.)-bottom*(1.-pow(absf(i/4.-1.),2.4)),surface.call(x,y-bottom)+lift))
		return pts
	m.cara(shape.call(0.,.078*big,1.,.007),"8a2f3c")
	# Los dientes ocupan todo el borde de arriba, sin línea oscura encima.
	var teeth=[]
	for i in 9:
		var x=lerpf(-w,w,i/8.)*.9
		teeth.append(Vector3(x,y+.002+.022*pow(i/4.-1.,2.),surface.call(x,y)+.011))
	for i in range(7,0,-1):
		var x=lerpf(-w,w,i/8.)*.9
		teeth.append(Vector3(x,y+.022*pow(i/4.-1.,2.)-.03*big*(1.-pow(absf(i/4.-1.),2.4)),surface.call(x,y-.03)+.011))
	var first=m.norm.size()
	m.cara(teeth,"ffffff")
	for i in range(first,m.norm.size()):m.norm[i]=Vector3(0,.5,.866)
	var tongue=[]
	for i in 10:
		var a=-TAU*i/10.
		tongue.append(Vector3(cos(a)*w*.42,y-.058*big+sin(a)*.014,surface.call(0.,y-.06)+.011))
	m.cara(tongue,"ff8292")
	var lip=[]
	for i in 7:
		var x=lerpf(-w*1.08,w*1.08,i/6.)
		lip.append(Vector3(x,y+.024*pow(i/3.-1.,2.),surface.call(x,y)+.007))
	m.tira(lip,.0042,.0042,"b0525a")
