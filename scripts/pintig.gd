extends Node2D
const Grip=preload("res://scripts/kumpas.gd")
const Hall=preload("res://scripts/hall_interior.gd")
const Detail=preload("res://scripts/room_details.gd")
const Ave=preload("res://scripts/avenida_interior.gd")
const UNIT=Vector2(6.88,3.84)
const NAMES={
 "ice":["Buksan ang ref","Isara ang ref","Open fridge","Close fridge"],
 "fan":["Patayin ang bentilador","Buksan ang bentilador","Turn fan off","Turn fan on"],
 "air":["Patayin ang aircon","Buksan ang aircon","Turn AC off","Turn AC on"],
 "lamp":["Patayin ang ilaw","Buksan ang ilaw","Lights off","Lights on"]
}
var g
var id
var q
var fridge=-1.
var open_amt=0.
var archive=0.
var drawer=0.
var dim=0.
var switches={}
var prev=Vector2.INF
var feet=[]
var left=false
var scare=-1.
var omen=0.
var wait=0.
var haunt=false
var rows=[]
var vent
var rotor
var gear
var mirror=1
var frame_delta=0.
var foot_layer
var foot_clock=0.
func prepare(counter):
	q=counter
	g=counter.g
	id=q.id
	z_index=147
	foot_layer=Node2D.new()
	foot_layer.z_index=2
	g.world.add_child(foot_layer)
	foot_layer.draw.connect(marks)
	if g.world.home_plan:
		mirror=-1 if g.world.home_plan.mirrored else 1
		fridge=g.world.home_plan.point(Vector2(470,146)).x
		q.guides.append(["ice",fridge-3*mirror,150])
		q.guides.append(["lamp",238 if mirror==-1 else 450,187])
	if id=="hall":q.guides.append(["fan",198,186])
	if id=="med_rx":q.guides.append(["air",362,129])
	if id in ["hall","net","med_rx"]:
		for actor in g.world.get_children():
			if actor is Ave and actor.row_index>=0:rows.append(actor)
			if actor is Hall and actor.part=="live_flag":rotor=actor
			if actor is Detail:vent=actor
	if id=="terminal":gear=g.world.get_node_or_null("EastPortal/EastBay/RunningGear")
	if id in ["net","terminal"]:
		haunt=randf()<.18
		wait=randf_range(5.,15.)
func handles(k):
	return NAMES.has(k)
func focus(k,default_at):
	match k:
		"air":return Vector2(370,82)
		"lamp":return Vector2(254 if mirror==-1 else 434,168)
		"fan":return Vector2(198,134)
		"ice":return Vector2(fridge,90)
	return default_at
func label(k):
	var i=int(switches.get(k,false))
	return g.life.t(NAMES[k][i],NAMES[k][i+2])
func toggle(k):
	switches[k]=not switches.get(k,false)
	if k=="fan" and is_instance_valid(rotor):rotor.stopped=switches[k]
	if k=="air" and is_instance_valid(vent):
		vent.cool=not switches[k]
		vent.queue_redraw()
	if k=="archive":
		drawer=1.
		queue_redraw()
		return
	g.facing=1 if k=="ice" and g.pos.x*UNIT.x>fridge+10. else 2 if k=="ice" and g.pos.x*UNIT.x<fridge-10. else 3
	g.update_sprite(false)
	g.gesture.perform("talk")
	g.world.place_names.use_object=label(k)
	queue_redraw()
var surge_age=-1.
var turned=false
var session=-1
func look_at_monitor():
	if g.gesture.coast>0. or session>=0:return
	var to=Vector2(506,89)-g.pos*UNIT
	g.facing=g.HumanWalk.direction_row(to)
	g.update_sprite(false)
	g.gesture.flinch(-signf(to.x))
func play_at(index):
	session=index
	g.actor.hide()
	for desk in rows:
		desk.terminal_sprite=g.avatar.texture
		desk.terminal_skin=g.gesture.skin_tone()
		desk.terminal_shirt=g.gesture.shirt_color()
		desk.station_session=index
		desk.queue_redraw()
func _process(dt):
	if id!="net" or not is_instance_valid(g) or g.world!=get_parent():return
	if session>=0 and is_instance_valid(g.modal) and (scare>=0. or (haunt and session!=4)):
		haunting(dt)
	if session>=0 and not is_instance_valid(g.modal):
		g.actor.show()
		session=-1
		for desk in rows:
			desk.station_session=-1
			desk.terminal_sprite=null
			desk.queue_redraw()
	for desk in rows:
		desk.strokes+=dt
		if int(desk.strokes*12)!=int((desk.strokes-dt)*12):desk.queue_redraw()
