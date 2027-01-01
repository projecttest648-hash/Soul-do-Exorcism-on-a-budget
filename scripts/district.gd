extends RefCounted
const D=preload("res://scripts/district_data.gd")
const Pharmacy=preload("res://scripts/pharmacy.gd")
const Chart=preload("res://scripts/barangay_map.gd")
const SCALE:=Vector2(6.88,3.84)
const JOBS:={
	"books":["Bawat pahina","books","201",40],
	"tape":["Boses sa ere","municipio","505",60]
}
# A single moving streetscape for paid jeepney routes and night TODA trips.
# The cabin uses the same passenger, driver, handrails and wheels as the street.
class RideStrip extends Control:
	const Gear=preload("res://scripts/rolling_stock.gd")
	var vehicle:=Sprite2D.new()
	var gear:=Gear.new()
	var jeep:=false
	var night:=false
	var houses=[]
	var scroll:=0.0
	var previous:=0.0
	var age:=0.0
	var spectral:=false

	func setup(g,is_jeep:bool,driver:int):
		name="Pasada"
		jeep=is_jeep
		night=g.time_button.is_night
		spectral=jeep and night and g.quest_step>=g.Step.DONE and randf()<.22
		custom_minimum_size=Vector2(0,205)
		clip_contents=true
		texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		var w=g.world
		for id in [2,3,6,1,4,0,7,5]:
			houses.append(w.atlas(w.HOMES,id))
		var code=3 if jeep else 2
		vehicle.texture=w.atlas(w.STREET_PROPS,code)
		var height=w.baseline(w.STREET_PROPS,code)
		vehicle.set_meta("ground",height)
		vehicle.offset.y=64.0-height
		vehicle.scale=(Vector2(316,219) if jeep else Vector2(241,205))/128.0
		vehicle.flip_h=jeep
		add_child(vehicle)
		gear.setup(code,vehicle)
		gear.seat_player(g.avatar.texture,driver)
		gear.passenger_color=Color(g.DailyOutfit.COLORS[g.player_role][0])
		gear.load_count=0
		gear.boarding_size=Vector2(1.64,1.98) if jeep else Vector2(1.86,2.05)
		if jeep:gear.front_seat=-1 if spectral else 5
		gear.boarding_from=Vector2(348,278) if jeep else Vector2(-8,276)
		advance(0.0)

	func advance(time:float):
		var dt=maxf(time-age,0)
		age=time
		if spectral:gear.hitchhiker=smoothstep(.44,.69,time)*(1.0-smoothstep(.98,1.27,time))
		var leaving=clampf((time-.62)/.68,0,1)
		scroll=270.0*pow(leaving,1.52)
		vehicle.position=Vector2(306.0+scroll*.63,171)
		if time<.56:
			gear.boarding=clampf(time/.56,0,1)
		elif gear.load_count==0:
			gear.seated()
		var distance=scroll-previous
		gear.roll(-distance if jeep else distance,dt,night,leaving==0)
		previous=scroll
		queue_redraw()

	func fill(x,y,w,h,color):
		draw_rect(Rect2(round(x),round(y),w,h),Color(color))

	func _draw():
		var width=maxf(size.x,620)
		fill(0,0,width,205,"13273a" if night else "96c0c0")
		for i in 25:
			var x=i*40-int(scroll*.12)
			var h=28+(i*71)%67
			fill(x,111-h,41,h,"203844" if night else "719594")
			if night:
				for k in 3:
					if (i+k)%3==0:fill(x+5+9*k,119-h,5,7,"ccb271")
		for i in 60:
			var dot_x=posmod(i*73-int(scroll*.13),int(width))
			var dot_y=(i*23)%106
			if night and i%4==0:fill(dot_x,dot_y,2,2,"b4cdba")
		fill(0,98,width,50,"243d3b" if night else "68804e")
		for i in 9:
			var x=i*119-95-int(scroll*.65)
			var tint=Color("#74829a") if night else Color("#d1d6b9")
			draw_texture_rect(houses[i%8],Rect2(x,4+(i*19)%31,134,127),false,tint)
		for i in 5:
			var left=Vector2(48+i*258-int(scroll),4)
			for j in 18:
				var a=left+Vector2(j*14.34,14*sin(j*PI/18))
				var b=left+Vector2((j+1)*14.34,14*sin((j+1)*PI/18))
				draw_line(a,b,Color("#171c28"),1.4)
		fill(0,129,width,15,"535653" if night else "b9a885")
		fill(0,141,width,3,"b4a37e")
		fill(0,144,width,61,"222f39" if night else "50575a")
		for i in 29:
			fill(i*36-int(scroll),129,2,12,"4d514c")
		for i in 5:
			var x=45+i*258-int(scroll)
			fill(x,0,7,135,"171f26")
			fill(x+2,0,2,132,"766753")
			fill(x-3,132,13,5,"1b232a")
			fill(x+6,18,29,4,"1f2931")
			fill(x+21,21,12,6,"463f39")
			if night:
				for j in 5:draw_circle(Vector2(x+27,33),16+j*10,Color(1,.74,.3,.034))
				fill(x+22,26,10,5,"ffe9a3")
		for i in 10:
			fill(i*106-int(scroll),190,42,3,"b3b292")
		fill(0,0,width,2,"55736b")
		fill(0,203,width,2,"55736b")

var game
const Wild=preload("res://scripts/balete.gd")
var trail_east:=false
var trail_origin:="apartment_map"
var jobs:={}
var tracked:=""
var travelling:=false

func say(tl:String,en:String) -> String:
	return en if TranslationServer.get_locale().begins_with("en") else tl

