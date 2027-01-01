extends Node2D
## Counter frontage, hands, waiting line and small interactions. All coordinates are room pixels.
const Walk=preload("res://scripts/human_walk.gd")
const Ave=preload("res://scripts/avenida_interior.gd")
var seat_at=Vector2.ZERO
var slot=-1
var sip_until=0.
const UNIT=Vector2(6.88,3.84)
var g
var id:String
var aim=Vector2.INF
var kind=""
var tick:=0.
var seated:=0.
var rest_at:=Vector2.ZERO
var riders=[]
var elapsed:=0.
var line_clock:=0.
var guides=[]
const FURNITURE={
	"net":[["drink",603,315],["sit",444,315],["sit",514,315]],
	"hall":[["drink",558,195],["sit",175,238],["sit",482,304],["forms",174,305]],
	"municipio":[["drink",625,317],["sit",229,268],["sit",556,317]],
	"store":[["stock",455,223],["bread",230,303]],
	"ligaya_2f":[["sit",237,304]],
	"201":[["shelf",216,150]],
	"terminal":[["sit",179,313]]
}
const CAPTION={"drink":["Uminom ng tubig","Drink water"],"sit":["Umupo","Sit down"],"stand":["Tumayo","Stand up"],"pc":["Gamitin ang computer","Use computer"],"forms":["Basahin ang mga form","Read forms"],"stock":["Tingnan ang paninda","Browse goods"],"bread":["Tingnan ang tinapay","Browse bread"],"pay":["Bayaran ng tubig at kuryente","Pay utility bills"],"shelf":["Basahin ang tala","Read records"],"cabinet":["Buksan ang aparador","Open cabinet"],"terminal":["Magtanong sa takilya","Ask at ticket booth"]}
const FOCUS={"ligaya_box":[165,137],"ligaya_food":[520,137],"ligaya_up":[344,145],"wing_terminal":[527,328],"wing_net":[344,122],"wing_cinema":[581,242],"order_cafe":[337,131],"pharmacy":[344,148],"board":[344,152]}
const Pintig=preload("res://scripts/pintig.gd")
var fx
func setup(game):
	g=game
	id=game.world.kind
	z_index=532
	for item in FURNITURE.get(id,[]):guides.append(item)
	if id.begins_with("floor") and g.world.D.hall(id):guides.append(["sit",464 if int(id.right(1))%2 else 225,312])
	if id in ["202","203","204","302"]:
		for x in ([159,243,445,529] if id=="302" else [163,246,442,525]):
			for y in ([227,316] if id=="302" else [225,313]):guides.append(["sit",x,y])
	if id=="hall":guides.append(["cabinet",148,151])
	fx=Pintig.new()
	g.world.add_child(fx)
	fx.prepare(self)
	if id=="terminal":
		for j in 4:
			var who=Walk.new([6,3,1,7][j],[47.,44.,49.,46.][j])
			who.set_identity([17,8,21,12][j])
			who.face(Vector2.UP)
			who.position=lane(j,0.)
			who.z_index=int(who.position.y)
			g.world.add_child(who)
			riders.append(who)
var clocks=[0.,0.]
var aside=[0.,0.]
var rising=0.
var departures=[0,0]
const CYCLE=15.
func lane(j:int,clock:float)->Vector2:
	var side=1 if j%2 else -1
	var u=clock-(2.7 if j>=2 else 0.)
	var pt=Vector2(344+side*49,288)
	u+=.13*sin(2.*u)*sin(PI*clampf(u/4.2,0.,1.))*(1. if j%2 else -1.)
	if clock>=12.3 and j<2:
		return Vector2(344+side*(67.-18.*smoothstep(12.3,13.,clock)),194+94*smoothstep(12.3,14.95,clock))
	pt.y-=minf(67.,maxf(0.,33.5*u))+35.*smoothstep(2.45,3.65,u)
	pt.x+=side*15.*smoothstep(3.65,4.2,u)
	return pt
func blocks(at:Vector2)->bool:
	for actor in riders:
		if not actor.visible or actor.modulate.a<.3:continue
		var d=actor.position-at
		if absf(d.x)<23 and absf(d.y)<17:return true
	return false
func aboard(j,t):
	var u=t-(2.7 if j>=2 else 0.)
	return (u>=4.2 and (j>=2 or t<12.3)) or u<0.
