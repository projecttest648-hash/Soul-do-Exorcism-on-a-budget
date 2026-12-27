extends Node2D
## Props have independent feet for the game's street and interior depth sorting.
const Walk=preload("res://scripts/human_walk.gd")
const D=preload("res://scripts/district_data.gd")
const S=Vector2(6.88,3.84)
const INK="202434"
const GLASS="365268"
const GRAY="74858b"
const PALE="bdd0c7"
const PAPER="fff1d3"
const RED="b53832"
const GOLD="ffcb61"
const TEAL="267e7a"
const BLUE="355582"
const OAK="815039"
const ROOMS=["precinct","terminal","net","tower","police","wing_tower"]
var kind=""
var detail=""
var time=0.0
var slide=0.0
var visitor
var second
var fleet
var base=Vector2.ZERO
var shade=0
var collision_index=-1
var riders=[]
var paid=false
var last_visit=-999
var buyer=0

static func piece(w,key,x,y,variant="",width=0,depth=0):
	var layer=new()
	layer.kind=key
	layer.detail=variant
	layer.position=Vector2(x,y)
	layer.base=layer.position
	layer.z_index=y
	layer.name=key.capitalize().replace(" ","")+str(w.get_child_count())
	w.add_child(layer)
	if width:
		layer.collision_index=w.solids.size()
	if width and key!="bay":
		w.contact_shadow(Vector2(x,y),Vector2(width*.55,5),.28)
	if width:
		w.solids.append(Rect2(x-width*.5,y-depth,width,depth))
	return layer
static func resident(w,x,y,look,role="",toward=Vector2.DOWN):
	var actor=Walk.new(look,w.adult_height())
	w.add_child(actor)
	actor.position=Vector2(x,y)
	actor.face(toward)
	actor.z_index=y
	w.contact_shadow(actor.position,Vector2(9,2.5),.31)
	if role!="":
		var uniform=ShaderMaterial.new()
		uniform.shader=preload("res://scripts/resident_clothes.gdshader")
		uniform.set_shader_parameter("shirt",Color(BLUE if role=="officer" else ("efe8d4" if role=="nurse" else "da7632")))
		actor.material=uniform
		var cap=new()
		cap.kind="uniform"
		cap.detail=role
		actor.add_child(cap)
	return actor
static func facade(w,id,at):
	if id not in ROOMS and id!="hospital":return
	var panel=piece(w,"front",at.x,at.y+1,id)
	panel.shade=1 if id in ["net","hospital"] else 0
	if id=="hospital":
		piece(w,"rescue",56,161,"ambulance",76,13)
		resident(w,134,158,5,"nurse")
	if id=="police":
		piece(w,"rescue",292,161,"patrol",70,12)
		piece(w,"gate",393,164,"",44,5)
		resident(w,367,163,2,"officer")
	if id=="terminal":
		resident(w,150,157,3,"dispatch")
		for i in 3:resident(w,64+i*14,162,4+i,"",Vector2.RIGHT)
static func market(w,id,door,i):
	var stall=piece(w,"sale",door.x,door.y+4,id)
	stall.shade=i
	stall.visitor=Walk.new((i+2)%8,w.adult_height())
	stall.add_child(stall.visitor)
	stall.visitor.face(Vector2.UP)
	stall.time=[0.,14.2,11.4,8.6,5.8,1.5][i]
