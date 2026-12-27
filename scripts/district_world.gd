extends RefCounted
const Water=preload("res://scripts/baybay.gd")
const Quay=preload("res://scripts/daungan.gd")
const D=preload("res://scripts/district_data.gd")
const Details=preload("res://scripts/kanto_details.gd")
const Walk=preload("res://scripts/human_walk.gd")
const Art=preload("res://scripts/district_art.gd")
const CampoSanto=preload("res://scripts/campo_santo.gd")
var w
var id:String
var theme:String
var seed_id:int

func prop(kind:String,at:Vector2,variant:="",index:=0,foot:=Vector2.ZERO) -> Node2D:
	if kind=="pew" and foot.x>0:
		var scale_px=minf(1.,foot.x/106.)
		return preload("res://scripts/gamit.gd").put(w,"pew",at.x,at.y,106*scale_px,foot.y,"714337",scale_px)
	var p:=Art.new(kind,variant,index)
	p.position=at
	if kind in ["townhall","school","shop","landmark"] and foot.x>0:
		var shadow=preload("res://scripts/sulok.gd").detail(w,"foundation",at,-8,int(at.x))
		shadow.size_px=roundi(foot.x)
		shadow.pick=roundi(foot.y*.24)
		if kind=="townhall":w.window_lights.append(Vector4(at.x,at.y-98.,35.,.9))
		if kind=="landmark" and variant not in ["old","woods","tower","cemetery","bank","plant","warehouse"]:
			w.window_lights.append(Vector4(at.x,at.y-51.,57.,.80))
		if kind=="shop":w.window_lights.append(Vector4(at.x-24.,at.y-21.,34.,.88))
	p.z_index=int(at.y)
	w.add_child(p)
	if foot.x>0:
		var bottom:=at
		if kind=="stall" and variant in D.VENDORS and at.y<200: bottom.y-=7
		w.contact_shadow(bottom,Vector2(foot.x*0.54,6),0.29)
		w.solids.append(Rect2(at-Vector2(foot.x/2,foot.y),foot))
	return p

func build(world,key:String) -> void:
	w=world
	id=key
	if D.DOORS.has(id): outside()
	elif D.hall(id): corridor()
	elif D.ROOMS.has(id): furnished_room()
	if D.STOPS.has(id): station()

func station() -> void:
	var base:Vector2=D.STOPS[id]
	if id not in D.BAYS: prop("toda",base+Vector2(-26 if id!="hub" else 23,-28))
	w.cab=w.object(w.STREET_PROPS,2,base,Vector2(78,65) if id!="hub" else Vector2(46,42))
	w.driver=Walk.new(D.DRIVER_LOOK[id],w.adult_height())
	w.add_child(w.driver)
	w.driver.position=base+Vector2(38,3) if id in D.BAYS else base+Vector2(19,9)
	w.driver.z_index=int(base.y)+9
	w.driver.face(Vector2.DOWN)
	w.driver.hide()
	w.cab.z_index=int(base.y)
	if id in D.BAYS:
		w.solids.append(Rect2(base-Vector2(31,23),Vector2(62,23)))
	else:
		w.solids.append(Rect2(base-Vector2(17,12),Vector2(34,12)))
	if id in D.BAYS:w.add_night_light(base+Vector2(0,-39),74,0.93)
	else:w.add_night_light(base+Vector2(0,-19),63,0.86)

