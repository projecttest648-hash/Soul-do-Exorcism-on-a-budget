extends Node2D
const D=preload("res://scripts/district_data.gd")
const Walk=preload("res://scripts/human_walk.gd")
const People=preload("res://scripts/townsfolk.gd")
const ROOM=Vector2(6.88,3.84)
const Traffic=preload("res://scripts/city_traffic.gd")
const CYCLE=940.0
const START_X=-86.0
const STOP_LINES=[303.0,396.0]
const GAP=11.0
# Two routes in each direction for passengers, then buses, bikes and peak extras.
const MODEL=[3,2,2,3,Traffic.BUS,Traffic.BUS,Traffic.BIKE,Traffic.BIKE,Traffic.BIKE,Traffic.BIKE]
const SIDE=[0,0,1,1,0,1,0,1,0,1]
const SPAWN=[123.0,691.0,75.0,525.0,534.0,675.0,221.0,236.0,841.0,807.0]
const CRUISE=[65.0,57.0,62.0,71.0,51.0,54.0,87.0,91.0,79.0,84.0]
const HALF_WIDTH={3:43.0,2:24.0,Traffic.BUS:61.0,Traffic.BIKE:21.0}
const GREEN_END=7.25
const RED_START=8.5
const PERIOD=14.0
const PICKUP=[208.0,514.0]
var q
var w
var g
var waiting=[]
var boarded=0
var crossing
var officer
var signals=[]
var signal_red=false
var amber=false
var rush=false
var walkers=[]
var lane_progress=PackedFloat32Array()
enum Phase { APPROACH, WAIT, CROSS, LEAVE, AWAY }
class Pedestrian:
	var actor
	var phase=Phase.AWAY
	var side=-1
	var stripe=0.0
	var endpoint=0.0
	var delay=0.0
	var pace=30.0
	var leader:Pedestrian
	var exit_side:=1
const WALK_GAP:=21.
var stripe_x=334.0
var walkers_through=0
var rider_routes=[-1,-1]
var faces=[]
var last_profile=-1
var across=false
var on_crosswalk=false
var traffic_mode=-1
var laps=0

class Hail extends Node2D:
	const Grip=preload("res://scripts/kumpas.gd")
	var progress:=0.0
	var direction:=1
	func _draw():
		if progress<=0:return
		var rider=get_parent()
		var c=Color(Walk.SKIN[rider.identity])
		var s=direction
		var at=Vector2(-32,-59)
		var uv=Vector2((32 if direction<0 else 35)*64,64*rider.identity)
		var col=Color(Walk.SHIRTS[rider.identity])
		for r in [Rect2(0,0,64,35),Rect2(25,35,14,11),Rect2(0,46,64,18)]:
			draw_texture_rect_region(Walk.ART,Rect2(at+r.position,r.size),Rect2(uv+r.position,r.size))
		var other=Grip.arm(self,Vector2(-s*9,-29),Vector2(-s*10,-17),-s,c,col)
		Grip.palm(self,other,-s,c,"loose")
		var shoulder=Vector2(9*s,-29)
		var hand=Vector2(s*10,-17).lerp(Vector2(s*16,-38),smoothstep(0.,1.,progress))
		var wrist=Grip.arm(self,shoulder,hand,s,c,col,Vector2(s,.3))
		Grip.palm(self,wrist,s,c,"open" if progress>.45 else "loose")

class Warden extends Node2D:
	var stop=false
	var beat=0.0
	func b(x,y,sx,sy,color):draw_rect(Rect2(round(x),round(y),sx,sy),Color(color))
	func _draw():
		b(-4,-27,8,3,"172942")
		b(-5,-25,10,1,"d5e7dc")
		b(-4,-24,8,1,"162c47")
		b(-1,-26,2,1,"f2cb76")
		b(-4,-16,8,9,"25527a")
		b(-3,-15,2,8,"c7de53")
		b(2,-15,2,8,"c7de53")
		b(-4,-10,9,1,"e6ffa4")
		b(-4,-7,9,2,"19263b")
		var hand=Vector2(8,-22) if stop else Vector2(11,-13+sin(beat*4)*3)
		draw_line(Vector2(4,-14),hand,Color("#224777"),3)
		b(hand.x-1,hand.y-1,3,3,"f5f2d8")
		draw_line(hand,hand+Vector2(2,-6),Color("#ffe7a1"),1.3)
		draw_circle(hand+Vector2(2,-7),3,Color("#dc4f34") if stop else Color("#62c496"))
		b(hand.x,hand.y-7,4,1,"fff7cd")