func step_queue(dt:float):
	line_clock+=dt
	for i in 2:
		var side=2*i-1
		var unit=g.world.get_node_or_null("WestPortal/WestBay" if i==0 else "EastPortal/EastBay")
		if not unit:continue
		var gear=unit.get_node("RunningGear")
		var before=clocks[i]
		var clock=fposmod(before+dt,CYCLE)
		var held=false
		for j in [i,i+2]:
			if aboard(j,clock):continue
			var d=lane(j,clock)-g.pos*UNIT
			if absf(d.x)<23 and absf(d.y)<31:held=true
		if held:
			aside[i]=move_toward(aside[i],1.,dt*3.)
			for j in [i,i+2]:
				var wait_at=lane(j,before)
				if wait_at.y>257. and wait_at.y<284.:riders[j].position=wait_at+Vector2(19*side*aside[i],4*aside[i])
				riders[j].face(g.pos*UNIT-riders[j].position)
				riders[j].rest(dt,false)
			continue
		clocks[i]=clock
		aside[i]=move_toward(aside[i],0.,dt*4.)
		if clock<before:
			departures[i]+=1
			for j in [i,i+2]:riders[j].set_identity(([17,8,21,12][j]+departures[i]*5)%24)
		for j in [i,i+2]:
			var who=riders[j]
			var after=lane(j,clock)
			if after.y>257. and after.y<284.:after+=Vector2(19*side*aside[i],4*aside[i])
			var stride=after-who.position
			who.position=after
			who.z_index=int(after.y)
			who.visible=not aboard(j,clock)
			who.modulate.a=clampf((288.-after.y)/11.,0.,1.) if who.visible else 0.
			var u=clock-(2.7 if j>=2 else 0.)
			if u>=4.2 and u<5.18:
				if gear.boarding<0:
					if j>=2:gear.front_seat=gear.passenger_look
					gear.load_count=0
					gear.take_step(who)
				gear.boarding=(u-4.2)/.98
				gear.queue_redraw()
			elif u>=5.18 and u<5.4 and gear.boarding>=0:gear.seated()
			if not who.visible:continue
			if stride.length()>0.01 and stride.length()<12.:who.walk(stride)
			else:
				who.face(Vector2.UP if clock<12.3 else Vector2.DOWN)
				who.rest(dt,false)
		var old=unit.position.x
		var glide=smoothstep(8.2,10.,clock)-smoothstep(10.35,12.2,clock)
		unit.position.x=344+side*(181.+234.*glide)-unit.get_parent().position.x
		if before<10. and clock>=10.:
			gear.empty_cabin()
			gear.front_seat=-1
		if before<11. and clock>=11.:
			gear.passenger_id=riders[i].identity
			gear.seated()
		if clock>=11.7 and clock<12.3:
			if gear.boarding<0.:
				riders[i].position=lane(i,12.3)
				gear.load_count=0
				gear.take_step(riders[i])
			gear.boarding=1.-smoothstep(11.7,12.3,clock)
		if before<12.3 and clock>=12.3:gear.empty_cabin()
		gear.roll(unit.position.x-old,dt,false,clock>11.82 and clock<12.3)
func _process(dt):
	if not is_instance_valid(g) or not is_instance_valid(g.actor) or g.world!=get_parent() or is_instance_valid(g.modal) or g.mission.locked:return
	tick+=dt
	if pending_purchase:purchase()
	fx.advance(dt)
	if not riders.is_empty():
		if fx.scare<.9 or fx.scare>3.65:step_queue(minf(dt,.08))
	if seated>0.:
		if (g.pos*UNIT).distance_to(rest_at)>1. or g.gesture.motion!="sit":stand()
		else:
			seated+=dt
			g.actor.position=(rest_at.lerp(seat_at,smoothstep(0.,.25,seated))*2.).round()
	if rising>0.:
		rising=maxf(0.,rising-dt)
		if (g.pos*UNIT).distance_to(rest_at)>1. or seated>0.:rising=0.
		else:g.actor.position=(rest_at.lerp(seat_at,smoothstep(0.,.2,rising))*2.).round()
	elapsed+=dt
	if elapsed>=.08:
		elapsed=0.
		if aim.is_finite():queue_redraw()
func stand():
	g.actor.position=(g.pos*UNIT*2.).round()
	seated=0.
	if g.gesture.motion=="sit":
		g.actor.z_index=int(g.pos.y*UNIT.y)
		g.gesture.left=0.
		g.gesture.motion=""
func mark(point:Vector2):
	if point!=aim:
		aim=point
		queue_redraw()
func offer(key:String,p:Vector2):
	kind=key
	g.nearby="use_object"
	g.nearby_resident=null
	if fx.handles(key):g.world.place_names.use_object=fx.label(key)
	else:g.world.place_names.use_object=g.life.t(CAPTION[key][0],CAPTION[key][1])
	mark(p)
