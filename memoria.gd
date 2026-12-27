extends RefCounted
const Bounds=preload("res://limites.gd")
var slot=0
var source=""
var FILE="user://mora6_0.json"
func select(i):
	slot=i
	FILE="user://mora6_%d.json"%i
func read_save():
	for p in [FILE,FILE+".old","user://mora5_%d.json"%slot,"user://mora5_%d.json.old"%slot,"user://mora4_%d.json"%slot,"user://mora4_%d.json.old"%slot]+ (["user://mora3.json","user://mora3.json.old","user://mora2.json","user://mora2.json.old"] if slot==0 else []):
		if not FileAccess.file_exists(p):continue
		var parser=JSON.new()
		if parser.parse(FileAccess.get_file_as_string(p))!=OK:continue
		var data=parser.data
		if valid(data):
			source=p
			return data
	source=""
	return {}
# Copia intacta de la partida tal como estaba antes de acomodar algo.
func keep_original(tag):
	var target=FILE.get_basename()+"_original_"+tag+".json"
	if source=="" or FileAccess.file_exists(target):return true
	return DirAccess.copy_absolute(ProjectSettings.globalize_path(source),ProjectSettings.globalize_path(target))==OK

func write_save(data):
	var f=FileAccess.open(FILE+".new",FileAccess.WRITE)
	if not f:return false
	f.store_string(JSON.stringify(data))
	f.flush()
	var valid=f.get_error()==OK
	f.close()
	if not valid:return false
	var dir=DirAccess.open("user://")
	if dir.file_exists(FILE):
		var parser=JSON.new()
		if parser.parse(FileAccess.get_file_as_string(FILE))==OK and valid(parser.data):
			if dir.rename(FILE,FILE+".old")!=OK:return false
		elif dir.remove(FILE)!=OK:return false
	return dir.rename(FILE+".new",FILE)==OK

func valid(d):
	if not d is Dictionary or (d.get("version")!=2 and d.get("version")!=3 and d.get("version")!=4) or not d.get("items") is Dictionary:return false
	if d.version>=3 and not extra(d):return false
	if d.version==4 and not v4(d):return false
	for key in ["lamp","rain","slow","rest","cat_rest","bow"]:
		if not d.get(key) is bool:return false
	for key in ["hour","fx","tune","count","color","dress"]:
		if typeof(d.get(key)) not in [TYPE_FLOAT,TYPE_INT]:return false
	for v in [d.get("mora"),d.get("luma")]+d.items.values():
		if not v is Array or v.size()!=3:return false
		for n in v:
			if typeof(n) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(n) or abs(n)>Bounds.SAVE_LIMIT:return false
	for key in ["custom","previous"]:
		var a=d.get(key,[])
		if not a is Array or a.size() not in [0,5]:return false
		for c in a:
			if not c is String or not c.is_valid_html_color():return false
	if d.get("active",false) and d.get("custom",[]).size()!=5:return false
	return d.get("held") in ["","Osito","Pelota","Pera"]

func outfit_valid(o):
	if not o is Dictionary:return false
	if not o.get("pack",false) is bool:return false
	for k in ["hat","corona","alas"]:
		if not o.get(k,false) is bool:return false
	for k in ["bow","glasses","boots","printed"]:
		if not o.get(k) is bool:return false
	for k in ["kind","primary","trim"]:
		if not number(o,k,18 if k=="kind" else 6):return false
	return true
func number(d,k,maximum):
	return (d is Array or d.has(k)) and typeof(d[k]) in [TYPE_FLOAT,TYPE_INT] and d[k]>=0 and d[k]<=maximum
func extra(d):
	if not outfit_valid(d.get("look")):return false
	if d.get("favorite")!={} and not outfit_valid(d.get("favorite")):return false
	var rooms=["Dormitorio","Cocina","Living","Baño","Jardín","Lavadero"]
	if d.get("room") not in rooms or not d.get("objects") is Dictionary:return false
	if d.objects.size()!=3:return false
	for k in ["Pelota","Pera","Osito"]:
		if d.objects.get(k) not in rooms:return false
	var limits={"food":2,"stage":4,"quality":3,"tv":6,"rug":4,"ambient":1,"blooms":10000000}
	for k in limits:
		if not number(d,k,limits[k]):return false
	return d.get("art") is String

func v4(d):
	if not d.get("added") is Array or not d.get("rot") is Dictionary:return false
	for a in d.added:
		if not a is Dictionary or not number(a,"k",preload("res://muebles.gd").LIST.size()-1) or not number(a,"c",4):return false
		if not a.get("upper",false) is bool:return false
		if a.has("finish") and (not number(a,"finish",2) or a.finish!=floor(a.finish)):return false
		if a.k!=floor(a.k) or a.c!=floor(a.c):return false
		for k in ["x","y","z","r"]:
			if typeof(a.get(k)) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(a[k]) or abs(a[k])>Bounds.SAVE_LIMIT:return false
	for n in d.rot.values():
		if typeof(n) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(n):return false
	if not d.get("settings") is Array or d.settings.size()!=5:return false
	if not d.settings[0] is bool or not d.settings[3] is bool:return false
	if not number(d.settings,1,1.4) or not number(d.settings,2,1.65) or not number(d.settings,4,1):return false
	if d.settings[1]<.7 or d.settings[2]<.4:return false
	if not d.get("care") is Array or d.care.size()!=4 or not d.care[0] is bool:return false
	for i in [1,2,3]:
		if not number(d.care,i,1):return false
	return d.get("unlocked") is bool and number(d,"weather",1)