static func interior(builder):
	var w=builder.w
	var id=w.kind
	var tint={"net":"0c1439b0","terminal":"25344066","cinema":"3313249b","tower":"32313f69","precinct":"36578044","police":"36578044","wing_tower":"31455658"}
	w.box(Rect2(100,98,488,247),Color(tint[id]),-19)
	w.box(Rect2(309,99,70,244),Color("792d3b" if id=="cinema" else "1e303128"),-18)
	for x in [312,374]:w.box(Rect2(x,100,2,241),Color("ebc07597" if id=="cinema" else "f6e9b551"),-17)
	w.npc_positions[id]=Vector2(333,178)
	for x in [121,198,274,321,368,404,480,556]:
		for y in [162,245,280]:w.walk_points.append(Vector2(x,y))
	for x in [126,561]:builder.pot(Vector2(x,325),x==126)
	match id:
		"precinct":
			var props=preload("res://scripts/gamit.gd")
			props.put(w,"cell",202,172,164,52)
			piece(w,"files",481,156,"EVIDENCE",146,26)
			piece(w,"desk",206,278,"report",112,21)
			props.put(w,"keybox",404,136,0,0,"",.64)
			props.put(w,"reader",475,259,113,24)
			for dy in [-40,24]:props.put(w,"seat",475,259+dy,23,11,"405976")
			w.npc_positions.precinct=Vector2(166,244)
			w.host_path.assign([Vector2(166,244)])
			w.service_area=Rect2(147,279,110,31)
		"police":
			piece(w,"access",570,250,"UNIT",34,8).scale=Vector2(.77,.82)
			w.exits.precinct=Vector2(561,257)
			piece(w,"counter",207,144,"BLOTTER",149,22)
			piece(w,"files",486,144,"EVIDENCE",146,23)
			resident(w,194,122,2,"officer")
			piece(w,"gate",209,301,"",46,12)
			resident(w,258,304,3,"officer")
			for x in [205,486]:
				piece(w,"desk",x,214,"report",112,21)
			builder.prop("pew",Vector2(488,292),"",0,Vector2(119,14))
		"tower","wing_tower":
			if id=="tower":
				piece(w,"counter",213,150,"RECEPTION",147,24)
				w.exits["wing_tower"]=D.LIFT_STOP
				resident(w,190,128,7,"")
				builder.stuff(w.INTERIOR,7,562,159,41,54)
			else:
				piece(w,"files",201,140,"LUNTIAN",149,22)
			for x in [207,488]:
				for y in [220,297]:piece(w,"desk",x,y,"office",116,24)
			resident(w,450,199,6,"",Vector2.RIGHT)
		"net":
			for x in [159,253,434,528]:
				for y in [143,224,298]:
					var station=piece(w,"desk",x,y,"game",81,19)
					if (x+y)%3!=0 and (x!=253 or y!=224):
						var gamer=resident(w,x,y+12,(x+y)%8,"",Vector2.UP)
						gamer.scale*=.84
						station.visitor=gamer
					piece(w,"chair",x,y+16,"",22,10)
		"terminal":
			piece(w,"counter",198,145,"TICKETS",147,20)
			resident(w,192,122,5,"dispatch")
			piece(w,"counter",483,145,"DISPATCH",132,20)
			resident(w,474,125,3,"dispatch")
			for i in 4:
				var q=piece(w,"queue",180+i*26,172)
				q.shade=i
				q.visitor=Walk.new(1+i,34)
				q.add_child(q.visitor)
			for x in [202,485]:
				var bay=piece(w,"bay",x,273,"",156,34)
				bay.shade=-1 if x<300 else 1
				bay.time=0 if x<300 else 6
				bay.fleet=w.object(w.STREET_PROPS,3,Vector2(x,268),Vector2(148,94))
				bay.fleet.flip_h=x>300
				for j in 4:
					var a=Walk.new((j+(4 if x>300 else 0))%8,34)
					w.add_child(a)
					a.hide()
					bay.riders.append(a)
				builder.prop("pew",Vector2(x,324),"",0,Vector2(119,14))
			resident(w,409,191,4,"dispatch")

