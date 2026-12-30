extends Node2D
const D=preload("res://scripts/district_data.gd")
const Rain=preload("res://scripts/rain_pose.gd")
const Walk=preload("res://scripts/human_walk.gd")
const Palette=preload("res://scripts/resident_palette.gd")
const BUS=preload("res://scripts/city_traffic.gd")
const INK="1c2534"
const GOLD="f2c974"
var kind=""
var identity:=-1
var time=0.0
var motion=0.0
var ghost=false
var trip=false
var game
var age=0.0
static func art(w,key,pt,z):
	var a=new()
	a.kind=key
	a.position=pt
	a.z_index=z
	a.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	w.add_child(a)
	a.set_process(key in ["fair","depot","garage90","jail90"])
	return a
static func street(builder):
	var w=builder.w
	var keys=D.DOORS[builder.id].keys()
	for key in keys:
		var spot=D.DOORS[builder.id][key]-Vector2(0,11)
		var style={"busport":"terminal","depot":"bank","hotel90":"mansion","convent":"church","island":"pier","orphan":"subdi","center7":"tower","fair":"cinema","garage90":"warehouse","jail90":"police"}[key]
		if key=="fair":
			art(w,"fair",spot-Vector2(-47,17),int(spot.y)-1)
			builder.prop("shop",spot,"fair",0,Vector2(120,60))
		else:
			var block=builder.prop("landmark",spot,style,0,Vector2(143,80))
			block.custom_sign={"busport":"BUS   •   SALINA","depot":"LRT   •   SALINA","hotel90":"HOTEL MARILAG","convent":"STA. INES","island":"PULO NG LAMBAT","orphan":"PAG-ASA","center7":"SILONG   •   7F","garage90":"PARKING   •   B2","jail90":"PIITAN"}[key]
		w.add_night_light(spot-Vector2(0,21),67,.8)
		for side in [-1,1]:builder.pot(spot+Vector2(76*side,2),true)
		w.path([spot+Vector2(0,11),Vector2(spot.x,186 if spot.y<170 else 349)],22,false)
	for a in [34,222,441,656]:
		w.tree(Vector2(a,139),true)
	for x in [62,249,428,643]:w.tree(Vector2(x,362))
	for x in [291,382]:
		builder.pot(Vector2(x,302),true)
	if builder.id=="salina":art(w,"tracks",Vector2(345,48),21)
static func room(b):
	var w=b.w
	var id=b.id
	if id in ["island","fair","busport","depot"]:
		w.meadow()
		w.path([Vector2(340,90),Vector2(351,241),Vector2(344,370)],39,false)
		w.path([Vector2(65,225),Vector2(346,222),Vector2(620,227)],29,false)
		w.exits.exit=Vector2(344,338)
		w.place_names.exit="Lumabas"
		for x in [50,113,579,635]:
			w.tree(Vector2(x,183 if id=="island" else 146),true)
			w.tree(Vector2(x,336))
		if id=="island":
			preload("res://scripts/baybay.gd").install(w,"isla")
			var dock=preload("res://scripts/daungan.gd")
			dock.place(w,"slip",344,94,0)
			dock.boat(w,230,96,1.12,0)
			dock.boat(w,477,109,1.04,1)
			dock.boat(w,389,49,.72,2,true)
			w.water_decks.append(Rect2(320,102,48,74))
			for x in [318,370]:
				w.add_night_light(Vector2(x,115),49,.79)
				w.add_night_light(Vector2(x,115),8,1.12)
			for x in [192,498]:w.add_night_light(Vector2(x+12,177),54,.72)
			for x in [158,526]:
				art(w,"netting",Vector2(x-49,288),287)
				w.solids.append(Rect2(x-69,277,40,11))
		elif id=="fair":
			art(w,"fair",Vector2(337,143),118)
			for x in [172,513]:b.prop("shop",Vector2(x,177),"fair" if x==172 else "tickets",0,Vector2(112,66))
		elif id=="busport":
			for tx in [160,529]:
				if tx<344:preload("res://scripts/gamit.gd").put(w,"pasada",tx,238,104,38,"316068",.93)
				else:b.prop("stall",Vector2(tx,238),"bakery",0,Vector2(119,36))
			for k in 2:
				var coach=BUS.new(16,k==1,k)
				coach.position=Vector2(223+k*240,149)
				coach.lit=true
				coach.z_index=148
				w.add_child(coach)
				w.solids.append(Rect2(coach.position-Vector2(56,27),Vector2(112,27)))
			art(w,"shelter",Vector2(346,135),134)
		else:
			art(w,"tracks",Vector2(344,114),90)
			art(w,"station_clock",Vector2(409,149),142)
			art(w,"depot",Vector2(344,122),101)
			w.solids.append(Rect2(60,84,570,44))
		for x in [172,516]:
			if id in ["busport","depot"]:
				preload("res://scripts/gamit.gd").put(w,"pew",x,301,77,10,"537076",.74)
			else:
				art(w,"seating",Vector2(x,301),300)
				w.solids.append(Rect2(x-21,292,42,10))
			if id!="island":w.add_night_light(Vector2(x,235),106,.8)
	else:
		preload("res://scripts/ayos.gd").new().furnish(b)
		return
	w.npc_positions[id]=Vector2(333,178)
	for x in [272,338,410]:
		for y in [169,222,281]:w.walk_points.append(Vector2(x,y))
