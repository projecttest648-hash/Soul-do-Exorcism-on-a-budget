extends SceneTree
## Use an empty, isolated APPDATA ending in Soul-do-Isidro-qa.
## Playback of the movement and cashier reports including the original test coordinates.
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
	seed(236)
	await pets()
	await crossing()
	await places()
	await stores()
	print("Tawid QA ",checked," checks / ",bad," failures")
	if bad:quit(1)
	else:g.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)

func pets():
	for kind in ["dog","cat"]:
		g.expansion.x.pet=kind
		await goto("apartment_map",Vector2(161,153))
		var fx=g.world.get_node("Paramdam")
		for rate in [30,40,60,90,120,144]:
			for alley in [false,true]:
				var start:=Vector2(161,153) if alley else Vector2(40,157)
				g.pos=start/S
				fx.place_pet(start)
				fx.plan_after=0.
				var speed:float=34.56*g.life.speed(false,false)*g.ext.pace()
				var step:=Vector2.UP if alley else Vector2(speed/rate,0)
				var safe=true
				for tick in (78 if alley else rate*4):
					g.move_player(step/S)
					var before:Vector2=fx.pet.position
					fx.follow_pet(g.pos*S,1./rate)
					if not Routes.clear(g.world,before,fx.pet.position,fx.footprint):safe=false
				check(safe and fx.pet.visible,[kind,rate,alley,"obstacle"])
				check(fx.pet.position.distance_to(g.pos*S)<29.,[kind,rate,alley,"lost"])
				if alley:check(g.pos.y*S.y>=130. and fx.pet.position.y>=130.,[kind,"fence"])
				else:check(fx.pet.position.x>150.,[kind,rate,"progress"])
			# Small enough that float32 rounding can return the exact same point.
			fx.pet.position=Vector2(161,151.6)
			fx.paw_path.assign([Vector2(161,151)])
			fx.plan_after=1.
			fx.follow_pet(Vector2(161,115),.0000001)
			check(fx.paw_path.size()==1,"subpixel budget")
	g.expansion.x.pet=""

func crossing():
	for id in g.world.D.ROUTE:
		await goto(id,Vector2(344,226))
		var cross=g.world.get_node_or_null("ZebraCrossing")
		if not cross:continue
		cross.rush=true
		cross.traffic_mode=3
		var gap:=INF
		var blocked:=0
		var cases=[0,0,0]
		var steps=[0,0,0]
		for i in 1200:
			cross.step_pedestrian(.1,fposmod(i*.1,cross.PERIOD),true)
			for j in 3:
				var walker=cross.walkers[j]
				if not walker.actor.visible:continue
				var pt:Vector2=walker.actor.position
				if not g.world.free_at(pt/S):blocked+=1
				if walker.phase==cross.Phase.CROSS:steps[j]+=1
				elif walker.phase==cross.Phase.LEAVE:cases[j]+=1
				for k in j:
					var other=cross.walkers[k].actor
					if other.visible:gap=minf(gap,pt.distance_to(other.position))
		check(gap>=14.,[id,"spacing",gap])
		check(blocked==0,[id,"obstacle",blocked])
		check(steps.min()>0 and cases.min()>0 and cross.walkers_through>=8,[id,"progress",steps,cases])
		print("CROSS ",id," gap=",gap," through=",cross.walkers_through)

func places():
	var targets={
		"cemetery":[[104,287],[218,287],[113,247],[505,289],[542,282]],
		"subdi":[[220,172],[545,173],[245,53],[266,216],[420,217],[580,170]],
		"apartment_map":[[161,113],[231,94],[398,126],[403,359]],
		"center7":[[295,173],[299,292],[435,291],[385,289],[127,205],[434,314]],
		"convent":[[283,202],[400,183],[484,222],[216,250],[462,250]],
		"hub":[[239,118],[474,110],[381,326]],"hospital":[],"mall":[],"tower":[],"busport":[],
		"hall":[],"store":[],"hardware":[],"junk":[]}
	for id in targets:
		await goto(id,Vector2(344,329))
		for pt in targets[id]:
			check(not g.world.free_at(Vector2(pt[0],pt[1])/S),[id,pt])
		if id=="convent":
			g.pos=Vector2(400,235)/S
			g.move_player(Vector2(0,-52)/S)
			g.update_sprite(false)
			g.update_world()
			check(g.pos.y*S.y>=214. and g.nearby=="parish_talk",["parish",g.pos*S,g.nearby])
			g.interact()
			check(is_instance_valid(g.modal),"parish conversation")
			if is_instance_valid(g.modal):g.close_modal()
		if id=="subdi":
			for x in [156,516,529]:
				check(g.world.free_at(Vector2(x,175)/S),["open gate",x])
		if id=="apartment_map":
			var play=g.world.get_node("BarangayActivity")
			check(play.children_playing.size()==2,"children")
			var clear=true
			for tick in 200:
				play.clock=tick*.02
				play.update_ball_game()
				for child in play.children_playing:
					if not Routes.fits(g.world,child.position,Vector2(8,4)):clear=false
				if not Routes.fits(g.world,play.play_ball.position,Vector2(4,4)):clear=false
			check(clear,"play area")
		if not g.world.is_indoor():continue
		var host=g.population.people[0]
		var anchor:Vector2=host.feet.position
		var moved:=0.
		var safe=true
		for i in 600:
			g.population.update_people(.1,Vector2(344,330))
			moved=maxf(moved,anchor.distance_to(host.feet.position))
			for who in g.population.people:
				if not g.world.free_at(who.feet.position/S):safe=false
		check(safe,[id,"overlap"])
		check(moved>5.,[id,"stuck",moved])