func tick(g,dt):
	time+=dt
	var w=g.world
	var feet=g.pos*S
	match kind:
		"queue_no":
			var next=1+int(g.game_minutes/8.)%90
			if shade==next:return
			shade=next
		"lift":
			var before=slide
			slide=move_toward(slide,1.0 if D.LIFT_ZONE.has_point(feet) else 0.0,dt*3.1)
			if before==slide:return
		"front":
			if detail!="net":return
		"sale":
			var phase=fposmod(time,17)
			visible=phase<7.6 and not g.time_button.is_night and not g.quiet_night() and not w.downpour
			var visit=floori(time/17.)
			if phase<dt or visit!=last_visit:
				paid=false
				if phase<dt:buyer=(buyer+1)%4
			if visible and phase>=2.55 and phase<=4.22 and visit!=last_visit:
				last_visit=visit
				paid=false
				for offset in 4:
					var person=shade+6*((buyer+offset)%4)
					if g.expansion.market.npc_buy(detail,person):
						paid=true
						break
			if not visible:return
			var dir=1 if shade in [0,2,3,4] else -1
			var k=clampf(maxf(2.5-phase,phase-5.1)/2.5,0,1)
			var dest=Vector2(dir*(9+40*k),2+roundf(4*k))
			visitor.rotation=.06*sin(PI*clampf((phase-2.55)/1.67,0.,1.))
			if k>0:visitor.walk(dest-visitor.position)
			else:visitor.face(Vector2.UP)
			visitor.position=dest
			visitor.modulate.a=smoothstep(0,.5,phase)*(1-smoothstep(7.1,7.6,phase))
		"queue":
			var u=12.0-fposmod(time+(3-shade)*3,12)
			var dest=Vector2(28*(floorf(u/3)+smoothstep(1.8,3,fposmod(u,3)))-shade*26-12,4)
			if absf(dest.x-visitor.position.x)>.1:visitor.walk(dest-visitor.position)
			else:visitor.face(Vector2.LEFT)
			visitor.position=dest
			visitor.modulate.a=smoothstep(0,.4,u)*(1.0-smoothstep(11,12,u))
			return
		"bay":
			var u=fposmod(time,15)
			# Let the player clear the path before the returning jeep enters.
			if u>=10 and u<13 and Rect2(base-Vector2(85,42),Vector2(170,52)).has_point(feet):
				time-=dt
				u=fposmod(time,15)
			var distance=140*(smoothstep(6,8,u)-smoothstep(10,13,u))
			var next_x=base.x+distance*shade
			var wheels=fleet.get_node_or_null("RunningGear")
			if wheels:
				var loaded=0 if u<3.55 else (1 if u<4.53 else (2 if u<5.51 else (3 if u<10 else 1)))
				wheels.load_count=loaded
				wheels.passenger_look=1 if shade<0 else 5
				wheels.front_seat=(2 if shade<0 else 6) if loaded>=2 else -1
				wheels.roll(next_x-fleet.position.x,dt,false,distance==0)
			fleet.position.x=next_x
			fleet.modulate.a=1-smoothstep(42,95,distance)
			fleet.visible=fleet.modulate.a>.01
			w.solids[collision_index]=Rect2(next_x-78,base.y-34,156,34) if fleet.visible else Rect2(-100,-100,0,0)
			var door=base-Vector2(57*shade,8)
			for j in riders.size():
				var a=riders[j]
				var boarding=j!=0
				var start=Vector2(base.x+shade*(j-2)*23,201)
				var bend=base-Vector2(94*shade,58)
				var f=clampf((u-1.85-(j-1)*.98)/1.9 if boarding else 1-u/2,0,1)
				var target=start.lerp(bend,f*1.8) if f<.555 else bend.lerp(door,(f-.555)/.445)
				a.visible=u<6 and f<1 and (boarding or f>0)
				if not a.visible:continue
				a.modulate.a=(1-smoothstep(.84,1,f))*(smoothstep(0,.3,u) if boarding else smoothstep(0,.2,f))
				if target.distance_to(a.position)>.02:a.walk(target-a.position)
				else:a.face(Vector2.DOWN)
				a.position=target
				a.z_index=275 if f>.58 else int(target.y)
			return
		"desk":
			if detail!="game":return
			if visitor:
				visitor.rest(dt,false)
				visitor.rotation=.035*sin(time*2.+base.x)
				visitor.position.x=base.x+roundf(1.6*sin(time*1.8+base.y))
		"rescue":
			if int(time*2)==int((time-dt)*2):return
		_:return
	queue_redraw()