func _process(dt):
	time+=dt
	age+=dt
	if age<.05:return
	age=0
	queue_redraw()
func box(x,y,a,b,c):
	draw_rect(Rect2(round(x),round(y),a,b),Color(c))
func link(a,b,c,w:float=1.0):
	draw_line(a,b,Color(c),w)
func person(pt,look=2,side=0,moving=false,sz=30.0,tex=null):
	var frame=Walk.pose(side,time,moving)
	var row=side+(0 if tex else 4*look)
	draw_texture_rect_region(tex if tex else Walk.SHEET,Rect2(pt-Vector2(sz*.5,sz*.92),Vector2(sz,sz)),Rect2((frame%4)*64,row*64,64,64))
func resident(pt:Vector2,id:int,side:=0,moving:=false,sz:=30.):
	var col:=side*8+int(time*11.)%8 if moving else 32+side
	if not moving and side==0 and fposmod(time+id*.67,4.8)<.12:
		col=37+4*Walk.MOODS[id]
	draw_texture_rect(Walk.tile(id,col),Rect2(pt-Vector2(sz*.5,sz*.92),Vector2.ONE*sz),false)

func train(x,y):
	for car in 3:
		var a=x+car*137
		box(a-2,y-51,137,48,INK)
		box(a,y-49,133,41,"e2deca")
		box(a,y-46,133,3,"348794")
		box(a,y-41,133,19,"24394b")
		for i in 9:
			var u=a+3+14*i
			box(u,y-39,12,14,"e9b76b" if i%3 else "709294")
			box(u+1,y-36,10,9,"50828a" if i%3==0 else "76534b")
			if i%3:box(u+3,y-32,6,7,INK)
		box(a,y-20,133,4,"cd693d")
		for n in [28,92]:
			box(a+n,y-42,18,33,INK)
			for k in [1,9]:
				box(a+n+k,y-41,7,31,"98a4a5")
				box(a+n+k+1,y-39,5,13,"26495c")
		for n in [15,118]:
			draw_circle(Vector2(a+n,y-4),5,Color(INK))
			draw_circle(Vector2(a+n,y-4),2,Color("929797"))