func outside() -> void:
	w.meadow()
	# A continuous clear carriageway joins all three maps.
	w.path([Vector2(-36,201),Vector2(138,201),Vector2(326,204),Vector2(512,198),Vector2(728,202)],42)
	w.path([Vector2(28,284),Vector2(114,273),Vector2(175,291),Vector2(326,335),Vector2(510,336),Vector2(669,309)],28,false)
	w.path([Vector2(154,218),Vector2(141,268),Vector2(152,297)],28,false)
	w.path([Vector2(580,208),Vector2(585,262),Vector2(599,330)],24,false)
	for key in D.DOORS[id]:
		var door:Vector2=D.DOORS[id][key]
		w.exits[key]=door
		if door.y<200: w.frontage(Rect2(door.x-17,door.y-15,34,24))
	match id:
		"salina","silong":preload("res://scripts/shore.gd").street(self)
		"bayan":
			w.town_clock=prop("townhall",Vector2(344,149),"",0,Vector2(205,126))
			for x in [118,570]:
				prop("shop",Vector2(x,151),"botika" if x==118 else "kapehan",0,Vector2(119,113))
				w.add_night_light(Vector2(x,143),58,0.79)
				for dx in [-51,52]: pot(Vector2(x+dx,158),true)
			w.add_night_light(Vector2(344,141),95,0.97)
			plaza()
		"palengke":
			for x in [32,184,344,502,656]:
				w.object(w.HOMES,int(x/12)%8,Vector2(x,63),Vector2(91,92))
			w.solids.append(Rect2(0,0,688,62))
			w.path([Vector2(56,159),Vector2(355,153),Vector2(640,157)],34,false)
			w.path([Vector2(370,211),Vector2(371,293),Vector2(354,350)],31,false)
			var n:=0
			for key in D.DOORS[id]:
				var door:Vector2=D.DOORS[id][key]
				var stall:=prop("stall",door-Vector2(0,9),key,n,Vector2(112,67))
				stall.set_process(key in ["bakery","fish"])
				w.add_night_light(door-Vector2(0,41),64,0.5 if key in D.DAY_STALLS else 0.98)
				Details.market(w,key,door,n)
				var seller:=Walk.new([4,0,5,7,2,5][n],w.adult_height())
				w.add_child(seller)
				seller.position=door+Vector2([-14,16,-21,-15,-19,-18][n],-4)
				seller.z_index=int(door.y)
				seller.face(Vector2.DOWN)
				w.day_stalls[key]=[stall,seller]
				n+=1
			w.street_prop(14,Vector2(621,301),Vector2(83,72),Rect2(590,276,62,24))
			w.street_prop(15,Vector2(639,352),Vector2(47,36),Rect2(620,342,34,10))
		"campus":
			prop("school",Vector2(344,153),"",0,Vector2(345,155)).scale.y=0.932
			for x in [72,606]:
				w.object(w.HOMES,5,Vector2(x,100),Vector2(121,103))
				w.block_house(Vector2(x,100),Vector2(113,77))
			for x in [228,344,460]:
				w.add_night_light(Vector2(x,122),76,0.7)
				w.add_night_light(Vector2(x,48),49,0.6)
			for x in [211,260,424,477]: pot(Vector2(x,161),true)
			w.frontage(Rect2(180,249,345,82))
			prop("plaza",Vector2(352,251)).z_index=-24
			for x in [229,460]:
				w.street_prop(7,Vector2(x,288),Vector2(64,42),Rect2(x-23,277,46,11))
				w.tree(Vector2(x-42,282))
			for x in [285,345,405]:
				w.object(w.STREET_PROPS,10,Vector2(x,328),Vector2(41,35))
			w.add_night_light(Vector2(350,285),101,0.82)
			w.street_prop(8,Vector2(614,297),Vector2(42,69),Rect2(606,282,13,15))
		_:
			extension()
	if id in ["bayan","campus"]:
		for x in [28,209,478,665] if id=="bayan" else [33,152,539,655]:
			w.tree(Vector2(x,151),true)
		for x in [40,143,542,645]:
			w.tree(Vector2(x,374))
	for x in [72,109,154,507,612]:
		w.plant(11,Vector2(x,358+(x%15)),Vector2(39,35))
	var pole_y:=149 if id=="palengke" else 164
	var north:Array[Vector2]=[Vector2(20,pole_y),Vector2(188,pole_y),Vector2(500,pole_y),Vector2(661,pole_y)]
	var south:Array[Vector2]=[Vector2(24,241),Vector2(187,242),Vector2(534,241),Vector2(661,242)]
	var garden:Array[Vector2]=[Vector2(35,334),Vector2(166,356),Vector2(305,359),Vector2(612,349),Vector2(620,160)]
	if id in ["bridge","rosario"]:
		north=[Vector2(25,158),Vector2(246,159),Vector2(442,158),Vector2(666,160)]
		south=[Vector2(43,245),Vector2(217,245),Vector2(469,245),Vector2(647,245)]
	if id=="harbor":
		north=[Vector2(24,162),Vector2(250,162),Vector2(437,162),Vector2(661,162)]
		south=[Vector2(34,243),Vector2(196,243),Vector2(487,243),Vector2(648,243)]
	elif id=="bridge":
		north=[Vector2(25,158),Vector2(222,159),Vector2(466,159),Vector2(666,160)]
		south=[Vector2(43,245),Vector2(206,245),Vector2(482,245),Vector2(647,245)]
	w.pole_line(north)
	w.pole_line(south,true)
	if id in ["bridge","harbor"]:
		garden=[Vector2(38,337),Vector2(135,360),Vector2(568,354),Vector2(612,349)]
	w.garden_details(garden)
	for x in range(43,667,45):
		for y in [182,215,248,323]:
			w.walk_points.append(Vector2(x,y))