func b(x,y,width,height,tone):
	draw_rect(Rect2(roundf(x),roundf(y),roundf(width),roundf(height)),Color(tone))
func f(x,y,width,height,tone):
	b(x,y,width,height,INK)
	b(x+1,y+1,width-2,height-2,tone)
func signboard(title,x,y,width,paint,font=9):
	f(x,y,width,font+6,paint)
	draw_string(ThemeDB.fallback_font,Vector2(x+2,y+font+1),title,HORIZONTAL_ALIGNMENT_CENTER,width-4,font,Color(PAPER))
func plus(x,y):
	b(x-2,y-6,4,12,RED)
	b(x-6,y-2,12,4,RED)
func glass(x,y,width,height):
	f(x,y,width,height,GLASS)
	b(x+2,y+2,width-4,2,"6d979f")
	b(x+3,y+4,2,height-7,"8fadb2")
	b(x+6,y+4,1,height-9,"5c818b")
func counter(width):
	var x=-width*.5
	f(x,-28,width,28,OAK)
	for j in range(4,width-4,9):
		b(x+j,-24,4,21,"a66743")
		b(x+j+4,-24,1,21,"c68b58")
	f(x-2,-33,width+4,8,"c58d59")
	b(x,-32,width,2,"fbe2a0")
	f(x,-5,width,5,"593c37")
func monitor(x,y,rgb):
	var hue=Color.from_hsv(fposmod(time*.21+position.x*.0019+position.y*.004,1),.61,1) if rgb else Color("8ed5c6")
	f(x-8,y-3,16,4,GRAY)
	b(x-2,y-10,4,8,INK)
	f(x-20,y-32,40,26,"131f30")
	b(x-18,y-30,36,20,"293549")
	if rgb:
		b(x-17,y-29,34,17,"2a3860")
		b(x-16,y-28,12,2,"cf5659")
		b(x+9,y-28,6,2,GOLD)
		var jump=roundf(5*maxf(0,sin(time*3+position.x)))
		var hero=x-4+roundf(7*sin(time+position.x))
		for j in 6:
			var height=2+posmod(j*5+int(position.x),4)
			b(x-17+j*6,y-11-height,5,height,"469271")
			b(x-17+j*6,y-11-height,5,1,"94cf80")
		b(hero,y-20-jump,4,5,hue)
		b(hero,y-21-jump,3,3,PAPER)
		b(x+10,y-19,4,4,RED)
		b(x+8,y-21,2,2,GOLD)
	else:
		for i in 6:
			b(x-16+i*5,y-12-i%4*2,4,2+i%4*2,hue.darkened(.44))
			b(x-14,y-27+i*2,7+posmod(i*11,19),1,hue if i==0 or i==3 else Color(GRAY))
	b(x-19,y-9,38,1,hue)
	f(x-15,y+1,30,6,INK)
	for j in 2:
		for i in 9:b(x-13+i*3,y+2+j*2,2,1,hue)
	f(x+21,y-2,5,8,GRAY)
	if rgb:
		f(x-37,y-27,14,31,"263047")
		for dy in [-19,-7]:
			draw_circle(Vector2(x-30,y+dy),5,hue)
			draw_circle(Vector2(x-30,y+dy),3,Color(INK))
func poster(x):
	f(x,-38,22,33,GOLD)
	b(x+2,-36,18,29,"34294c" if x<0 else "7a2c36")
	draw_circle(Vector2(x+12,-27),7,Color("eb9254" if x<0 else PAPER))
	for j in 5:b(x+2+4*j,-18-j%3*3,4,8+j%3*3,INK)
	b(x+4,-13,14,2,PAPER)
