extends SceneTree
## Standalone regression run. Use a fresh APPDATA ending in Soul-do-Isidro-qa.
## Traverse real doors and walk the north trails. The grid checks world geometry
## separately from moving characters, who may briefly occupy a doorway.
var g
const S=Vector2(6.88,3.84)
var checked=0
var bad=0
var places=0
var entrances=0
func check(ok,label):
	checked+=1
	if not ok:
		bad+=1
		print("FAIL ",label)
func _initialize():call_deferred("run")
func goto(id,pt):
	if is_instance_valid(g.modal):g.close_modal()
	g.district.arrive(id,pt)
	await process_frame
	g.update_world()
	g.update_sprite(false)
func grid(name):
	var w=g.world
	var feet=g.pos*S
	places+=1
	check(w.free_at(g.pos),[name,"spawn",feet])
	var pts=w.exits.duplicate()
	if w.wild:pts.merge(w.wild.points,true)
	if w.design:pts.merge(w.design.portals,true)
	if w.kind in w.Wild.GATES and not w.wild:
		pts["north"]=Vector2(w.Wild.GATES[w.kind][0],34)
		pts["east path"]=Vector2(450,34)
		pts["south"]=Vector2(w.Wild.GATES[w.kind][1],364)
	if not pts.size():return
	var begin=feet.snapped(Vector2(5,5))
	if not w.free_at(begin/S):begin=feet
	var queue=[begin]
	var found={begin:true}
	var n=0
	while n<queue.size() and pts.size():
		var at=queue[n]
		n+=1
		for key in pts.keys():
			if at.distance_to(pts[key])<=19:
				entrances+=1
				pts.erase(key)
		for delta in [Vector2(-5,0),Vector2(0,5),Vector2(0,-5),Vector2(5,0)]:
			var p=at+delta
			if found.has(p):continue
			found[p]=true
			if w.free_at(p/S):queue.append(p)
	check(pts.is_empty(),[name,feet,"unreachable",pts,n])
	for key in w.npc_positions:
		var npc=w.npc_positions[key]
		if w.design and not w.D.patient(name):check(w.free_at(npc/S),[name,"host",npc])
	if w.home_plan and w.home_plan.family:
		var members=g.indoor_residents.people
		for mode in ["meal","chat","sleep",""]:
			for person in members:person.feet.set_meta("at_home",mode)
			for i in 100:g.indoor_residents.update_people(.15,Vector2(344,335))
			for j in 2:
				var person=members[j]
				var p=person.feet.position
				check(p.is_equal_approx(person.home_goal),[name,mode,"placed",p,person.home_goal])
				check(w.free_at(p/S),[name,mode,"blocked"])
				if mode=="meal":check(person.sprite.sitting>=.99,[name,"seat",j])
	if not name in w.D.ROUTE:
		if is_instance_valid(g.indoor_residents) and w.design:
			g.game_minutes=720
			g.sync_time()
			var intruders={}
			for step in 35:
				g.indoor_residents.update_people(.18,feet)
				for person in g.indoor_residents.people:
					var pos=person.feet.position
					if not w.free_at(pos/S):intruders[person.display_name]=pos
			check(intruders.is_empty(),[name,"indoor",intruders])
		return
	var blocked_path={}
	for x in range(27,662,6):
		for direction in [-1,1]:
			var px=w.sidewalk(x,direction,30)
			if not w.free_at(px/S):blocked_path[direction]=px
	check(blocked_path.is_empty(),[name,"curb",blocked_path])
	for k in range(4):
		var y=w.street_y(344)
		for x in [330,344,358]:
			check(w.free_at(Vector2(x,y-19+13*k)/S),[name,"crossing",x])
	for h in [7,12,16,19]:
		g.game_minutes=h*60
		g.sync_time()
		var blocked={}
		for step in 40:
			g.population.update_people(.19,feet)
			for item in g.population.people:
				var pt=item.feet.position
				if not w.free_at(pt/S):blocked[item.profile]=pt
		check(blocked.is_empty(),[name,h,"residents",blocked])
	if name=="apartment_map":
		for i in 9:
			for k in 101:
				var pt=g.expansion.iv.town.route(i,k*.0043)
				if not w.free_at(pt/S) or w.in_traffic(pt):
					check(false,["commuter",i,k,pt])
					break
				checked+=1
	var ambient=w.get_node("BarangayActivity")
	for k in 125:
		for a in ambient.walkers:
			ambient.update_walker(a,.18)
			check(w.free_at(a.sprite.position/S),[name,"animal",a.sprite.position])