func plaza() -> void:
	w.frontage(Rect2(196,247,311,91))
	prop("plaza",Vector2(351,253)).z_index=-24
	prop("fountain",Vector2(345,302),"",0,Vector2(83,26))
	w.add_night_light(Vector2(345,281),76,0.81)
	for x in [233,457]:
		w.street_prop(7,Vector2(x,290),Vector2(69,51),Rect2(x-24,279,48,11))
		for p in [-28,28]: pot(Vector2(x+p,318),true)
	w.street_prop(4,Vector2(592,291),Vector2(72,75),Rect2(573,271,38,20))
	w.street_prop(6,Vector2(586,336),Vector2(47,39),Rect2(567,322,38,14))
	w.add_night_light(Vector2(590,302),67,0.72)

func pot(at:Vector2,flowers:=false) -> void:
	w.furnishing(w.STREET_PROPS,10 if flowers else 9,at,Vector2(36,39),Vector2(17,10))

func corridor() -> void:
	var level:=int(id.right(1))
	w.room("hall",true)
	w.box(Rect2(100,46,488,88),[Color("#416a60"),Color("#855b43"),Color("#426782"),Color("#706143"),Color("#5d5478")][level-1],2)
	w.box(Rect2(100,121,488,15),Color("#493b35"),3)
	for x in range(100,586,9): w.box(Rect2(x,121,1,14),Color("#261f29"),4)
	w.box(Rect2(100,120,488,2),Color("#cc9363"),4)
	w.solids.append(Rect2(100,90,488,49))
	for num in range(1,6):
		var key:=str(level*100+num)
		var place:=D.floor_door(num)
		prop("door",place-Vector2(0,26),key)
		w.exits[key]=place
		if num<5: w.object("decor-v3.png",0,place+Vector2(44,-50),Vector2(37,51))
		w.walk_points.append(place+Vector2(0,43))
	if level<5:
		prop("stairs",Vector2(537,259),"F"+str(level+1),1,Vector2(54,40))
		w.exits["floor"+str(level+1)]=Vector2(537,274)
	if level>1:
		prop("stairs",Vector2(151,259),"F"+str(level-1),0,Vector2(54,40))
		w.exits["floor"+str(level-1)]=Vector2(151,274)
	else: pot(Vector2(156,245))
	# Keep the floor plaque on the wall, off the walkable route.
	preload("res://scripts/bayan_art.gd").put(w,"plaque",344,62,"F%d   •   %d – %d"%[level,100*level+1,100*level+5])
	for x in [123,565]:
		w.furnishing(w.INTERIOR,5,Vector2(x,164),Vector2(53,57),Vector2(27,16))
	for x in [203,485]:
		pot(Vector2(x,228),true)
	w.box(Rect2(232,208,224,52),Color("28626140"),-7)
	for y in [210,256]:w.box(Rect2(232,y,224,2),Color("f4cf8f77"),-6)
	for x in [225,464]:
		w.furnishing(w.INTERIOR,4,Vector2(x,312),Vector2(85,58),Vector2(63,24))
		pot(Vector2(x-47,313),true)
		w.walk_points.append(Vector2(x,246))
	w.exits.exit=Vector2(344,338)
	w.place_names.exit="Lumabas sa paaralan"

func stuff(sheet:String,index:int,x:int,y:int,width:=64,height:=66) -> void:
	w.furnishing(sheet,index,Vector2(x,y),Vector2(width,height),Vector2(width*0.69,clampi(int(height/3.0),13,29)))

func desk(x:int,y:int,style:String) -> void:
	var width:=38 if style=="class" else 56
	prop("radio" if style=="radio" else "desk",Vector2(x,y),style,seed_id,Vector2(width,17))
	prop("seat",Vector2(x,y+17),"",0,Vector2(18,8))