func doors(width,height):
	f(-width,-height,2*width,height,"151c28")
	var panel=roundi(width*(1-slide))
	b(-width+2,-4,2*width-4,3,"bf8f56")
	if panel<3:return
	for x in [-width,width-panel]:
		glass(x,-height,panel,height)
		b(x+1,-12,panel-2,10,GRAY)
		b(x+1,-17,panel-2,3,TEAL)
		b(x+panel-3,-21,2,6,PAPER)

func elevator():
	# Recessed cab, brass rail and a lit lintel behind the sliding doors.
	f(-38,-62,76,62,"52626e")
	b(-37,-61,74,2,"9eafaf")
	f(-32,-54,64,53,"101e2c")
	b(-27,-51,54,41,"344859")
	b(-22,-51,44,41,"415c69")
	b(-20,-51,40,2,"fff2b8")
	b(-26,-25,52,2,"c09457")
	b(-26,-25,52,1,"f1ce80")
	b(-27,-10,54,8,"66787c")
	for side in [-1,1]:
		var x=side*35
		b(x-2,-57,4,55,"849899")
		b(x-2,-57,1,54,"c4cdc0")
		var width=roundi(31*(1.0-slide))
		if width<2:continue
		var edge=-width if side<0 else 0
		f(edge,-53,width,51,"718795")
		if width<5:continue
		b(edge+1,-52,width-2,32,"9badae")
		b(edge+1,-52,width-2,2,"c3cdc1")
		b(edge+1,-35,width-2,4,"adbfbd")
		b(edge+1,-29,width-2,1,"b5c6be")
		b(edge+1,-14,width-2,9,"607481")
		b(edge+1,-52,1,48,"c5d2c9")
		b(edge+width-2,-52,1,48,"516573")
	b(-32,-2,64,1,"d0d6c6")
	f(-20,-68,40,14,INK)
	b(-19,-67,38,12,"122c35")
	draw_string(ThemeDB.fallback_font,Vector2(-9,-58),detail,HORIZONTAL_ALIGNMENT_CENTER,18,9,Color("9bf8d6"))
	for i in 3:
		b(-13-i,-63+i,1+2*i,1,"89d6bd" if detail!="5F" else "374f57")
		b(13-i,-60-i,1+2*i,1,"89d6bd" if detail!="1F" else "374f57")
	f(40,-36,8,17,"536575")
	for y in [-34,-27]:
		f(41,y,6,6,"97f4c5" if slide>0 else GOLD)
	# Door sill and a small striped mat, clear of the walking path.
	f(-33,0,66,3,GRAY)
	f(-30,4,60,9,"2d5155")
	for x in range(-27,28,3):b(x,5,1,7,"3b6767")
	b(-23,10,46,1,"d9b670")

