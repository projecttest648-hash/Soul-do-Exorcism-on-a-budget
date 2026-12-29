extends Node2D
## Art, footprints and local doors share the same 688 x 384 coordinate system.
## A visit to a shop inherits its parent case, district and return point.
const D=preload("res://scripts/district_data.gd")
const Home=preload("res://scripts/apartment.gd")
const ROOT="res://assets/isidro/"
const KANTO={"store":Vector2(152,150),"hall":Vector2(345,150),"hardware":Vector2(551,150),"junk":Vector2(105,327),"home":Vector2(284,350),"court":Vector2(558,305)}
const ROOMS=["202","botika","municipio","kapehan","terminal","cinema","net","hospital","police","tower","church","cemetery","old","bank","subdi","mansion","pier","warehouse","mall","motel","plant","drain","woods","village","busport","convent","island","depot","hotel90","orphan","garage90","center7","fair","jail90"]
const RIDES=["fair","ponies","dragon","trainride","dice","booths","illusions","show","tusok","tiangge"]
const STOPS=["Perya","Subibo • Ruweda","Vikings • Uod","Pugita • Tren","Color Game • Beto-Beto","Palaro","Ilusyon","Palabas","Tuhog-tuhog","Tiangge"]
const FLOORS=["mall","mall2","mall3","mall4"]
const SHOPS=[['BOTIKA','BULAKLAK','TINAPAY','BARBERO'],['BOUTIQUE','SAPATOS','BAG','SOMBRERO'],['TAHANAN','AKLAT','GADGETS','MUSIKA'],['PANCIT','INIHAW','KAPE','SORBETES']]
const FRAMES={"fair":20,"ponies":20,"dragon":20,"trainride":20,"dice":8,"booths":8,"illusions":8,"show":8,"tusok":8,"tiangge":8,"depot":20,"drain":8,"plant":8,"pier":8,"island":8,"busport":8,"bank":8,"center7":8}
var id:String
var backdrop:Sprite2D
var motion:Sprite2D
var age:=0.
var portals:Dictionary={}
var w

static func serves(key:String)->bool:
	return key in ROOMS or key in Home.HOMES or key in ["hub","apartment_map","court"]

func layer(asset:String,depth:int)->Sprite2D:
	var image:=Sprite2D.new()
	image.centered=false
	image.texture=load(ROOT+asset+".png")
	image.z_index=depth
	add_child(image)
	return image