func start_omen():
	if id not in ["net","terminal"] or scare>=0.:return
	turned=false
	scare=0.
	haunt=false
	g.audio.hush=1.35
func haunting(dt):
	if haunt and g.quest_step>g.Step.HALL and g.time_button.is_night:
		wait-=dt
		if wait<=0. and (id=="net" or q.clocks[1]<4.):start_omen()
	if scare<0.:return
	scare+=dt
	omen=smoothstep(1.12,1.66,scare)*(1.-smoothstep(2.65,3.36,scare))
	if is_instance_valid(gear):
		var rider=q.riders[1]
		if rider.visible and omen>.12:
			rider.startled=true
			rider.face(Vector2.RIGHT)
			rider.rest(dt,true)
			rider.rotation=-.075*omen
		else:
			rider.startled=false
			rider.rotation=0.
		gear.haunting_age=scare
		gear.hitchhiker=omen
		gear.queue_redraw()
	if id=="net":
		surge_age=scare
		omen=smoothstep(1.07,1.83,scare)*(1.-smoothstep(2.9,3.67,scare))
		if scare>=1.35 and not turned:
			turned=true
			look_at_monitor()
		for desk in rows:
			desk.shadow_frame=omen
			desk.surge_age=scare
			if scare>1.65:desk.fallen=true
			desk.queue_redraw()
		q.queue_redraw()
	if is_instance_valid(g.indoor_residents):
		g.indoor_residents.react(Vector2(506,89) if id=="net" else Vector2(496,216),omen>.01,id=="net")
	if scare>(3.88 if id=="net" else 3.55):scare=-1.
func advance(dt):
	frame_delta+=dt
	if id=="store":store_flow(dt)
	if haunt or scare>=0.:haunting(dt)
	var pt=g.pos*UNIT
	if switches.get("ice",false) and pt.distance_to(Vector2(fridge,156))>52.:switches.ice=false
	open_amt=move_toward(open_amt,float(switches.get("ice",false)),dt*3.5)
	if id=="hall" and drawer>0.:drawer=maxf(0.,drawer-dt*.75)
	if frame_delta<.083:return
	var age=frame_delta
	frame_delta=0.
	if g.get_meta("road_moisture",0.)>.5 and not g.world.is_indoor():g.set_meta("wet_foot",15.)
	if g.get_meta("wet_foot",0.)>0.:
		g.set_meta("wet_foot",maxf(0.,g.get_meta("wet_foot",0.)-age))
		if prev.is_finite() and prev.distance_to(pt)>11.:
			var d=(pt-prev).normalized()
			feet.append([pt-d*8.+d.orthogonal()*(3. if left else -3.),2.6,d.angle()])
			left=not left
			prev=pt
		if not prev.is_finite():prev=pt
	if not feet.is_empty():
		for f in feet:f[1]-=age
		while not feet.is_empty() and (feet.size()>12 or feet[0][1]<=0.):feet.pop_front()
		foot_layer.queue_redraw()
	if fridge>0 or id=="hall" or id=="med_rx":
		dim=move_toward(dim,float(switches.get("lamp",false)),age*2.6)
		q.queue_redraw()
		queue_redraw()
func marks():
	for f in feet:
		draw_print(f)
	foot_layer.draw_set_transform(Vector2.ZERO)
func draw_print(f):
	foot_layer.draw_set_transform(f[0].round(),f[2])
	var a=f[1]*.2
	foot_layer.draw_rect(Rect2(-4,-1,2,3),Color(.07,.18,.24,a))
	foot_layer.draw_rect(Rect2(-1,-2,4,4),Color(.07,.18,.24,a))
	foot_layer.draw_rect(Rect2(0,-2,2,1),Color(.72,.88,.93,a))
