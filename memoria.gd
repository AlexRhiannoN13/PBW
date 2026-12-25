extends RefCounted
const FILE="user://mora3.json"
func read_save():
	for p in [FILE,FILE+".old","user://mora2.json","user://mora2.json.old"]:
		if not FileAccess.file_exists(p):continue
		var parser=JSON.new()
		if parser.parse(FileAccess.get_file_as_string(p))!=OK:continue
		var data=parser.data
		if valid(data):
			return data
	return {}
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
	if not d is Dictionary or (d.get("version")!=2 and d.get("version")!=3) or not d.get("items") is Dictionary:return false
	if d.version==3 and not extra(d):return false
	for key in ["lamp","rain","slow","rest","cat_rest","bow"]:
		if not d.get(key) is bool:return false
	for key in ["hour","fx","tune","count","color","dress"]:
		if typeof(d.get(key)) not in [TYPE_FLOAT,TYPE_INT]:return false
	for v in [d.get("mora"),d.get("luma")]+d.items.values():
		if not v is Array or v.size()!=3:return false
		for n in v:
			if typeof(n) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(n) or abs(n)>10:return false
	for key in ["custom","previous"]:
		var a=d.get(key,[])
		if not a is Array or a.size() not in [0,5]:return false
		for c in a:
			if not c is String or not c.is_valid_html_color():return false
	if d.get("active",false) and d.get("custom",[]).size()!=5:return false
	return d.get("held") in ["","Osito","Pelota","Pera"]

func outfit_valid(o):
	if not o is Dictionary:return false
	for k in ["bow","glasses","boots","printed"]:
		if not o.get(k) is bool:return false
	for k in ["kind","primary","trim"]:
		if not number(o,k,3 if k=="kind" else 6):return false
	return true
func number(d,k,maximum):
	return typeof(d.get(k)) in [TYPE_FLOAT,TYPE_INT] and d[k]>=0 and d[k]<=maximum
func extra(d):
	if not outfit_valid(d.get("look")):return false
	if d.get("favorite")!={} and not outfit_valid(d.get("favorite")):return false
	var rooms=["Dormitorio","Cocina","Living"]
	if d.get("room") not in rooms or not d.get("objects") is Dictionary:return false
	if d.objects.size()!=3:return false
	for k in ["Pelota","Pera","Osito"]:
		if d.objects.get(k) not in rooms:return false
	var limits={"food":2,"stage":4,"quality":3,"tv":2,"rug":4,"ambient":1,"blooms":10000000}
	for k in limits:
		if not number(d,k,limits[k]):return false
	return d.get("art") is String
