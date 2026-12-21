extends RefCounted
const D=preload("res://scripts/district_data.gd")
const S=Vector2(6.88,3.84)
const NAMES=["","Tricycle","Motor","Sedan"]
const PRICE=[0,2800,3500,8200]
var g
var driving=false
var speed=0.0
var unit
var meter
var bump=0.0
var trip=false
var decel=false
func t(a,b):return g.life.t(a,b)
func state():return g.city.s
func model():return g.ext.x.ride
func detach():
	unit=null
	meter=null
	if not trip:
		driving=false
		speed=0
func mount():
	if not g.world.kind in D.ROUTE or model()<1:return
	var s=state()
	if s.parking=="":
		s.parking=g.world.kind
		s.park_x=147
	if not driving and s.parking!=g.world.kind:return
	var at=g.pos*S if driving else Vector2(s.park_x,232)
	if model()==3:
		unit=preload("res://scripts/sedan.gd").new()
		g.world.add_child(unit)
	else:
		unit=g.world.object(g.world.STREET_PROPS,2 if model()==1 else 15,at,Vector2(68,50) if model()==1 else Vector2(54,42))
	unit.position=at
	unit.z_index=int(at.y)
	refresh_paint()
	meter=g.kit.button(g.ui,"",Rect2(340,695,695,50),garage,false,16)
	meter.focus_mode=Control.FOCUS_NONE
	meter.visible=driving
func garage():
	if g.mission.locked:return
	var s=state()
	var buy=g.world.kind in ["terminal","avenida","mall"]
	var v=g.mission.card(t("Garahe","Garage")+"    ·    ₱%d"%g.coins,810)
	v.add_theme_constant_override("separation",11)
	g.text(v,t("Bumili sa terminal, Avenida o mall. Sa kalsada, X para sumakay o pumarada.","Buy at the terminal, Avenida or mall. Press X by the road to drive or park."),17,g.MINT)
	var row=HBoxContainer.new()
	v.add_child(row)
	for i in range(1,4):
		var own=str(i) in s.vehicles or model()==i
		var btn=g.button(row,NAMES[i]+("" if own else "  ₱%d"%PRICE[i]),choose.bind(i),model()==i)
		btn.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		btn.disabled=driving or model()==i or (not own and (not buy or g.coins<PRICE[i]))
	if model()>0:
		g.text(v,t("Gasolina  %d%%    /    Sira  %d%%    /    Pasada  %d","Fuel  %d%%    /    Damage  %d%%    /    Trips  %d")%[s.fuel,s.damage,s.rides],18,g.GOLD)
		var bar=HBoxContainer.new()
		v.add_child(bar)
		for i in 3:
			var cost=service_fee(i)
			var b=g.button(bar,[t("Gasolina","Refill"),t("Ayos","Repair"),t("Kulay","Paint")][i]+"   ₱%d"%cost,service.bind(i))
			b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			b.disabled=driving or cost>g.coins or cost==0
		g.button(v,t("Pumarada   [X]","Park   [X]") if driving else t("Sumakay   [X]","Drive   [X]"),toggle,true).disabled=g.world.kind not in D.ROUTE
		if s.passenger=="":
			g.button(v,t("Mamasada sa susunod na distrito","Take a passenger to the next district"),fare).disabled=not driving
		else:g.text(v,t("Iparada sa ","Park in ")+g.district.label(s.passenger)+"   ·   ₱180",18,g.MINT)
		g.text(v,t("A/D andar   ·   W/S lipat-linya   ·   Space preno. Mas mura ang gas sa Bayan at Avenida.","A/D drive   ·   W/S steer   ·   Space brake. Cheaper fuel in town and Avenida."),16)
	g.button(v,t("Isara","Close"),g.close_modal)
func service_fee(i):
	var s=state()
	return [ceili((100-s.fuel)*(.65 if g.world.kind in ["bayan","avenida"] else 1.2)),s.damage*2,85][i]
func service(i):
	if driving or not model() or service_fee(i)<=0 or not g.ext.spend(service_fee(i)):return
	var s=state()
	if i==0:s.fuel=100.0
	elif i==1:s.damage=0
	else:
		s.paint=(s.paint+1)%3
		if is_instance_valid(unit):refresh_paint()
	g.life.save()
	garage()
func choose(i):
	if driving:return
	if str(i) not in state().vehicles:
		if not g.world.kind in ["terminal","avenida","mall"] or not g.ext.spend(PRICE[i]):return
		state().vehicles.append(str(i))
		g.ext.award("car")
	g.ext.x.ride=i
	state().parking=""
	if is_instance_valid(unit):unit.queue_free()
	if is_instance_valid(meter):meter.queue_free()
	mount()
	g.life.save()
	garage()
func fare():
	if not driving or state().passenger!="":return
	var i=D.ROUTE.find(g.world.kind)
	state().last_trip=0
	state().passenger=D.ROUTE[i+1 if i<D.ROUTE.size()-1 else i-1]
	g.close_modal()
	g.life.save()