func _draw():
	match kind:
		"shutter90":
			box(-53,-37,103,38,INK)
			for j in 9:
				box(-52,-36+4*j,101,3,"445668")
				box(-52,-36+4*j,101,1,"76848c")
			box(-1,-35,2,33,INK)
			box(-15,-27,30,12,"794230")
			draw_string(ThemeDB.fallback_font,Vector2(-12,-18),"SARADO",HORIZONTAL_ALIGNMENT_LEFT,-1,6,Color("ffe8bc"))
		"column90":
			box(-10,-70,20,71,INK)
			box(-9,-69,18,68,"81858b")
			box(-8,-68,5,67,"a1a298")
			for j in 3:
				box(-9,-23+7*j,18,7,INK)
				for k in 7:box(-9+k,-23+7*j+k,9,1,"cf9945")
			draw_string(ThemeDB.fallback_font,Vector2(-7,-38),"B2",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color(INK))
		"lamp90":
			box(-7,-3,14,4,INK)
			box(-1,-26,3,24,"ad7c4b")
			for j in 9:box(-5-floori(j*.5),-28+j,10+floori(j*.5)*2,1,"e9be77")
			box(-8,-19,17,2,"8c5540")
			draw_circle(Vector2(0,-17),4,Color("ffe2a5"))
		"curtain90":
			box(-23,-25,46,28,INK)
			box(-21,-23,42,24,"4d7987")
			for k in [-13,0,13]:box(k,-24,2,25,"332837")
			for j in 23:
				var d=absi(15-j)
				for side in [-1,1]:
					box(side*19-d*.28-2,-24+j,4+d*.65,1,"964641")
			box(-26,-27,52,3,"b88a51")
			box(-25,1,50,3,"976453")
		"chest90":
			box(-17,-19,35,20,INK)
			box(-16,-18,33,14,"624533")
			box(-18,-21,37,5,"a5774e")
			for y in [-15,-9]:
				box(-14,y,29,4,"916144")
				box(-1,y+1,4,2,GOLD)
			box(1,-23,12,3,"dbcc9f")
			box(3,-26,10,3,"a34536")
			box(-13,-27,5,6,"f2e5bd")
		"seating":
			for x in [-18,15]:
				box(x,-19,4,20,INK)
				box(x,-16,2,17,"72929a")
			for y in [-18,-13,-7]:
				box(-23,y,46,5,INK)
				box(-22,y,44,3,"916041")
				box(-22,y,44,1,"d59a65")
		"netting":
			for x in [-26,24]:
				box(x,-27,4,31,INK)
				box(x,-26,2,29,"a37046")
			for j in 10:
				link(Vector2(-23+5*j,-20),Vector2(-16+5*j,-2),"d8b47c")
				link(Vector2(-23+5*j,-2),Vector2(-16+5*j,-20),"b58760")
		"station_clock":
			box(-3,-60,6,61,INK)
			box(-2,-60,2,60,"8b8266")
			box(-11,-4,22,4,INK)
			draw_circle(Vector2(0,-49),17,Color(INK))
			draw_circle(Vector2(0,-49),15,Color("e9dbac"))
			for k in 12:draw_circle(Vector2(0,-49)+Vector2.from_angle(TAU*k/12.0)*12,1,Color(INK))
			link(Vector2(0,-49),Vector2(4,-56),INK,2)
			link(Vector2(0,-49),Vector2(0,-60),INK,1.5)
		"tracks":
			box(-360,-7,720,19,"4e5153")
			for i in 92:box(-361+8*i,-7,4,19,"765943")
			for i in [-5,6]:
				box(-360,i,720,3,INK)
				box(-360,i,720,1,"cfb99f")
		"depot":
			train(-203+clampf(sin(time*.21)*3,-1,1)*580,-8)
		"shelter":
			for x in [-29,26]:
				box(x,-30,4,30,INK)
				box(x+1,-29,1,29,"b5d5bc")
			box(-32,-33,65,7,INK)
			box(-30,-34,61,5,"27666c")
			box(-29,-34,60,1,"93ccc3")
			box(-30,-28,61,1,GOLD)
			box(-24,-8,45,4,"764b36")
			box(-24,-9,45,2,"c79461")
			for x in [-21,16]:box(x,-6,3,6,INK)
			box(30,-25,2,25,"19393d")
			box(26,-28,10,10,"2c626f")
			box(28,-26,6,5,"f7d778")
			box(29,-25,4,2,INK)
			for x in [28,32]:box(x,-21,2,2,"e0e8bc")
		"fair":
			var c=Vector2(0,-53)
			for side in [-1,1]:
				link(c,Vector2(side*31,0),INK,6)
				link(c,Vector2(side*31,0),"c59869",2)
			draw_arc(c,49,0,TAU,48,Color(INK),5)
			draw_arc(c,49,0,TAU,48,Color(GOLD),2)
			for i in 12:
				var v=c+Vector2.from_angle(time*.24+i*TAU/12)*49
				link(v,c,"785442",2)
				box(v.x-6,v.y-1,12,11,INK)
				box(v.x-5,v.y,10,4,"f6d79a")
				box(v.x-5,v.y+4,10,5,["cf6045","428580","e5a448"][i%3])
			draw_circle(c,7,Color("ffe4a1"))
		"hotel90","mirror":
			box(-17,-46,34,49,"584344")
			box(-15,-44,30,45,"bd9b69")
			box(-13,-42,26,40,"416770")
			if ghost:
				person(Vector2(0,-4),5,0,false,36)
				draw_string(ThemeDB.fallback_font,Vector2(-10,-30),"271",HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("e0f8dc"))
			link(Vector2(-12,-12),Vector2(10,-41),"c5dfce69",3)
		"convent":
			box(-2,-54,5,38,"653932")
			box(-13,-44,27,5,"613c33")
			for j in 12:box(-6-j*.54,-23+2*j,13+j,2,"c4964d")
			box(-14,-3,28,3,GOLD)
		"bed","blanket":
			box(-41,-32,82,35,INK)
			box(-39,-30,78,31,"845735")
			box(-39,-26,79,29,INK)
			box(-36,-25,73,23,"c15748" if kind=="bed" else "417e87")
			for y in [-21,-4]:box(-36,y,72,1,"f3d79a")
			box(-33,-23,15,18,"fff1d5")
			box(-32,-9,13,4,"b1a98e")
			box(-17,-25,3,23,"e3c292")
			for j in 6:
				box(-10+j*7,-22,2,18,"fff7d019")
			box(-36,-4,73,3,"663f34")
			for x in [-40,36]:
				box(x,-35,5,39,INK)
				box(x+1,-35,3,37,"8e5d42")
				box(x,-36,5,2,GOLD)
		"orphan":
			for i in 6:box(i*12-36,-15,10,12,["b96546","4e8f98","ddae63"][i%3])
		"center7":
			box(-28,-23,56,22,"2b3041")
			box(-16,-20,32,11,"609889")
			for i in 7:box(-12+4*i,-19,2,9,INK)
			box(-27,-26,54,6,"935043")
		"parking":
			for i in [-45,45]:box(i,-66,3,135,"d6c592")
			box(-15,-66,28,132,"94836d")
			for j in 8:box(-12,-61+j*16,22,6,"3a3d40")
		"garage90":
			box(-179,-47,358,52,"222e38")
			var x=round(sin(time)*126)
			box(x-30,-40,60,33,"ddd7c4")
			box(x-30,-22,60,6,"b54e42")
			box(x+8,-38,18,12,"32485a")
			for j in [-16,18]:draw_circle(Vector2(x+j,-8),7,Color(INK))
		"bars","jail90":
			box(-50,-69,101,72,"23303d")
			if kind=="jail90" and ghost:person(Vector2(31*sin(time),-6),4,1,true,45)
			for i in 10:
				box(-49+i*11,-69,4,72,"101b2a")
				box(-49+i*11,-69,1,72,"869399")
			for y in [-67,-7]:box(-50,y,102,4,"677071")
		"person":
			resident(Vector2.ZERO,identity)
		"exchange":
			if motion<1.12:
				resident(Vector2(0,-14).lerp(Vector2(45,-31),smoothstep(0,1.12,motion)),4+posmod(identity,24),2,true)
			else:
				resident(Vector2(4,-28).lerp(Vector2(0,-14),smoothstep(1.12,2.25,motion)),identity,3,true)
		"school","family":
			var side=0 if motion==0 else (2 if motion>0 else 1)
			if ghost:
				if kind=="family":
					var child_side:=1 if side==1 else -1
					var kid_frame:=6*16+Walk.pose(side,time,motion!=0)
					draw_set_transform(Vector2(11*child_side,1),0,Vector2.ONE*19.0/64.0)
					Rain.body(self,kid_frame,Walk.tile(34,side*8+int(time*11.)%8 if motion!=0 else 32+side,kid_frame))
					draw_set_transform(Vector2.ZERO)
					# Join both sleeves at one clasp under the shared canopy.
					var clasp:=Vector2(7*child_side,-8)
					var parent_arm:=Vector2(2*child_side,-12)
					var child_arm:=Vector2(11*child_side,-7)
					link(parent_arm,clasp,INK,3.3)
					link(child_arm,clasp,INK,2.7)
					link(parent_arm,clasp,"d99765",2.0)
					link(child_arm,clasp,"d99765",1.5)
					draw_circle(clasp,1.35,Color(INK))
					draw_circle(clasp,.90,Color("#f2bd88"))
					rain_walker(5,side,motion!=0,30,true)
				else:rain_walker(2,side,true,24)
			elif kind=="school":
				resident(Vector2.ZERO,identity,side,true,24)
				school_bag()
			else:
				var follow:=1 if side==1 else -1
				resident(Vector2.ZERO,identity,side,motion!=0)
				resident(Vector2(11*follow,1),34,side,motion!=0,19)
				link(Vector2(3*follow,-11),Vector2(9*follow,-7),"f2c298",2)
		"vendor":
			person(Vector2(-12,0),4,0)
			box(-7,-18,21,14,INK)
			box(-6,-16,19,10,["dc9952","438d7e","225777"][int(motion)])
			box(-3,-14,12,4,"f3dda2")
			for x in [-3,10]:draw_circle(Vector2(x,-3),3,Color(INK))
			box(5,-35,2,18,"8b5934")
			cart_canopy(5,-35)
			for i in 3:
				box(-5+i*6,-23,5,6,"aaaba3" if motion==0 else "a55b34")
				box(-5+i*6,-23,5,1,CREAM90)
		"fiesta90":
			for j in 7:
				var x=j*17-51
				box(x,-21,2,27,INK)
				for k in 5:box(x-4-k%2,-18+k*2,10,2,["d85d3e","ffd56b","359290"][j%3])
				box(x,-19,2,11,"ffe0a3")
		"hand90":
			match int(motion):
				0:
					box(-4,-9,9,12,INK)
					box(-2,-14,1,6,"cbcaaf")
					box(-2,-6,5,4,"8fbfa7")
				1:
					box(-6,-6,13,9,INK)
					draw_circle(Vector2(1,-2),3,Color("89bab7"))
					box(-3,-9,5,3,"736562")
				2:
					box(-4,-9,9,12,"724828")
					box(-2,-7,5,8,"ffe290")
					draw_circle(Vector2(0,-3),10,Color("ecc65124"))
				3:
					box(-6,-8,13,13,"82422f")
					box(-5,-6,11,9,"e3ad64")
					box(0,-8,2,13,"f6deae")
