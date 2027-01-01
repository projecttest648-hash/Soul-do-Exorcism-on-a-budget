extends SceneTree
## Run with --script tools/windows/TestGawi.gd and a fresh, isolated APPDATA.
## Exercise prompts, movement, gestures, purchases and weather during the first mission.
const UNIT := Vector2(6.88,3.84)
var g
var total:=0
var failed:=0

func _initialize():
	call_deferred("run")

func check(condition,label):
	total+=1
	if not condition:
		failed+=1
		print("FAIL ",g.world.kind," ",label," at ",g.pos*UNIT," prompt=",g.nearby," kind=",g.counter_life.kind)

func enter(id,view=""):
	if is_instance_valid(g.modal):g.close_modal()
	g.district.arrive(id,Vector2(344,298),view)
	await process_frame
	g.update_world()
	check(g.world.kind==id,"arrival")

func prompt_at(x,y):
	var point=Vector2(x,y)
	if not g.free_at(point/UNIT):return "blocked"
	g.pos=point/UNIT
	g.population.update_people(0,point)
	g.update_world()
	return g.counter_life.kind if g.nearby=="use_object" else g.nearby

func frontage(x1,x2,y,key):
	for x in range(x1,x2+1,2):
		check(prompt_at(x,y)==key,[key,x,y])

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
	seed(411)
	await enter("cinema")
	frontage(76,260,191,"ligaya_box")
	frontage(427,613,191,"ligaya_food")
	check(not g.free_at(Vector2(518,144)/UNIT),"attendant")
	check(not g.free_at(Vector2(429,326)/UNIT),"flower pot")
	check(prompt_at(344,177)=="ligaya_up","stairs prompt")
	g.interact()
	await process_frame
	check(g.world.kind=="ligaya_2f" and g.kit.floor_label()=="2F","stairs destination")
	await enter("municipio")
	frontage(440,576,211,"pay")
	g.coins=520
	g.ext.x.water=85
	g.ext.x.electric=610
	g.interact()
	check(is_instance_valid(g.modal),"billing panel")
	var clerk=g.counter_life
	clerk.settle("electric",610)
	clerk.settle("water",84)
	check(g.coins==520 and g.ext.x.electric==610 and g.ext.x.water==85,"insufficient balance or stale bill")
	clerk.settle("water",85)
	clerk.settle("water",85)
	check(g.coins==435 and g.ext.x.water==0 and g.ext.x.electric==610,"single charge")
	g.close_modal()
	await process_frame
	g.load_progress()
	await process_frame
	g.set_process(false)
	check(g.coins==435 and g.ext.x.water==0 and g.ext.x.electric==610,"billing persists")
	await enter("net")
	frontage(65,293,329,"local101")
	check(prompt_at(269,253)=="pc","computer")
	g.interact()
	check(is_instance_valid(g.modal),"open games")
	g.close_modal()
	for row in 2:
		for col in 6:
			var idx=6*row+col
			var pc=g.counter_life
			check(prompt_at(pc.Ave.PC_X[col],167+83*row)=="pc" and pc.slot==idx,["station",idx+1])
			g.interact()
			check(is_instance_valid(g.modal)==(pc.Ave.USERS[idx]==-1),["access",idx+1])
			if is_instance_valid(g.modal):g.close_modal()
	await enter("store")
	g.coins=120
	g.game_minutes=840
	g.sync_time()
	var shop=g.counter_life
	var rolls=g.kit.inventory.extra.get("bread",0)
	var cost=g.life.price("bread")
	check(prompt_at(230,316)=="bread","pandesal")
	g.interact()
	check(is_instance_valid(shop.bill),"product")
	shop.buy_bread()
	shop.buy_bread()
	check(shop.pending_purchase,"defer until checkout closes")
	shop._process(.05)
	check(not shop.pending_purchase and g.gesture.holding_purchase(),"show a single purchase")
	check(g.coins==120-cost and g.kit.inventory.extra.get("bread",0)==rolls+1,"one bread one charge")
	await enter("202")
	prompt_at(266,330)
	g.interact()
	for i in 480:g.counter_life._process(.016)
	check(g.counter_life.seated>7. and g.actor.position*.5==Vector2(246,313),"seat anchor and time")
	prompt_at(266,330)
	g.interact()
	check(g.counter_life.seated==0. and g.actor.position*.5==Vector2(266,330),"leave to aisle")
	for spot in [["rivera",237,170,"ice"],["rivera",238,195,"lamp"],["apartment",450,195,"lamp"],["apartment",450,170,"ice"],["hall",217,200,"fan"],["med_rx",361,142,"air"]]:
		await enter(spot[0])
		var p=prompt_at(spot[1],spot[2])
		check(p==spot[3],spot)
		if p==spot[3]:
			g.interact()
			check(g.counter_life.fx.switches.get(p,false),"switch on")
			g.interact()
			check(not g.counter_life.fx.switches.get(p,false),"switch off")
	await enter("terminal")
	var queue=g.counter_life
	queue.set_process(false)
	g.pos=Vector2(295,244)/UNIT
	for frame in 350:
		queue.step_queue(.05)
		check(not queue.blocks(g.pos*UNIT),"passenger personal space")
	check(queue.departures==[0,1],["independent lanes",queue.departures])
	g.pos=Vector2(344,233)/UNIT
	for frame in 320:queue.step_queue(.05)
	check(queue.departures==[1,2],"both resume")
	await enter("net")
	g.city.s.thirst=62
	check(prompt_at(604,331)=="drink","dispenser")
	g.interact()
	check(g.city.s.thirst==87,"drink")
	g.interact()
	g.interact()
	check(g.city.s.thirst==87,"no sip spam")
	g.counter_life.tick+=1.
	g.interact()
	check(g.city.s.thirst==100,"cap")
	await enter("hall")
	check(prompt_at(148,166)=="cabinet","archive")
	g.interact()
	check(is_instance_valid(g.modal),"read file")
	await enter("202")
	check(prompt_at(246,328)=="sit","free seat")
	g.interact()
	check(prompt_at(246,328)=="stand","stand up prompt")
	g.interact()
	check(g.counter_life.seated==0,"leave seat")
	await enter("terminal")
	var q=g.counter_life
	q.set_process(false)
	check(q.riders.size()==4,"two lines")
	check(prompt_at(344,184)=="district_host","reach ticket counter")
	for tick in 200:
		q.step_queue(.05)
		check(not q.blocks(g.pos*UNIT),"clear center aisle")
		for rider in q.riders:
			if rider.modulate.a>=.3:check(not g.free_at(rider.position/UNIT),"passenger collision")
	check(q.line_clock>9.9,"queue advances")
	for sample in [["floor2","2F"],["202","2F"],["cinema","1F"],["ligaya_2f","2F"],["hospital","1F"],["med_base","B1"],["med_roof","RF"],["mall","4F","mall4_2"]]:
		await enter(sample[0],sample[2] if sample.size()==3 else "")
		var badge=g.kit.small_map.get_node_or_null("Floor")
		check(badge!=null and badge.text==sample[1],["floor",sample])
	for classroom in ["202","203","204","302"]:
		await enter(classroom)
		var life=g.counter_life
		life.set_process(false)
		for seat in life.guides:
			if seat[0]!="sit":continue
			var found=false
			for dy in [17,13,21,8]:
				for dx in [0,12,-12,20,-20]:
					var at=Vector2(seat[1],seat[2])
					if prompt_at(at.x+dx,at.y+dy)!="sit" or life.seat_at!=at:continue
					found=true
					g.interact()
					life._process(.35)
					check(g.facing==3 and life.seated>0. and g.actor.position*.5==at,["seated",at])
					life.stand()
					check(life.seated==0 and g.actor.position==(g.pos*UNIT*2.).round(),["stand",at])
					break
				if found:break
			check(found,["access",seat])
	await enter("net")
	var net=g.counter_life
	var fx=net.fx
	net.set_process(false)
	for spot in [1,4,8,11]:
		check(prompt_at(net.Ave.PC_X[spot%6],167+83*floori(spot/6.))=="pc","pick pc")
		g.interact()
		check(not g.actor.visible and is_instance_valid(g.modal) and fx.session==spot,"one seated Dan")
		check(fx.rows.all(func(row):return row.terminal_shirt==g.gesture.shirt_color()),"match player sleeves")
		g.close_modal()
		fx._process(.04)
		check(g.actor.visible and fx.session==-1,"leave pc")
	fx.start_omen()
	for i in 39:fx.advance(.05)
	check(fx.rows.size()==2 and fx.rows.all(func(d):return d.shadow_frame>.99 and d.fallen),"surge in both rows")
	for i in 48:fx.advance(.05)
	check(fx.scare<0. and fx.rows.all(func(d):return d.shadow_frame==0. and d.fallen),"PC lights recover")
	await enter("terminal")
	var bus=g.counter_life.fx
	g.counter_life.set_process(false)
	bus.start_omen()
	for i in 39:bus.advance(.05)
	check(bus.gear.hitchhiker>.95,"jeep window")
	for i in 40:bus.advance(.05)
	check(bus.gear.hitchhiker==0. and bus.scare<0.,"jeep departure")
	await enter("hub")
	var v=g.ext.view
	v.set_process(false)
	for intensity in [1,2,3]:
		g.set_weather(intensity)
		v.update_layer(1.5)
		check(v.cloud>.38 and v.drops==0.,"clouds before rain")
		for i in 51:v.update_layer(.1)
		check(v.drops==float(intensity) and v.cloud==1.,"rain")
		check(v.showers.any(func(s):return s[4]==2) and v.showers.any(func(s):return s[4]==1),"roof and street")
		g.set_weather(0)
		v.update_layer(.5)
		check(v.cloud<1. and v.sunbreak>.0 and v.drops>0.,"clearing before final drop")
		for i in 51:v.update_layer(.1)
		check(v.cloud==0. and v.drops==0. and v.sunbreak==0.,"clear")
	await enter("202")
	check(g.ext.view.catchments.is_empty() and g.ext.view.showers.is_empty(),"no indoor rain")
	g.city.hotkey(KEY_Y)
	check(is_instance_valid(g.modal) and g.modal.has_node("Handset"),"Y phone home")
	g.city.phone.inbox()
	check(g.modal.has_node("Handset") and g.modal.get_meta("reading_phone",false),"messages")
	g.city.phone.conversation("Bea")
	check(g.modal.has_node("Handset") and g.modal.get_meta("on_call",false),"call")
	g.close_modal()
	# Purchases use the same visible handoff after closing the store screen.
	# A rejected trade, sale or utility payment must not generate a bag.
	g.game_minutes=840
	g.sync_time()
	g.coins=850
	await enter("palengke")
	g.pos=g.world.exits.fruit/UNIT
	g.update_world()
	var market=g.expansion.market
	market.shop("fruit")
	var wallet=g.coins
	g.coins=0
	market.trade("fruit",0,true)
	check(not g.counter_life.pending_purchase,"rejected checkout")
	g.coins=wallet
	market.trade("fruit",0,true)
	check(g.coins<wallet and g.counter_life.pending_purchase,"fruit payment")
	g.counter_life._process(.05)
	check(g.counter_life.pending_purchase,"wait for shop to close")
	g.close_modal()
	g.counter_life._process(.05)
	check(g.gesture.holding_purchase(),"fruit handoff")
	market.trade("fruit",0,false)
	check(not g.gesture.holding_purchase() and not g.counter_life.pending_purchase,"selling")
	await enter("botika")
	g.life.open("shop")
	g.life.buy_remedy("wrap")
	check(g.counter_life.pending_purchase,"pharmacy payment")
	g.close_modal()
	g.counter_life._process(.05)
	check(g.gesture.holding_purchase(),"pharmacy handoff")
	await enter("mall","mall_2")
	prompt_at(344,208)
	g.interact()
	g.world.Isidro.Checkout.buy(g,"mall_2","bakery0")
	check(g.counter_life.pending_purchase,"mall payment")
	g.close_modal()
	g.counter_life._process(.05)
	check(g.gesture.holding_purchase(),"mall handoff")
	await enter("202")
	var grip=load("res://scripts/kumpas.gd")
	var max_upper=0.
	var max_lower=0.
	var max_span=0.
	var paths=0
	for side in [-1,1]:
		var root_pt=Vector2(9*side,-26)
		for radius in [0.,.2,4.,9.,12.3,16.,25.,72.]:
			for angle in 180:
				var target=root_pt+Vector2.from_angle(TAU*float(angle)/180.)*radius
				var a=grip.solve(root_pt,target,Vector2(side,1.))
				max_upper=maxf(max_upper,a[0].distance_to(a[1]))
				max_lower=maxf(max_lower,a[1].distance_to(a[2]))
				max_span=maxf(max_span,a[0].distance_to(a[2]))
				paths+=1
	check(max_upper<=grip.UPPER+.0001,"upper arm")
	check(max_lower<=grip.LOWER+.0001,"forearm")
	check(max_span<=grip.UPPER+grip.LOWER,"no stretching")
	print("Reach sweep ",paths," targets; max distances ",max_upper," / ",max_lower," / ",max_span)
	for skin in load("res://scripts/resident_palette.gd").SKIN:
		var tex=grip.paint(Color(skin))
		check(tex and tex.get_height()==32 and tex.get_width()==grip.PALMS.size()*16,"hand sheet")
	for key in grip.PALMS:
		var pose=grip.PALMS[key]
		check(pose.size()<=14 and pose.all(func(row):return row.length()<=14),key)
	for code in ["pay","sip","talk","camera","clue","eat","radio","cell","lamp"]:
		g.gesture.coast=0.
		g.gesture.perform(code)
		for i in 3:g.gesture._process(.056)
		check(g.gesture.acting and g.avatar.self_modulate.a==0.,["base arm hidden",code])
		for i in 38:g.gesture._process(.056)
		check(not g.gesture.acting and g.avatar.self_modulate.a==1.,["body restored",code])
	g.counter_life.purchase()
	for i in 128:
		g.counter_life.tick=g.counter_life.paid_at+(i+1)*.05
		g.gesture._process(.05)
		check(g.gesture.acting==(i<119),["bag continuity",i])
	g.counter_life.purchase()
	g.gesture.perform("pay")
	g.gesture._process(.05)
	check(not g.gesture.holding_purchase(),"no bag on a gesture with no sale")
	print("Gawi QA ",total," checks / ",failed," failures")
	if failed:quit(1)
	else:g.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