class Stoplight extends Node2D:
	var red=false
	var amber=false
	func _draw():
		draw_rect(Rect2(-3,-2,7,3),Color("#2c373a"))
		draw_rect(Rect2(-1,-31,3,31),Color("#252b35"))
		draw_rect(Rect2(0,-30,1,29),Color("#82796b"))
		draw_rect(Rect2(-5,-53,12,30),Color("#101a29"))
		draw_rect(Rect2(-4,-52,10,28),Color("#20303a"))
		var active=0 if red else (1 if amber else 2)
		for k in 3:
			var center=Vector2(1,-47+k*9)
			var col=Color(["ff7051","ffbd52","66f4b2"][k])
			draw_circle(center,3,col if k==active else col.darkened(.78))
			if k==active:
				for i in 4:draw_circle(center,4+i*2,Color(col,.06))
				draw_rect(Rect2(center.x-1,center.y-1,2,1),Color("#fff6d9"))

func walker(id,where):
	var p=Walk.new(id,w.adult_height())
	w.add_child(p)
	p.position=where
	p.z_index=int(where.y)
	return p
# Cycle through a shuffled set of clothing and walk sheets for each new trip.
func new_commuter(person):
	if faces.is_empty():
		faces=range(People.NEIGHBORS.size())
		faces.shuffle()
		if faces.back()==last_profile:faces.reverse()
	last_profile=faces.pop_back()
	person.first_frame=People.NEIGHBORS[last_profile][1]*16
	person.travel_time=0.0
	People.dress(person,last_profile)
	person.modulate.a=1.0

func setup(parent):
	q=parent
	g=q.g
	w=g.world
	name="ZebraCrossing"
	w.add_child(self)
	z_index=-19
	lane_progress.resize(MODEL.size())
	for i in MODEL.size():
		var obj
		var gear
		if i<4:
			var jeep=MODEL[i]==3
			obj=w.object(w.STREET_PROPS,MODEL[i],Vector2(-100,202),Vector2(94,65) if jeep else Vector2(63,54))
			obj.flip_h=(SIDE[i]==0 if jeep else SIDE[i]==1)
			gear=obj.get_node("RunningGear")
		else:
			obj=Traffic.new(MODEL[i],SIDE[i]==1,i-4 if MODEL[i]==Traffic.BUS else i-6)
			w.add_child(obj)
			gear=obj
		# Node, route distance, speed, dwell time, completed stop, gear, half length.
		q.lanes.append([obj,0.0,0.0,0.0,false,gear,HALF_WIDTH[MODEL[i]]])
	for side in 2:
		var x=PICKUP[side]
		var stop=walker(6+side,w.sidewalk(x-29 if side==0 else x+28,1 if side else -1))
		stop.face(Vector2.UP if side else Vector2.DOWN)
		var hand=Hail.new()
		hand.name="Hail"
		stop.add_child(hand)
		waiting.append(stop)
		var sig=Stoplight.new()
		x=395.0 if side else 299.0
		sig.position=w.sidewalk(x,1 if side else -1)
		sig.z_index=int(sig.position.y)
		w.add_child(sig)
		signals.append(sig)
	officer=walker(1,w.sidewalk(427,1))
	officer.face(Vector2.DOWN)
	var coat=Warden.new()
	coat.name="Uniform"
	officer.add_child(coat)
	# Walk uses a 56-pixel character; the uniform inherits its scale and feet origin.
	coat.scale=Vector2.ONE*2.0
	coat.position.y=0
	for j in 3:
		var person=Pedestrian.new()
		person.actor=walker(6,w.sidewalk(334,-1))
		walkers.append(person)
	crossing=walkers[0].actor
	sync_mode()
	step(0.0)