const CREAM90="f6deb2"

func school_bag() -> void:
	var lower:=2 if ghost else 0
	box(-5,-13+lower,9,7,"eae4ce")
	box(-3*motion-3,-14+lower,5,9,"6e3f35")
	box(-3*motion-2,-12+lower,3,2,"b98d50")

func rain_walker(look:int,side:int,moving:bool,size_px:float,shared:=false) -> void:
	var frame:=look*16+Walk.pose(side,time,moving)
	var ratio:=Vector2.ONE*size_px/64.0
	draw_set_transform(Vector2.ZERO,0,ratio)
	Rain.body(self,frame,Walk.tile(identity,side*8+int(time*11.)%8 if moving else 32+side,frame))
	if kind=="school":
		draw_set_transform(Vector2.ZERO)
		school_bag()
		draw_set_transform(Vector2.ZERO,0,ratio)
	Rain.held(self,frame,0,Color("#eae4ce") if kind=="school" else Color(Palette.SHIRTS[identity]),shared,Color(Palette.SKIN[identity]))
	draw_set_transform(Vector2.ZERO)

func cart_canopy(x,y):
	var shell="ba5446"
	var light="eca064"
	box(x,y-1,2,3,INK)
	for k in 7:
		var w=[5,11,15,19,21,23,25][k]
		box(x-floori(w*.5),y+k,w,1,INK)
		box(x-floori(w*.5)+1,y+k,w-2,1,shell)
		box(x-floori(w*.22),y+k,floori(w*.43),1,light)
	for j in 3:
		box(x-12+j*8,y+7,8,1,INK)
		box(x-10+j*8,y+7,4,1,shell)
		box(x-10+j*8,y+8,4,1,INK)
