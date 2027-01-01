extends SceneTree
## Run with --script tools/windows/TestGawi.gd and a fresh, isolated APPDATA.
## Exercise the real proximity prompts and interactions during the first mission.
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
	check(prompt_at(419,253)=="pc","computer")
	g.interact()
	check(is_instance_valid(g.modal),"open games")
	g.close_modal()
	g.city.s.thirst=62
	check(prompt_at(604,331)=="drink","dispenser")
	g.interact()
	check(g.city.s.thirst==87,"drink")
	g.interact()
	g.interact()
	check(g.city.s.thirst==100,"hydration cap")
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
	print("Gawi QA ",total," checks / ",failed," failures")
	if failed:quit(1)
	else:g.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
