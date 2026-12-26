extends RefCounted
# Catálogo compartido por la rueda, la mochila y los atajos.
const BEBIDAS=["Leche","Jugo","Agua"]
const COMIDAS=["Pera","Manzana","Banana","Frutilla","Yogur","Queso","Caramelo","Chocolate","Galleta","Alfajor","Pan","Medialuna"]
const GENTE=["Nina","Leo","Sol","Alma","Teo","Iris","Dante","Uma","Ciro","Ana","Max","Inés","Paz"]

static func verbo(s):
	return "Beber" if s in BEBIDAS else "Comer"

static func es_comida(s,sabores):
	return s in COMIDAS or s in BEBIDAS or s in sabores
