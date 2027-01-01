extends Node2D
const Routes=preload("res://scripts/walk_routes.gd")
const S=Vector2(6.88,3.84)
const Art=preload("res://scripts/shore.gd")
const D=preload("res://scripts/district_data.gd")
var host
var g
var w
var age=0.0
var clock=0.0
var timer=0.0
var street=false
var shed=Vector2.ZERO
var cart=Vector2.ZERO
var vendor_name=""
var shelter
var sound_delay=2.0
var outage=0.0
var lamps
var rare=0.0
var omen=0.0
var actor
var mirror
var camera=false
var kind=-1
var event_id=-1
const Rain=preload("res://scripts/rain_pose.gd")
var raining:=false
var was_storm:=false
var shutters={}
var seats=[]
var children=[]
var seller
var parade
var hand
var bag
var work_zone=false
var scold=0.0
var first=true
var gear=preload("res://scripts/rain_gear.gd").new()
var pool=preload("res://scripts/water_trace.gd").new()
var dog_ready=true
var active_ride=false
const Details=preload("res://scripts/kanto_details.gd")
var details=[]
func setup(system):
	host=system
	g=host.g
	w=g.world
	for piece in w.get_children():
		if piece is Details:details.append(piece)
	w.add_child(self)
	gear.setup(g)
	w.add_child(pool)
	name="SanIsidroLife"
	z_index=570
	actor=Art.art(w,"people90",Vector2.ZERO,187)
	hand=Art.art(g.actor,"hand90",Vector2.ZERO,4)
	hand.visible=false
	rare=randf_range(60,132)
	if g.night_material:lamps=g.night_material.get_shader_parameter("lamps")
	street=w.kind in D.ROUTE
	if street:
		shed=w.sidewalk(D.MARKET_SHED_X if w.kind=="palengke" else 247,-1,31)
		var cart_x:=289 if w.kind in D.NEW_STREETS else 462
		if w.kind=="hub":cart_x=205
		if w.kind=="apartment_map":cart_x=395
		if w.kind=="palengke":cart_x=154
		cart=w.sidewalk(cart_x,1,39)
		shelter=Art.art(w,"shelter",shed,int(shed.y)-1)
		if w.kind=="palengke":shelter.scale.x=.82
		seller=Art.art(w,"vendor",cart,int(cart.y))
		var q=g.ext.view
		work_zone=w.kind in ["avenida","works"] and g.life.state.day%3==1
		if is_instance_valid(q) and q.street:q.service.works=work_zone
		for i in 3:
			var a=Art.art(w,"person",shed+Vector2(-17+12*i,3),int(shed.y)+2)
			a.identity=4+posmod(7*i+g.life.state.day+w.kind.hash(),24)
			seats.append(a)
		for j in 4:
			var child=Art.art(w,"school" if j<3 else "family",Vector2.ZERO,188)
			child.identity=[31,32,35,8][j]
			children.append(child)
		if w.kind in ["bayan","hub"]:
			for shop in (["kapehan","botika"] if w.kind=="bayan" else ["store","hardware"]):
				shutters[shop]=Art.art(w,"shutter90",w.exits[shop]-Vector2(0,9),153)
		parade=Art.art(w,"fiesta90",Vector2(345,150),126)
	if w.kind in D.PORTS:
		var j=D.PORTS.keys().find(w.kind)
		host.clue_pos=host.Point[j]
		for shift in [Vector2.ZERO,Vector2(0,19),Vector2(-27,20),Vector2(26,5),Vector2(42,56)]:
			if w.free_at((host.Point[j]+shift)/S):host.clue_pos=host.Point[j]+shift;break
		for obj in w.get_children():
			if obj is Art and obj.kind==w.kind:mirror=obj
	if is_instance_valid(g.time_button):advance(0.0)
func adjust(level):
	for a in get_children():
		if a is AudioStreamPlayer2D:
			if level==0:a.stop();a.queue_free()
			else:a.volume_db=a.get_meta("gain")+linear_to_db(level*.01)