func cover():
	if id=="net" and surge_age>.85 and surge_age<3.8:
		var fade=smoothstep(.93,1.56,surge_age)*(1.-smoothstep(2.83,3.78,surge_age))
		var power=.48*fade
		if g.vigil.prefs.flash and surge_age>1.11 and surge_age<1.29:power+=.15
		q.draw_rect(Rect2(0,0,688,384),Color(.005,.018,.07,power))
		for j in 16:
			q.draw_circle(Vector2(506,89),float(23+3*j),Color(.18,.98,.91,.017*fade))
		if surge_age>=1.42 and surge_age<2.49:
			for i in Ave.USERS.size():
				if Ave.USERS[i]<0 and i!=session:continue
				var x=Ave.PC_X[i%6]
				var y=91+83*floori(i/6.)-roundi(sin((surge_age-1.42)*PI)*3)
				if surge_age<1.42+.0004*absf(x-506):continue
				x+=17*signi(506-x) if x!=506 else 16
				q.draw_rect(Rect2(x-1,y-1,5,12),Color("0c1020"))
				q.draw_rect(Rect2(x,y,3,6),Color("ffe499"))
				q.draw_rect(Rect2(x,y+8,3,2),Color("ffe499"))
		# Let the CRT burn through the outage.
		if omen>.1:
			q.draw_rect(Rect2(486,78,40,20),Color(.32,.98,.85,.12*omen))
			for j in 3:
				var t=int(surge_age*19.)
				q.draw_rect(Rect2(487+posmod(j*29+t*3,23),78+posmod(j*5+t*3,19),16,1),Color(.58,.94,.96,.36*omen))
	if dim<=0.:return
	q.draw_rect(Rect2(65,34,558,322),Color(.04,.07,.19,dim*.53))
	for x in [174,528]:
		for j in 13:q.draw_circle(Vector2(x,80),float(6+j*4),Color(.68,.78,.97,.011*dim))
func b(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))
func _draw():
	if id=="store":parcel()
	if id=="hall":
		b(197,174,3,2,"bc3928" if switches.get("fan",false) else "abf6b1")
		if not switches.get("fan",false):
			for n in 3:
				var dx=roundi(fposmod(q.tick*27+n*6,15.))
				b(214+dx,150+n*6,6-n,1,"e7f4ed96")
		if drawer>0.:
			b(117,129,29,15,"38232c")
			b(118,131,26,8,"63412e")
			for i in range(119,143,5):
				b(i,132+i%3,5,9,"d19256")
				b(i+1,133+i%3,4,8,"f8dd9e")
			b(116,138,30,10,"583225")
			b(117,139,28,7,"ae6031")
			b(126,140,12,2,"f4c26b")
	if id=="med_rx":
		b(366,80,7,12,"2a3042");b(367,81,5,10,"e4dbbf")
		b(368,83,3,3,"ca6c4c" if switches.get("air",false) else "52b789")
	if fridge<0:return
	for x in [174,528]:
		for sign_x in [-1,1]:
			var off=roundi(2*sin(q.tick*1.75+x*.3))
			for i in 8:
				b(x+sign_x*(27+floori(i*.85))+roundi(i*off/8.),72+i*2,4,2,"8b4238")
				b(x+sign_x*(27+floori(i*.85))+roundi(i*off/8.),72+i*2,1,2,"d08c65")
	var sx=254 if mirror==-1 else 434
	b(sx-4,163,9,12,"322937")
	b(sx-3,164,7,10,"dcc18e")
	b(sx-2,166,5,5,"58423b")
	b(sx-1,167,3,3,"a5cbd9" if switches.get("lamp",false) else "ffe09c")
	if open_amt<=0.:return
	var x=fridge
	b(x-15,106,30,41,"253848")
	b(x-14,107,28,38,"7eafad")
	b(x-12,108,23,36,"497681")
	b(x-12,108,24,2,"c2f6f2")
	for j in [120,132,143]:
		b(x-14,j,28,2,"bee8d7")
		b(x-14,j+2,28,1,"59848d")
	for i in 3:
		var u=x-10+i*7
		b(u,113,6,7,"233747");b(u+1,114,4,5,["f3d38a","85bec5","fbf0cf"][i]);b(u+2,111,2,3,"d8f9ef");b(u+2,116,4,2,"f3f2d2")
		b(u+1,139,6,4,"367158")
		b(u+3,137,3,5,"82ae53")
		b(u,139,3,3,"e09b4c")
	b(x-8,126,16,5,"af7156");b(x-9,124,18,3,"f4e1bc");b(x-6,127,7,3,"dfbf7e")
	var w=roundi(31*absf(1.-open_amt*1.64))
	if w<2:return
	var hinge=x+15*mirror
	var outside=open_amt<.61
	var door=hinge-(w if outside==(mirror>0) else 0)
	b(door-1,104,w+2,45,"372c32")
	b(door,105,w,43,"e3d6af")
	b(door+1,106,maxi(1,w-2),40,"d8e1c9")
	if not outside and w>8:
		for j in [118,133]:
			b(door+3,j-6,4,8,"b45739");b(door+4,j-8,2,2,"efa95d")
			b(door+w-6,j-5,4,8,"639d64")
			b(door+1,j,w-2,5,"b1b68f");b(door+1,j,w-2,1,"f5f2d0")