func reset() -> void:
	trail_east=false
	trail_origin="apartment_map"
	tracked=""
	jobs={"books":0,"tape":0}

func _init() -> void:
	reset()

func save_state() -> Dictionary:
	var id:String=game.world.kind if is_instance_valid(game.world) else ""
	var view:String=game.world.design.id if id in ["mall","convent","fair"] and game.world.design else ""
	return {"view":view,"zone":id if D.extra(id) or id in Wild.IDS else "","trail_origin":trail_origin,"trail_east":trail_east,"x":game.pos.x,"y":game.pos.y,"jobs":jobs,"tracked":tracked}

func restore(state) -> bool:
	reset()
	if not state is Dictionary: return false
	var saved=state.get("jobs",{})
	for id in jobs:
		if saved is Dictionary: jobs[id]=clampi(int(saved.get(id,0)),0,2)
		game.kit.inventory.extra.erase(id)
		if jobs[id]==1: game.kit.inventory.add_pickup(id)
	var task:=str(state.get("tracked",""))
	if jobs.has(task) and jobs[task]<2: tracked=task
	var key:=str(state.get("zone",""))
	if (not D.extra(key) and key not in Wild.IDS) or game.mission.teaser_pending: return false
	trail_east=state.get("trail_east",false)==true
	if state.get("trail_origin")=="hub": trail_origin="hub"
	var feet:=Vector2(float(state.get("x",50)),float(state.get("y",52)))*SCALE
	# An older save may have been made on what is now the staff side.
	if key=="botika" and feet.y<Pharmacy.COUNTER.end.y:feet=Vector2(344,298)
	var view=state.get("view","")
	arrive(key,feet,view if view is String else "")
	return true

func label(id:String) -> String:
	if id in D.SCREENS:return say("Sine ","Cinema ")+id.right(1)+"   ·   "+game.life.pair(D.FILMS[D.SCREENS.find(id)],0)
	if id in Wild.NAMES:return say(Wild.NAMES[id][0],Wild.NAMES[id][1])
	if id in D.PORTS:return game.expansion.location(id)
	if id=="precinct":return say("Silid ng imbestigasyon","Investigation room")
	if id in D.UNITS:return say(D.UNITS[id][0],D.UNITS[id][1])
	if D.restroom(id):return "CR  "+id.right(3)
	if id=="doctor_office":return say("Opisina ng doktor","Doctor’s office")
	if D.patient(id):return say("Silid ","Room ")+id.right(3)
	if id in D.HOSPITAL and id!="hospital":return say("Ospital ","Hospital ")+id.right(1)+"F"
	if id in D.NEW:return game.life.pair(D.NEW[id],0)
	if id in game.NAMES:return tr(game.NAMES[id])
	if D.hall(id):
		var n:=int(id.right(1))
		return "F%d   ·   "%n+tr(D.FLOORS[n])
	if id in D.ROOMS: return (id+"   ·   " if D.school_room(id) else "")+tr(D.ROOMS[id][0])
	return tr(D.NAMES.get(id,id))

func arrive(id:String,feet:Vector2,view:="") -> void:
	if id in ["hub","apartment_map"]:
		game.pos=feet/SCALE
		if id=="hub": game.hub_pos=game.pos
		game.show_world(id=="hub")
		return
	if id in D.DOORS or id in Wild.IDS:
		game.screen("district")
		game.build_world(id)
		var fallback:Vector2=Wild.SPAWN.get(id,Vector2(344,256) if id in Wild.IDS else Vector2(344,202))
		game.pos=feet/SCALE if game.world.free_at(feet/SCALE) else fallback/SCALE
		game.hud(label(id))
		game.spawn_player()
		game.mission.on_map()
	else:
		game.open_interior(id,feet/SCALE,view)
	if not game.free_at(game.pos):
		for offset in [Vector2(0,14),Vector2(-16,0),Vector2(18,0),Vector2(0,-16)]:
			if game.free_at((feet+offset)/SCALE):
				game.pos=(feet+offset)/SCALE
				break
	game.population.update_people(0,game.pos*SCALE)
	game.update_sprite(false)
	game.update_world()

# Crossing the north and south trails is automatic, just like a street edge.
func cross_trail(next:Vector2,dy:float) -> bool:
	var key:String=game.world.kind
	if travelling or game.mission.locked or game.city.cases.hunting or game.city.road.driving: return false
	var at:=next*SCALE
	# The two gates line up with the paved center of the passage.
	if key=="campo_lane" and game.world.passage.at_gate(at.x):
		if dy<0 and at.y<=62:
			arrive("cemetery",Vector2(344,298))
			return true
		if dy>0 and at.y>=348:
			arrive("rosario",D.DOORS.rosario.cemetery+Vector2(0,22))
			return true
	if key=="cemetery" and dy>0 and at.y>=344 and absf(at.x-344)<38:
		return_to_lane()
		return true
	if game.world.wild and game.world.wild.in_manor():
		return game.world.wild.cross_floor(game,at,dy)
	if key not in Wild.GATES:return false
	var north:=dy<0 and at.y<30
	if not north and not (dy>0 and at.y>=368): return false
	var gate=Wild.gate_at(key,at.x,north)
	if gate<0:return false
	# The edge has to be reachable on foot, including the iron gate.
	if not game.world.free_at(Vector2(at.x,30.3 if north else 367.7)/SCALE): return false
	if key in ["hub","apartment_map"]:
		trail_origin=key
		if north:
			trail_east=gate==Wild.EAST_TRAIL
			arrive("uwakan",Vector2(338,348))
		else: arrive("eresa",Vector2(Wild.GATES.eresa[0],52))
	elif key=="uwakan":
		if north: arrive("eresa",Vector2(344,346))
		else: arrive(trail_origin,Vector2(Wild.EAST_TRAIL if trail_east else Wild.GATES[trail_origin][0],52))
	else:
		if north: arrive(trail_origin,Vector2(Wild.GATES[trail_origin][1],345))
		else: arrive("uwakan",Vector2(410,57))
	return true

