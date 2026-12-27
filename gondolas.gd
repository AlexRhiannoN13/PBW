extends RefCounted
# Muebles y mercadería del súper, uno distinto por sector. Cada mueble lleno es una sola malla ya horneada.
# Marco: el frente mira a +z, x de -1.27 a 1.27, fondo de -.62 a .62. Agregar un sector es sumar un caso en armar().
const V=preload("res://viviendas.gd")
const FICHA={"muro":"f4f1f8","teja":"8a5fc0","tipo":"teja","puerta":"8a5fc0","marco":"8a5fc0","madera":"b9794a","claro":"fffaf2","piedra":"dfc29c"}
const TONO={"Verdulería":"5fa84f","Lácteos":"4aa3d8","Kiosco":"f0a030","Panadería":"c9773f","Higiene":"9a78dc","Limpieza":"2fa8a0","Ropa nueva":"f06fa8","Despensa":"d9603f","Electro":"4f6fc0"}
static func pieza(parent,k):return V.pieza(parent,"gondola_"+V.Molde.clave(k),func():armar(k))
static func isla(parent,i):return V.pieza(parent,"isla_%d"%i,func():armar_isla(i))
static func precio(x,y,z,c="fff6c8"):
	V.m.caja(x,y,z,.17,.1,.015,"ffffff",Vector3(-.2,0,0))
	V.m.caja(x,y+.012,z+.009,.12,.035,.01,"e8445a" if c=="" else c,Vector3(-.2,0,0))
# ---- Mercadería ----
static func botella(x,y,z,c,tapa="fffaf2",h=.36,r=.07,label="fffaf2"):
	var m=V.m
	m.palo_v(x,y+h*.34,z,r,h*.68,c)
	m.pieza("bolita",Vector3(x,y+h*.68,z),Vector3(r*2.,h*.26,r*2.),c)
	m.palo_v(x,y+h*.84,z,r*.42,h*.2,c)
	m.palo_v(x,y+h*.95,z,r*.5,h*.1,tapa)
	m.palo_v(x,y+h*.34,z,r*1.04,h*.3,label)
	m.caja(x,y+h*.34,z+r*1.02,r*.9,h*.13,.012,c)
static func lata(x,y,z,c,r=.075,h=.17):
	V.m.palo_v(x,y+h*.5,z,r,h*.9,c)
	V.m.palo_v(x,y+h*.5,z,r*1.03,h*.38,"fffaf2")
	for u in [.03,.97]:V.m.palo_v(x,y+h*u,z,r*1.05,h*.06,"cfd4de")
	V.m.bolita(x,y+h*.5,z+r*1.02,r*.7,r*.7,.02,c)
static func caja(x,y,z,w,h,d,c,label="fffaf2",dot="ffd257"):
	V.m.caja(x,y+h*.5,z,w,h,d,c)
	V.m.caja(x,y+h*.6,z+d*.5,w*.82,h*.42,.012,label)
	V.m.bolita(x,y+h*.58,z+d*.5+.008,w*.4,h*.26,.016,dot)
	V.m.caja(x,y+h*.2,z+d*.5,w*.6,h*.07,.012,label)
static func bolsa(x,y,z,c,w=.2,h=.28,dot="fffaf2"):
	V.m.bola(x,y+h*.46,z,w,h*.95,w*.6,c)
	V.m.caja(x,y+h*.93,z,w*.8,h*.09,w*.18,Color(c).lightened(.2).to_html(false))
	V.m.bolita(x,y+h*.45,z+w*.29,w*.5,h*.36,.03,dot)
static func carton(x,y,z,c,h=.32):
	V.m.caja(x,y+h*.38,z,.14,h*.76,.14,"fffdf8")
	V.m.caja(x,y+h*.22,z,.145,h*.34,.145,c)
	for s in [-1,1]:V.m.caja(x,y+h*.84,z+s*.032,.14,h*.2,.02,"fffdf8",Vector3(-s*.55,0,0))
	V.m.caja(x,y+h*.95,z,.14,h*.1,.02,c)
	V.m.bolita(x,y+h*.52,z+.074,.07,.07,.02,c)
static func pan(x,y,z,w,c="d9964f",rot=Vector3.ZERO):
	V.m.bola(x,y,z,w,.13,.15,c,rot)
	for i in 3:V.m.bolita(x+(i-1)*w*.24,y+.055,z,.03,.03,.1,"f4c98a",Vector3(0,.5,0))