func effect(name90,pt,volume=-15.0,rate=1.0):
	if g.audio.fx_percent==0:return
	var clip="res://assets/audio40/fx/"+name90+".wav"
	if name90=="whisper":
		if not g.mission.voice.enabled:return
		clip=g.mission.voice.path_for("wind90")
	if not ResourceLoader.exists(clip):return
	var a=AudioStreamPlayer2D.new()
	add_child(a)
	a.stream=load(clip)
	a.position=Vector2(344,192)+(pt-g.pos*S)*1.9
	a.pitch_scale=rate
	a.set_meta("gain",volume-minf(24,(g.pos*S).distance_to(pt)*.074))
	a.volume_db=a.get_meta("gain")+linear_to_db(g.audio.fx_percent*.01)
	a.max_distance=1500
	a.panning_strength=1.8
	a.finished.connect(a.queue_free)
	a.play()
func advance(dt):
	if not is_instance_valid(g.time_button):return
	age+=dt
	w.downpour=not w.is_indoor() and is_instance_valid(g.ext.view) and g.ext.view.level>=2
	for piece in details:piece.tick(g,dt)
	gear.tick(age)
	pool.tick(dt)
	timer-=dt
	sound_delay-=dt
	scold-=dt
	omen=maxf(0,omen-dt)
	if timer>0:return
	timer=.05
	var wet=is_instance_valid(g.ext.view) and g.ext.view.level>=1
	var n=g.time_button.is_night
	var minute=g.game_minutes
	var quiet=g.quiet_night()
	if street:
		work_zone=w.kind in ["avenida","works"] and g.life.state.day%3==1
		if is_instance_valid(g.ext.view) and g.ext.view.street:g.ext.view.service.works=work_zone
		var open=minute>=330 and minute<1375 and not quiet and not w.downpour
		host.community.shutters(n)
		for id in shutters:shutters[id].visible=host.closed(id)
		seller.visible=open
		vendor_name="Taho" if minute<620 else ("Fishball" if minute<1080 else "Balut")
		seller.motion=0 if minute<620 else (1 if minute<1080 else 2)
		seller.queue_redraw()
		shelter.visible=true
		var bus_near=false
		var q=g.ext.view
		if is_instance_valid(q) and q.street and q.lanes.size()>4:
			var a=q.lanes[4]
			if a[0].visible and a[3]>0 and not a[4]:
				bus_near=true
				actor.position=Vector2(a[0].position.x+19,a[0].position.y)
				actor.z_index=int(actor.position.y)+3
				actor.kind="exchange"
				actor.identity=seats[0].identity
				actor.time=age
				actor.motion=a[3]
				actor.queue_redraw()
				actor.show()
			else:actor.hide()
			if sound_delay<=0 and not quiet:
				var best=290
				var near_car
				for entry in q.lanes:
					if not entry[0].visible:continue
					var distance=entry[0].position.distance_to(g.pos*S)
					if distance<best:near_car=entry;best=distance
				if near_car:
					var sound="motor" if near_car[2]>18 else ("brake90" if randf()<.68 else "horn90")
					if near_car[5].get("special")!=null and near_car[5].special>0:sound="siren90"
					effect(sound,near_car[0].position,-16,randf_range(.85,1.13))
				sound_delay=randf_range(3.5,7)
		for i in seats.size():
			seats[i].visible=not quiet and (not n or (minute<1320 and minute>=1080 and i==0)) and (not bus_near or i>0)
			seats[i].ghost=false
			seats[i].time=age
			if not bus_near and active_ride and i==0:
				seats[i].identity=4+posmod(seats[i].identity-4+6,24)
			seats[i].queue_redraw()
		active_ride=bus_near
		var evacuation=wet and q.level>=3 and host.x.safe_day!=g.life.state.day
		var school=(minute>=360 and minute<490) or (minute>=900 and minute<1040)
		for j in 4:
			var p=children[j]
			var u=fposmod(age*24+33*j,790)
			var sign_dir=1 if minute<760 else -1
			var px=u-45 if sign_dir==1 else 734-u
			var family=j==3
			if family and evacuation:px=389
			p.visible=not quiet and ((family and evacuation) or (not n and (family or (school and not evacuation))))
			if not p.visible:continue
			p.position=w.sidewalk(px,1 if family else -1,30)
			if not family and w.kind=="campus":
				var k=smoothstep(0,1,clampf((minute-(361 if sign_dir>0 else 900)-j*9)/80.0,0,1))
				if sign_dir<0:k=1-k
				var from_x=73 if j%2==0 else 620
				p.position=w.sidewalk(lerpf(from_x,344,minf(1,k*1.12)), -1,30).lerp(Vector2(344,154),smoothstep(.89,1,k))
				p.modulate.a=1-smoothstep(.92,1,k)
				sign_dir*=(1 if j%2==0 else -1)
			# Keep children on the pavement, including both ends of the bridge.
			var pad:=Vector2(15,3) if family else Vector2(5,3)
			if not Routes.fits(w,p.position,pad):
				var found:=false
				for inset in [27,34,37,41,45]:
					var adjusted:Vector2=w.sidewalk(p.position.x,1 if family else -1,inset)
					if Routes.fits(w,adjusted,pad):
						p.position=adjusted
						found=true
						break
				if not found:
					p.hide()
					continue
			p.z_index=int(p.position.y)
			p.time=age
			p.motion=0 if family and evacuation else sign_dir
			p.ghost=wet
			p.queue_redraw()
		parade.visible=g.ext.festival() and not quiet
		parade.time=age
		parade.queue_redraw()
		if (wet or raining) and is_instance_valid(g.population):
			for person in g.population.people:
				var under_roof=person.cover.is_finite() and person.feet.position.distance_to(person.cover)<1.0
				Rain.equip(person.sprite,wet and not under_roof,posmod(person.profile,5),gear.gust)
		raining=wet
	if is_instance_valid(g.population):
		if street and (w.downpour or was_storm):g.population.rain_stops(w.downpour,shed)
		was_storm=w.downpour
		var aware=omen>0 or pool.life>0 or (is_instance_valid(g.life.encounter) and g.life.encounter.visible) or g.city.cases.hunting or (is_instance_valid(g.ext.view) and g.ext.view.haunted>0)
		var source:Vector2=pool.position if pool.life>0 else g.pos*S
		if g.city.cases.hunting and is_instance_valid(g.city.cases.spirit):
			source=g.city.cases.spirit.position
		elif is_instance_valid(g.life.encounter):
			source=g.life.encounter.position
		if is_instance_valid(g.indoor_residents) and g.indoor_residents!=g.population:
			g.indoor_residents.react(source,aware)
		g.population.react(source,aware)
		if w.design and w.design.cast:w.design.cast.react(source,aware)
	if is_instance_valid(hand):
		hand.visible=gear.gear!=1 and not (is_instance_valid(g.gesture) and (g.gesture.in_seat or g.gesture.acting or g.gesture.phone_lift>0)) and (g.mission_active() or host.x.errand!="" or host.x.stage==1 or g.life.state.tool>0)
		hand.position=Vector2(-14 if g.facing==1 else 14,-21)*w.adult_height()/26
		hand.motion=3 if host.x.errand!="" else g.life.state.tool
		hand.queue_redraw()
	if n and g.quest_step>=g.Step.DONE and not quiet and not g.city.cases.hunting and not host.at_case():
		rare-=.05
		if rare<=0:
			rare=randf_range(160,280)
			if street:
				outage=7.0
				if wet:
					var near_x=clampf(g.pos.x*S.x+54,40,646)
					pool.show_at(Vector2(near_x,w.street_y(near_x)))
					effect("whisper",pool.position,-10)
			elif w.is_indoor():scare([2,5,8].pick_random())
	if street and n and wet and g.ext.view.level==3 and first:
		outage=7.0
		first=false
	if outage>0 and lamps!=null and g.night_material:
		outage=maxf(0,outage-.05)
		var lights=lamps.duplicate()
		for i in lights.size():
			if outage>0 and outage<6.96-lights[i].x*.004 and outage>.002*lights[i].x:lights[i].w=0
		g.night_material.set_shader_parameter("lamps",lights)
	if w.kind=="convent" and is_instance_valid(g.indoor_residents) and not g.indoor_residents.people.is_empty():
		var reveal=host.x.case>3 or (host.x.case==3 and (host.x.stage==2 or omen>0))
		g.indoor_residents.people[0].feet.modulate=Color(.53,1,.86,.36+sin(age*2)*.15) if reveal else Color.WHITE
	if is_instance_valid(mirror):
		mirror.ghost=omen>0 and kind in [2,9]
		mirror.queue_redraw()
	if (g.city.cases.hunting or (g.world.kind=="court" and g.mission_active())) and dog_ready:
		effect("bark90",g.pos*S+Vector2(-94,-15),-9)
		dog_ready=false
	if not g.city.cases.hunting and g.world.kind!="court":dog_ready=true
	queue_redraw()