func trail_hint(at:Vector2) -> String:
	var id:String=game.world.kind
	if id not in Wild.GATES or id=="eresa_hall": return ""
	var north:=at.y<77
	if not north and at.y<323: return ""
	if Wild.gate_at(id,at.x,north)<0: return ""
	var dest:="uwakan" if north else "eresa"
	if id=="uwakan": dest="eresa" if north else trail_origin
	elif id=="eresa": dest=trail_origin if north else "uwakan"
	var place:=label(dest)
	if dest=="apartment_map": place=say("Hanay ng mga Bahay","Residential Row")
	if dest=="hub": place=say("Kanto ni Aling Nena","Aling Nena’s Corner")
	return (say("Hilaga","North") if north else say("Timog","South"))+"  ·  "+place

func return_to_lane() -> void:
	arrive("campo_lane",Vector2(344,97))
	game.facing=0
	game.update_sprite(false)

func nearby(at:Vector2) -> void:
	if game.world.kind=="central" and at.distance_to(Vector2(158,164))<20:
		game.nearby="triage_er"
		game.nearby_resident=null
		game.world.place_names.triage_er="Emergency"
		return
	var w=game.world
	var id:String=w.kind
	if id=="campo_lane":
		if w.passage.at_gate(at.x) and (at.y<83 or at.y>327):
			game.nearby="cemetery" if at.y<83 else "exit"
		return
	if id in D.STOPS and not game.city.road.driving:
		var bay:=""
		if id in D.BAYS: bay=avenida_bay(at)
		elif at.distance_to(D.STOPS[id])<36 and (game.nearby!="junk" or at.distance_to(D.STOPS[id])<at.distance_to(w.exits.junk)): bay="toda"
		if bay!="":
			game.nearby=bay
			game.nearby_resident=null
			if bay=="toda":
				w.place_names.toda=say("Sumakay sa TODA","Ride a tricycle") if game.time_button.is_night else "TODA    6 PM – 6 AM"
			else:
				w.place_names[bay]=jeep_title(bay)
			return
	# Hardware belongs to the original barangay. Its live resident (Eddie)
	# already supplies the NPC action and is not a district host.
	if id=="terminal" and Rect2(272,173,145,24).has_point(at):
		game.nearby="district_host"
		game.nearby_resident=null
		w.place_names.district_host=tr("Kausapin si %s")%D.ROOMS[id][2]
		return
	if id in D.ROOMS and w.service_area.has_point(at):
		game.nearby_resident=null
		if id=="kapehan":
			game.nearby="order_cafe"
			w.place_names.order_cafe=say("Umorder kay Mang Kiko","Order from Mang Kiko")
		else:
			game.nearby="district_host"
			w.place_names.district_host=tr("Kausapin si %s")%D.ROOMS[id][2]
		return
	if id=="botika" and (Pharmacy.SERVICE.has_point(at) or Rect2(146,181,397,34).has_point(at)):
		game.nearby="pharmacy"
		game.nearby_resident=null
		w.place_names.pharmacy=say("Bumili ng gamot","Buy medicine")
		return
	if not D.extra(id): return
	var nearest:=31.0
	for dest in w.exits:
		var dist:=at.distance_to(w.exits[dest])
		if dist>=nearest: continue
		nearest=dist
		game.nearby=dest
		game.nearby_resident=null
		if dest=="exit": continue
		w.place_names[dest]=say("Elevator   ·   Opisina 2F","Elevator   ·   Office 2F") if dest=="wing_tower" else label(dest)
		if dest in D.VENDORS: w.place_names[dest]+="   ·   "+D.VENDORS[dest]
		if dest in w.day_stalls and (w.downpour or (dest in D.DAY_STALLS and game.time_button.is_night)): w.place_names[dest]=label(dest)+"    ·    "+tr("Sarado")
		if dest=="gate": w.place_names[dest]=say("Pumasok sa paaralan","Enter school")
		if D.hall(dest):
			var up:=int(dest.right(1))>int(id.right(1))
			w.place_names[dest]=(say("Umakyat","Go up") if up else say("Bumaba","Go down"))+"   ·   "+label(dest)