func nearby(p):
	kind=""
	var hit=Vector2.INF
	if FOCUS.has(g.nearby):hit=Vector2(FOCUS[g.nearby][0],FOCUS[g.nearby][1])
	if g.nearby=="local101":
		if id=="net":hit=Vector2(177,274)
		if id=="hospital":hit=Vector2(210,146)
	if g.nearby=="district_host" and id=="municipio":hit=Vector2(178,157)
	if g.nearby=="district_host" and id=="terminal":hit=Vector2(344,125)
	if g.nearby=="npc" and id=="store":hit=Vector2(243,179)
	if g.nearby=="inspect" and g.kit.small_map and g.kit.small_map.target.is_finite():hit=g.kit.small_map.target
	if seated>0.:
		offer("stand",seat_at-Vector2(0,61))
		mark(Vector2.INF)
		return
	if id=="net" and g.nearby in ["","guest","district_host"]:
		for j in 12:
			var at=Vector2(Ave.PC_X[j%6],158+floori(j/6.)*83)
			if absf(p.x-at.x)>34 or p.y<at.y-2 or p.y>at.y+29:continue
			slot=j
			offer("pc",at-Vector2(0,76))
			var status=Ave.USERS[j]
			var title=g.life.t("Gamitin","Use") if status==-1 else (g.life.t("Sira","Out of order") if status==-2 else g.life.t("May gumagamit","Occupied"))
			g.world.place_names.use_object="PC %02d   ·   "%(j+1)+title
			return
	if g.nearby in ["relative101","district_host","guest",""] and g.world.home_plan:
		for f in guides:
			if f[0]=="lamp" and p.distance_to(Vector2(f[1],f[2]))<17.:
				offer("lamp",fx.focus("lamp",p))
				return
	if g.nearby not in ["","guest"]:
		mark(hit)
		return
	if id=="municipio" and Rect2(435,205,151,31).has_point(p):
		offer("pay",Vector2(510,157))
		return
	if g.nearby=="" or g.nearby=="guest":
		for f in guides:
			var at=Vector2(f[1],f[2])
			if p.distance_to(at)<=(33. if f[0] in ["ice","fan","air","lamp"] else 28.) and p.y>=at.y-2. and absf(p.x-at.x)<(28. if f[0] in ["ice","fan","air","lamp"] else 21.):
				if f[0]=="sit":seat_at=at
				offer(f[0],fx.focus(f[0],at-Vector2(0,42)))
				return
	mark(hit)
func interact():
	if fx.handles(kind):
		fx.toggle(kind)
		return
	match kind:
		"pay":billing()
		"pc":
			if slot>=0 and Ave.USERS[slot]==-1:
				fx.play_at(slot)
				g.expansion.community.games()
			else:g.life.toast(g.world.place_names.use_object)
		"drink":
			if tick<sip_until:return
			if g.city.s.thirst>=100.:
				g.life.toast(g.life.t("Hindi ka pa nauuhaw.","You're not thirsty yet."))
				return
			g.city.s.thirst=minf(100.,g.city.s.thirst+25.)
			sip_until=tick+.94
			g.facing=0
			g.update_sprite(false)
			g.gesture.perform("sip")
			g.life.toast(g.life.t("Uminom ka ng tubig.","You drank some water."))
		"sit":
			rest_at=g.pos*UNIT
			g.facing=3 if id in ["202","203","204","302"] else 0
			g.update_sprite(false)
			seated=.001
			g.gesture.coast=0.
			g.gesture.perform("sit")
		"stand":
			stand()
			rising=.2
		"bread":bread_menu()
		"stock":g.life.open("shop")
		"cabinet","forms","shelf":
			if kind=="cabinet":fx.toggle("archive")
			var menu=g.mission.card(g.life.t(CAPTION[kind][0],CAPTION[kind][1]),610)
			var line={
				"forms":["Kumuha ng numero sa Impormasyon. Itabi ang kopya ng form at ibigay ang orihinal sa kawani.","Get a number at Information. Keep a copy of the form and give the original to the clerk."],
				"cabinet":["Mga lumang tala ng paglikas. May tuyong putik sa pagitan ng mga pahina. Sa tabi ng isang pangalan, may bilog na iginuhit sa lapis.","Old evacuation records. Dry mud clings to the pages. Someone pencilled a circle beside one name."],
				"shelf":["May nagbalik ng aklat na basang-basa. Iisa ang tatak sa lahat ng pahina. Radyo Isidro, silid 505.","A book came back soaking wet. Every page bears the same stamp. Radio Isidro, room 505."]}[kind]
			g.text(menu,g.life.t(line[0],line[1]),19)
			g.button(menu,g.life.t("Isara","Close"),g.close_modal,true)