func furnished_room() -> void:
	if id=="campo_lane":
		w.passage=preload("res://scripts/campo_lane.gd").new()
		w.add_child(w.passage)
		w.passage.furnish(w)
		return
	if id in ["church","wing_church"]:
		preload("res://scripts/rosario.gd").furnish(w)
		return
	if id in D.SCREENS or id in ["cinema","ligaya_2f"]:
		preload("res://scripts/ligaya_art.gd").furnish(self)
		return
	var data:Array=D.ROOMS[id]
	theme=data[1]
	if id in D.PORTS:
		preload("res://scripts/shore.gd").room(self)
		return
	if id in ["pier","woods","village","subdi","drain"]:
		landscape()
		return
	seed_id=int(id) if D.school_room(id) else id.length()
	if id in ["cemetery","wing_cemetery"]:
		CampoSanto.furnish(w)
		return
	if id=="bank":
		courtyard()
		return
	var shell="apartment" if id=="kapehan" else ("hall" if theme in ["department","civic"] else ["hall","store","hardware","junk","maya_home","nico_home"][seed_id%6])
	if id=="triage_er" or id in D.HOSPITAL or D.patient(id):shell="hall"
	w.room({"rivera":"apartment","santos":"nico_home","reyes":"albularyo_home","navarro":"driver_home","dizon":"maya_home","flores":"maya_home","marin":"driver_home","agbay":"driver_home","lim":"nico_home"}.get(id,shell),true)
	if w.home_plan: return
	if theme in ["civic","department"] or id=="kapehan":
		preload("res://scripts/bayan_rooms.gd").furnish(self)
		return
	if theme=="pharmacy":
		preload("res://scripts/pharmacy.gd").furnish(self)
		return
	if id=="triage_er" or id in D.HOSPITAL or D.patient(id):
		preload("res://scripts/wards.gd").furnish(self)
		return
	if id in D.LUNTIAN:
		var level := "%dF" % (D.LUNTIAN.find(id)+1)
		prop("board",Vector2(344,90),"LUNTIAN "+level)
		Details.piece(w,"lift",D.LIFT_DOOR.x,D.LIFT_DOOR.y,level,77,11)
	else:
		prop("board",Vector2(344,90),(id+"   " if D.school_room(id) else "")+tr(data[0]).to_upper())
	if id in Details.ROOMS:
		Details.interior(self)
		return
	preload("res://scripts/room_fit.gd").new().build(self)

func extension():
	if id in D.EXTENDED:
		outskirts()
		return
	var rural:=id in ["rosario","bridge"]
	var is_bridge:=id=="bridge"
	if is_bridge:
		Water.install(w,"hilaga")
		Water.install(w,"timog")
		Quay.place(w,"railing",344,168,168)
		Quay.place(w,"span",344,247,246)
		for x in [248,440]:
			w.add_night_light(Vector2(x,117),62,.64)
			w.add_night_light(Vector2(x,107),10,1.15)
		for x in [254,434]:
			w.add_night_light(Vector2(x,273),54,.88)
			w.add_night_light(Vector2(x,272),9,1.14)
			w.solids.append(Rect2(x-13,243,26,67))
		w.box(Rect2(239,234,210,14),Color("a8997c"),-5)
		for x in range(239,449,15):w.box(Rect2(x,235,1,10),Color("84765f"),-4)
		for x in [238,448]:
			for y in [179,222]:
				for s in range(0,6):w.box(Rect2(x+2*s,y,1,4),Color("343539"),-5)
		w.solids.append(Rect2(239,155,210,14))
		w.solids.append(Rect2(239,238,210,11))
		for x in [474,521,568,618]:w.frontage(Rect2(x-21,84,43,47))
		for x in [481,577]:w.tree(Vector2(x,107),true)
	if id=="rosario":
		CampoSanto.street_wall(w)
		for x in [310,344,389]:w.tree(Vector2(x,142))
	for key in D.DOORS[id]:
		var at:Vector2=D.DOORS[id][key]-Vector2(0,13)
		var h:=41 if key in ["bank","cemetery"] else (130 if key in ["tower","hospital"] else 95)
		prop("landmark",at,key,0,Vector2(147,h))
		Details.facade(w,key,at)
		w.add_night_light(at+Vector2(0,-25),72,.46 if key in ["old","tower"] else .99)
		for off in [-64,64]:pot(at+Vector2(off,6),true)
	for x in ([59,239,445,644] if rural else [27,218,467,663]):
		w.tree(Vector2(x,142),x%2==1)
	var trees:=[38,205,479,630] if rural else [59,262,468,654]
	if id in D.BAYS:trees=[41,223,449,648]
	for x in trees:
		if id in D.BAYS:
			w.tree(Vector2(x,376),x>400)
		else:w.tree(Vector2(x,341+(x%26)),x%3==0)
		w.shrub(Vector2(x+17,353))
		w.flowers(Vector2(x-14,363))
	if not rural:
		for x in [112,245,455,581]:
			w.object(w.HOMES,x%8,Vector2(x,50),Vector2(121,86))
			w.block_house(Vector2(x,50),Vector2(105,44))
	else:
		for x in [75,228,492,611]:
			w.tree(Vector2(x,70))
			w.shrub(Vector2(x+21,62))
	if id in D.BAYS:
		preload("res://scripts/avenida_bays.gd").build(w)
		return
	for x in [129,552]:
		if is_bridge:
			w.street_prop(7,Vector2(x,294),Vector2(72,52),Rect2(x-26,282,52,12))
			w.path([Vector2(x-46,294),Vector2(x+48,293)],38,false)
			w.add_night_light(Vector2(x,285),63,.52)
			continue
		if rural:w.path([Vector2(x-64,294),Vector2(x+63,293)],42,false)
		else:
			w.frontage(Rect2(x-67,245,137,75))
			for dx in [-60,60]:
				w.box(Rect2(x+dx,258,2,48),Color("#e1c69793"),-21)
				w.box(Rect2(x+dx,305,11,2),Color("#e1c69793"),-21)
		for off in [-70,69]:
			pot(Vector2(x+off,294),off>0)
		prop("pew",Vector2(x,297),"",0,Vector2(105,14))
		w.add_night_light(Vector2(x,287),71,.58)
	if not is_bridge:
		w.frontage(Rect2(269,246,150,72))
		if id=="rosario":prop("fountain",Vector2(344,302),"",0,Vector2(87,17))
		else:w.street_prop(2,Vector2(346,303),Vector2(73,55),Rect2(317,282,58,21))
		w.add_night_light(Vector2(344,292),69,.74)