func install(map,view:String):
	w=map
	id=view if view!="" else w.kind
	var art:String={"hub":"kanto","apartment_map":"paupahan"}.get(id,id)
	backdrop=layer(art,-32)
	if id in FRAMES:
		motion=layer(id+"_fx",-28)
		motion.hframes=4
		motion.vframes=ceili(FRAMES[id]/4.)
	else:set_process(false)
	if id in ["hub","apartment_map","court"]:
		street()
		return
	w.exits.exit=Vector2(344,338)
	w.place_names.exit="Lumabas"
	w.room_bounds=Rect2(60,117,568,231)
	if id in Home.HOMES:
		home()
		return
	if view=="":host(317,183)
	match id:
		"municipio":
			w.exits.merge(D.DEPARTMENTS)
			host(146,154)
			counter(104,159,148,46)
			w.service_area=Rect2(86,204,152,27)
			banks([205],178,148,46)
			banks([269,317],165,166,27)
		"hospital":
			w.unit=preload("res://scripts/hospital_unit.gd").new()
			w.add_child(w.unit)
			w.unit.setup(w)
			w.exits.doctor_office=D.DOCTOR_DOOR
			w.exits.triage_er=Vector2(110,132)
			host(172,145)
			counter(139,149,148,45)
			block(411,149,149,45)
			banks([253,309],207,139,27)
			block(60,192,76,22)
		"cinema":
			host(138,132)
			w.exits.ligaya_2f=Vector2(344,170)
			counter(89,134,148,44)
			block(424,134,188,44)
			for x in [86,250,432,604]:block(x-6,207,12,53)
		"botika":
			host(181,136)
			counter(146,138,399,46)
			banks([296],198,110,27)
			banks([236],100,69,93)
		"kapehan":
			host(307,121)
			w.service_area=Rect2(177,159,340,25)
			counter(122,125,446,34)
			banks([230,318],166,136,46)
		"church":
			w.exits.wing_church=Vector2(498,161)
			host(289,207)
			banks([197,239,281,323],169,166,26)
			block(265,115,158,39)
		"cemetery":
			w.exits.wing_cemetery=Vector2(573,207)
			host(225,186)
			w.room_bounds=Rect2(68,154,552,198)
			banks([296],168,154,63)
			banks([370],164,238,55)
		"police":
			w.exits.precinct=Vector2(548,149)
			host(155,168)
			counter(113,173,148,46)
			block(450,174,114,44)
			block(496,207,30,31)
			block(90,244,142,68)
			block(441,281,139,29)
		"tower":
			w.exits.wing_tower=Vector2(536,132)
			counter(267,148,156,37)
			banks([316],163,102,84)
			for x in [79,465]:block(x,206,24,17)
			host(309,147)
		"net","202","old":
			for x in [132,235,453,556]:
				for y in [151,221,290] if id=="net" else [193,278]:
					block(x-43,y-24,86,49 if id=="net" else 31)
			host(310,156)
		"warehouse":
			banks([218],154,135,82)
			block(95,266,125,36)
			block(501,268,45,36)
		"plant":
			for x in [159,519]:
				for y in [159,265]:block(x-59,y-14,118,37)
			banks([310],231,46,56)
		"mansion","motel","hotel90":
			banks([237],155,109,36)
			banks([275],157,87,29)
			if id!="motel":
				block(271,130,146,30)
				host(316,195)
		"orphan":
			for x in [114,229,459,575]:block(x-32,102,64,82)
			block(64,219,81,68)
		"jail90":
			block(66,155,163,41)
			block(347,112,284,99)
			block(81,252,138,64)
			block(466,277,141,29)
		"terminal","busport","garage90","depot":
			w.room_bounds=Rect2(42,181,604,167)
			if id=="garage90":
				w.room_bounds=Rect2(35,189,618,159)
				block(52,256,580,63)
			elif id=="terminal":
				banks([224],165,233,46)
				banks([283],166,154,30)
				banks([329],123,111,27)
				banks([270],265,43,32)
			elif id=="busport":
				banks([280,338],160,196,27)
				banks([332],275,10,81)
			else:
				banks([256],157,143,25)
				banks([307],191,44,40)
			host(315,203)
		"center7":
			banks([200,308],190,248,78)
			host(301,219)
		"subdi","village":
			w.room_bounds=Rect2(51,118,586,230)
			if id=="subdi":
				banks([162,338],159,172,114)
				for x in [0,360]:
					for y in [0,170]:
						block(x+68,y+148,68,35)
						block(x+201,y+148,52,35)
				banks([224],266,16,20)
			else:
				banks([158,326],158,132,66)
				banks([225],266,16,21)
				block(100,165,103,16)
				block(592,280,23,44)
		"woods":
			w.room_bounds=Rect2(81,136,526,212)
			block(80,136,92,86)
			block(364,136,225,83)
			host(312,171)
		"island":
			w.room_bounds=Rect2(48,141,592,207)
			banks([251],153,137,79)
			for x in [48,258,450,632]:block(x-12,159,24,72)
			host(361,227)
		"pier":
			w.room_bounds=Rect2(75,262,538,85)
			banks([348],174,204,28)
			for x in [111,237,447,576]:block(x-22,274,44,28)
			host(324,293)
		"bank":
			w.room_bounds=Rect2(47,196,594,152)
			banks([348],130,174,87)
			banks([240],153,58,41)
			host(313,214)
		"drain":
			w.room_bounds=Rect2(232,151,224,197)
			host(313,180)
		"mall","mall2","mall3","mall4":
			w.room_bounds=Rect2(43,170,602,178)
			portals.floors=Vector2(344,195)
			for j in 4:portals[id+"_"+str(j)]=Vector2([132,255,433,556][j],174)
			banks([266],151,152,26)
			banks([272],229,20,17)
			banks([196],82,19,18)
			if id=="mall":
				block(235,203,18,13)
				block(434,212,17,13)
			host_if_parent(301,228)
		"convent":
			portals.cloister=Vector2(344,158)
			w.room_bounds=Rect2(46,166,596,182)
			banks([261],140,117,28)
			block(274,195,16,12)
			block(392,176,16,13)
			block(477,218,17,13)
			block(216,241,18,16)
			host(318,209)
		"cloister":
			banks([227,280],166,157,27)
		_:
			if id.get_slice("_",0) in FLOORS:
				# The storefronts share a central checkout. Food stalls have a
				# continuous serving counter and two pairs of tables instead.
				if id.begins_with("mall4_"):
					block(51,145,585,50)
					for center in [140,233]:banks([308],center,74,82)
				else:
					block(266,145,156,44)
					if id=="mall_3":banks([228],160,28,36)
					else:banks([242],160,170,52)
					if id not in ["mall_3","mall2_0","mall3_0"]:banks([305],160,76,30)
			elif id in RIDES:
				w.room_bounds=Rect2(41,241 if id=="fair" else 276,606,108 if id=="fair" else 73)
				portals.rides=Vector2(344,278)
				host_if_parent(301,266)
			else:
				block(195,164,299,23)
				banks([265],137,89,27)
	for x in [115,225,295,412,475,580]:
		for y in [170,213,269,312]:
			w.walk_points.append(Vector2(x,y))