func billing():
	var v=g.mission.card(g.life.t("Munisipyo   /   Bayaran","Town Hall   /   Payments"),610)
	v.add_theme_constant_override("separation",14)
	g.text(v,g.life.t("Buwan %d     ·     Hawak mo ₱%d","Month %d     ·     Wallet ₱%d")%[1+int((g.life.state.day-1)/30.),g.coins],18,g.MINT)
	for key in ["water","electric"]:
		var due=int(g.ext.x[key])
		var name_txt=g.life.t("Tubig","Water") if key=="water" else g.life.t("Kuryente","Electricity")
		var caption=g.life.t("Bayad na","Paid") if due<=0 else "₱%d"%due
		var b=g.button(v,name_txt+"     ·     "+caption,settle.bind(key,due),due>0 and g.coins>=due)
		b.disabled=due<=0 or g.coins<due
		if due>g.coins:g.text(v,g.life.t("Kulang ng ₱%d","Short by ₱%d")%(due-g.coins),16)
	g.button(v,g.life.t("Bumalik","Back"),g.close_modal)
func settle(key,due):
	if key not in ["water","electric"] or id!="municipio" or due<=0 or g.ext.x[key]!=due:return
	if not Rect2(435,205,151,31).has_point(g.pos*UNIT) or not g.ext.spend(due):return
	g.ext.x[key]=0
	g.life.save()
	g.close_modal()
	billing()
var bill
var paid_at=-10.
func bread_menu():
	bill=g.mission.card(g.life.t("Tindahan ni Aling Nena","Aling Nena’s Store"),520)
	bill.add_theme_constant_override("separation",12)
	var panel=HBoxContainer.new()
	panel.custom_minimum_size.x=402
	bill.add_child(panel)
	var icon=Control.new()
	icon.custom_minimum_size=Vector2(110,78)
	panel.add_child(icon)
	g.mission.item(icon,"bread",Vector2(53,40),3.6)
	var cost=g.life.price("bread")
	var details=VBoxContainer.new()
	details.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	details.custom_minimum_size.x=270
	panel.add_child(details)
	g.text(details,"Pandesal    ₱%d"%cost,24,g.GOLD)
	g.text(details,g.life.t("Lakas +28    ·    Sa bag  ×%d","Energy +28    ·    In bag  ×%d")%int(g.kit.inventory.extra.get("bread",0)),17,g.MINT)
	g.text(bill,g.life.t("Hawak mo  ₱%d","Wallet  ₱%d")%g.coins,17)
	var okay=g.life.trading() and g.coins>=cost and g.expansion.iv.can_carry("bread")
	if not okay:g.text(bill,g.life.t("Sarado pa." if not g.life.trading() else "Kulang ang pera o puno ang bag.","Closed." if not g.life.trading() else "Not enough cash or space."),16)
	var b=g.button(bill,g.life.t("Bumili ng pandesal","Buy pandesal"),buy_bread,true)
	b.disabled=not okay
	g.button(bill,g.life.t("Bumalik","Back"),g.close_modal)
func buy_bread():
	if not is_instance_valid(bill) or not bill.is_inside_tree() or not is_instance_valid(g.modal) or not g.modal.is_ancestor_of(bill):return
	var last=g.coins
	g.life.trade("bread",true)
	if g.coins>=last:return
	g.close_modal()
	g.life.toast(g.life.t("Pandesal  +1   ·   Nasa bag mo na.","Pandesal  +1   ·   Added to your bag."))
# One visible exchange per checkout. Let the shop finish before the gesture starts.
var pending_purchase=false
func purchase():
	pending_purchase=is_instance_valid(g.modal)
	if pending_purchase:return
	paid_at=tick
	g.gesture.perform("purchase")

func _draw():
	if is_instance_valid(fx):fx.cover()
	if not aim.is_finite():return
	var glow=.65+.3*sin(tick*4.)
	var p=aim.round()
	draw_circle(p,11,Color(.34,.98,.76,.11*glow))
	for x in [-1,1]:
		for y in [-1,1]:
			var a=p+Vector2(x*8,y*6)
			var b=a-Vector2(x*4,0)
			var c=a-Vector2(0,y*3)
			draw_polyline(PackedVector2Array([b,a,c]),Color("102b31"),3.)
			draw_polyline(PackedVector2Array([b,a,c]),Color(.6,1.,.83,glow),1.)
