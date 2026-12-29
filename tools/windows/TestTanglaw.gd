extends SceneTree
## Use an empty, isolated APPDATA ending in Soul-do-Isidro-qa.
## Reachability and real rendering of spirits. See tools/windows/README.md.
const Mist=preload("res://scripts/himay.gd")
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
	seed(246)
	await cases()
	await ghosts()
	await process_frame
	await process_frame
	print("Tanglaw QA ",checked," checks / ",bad," failures")
	if bad:
		g.halt_audio()
		await create_timer(.45).timeout
		quit(1)
	else:
		g.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)

func cases():
	# Eddie is a resident, not a district host.
	await goto("hardware",Vector2(344,185))
	g.population.update_people(.1,g.pos*S)
	for y in [174,175,180,185,188]:
		g.pos=Vector2(344,y)/S
		g.update_world()
		check(g.nearby_resident==g.population.people[0],["Eddie",y,g.nearby])
	var eddie=g.population.people[0]
	g.population.react(eddie.feet.position+Vector2(55,0),true)
	g.population.update_people(.12,g.pos*S)
	check(eddie.alarmed and eddie.sprite.startled and eddie.alert.visible,"witness reaction")
	g.population.react(eddie.feet.position+Vector2(160,0),true)
	check(eddie.alarmed,"witness held through edge of range")
	g.population.react(Vector2.ZERO,false)
	check(not eddie.alarmed and not eddie.alert.visible and eddie.sprite.rotation==0.,"witness resumes work")
	if DisplayServer.get_name()!="headless":
		g.update_sprite(false)
		await create_timer(.35).timeout
		for actor in [g.avatar,eddie.sprite]:
			var feet:Vector2=actor.get_parent().global_position
			var shown=await frame(actor)
			actor.hide()
			var hidden=await frame(actor)
			actor.show()
			var body:=Rect2i(Vector2i(feet)-Vector2i(22,68),Vector2i(44,62))
			check(changed(shown,hidden,body)>125,["visible character",actor.name])
	g.quest_step=g.Step.DONE
	g.game_minutes=1260
	g.sync_time()
	var c=g.life.cases
	for n in c.STEPS.size():
		g.life.state.q=n
		await goto(c.dest(),Vector2(344,298))
		var near=path_to(c.point,4)
		g.update_world()
		check(g.free_at(c.point/S) and near<4 and g.nearby=="inspect",[n,near,g.nearby])
		check(g.district.route_point()==c.point,[n,"route"])
		if n in [0,9,10]:
			g.interact()
			check(is_instance_valid(g.modal),["action",n])
			g.close_modal()
			if n==9:
				g.life.state.tool=2
				g.life.use_tool()
				check(g.life.state.gear[2]==1 and 9 in g.life.state.scans,"starter lamp")
				g.close_modal()
	g.life.state.q=11
	g.ext.x.q3=10
	g.city.s.arc=7
	await goto("pier",Vector2(344,298))
	var stop=g.city.cases.trace_point()
	for dx in [-25,0,25]:
		for dy in [-8,4,16]:
			var at=stop+Vector2(dx,dy)
			g.pos=at/S
			g.update_world()
			check(g.free_at(g.pos) and g.nearby=="trail",["pier",at])
	g.city.s.arc=18
	g.expansion.x.case=3
	g.expansion.x.stage=1
	g.game_minutes=1
	g.sync_time()
	await goto("convent",Vector2(344,298))
	var bell=g.expansion.clue_pos
	check(bell.distance_to(g.world.design.portals.cloister)>74.,"separate door and bell radii")
	check(path_to(bell,4)<4.,"walk to bell")
	g.update_world()
	check(g.nearby=="trace90","bell interaction")
	g.pos=Vector2(344,176)/S
	g.update_world()
	check(g.nearby=="visit_cloister","door interaction")
	g.expansion.x.case=10
	g.expansion.x.chapter=10
	g.expansion.x.book=10
	g.vigil.data.episode=10
	var estate=g.vigil.estate
	estate.x.n=9
	estate.x.trial=1
	estate.x.evidence.assign(estate.D.ORDER.slice(0,estate.D.CUTS[10]))
	await goto("eresa_chapel",Vector2(344,278))
	estate.begin_hunt()
	var arena=g.modal
	arena.set_process(false)
	for target in arena.targets:
		check(g.world.wild.walkable(target),["seal",target])
		for dir in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
			check(g.world.wild.walkable(target+dir*8.),["seal approach",target,dir])
	check(not g.world.wild.walkable(Vector2(344,148)),"altar still solid")
	arena.finish(false)
	g.close_modal()

