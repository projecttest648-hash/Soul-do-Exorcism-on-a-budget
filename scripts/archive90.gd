extends RefCounted
# A save and its photographs travel together. No external path is read from a save.
const MAX_PHOTOS=16
const MAX_BYTES=25165824
var g
var fingerprints={}
var snapshot_hashes={}
func t(a,b):return g.life.t(a,b)
func path(i):return "user://reserba_%02d.soul"%i
func photos(data):
	return data.get("city",{}).get("photos",{})
# Coastal negatives have immutable IDs, so a slot copy cannot replace another run's evidence.
func digest(buf):
	var hash=HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(buf)
	return hash.finish().hex_encode()

func valid_shot(buf):
	if buf.size()<32 or buf.size()>1200000 or buf[0]!=255 or buf[1]!=216:return false
	# Limit dimensions before decoding the camera's baseline JPEG.
	var off=2
	while off+9<buf.size() and buf[off]==255:
		var marker=buf[off+1]
		var length=buf[off+2]*256+buf[off+3]
		if length<2 or off+length+2>buf.size():return false
		if marker==192:
			if buf[off+5]*256+buf[off+6]!=330 or buf[off+7]*256+buf[off+8]!=896:return false
			var img=Image.new()
			return img.load_jpg_from_buffer(buf)==OK and img.get_size()==Vector2i(896,330)
		off+=2+length
	return false

func save_shot(buf):
	if not valid_shot(buf):return ""
	var id=digest(buf)
	var name="user://laot_"+id+".jpg"
	if FileAccess.file_exists(name) and FileAccess.get_sha256(name)==id:return id
	var stream=FileAccess.open(name,FileAccess.WRITE)
	if not stream:return ""
	stream.store_buffer(buf)
	stream.close()
	return id if FileAccess.get_sha256(name)==id else ""

func migrate(data,i):
	var record=data.get("gabi",{}).get("eresa",{})
	if record.is_empty():return
	var mask=int(record.get("photos",0))
	var album=record.get("album",{}).duplicate()
	for n in 10:
		if not (mask&(1<<n)) or album.has(str(n)):continue
		var file="user://laot_%d_%d.jpg"%[i,n]
		if not FileAccess.file_exists(file):continue
		var id=save_shot(FileAccess.get_file_as_bytes(file))
		if not id.is_empty():album[str(n)]=id
	record.album=album

func album_of(data):
	return data.get("gabi",{}).get("eresa",{}).get("album",{})

func valid_city_image(buf:PackedByteArray)->bool:
	return buf.size()>=32 and buf.size()<=2400000 and buf.slice(0,8).hex_encode()=="89504e470d0a1a0a" and buf.slice(16,24).hex_encode()=="0000026000000174" and buf.slice(buf.size()-8).hex_encode()=="49454e44ae426082"

# Repair only the requested photo IDs. Never roll progress or another slot
# back to the snapshot that supplied a missing piece of evidence.
func restore_evidence(data,i):
	var city={}
	var coast={}
	for key in photos(data):
		var id=str(photos(data)[key])
		if not id.is_valid_int():return false
		var file="user://bakas_"+id+".png"
		if not FileAccess.file_exists(file) or not valid_city_image(FileAccess.get_file_as_bytes(file)):
			city[key]=id
	for key in album_of(data):
		var id=album_of(data)[key]
		var file="user://laot_"+id+".jpg"
		if not FileAccess.file_exists(file) or FileAccess.get_sha256(file)!=id:
			coast[key]=id
	if city.is_empty() and coast.is_empty():return true
	var sources=[path(i),history(i,0),history(i,1),history(i,2)] if i in [1,2,3] else []
	# A copied save may share immutable photos with its original slot.
	for slot in range(1,4):
		if slot!=i:sources.append(path(slot))
	for file in sources:
		var prior=unpack(file)
		if prior.size()!=3:continue
		for key in city.keys():
			if not prior[1].has(key) or str(photos(prior[0]).get(key,""))!=city[key]:continue
			if prior[1][key].save_png("user://bakas_"+city[key]+".png")==OK:city.erase(key)
		for key in coast.keys():
			if prior[2].has(key) and album_of(prior[0])[key]==coast[key] and save_shot(prior[2][key])==coast[key]:
				coast.erase(key)
		if city.is_empty() and coast.is_empty():return true
	return false