func host_if_parent(x,y):
	if id==w.kind:host(x, y)
func host(x,y):
	var p:=Vector2(x,y)
	w.npc_positions[w.kind]=p
	w.host_path.assign([p,p+Vector2(-9,0),p+Vector2(9,0)])
# Draw the front of the desk above the clerk and below an approaching player.
func counter(x:int,y:int,width:int,height:int):
	block(x,y,width,height)
	var front:=Sprite2D.new()
	front.texture=backdrop.texture
	front.centered=false
	front.position=Vector2(x,y)
	front.region_enabled=true
	front.region_rect=Rect2(x,y,width,height)
	front.z_index=y+height-1
	add_child(front)

func block(x,y,width,height):
	w.solids.append(Rect2(x,y,width,height))
func banks(rows,x,width,height):
	for y in rows:
		for center in [x,688-x]:
			block(center-width*.5,y-height,width,height)

func home():
	var plan=Home.new()
	plan.name="Tahanan"
	plan.room_id=id
	plan.mirrored=id in Home.MIRRORED
	plan.family=id in Home.FAMILY
	plan.fabric=Home.COLORS[id]
	plan.visible=false
	w.home_plan=plan
	w.add_child(plan)
	if plan.family:w.npc_positions[id]=Vector2(290,177)
	var inner=id in ["santos","maya_home","rivera","dizon","albularyo_home","lim","driver_home"]
	var bed_x=201 if inner else 125
	if not plan.family:w.rest_point(plan.point(Vector2(bed_x,219)))
	for x in [253,435]:
		block(x-10,90,20,108)
		block(x-10,292,20,58)
	for foot in [Rect2(bed_x-29,107,58,104),Rect2(92 if inner else 183,108,46,65),Rect2(456,102,140,48)]:
		w.solids.append(plan.footprint(foot))
	block(299,104,95,57)
	var table:Vector2=Home.TABLES[id]
	block(table.x-33,table.y-19,66,46)
	if table.x!=344:block(313,190,62,35)
	# Desks and lounge furniture vary independently of the bed orientation.
	for x in [165,523]:
		if absf(x-table.x)>65:block(x-52,250,104,59)
	var console_left=id in ["reyes","flores","lim","nico_home","albularyo_home"]
	block(264 if console_left else 377,277,44,46)
	if id in ["rivera","navarro","marin","driver_home"]:block(264,277,44,46)

func hoops(slab:Rect2):
	# The rims are painted into the court. Retain the live anchors for shots.
	for side in [-1,1]:
		var basket=w.BasketballCourt.new()
		var foot:=slab.get_center()+Vector2(side*slab.size.x*.48,2)
		basket.setup(w,w.BasketballCourt.Part.BASKET,slab,foot,int(foot.y))
		basket.visible=false
		basket.scale=Vector2(-side,1)*(.46 if id=="hub" else 1.)
		w.baskets.append(basket)
		block(foot.x-4,foot.y-4,8,6)

# Keep a straight northward walk on the dirt lane past the bench and poles.
func north_step(p:Vector2,dy:float)->Vector2:
	var x:int=w.Wild.gate_at(id,p.x,true)
	if x<0 or p.y>170:return p+Vector2(0,dy)
	# Bend through the gap between the east garden wall and the tree.
	if id=="hub" and x==450 and p.y>99:x=460
	var change:=Vector2(clampf(x-p.x,dy,-dy),dy).limit_length(-dy)
	return p+change

