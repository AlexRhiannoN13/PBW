extends RefCounted
const FILE="user://mora2.json"
func read_save():
	for p in [FILE,FILE+".old"]:
		if not FileAccess.file_exists(p):continue
		var data=JSON.parse_string(FileAccess.get_file_as_string(p))
		if data is Dictionary and data.get("version")==2 and data.get("items") is Dictionary and data.get("mora") is Array and data.mora.size()==3:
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
	if dir.file_exists(FILE) and dir.rename(FILE,FILE+".old")!=OK:return false
	return dir.rename(FILE+".new",FILE)==OK