func sync_mode():
	var mode=2 if g.quiet_night() else (1 if g.time_button.is_night else 0)
	var minutes=g.game_minutes
	rush=mode==0 and ((minutes>=420 and minutes<540) or (minutes>=960 and minutes<1080))
	if mode==traffic_mode:return
	traffic_mode=mode
	officer.visible=mode==0
	for p in waiting:p.visible=false
	for i in q.lanes.size():
		var a=q.lanes[i]
		a[0].visible=wanted(i)
		a[1]=SPAWN[i] if mode!=2 else 801.0
		# Keep the player's entry point clear after driving into another district.
		if g.city.road.driving and absf(lane_x(i,a[1])-g.pos.x*ROOM.x)<a[6]+player_width()+GAP:
			a[0].hide()
		a[2]=36.0
		a[3]=0.0
		a[4]=false
		if i<4:
			a[5].empty_cabin()
			a[5].driver_look=[4,3,6,2][i]
			a[5].front_seat=([5,7].pick_random() if mode==0 and i in [0,3] else -1)
		if not a[0].visible:a[0].position=Vector2(-120,0)
	rider_routes=[-1,-1]
	across=false
	on_crosswalk=false
	for j in walkers.size():
		var p=walkers[j]
		p.actor.hide()
		p.leader=null
		p.phase=Phase.AWAY
		p.delay=j*.65
		if j==0 and mode!=2:
			p.side=-1
			p.stripe=332.
			p.exit_side=-1
			p.phase=Phase.WAIT
			p.pace=30.0
			new_commuter(p.actor)
			p.actor.position=w.sidewalk(p.stripe,p.side)
			p.actor.z_index=int(p.actor.position.y)
			p.actor.face(Vector2.DOWN)
			p.actor.show()
	queue_redraw()

func wanted(i:int)->bool:
	if traffic_mode==2:return i==0
	if traffic_mode==1:return i in [0,2,7] or (i==4 and g.game_minutes>=1080 and g.game_minutes<1320)
	return i<8 or rush

# Both curbs share the same two lanes. At rush hour a third pedestrian joins
# a line and follows its leader through the turn instead of cutting across it.
func arrive(p:Pedestrian,j:int):
	if j==2:
		var first:int=randi_range(0,1)
		for i in [first,1-first]:
			var head:Pedestrian=walkers[i]
			if head.phase in [Phase.APPROACH,Phase.WAIT]:
				p.leader=head
				break
		if not p.leader:
			p.delay=.35
			return
		p.side=p.leader.side
		p.exit_side=p.leader.exit_side
		p.stripe=p.leader.stripe
		p.pace=p.leader.pace
		p.actor.position=w.sidewalk(p.leader.actor.position.x+p.exit_side*randf_range(22,29),p.side)
	else:
		if walkers[2].leader==p:return
		p.exit_side=-1 if j==0 else 1
		p.stripe=344.+p.exit_side*randf_range(10,14)
		p.side=[-1,1].pick_random() if j==0 else -walkers[0].side
		p.pace=randf_range(26,36)
		p.actor.position=w.sidewalk(p.stripe+p.exit_side*randf_range(54,88),p.side)
	p.phase=Phase.APPROACH
	new_commuter(p.actor)
	p.actor.modulate.a=0
	p.actor.show()

func can_advance(p:Pedestrian,point:Vector2)->bool:
	return not p.leader or p.leader.phase==Phase.AWAY or point.distance_squared_to(p.leader.actor.position)>=WALK_GAP*WALK_GAP