func courtyard():
	w.meadow()
	w.path([Vector2(343,83),Vector2(345,226),Vector2(344,384)],36,false)
	w.exits.exit=Vector2(344,338)
	w.place_names.exit="Lumabas"
	Water.install(w,"ilalim")
	Quay.place(w,"underpass",0,0,134)
	for x in [119,262,426,570]:
		w.add_night_light(Vector2(x,62),55,.8)
		w.add_night_light(Vector2(x,62),11,1.1)
	for x in [114,344,574]:
		Quay.place(w,"mooring",x,99,99,.54)
	for x in [41,85,607,655]:
		for y in [99,176,272,365]:w.tree(Vector2(x,y),x%3==0)
	w.frontage(Rect2(97,101,495,55))
	for x in [189,495]:
		w.solids.append(Rect2(x-30,90,56,44))
	for side in [200,489]:
		w.street_prop(3 if side==200 else 13,Vector2(side,245),Vector2(110,74),Rect2(side-44,218,88,29))
	for x in [162,220,461,523]:w.shrub(Vector2(x,303))
	for x in [309,384]:w.add_night_light(Vector2(x,211),101,.76)
	for x in [305,345,380]:
		for y in [132,237,304]:w.walk_points.append(Vector2(x,y))
	prop("board",Vector2(344,104),tr(D.ROOMS[id][0]).to_upper()).z_index=102
	w.npc_positions[id]=Vector2(333,178)
	w.box(Rect2(322,332,44,14),Color("#c8a66c"),-6)