func interact(action:String) -> bool:
	var id:String=game.world.kind
	if id=="rosario" and action=="cemetery":
		arrive("campo_lane",Vector2(344,312))
		return true
	if id=="cemetery" and action=="exit":
		return_to_lane()
		return true
	if id=="campo_lane" and action=="exit":
		arrive("rosario",D.DOORS.rosario.cemetery+Vector2(0,22))
		return true
	if id in D.STOPS and (action=="toda" or (id in D.BAYS and action in D.AVENIDA_JEEPS)):
		if game.city.road.driving: return true
		if id in D.BAYS and avenida_bay(game.pos*SCALE)!=action: return true
		if action=="toda": station()
		else: jeep_board(action)
		return true
	if id=="kapehan" and action=="order_cafe":
		game.life.open("shop")
		return true
	if id=="botika" and action=="pharmacy":
		game.life.open("shop")
		return true
	if not D.extra(id): return false
	if action in D.DAY_STALLS and game.time_button.is_night:
		game.info(label(action),say("Babalik ang tindera o tindero ng alas-sais ng umaga.","The vendor will return at 6 AM."),game.close_modal)
	elif action=="exit":
		if id=="triage_er":arrive("central",Vector2(158,176))
		elif id=="precinct":arrive("police",Vector2(559,275))
		elif D.restroom(id):arrive(D.parent(id),Vector2(405,159))
		elif id in D.UNITS:arrive(D.parent(id),D.LIFT_LANDING if id in D.LEVELS else Vector2(530,242))
		elif id=="doctor_office":arrive("hospital",D.DOCTOR_DOOR+Vector2(0,36))
		elif D.patient(id):arrive(D.parent(id),D.ward_door(id)+Vector2(0,36))
		elif id in D.HOSPITAL and id!="hospital":arrive("hospital",D.LIFT_LANDING)
		elif id in D.DEPARTMENTS:arrive("municipio",D.DEPARTMENTS[id]+Vector2(0,34))
		elif id=="wing_cinema":arrive("ligaya_2f",Vector2(525,269))
		elif id=="wing_terminal":arrive("terminal",Vector2(527,333))
		elif id.begins_with("wing_"):arrive(id.substr(5),Vector2(344,180))
		elif D.hall(id): arrive("campus",Vector2(344,179))
		elif D.school_room(id): arrive(D.parent(id),D.floor_door(int(id.right(1)))+Vector2(0,36))
		else: arrive(D.parent(id),D.DOORS[D.parent(id)][id]+Vector2(0,19))
	elif action=="gate": arrive("floor1",Vector2(344,264))
	elif D.hall(action):
		var up:=int(action.right(1))>int(id.right(1))
		arrive(action,Vector2(194 if up else 495,265))
		game.gesture.stairs(up)
	elif action=="old" and not game.life.cases.school_open():
		game.info(label("old"),say("Kailangan ang susi mula sa gusaling abandonado sa Kaso 002.","Find the key in the abandoned block during Case 002."),game.close_modal)
	elif action in D.ROOMS: arrive(action,Vector2(344,298))
	elif action in D.VENDORS or action=="district_host": talk(id if action=="district_host" else action)
	else: return false
	return true

# Board either at the sidewalk edge of the shelter or beside the vehicle.
# Don't cover the road, crossings or the paths between bays with prompts.
func avenida_bay(at:Vector2) -> String:
	if at.y<235 or at.y>330: return ""
	if absf(at.x-D.STOPS.avenida.x)<55: return "toda"
	for key in D.AVENIDA_JEEPS:
		if absf(at.x-D.AVENIDA_JEEPS[key].x)<68: return key
	return ""

func jeep_title(bay:String) -> String:
	if bay=="jeep_west":return say("Dyip 01   ·   via Bayan","Jeepney 01   ·   via Bayan")
	if game.world.kind=="central":return say("Dyip 02   ·   Silangan","Jeepney 02   ·   East")
	return say("Dyip 02   ·   via Central","Jeepney 02   ·   via Central")

func jeep_stops(bay:String) -> Array:
	var pivot:=D.ROUTE.find(game.world.kind)
	if bay=="jeep_east": return D.ROUTE.slice(pivot+1)
	var west:=D.ROUTE.slice(0,pivot)
	west.reverse()
	return west

func jeep_board(bay:String) -> void:
	var v=game.mission.card(jeep_title(bay),778)
	v.add_theme_constant_override("separation",12)
	game.text(v,say("Piliin ang bababaan mo.","Choose your stop.")+"     ·     "+say("Barya","Cash")+"   ₱%d"%game.coins,18,game.MINT)
	var grid:=GridContainer.new()
	grid.columns=2 if bay=="jeep_east" else 1
	grid.add_theme_constant_override("h_separation",10)
	grid.add_theme_constant_override("v_separation",8)
	v.add_child(grid)
	var short_fare:=false
	for dest in jeep_stops(bay):
		var cost:int=game.life.fare(dest)
		var price:=say("Libre","Free") if cost==0 else "₱%d"%cost
		var b=game.button(grid,label(dest)+"     ·     "+price,board_jeep.bind(bay,dest))
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size",17)
		b.disabled=cost>game.coins
		if b.disabled:
			short_fare=true
			b.modulate.a=0.56
	if short_fare:game.text(v,say("Pumili ng rutang abot ng barya mo.","Dimmed stops cost more than your cash on hand."),16,game.MUTED)
	game.button(v,say("Maglakad na lang","Keep walking"),game.close_modal)

func board_jeep(bay:String,dest:String) -> void:
	if game.world.kind not in D.BAYS or game.nearby!=bay or not is_instance_valid(game.modal):return
	if bay not in D.AVENIDA_JEEPS or avenida_bay(game.pos*SCALE)!=bay or dest not in jeep_stops(bay):return
	game.life.ride(dest)