func ghosts():
	await goto("hub",Vector2(320,198))
	g.game_minutes=1290
	g.sync_time()
	var frames={}
	for id in Mist.CENTER.size():
		var tile=Mist.portrait(id)
		var source=tile.atlas.get_image()
		if source.is_compressed():source.decompress()
		var bounds=source.get_region(Rect2i(tile.region)).get_used_rect()
		check(bounds.size.y>15 and bounds.size.x>8,["empty portrait",id])
		check(Mist.region(id,0)!=Mist.region(id,.3),["frames",id])
		frames[tile.region]=true
	check(frames.size()==Mist.CENTER.size(),"distinct portraits")
	for i in 6:
		g.vigil.estate.town.guide(i)
		var card=g.modal.find_children("*","TextureRect",true,false)
		check(card.any(func(p):return p.texture is AtlasTexture and p.texture.region==Mist.portrait(i).region),["guide",i])
		g.close_modal()
	g.vigil.journal(1)
	var faces=g.modal.find_children("*","TextureRect",true,false).filter(func(p):return p.texture is AtlasTexture)
	check(faces.size()==6,"journal portraits")
	g.close_modal()
	# A restored journal may contain discoveries in a different order.
	var seen=g.vigil.data.seen
	seen.assign([7,2,1,5,9,4,8,3,0,6])
	for page in [1,2]:
		g.vigil.journal(1,page)
		var entries=g.modal.find_children("*","TextureRect",true,false).filter(func(p):return p.texture is AtlasTexture)
		check(entries.size()==(6 if page==1 else 4),["journal page",page])
		for j in entries.size():
			var expected=Mist.portrait(Mist.EAST[seen[6*(page-1)+j]])
			check(entries[j].texture.region==expected.region and entries[j].texture.atlas==expected.atlas,["discovery",page,j])
		g.close_modal()
	seen.clear()
	for i in 3:
		g.life.haunt()
		var ghost=g.life.encounter
		check(is_instance_valid(ghost),"haunt")
		if not is_instance_valid(ghost):continue
		ghost.pose(.6,.7,false)
		check(ghost.figure.visible and ghost.figure.texture==Mist.ATLAS,"visible spirit")
		g.life.clear_encounter(true)
		check(g.life.encounter==null,"no reward during fade")
	await create_timer(Mist.FALL+.2).timeout
	check(not g.world.get_children().any(func(child):return child is Mist),"no orphaned spirits")
	if DisplayServer.get_name()=="headless":return
	# Compare rendered gameplay with the same view before the apparition.
	var atm=g.vigil.atmosphere
	for event in [0,2]:
		atm.event=-1
		var before=await frame(atm)
		atm.event=event
		atm.timer=4.
		var after=await frame(atm)
		var zone:=Rect2i(981,107,38,50)
		if event==2:
			var pivot_pos:Vector2=g.actor.position+Vector2(-59+sin(atm.clock)*15,-39)
			zone=Rect2i(Vector2i(pivot_pos)-Vector2i(21,26),Vector2i(42,52))
		check(changed(before,after,zone)>150,["reflection or shadow",event])
	atm.event=-1
	g.expansion.iv.nightmare()
	var trial=g.expansion.iv.field
	trial.set_process(false)
	trial.frozen=0
	await create_timer(.35).timeout
	var prior=await frame(trial)
	var pivot=trial.get_global_transform()*trial.ghost
	trial.ghost+=Vector2(-140,30)
	var later=await frame(trial)
	check(changed(prior,later,Rect2i(Vector2i(pivot)-Vector2i(18,56),Vector2i(36,48)))>60,"nightmare enemy")
	g.close_modal()
	for id in 10:
		g.vigil.data.episode=id
		g.vigil.book.travel(id)
		if id==2:
			g.vigil.data.floor=13
			g.vigil.book.resume_trip()
		await process_frame
		var room=g.vigil.book.room
		room.set_process(false)
		g.vigil.data.stage=2
		room.ticks=1.8
		await create_timer(.35).timeout
		var reveal=await frame(room)
		room.ticks=2.4
		var anim=await frame(room)
		var zone:=Rect2i(Vector2i(room.SPIRIT[id]*2)-Vector2i(25,75),Vector2i(50,70))
		check(room.flags and changed(reveal,anim,zone)>80,["animated reveal",41+id])
		g.close_modal()

func frame(node):
	node.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var result=root.get_texture().get_image()
	# Fullscreen and scaled desktops have a different physical resolution.
	result.resize(1376,768,Image.INTERPOLATE_NEAREST)
	return result

func changed(a:Image,b:Image,rect:Rect2i)->int:
	var area=rect.intersection(Rect2i(Vector2i.ZERO,a.get_size()))
	var count=0
	for y in range(area.position.y,area.end.y):
		for x in range(area.position.x,area.end.x):
			var v=a.get_pixel(x,y)-b.get_pixel(x,y)
			if absf(v.r)+absf(v.g)+absf(v.b)>.16:count+=1
	print("Visible change ",area," pixels ",count)
	return count

func path_to(target, dist):
	var start=(g.pos*S).round()
	var queue=[start]
	var parents={start: start}
	var best=start
	var index=0
	while index<queue.size():
		var p=queue[index]
		index+=1
		if p.distance_to(target)<best.distance_to(target):best=p
		if best.distance_to(target)<dist:break
		for dir in [Vector2.UP,Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN]:
			var z=p+dir*3
			if parents.has(z) or z.x<0 or z.y<0 or z.x>688 or z.y>384:continue
			if g.free_at(z/S):
				queue.append(z)
				parents[z]=p
	var path=[]
	var p=best
	while p!=start:
		path.append(p)
		p=parents[p]
	path.reverse()
	print("ROUTE ",g.world.kind," from ",start," to ",target," reached ",best," dist ",best.distance_to(target)," steps ",path.size())
	for z in path:
		g.move_player(z/S-g.pos)
	return (g.pos*S).distance_to(target)
