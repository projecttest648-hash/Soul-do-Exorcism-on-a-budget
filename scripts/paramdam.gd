extends Node2D
const S=Vector2(6.88,3.84)
var paw_path:Array[Vector2]=[]
const Walk=preload("res://scripts/human_walk.gd")
const Frames=preload("res://scripts/walk_frames.gd")
var g
var w
var x
var pet
var crew=[]
var last=Vector2.ZERO
var wait_time=0.
var lapse=0.
var scare=-1
var target
var double
var home=Vector2.ZERO
var age=0.
var stride=0.
var next=0.
const Routes=preload("res://scripts/walk_routes.gd")
var footprint:Vector2
var pet_facing:=Vector2.RIGHT
var plan_after:=0.
var paw_distance:=0.
var prior_clear=false
func setup(game):
	g=game
	w=g.world
	x=g.expansion.x
	name="Paramdam"
	z_index=358
	last=g.pos*S
	wait_time=randf_range(28,55)
	if x.pet!="":add_pet()
func add_pet():
	if is_instance_valid(pet):return
	var dog=x.pet=="dog"
	pet=Sprite2D.new()
	w.add_child(pet)
	footprint=(Routes.DOG if dog else Routes.CAT)*(1.4 if w.is_indoor() else 1.)
	pet.position=g.pos*S
	place_pet(pet.position)
	Walk.pet_pose(pet,dog,pet_facing,8,1.4 if w.is_indoor() else 1.)

func place_pet(feet:Vector2):
	paw_path.clear()
	var point:=Routes.nearest(w,feet,footprint)
	pet.visible=point.is_finite()
	if pet.visible:pet.position=point
	pet.z_index=int(pet.position.y)

# Keep the current route while going around a house. Never jump straight
# to the owner just because the detour put the animal further away.
func follow_pet(feet:Vector2,dt:float):
	plan_after-=dt
	if not pet.visible:
		if plan_after<=0:
			place_pet(feet)
			plan_after=.25
		return
	var before:Vector2=pet.position
	var distance:=before.distance_to(feet)
	if plan_after<=0. and (distance>26. or not paw_path.is_empty()):
		plan_after=.22
		var goal:=Routes.nearest(w,feet,footprint)
		if goal.is_finite():
			var route:=Routes.path(w,before,goal,footprint)
			if not route.is_empty():paw_path.assign(route)
	var budget:=minf(dt,.2)*(100. if distance>62. else 56.)
	# A subpixel remainder can round back to the same Vector2 at high frame rates.
	for j in 12:
		if budget<.001 or paw_path.is_empty():break
		if pet.position.distance_to(feet)<=24. and Routes.clear(w,pet.position,feet,Vector2.ZERO):
			paw_path.clear()
			break
		var pt:Vector2=pet.position.move_toward(paw_path[0],minf(2.,budget))
		if not Routes.clear(w,pet.position,pt,footprint):
			paw_path.clear()
			break
		var moved:float=pet.position.distance_to(pt)
		pet.position=pt
		if pt.is_equal_approx(paw_path[0]):paw_path.pop_front()
		if moved<.0001:break
		budget-=moved
	var delta:Vector2=pet.position-before
	if not delta.is_zero_approx():
		pet_facing=delta
		paw_distance+=delta.length()
	pet.z_index=int(pet.position.y)
	Walk.pet_pose(pet,x.pet=="dog",pet_facing,8 if delta.is_zero_approx() else int(paw_distance/2.5)%8,1.4 if w.is_indoor() else 1.)