func station() -> void:
	var origin:String=game.world.kind
	var clip:=("ride_" if game.time_button.is_night else "hours_")+origin
	var v=game.mission.card("TODA    ·    "+D.DRIVERS[origin],588,clip)
	v.add_theme_constant_override("separation",12)
	game.text(v,label(origin)+"    /    6 PM – 6 AM",17,game.MINT)
	if not game.time_button.is_night:
		if origin=="avenida":
			game.text(v,say("Alas-sais pa ng gabi ang pasada ko. Sa kaliwa ang dyip na dadaan sa Bayan. Sa kanan ang pa-Central.","My shift starts at 6 PM. Board on the left for Bayan or on the right for Central."),19)
		else: game.text(v,say("Alas-sais pa ang unang biyahe. Puwede kang maglakad o maghintay gamit ang orasan.","First ride at 6 PM. Walk along the road or use the clock to wait."),19)
	else:
		game.text(v,say("Saan ang punta mo?","Where are you headed?")+"       ₱%d"%game.coins,20)
		for dest in D.STOPS:
			if dest==origin: continue
			var fare:=0 if game.vigil.data.final==0 else D.fee(origin,dest)
			var b=game.button(v,label(dest)+"      ₱%d"%fare,ride.bind(dest))
			b.disabled=game.coins<fare
			if b.disabled: b.text+=say("   ·   Kulang","   ·   Not enough")
	game.button(v,say("Maglakad na lang","Keep walking"),game.close_modal)

func ride(dest:String) -> void:
	var origin:String=game.world.kind
	var fare:=0 if game.vigil.data.final==0 else D.fee(origin,dest)
	if game.city.road.driving or travelling or dest not in D.ROUTE or dest==origin or fare>game.coins or not game.time_button.is_night: return
	if game.nearby!="toda" or not is_instance_valid(game.modal): return
	show_trip(dest,fare,false)

func show_trip(dest:String,fare:int,jeep:bool) -> void:
	travelling=true
	game.coins-=fare
	var origin:String=game.world.kind
	var title=say("Jeep","Jeepney") if jeep else "TODA"
	var driver=4 if jeep else D.DRIVER_LOOK[origin]
	var who=game.player_name if jeep else D.DRIVERS[origin]
	var v=game.mission.card(label(dest),658)
	game.text(v,title+"    ·    "+who+"    ·    ₱%d"%fare,18,game.MINT)
	var lane:=RideStrip.new()
	v.add_child(lane)
	lane.setup(game,jeep,driver)
	game.mission.sounds.play("horn",-7)
	var tween=game.modal.create_tween()
	tween.tween_method(lane.advance,0.0,.60,.60)
	tween.tween_callback(func():game.mission.sounds.play("motor",-3,1.04 if jeep else 1.39))
	tween.tween_method(lane.advance,.60,1.30,.70)
	tween.tween_callback(disembark.bind(dest,jeep))

# Build the destination before sampling its curved sidewalks and collision map.
func alight(dest:String) -> void:
	arrive(dest,Vector2(270,170))
	var w=game.world
	for step in 40:
		for side in [-1,1]:
			var x:=270+step*8*(1 if step%2==0 else -1)
			var feet:Vector2=w.sidewalk(x,side,31.0)
			if w.in_traffic(feet) or not w.free_at(feet/SCALE):continue
			if not (w.free_at((feet+Vector2(6,0))/SCALE) and w.free_at((feet-Vector2(6,0))/SCALE)):continue
			if step<25 and game.population.closest_to(feet)!=null:continue
			game.pos=feet/SCALE
			if dest=="hub":game.hub_pos=game.pos
			game.update_sprite(false)
			game.update_world()
			return

func disembark(dest:String,jeep:=false) -> void:
	travelling=false
	if jeep:
		alight(dest)
		game.life.save()
	else:
		arrive(dest,D.STOPS[dest]+Vector2(0,28))

# The optional guide shares the existing gold marker without changing the case.
func select_job(id:String) -> void:
	game.city.s.active=""
	tracked=id
	game.close_modal()
	game.kit.refresh()
	game.update_world()

func task_contact() -> String:
	if game.city.focus()!="":return game.city.destination()
	if tracked=="": return ""
	return JOBS[tracked][1+jobs[tracked]]

func route_point() -> Vector2:
	var estate=game.vigil.estate
	var here:String=game.world.kind
	# An annex has a real exit even when it shares its map key with the destination.
	if game.world.design and game.world.design.in_annex():
		if here=="mall" and game.city.cases.at_mall() and game.world.design.id in game.world.Isidro.FLOORS:
			return game.world.design.portals.floors
		return game.world.exits.exit
	if game.world.wild:
		if estate.open() and not estate.resolved():return estate.waypoint(game.world.wild)
		if here=="uwakan":return Vector2(Wild.GATES[here][1],366)
		if here=="eresa":return Vector2(Wild.GATES[here][0],32)
		if here=="eresa_hall":return game.world.wild.points.outside
		if here=="eresa_landing":return game.world.wild.points.downstairs
		return game.world.wild.points.get("corridor",Vector2.INF)
	if game.mission.teaser_pending:return game.world.exits.get("exit",Vector2.INF)
	if game.world.passage:
		var north:bool=task_contact() in ["cemetery","wing_cemetery"] or (game.life.cases.ready() and game.life.cases.dest()=="cemetery")
		return game.world.exits.cemetery if north else game.world.exits.exit
	if tracked=="" and game.city.focus()=="" and estate.open() and not estate.resolved():
		if here in ["hub","apartment_map"]:
			var north=estate.D.ROOMS[estate.index()]=="uwakan"
			return Vector2(Wild.GATES[here][0 if north else 1],32 if north else 366)
		if here in D.ROUTE:return game.city.edge("hub")
		return game.world.exits.get("exit",Vector2.INF)
	if tracked=="" and game.city.focus()=="" and game.vigil.estate.tide.guiding():
		var tide=game.vigil.estate.tide
		var place=game.world.kind
		var radio=tide.book.radio
		var chapter=tide.book.finale if tide.book.finale.active() else tide.book.uling
		if radio.active() or chapter.active():
			if radio.here() or chapter.here():return Vector2.INF
			if game.world.exits.has(tide.entrance()):return game.world.exits[tide.entrance()]
			if place in D.ROUTE:return game.city.edge(chapter.district() if chapter.active() else radio.TAPES[radio.n][1])
			return game.world.exits.get("exit",Vector2.INF)
		if tide.here():return Vector2.INF
		var case_id=tide.x.coast
		var target=tide.FILES[case_id][0] if place=="municipio" else tide.entrance()
		if game.world.exits.has(target):return game.world.exits[target]
		if place in D.ROUTE:return game.city.edge(tide.DISTRICTS[case_id])
		return game.world.exits.get("exit",Vector2.INF)
	if game.expansion.has_route():return game.expansion.route()
	if game.city.focus()!="":return game.city.marker()
	if tracked=="": return game.mission.route_point()
	var w=game.world
	var id:String=w.kind
	var dest:=task_contact()
	if dest==id:
		if game.indoor_residents==null or game.indoor_residents.people.is_empty(): return Vector2.INF
		return game.indoor_residents.people[0].feet.position
	if w.exits.has(dest): return w.exits[dest]
	if D.hall(id) and D.school_room(dest):
		var current:=int(id.right(1))
		var adjacent:=current+signi(int(dest.left(1))-current)
		return w.exits["floor"+str(adjacent)]
	if id not in D.ROUTE: return w.exits.get("exit",Vector2.INF)
	var goal:="palengke" if dest=="books" else D.district(dest)
	if goal==id: return w.exits.gate
	return Vector2(651 if D.ROUTE.find(id)<D.ROUTE.find(goal) else 36,203)