func step_pedestrian(dt,cycle,safe):
	on_crosswalk=false
	var count=1 if traffic_mode==1 else (3 if rush else 2)
	for j in walkers.size():
		var p=walkers[j]
		if p.phase==Phase.AWAY:
			if j>=count:continue
			p.delay-=dt
			if p.delay>0:continue
			arrive(p,j)
			if p.phase==Phase.AWAY:continue
		var actor=p.actor
		var before=actor.position
		match p.phase:
			Phase.APPROACH,Phase.LEAVE:
				var goal=p.endpoint if p.phase==Phase.LEAVE else p.stripe
				var px=move_toward(before.x,goal,dt*p.pace)
				var candidate:Vector2=w.sidewalk(px,p.side)
				if not can_advance(p,candidate):
					actor.rest(dt,false)
					continue
				actor.position=candidate
				if p.phase==Phase.APPROACH:
					actor.modulate.a=minf(1,actor.modulate.a+dt*3)
					if px==goal:p.phase=Phase.WAIT
				else:
					actor.modulate.a=clampf(absf(goal-px)/17.0,0,1)
					if px==goal:
						actor.hide()
						p.leader=null
						p.phase=Phase.AWAY
						p.delay=randf_range(2,5) if rush else randf_range(3,10)
						if traffic_mode==1:p.delay+=randf_range(14,26)
			Phase.WAIT:
				var glance=fposmod(cycle+j*.53,3.)
				actor.face(Vector2(0,-p.side) if glance>1. or cycle>=RED_START else Vector2.LEFT if glance<.5 else Vector2.RIGHT)
				# Green is held until the slowest walker reaches the opposite curb.
				if cycle>=RED_START+j*.40 and safe and cycle<PERIOD-.25:
					p.phase=Phase.CROSS
					if j==0:across=true
			Phase.CROSS:
				var goal=w.sidewalk(p.stripe,-p.side)
				var candidate:Vector2=before.move_toward(goal,dt*p.pace)
				if can_advance(p,candidate):actor.position=candidate
				if actor.position==goal:
					p.side=-p.side
					walkers_through+=1
					p.phase=Phase.LEAVE
					p.endpoint=p.stripe+p.exit_side*randf_range(62,101)
		if p.phase==Phase.CROSS:on_crosswalk=true
		actor.z_index=int(actor.position.y)
		if before!=actor.position:actor.walk(actor.position-before)
		elif actor.visible:actor.rest(dt,false)
	stripe_x=walkers[0].stripe

# Keep a single owner for each waiting passenger, including a queue of two
# vehicles at the same stop. A rider stays on the pavement until the wheels stop.
func pickup(dt:float,i:int,remaining:float,dir:int,side:int):
	var lane=q.lanes[i]
	var rider=waiting[side]
	var gear=lane[5]
	var jeep=gear.kind==3
	var position_x=PICKUP[side]
	var curb=w.sidewalk(position_x-dir*(59 if jeep else 39),-dir)
	var hand=rider.get_node("Hail")
	if rider_routes[side]<0:
		rider_routes[side]=i
		new_commuter(rider)
		var town=g.expansion.iv.town
		var look=town.board(side) if is_instance_valid(town) and town.w==w else -1
		if look>=0:
			rider.first_frame=look*16
			rider.set_identity(town.boarding_id)
			rider.material=null
		rider.position=w.sidewalk(curb.x-dir*randf_range(22,39),-dir)
		hand.direction=-dir
		rider.show()
	var before:Vector2=rider.position
	var stopped=remaining<.1 and lane[2]<.1
	var at_curb=absf(before.x-curb.x)<.2
	if stopped and (at_curb or lane[3]>0):lane[3]+=dt
	var elapsed:float=lane[3]
	var door=position_x-dir*(49 if jeep else 28)
	var to=lerpf(curb.x,door,smoothstep(.14,.55,elapsed))
	if gear.boarding<0 and elapsed<.56:
		var x=move_toward(before.x,to,dt*44)
		rider.position=w.sidewalk(x,-dir)
		rider.z_index=int(rider.position.y)
		if absf(x-before.x)>.01:rider.walk(rider.position-before)
		elif elapsed>.12:rider.face(Vector2(dir,0))
		else:rider.face(Vector2(0,dir))
		var hail=at_curb and remaining>9 and remaining<115
		hand.progress=move_toward(hand.progress,float(hail),dt*5)
		rider.self_modulate.a=float(hand.progress<=0.)
		hand.queue_redraw()
	elif elapsed>=.56 and elapsed<1.66:
		if gear.boarding<0:
			gear.take_step(rider)
		gear.boarding=clampf((elapsed-.56)/1.10,0,1)
		gear.queue_redraw()
	elif elapsed>=1.66:
		if gear.boarding>=0:gear.seated()
		if elapsed>=2.09:
			lane[4]=true
			rider_routes[side]=-1
			boarded+=1

func lane_x(i:int,u:float)->float:
	return START_X+u if SIDE[i]==0 else 688.0-START_X-u

func player_width()->float:
	var ride=g.city.road
	return [6.0,25.0,21.0,34.0][ride.model()] if ride.driving else 6.0

