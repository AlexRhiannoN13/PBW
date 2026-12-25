extends RefCounted
# Formato mínimo, ZIP_STORED con una única entrada, sin extracción al disco.
func read_pack(path):
	var f=FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()>4096 or f.get_length()<120:return []
	var data=f.get_buffer(f.get_length())
	var size=data.decode_u32(18)
	if data.decode_u32(0)!=0x04034b50 or data.decode_u16(6)!=0 or data.decode_u16(8)!=0:return []
	if size!=data.decode_u32(22) or size>2048 or data.decode_u16(26)!=13 or data.decode_u16(28)!=0:return []
	if data.slice(30,43).get_string_from_ascii()!="manifest.json":return []
	if data.size()!=43+size+59+22 or data.decode_u32(43+size)!=0x02014b50 or data.decode_u32(data.size()-22)!=0x06054b50:return []
	var m=JSON.parse_string(data.slice(43,43+size).get_string_from_utf8())
	if not m is Dictionary or m.get("version")!=1 or not m.get("colors") is Array or m.colors.size()!=5:return []
	for c in m.colors:
		if not c is String or c.length()!=6 or not c.is_valid_html_color():return []
	if ",".join(m.colors).sha256_text()!=m.get("sha256"):return []
	return m.colors