func near(p):
	var act=""
	var label=""
	if street:
		if p.distance_to(shed)<31:
			act="shed90";label=host.t("Hintayan ng bus","Bus stop")
		elif seller.visible and p.distance_to(cart)<29:
			act="vendor90";label=vendor_name+"   ₱15"
		elif children[3].visible and g.ext.view.level>=3 and g.life.state.day!=host.x.safe_day and p.distance_to(children[3].position)<28:
			act="rescue90";label=host.t("Tulungan silang lumikas","Help them evacuate")
	if act!="":
		g.nearby=act
		w.place_names[act]=label
func scare(i):
	kind=i
	omen=4.0
	effect("whisper",Vector2(344+(-132 if i%2==0 else 138),147),-5)
	if i in [0,4,5,9]:effect("bark90",Vector2(224,221),-10)
	if i==3:
		for j in 3:
			var delay=g.get_tree().create_timer(j*.45)
			delay.timeout.connect(ring.bind(j))
	if i==6:g.mission.sounds.play("incoming")
	if i==2 and not is_instance_valid(mirror):
		mirror=Art.art(w,"mirror",Vector2(240,151),139)
		mirror.ghost=true
	if i==9:g.mission.flicker()
func ring(j):
	if is_inside_tree():g.mission.sounds.play("charm",-3,1.45 if j<2 else .7)
