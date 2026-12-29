extends SceneTree
## Use an empty, isolated APPDATA ending in Soul-do-Isidro-qa.
## Mall, garage and fair regressions. Requires a disposable save slot.
var g
const S=Vector2(6.88,3.84)
var checked=0
var bad=0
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
	seed(240)
	await rooms()
	await doors()
	await mall()
	await goods()
	print("Daan QA ",checked," checks / ",bad," failures")
	if bad:quit(1)
	else:g.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)

func rooms():


	var views=[]
	for f in g.world.Isidro.FLOORS:
		views.append(["mall",f])
		for j in 4:views.append(["mall",f+"_"+str(j)])
	for f in g.world.Isidro.RIDES:views.append(["fair",f])
	views.append(["convent","cloister"])
	views.append(["convent","convent"])
	views.append(["center7","center7"])
	for target in views:
		if is_instance_valid(g.modal):g.close_modal()
		var key=target[0]
		var id=target[1]
		g.open_interior(key,Vector2(50,78),"" if id==key else id)
		await process_frame
		if id.begins_with("mall") and "_" in id:
			g.pos=Vector2(344,208)/S
			g.update_world()
		var before=g.world.design.id
		var here=g.pos*S
		var vendor=g.nearby
		var cash=g.coins
		if id=="mall_2":
			g.interact()
			g.modal.find_child("Buy_bakery0",true,false).pressed.emit()
			g.close_modal()
		g.save_progress(true)
		await process_frame
		g.load_progress()
		await process_frame
		g.update_world()
		var after=g.world.design.id if g.world.design else g.world.kind
		check(after==id and before==id,[id,"view restored",after])
		check(g.free_at(g.pos) and here.distance_to(g.pos*S)<.1,[id,"feet"])
		check(vendor==g.nearby,[id,"prompt restored"])
		if id=="mall_2":check(cash>g.coins and g.expansion.x.purchases.bakery0==1,"one persisted sale")

	for invalid in ["mall9","mall3_5","../mall2","cloister","tiangge",null,12]:
		g.district.restore({"zone":"mall","view":invalid})
		await process_frame
		check(g.world.design.id=="mall","invalid subroom")
	g.district.restore({"zone":"garage90","x":50.0,"y":78.0})
	await process_frame
	check(g.free_at(g.pos) and (g.pos*S).distance_to(g.world.Isidro.GARAGE_ENTRY)<.1,"old save on car")

func doors():
	g.life.state.q=11
	g.ext.x.q3=10
	g.city.s.arc=18
	g.quest_step=g.Step.DONE
	g.game_minutes=30
	g.sync_time()
	for key in ["garage90","fair"]:
		var parent=g.world.D.PORTS[key]
		g.expansion.x.case=g.world.D.PORTS.keys().find(key)
		g.expansion.x.stage=1
		var door=g.world.D.DOORS[parent][key]
		await goto(parent,door)
		var near=false
		for off in [Vector2(0,10),Vector2(0,-10),Vector2(0,18),Vector2(0,-18),Vector2(10,0),Vector2(-10,0),Vector2(0,25),Vector2(0,-25),Vector2.ZERO]:
			if not g.free_at((door+off)/S):continue
			g.pos=(door+off)/S
			g.update_world()
			if g.nearby==key:
				near=true
				break
		if not near:
			check(false,[key,"entry"])
			continue
		g.interact()
		await process_frame
		g.update_world()
		var anchor=g.pos
		var valid=g.free_at(anchor)
		var directions=0
		for vec in [Vector2.UP,Vector2.DOWN,Vector2.RIGHT,Vector2.LEFT,Vector2(1,1),Vector2(-1,1),Vector2(-1,-1),Vector2(1,-1)]:
			g.pos=anchor
			for i in 40:g.move_player(vec/S)
			if g.pos.distance_to(anchor)>.2:directions+=1
		g.pos=anchor
		g.update_world()
		check(valid and directions==8,[key,"spawn",directions])
		check(g.world.kind==key,[key,"entered"])
		if key=="garage90":
			for y in [153,286]:
				for x in [111,229,347,464,532,600]:check(not g.free_at(Vector2(x,y)/S),[key,x,y])
			g.move_player(Vector2(0,-99)/S)
			g.move_player(Vector2(-14,0)/S)
		else:
			g.move_player(Vector2(61,0)/S)
			g.move_player(Vector2(0,-34)/S)
		g.update_world()
		check((g.pos*S).distance_to(g.expansion.clue_pos)<1.,[key,"walked to clue",g.pos*S])
		check(g.nearby=="trace90" and g.district.route_point()==g.expansion.clue_pos,[key,"prompt",g.nearby])
		g.city.cases.scan()
		check(is_instance_valid(g.modal),[key,"inspect"])
		if is_instance_valid(g.modal):g.close_modal()

	for pair in [["fair","ponies"],["convent","cloister"]]:
		g.expansion.x.case=g.world.D.PORTS.keys().find(pair[0])
		g.open_interior(pair[0],Vector2(50,78),pair[1])
		await process_frame
		check(not g.expansion.at_case() and g.district.route_point()==g.world.exits.exit,[pair,"exit"])