static func fruta(k,x,y,z,s=1.):
	var m=V.m
	match k:
		"Banana":
			for j in 3:m.tira([Vector3(x-.12*s,y+.05*s,z+(j-1)*.05*s),Vector3(x-.04*s,y-.03*s,z+(j-1)*.07*s),Vector3(x+.06*s,y-.02*s,z+(j-1)*.07*s),Vector3(x+.13*s,y+.07*s,z+(j-1)*.04*s)],.035*s,.02*s,"ffd23a",1.,6,2)
		"Pera":
			m.bolita(x,y,z,.17*s,.17*s,.17*s,"b4d64a")
			m.bolita(x,y+.09*s,z,.1*s,.13*s,.1*s,"c2e05c")
		"Frutilla":
			m.pieza("bolita",Vector3(x,y,z),Vector3(.12,.15,.12)*s,"f0405a")
			m.bolita(x,y+.07*s,z,.1*s,.035*s,.1*s,"5fa84f")
		_:
			m.bolita(x,y,z,.18*s,.165*s,.18*s,{"Tomate":"f2553a","Manzana":"e2384a","Naranja":"ff9a2e","Limón":"ffe14a","Palta":"4c8a4a","Uva":"8a5fc0"}.get(k,"ff9a2e"))
			m.palo_v(x,y+.09*s,z,.012*s,.05*s,"5a7a3a")
# ---- Estructura ----
static func cartel(c,y=2.3,w=2.6):
	V.m.caja(0,y,.12,w,.44,.12,c)
	V.m.caja(0,y,.185,w-.12,.32,.02,"fffaf2")
	V.m.caja(0,y-.25,.2,w-.1,.05,.12,Color(c).darkened(.15).to_html(false))
	V.l.caja(0,y-.285,.2,w-.3,.025,.07,"fff3c8")
	for s in [-1,1]:V.m.caja(s*(w*.5-.12),y-.1,-.1,.07,.6,.35,Color(c).darkened(.15).to_html(false))
static func estanteria(c,levels,back="f2ecf6"):
	var m=V.m
	m.caja(0,.09,0,2.54,.18,1.1,"5b5468")
	m.caja(0,1.12,-.52,2.5,1.95,.07,back)
	for i in 12:m.caja(-1.15+i*.209,1.12,-.48,.012,1.9,.01,Color(back).darkened(.08).to_html(false))
	for s in [-1,1]:
		m.caja(s*1.25,1.08,-.18,.06,1.98,.74,Color(c).lightened(.1).to_html(false))
		m.caja(s*1.25,.36,.3,.06,.56,.42,Color(c).lightened(.1).to_html(false))
	for i in levels.size():
		var deep=1.05 if i==0 else .72
		m.caja(0,levels[i]-.03,-.5+deep*.5,2.46,.05,deep,"fbf9ff")
		m.caja(0,levels[i]-.035,-.5+deep,2.46,.09,.03,c)
		for j in 6:precio(-1.02+j*.41,levels[i]-.03,-.48+deep,["ffd257","","9fe0b0"][j%3])
static func cajon(x,y,z,w,d,k,wood="c98a4a"):
	var m=V.m
	var tilt=Vector3(.32,0,0)
	var b=Basis.from_euler(tilt)
	var o=Vector3(x,y,z)
	m.pieza("caja",o,Vector3(w,.04,d),"8f5a36",tilt)
	for s in [-1,1]:
		m.pieza("caja",o+b*Vector3(s*w*.5,.08,0),Vector3(.035,.18,d),wood,tilt)
		for t in 2:m.pieza("caja",o+b*Vector3(0,.04+t*.09,s*d*.5),Vector3(w,.07,.035),[wood,"d99f60"][t],tilt)
	for r in 3:
		for q in 4:
			var p=o+b*Vector3((q-1.5)*w*.235+.02*sin(r*3.),.13+.025*sin(q*2.+r),(r-1)*d*.3)
			fruta(k,p.x,p.y,p.z,1. if k!="Banana" else .95)
	for q in 3:
		var p=o+b*Vector3((q-1)*w*.24,.24,(.12 if q%2 else -.08)*d)
		fruta(k,p.x,p.y,p.z)