func warn():
	if scold>0 or not g.ext.view.service.officer.visible:return
	scold=8
	host.x.fines+=1
	g.life.toast(host.t("Enforcer • Huminto sa guhit. May tumatawid!","Officer • Stop at the line. Pedestrians crossing!"))
	effect("horn90",Vector2(429,230),-8)
# Offerings sit on the fountain ledge, leaving the paved approach walkable.
func vigil_lights():
	var estate=g.vigil.estate
	if not estate.resolved():return
	var public_record=estate.x.verdict==0
	var ribbon=[Color("f1b461"),Color("c8716e"),Color("91d1f5")][estate.x.ending]
	for side in [-1,1]:
		var x0=344+side*23
		for k in 9:
			draw_rect(Rect2(x0+side*floor(k*.46),281+k,3,1),ribbon)
		draw_rect(Rect2(x0-2,280,6,3),ribbon.lightened(.3))
		for j in (4 if public_record else 1):
			var x1=344+side*(18+j*5)
			var y1=296-floor(j*.8)
			var p=Vector2(x1,y1)
			draw_rect(Rect2(x1-2,y1-5,5,7),Color("412629"))
			draw_rect(Rect2(x1-1,y1-4,3,5),Color("f7d1a0"))
			if estate.x.verdict==1:continue
			var flame=p-Vector2(0,6+round(sin(age*4+x1)))
			for radius in [9,6,3]:draw_circle(flame,radius,Color("ffc45828"))
			draw_rect(Rect2(flame,Vector2(1,3)),Color("fff7c3"))