const Nav=preload("res://scripts/walk_routes.gd")
var client
var order=0
var transit=PackedVector2Array()
var service=0.
var stuck=0.
var counter_point=Vector2(288,235)
var getaway=Vector2(344,337)
func store_flow(dt):
	if order==3 or q.tick<.5 or not is_instance_valid(g.indoor_residents):return
	var people=g.indoor_residents
	if not client:
		if not g.life.trading():
			order=3
			return
		var best=INF
		for person in people.people:
			if person.action!="guest" or person.profile<0 or not person.feet.visible or person.stopped:continue
			var d=person.feet.position.distance_to(counter_point)
			if d>=best:continue
			var path=Nav.path(g.world,person.feet.position,counter_point,Nav.PERSON)
			if path.is_empty():continue
			client=person
			best=d
			transit=path
		if not client:
			if q.tick>1.5:order=3
			return
		client.feet.set_meta("shopping",true)
	if not is_instance_valid(client.feet) or not client in people.people:
		order=3
		return
	var at=client.feet.position
	client.stopped=at.distance_to(g.pos*UNIT)<22.
	if client.stopped:
		client.sprite.face(g.pos*UNIT-at)
		client.sprite.rest(dt,true)
		return
	if order==1:
		service+=dt
		client.sprite.face(Vector2.UP)
		client.sprite.rest(dt,false)
		queue_redraw()
		if service<2.12:return
		client.sprite.self_modulate.a=1.
		order=2
		transit=Nav.path(g.world,at,getaway,Nav.PERSON)
	if transit.is_empty():
		if order==0:
			order=1
			z_index=249
		else:
			order=3
			client.feet.hide()
			queue_redraw()
		return
	var next=at.move_toward(transit[0],dt*54.)
	if not people.room_for(next,client,19.) or not Nav.clear(g.world,at,next,Nav.PERSON):
		stuck+=dt
		client.sprite.rest(dt,false)
		if stuck>2.5:
			client.feet.remove_meta("shopping")
			client.detour.clear()
			client.rest=.25
			order=3
			queue_redraw()
		return
	stuck=0.
	client.feet.position=next
	client.feet.z_index=int(next.y)
	client.sprite.walk(next-at)
	if next.is_equal_approx(transit[0]):transit.remove_at(0)
	if order==2:
		z_index=client.feet.z_index+1
		client.feet.modulate.a=clampf(next.distance_to(getaway)/15.,0.,1.)
		queue_redraw()
func parcel():
	if order not in [1,2] or not client or not is_instance_valid(client.feet):return
	var at=client.feet.position.round()
	var skin=Color(client.sprite.SKIN[client.sprite.identity])
	var shirt=Color(client.sprite.SHIRTS[client.sprite.identity])
	if order==1:
		var lift=smoothstep(.04,.55,service)*(1.-smoothstep(1.31,2.04,service))
		var change=smoothstep(.75,.93,service)*(1.-smoothstep(.96,1.17,service))
		var lean=Vector2(1.7*lift,-1.75*lift).round()
		var base=at-Vector2(32,59)
		client.sprite.self_modulate.a=0.
		var uv=Vector2(35*64,client.sprite.identity*64)
		var art=client.sprite.ART
		for r in [Rect2(0,0,64,35),Rect2(25,35,14,14),Rect2(0,45,64,19)]:
			var tilt=lean if r.position.y<45 else Vector2(0,0)
			draw_texture_rect_region(art,Rect2(base+r.position+tilt,r.size),Rect2(uv+r.position,r.size))
		var left=Grip.arm(self,at+Vector2(-9,-29)+lean,at+Vector2(-10,-17),-1,skin,shirt)
		Grip.palm(self,left,-1,skin,"loose")
		var shoulder=at+Vector2(9,-29)+lean
		var wrist=Grip.arm(self,shoulder,at+Vector2(10,-17).lerp(Vector2(16,-33),lift)+Vector2(1.25,2.)*change,1,skin,shirt)
		if service<.75:
			Grip.bill(self,wrist,1)
			Grip.palm(self,wrist,1,skin,"cash")
		elif service<.99:
			Grip.palm(self,wrist,1,skin,"open")
		elif service<1.51:
			Grip.coin(self,wrist+Vector2(2,-2))
			Grip.palm(self,wrist,1,skin,"lap")
		else:
			Grip.bag(self,wrist)
			Grip.palm(self,wrist,1,skin,"handle")
	elif order==2:
		var stride=sin(client.sprite.travel_time*12.)
		var arm_side=client.sprite.frame-client.sprite.first_frame
		var side=-1 if arm_side in [4,5,6,7] else 1
		var hand=at+Vector2(side*(10 if arm_side<4 or arm_side>=12 else 4),-15.+roundf(stride*1.5))*client.sprite.base_y
		Grip.bag(self,hand)
		Grip.palm(self,hand,side,skin,"handle")