func bundle(data):
	var images={}
	if not photos(data) is Dictionary or photos(data).size()>MAX_PHOTOS:return ""
	for key in photos(data):
		var id=str(photos(data)[key])
		if not id.is_valid_int():return ""
		var file="user://bakas_"+id+".png"
		var buf=FileAccess.get_file_as_bytes(file) if FileAccess.file_exists(file) else PackedByteArray()
		if not valid_city_image(buf):
			if not restore_evidence(data,g.saves.slot):return ""
			buf=FileAccess.get_file_as_bytes(file)
		images[str(key)]=Marshalls.raw_to_base64(buf)
	var coast={}
	for k in album_of(data):
		var id=album_of(data)[k]
		var file="user://laot_"+id+".jpg"
		if not FileAccess.file_exists(file) or FileAccess.get_sha256(file)!=id:
			if not restore_evidence(data,g.saves.slot):return ""
		coast[k]=Marshalls.raw_to_base64(FileAccess.get_file_as_bytes(file))
	var content=JSON.stringify([data,images,coast])
	return JSON.stringify({"soul":1,"sha256":content.sha256_text(),"payload":content})
func unpack(file):
	if not FileAccess.file_exists(file):return []
	var input=FileAccess.open(file,FileAccess.READ)
	if not input or input.get_length()>MAX_BYTES:return []
	var reader=JSON.new()
	var status=reader.parse(input.get_as_text())
	input.close()
	if status!=OK:return []
	var obj=reader.data
	if not obj is Dictionary:return []
	if not obj.has("soul"):return [obj,{}] if g.saves.valid(obj) else []
	var text=obj.get("payload","")
	if not text is String or text.sha256_text()!=obj.get("sha256",""):return []
	if reader.parse(text)!=OK:return []
	var pair=reader.data
	if not pair is Array or pair.size() not in [2,3] or not g.saves.valid(pair[0]) or not pair[1] is Dictionary or pair[1].size()>MAX_PHOTOS:return []
	var album=album_of(pair[0])
	if pair.size()==2:pair.append({})
	if not pair[2] is Dictionary or pair[2].size()!=album.size():return []
	for k in pair[2]:
		if not album.has(k) or not pair[2][k] is String:return []
		var jpg=Marshalls.base64_to_raw(pair[2][k])
		if digest(jpg)!=album[k] or not valid_shot(jpg):return []
		pair[2][k]=jpg
	var pictures=photos(pair[0])
	if not pictures is Dictionary or pictures.size()>MAX_PHOTOS or pictures.size()!=pair[1].size():return []
	for key in pair[1]:
		if not pictures.has(key) or not pair[1][key] is String:return []
		var buf=Marshalls.base64_to_raw(pair[1][key])
		if not valid_city_image(buf):return []
		var img=Image.new()
		if img.load_png_from_buffer(buf)!=OK:return []
		pair[1][key]=img
	return pair
func store(file,data):
	if not g.saves.valid(data):return false
	var raw=bundle(data)
	if raw=="" or raw.length()>MAX_BYTES:return false
	var temp=file+".new"
	var f=FileAccess.open(temp,FileAccess.WRITE)
	if f==null:return false
	f.store_string(raw)
	f.close()
	if FileAccess.get_file_as_string(temp)!=raw:return false
	if unpack(temp).is_empty():return false
	if file.begins_with("user://reserba_") and FileAccess.file_exists(file) and not unpack(file).is_empty():
		var i=int(file.get_file().get_basename().trim_prefix("reserba_"))
		for j in [2,1,0]:
			var prev=history(i,j-1) if j>0 else file
			if FileAccess.file_exists(prev) and DirAccess.copy_absolute(prev,history(i,j))!=OK:return false
	return DirAccess.rename_absolute(temp,file)==OK
func history(i,j):
	return "user://nakaraan_%d_%d.soul"%[i,j]
func has_snapshot(i):
	for file in [path(i),history(i,0),history(i,1),history(i,2)]:
		if FileAccess.file_exists(file):return true
	return false
func browse(i):
	var v=g.mission.card(t("Mga lokal na kopya","Local snapshots")+"    %02d"%i,790)
	for j in [-1,0,1,2]:
		var file=path(i) if j<0 else history(i,j)
		var entry=unpack(file)
		if entry.is_empty():continue
		var d=entry[0]
		var title=(t("Ngayon","Current") if j<0 else "−%d"%(j+1))+"    ·    "+d.get("name","")+"    ·    "+t("Araw ","Day ")+str(int(d.life.day))+"    ·    "+g.district.label(d.get("where","hub"))+"    %02d:%02d"%[floori(d.get("minutes",0)/60.0),int(d.get("minutes",0))%60]
		var b=g.button(v,title,confirm.bind(file,i),j<0)
		b.clip_text=true
	g.button(v,t("Bumalik","Back"),panel)