func toggle():
	var s=state()
	if model()==0:garage();return
	if not g.world.kind in D.ROUTE:return
	if is_instance_valid(g.modal):g.close_modal()
	var at=g.pos*S
	if driving:
		driving=false
		speed=0
		s.parking=g.world.kind
		s.park_x=clampf(at.x,52,635)
		unit.position=Vector2(s.park_x,g.world.street_y(s.park_x)+30)
		if unit.has_node("RunningGear"):
			var gear=unit.get_node("RunningGear")
			gear.load_count=0
			gear.roll(0,.5,false)
			gear.parked=true
		unit.z_index=232
		meter.hide()
		g.actor.show()
		for off in [Vector2(0,245),Vector2(32,233),Vector2(-35,228),Vector2(0,176),Vector2(0,201)]:
			var pt=Vector2(clampf(s.park_x+off.x,30,657),off.y)/S
			if g.free_at(pt):g.pos=pt;break
		if s.passenger==g.world.kind and s.last_trip>=360:
			s.passenger=""
			g.coins+=180
			s.rides+=1
			g.life.earn(12,1)
			g.life.toast(t("Pasada   +₱180","Fare   +₱180"))
		g.update_sprite(false)
		g.update_world()
		g.life.save()
		return
	if at.y<163 or at.y>251:g.life.toast(t("Lumapit sa kalsada.","Stand beside the road."));return
	if s.fuel<=0 or s.damage>=100:garage();return
	if not is_instance_valid(unit):
		s.parking=g.world.kind
		mount()
	driving=true
	if s.passenger=="":s.last_trip=0
	s.parking=g.world.kind
	g.pos=Vector2(at.x,clampf(at.y,185,227))/S
	g.actor.hide()
	g.mission.sounds.play("motor",-6)
	g.quest_drawer.hide()
	draw_vehicle()
func draw_vehicle():
	var p=g.pos*S
	var s=state()
	unit.position=p
	unit.z_index=int(p.y)
	if absf(speed)>1:
		if unit is Sprite2D:unit.flip_h=(speed<0 if model()==1 else speed>0)
		else:unit.scale.x=1 if speed>0 else -1
	g.actor.position=p*2
	g.actor.hide()
	g.world.update_pole_visibility(p)
	g.life.badge.hide()
	g.prompt.hide()
	var label=NAMES[model()]+"    %02d km/h    "%int(absf(speed)*.39)+t("Gas ","Fuel ")+"%d%%    "%ceili(s.fuel)
	meter.text=label+(g.district.label(s.passenger) if s.passenger!="" else t("K Garahe","K Garage"))+t("    X Park","    X Park")
	meter.show()
	g.kit.track()
func advance(dt,dir,brake):
	if not driving or not is_instance_valid(unit):return
	var s=state()
	var p=g.pos*S
	var view=g.ext.view
	bump=maxf(0,bump-dt)
	var cap=[0,147,182,169][model()]*(.65 if view.flood() else 1.0)*(1.0-s.damage*.004)
	speed=move_toward(speed,0.0 if brake else dir.x*cap,dt*(440 if brake else (135 if dir.x else 98)))
	var change=Vector2(speed,dir.y*52)*minf(dt,.12)
	var pieces=maxi(1,ceili(change.length()/3))
	var initial=p
	var half_length=view.service.player_width()
	for j in pieces:
		var next=p+change/pieces
		next.y=clampf(next.y,182,229)
		var blocked=false
		for entry in view.lanes:
			if not entry[0].visible:continue
			var car=entry[0].position
			if absf(car.y-next.y)<11 and absf(car.x-next.x)<entry[6]+half_length and next.distance_squared_to(car)<p.distance_squared_to(car):
				blocked=true
		if view.service.signal_blocks(p.x,next.x,half_length):
			if absf(speed)>25 and is_instance_valid(g.expansion.scene):g.expansion.scene.warn()
			speed=0
			break
		if blocked:
			if absf(speed)>80 and bump<=0:
				s.damage=mini(100,s.damage+8)
				if is_instance_valid(g.expansion.iv.town):g.expansion.iv.town.crash(p)
				g.mission.sounds.play("horn",-6)
				bump=2.0
			speed=0
			break
		if next.x<25 or next.x>=663:
			var dest=D.ROUTE.find(g.world.kind)+(1 if speed>0 else -1)
			if dest<0 or dest>=D.ROUTE.size():speed=0;break
			s.parking=D.ROUTE[dest]
			trip=true
			g.district.arrive(s.parking,Vector2(31 if speed>0 else 656,p.y))
			trip=false
			draw_vehicle()
			return
		if not g.world.free_at(next/S):speed=0;break
		p=next
	var distance=absf(initial.x-p.x)
	if unit.has_node("RunningGear"):
		var gear=unit.get_node("RunningGear")
		gear.load_count=1 if model()==1 and s.passenger!="" else 0
		gear.roll((p.x-initial.x)*(-1 if unit.flip_h else 1),dt,g.time_button.is_night,brake)
	s.fuel=maxf(0,s.fuel-distance*.006)
	if s.passenger!="":s.last_trip+=distance
	g.pos=p/S
	if g.world.kind=="hub":g.hub_pos=g.pos
	draw_vehicle()
	if s.fuel<=0 or s.damage>=100:toggle()

func refresh_paint():
	if not is_instance_valid(unit):return
	var stripe=g.expansion.x.get("stripe",0)
	unit.modulate=[Color.WHITE,Color("#ffbb96"),Color("#94ebd1")][state().paint] if not stripe else Color(["ffffff","ff9284","77ffbc","b49eff","ffdb77"][stripe])
