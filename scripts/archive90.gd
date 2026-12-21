extends RefCounted
# A save and its photographs travel together. No external path is read from a save.
const MAX_PHOTOS=16
const MAX_BYTES=25165824
var g
var fingerprints={}
var encoded={}
func t(a,b):return g.life.t(a,b)
func path(i):return "user://reserba_%02d.soul"%i
func photos(data):
	return data.get("city",{}).get("photos",{})
func bundle(data):
	var images={}
	var current={}
	if not photos(data) is Dictionary or photos(data).size()>MAX_PHOTOS:return ""
	for key in photos(data):
		var id=str(photos(data)[key])
		if not id.is_valid_int():return ""
		var file="user://bakas_"+id+".png"
		if not FileAccess.file_exists(file):
			var found=false
			for i in range(1,4):
				var prior=unpack(path(i))
				if prior.is_empty() or not prior[1].has(key) or str(photos(prior[0]).get(key,""))!=id:continue
				found=prior[1][key].save_png(file)==OK
				if found:break
			if not found:return ""
		if FileAccess.file_exists(file):
			encoded[id]=Marshalls.raw_to_base64(FileAccess.get_file_as_bytes(file))
			images[str(key)]=encoded[id]
			current[id]=encoded[id]
	encoded=current
	var content=JSON.stringify([data,images])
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
	if not pair is Array or pair.size()!=2 or not g.saves.valid(pair[0]) or not pair[1] is Dictionary or pair[1].size()>MAX_PHOTOS:return []
	var pictures=photos(pair[0])
	if not pictures is Dictionary or pictures.size()>MAX_PHOTOS or pictures.size()!=pair[1].size():return []
	for key in pair[1]:
		if not pictures.has(key) or not pair[1][key] is String:return []
		var buf=Marshalls.base64_to_raw(pair[1][key])
		if buf.size()<32 or buf.size()>2400000 or buf.slice(0,8).hex_encode()!="89504e470d0a1a0a":return []
		if buf.slice(16,24).hex_encode()!="0000026000000174":return []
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
	if fingerprints.get(i)==signature and FileAccess.file_exists(path(i)):return
	if store(path(i),data):fingerprints[i]=signature
	else:g.life.toast(t("Hindi naisulat ang reserba.","Could not write recovery copy."))
func recover(i):
	var pair=unpack(path(i))
	if pair.is_empty():return {}
	return rebuild(pair,false)
func rebuild(pair,renew_ids):
	var data=pair[0]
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
			btn.disabled=(j==0 and g.saves.read_slot(i).is_empty()) or (j==2 and not FileAccess.file_exists(path(i)))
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
	var ok=store(file,g.saves.read_slot(i))
	g.info("Soul-do",t("Naisulat ang kopya.","Copy exported.") if ok else t("Hindi kumpleto ang kopya. Suriin ang mga litrato at folder.","Incomplete backup. Check evidence photos and folder access."),panel)
func confirm(file,i):
	var pair=unpack(file)
	if pair.is_empty():g.info("Soul-do",t("Hindi mabasa ang kopya. Walang binago.","Invalid backup. No changes made."),panel);return
	var v=g.mission.card(t("Ibalik ang slot ","Restore slot ")+str(i)+"?",740)
	g.text(v,str(pair[0].get("name",""))+"   ·   "+t("Mga larawan","Photos")+" %d / %d"%[pair[1].size(),photos(pair[0]).size()],20,g.MINT)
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