func snapshot(i,data):
	# Photo ids are immutable. Skip identical autosaves.
	var signature=JSON.stringify(data).sha256_text()
	if fingerprints.get(i)==signature and FileAccess.file_exists(path(i)) and FileAccess.get_sha256(path(i))==snapshot_hashes.get(i):return
	if store(path(i),data):
		fingerprints[i]=signature
		snapshot_hashes[i]=FileAccess.get_sha256(path(i))
	else:g.life.toast(t("Hindi naisulat ang reserba.","Could not write recovery copy."))
func recover(i):
	var pair=unpack(path(i))
	if pair.is_empty():return {}
	return rebuild(pair,false)
func rebuild(pair,renew_ids):
	var data=pair[0]
	if pair.size()==3:
		for k in pair[2]:
			if save_shot(pair[2][k])!=album_of(data)[k]:return {}
	for key in pair[1]:
		var id=str(photos(data)[key])
		if not id.is_valid_int():return {}
		if not renew_ids and FileAccess.file_exists("user://bakas_"+id+".png"):continue
		if renew_ids:
			id=str(int(Time.get_unix_time_from_system()*1000000))
			while FileAccess.file_exists("user://bakas_"+id+".png"):id=str(int(id)+1)
		if pair[1][key].save_png("user://bakas_"+id+".png")!=OK:return {}
		photos(data)[key]=id
	return data
func panel():
	var v=g.mission.card(t("Lokal na reserba","Local recovery"),820)
	g.text(v,t("Kasama ang progreso at mga larawan. Maglipat ng .soul file sa USB o sa ibang PC.","Progress and photos are included. Copy a .soul file to USB or another PC."),18,g.MINT)
	for i in range(1,4):
		var row=HBoxContainer.new()
		v.add_child(row)
		g.text(row,"0"+str(i)+"    ",19,g.GOLD)
		for j in 3:
			var btn=g.button(row,[t("I-export","Export"),t("I-import","Import"),t("Ibalik","Recover")][j],choose.bind(i,j))
			btn.custom_minimum_size.x=216
			btn.disabled=(j==0 and g.saves.read_slot(i).is_empty()) or (j==2 and not has_snapshot(i))
	g.button(v,t("Bumalik","Back"),g.close_modal)
func choose(i,j):
	if j==2:browse(i);return
	if j==0 and g.saves.slot==i and g.saves.active():g.save_progress(true)
	var d=FileDialog.new()
	d.access=FileDialog.ACCESS_FILESYSTEM
	d.use_native_dialog=true
	d.file_mode=FileDialog.FILE_MODE_SAVE_FILE if j==0 else FileDialog.FILE_MODE_OPEN_FILE
	d.add_filter("*.soul","Soul-do")
	if j==0:d.current_file="San-Isidro-0%d.soul"%i
	else:d.add_filter("*.json","v77")
	d.file_selected.connect(export_to.bind(i) if j==0 else confirm.bind(i))
	d.canceled.connect(d.queue_free)
	g.modal.add_child(d)
	d.popup_centered_ratio(.72)
func export_to(file,i):
	if not file.to_lower().ends_with(".soul"):file+=".soul"
	var payload=g.saves.read_slot(i)
	migrate(payload,i)
	var ok=store(file,payload)
	g.info("Soul-do",t("Naisulat ang kopya.","Copy exported.") if ok else t("Hindi kumpleto ang kopya. Suriin ang mga litrato at folder.","Incomplete backup. Check evidence photos and folder access."),panel)
func confirm(file,i):
	var pair=unpack(file)
	if pair.is_empty():g.info("Soul-do",t("Hindi mabasa ang kopya. Walang binago.","Invalid backup. No changes made."),panel);return
	var v=g.mission.card(t("Ibalik ang slot ","Restore slot ")+str(i)+"?",740)
	g.text(v,str(pair[0].get("name",""))+"   ·   "+t("Mga larawan","Photos")+" %d / %d"%[pair[1].size()+album_of(pair[0]).size(),photos(pair[0]).size()+album_of(pair[0]).size()],20,g.MINT)
	g.text(v,t("Papalitan ang progreso sa slot na ito. Itatabi ang dating save kung buo pa.","This replaces the slot. Its previous valid save is kept as a fallback."),19)
	g.button(v,t("Kanselahin","Cancel"),panel,true)
	g.button(v,t("Ibalik at buksan","Restore and play"),apply.bind(pair,i))
func apply(pair,i):
	var data=rebuild(pair,true)
	var prev=g.saves.slot
	g.saves.slot=i
	if data.is_empty() or not g.saves.commit(data):
		g.saves.slot=prev
		g.info("Soul-do",t("Hindi maibalik ang kopya.","Restore failed."),panel)
		return
	g.close_modal()
	g.load_progress()
