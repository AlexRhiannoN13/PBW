extends RefCounted
const FILE="user://mora2.json"
func read_save():
	for p in [FILE,FILE+".old"]:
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
	if not d is Dictionary or d.get("version")!=2 or not d.get("items") is Dictionary:return false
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