func _draw():
	match kind:
		"access":
			f(-21,-53,42,54,"59626a")
			f(-18,-50,36,50,"344251")
			glass(-13,-43,26,21)
			b(8,-18,7,2,GOLD)
			signboard(detail,-24,-61,48,"425a64",8)
		"queue_no":
			f(-27,-38,54,36,INK)
			signboard("QUEUE",-26,-37,52,TEAL,8)
			draw_string(ThemeDB.fallback_font,Vector2(-24,-8),"%03d"%int(shade),HORIZONTAL_ALIGNMENT_CENTER,48,13,Color(GOLD))
		"front":
			doors(14,37)
			match detail:
				"hospital":
					signboard("LOBBY",-19,-42,38,TEAL,8)
					f(29,-33,31,32,"454855")
					for x in [31,45]:
						f(x,-31,13,30,"a94f49")
						glass(x+2,-28,9,14)
						b(x,-12,12,2,PAPER)
					signboard("ER",26,-44,36,RED,9)
				"police":
					for x in [-52,35]:
						f(x,-37,16,24,BLUE)
						b(x+4,-32,8,9,GOLD)
						b(x+6,-23,4,3,GOLD)
						b(x+7,-30,2,6,BLUE)
				"cinema":
					poster(-54)
					poster(32)
					signboard("TICKET",-60,-14,35,RED,7)
				"net":
					for x in [-53,30]:
						f(x,-31,25,19,INK)
						for i in 6:b(x+3+i*3,-26,2,10,Color.from_hsv(fposmod(time*.2+i*.1,1),.6,.96))
				"terminal":
					glass(-55,-35,36,26)
					signboard("TICKET",-57,-37,40,TEAL,7)
					signboard("BAY 2",20,-35,34,BLUE,7)
					for j in 4:b(21+j*8,-15,5,7,GOLD)
		"uniform":
			var cop=detail=="officer"
			var cloth=BLUE if cop else ("f7f2e2" if detail=="nurse" else "e78d32")
			b(-6,-29,4,5,GOLD if cop else TEAL)
			b(-5,-28,2,2,PAPER)
			if detail=="nurse":
				f(-9,-55,18,8,cloth)
				b(-1,-54,2,6,RED)
				b(-3,-52,6,2,RED)
			else:
				f(-10,-56,20,8,cloth)
				b(-8,-55,16,1,"8897a2" if cop else GOLD)
				b(-11,-50,22,3,INK)
				b(-8,-48,16,1,GRAY if cop else OAK)
				if cop:b(-2,-54,4,4,GOLD)
				else:
					b(-5,-26,2,9,GOLD)
					b(4,-26,2,9,GOLD)
					b(-7,-21,14,2,GOLD)
		"gate":
			for x in [-19,16]:f(x,-18,4,19,GRAY)
			f(-23,-20,46,8,GOLD)
			for i in 7:
				for j in 5:b(-21+i*6+j*.5,-18+j,3,1,INK)
			signboard("CHECK",-17,-31,34,RED,7)
		"rescue":
			var medic=detail=="ambulance"
			var col=RED if medic else BLUE
			var y=-33 if medic else -25
			f(-36,-19,73,14,"d6dfd8")
			f(-24,-25,18,13,PALE)
			glass(-23,-24,16,11)
			f(-7,y,42,-y-9,"f6edd7")
			if medic:plus(14,-24)
			else:
				glass(-6,y+2,19,11)
				glass(14,y+2,17,11)
			b(-35,-12,70,4,col)
			b(-35,-8,70,2,GRAY)
			b(-34,-6,69,1,PALE)
			b(-33,-18,8,1,PAPER)
			b(-4,y+1,37,2,"fff8ec")
			b(32,y+3,2,-y-15,GRAY)
			b(-9,-22,1,15,GRAY)
			b(-34,-13,10,1,GOLD)
			b(34,-16,2,5,RED)
			if medic:
				b(-5,-31,37,2,RED)
				for j in 3:b(24,-22+j*2,5,1,GRAY)
				b(-4,-23,8,6,GLASS)
				b(-3,-22,6,2,"87b6b9")
				b(4,-15,18,2,col)
			else:
				b(-32,-15,60,2,BLUE)
				b(7,-15,6,5,GOLD)
				b(9,-14,2,3,BLUE)
			b(-34,-17,7,4,GOLD)
			f(-11,y-4,13,5,INK)
			b(-10,y-3,5,3,"f78c71" if int(time*2)%2 else RED)
			b(-5,y-3,5,3,BLUE)
			for x in [-22,22]:
				draw_circle(Vector2(x,-6),7,Color(INK))
				draw_circle(Vector2(x,-6),4,Color(PALE))
				draw_circle(Vector2(x,-6),2,Color(GRAY))
				for j in 5:
					var dot=Vector2.from_angle(j*TAU/5)*3
					b(x+dot.x,-6+dot.y,1,1,INK)
		"bed":
			for x in [-44,38]:
				b(x,-16,4,12,GRAY)
				draw_circle(Vector2(x+2,-4),4,Color(INK))
				b(x+1,-5,2,2,PALE)
			for i in 19:
				b(-41+i*4,-16+roundf(i*.5),6,2,GRAY)
				b(-41+i*4,-7-roundf(i*.5),6,1,PALE)
			f(-52,-31,104,19,"c7d9ce")
			f(-50,-33,100,15,"ecedd7")
			f(-46,-36,23,15,PAPER)
			f(-18,-34,59,17,"61aaa5")
			b(-15,-32,53,2,"95d2bc")
			b(-17,-21,57,3,"3e8584")
			b(-12,-32,3,11,"9cddc8")
			b(24,-32,3,11,"9cddc8")
			b(-44,-24,18,2,"ddd1b9")
			f(-42,-23,83,4,GRAY)
			for x in [-40,37]:b(x,-20,3,7,PALE)
			b(49,-65,2,53,GRAY)
			b(37,-65,16,2,INK)
			f(36,-61,10,16,PALE)
			b(38,-54,6,6,"66bbce")
			b(39,-46,1,15,PAPER)
		"counter":
			counter(135)
			signboard(detail,-43,-22,86,RED if detail=="EMERGENCY" else TEAL,10)
			monitor(34,-34,false)
			for i in 3:f(-54+i*3,-39-i*2,24,7,PAPER)
		"desk":
			counter(80 if detail=="game" else 105)
			monitor(0,-32,detail=="game")
			if detail!="game":
				f(-48,-38,20,10,PAPER)
				for i in 3:b(-45,-36+i*2,11-i,1,GRAY)
				for i in 4:f(30,-34-i*3,16,4,TEAL if i%2 else RED)
		"files":
			f(-65,-61,130,61,GRAY)
			for i in 3:
				for j in 4:
					var x=-63+j*32
					var y=-59+i*19
					f(x,y,30,18,"97a4a1")
					f(x+6,y+3,18,6,PAPER)
					b(x+11,y+11,8,2,INK)
			signboard(detail,-33,-68,66,BLUE)
		"lift":
			elevator()
		"seat","chair":
			var seat="9b3540" if kind=="seat" else "364c60"
			f(-15,-22,30,22,INK)
			f(-13,-17,26,15,seat)
			b(-11,-16,22,2,"db6960" if kind=="seat" else "63aaa0")
			b(-14,-4,28,3,INK)
			for x in [-14,11]:
				b(x,-10,3,8,OAK)
				b(x,-10,3,2,GOLD)
			b(-10,-6,20,2,"692d34" if kind=="seat" else "223640")
			if kind=="seat":
				for x in [-9,6]:b(x,-13,2,6,"bd5354")
			else:
				b(-9,-12,3,5,GRAY)
				b(6,-12,3,5,GRAY)
		"popcorn":
			counter(109)
			f(-45,-65,58,34,GLASS)
			for i in 58:b(-42+i*11%49,-37-(i*7%15),4,4,GOLD if i%4 else PAPER)
			signboard("POPCORN",-46,-72,60,RED)
			for i in 5:
				f(15+6*i,-49,6,18,RED if i%2 else PAPER)
				b(14+i*6,-52-i%2*2,7,6,GOLD)
		"bay":
			for x in [-78,78]:b(x,-45,3,48,"eedc99")
			signboard("BAY 01" if shade<0 else "BAY 02",-36,3,72,TEAL,9)
		"sale":
			var u=fposmod(time,17)
			var dx=visitor.position.x
			if paid and u>=2.55 and u<4.22:
				var x=lerpf(dx,-dx,smoothstep(2.55,4.22,u))
				draw_circle(Vector2(x,-18-6*sin(u*2)),4,Color(OAK))
				draw_circle(Vector2(x,-19-6*sin(u*2)),3,Color(GOLD))
			if paid and u>4.25:
				var bounce=roundf(1.6*sin(10*u))
				f(dx+4,-12+bounce,7,6,PAPER)
				f(dx+2,-8+bounce,11,9,"cd9761")
				b(dx+4,-5+bounce,7,2,TEAL)