func stores():
	await goto("mall",Vector2(344,299))
	g.coins=9000
	var total:=0
	for k in 4:
		var floor_name=g.world.Isidro.FLOORS[k]
		for j in 4:
			var id=floor_name+"_"+str(j)
			g.open_interior("mall",Vector2(50,78),id)
			await process_frame
			var x:=90 if id=="mall2_0" else (225 if k==3 else 160)
			var y:=249 if k==3 else 219
			g.move_player(Vector2(0,y-g.pos.y*S.y)/S)
			g.move_player(Vector2(x-g.pos.x*S.x,0)/S)
			check((g.pos*S).distance_to(Vector2(x,y))>1.,[id,"on display"])
			if k<3:check(g.free_at(Vector2(139,251)/S),[id,"floor"])
			else:
				for gap in [187,501]:
					check(Routes.clear(g.world,Vector2(gap,215),Vector2(gap,324),Vector2(6,4)),[id,"aisle"])
			if id=="mall_2":
				for pt in [Vector2(125,255),Vector2(344,305)]:
					g.pos=pt/S
					g.update_sprite(false)
					g.kit.track()
					check(g.kit.glance.yielding_space==(pt.x<150.),["tutorial",pt])
			var count:=0
			for px in [299,320,344,369,388]:
				for py in [200,207,214,222]:
					g.pos=Vector2(px,py)/S
					g.update_world()
					if g.free_at(g.pos) and g.nearby=="mall_service":count+=1
			check(count==20,[id,"prompts",count,g.nearby])
			total+=count
			g.pos=Vector2(344,213)/S
			g.update_world()
			g.city.s.hunger=20.
			g.city.s.thirst=20.
			g.interact()
			check(is_instance_valid(g.modal),[id,"open",g.nearby])
			if not is_instance_valid(g.modal):continue
			var controls=g.modal.find_children("*","Button",true,false)
			var service=null
			for b in controls:
				if b.visible and not b.disabled:
					service=b
					break
			check(service!=null,[id,"action"])
			var cash:int=g.coins
			var menu=g.world.design.Checkout
			if id in menu.GOODS:
				var key=menu.GOODS[id][0]
				var data=menu.offer(g,key)
				var button=g.modal.find_child("Buy_"+key,true,false)
				button.pressed.emit()
				check(g.coins==cash-data[1] and menu.offer(g,key)[2]==data[2]+1,[id,"buy"])
				check(g.kit.chosen==key,[id,"selection"])
				var left:int=g.coins
				g.pos=Vector2(344,299)/S
				menu.buy(g,id,key)
				check(g.coins==left,[id,"out of reach"])
			elif id in menu.MEALS:
				g.modal.find_child("Dine",true,false).pressed.emit()
				check(g.coins==cash-menu.MEALS[id][2] and g.city.s.hunger>20,[id,"eat"])
			elif id=="mall3_0":
				g.modal.find_child("Home0",true,false).pressed.emit()
				check(g.coins==cash-120 and "0" in g.ext.x.gear,[id,"furniture"])
			elif k==1:
				g.modal.find_child("Fit0",true,false).pressed.emit()
				var key=menu.FITTING[j][2]
				var data=g.expansion.x if j==1 else g.ext.x
				check(data[key]==menu.FITTING[j][4][0] and cash==g.coins,[id,"fit"])
			elif id=="mall3_3":
				g.modal.find_child("Note3",true,false).pressed.emit()
			if is_instance_valid(g.modal):g.close_modal()
			g.pos=Vector2(344,338)/S
			g.update_world()
			check(g.nearby=="local_return",[id,"exit"])
	print("SHOP prompts=",total," / 320")