func mall():
	g.city.s.arc=1
	g.city.s.clue=false
	g.expansion.x.case=0
	var c=g.city.cases
	for hour in [14,21]:
		g.game_minutes=hour*60
		g.sync_time()
		var total=0
		for level in g.world.Isidro.FLOORS:
			for j in 4:
				var id=level+"_"+str(j)
				g.open_interior("mall",Vector2(50,78),id)
				await process_frame
				check(not c.at_stop() and g.district.route_point()==g.world.exits.exit,[id,"shop exit"])
				for px in [299,320,344,369,388]:
					for py in [200,207,214,222]:
						g.pos=Vector2(px,py)/S
						g.update_world()
						check(g.nearby=="mall_service",[id,px,py,g.nearby])
						if g.nearby=="mall_service":total+=1
				g.pos=Vector2(344,208)/S
				g.update_world()
				c.scan()
				c.start_hunt(true)
				check(not c.hunting and not is_instance_valid(c.spirit),[id,"no hunt at till"])
				g.interact()
				check(is_instance_valid(g.modal),[id,"service"])
				if is_instance_valid(g.modal):g.close_modal()
			g.open_interior("mall",Vector2(50,78),level)
			await process_frame
			if level!="mall":
				check(not c.at_stop() and g.district.route_point()==Vector2(344,195),[level,"return to 1F"])
		print("Q005 hour=",hour," cashier ",total," / 320")
	g.open_interior("mall",Vector2(50,78))
	await process_frame
	g.pos=Vector2(344,195)/S
	g.update_world()
	check(g.nearby=="visit_floors",["stairs",g.nearby])
	g.pos=Vector2(344,266)/S
	g.update_world()
	check(c.at_stop() and g.district.route_point()==g.pos*S,["1F trace",g.district.route_point()])
	c.scan()
	check(c.hunting,"night hunt")
	if c.hunting:
		check(g.free_at(c.spirit.position/S) and g.free_at(c.refuge.position/S),"clear hunt")
		for pt in [c.spirit.position,c.refuge.position]:
			for person in g.world.design.cast.actors:check(pt.distance_to(person.position)>32.,"staff clearance")
		var turn=Vector2(g.pos.x,c.refuge.position.y/S.y)
		g.move_player(turn-g.pos)
		g.move_player(c.refuge.position/S-g.pos)
		c.hide_or_escape()
		check(c.hidden,"walk to refuge and hide")
		c.finish(true)
		check(g.city.s.clue,"clue restored after hiding")
	if is_instance_valid(g.modal):g.close_modal()

func goods():
	g.coins=20000
	var menu=g.world.Isidro.Checkout
	var stock={}
	for id in menu.GOODS:
		g.open_interior("mall",Vector2(50,78),id)
		await process_frame
		g.pos=Vector2(344,208)/S
		g.update_world()
		g.interact()
		var group=2 if id=="mall_0" else (3 if id in ["mall_1","mall3_1"] else 1)
		var expected=g.kit.category_labels()[group]
		var shown=false
		for l in g.modal.find_children("*","Label",true,false):
			if expected in l.text:shown=true
		check(shown,[id,"category notice",expected])
		for key in menu.GOODS[id]:
			var before=menu.offer(g,key)
			var cash=g.coins
			g.modal.find_child("Buy_"+key,true,false).pressed.emit()
			g.kit.refresh()
			check(g.kit.belong(key)==group and g.kit.category==group,[key,"tab"])
			check(g.coins==cash-before[1] and g.kit.quantity(key)==before[2]+1,[key,"paid"])
			stock[key]=before[2]+1
		g.close_modal()
		g.kit.show_bag()
		check(g.kit.chosen==menu.GOODS[id].back(),[id,"bag focus",g.kit.chosen])
		g.close_modal()
	g.save_progress(true)
	g.load_progress()
	await process_frame
	g.kit.refresh()
	for key in stock:check(g.kit.quantity(key)==stock[key],[key,"persisted"])
	g.expansion.x.purchases.rice0=15
	menu.open(g,"mall4_2")
	var wallet=g.coins
	check(g.modal.find_child("Buy_tea",true,false).disabled,"full bag")
	menu.buy(g,"mall4_2","tea")
	check(wallet==g.coins and g.kit.quantity("tea")==stock.tea,"no charge for rejected sale")
	g.close_modal()