func signal_blocks(old:float,next:float,width:float)->bool:
	if not (signal_red or amber):return false
	return (old+width<=STOP_LINES[0] and next+width>STOP_LINES[0]) or (old-width>=STOP_LINES[1] and next-width<STOP_LINES[1])

func clear_to_walk(player:Vector2)->bool:
	if g.city.road.driving and player.x+player_width()>303 and player.x-player_width()<396:return false
	for i in q.lanes.size():
		var lane=q.lanes[i]
		if not lane[0].visible:continue
		var px=lane_x(i,lane[1])
		# Leave the full length of the vehicle time to clear, including its tail.
		if px+lane[6]>303.1 and px-lane[6]<395.9:return false
	return true

func enter_route(i:int):
	for j in q.lanes.size():
		if i==j or SIDE[i]!=SIDE[j] or not q.lanes[j][0].visible:continue
		var u=q.lanes[j][1]
		if minf(u,CYCLE-u)<q.lanes[i][6]+q.lanes[j][6]+GAP+23:return
	var a=q.lanes[i]
	a[1]=0.0
	a[2]=35.0
	a[0].show()

var works=false
var bus_visits=0
func step(dt):
	var cycle=fposmod(q.elapsed,PERIOD)
	signal_red=cycle>=RED_START or on_crosswalk
	amber=cycle>=(GREEN_END-.7 if q.level>=2 else GREEN_END) and not signal_red
	for sig in signals:
		if sig.red!=signal_red or sig.amber!=amber:
			sig.red=signal_red
			sig.amber=amber
			sig.queue_redraw()
	var coat=officer.get_node("Uniform")
	coat.stop=signal_red or amber
	coat.beat=q.elapsed
	if officer.visible:coat.queue_redraw()
	var player=g.pos*ROOM
	if traffic_mode!=2:step_pedestrian(dt,cycle,clear_to_walk(player))
	# Use one snapshot for both directions. No follower gets the next frame's gap.
	for i in q.lanes.size():
		var a=q.lanes[i]
		if not a[0].visible and wanted(i):enter_route(i)
		lane_progress[i]=a[1]
	for i in q.lanes.size():
		if q.lanes[i][0].visible:drive(i,dt,player)