func street():
	if id=="court":
		hoops(Rect2(105,117,478,207))
		w.exits.exit=Vector2(344,350)
		w.place_names.exit="Lumabas"
		block(0,0,688,125)
		for x in [165,515]:w.add_night_light(Vector2(x,185),163,.83)
		return
	var hub:=id=="hub"
	layer("posts0" if hub else "posts1",405)
	w.asphalt_line=Curve2D.new()
	for x in range(0,697,8):
		w.asphalt_line.add_point(Vector2(x,round(195.+6.*exp(-pow((x-344.)/97.,2.)))))
	for x in ([32,238,457,653] if hub else [19,199,434,645]):
		w.add_night_light(Vector2(x+17 if x<344 else x-17,111),73,.79)
	for x in [31,218,448,651]:w.add_night_light(Vector2(x,198),72,.78)
	if hub:
		hoops(Rect2(468,275,186,83))
		w.exits=KANTO.duplicate()
		w.place_names={"store":"Tindahan ni Aling Nena","hall":"Barangay Hall","hardware":"Hardware","junk":"Junk Shop","home":"Paupahan","court":"Barangay Court"}
		for r in [Rect2(0,0,57,143),Rect2(62,62,116,80),Rect2(268,23,152,117),Rect2(486,63,124,79),Rect2(632,45,56,95),
				Rect2(74,259,99,60),Rect2(214,248,111,96),Rect2(188,129,30,14),Rect2(417,274,39,16),Rect2(380,270,15,58),
				Rect2(233,82,12,45),Rect2(467,80,13,37),Rect2(417,107,36,22),
				Rect2(171,288,44,20),Rect2(0,293,65,17),Rect2(218,366,73,18)]:
			w.solids.append(r)
	else:
		w.exits={"apartment":Vector2(340,147),"maya_home":Vector2(572,147),"albularyo_home":Vector2(103,147),"driver_home":Vector2(559,328),"nico_home":Vector2(161,350)}
		for key in w.exits:w.place_names[key]="Pumasok sa bahay"
		for r in [Rect2(17,38,122,100),Rect2(257,39,119,99),Rect2(490,38,119,100),Rect2(460,128,37,13),
				Rect2(80,249,116,96),Rect2(483,261,115,59),Rect2(370,287,38,16),Rect2(194,296,104,28),Rect2(0,291,75,23),
				Rect2(140,104,40,24),Rect2(224,58,14,41),Rect2(373,102,50,29),Rect2(395,67,13,61),
				Rect2(502,119,26,10),Rect2(359,350,66,34),Rect2(593,297,95,20),Rect2(476,363,104,21),Rect2(10,369,96,15)]:
			w.solids.append(r)
	# Leave an open approach to each visible dirt track between the houses.
	for r in [Rect2(0,0,193,63),Rect2(244,0,184,40),Rect2(474,0,214,64)]:
		w.solids.append(r)
	for x in [46,163,243,433,527,634]:
		for side in [-1,1]:w.walk_points.append(w.sidewalk(x,side,35))

func _process(dt):
	age+=dt
	var n:int=FRAMES[id]
	var duration:=11.85 if id=="depot" else (6.28 if id=="fair" else 3.14)
	var f:=int(age*n/duration)%n
	if motion.frame!=f:motion.frame=f

func near(game,p:Vector2):
	if id!=w.kind and game.nearby=="exit":
		game.nearby="local_return"
		w.place_names.local_return=game.life.t("Bumalik","Return")
		return
	for key in portals:
		if p.distance_to(portals[key])>32.:continue
		game.nearby="visit_"+key
		game.nearby_resident=null
		var label:String
		match key:
			"floors":label=game.life.t("Hagdan • Palapag","Stairs • Floors")
			"rides":label=game.life.t("Libutin ang perya","Explore the fair")
			"cloister":label=game.life.t("Pumasok sa kumbento","Enter the convent")
			_:label=SHOPS[FLOORS.find(id)][int(key.right(1))]
		w.place_names[game.nearby]=label
		return

func interact(game,action:String)->bool:
	if action=="local_return":
		travel(game,id.get_slice("_",0) if "_" in id else w.kind)
		return true
	if not action.begins_with("visit_"):return false
	var key:=action.trim_prefix("visit_")
	if key not in portals:return false
	if key in ["rides","floors"]:
		var fair:=key=="rides"
		var destinations:=RIDES if fair else FLOORS
		var v=game.mission.card("Perya ng Liwanag" if fair else "Liwasan Mall",690)
		for pair in range(0,destinations.size(),2):
			var row=HBoxContainer.new()
			v.add_child(row)
			for j in [pair,pair+1]:
				var b=game.button(row,STOPS[j] if fair else "%dF   ·   "%(j+1)+SHOPS[j][0].capitalize(),travel.bind(game,destinations[j]))
				b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
				b.disabled=id==destinations[j]
		game.button(v,game.life.t("Isara","Close"),game.close_modal)
	else:travel(game,key)
	return true

func travel(game,target:String):
	var base:String=w.kind
	if is_instance_valid(game.modal):game.close_modal()
	game.open_interior(base,Vector2(50,78),"" if target==base else target)
	if id in FLOORS and target in FLOORS:game.gesture.stairs(FLOORS.find(target)>FLOORS.find(id))