static func armar(k):
	V.empezar(FICHA)
	var m=V.m
	var c=TONO[k]
	match k:
		"Verdulería":
			m.caja(0,.2,-.05,2.5,.4,1.05,"a8643a")
			for i in 9:m.caja(-1.12+i*.28,.2,.485,.24,.36,.02,["b9794a","c98a56"][i%2])
			m.caja(0,1.15,-.55,2.5,1.9,.08,"7fbf6a")
			for s in [-1,1]:m.caja(s*1.22,1.05,-.2,.07,2.1,.75,"b9794a")
			var goods=["Manzana","Naranja","Pera","Tomate","Banana","Frutilla"]
			for i in 6:cajon(-.82+(i%3)*.82,.56+.5*floori(i/3.),.24-.45*floori(i/3.),.78,.5,goods[i])
			for i in 3:
				m.caja(-.82+i*.82,.62,.52,.3,.18,.02,"3a3444",Vector3(-.15,0,0))
				m.caja(-.82+i*.82,.62,.535,.18,.04,.01,["ffd257","ff9ecb","9fe0b0"][i],Vector3(-.15,0,0))
			# Toldo, ristras colgadas y balanza.
			V.toldo(0,2.02,-.42,2.5,"5fa84f",.8,"fffaf2")
			for i in 5:m.bolita(-1.05,1.72-.09*i,-.36,.11,.1,.11,"f3e6d0")
			for i in 6:m.bolita(1.05+.04*sin(i*2.),1.74-.08*i,-.36,.07,.13,.07,"e2384a",Vector3(0,0,.4*sin(i)))
			m.palo_v(.42,1.72,-.2,.012,.3,"8a8496")
			m.tubo(.42,1.55,-.16,.13,.05,"fffaf2",Vector3(PI/2,0,0))
			m.barra(Vector3(.42,1.55,-.12),Vector3(.48,1.61,-.12),.01,"e8445a")
			m.tubo(.42,1.36,-.16,.17,.03,"cfd4de")
			cartel(c,2.42,2.3)
		"Lácteos":
			# Heladera con puertas de vidrio, luz fría y rejilla arriba.
			m.caja(0,.14,0,2.54,.28,1.1,"3f5f84")
			m.caja(0,1.15,-.5,2.54,2.,.1,"eaf6ff")
			for x in [-1.24,0.,1.24]:m.caja(x,1.15,-.02,.07,2.,1.02,"f6fbff")
			m.caja(0,2.08,-.02,2.54,.16,1.06,"f6fbff")
			for x in [-1.19,1.19]:V.l.caja(x,1.15,.4,.03,1.7,.04,"e6f8ff")
			for i in 4:
				var y=.36+i*.42
				m.caja(0,y,-.05,2.44,.035,.84,"d5e6f2")
				m.caja(0,y,.38,2.44,.06,.02,c)
				for j in 5:precio(-1.+j*.5,y,.4,"ffd257")
				for j in 10:
					var x=-1.06+j*.235
					var kind=[["Leche","Leche"],["Yogur","Yogur"],["Queso","Manteca"],["Carne","Queso"]][3-i][int(j/5)]
					for z in ([.24,.02] if kind in ["Leche","Yogur"] else [.2]):
						match kind:
							"Leche":carton(x,y+.02,z,["4aa3d8","ff8fc0","5fc08a"][j%3],.34)
							"Yogur":
								m.cono(x,y+.09,z,.085,.3,"fffdf8",Vector3(PI,0,0))
								m.palo_v(x,y+.09,z,.068,.1,["f06fa8","8a5fc0","f0a030"][j%3])
								m.palo_v(x,y+.165,z,.08,.015,"4aa3d8")
							"Queso":
								m.caja(x,y+.09,z,.2,.13,.2,"ffcf4a")
								for h in 3:m.bolita(x-.05+h*.05,y+.07+.03*(h%2),z+.1,.035,.035,.02,"e8a828")
							"Manteca":caja(x,y+.02,z,.19,.12,.16,"ffe28a","fffdf8","4aa3d8")
							"Carne":
								m.caja(x,y+.03,z,.21,.04,.26,"fffdf8")
								m.bola(x,y+.07,z,.18,.07,.22,"d8485a")
								m.bolita(x+.03,y+.095,z+.02,.09,.03,.05,"ffc9cf")
			for s in [-1,1]:
				V.marco(s*.62,1.2,.5,1.1,1.58,.05,.05,"3f5f84")
				V.vidrio(s*.62,1.2,.5,1.1,1.58)
				m.barra(Vector3(s*.14,.85,.57),Vector3(s*.14,1.5,.57),.022,"cfd4de")
				for y in [.85,1.5]:m.barra(Vector3(s*.14,y,.5),Vector3(s*.14,y,.57),.018,"cfd4de")
			cartel(c,2.42)
		"Kiosco":
			estanteria(c,[.42,.95],"ffe9c0")
			# Tarros de golosinas sueltas, cajas de chocolates y chupetines.
			var sweets=["ff6fae","6fd0ff","ffd257","8fd86f","b98ae0","ff8f4e"]
			for i in 6:
				var x=-1.02+i*.41
				V.v.tubo(x,1.62,-.2,.17,.34,"e8f6ff48")
				m.tubo(x,1.42,-.2,.18,.06,c)
				m.tubo(x,1.82,-.2,.17,.06,c)
				m.bolita(x,1.88,-.2,.08,.07,.08,"fffaf2")
				for j in 14:m.bolita(x+.1*sin(j*2.4)*(.5+.5*(j%2)),1.49+.02*j*.7,-.2+.1*cos(j*2.4),.075,.07,.075,sweets[(i+(j%3 if i%2 else 0))%6])
			m.caja(0,1.38,-.25,2.46,.05,.5,"fbf9ff")
			for i in 6:
				var x=-1.02+i*.41
				for z in 3:
					caja(x,.44,.38-z*.26,.34,.15,.22,["7a4530","e8445a","8a5fc0"][i%3],"ffd9a0","fffaf2")
				for j in 4:
					if i%2:
						m.tubo(x-.13+j*.09,1.03,.0,.045,.1,["e8b478","f3d9a8"][j%2],Vector3(PI/2,0,0))
						m.tubo(x-.13+j*.09,1.15,-.12,.055,.07,"6a4030",Vector3(PI/2,0,0))
					else:
						m.palo_v(x-.13+j*.09,1.05,.02-.1*(j%2),.008,.2,"fffaf2")
						m.tubo(x-.13+j*.09,1.19,.02-.1*(j%2),.06,.03,sweets[(i+j)%6],Vector3(PI/2,0,0))
			cartel(c)
		"Panadería":
			m.caja(0,.42,.05,2.5,.84,1.,"b9794a")
			for i in 5:m.caja(-1.+i*.5,.42,.56,.44,.66,.02,"d9a066")
			m.caja(0,.87,.05,2.56,.07,1.08,"f3dcb8")
			m.caja(0,1.5,-.52,2.5,1.25,.07,"f4d9b0")
			for s in [-1,1]:m.caja(s*1.23,1.35,-.3,.06,1.5,.5,"a8643a")
			m.caja(0,1.5,-.28,2.42,.05,.45,"c98a56")
			# Canastos: baguettes paradas, panes redondos, medialunas; harina y huevos arriba.
			for i in 3:
				var x=-.82+i*.82
				m.caja(x,.98,.2,.7,.16,.5,"d9a45a")
				for j in 5:m.caja(x-.3+j*.15,.98,.455,.02,.17,.02,"a8743a")
				for j in 8:
					var px=x-.23+(j%4)*.155
					var pz=.1+.22*floori(j/4.)
					if i==0:m.bola(px,1.1,pz,.2,.15,.2,"d9964f")
					elif i==1:pan(px,1.1,pz,.26,"c9803f",Vector3(0,1.2,0))
					else:m.tira([Vector3(px-.09,1.08,pz+.04),Vector3(px-.04,1.12,pz-.03),Vector3(px+.04,1.12,pz-.03),Vector3(px+.09,1.08,pz+.04)],.045,.02,"e8a552",1.,6,2)
			m.tubo(-1.02,1.68,-.24,.16,.32,"d9a45a")
			for j in 6:m.barra(Vector3(-1.02+.09*sin(j*1.05),1.6,-.24+.09*cos(j*1.05)),Vector3(-1.02+.15*sin(j*1.05),2.1,-.24+.12*cos(j*1.05)),.042,["d9964f","c9803f"][j%2])
			for j in 4:bolsa(-.55+j*.24,1.53,-.24,"fff6e2",.22,.34,"d9603f")
			for j in 3:
				m.caja(.58+j*.24,1.56,-.22,.2,.07,.26,"b9a0d8")
				for q in 4:m.bolita(.54+j*.24+(q%2)*.085,1.61,-.27+floori(q/2.)*.1,.07,.085,.07,"f3d3b0")
			cartel(c)
		"Ropa nueva":
			# Perchero con prendas, pilas dobladas y estantes con cajas.
			m.caja(0,.07,0,2.54,.14,1.1,"f3d9ea")
			m.caja(0,1.12,-.52,2.5,2.,.07,"ffe6f2")
			for s in [-1,1]:m.caja(s*1.23,1.1,-.2,.06,2.05,.7,"f06fa8")
			m.barra(Vector3(-1.2,1.86,-.12),Vector3(1.2,1.86,-.12),.022,"cfd4de")
			var tones=["8a5fc0","ff8fc0","ffd257","6fc4f0","8fd3b6","ff8f6a","b98ae0","f06fa8"]
			for i in 8:
				var x=-1.02+i*.29
				m.tira([Vector3(x,1.86,-.12),Vector3(x+.03,1.8,-.12),Vector3(x,1.76,-.12)],.01,.01,"cfd4de",1.,4,2)
				var t=tones[i]
				m.bola(x,1.55,-.12,.24,.42,.14,t)
				for s in [-1,1]:m.bolita(x+s*.12,1.63,-.12,.12,.2,.11,t,Vector3(0,0,s*.6))
				if i%2:m.cono(x,1.3,-.12,.19,.42,t)
				else:m.caja(x,1.32,-.12,.23,.2,.12,Color(t).darkened(.08).to_html(false))
				m.estrella(x,1.52,-.045,.05,"fffaf2",.01)
			m.caja(0,.72,.12,2.44,.06,.74,"fbf9ff")
			for i in 6:
				for j in 4:m.caja(-1.+i*.4,.785+j*.055,.14,.3,.05,.34,Color(tones[(i+int(j/2))%8]).lightened(.12*(j%2)).to_html(false))
			for i in 5:
				caja(-1.+i*.5,.15,.16,.38,.22,.4,tones[(i*3)%8],"fffaf2",tones[(i*3+1)%8])
				if i%2:caja(-1.+i*.5,.38,.16,.34,.18,.36,tones[(i*3+2)%8])
			cartel(c)
		"Electro":
			estanteria(c,[.46,1.05,1.58],"dfe6f6")
			for i in 4:
				var x=-.93+i*.62
				# Licuadoras.
				m.caja(x,.52,.2,.24,.12,.24,["ff6f86","6fc4f0","ffd257","8fd3b6"][i])
				V.v.tubo(x,.74,.2,.1,.32,"e8f6ff50")
				m.palo_v(x,.68,.2,.085,.16,["ff9ecb","ffd98a","a8e07a","ffb06a"][i])
				m.tubo(x,.92,.2,.1,.05,"4a4352")
				# Tostadoras y cafeteras.
				if i%2:
					m.bola(x,1.18,-.12,.36,.27,.22,"cfd4de")
					for s in [-1,1]:m.caja(x+s*.07,1.32,-.12,.1,.09,.03,"e0a35f")
					m.caja(x+.17,1.2,-.12,.03,.05,.05,"4a4352")
				else:
					m.caja(x,1.09,-.12,.28,.06,.26,"4a4352")
					m.caja(x,1.25,-.2,.28,.36,.1,"4a4352")
					m.caja(x,1.41,-.12,.28,.08,.26,"e8445a")
					V.v.tubo(x,1.2,-.08,.09,.15,"e8f6ff50")
					m.palo_v(x,1.17,-.08,.08,.08,"6a4030")
				# Radios.
				m.caja(x,1.71,-.14,.4,.22,.16,["8fd3b6","ffb06a","ff9ecb","b98ae0"][i])
				for s in [-1,1]:
					m.tubo(x+s*.12,1.7,-.055,.065,.02,"4a4352",Vector3(PI/2,0,0))
					m.tubo(x+s*.12,1.7,-.05,.03,.03,"cfd4de",Vector3(PI/2,0,0))
				m.barra(Vector3(x+.15,1.82,-.14),Vector3(x+.24,2.02,-.14),.008,"cfd4de")
			cartel(c)
		_:
			var levels=[.38,.86,1.28,1.68]
			estanteria(c,levels)
			for i in 4:
				var y=levels[i]
				for j in 11:
					var x=-1.08+j*.216
					for deep in ([.4,.16] if i==0 else [.06,-.16]):
						var tone=[["8a5fc0","ff8fc0","6fc4f0"],["2fa8a0","ffd257","ff8f4e"],["d9603f","f0b03a","6aa84f"]][["Higiene","Limpieza","Despensa"].find(k)][int(j/4)%3]
						match k:
							"Higiene":
								match i:
									0:
										# Toallas enrolladas.
										m.tubo(x,y+.1,deep,.1,.2,tone,Vector3(PI/2,0,0))
										m.tubo(x,y+.1,deep+.1,.05,.012,"fffaf2",Vector3(PI/2,0,0))
									1:botella(x,y,deep,tone,"fffaf2",.34,.07)
									2:caja(x,y,deep,.18,.11,.14,tone)
									3:
										m.caja(x,y+.14,deep,.1,.26,.03,"fffaf2")
										m.palo_v(x,y+.14,deep+.03,.014,.22,tone)
										m.caja(x,y+.23,deep+.04,.03,.06,.03,"9fe0ff")
							"Limpieza":
								match i:
									0:botella(x,y,deep,tone,"e8445a",.42,.09)
									1:
										botella(x,y,deep,["6fd0ff","9fe07a","ff9ecb"][int(j/4)%3],"fffaf2",.3,.06)
										m.caja(x,y+.3,deep+.03,.05,.05,.1,"e8445a")
									2:
										m.caja(x,y+.05,deep,.17,.1,.12,"ffd84a")
										m.caja(x,y+.11,deep,.17,.03,.12,"4fae6a")
									3:
										m.tubo(x,y+.12,deep,.085,.24,"fffaf2")
										m.tubo(x,y+.245,deep,.03,.01,"d9a066")
							"Despensa":
								match i:
									0:botella(x,y,deep,"8fd0f2" if j<7 else "f2c83a","4aa3d8" if j<7 else "d9603f",.42,.085)
									1:caja(x,y,deep,.18,.28,.12,["f0c23a","6fa8e0","e87a5a"][int(j/4)%3],"fffaf2",["d9603f","fffaf2","ffd257"][int(j/4)%3])
									2:
										lata(x,y,deep,tone)
										if deep>0.:lata(x,y+.17,deep,tone)
									3:bolsa(x,y,deep,["fff6e2","ffe0b0","f3c8a8"][int(j/4)%3],.18,.27,tone)
			cartel(c)