func drive(i:int,dt:float,player:Vector2):
	var a=q.lanes[i]
	var vehicle=a[0]
	var side=SIDE[i]
	var dir=1 if side==0 else -1
	var u:float=a[1]
	var x=lane_x(i,u)
	var radius:float=a[6]
	var dx=(player.x-x)*dir
	var road_center=w.street_y(player.x)
	var driving=g.city.road.driving
	var same_lane=(driving or w.in_traffic(player)) and absf(player.y-road_center-side*18)<(15 if driving else 12)
	var gap=CYCLE
	for j in q.lanes.size():
		if i==j or SIDE[j]!=side or not q.lanes[j][0].visible:continue
		var distance=fposmod(lane_progress[j]-u,CYCLE)
		gap=minf(gap,maxf(0,distance-radius-q.lanes[j][6]-GAP))
	if dx>0 and same_lane:
		gap=minf(gap,maxf(0,dx-radius-player_width()-4))
	# Leave the stripes clear when traffic is backed up on the far side.
	var line_distance=(STOP_LINES[side]-x)*dir-radius
	var room=gap
	for p in walkers:
		if p.phase!=Phase.CROSS:continue
		var ahead=(p.actor.position.x-x)*dir
		if ahead>0 and absf(p.actor.position.y-w.street_y(p.actor.position.x)-side*18)<15:
			room=minf(room,maxf(0,ahead-radius-9))
	var clearing=false
	if i!=5 and q.lanes.size()>5 and q.lanes[5][0].visible and q.lanes[5][5].special==1:
		var dist_to_siren=(x-q.lanes[5][0].position.x)*dir
		clearing=side==SIDE[5] and dist_to_siren>0 and dist_to_siren<206
	if line_distance>=-.01:
		var beyond=(STOP_LINES[1-side]-x)*dir+radius
		if signal_red or amber or gap<beyond:room=minf(room,maxf(0,line_distance))
	var remaining=(PICKUP[side]-x)*dir
	if dt>0 and i<4 and traffic_mode==0 and not a[4] and remaining>=-.05 and remaining<222 and rider_routes[side] in [-1,i]:
		room=minf(room,maxf(0,remaining))
		pickup(dt,i,remaining,dir,side)
	if i==4 and traffic_mode==0 and not a[4]:
		# The front door of the bus sits 19 pixels ahead of its origin.
		var to_stop=(D.MARKET_SHED_X-19.0 if w.kind=="palengke" else 230.0)-x
		if to_stop>=-.05:
			room=minf(room,maxf(0,to_stop))
			if to_stop<=.05 and a[2]<.1:
				a[3]+=dt
				if a[3]>=2.45:
					a[4]=true
					bus_visits+=1
	var speed=CRUISE[i]*(.72 if q.level>=2 else 1.0)
	if rush and not clearing and i!=5:
		speed*=.82 if gap>90. else .67
	if not driving and a[2]>49 and dx>radius and dx<radius+32 and absf(player.y-road_center-side*18)<24 and is_instance_valid(g.gesture):
		g.gesture.flinch(dir)
	if works and side==1 and x>25 and x<218:speed*=.59
	if traffic_mode==2:speed*=.68
	if clearing or (i==5 and a[5].special==1):speed*=1.22
	var traction=0.76 if q.level>=2 else 1.
	var decel=158. if MODEL[i]==Traffic.BUS else 196.
	var target=minf(speed,sqrt(decel*traction*room))
	if gap<104 and room>24:target=minf(target,speed*(.55+.45*smoothstep(24,104,gap)))
	var braking=target<a[2]-.3 or target<5
	var acceleration=28 if MODEL[i]==Traffic.BUS else (53 if MODEL[i]==Traffic.BIKE else 38)
	a[2]=move_toward(a[2],target,(107*traction if braking else acceleration)*dt)
	var travel=minf(room,dt*a[2])
	if travel>=room and dt>0:a[2]=0.0
	u+=travel
	if u>=CYCLE:
		u-=CYCLE
		a[3]=0.0
		a[4]=false
		if i<4:
			a[5].empty_cabin()
			if traffic_mode==0 and i in [0,3]:a[5].front_seat=[-1,0,5,6,7].pick_random()
		else:a[5].new_trip()
		if not wanted(i):vehicle.hide()
		laps+=1
		if traffic_mode==2:u=-380.0
	a[1]=u
	x=lane_x(i,u)
	var y=w.street_y(x)+side*18
	if works and side==1:y-=7.0*smoothstep(23,75,x)*(1.0-smoothstep(161,218,x))
	if clearing:y+=clampf((206-absf(x-q.lanes[5][0].position.x))*0.1,0,5)
	var slope=(w.street_y(x+8.)-w.street_y(x-8.))/16.
	var merge=0.
	if MODEL[i]==Traffic.BIKE and not signal_red and not clearing and gap<96. and absf(dx)>40 and absf(x-349.)>115:
		merge=dir*3.*(1.-smoothstep(30.,96.,gap))
	y+=merge
	vehicle.rotation=lerp_angle(vehicle.rotation,clampf(slope*.4+(.021*dir if braking and travel>.04 else 0.),-.065,.065),minf(1.,dt*6.))
	vehicle.position=Vector2(x,y)
	vehicle.z_index=int(y)
	var height=51 if MODEL[i]==Traffic.BUS else 37
	vehicle.modulate.a=.47 if absf(player.x-x)<radius+4 and player.y<=y and player.y>y-height and not driving else 1.0
	var sun=roundf(g.time_button.daylight*clampf((g.game_minutes-720.)/55.,-7.,7.)) if is_instance_valid(g.time_button) else 0.
	a[5].sun_offset=sun*dir if vehicle is Traffic else sun
	a[5].roll(travel*(-1 if vehicle.flip_h else 1)*dir,dt,g.time_button.is_night,braking)

func _draw():
	# Isidro streets already have the crossing painted into the pavement.
	if w.kind in ["hub","apartment_map"]:return
	# Keep the paint horizontal even where the street curves.
	var middle=round(w.street_y(344))
	for i in 6:
		var stripe_y=middle-17+i*6
		draw_rect(Rect2(320,stripe_y,48,4),Color("#e5e2cdc9"))
		for j in 4:
			draw_rect(Rect2(321+(i*13+j*17)%45,stripe_y+(i+j)%4,2,1),Color("#6b68625c"))
