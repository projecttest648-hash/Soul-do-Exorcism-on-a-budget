extends SceneTree
## Standalone regression run. Use a fresh APPDATA ending in Soul-do-Isidro-qa.
## Exercise live collision, contact points, sprite geometry and movement at
## different update rates. Run with --headless --script tools/windows/TestGalaw.gd.
var g
const S=Vector2(6.88,3.84)
var checked=0
var bad=0
const Routes=preload("res://scripts/walk_routes.gd")
const Walk=preload("res://scripts/human_walk.gd")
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
func check_player_frames():
	# The player API must work without a newly reloaded resident Sprite2D.
	var frames=preload("res://scripts/walk_frames.gd")
	var palette=preload("res://scripts/resident_palette.gd")
	check(g.HumanWalk==frames,"player uses independent frame math")
	check(palette.SHIRTS.size()==36 and palette.SKIN.size()==36,"rain palette")
	for role in g.ROLES:
		for duty in [false,true]:
			var sheet=g.player_sheet(role,duty)
			var expanded=role=="Raketero"
			check(frames.rows(sheet)==(24 if expanded else 4),[role,duty,"rows"])
			check(frames.has_stride(sheet)==expanded,[role,duty,"stride"])
			for row in 4:
				check(frames.player_pose(sheet,row,0.,false)==row*4+1,[role,row,"idle"])
				var elapsed=0.
				for step in 8:
					var col=frames.player_pose(sheet,row,elapsed,true)
					var expected=row*4+(step >> 1)
					if expanded:expected+=16 if step%2==0 else 32
					check(col==expected and frames.walk_step(elapsed)==step,[role,duty,row,step,col])
					check(Walk.player_pose(sheet,row,elapsed,true)==col,[role,row,step,"old caller"])
					elapsed+=frames.FRAME_SECONDS*.5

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
	check_player_frames()
	check(Walk.ART.get_size().y==36*64,"missing people")
	for id in 36:
		var actor=Walk.new(1,56)
		actor.set_identity(id)
		var frames={}
		actor.travel_time=Walk.FRAME_SECONDS*.25
		for direction in [Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP]:
			for i in 8:
				actor.walk(direction*Walk.FRAME_SECONDS*Walk.SPEED*.5)
				frames[actor.texture.region.position]=true
		check(frames.size()==32,["walk",id,frames.size()])
		actor.face(Vector2.DOWN)
		frames.clear()
		for tick in 110:
			actor.rest(.05,true)
			frames[actor.texture.region.position]=true
		check(frames.size()>=3,["speech",id])
		actor.free()
	for id in ["hall","hardware"]:
		var point:=Vector2(344,201 if id=="hall" else 188)
		await goto(id,point)
		g.pos=point/S
		g.population.update_people(.1,point)
		g.update_world()
		var clerk=g.population.people[0]
		check(g.nearby_resident==clerk,[id,"contact",g.nearby])
		check(clerk.sprite.identity==(0 if id=="hall" else 2),[id,"face"])
		if id=="hardware":
			for p in [Vector2(344,163),Vector2(114,207),Vector2(550,209),Vector2(151,289),Vector2(568,281)]:
				check(not g.world.free_at(p/S),["display",p])
			g.move_player(Vector2(0,-68)/S)
			check(g.pos.y*S.y>=174.,"walked through counter")
			for tick in 240:
				g.population.update_people(.10,Vector2(344,331))
				for actor in g.population.people:
					var p=actor.feet.position
					if actor==clerk:check(p.y<149.,["clerk",p])
					else:check(p.y>=189. and Routes.fits(g.world,p,Routes.PERSON),["visitor",p])
	for kind in ["dog","cat"]:
		g.expansion.x.pet=kind
		await goto("apartment_map",Vector2(161,153))
		var fx=g.world.get_node("Paramdam")
		var start=Vector2(179,82)
		var dest=Vector2(179,155)
		check(not Routes.clear(g.world,start,dest,fx.footprint),["fence",kind])
		for hz in [30,40,60,90,120,144]:
			fx.pet.position=start
			fx.paw_path.clear()
			fx.plan_after=0.
			var safe=true
			var max_step=0.
			for tick in hz*5:
				var old=fx.pet.position
				fx.follow_pet(dest,1./hz)
				max_step=maxf(max_step,old.distance_to(fx.pet.position))
				if not Routes.clear(g.world,old,fx.pet.position,fx.footprint):safe=false
			check(safe,[kind,hz,"clip"])
			check(max_step<100./hz+.01,[kind,hz,"teleport",max_step])
			check(fx.pet.position.distance_to(dest)<27.,[kind,hz,"stranded",fx.pet.position])
	g.expansion.x.pet=""
	for id in ["hub","apartment_map","court","junk","bayan","palengke","campus"]:
		await goto(id,Vector2(344,330))
		var scene=g.world.get_node("BarangayActivity")
		check(scene.walkers.size()==(2 if id in ["hub","apartment_map"] else 1),["walkers",id])
		for a in scene.walkers:
			var distance=0.
			var safe=true
			for i in 500:
				g.world.downpour=i>=240 and i<360
				var old=a.sprite.position
				scene.update_walker(a,.05)
				distance+=old.distance_to(a.sprite.position)
				if not Routes.clear(g.world,old,a.sprite.position,a.pad):safe=false
			check(safe and distance>30.,["trail",id,a.kind,distance])
	for id in g.world.Isidro.Home.FAMILY:
		await goto(id,Vector2(344,330))
		var plan=g.world.home_plan
		var count=0
		check(g.population.people.size()==2,[id,"family"])
		var passable=true
		var family_index=g.world.Isidro.Home.FAMILY.find(id)
		check(g.population.people[1].sprite.identity==Walk.FAMILY[family_index],[id,"relative"])
		for mode in ["meal","sleep","chat","idle"]:
			for who in g.population.people:who.feet.set_meta("at_home",mode)
			for i in 900:
				g.population.update_people(1./50.,Vector2(344,330))
				for who in g.population.people:
					if not Routes.fits(g.world,who.feet.position,Routes.PERSON):count+=1
			for who in g.population.people:
				var first=who==g.population.people[0]
				var target={"meal":plan.stool(first),"sleep":plan.mat_position(first),"chat":Vector2(322 if first else 367,177),"idle":Vector2(290 if first else 399,177)}[mode]
				if who.feet.position.distance_to(target)>2.:
					passable=false
					print([id,mode,who.display_name,who.feet.position,target,who.home_path])
		check(count==0 and passable,[id,"family routines",count])
	print("Galaw QA ",checked," checks / ",bad," failures")
	if bad:quit(1)
	else:g.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
