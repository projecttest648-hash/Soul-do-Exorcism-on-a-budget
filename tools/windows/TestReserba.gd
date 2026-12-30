extends SceneTree
## Only use a new, empty APPDATA/Soul-do-Isidro-qa directory.
var g
var failures:=0
var checks:=0
func _initialize():
	call_deferred("run")

func check(value,label):
	checks+=1
	if not value:
		failures+=1
		print("FAIL ",label)

func write_text(path:String,body:String):
	var f:=FileAccess.open(path,FileAccess.WRITE)
	f.store_string(body)
	f.close()

func run():
	var home:=OS.get_environment("APPDATA").replace("\\","/").simplify_path()
	var actual:=OS.get_user_data_dir().replace("\\","/").simplify_path()
	if home.get_file()!="Soul-do-Isidro-qa" or not actual.begins_with(home+"/") or not DirAccess.get_files_at(actual).is_empty():
		push_error("Requires a fresh isolated QA profile.")
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.show_menu()
	await create_timer(.55).timeout
	g.saves.activate("new",1)
	g.start_intro()
	g.life.prologue(0)
	await process_frame
	g.modal.finish()
	await create_timer(1.1).timeout
	g.mission.heard=true
	g.show_world(true)
	g.set_process(false)
	g.game_minutes=840
	g.sync_time()
	g.save_progress(true)
	check(g.saves.active() and not g.saves.read_slot(1).is_empty(),"fresh run")
	test_failure()
	test_photos()
	test_fallback()
	print("Reserba QA ",checks," checks / ",failures," failures")
	if failures:
		g.halt_audio()
		await create_timer(.45).timeout
		quit(1)
	else:g.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)

func test_failure():
	var s=g.saves
	var temp:String=s.path(2)+".tmp"
	check(DirAccess.make_dir_absolute(temp)==OK,"block destination")
	s.elapsed=39.
	s.activate("copy",2)
	check(s.slot==1 and s.elapsed==39.,"failed copy stays on the original slot and timer")
	check(not FileAccess.file_exists(s.path(2)),"no incomplete copy")
	s.slot=1
	check(DirAccess.remove_absolute(temp)==OK,"unblock destination")
	s.activate("load",3)
	check(s.slot==1 and s.elapsed==39.,"empty load preserves selected slot")
	var current:String=s.path(1)+".tmp"
	check(DirAccess.make_dir_absolute(current)==OK,"block autosave")
	s.elapsed=59.99
	s.tick(.05)
	var notice=g.life.note
	check(is_instance_valid(notice),"failure is visible")
	for i in 6:s.tick(.05)
	check(g.life.note==notice,"no autosave retry every frame")
	check(DirAccess.remove_absolute(current)==OK,"unblock autosave")
	g.coins=357
	s.tick(61.)
	check(s.read_slot(1).coins==357,"autosave recovers")
	s.activate("copy",2)
	check(s.slot==2 and s.read_slot(2).coins==357,"successful copy")
	g.coins=415
	g.save_progress(true)
	check(s.read_slot(1).coins==357 and s.read_slot(2).coins==415,"separate slot progress")
	s.slot=1
	g.coins=357

func test_photos():
	var a=g.ext.input.archive
	var s=g.saves
	var stamp="1234567890101"
	var png="user://bakas_"+stamp+".png"
	var img:=Image.create(608,372,false,Image.FORMAT_RGB8)
	img.fill(Color("21314e"))
	check(img.save_png(png)==OK,"city photo")
	var coast:=Image.create(896,330,false,Image.FORMAT_RGB8)
	coast.fill(Color("365732"))
	var id=a.save_shot(coast.save_jpg_to_buffer())
	check(not id.is_empty(),"coast photo")
	var jpg="user://laot_"+id+".jpg"
	var data=s.read_slot(1)
	data.city.photos={"1":stamp}
	data.gabi.eresa.album={"1":id}
	data.gabi.eresa.photos=2
	check(s.commit(data),"progress and photos")
	check(a.unpack(a.path(1)).size()==3,"initial archive")
	var keep=FileAccess.get_sha256(a.path(1))
	write_text(a.path(1),"incomplete")
	a.snapshot(1,data)
	check(FileAccess.get_sha256(a.path(1))==keep,"same save repairs damaged archive")
	a.store(a.path(1),data)
	DirAccess.remove_absolute(png)
	DirAccess.remove_absolute(jpg)
	g.load_progress()
	check(FileAccess.file_exists(png),"recover missing city photograph on load")
	check(FileAccess.file_exists(jpg) and FileAccess.get_sha256(jpg)==id,"recover missing coast photograph on load")
	check(g.coins==357 and s.slot==1,"repair keeps progress")
	write_text(png,"truncated")
	write_text(jpg,"truncated")
	g.load_progress()
	check(FileAccess.get_file_as_bytes(png).size()>32,"restore truncated city evidence")
	check(FileAccess.get_sha256(jpg)==id,"restore truncated coast evidence")
	check(s.read_slot(2).coins==415 and s.read_slot(2).city.photos.is_empty(),"other slot remains separate")
	data.coins=481
	check(s.commit(data),"newer progress using same photos")
	DirAccess.remove_absolute(a.path(1))
	DirAccess.remove_absolute(png)
	DirAccess.remove_absolute(jpg)
	g.load_progress()
	check(g.coins==481 and FileAccess.file_exists(png) and FileAccess.file_exists(jpg),"restore photos from history without rewind")
	var other=data.duplicate(true)
	other.city.photos["1"]="1234567890102"
	check(not a.restore_evidence(other,1) and not FileAccess.file_exists("user://bakas_1234567890102.png"),"never substitute an unrelated photograph")

func test_fallback():
	var s=g.saves
	var a=g.ext.input.archive
	s.slot=2
	var d=s.read_slot(2)
	d.coins=512
	check(s.commit(d),"store newer state")
	var damaged=d.duplicate(true)
	damaged.life.q=999
	check(not s.valid(damaged),"invalid quest counter")
	damaged=d.duplicate(true)
	damaged.life.tool=-1
	check(not s.valid(damaged),"invalid tool index")
	damaged=d.duplicate(true)
	damaged.life.scans=[{}]
	check(not s.valid(damaged),"invalid evidence id")
	damaged=d.duplicate(true)
	damaged.district.x=[]
	check(not s.valid(damaged),"invalid district coordinates")
	write_text(s.path(2),"{")
	check(s.read_slot(2).coins==512,"recover last snapshot")
	write_text(a.path(2),"{")
	check(s.read_slot(2).coins==415,"fall back to previous save")
	DirAccess.remove_absolute(a.path(2))
	DirAccess.remove_absolute(s.path(2)+".bak")
	check(s.read_slot(2).coins==415,"history is still available")
	check(not a.unpack(a.history(2,0)).is_empty(),"valid local history")
	g.close_modal()
	a.panel()
	var buttons=g.modal.find_children("*","Button",true,false)
	check(buttons.size()>=6 and not buttons[5].disabled,"history selectable without current snapshot")
	g.close_modal()