static func armar_isla(i):
	V.empezar(FICHA)
	var m=V.m
	m.caja(0,.07,0,1.5,.14,1.1,"8f5a36")
	match i%3:
		0:
			# Pirámide de latas.
			for y in 5:
				var n=5-y
				for x in n:
					for z in mini(n,4):lata((x-(n-1)*.5)*.21,.14+y*.2,(z-(mini(n,4)-1)*.5)*.21,["e8445a","ffd257","4aa3d8"][y%3],.1,.2)
		1:
			# Cajones de fruta de los cuatro lados.
			for s in 2:cajon((s-.5)*.7,.42,.18,.66,.62,["Naranja","Manzana"][s])
			m.caja(0,.26,0,1.4,.24,.95,"b9794a")
			for j in 7:m.caja(-.6+j*.2,.26,.485,.17,.22,.02,"d9a066")
		2:
			# Mesa de tortas con campana.
			m.tubo(0,.4,0,.5,.55,"ffd9e6")
			m.tubo(0,.7,0,.62,.06,"fffaf2")
			for j in 3:
				var a=j*TAU/3.
				var p=Vector3(cos(a)*.34,.73,sin(a)*.34)
				m.tubo(p.x,.79,p.z,.2,.1,["f7d9b0","7a4530","ffc4dc"][j])
				m.tubo(p.x,.86,p.z,.2,.05,["ff8fc0","fff1dc","fffaf2"][j])
				for q in 5:m.bolita(p.x+.13*cos(q*1.26),.91,p.z+.13*sin(q*1.26),.06,.06,.06,"e2384a")
			V.v.bola(0,.82,0,1.2,.75,1.2,"e8f6ff28")
			m.bolita(0,1.21,0,.09,.09,.09,"f0c060")
	# Cartel de oferta.
	m.palo_v(-.62,.95,-.42,.025,1.7,"cfd4de")
	m.tubo(-.62,1.82,-.38,.27,.06,"e8445a",Vector3(PI/2,0,0))
	m.tubo(-.62,1.82,-.345,.22,.03,"fff6de",Vector3(PI/2,0,0))
	m.estrella(-.62,1.82,-.33,.15,"ffb52e",.03)
static func extras(bin):
	for k in TONO:pieza(bin,k)
	for i in 3:isla(bin,i)