func advance_to(id,dy):
	var old=g.world.kind
	for j in 205:
		g.move_player(Vector2(0,dy)/S)
		if old!=g.world.kind:break
	check(g.world.kind==id,[old,"expected",id,"at",g.pos*S])
	await process_frame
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
	await process_frame
	g.modal.finish()
	await create_timer(1.1).timeout
	g.mission.heard=true
	g.show_world(true)
	g.game_minutes=840
	g.sync_time()
	g.set_process(false)
	await goto("hub",Vector2(324,222))
	for k in [1,2,3,0,-1]:
		g.choose_time()
		var row=g.modal.find_child("WeatherChoices",true,false)
		row.get_child(k+1).pressed.emit()
		await process_frame
		check(g.ext.x.weather==k and (k<0 or g.ext.view.level==k),["weather",k,g.ext.view.level])
		if k==1:
			await goto("apartment_map",Vector2(340,230))
			check(g.ext.view.level==1 and not g.ext.view.roof,["outdoors"])
			for j in 90:g.ext.view._process(.03)
			var saved=g.ext.x.duplicate(true)
			g.ext.restore(saved)
			check(g.ext.x.weather==1,"restore rain selection")
			await goto("hospital",Vector2(344,321))
			check(g.ext.view.roof,"inside rain")
			await goto("hub",Vector2(320,195))
	for street in ["hub","apartment_map"]:
		for x in [g.world.Wild.GATES[street][0],450,210]:
			await goto(street,Vector2(x,156))
			await advance_to("uwakan",-2.6)
			if g.world.kind=="uwakan":
				await advance_to(street,2.6)
				check(absf(g.pos.x*S.x-(x if x==450 else g.world.Wild.GATES[street][0]))<2.,["return",x,g.pos*S])
		await goto(street,Vector2(343,245))
		await advance_to("eresa",2.6)
		if g.world.kind=="eresa":await advance_to(street,-2.6)
	# A pre-redesign save could place the player inside the apartment roof.
	await goto("apartment_map",Vector2(344,52))
	check(g.free_at(g.pos),"old doorstep recovery")
	check(not g.world.free_at(Vector2(344,52)/S),"house now blocks old path")
	g.district.trail_origin="apartment_map"
	await goto("uwakan",Vector2(336,347))
	await advance_to("eresa",-2.6)
	await goto("eresa",Vector2(343,246))
	await advance_to("uwakan",2.6)
	await advance_to("apartment_map",2.6)
	if not "brief" in OS.get_cmdline_user_args():
		var ids=g.world.D.ROUTE+g.world.Wild.IDS+g.world.Isidro.ROOMS+["court","hall","store","hardware","junk"]+g.expansion.community.HOMES.keys()
		for home in g.world.Isidro.Home.HOMES:
			if home not in ids:ids.append(home)
		for entry in g.world.D.ROOMS:
			if not entry in ids:ids.append(entry)
		for id in ids:
			var pt=Vector2(344,206) if id in g.world.D.ROUTE else Vector2(344,329)
			await goto(id,pt)
			check(g.world.kind==id,[id,"went to",g.world.kind])
			grid(id)
			if id=="mall" or id=="fair" or id=="convent":
				var views=["cloister"]
				if id=="mall":
					views=g.world.Isidro.FLOORS.slice(1)
					for floor in g.world.Isidro.FLOORS:
						for j in 4:views.append(floor+"_"+str(j))
				elif id=="fair":views=g.world.Isidro.RIDES.slice(1)
				for view in views:
					g.open_interior(id,Vector2(50,78),view)
					await process_frame
					grid(view)
	print("QA ",checked," checks / ",bad," failures ",places," maps ",entrances," doors")
	g.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	if bad:quit(1)