func instruction(job:String) -> String:
	var state:int=jobs[job]
	if state==2: return say("Naihatid na. Natanggap mo na ang bayad.","Delivered. Payment received.")
	if job=="books":
		if state==0: return say("Hanapin si Aling Mila sa puwesto ng aklat sa palengke.","Meet Aling Mila at the book stall in the market.")
		return say("Iabot ang mga aklat kay Gng. Belen sa aklatan, silid 201.","Bring the books to Mrs. Belen in the library, room 201.")
	if state==0: return say("Kausapin si Aling Pilar sa munisipyo sa bayan.","Speak with Aling Pilar at town hall.")
	return say("Dalhin ang cassette kay DJ Amihan sa Radyo Isidro, silid 505.","Take the cassette to DJ Amihan at Radio Isidro, room 505.")

func journal() -> void:
	if game.mission.locked or travelling: return
	if game.quest_drawer.visible: game.toggle_quest_drawer()
	var v=game.mission.card(say("MGA PABOR","ERRANDS"),612)
	game.modal.name="Errands"
	for job in JOBS:
		var data:Array=JOBS[job]
		var status:String=[say("Bukas","Available"),say("Dala mo","In your bag"),say("Tapos","Done")][jobs[job]]
		game.text(v,tr(data[0])+"    /    ₱%d    ·    "%data[3]+status,19,game.MINT if jobs[job]==2 else game.GOLD)
		game.text(v,instruction(job),18)
		if jobs[job]!=2:
			var chosen:bool=tracked==job
			var caption:=say("Ipakita ang daan","Show route") if not chosen else say("Itigil ang pagsubaybay","Stop tracking")
			game.button(v,caption,select_job.bind("" if chosen else job),chosen)
	game.button(v,say("Mapa ng bayan","Town map"),regional)
	game.button(v,tr("Isara"),game.close_modal)