func outskirts():
	var forest=id=="hills"
	var coastal=id=="harbor"
	var industrial=id=="works"
	if coastal:
		Water.install(w,"daungan")
		Water.install(w,"muelle")
		Quay.boat(w,343,68,.83,2,true)
		Quay.boat(w,246,327,.84,0)
		Quay.boat(w,443,339,.84,1)
		Quay.place(w,"slip",344,258,1,1.,1)
		Quay.place(w,"wharf",344,114,114,.52)
		for x in [324,364]:w.add_night_light(Vector2(x,97),47,.68)
		w.water_decks.append(Rect2(314,254,60,80))
		w.solids.append(Rect2(235,111,218,5))
		w.frontage(Rect2(228,107,232,47))
	if forest:
		for i in 15:
			w.tree(Vector2(18+i*48,40+((i*83)%52)),i%2==1)
	else:
		for i in 6:
			var x=50+i*118
			if coastal and i in [2,3]:continue
			w.object(w.HOMES,(i+id.length())%8,Vector2(x,54),Vector2(116,85))
			w.block_house(Vector2(x,54),Vector2(89,45))
	for key in D.DOORS[id]:
		var at=D.DOORS[id][key]-Vector2(0,14)
		prop("landmark",at,key,0,Vector2(148,94))
		if key=="plant":
			for dx in [-57,49]:
				w.box(Rect2(at.x+dx,9,12,59),Color("#55464b"),110)
				for j in 3:w.box(Rect2(at.x+dx,9+j*16,12,5),Color("#cd8a65"),111)
		for dx in [-79,79]:
			pot(at+Vector2(dx,6),true)
			w.add_night_light(at+Vector2(dx*.6,-30),71,.74)
	for x in [52,270,422,632]:
		if forest or id=="estates":w.tree(Vector2(x,151),x<320)
		if not coastal:
			w.tree(Vector2(x,361),x>350)
			w.flowers(Vector2(x+17,357))
	for x in [115,570]:
		if forest:
			var plants:Array[Vector2]=[Vector2(x,290),Vector2(x+35,333)]
			w.garden_details(plants)
			for j in 3:w.tree(Vector2(x+j*35,319+j*13))
		else:
			w.frontage(Rect2(x-66,254,133,69))
			w.street_prop(13 if industrial or coastal else 15,Vector2(x,301),Vector2(74,53),Rect2(x-27,282,54,17))
	if id=="plaza":
		prop("fountain",Vector2(344,309),"",0,Vector2(86,18))
		for x in [235,450]:prop("pew",Vector2(x,300),"",0,Vector2(72,14))
	if id=="estates":
		for x in [235,345,455]:
			w.block_house(Vector2(x,331),Vector2(87,54))
			w.object(w.HOMES,{235:2,345:3,455:6}[x],Vector2(x,331),Vector2(122,101))
	if not coastal:
		for x in [117,344,570]:w.add_night_light(Vector2(x,289),69,.64)

func landscape():
	w.meadow()
	w.path([Vector2(344,60),Vector2(344,370)],41,false)
	w.exits.exit=Vector2(344,339)
	w.place_names.exit="Lumabas"
	w.npc_positions[id]=Vector2(333,178)
	var sides=[166,519]
	if id=="pier":
		Water.install(w,"palengke")
		Quay.boat(w,164,76,.95,0)
		Quay.boat(w,505,72,1.,2)
		Quay.boat(w,332,56,.74,3,true)
		Quay.place(w,"jetty",344,101,0)
		Quay.place(w,"wharf",344,116,116)
		w.solids.append(Rect2(127,98,434,21))
		for x in [306,382]:
			w.add_night_light(Vector2(x,83),71,.76)
			w.add_night_light(Vector2(x,83),10,1.12)
		for x in [190,495]:
			prop("stall",Vector2(x,213),"fish",0,Vector2(119,33))
	elif id=="drain":
		w.box(Rect2(0,0,688,384),Color("#1c3137"),-25)
		for j in 15:
			for i in 14:w.box(Rect2(i*51+(j%2)*25-25,26*j,50,25),Color("#35474b").darkened(.036*((i+j)%4)),-24)
		for x in sides:
			w.pond(PackedVector2Array([Vector2(x-58,30),Vector2(x+58,30),Vector2(x+65,401),Vector2(x-63,410)]))
			for y in [117,225,328]:prop("iron",Vector2(x,y),"",0,Vector2(127,10))
	else:
		for x in [28,90,595,666]:
			for y in [86,157,233,315,385]:w.tree(Vector2(x,y),x%3==0)
		for x in sides:
			if id=="woods":
				for j in 5:w.tree(Vector2(x+sin(j*2.1)*48,95+51*j),j%2==1)
				w.shrub(Vector2(x,333))
			else:
				w.object(w.HOMES,1 if id=="village" else 5,Vector2(x,175),Vector2(174,134))
				w.block_house(Vector2(x,175),Vector2(145,85))
				if id=="village":prop("stall",Vector2(x,297),"fruit" if x<344 else "bakery",0,Vector2(119,35))
				else:prop("pew",Vector2(x,271),"",0,Vector2(80,18))
	for x in [273,409]:
		w.add_night_light(Vector2(x,181),76,.68)
		for y in [148,233,285,311]:w.walk_points.append(Vector2(x,y))