func _draw():
	if w.kind=="bayan" and g.vigil and g.vigil.data.has("eresa"):vigil_lights()
	var trail=g.city.cases
	if trail.at_stop() and trail.progress()%3==1 and not trail.hunting and g.time_button.is_night and not trail.s().clue:
		var spot:Vector2=trail.trace_point()
		preload("res://scripts/case_art.gd").draw_stand(self,spot,age)
		var sparkle:=spot+Vector2(24,-35+round(sin(age*3)*2))
		draw_circle(sparkle,10,Color("eabe5338"))
		draw_rect(Rect2(sparkle-Vector2(1,6),Vector2(2,12)),Color("fff2ae"))
		draw_rect(Rect2(sparkle-Vector2(4,1),Vector2(8,2)),Color("ffe095"))
	if host.at_case() and host.x.stage==1 and omen<=0:
		preload("res://scripts/case_art.gd").draw_stand(self,host.clue_pos,age)
		var p=host.clue_pos+Vector2(23,-25+sin(age*3)*3)
		if w.kind=="convent":
			# Brass bell on the left arch, separate from the courtyard door.
			var bell:Vector2=host.clue_pos+Vector2(26,-51)
			draw_rect(Rect2(bell+Vector2(-12,-11),Vector2(24,4)),Color("362621"))
			draw_circle(bell+Vector2(0,8),3,Color("d88839"))
			for j in 7:
				var width:=4+int(j*.55)
				draw_rect(Rect2(bell+Vector2(-width-1,-7+2*j),Vector2(2*width+2,2)),Color("502820"))
				draw_rect(Rect2(bell+Vector2(-width,-7+2*j),Vector2(2*width-2,2)),Color("c38b42"))
				draw_rect(Rect2(bell+Vector2(1-width,-7+2*j),Vector2(2,2)),Color("ffe6a5"))
			draw_rect(Rect2(bell+Vector2(-9,5),Vector2(18,2)),Color("f5bd65"))
			p=bell+Vector2(0,-17+sin(age*3)*2)
		draw_circle(p,7,Color("ffcc6334"))
		draw_rect(Rect2(p-Vector2(1,5),Vector2(2,10)),Color("fff2ae"))
		draw_rect(Rect2(p-Vector2(5,1),Vector2(10,2)),Color("ffe095"))
	if street and work_zone:
		for j in 4:
			var px=78+j*24
			var y=w.street_y(px)+21
			for k in 9:draw_rect(Rect2(px-k*.43,y-10+k,2+k*.8,2),Color("f7edd4" if k in [3,4] else "de6e38"))
			draw_rect(Rect2(px-4,y,12,2),Color("252636"))
	if street and work_zone:
		var board=Vector2(130,w.street_y(130)+25)
		draw_rect(Rect2(board-Vector2(23,8),Vector2(46,10)),Color("191f28"))
		draw_string(ThemeDB.fallback_font,board-Vector2(20,0),host.t("LIKÓ  [N]","DETOUR [N]"),HORIZONTAL_ALIGNMENT_LEFT,-1,6,Color("ffe296"))
	if omen<=0:return
	var dt=4-omen
	if kind==5 or kind==8:
		var x=202 if kind==5 else 421
		draw_rect(Rect2(x,65,58,41),Color("122335"))
		draw_rect(Rect2(x+2,67,54,36),Color("62788a"))
		var shadow=Vector2(x+9+fmod(dt*17,41),81)
		draw_circle(shadow,6,Color("161e2c"))
		draw_rect(Rect2(shadow-Vector2(6,-4),Vector2(12,18)),Color("161e2c"))
		for j in 3:draw_rect(Rect2(x+14+j*15,66,2,37),Color("232536"))
	elif kind==4:
		if camera:
			for j in 6:draw_texture_rect_region(Art.Walk.SHEET,Rect2(250+j*28,92,30,31),Rect2(64,(j%4)*256,64,63),Color("b9f6d9dd"))
	elif kind==6:
		for j in 5:draw_circle(Vector2(316+j*11,125),2+sin(age*6+j),Color("82f7ed"))
	elif kind==7 or kind==3:
		var n=mini(2,int(dt*2.5))
		draw_circle(Vector2(314+30*n,119),10,Color(["f35c39","478ddd","ffd35b"][n]))
	elif kind==1:
		draw_rect(Rect2(36,80,612,42),Color("55c1c34c"))
		for i in 18:draw_rect(Rect2(48+i*34,91,15,18),Color("cdf7cb6c"))
	elif kind==0:
		draw_texture_rect_region(Art.Walk.SHEET,Rect2(215,91-dt*3,32,32),Rect2(64,1280,64,64),Color(1,1,1,maxf(0,1-dt*.72)))
	if kind==3:
		draw_string(ThemeDB.fallback_font,Vector2(212,113),host.t("†  Padre Ambo   •   1951–1992","†  Father Ambo   •   1951–1992"),HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("ebb87b"))
	if g.life.state.fear>65 and not camera:
		if kind==4:person_in_memory()
		if kind==2:draw_string(ThemeDB.fallback_font,Vector2(302,161),"107 ?",HORIZONTAL_ALIGNMENT_LEFT,-1,21,Color("efd6c6"))
		draw_rect(Rect2(105,102,477,205),Color("69394750"))
		draw_string(ThemeDB.fallback_font,Vector2(201,120),host.t("Nandito na ako noon…","I was here before…"),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("ffe1cc"))

func person_in_memory():
	for k in 5:
		draw_texture_rect_region(Art.Walk.SHEET,Rect2(249+34*k,78,34,36),Rect2(64,k*256,64,63),Color("d1d5d879"))