func talk(contact:String) -> void:
	if game.expansion.community.contact(contact):return
	if contact in D.PORTS:game.expansion.visit(contact);return
	if contact in D.NEW:game.city.cases.talk(contact);return
	if contact.begins_with("wing_"):
		game.ext.search()
		return
	if game.life.state.q>=11 and ((contact=="church" and game.ending_choice=="gentle") or (contact=="police" and game.ending_choice=="evidence")):
		var note="family" if contact=="church" else "proof"
		if note not in game.ext.x.vows:
			game.ext.x.vows.append(note)
			game.life.earn(20,2,D.ROOMS[contact][2])
			game.life.fright(-25)
			game.life.save()
		var box=game.mission.card(D.ROOMS[contact][2],710,"v60_"+note)
		game.text(box,game.ext.line(note),20)
		game.button(box,tr("Isara"),game.close_modal)
		return
	var vendor:=D.VENDORS.has(contact)
	var who:String=D.VENDORS[contact] if vendor else D.ROOMS[contact][2]
	var vendor_lines:={
		"fish":say("Bago magbukang-liwayway, narito na ang unang huli ng mga bangka.","The first catch comes here before dawn."),
		"fruit":say("Doon sa may mga aklat si Mila. Kanina pa naghahanap ng mauutusan.","Mila at the book stall has been looking for a courier."),
		"bakery":say("Amoy mo ang pandesal? Isang tray na lang ang natira.","Smell that bread? Just one tray of pandesal left."),
		"rice":say("Nasa tapat ng mga prutas ang bigasan namin. Isang sakay lang mula sa kanto.","Our rice stall is across from the fruit stand, one ride from the corner."),
		"flowers":say("Para sa pagtatapos ang mga sampaguita. Sa silangan ang paaralan.","The jasmine garlands are for graduation. The school is east of here.")
	}
	for job in JOBS:
		var data:Array=JOBS[job]
		if contact!=data[1] and contact!=data[2]: continue
		var starts:bool=contact==data[1]
		var offer:bool=starts and jobs[job]==0
		var finish:bool=not starts and jobs[job]==1
		if not starts and jobs[job]==0: break
		var job_clip:="done_"+contact
		if offer: job_clip="offer_"+job
		elif finish: job_clip="finish_"+job
		elif jobs[job]==1: job_clip="remind_"+job
		var job_panel=game.mission.card(who,602,job_clip)
		game.text(job_panel,tr(data[0])+"     ·     ₱%d"%data[3],18,game.MINT)
		var line:=instruction(job)
		if offer:
			line=say("Sira ang gulong ng kariton ko. Puwede mo bang dalhin ang mga donasyong aklat kay Gng. Belen sa silid 201?","My cart has a flat tire. Could you take these donated books to Mrs. Belen in room 201?") if job=="books" else say("May nahanap akong lumang cassette sa munisipyo. Pakihatid kay DJ Amihan sa silid 505. Boses daw ng unang tagapagbalita natin.","We found an old cassette at town hall. Can you take it to DJ Amihan in room 505? It might be our first broadcaster’s voice.")
		elif finish: line=say("Salamat! May mababasa na ang mga bata sa Sabado.","Thank you! The children will have books for Saturday.") if job=="books" else say("Lola ko ’yan! Akala ko wala nang kopya ng boses niya. Isasahimpapawid ko ito mamaya.","That’s my grandmother! I thought no recording of her voice survived. I’ll put it on the air tonight.")
		game.text(job_panel,line,20)
		if offer or finish: game.button(job_panel,say("Tanggapin","Accept") if offer else say("Iabot at kunin ang bayad","Deliver and collect payment"),advance.bind(job,contact),true)
		if vendor:game.button(job_panel,say("Tingnan ang paninda","Browse goods"),game.expansion.market.shop.bind(contact))
		game.button(job_panel,tr("Isara"),game.close_modal)
		return
	var clip:="" if contact in D.DEPARTMENTS else ("v60_site_"+contact if contact in D.SITES else ("vendor_" if vendor else "room_")+contact)
	var v=game.mission.card(who,738 if vendor else 602,clip)
	if vendor:
		var photo:=TextureRect.new()
		photo.texture=load("res://assets/isidro/"+contact+".png")
		photo.custom_minimum_size.y=310
		photo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		photo.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		v.add_child(photo)
	game.text(v,vendor_lines[contact] if vendor else tr(D.ROOMS[contact][3]),20)
	if vendor:game.button(v,say("Bumili o magbenta","Buy or sell"),game.expansion.market.shop.bind(contact))
	elif contact=="kapehan":game.button(v,say("Tingnan ang menu","See menu"),game.life.open.bind("shop"),true)
	elif contact=="botika":game.button(v,say("Bumili ng gamot","Buy medicine"),game.life.open.bind("shop"),true)
	elif game.life.trading(): game.button(v,say("Bumili o magbenta","Buy or sell"),game.life.open.bind("shop"))
	game.button(v,tr("Isara"),game.close_modal)


func advance(job:String,contact:String) -> void:
	var data:Array=JOBS[job]
	var bag=game.kit.inventory
	if not is_instance_valid(game.modal): return
	if jobs[job]==0 and contact==data[1]:
		jobs[job]=1
		game.city.s.active=""
		tracked=job
		bag.add_pickup(job)
		game.kit.unread=true
	elif jobs[job]==1 and contact==data[2] and bag.extra.has(job):
		jobs[job]=2
		if tracked==job: tracked=""
		bag.extra.erase(job)
		game.coins+=data[3]
		game.life.earn(25,2,D.ROOMS[contact][2])
	else: return
	game.mission.sounds.play("paper")
	game.close_modal()
	game.life.save()

func regional(level:=0) -> void:
	var kit=game.kit
	kit.layout("map",say("MAPA NG SAN ISIDRO","SAN ISIDRO MAP"))
	var root=kit.root
	kit.button(root,say("SILANGAN","EAST"),Rect2(355,0,157,41),east)
	kit.button(root,"BARANGAY",Rect2(524,0,157,41),kit.show_map.bind(true))
	kit.button(root,say("PABOR   [J]","ERRANDS   [J]"),Rect2(690,0,170,41),journal)
	var zone:=D.district(game.world.kind)
	if zone not in D.ROUTE: zone="apartment_map" if game.world.exits.has("rest") else "hub"
	var i:=0
	for area in ["hub","bayan","palengke","campus"]:
		var x:=7+i*286
		var active:bool=zone==area
		kit.caption(root,label(area),Rect2(x,70,273,31),18,kit.GOLD if active else kit.PAPER)
		var chart:=Chart.new()
		root.add_child(chart)
		game.place(chart,Rect2(x,104,273,152))
		chart.setup(game,area,false)
		chart.mouse_filter=Control.MOUSE_FILTER_IGNORE
		kit.charts.append(chart)
		var detail:String=[say("Barangay Hall, tindahan, court","Barangay hall, store, court"),say("Botika, munisipyo, kapehan","Pharmacy, town hall, café"),say("6 na puwesto   ·   Aling Mila","6 stalls   ·   Aling Mila"),say("5 palapag   ·   25 silid","5 floors   ·   25 rooms")][i]
		kit.caption(root,detail,Rect2(x,264,277,29),15,kit.MUTED)
		i+=1
	kit.caption(root,tr("Dito ka")+"   ·   "+kit.location(),Rect2(8,302,571,38),18,kit.MINT)
	var brief=kit.glance.info
	var room=brief.target if D.school_room(brief.target) else ""
	var next_stop=brief.code+"   ·   "+brief.place
	if brief.via!="":next_stop+="   /   "+brief.via
	kit.caption(root,next_stop,Rect2(580,297,556,50),16,kit.GOLD)
	game.menu_rule(root,Rect2(7,351,1130,1),Color("#45605b"))
	var current:String=game.world.kind
	if level==0:
		level=int(D.parent(current).right(1)) if D.school_room(current) else (int(current.right(1)) if D.hall(current) else 1)
	kit.caption(root,say("PAARALAN","SCHOOL")+"    /    "+tr(D.FLOORS[level]),Rect2(8,375,455,34),19,kit.GOLD)
	for floor_no in range(1,6):
		var floor_text="F%d"%floor_no
		if room!="" and room.left(1)==str(floor_no):floor_text+="  ·  "+room
		kit.button(root,floor_text,Rect2(501+128*(floor_no-1),366,119,42),regional.bind(floor_no),level==floor_no)
	for index in 5:
		var key:=str(level*100+index+1)
		var x:=8+228*index
		var data:Array=D.ROOMS[key]
		kit.caption(root,key,Rect2(x,430,215,25),16,kit.GOLD if current==key or room==key else kit.MINT)
		kit.caption(root,tr(data[0]),Rect2(x,456,219,59),17,kit.PAPER)
		kit.caption(root,data[2],Rect2(x,509,218,26),15,kit.MUTED)
	game.menu_rule(root,Rect2(7,548,1130,1),Color("#45605b"))
	kit.caption(root,"TODA    /    6 PM – 6 AM     ·     ₱10 – ₱25",Rect2(8,565,466,31),17,Color("#ffad81"))
	kit.caption(root,say("Kahel ang sakayan. Lumapit sa tricycle at pindutin ang E.","Orange marks a stop. Walk up to a tricycle and press E."),Rect2(479,565,664,38),16,kit.PAPER)

