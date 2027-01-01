extends Node2D
## Counter frontage, hands, waiting line and small interactions. All coordinates are room pixels.
const Walk=preload("res://scripts/human_walk.gd")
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
	"net":[["drink",603,315],["sit",444,315],["sit",514,315],["pc",269,241],["pc",419,241]],
	"hall":[["drink",558,195],["sit",175,238],["sit",482,304],["forms",174,305]],
	"municipio":[["drink",625,317],["sit",229,268],["sit",556,317]],
	"store":[["stock",455,223],["bread",230,303]],
	"ligaya_2f":[["sit",237,304]],
	"202":[["sit",163,225],["sit",525,225],["sit",246,313],["sit",442,313]],
	"201":[["shelf",216,150]],
	"terminal":[["sit",179,313]]
}
const CAPTION={"drink":["Uminom ng tubig","Drink water"],"sit":["Umupo","Sit down"],"stand":["Tumayo","Stand up"],"pc":["Gamitin ang computer","Use computer"],"forms":["Basahin ang mga form","Read forms"],"stock":["Tingnan ang paninda","Browse goods"],"bread":["Tingnan ang tinapay","Browse bread"],"pay":["Bayaran ng tubig at kuryente","Pay utility bills"],"shelf":["Basahin ang tala","Read records"],"cabinet":["Buksan ang aparador","Open cabinet"],"terminal":["Magtanong sa takilya","Ask at ticket booth"]}
const FOCUS={"ligaya_box":[165,137],"ligaya_food":[520,137],"ligaya_up":[344,145],"wing_terminal":[527,328],"wing_net":[344,122],"wing_cinema":[581,242],"order_cafe":[337,131],"pharmacy":[344,148],"board":[344,152]}
func setup(game):
	g=game
	id=game.world.kind
	z_index=532
	for item in FURNITURE.get(id,[]):guides.append(item)
	if id.begins_with("floor") and g.world.D.hall(id):guides.append(["sit",464 if int(id.right(1))%2 else 225,312])
	if id in ["203","204","302"]:
		for x in [163,246,442,525]:guides.append(["sit",x,227])
	if id=="hall":guides.append(["cabinet",148,151])
	if id=="terminal":
		for j in 4:
			var who=Walk.new(6,45.+float(j%3)*1.5)
			who.set_identity([17,8,21,12][j])
			who.face(Vector2.UP)
			who.position=lane(j,0.)
			who.z_index=int(who.position.y)
			g.world.add_child(who)
			riders.append(who)
func lane(j:int,clock:float)->Vector2:
	var side=1 if j%2 else -1
	var u=fposmod(clock+floorf(j/2.)*5.+(2.2 if side==1 else 0.),10.)
	var p=Vector2(344+side*49,0)
	if u<2.:p.y=277-28*u
	elif u<3.8:p.y=221
	elif u<5.:p.y=221-(u-3.8)*29.
	elif u<7.:p.y=186.2
	elif u<7.9:p+=Vector2(-side*(u-7.)*26,186.2)
	else:p+=Vector2(-side*23.4,186.2+(u-7.9)*43.24)
	return p
func blocks(at:Vector2)->bool:
	for actor in riders:
		if actor.modulate.a<.3:continue
		var d=actor.position-at
		if absf(d.x)<23 and absf(d.y)<17:return true
	return false
func bays(dt):
	for side in [-1,1]:
		var unit=g.world.get_node_or_null("WestBay" if side<0 else "EastBay")
		if not unit:continue
		var u=fposmod(tick+(6. if side>0 else 0.),12.)
		var old=unit.position.x
		var glide=smoothstep(.15,2.,u)-smoothstep(4.8,6.8,u)
		unit.position.x=344+side*(181.+15.*glide)
		if is_equal_approx(old,unit.position.x) and u>2.55 and u<4.75:continue
		unit.get_node("RunningGear").roll(unit.position.x-old,dt,false,(u>1.6 and u<2.25) or (u>6.5 and u<7.))
func step_queue(dt:float):
	bays(dt)
	var clock=line_clock+dt
	for j in riders.size():
		var next=lane(j,clock)
		var d=next-g.pos*UNIT
		if absf(d.x)<23 and absf(d.y)<17:return
	line_clock=clock
	for j in riders.size():
		var who=riders[j]
		var after=lane(j,clock)
		var stride=after-who.position
		who.position=after
		who.z_index=int(after.y)
		who.modulate.a=clampf((277.-after.y)/15.,0.,1.)
		if stride.length()>0.01 and stride.length()<12.:who.walk(stride)
		else:
			who.face(Vector2.UP)
			who.rest(dt,false)
func _process(dt):
	if not is_instance_valid(g) or not is_instance_valid(g.actor) or g.world!=get_parent() or is_instance_valid(g.modal) or g.mission.locked:return
	tick+=dt
	if not riders.is_empty():step_queue(minf(dt,.08))
	if seated>0.:
		seated=maxf(0.,seated-dt)
		if g.gesture.motion=="sit":
			var blend=minf(1.,minf(3.2-seated,seated)*4.)
			g.actor.position.y=roundf(rest_at.y*2.-blend*21.)
		if (g.pos*UNIT).distance_to(rest_at)>1. or seated<=0.:stand()
	elapsed+=dt
	if elapsed>=.08:
		elapsed=0.
		if aim.is_finite():queue_redraw()
func stand():
	seated=0.
	if g.gesture.motion=="sit":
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
	g.world.place_names.use_object=g.life.t(CAPTION[key][0],CAPTION[key][1])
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
	if g.nearby not in ["","guest"]:
		mark(hit)
		return
	if seated>0.:
		offer("stand",rest_at-Vector2(0,61))
		return
	if id=="municipio" and Rect2(435,205,151,31).has_point(p):
		offer("pay",Vector2(510,157))
		return
	if g.nearby=="" or g.nearby=="guest":
		for f in guides:
			var at=Vector2(f[1],f[2])
			if p.distance_to(at)<=28. and p.y>=at.y-2. and absf(p.x-at.x)<21.:
				offer(f[0],at-Vector2(0,42))
				return
	mark(hit)
func interact():
	match kind:
		"pay":billing()
		"pc":g.expansion.community.games()
		"drink":
			if g.city.s.thirst>=100.:
				g.life.toast(g.life.t("Hindi ka pa nauuhaw.","You're not thirsty yet."))
				return
			g.city.s.thirst=minf(100.,g.city.s.thirst+25.)
			g.gesture.perform("sip")
			g.life.toast(g.life.t("Uminom ka ng tubig.","You drank some water."))
		"sit":
			rest_at=g.pos*UNIT
			g.facing=0
			seated=3.2
			g.gesture.perform("sit")
		"stand":stand()
		"stock","bread":g.life.open("shop")
		"cabinet","forms","shelf":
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
func _draw():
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