func advance(dt):
	age+=dt
	var feet=g.pos*S
	var moved=feet.distance_to(last)
	last=feet
	if is_instance_valid(pet):
		if g.city.road.driving:pet.hide()
		else:follow_pet(feet,dt)
	var cleanup=not w.is_indoor() and w.kind in g.expansion.D.ROUTE and x.cleanup>0 and not w.downpour
	if cleanup:
		if crew.is_empty():
			for i in 2:
				var worker=Walk.new(2+i,w.adult_height())
				w.add_child(worker)
				crew.append(worker)
		for i in crew.size():
			var a=crew[i]
			var p=w.sidewalk(141+i*363+sin(age*.43+i)*23,1,32)
			a.walk(p-a.position)
			a.position=p
			a.z_index=int(p.y)
			a.show()
		if age>=next:
			next=age+.06
			queue_redraw()
	elif prior_clear:
		for a in crew:a.hide()
		queue_redraw()
	prior_clear=cleanup
	if not is_instance_valid(g.time_button):return
	if g.city.road.driving or g.life.match_game.active or not g.time_button.is_night or g.quest_step!=g.Step.DONE or g.mission.locked or g.city.cases.hunting:
		if scare>=0:finish()
		return
	if scare<0:
		wait_time-=dt
		if wait_time<=0:
			start(randi_range(0,4))
		return
	lapse-=dt
	if lapse<=0:finish();return
	if scare==0:
		stride+=moved
		if stride>=16:
			stride=0.
			g.mission.sounds.play("tap",-6,.62+randf()*.08)
	elif scare in [1,2]:
		var phase=1-lapse/5.
		double.modulate.a=.8*sin(phase*PI)
		double.frame=Frames.player_pose(double.texture,1 if scare==2 else 2,age*1.26,true)
		double.position=home+Vector2((phase-.5)*(125 if scare==1 else -91),0)
		double.z_index=int(double.position.y)
	elif scare==4:
		if not target or not is_instance_valid(target.feet):finish();return
		var p=home+Vector2(12*sin(lapse*3),0)
		if w.free_at(p/S):
			target.sprite.walk(p-target.feet.position)
			target.feet.position=p
		target.sprite.modulate=Color(.35,.95,.85,.68+.26*sin(lapse*14))
func start(id):
	if scare>=0:finish()
	scare=id
	lapse=5.
	home=g.pos*S
	if scare==3 and (x.call_day==g.life.state.day or g.city.phone.incoming!=""):scare=0
	if scare==4:
		for a in g.population.people:
			if a.profile>=0 and a.feet.position.distance_to(home)<132:
				target=a
				home=a.feet.position
				a.feet.set_meta("taken101",true)
				break
		if not target:scare=1
	if scare==4:
		lapse=10.
		g.life.toast(g.life.t("[T] Kilalanin ang sinapian","[T] Identify the possessed resident"))
	if scare==1:g.mission.voice.speak("gunita_extra5" if g.life.state.day%2 else "gunita_extra6")
	if scare in [1,2]:
		home-=[Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP][g.facing]*25
		double=Sprite2D.new()
		double.texture=g.avatar.texture
		double.hframes=4
		double.vframes=Frames.rows(double.texture)
		double.scale=Vector2.ONE*w.adult_height()/float(g.player_sprite_height())
		double.offset.y=-32
		double.modulate=Color("9ccacd00" if scare==1 else "070c1600")
		w.add_child(double)
	if scare==3:
		x.call_day=g.life.state.day
		x.answered=false
		g.mission.sounds.play("incoming",-4)
		g.expansion.community.call_page()
	else:
		if scare!=0:g.expansion.scene.effect("whisper",home,-9)
		g.life.fright(5)
func finish():
	if target and is_instance_valid(target.feet):
		target.feet.remove_meta("taken101")
		target.feet.position=home
		target.sprite.modulate=Color.WHITE
	target=null
	if is_instance_valid(double):double.queue_free()
	double=null
	scare=-1
	wait_time=randf_range(58,123)
func _draw():
	if not prior_clear or x.cleanup<=0 or w.downpour:return
	for a in crew:
		var p=a.position
		var end=p+Vector2(10+7*sin(age*6),2)
		draw_line(p+Vector2(2,-20),end,Color("95614b"),2)
		for j in 7:draw_line(end-Vector2(1,3),end+Vector2(j-3,1),Color("dfb56b"),1)
		for j in 5:draw_rect(Rect2(end+Vector2(j*2,-1+sin(age*6+j)*2),Vector2(2,1)),Color("a3c7ce"))