func east():
	var kit=game.kit
	kit.layout("map",say("SILANGAN","EAST DISTRICT"))
	var brief=kit.glance.info
	var root=kit.root
	kit.button(root,say("LABAS","OUTSKIRTS"),Rect2(321,0,166,41),outskirts)
	kit.button(root,say("BAYAN","TOWN"),Rect2(493,0,149,41),regional)
	kit.button(root,say("MGA BIYAHE","TRAVEL"),Rect2(650,0,208,41),game.life.open.bind("routes"))
	var i:=0
	for area in ["avenida","central","rosario","bridge"]:
		var x:=7+i*286
		kit.caption(root,label(area),Rect2(x,78,270,33),19,kit.GOLD if area==D.district(game.world.kind) else kit.MINT)
		var chart:=Chart.new()
		root.add_child(chart)
		game.place(chart,Rect2(x,119,272,152))
		chart.setup(game,area,false)
		chart.mouse_filter=Control.MOUSE_FILTER_IGNORE
		kit.charts.append(chart)
		var j:=0
		for key in D.DOORS[area]:
			var locked:bool=key=="old" and not game.life.cases.school_open()
			var focus:bool=key==brief.target or key==D.parent(brief.target) or (key=="hospital" and D.hospital_interior(brief.target))
			kit.caption(root,("◆  " if focus else "")+label(key)+("   ×" if locked else ""),Rect2(x,287+j*42,275,38),16,kit.GOLD if focus else (kit.MUTED if locked else kit.PAPER))
			j+=1
		i+=1
	kit.caption(root,say("Dyip 01 at 02   ·   TODA sa gabi","Jeepneys 01 & 02   ·   Night TODA"),Rect2(7,408,280,24),14,kit.MINT)
	game.menu_rule(root,Rect2(6,434,1130,1),Color("#3e5958"))
	kit.caption(root,tr("Dito ka")+"    ·    "+kit.location(),Rect2(8,455,782,45),19,kit.MINT)
	kit.caption(root,brief.code+"   ·   "+brief.place+"\n"+brief.task,Rect2(8,502,786,97),17,kit.PAPER)
	kit.button(root,say("MGA KASO","CASES"),Rect2(814,499,314,52),game.life.open.bind("case"))

func outskirts():
	var kit=game.kit
	kit.layout("map",say("LABAS NG BAYAN","OUTSKIRTS"))
	kit.button(kit.root,"SALINA",Rect2(348,0,157,41),game.expansion.atlas)
	kit.button(kit.root,say("SILANGAN","EAST"),Rect2(521,0,155,41),east)
	kit.button(kit.root,say("BIYAHE","TRAVEL"),Rect2(683,0,175,41),game.life.open.bind("routes"))
	var i=0
	for area in D.EXTENDED:
		var x=9+226*i
		var here=area==D.district(game.world.kind)
		kit.caption(kit.root,label(area),Rect2(x,93,214,62),18,kit.GOLD if here else kit.MINT)
		var chart=Chart.new()
		kit.root.add_child(chart)
		game.place(chart,Rect2(x,161,213,119))
		chart.setup(game,area,false)
		chart.mouse_filter=Control.MOUSE_FILTER_IGNORE
		kit.charts.append(chart)
		var j=0
		for key in D.DOORS[area]:
			var pin=key==game.vigil.estate.tide.entrance() if game.vigil.estate.tide.guiding() else (key==game.city.cases.stop_id() or key==game.city.destination())
			kit.caption(kit.root,("◆ " if pin else "")+label(key),Rect2(x,293+j*62,217,60),16,kit.GOLD if pin else kit.PAPER)
			j+=1
		i+=1
	var tide=game.vigil.estate.tide
	var footer=tide.objective() if game.vigil.estate.resolved() else kit.location()+"    /    "+game.city.cases.objective()
	kit.caption(kit.root,footer,Rect2(12,462,1105,83),18,kit.MINT)
