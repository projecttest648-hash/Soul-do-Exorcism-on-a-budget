extends SceneTree
## Run headless with a fresh APPDATA path ending in Soul-do-Isidro-qa.
## Checks real destinations, interaction menus, all frames and re-entry after a disappearance.

var g
func _initialize():call_deferred("run")
var checks:=0
var failures:=0

func check(ok,why):
	checks+=1
	if not ok:
		failures+=1
		print("FAIL ",why)

func use(p,action):
	g.pos=p/Vector2(6.88,3.84)
	g.update_world()
	check(g.nearby==action,action+" got "+str(g.nearby))
	g.interact()

func choose(idx):
	if not is_instance_valid(g.modal):
		check(false,"missing menu")
		return
	var bs=g.modal.find_children("*","Button",true,false)
	check(bs.size()>idx,"button count")
	if bs.size()>idx:bs[idx].pressed.emit()

func run():
	var profile:=OS.get_environment("APPDATA").replace("\\","/").simplify_path()
	var saves:=OS.get_user_data_dir().replace("\\","/").simplify_path()
	if profile.get_file()!="Soul-do-Isidro-qa" or not saves.begins_with(profile+"/") or not DirAccess.get_files_at(saves).is_empty():
		push_error("Use an empty temporary profile for this test.")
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
	g.modal.finish()
	await create_timer(1.1).timeout
	g.mission.heard=true
	g.show_world(true)
	g.game_minutes=840
	g.sync_time()
	g.set_process(false)
	if is_instance_valid(g.modal):g.close_modal()
	var design=load("res://scripts/isidro.gd")
	# The dedicated interiors replace the flat backdrop. Check the active renderer
	# and its room identity so a missing or doubled layer still fails the test.
	var layout=g.world.Layout
	var interiors={"202":layout.School, "municipio":layout.Offices,
		"terminal":layout.Avenue, "cinema":layout.Avenue, "net":layout.Avenue}
	for base in design.ROOMS:
		g.district.arrive(base,Vector2(344,297))
		await process_frame
		if base in interiors:
			var match_room=false
			for layer in g.world.get_children():
				if layer.get_script()==interiors[base] and layer.room_id==base and layer.is_visible_in_tree():
					match_room=true
					break
			check(g.world.kind==base and g.world.design==null and match_room,base+" interior")
		else:
			check(g.world.design!=null and g.world.design.id==base,base)
		check(g.world.room_bounds.has_point(g.world.exits.exit),base+" exit")
		if is_instance_valid(g.modal):g.close_modal()
	g.district.arrive("mall",Vector2(344,297))
	await process_frame
	for i in 4:
		var floor_name=design.FLOORS[i]
		if i:
			use(Vector2(344,195),"visit_floors")
			choose(i)
			await process_frame
		check(g.world.design.id==floor_name,floor_name)
		for j in 4:
			var shop=floor_name+"_"+str(j)
			use(Vector2([132,255,433,556][j],174),"visit_"+shop)
			await process_frame
			check(g.world.design.id==shop,shop)
			use(Vector2(344,338),"local_return")
			await process_frame
			check(g.world.design.id==floor_name,"back to "+floor_name)
	g.district.arrive("fair",Vector2(344,297))
	await process_frame
	for i in range(1,10):
		use(Vector2(344,278),"visit_rides")
		choose(i)
		await process_frame
		check(g.world.design.id==design.RIDES[i],design.RIDES[i])
		use(Vector2(344,338),"local_return")
		await process_frame
		check(g.world.design.id=="fair","back to fair")
	g.district.arrive("convent",Vector2(344,297))
	await process_frame
	use(Vector2(344,158),"visit_cloister")
	await process_frame
	check(g.world.design.id=="cloister","cloister")
	use(Vector2(344,338),"local_return")
	await process_frame
	check(g.world.design.id=="convent","back to convent")
	for row in [["hospital",555,135,"ward_lift"],["hospital",240,132,"doctor_office"],["hospital",110,132,"triage_er"],["tower",536,132,"lift101"],["tower",148,132,"lift101"]]:
		g.district.arrive(row[0],Vector2(344,297))
		await process_frame
		g.pos=Vector2(row[1],row[2])/Vector2(6.88,3.84)
		g.update_world()
		check(g.nearby==row[3],row[0]+" "+row[3]+" got "+str(g.nearby))
	g.district.arrive("municipio",Vector2(344,297))
	await process_frame
	for door in design.D.DEPARTMENTS:
		g.pos=design.D.DEPARTMENTS[door]/Vector2(6.88,3.84)
		g.update_world()
		check(g.nearby==door,door+" got "+str(g.nearby))
	for role in 6:
		var fx=load("res://scripts/apparition.gd").new()
		fx.variant=role
		g.world.add_child(fx)
		fx.set_process(false)
		check(fx.progress==0. and not fx.mist.figure.visible,"arrival")
		fx._process(.62)
		check(fx.progress>0 and fx.progress<1 and fx.mist.figure.visible,"reveal")
		fx._process(.82)
		check(fx.progress==1,"visible")
		fx.vanish()
		fx._process(.79)
		check(fx.progress>0 and fx.progress<1 and fx.mist.withdrawing,"dissolve")
		fx._process(1.02)
		check(not fx.visible,"vanish")
		fx.show()
		check(fx.progress==0. and not fx.leaving,"next appearance")
		fx.queue_free()
	var ghost=load("res://scripts/himay.gd").new()
	g.world.add_child(ghost)
	for i in 16:
		ghost.configure(i,35.)
		for j in 16:
			ghost.pose(.144*j,.85,false)
			check(Rect2(Vector2.ZERO,ghost.figure.texture.get_size()).encloses(ghost.figure.region_rect),"frame "+str(i)+"/"+str(j))
		ghost.pose(3.,0.,true)
		check(ghost.veil.get_shader_parameter("disperse")==1.,"dust "+str(i))
	print("QA ",checks," checks / ",failures," failures")
	g.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	if failures:quit(1)
