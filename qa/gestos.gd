extends RefCounted
# Juega con la ayuda de Luma cualquier tarea o receta abierta hasta que se cierra.
static func finish(g,limit=1600):
	for i in limit:
		if not g.chef.active():return true
		g.chef.assist()
		g._process(.05)
	push_error("La tarea no termina: "+g.chef.step)
	return false
