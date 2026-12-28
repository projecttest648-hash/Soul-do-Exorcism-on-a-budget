extends Node2D
## Art, footprints and local doors share the same 688 x 384 coordinate system.
## A visit to a shop inherits its parent case, district and return point.
const D=preload("res://scripts/district_data.gd")
const Home=preload("res://scripts/apartment.gd")
const ROOT="res://assets/isidro/"
const ROOMS=["202","botika","municipio","kapehan","terminal","cinema","net","hospital","police","tower","church","cemetery","old","bank","subdi","mansion","pier","warehouse","mall","motel","plant","drain","woods","village","busport","convent","island","depot","hotel90","orphan","garage90","center7","fair","jail90"]
const RIDES=["fair","ponies","dragon","trainride","dice","booths","illusions","show","tusok","tiangge"]
const STOPS=["Perya","Subibo • Ruweda","Vikings • Uod","Pugita • Tren","Color Game • Beto-Beto","Palaro","Ilusyon","Palabas","Tuhog-tuhog","Tiangge"]
const FLOORS=["mall","mall2","mall3","mall4"]
const SHOPS=[['BOTIKA','BULAKLAK','TINAPAY','BARBERO'],['BOUTIQUE','SAPATOS','BAG','SOMBRERO'],['TAHANAN','AKLAT','GADGETS','MUSIKA'],['PANCIT','INIHAW','KAPE','SORBETES']]
const FRAMES={"fair":20,"ponies":20,"dragon":20,"trainride":20,"dice":8,"booths":8,"illusions":8,"show":8,"tusok":8,"tiangge":8,"depot":20,"drain":8,"plant":8,"pier":8,"island":8,"busport":8,"bank":8,"center7":8}
var id:String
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
	layer(art,-32)
	if id in FRAMES:
		motion=layer(id+"_fx",-28)
		motion.hframes=4
		motion.vframes=ceili(FRAMES[id]/4.)
	else:set_process(false)
	if id in ["hub","apartment_map","court"]:
		street()
		return
	w.exits.exit=Vector2(344,338)
	w.room_bounds=Rect2(60,117,568,231)
	if id in Home.HOMES:
		home()
		return
	if view=="":host(317,183)
	match id:
		"municipio":
			w.exits.merge(D.DEPARTMENTS)
			host(156,174)
			w.service_area=Rect2(86,204,152,27)
			banks([189,265,314],164,181,15)
		"hospital":
			w.unit=preload("res://scripts/hospital_unit.gd").new()
			w.add_child(w.unit)
			w.unit.setup(w)
			w.exits.doctor_office=D.DOCTOR_DOOR
			w.exits.triage_er=Vector2(110,132)
			host(186,158)
			banks([189,248,301],212,147,14)
			block(60,192,76,22)
		"cinema":
			host(148,147)
			w.exits.ligaya_2f=Vector2(344,170)
			banks([169],129,155,16)
		"botika":
			host(185,153)
			block(145,167,398,16)
			banks([285],202,105,20)
		"kapehan":
			host(305,133)
			w.service_area=Rect2(177,162,340,31)
			block(156,145,370,17)
			banks([229,319],172,134,31)
		"church":
			w.exits.wing_church=Vector2(498,161)
			host(289,207)
			banks([190,231,272,313],170,161,17)
			block(268,119,151,19)
		"cemetery":
			w.exits.wing_cemetery=Vector2(573,207)
			host(225,186)
			w.room_bounds=Rect2(68,154,552,198)
			banks([274],165,146,69)
		"police":
			w.exits.precinct=Vector2(548,149)
			host(154,187)
			banks([199,292],183,138,23)
		"tower":
			w.exits.wing_tower=Vector2(536,132)
			block(276,149,136,20)
			banks([271],158,67,29)
			host(309,147)
		"net","202","old":
			for x in [133,233,455,555]:
				for y in [147,226,305] if id=="net" else [195,273]:
					block(x-38,y-16,76,26)
			host(310,156)
		"warehouse","plant","mansion","motel","hotel90","orphan","jail90":
			banks([193,278],157,122,29)
			if id in ["hotel90","mansion"]:block(286,130,116,22)
			if id=="jail90":block(351,115,259,87)
		"terminal","busport","garage90","depot":
			w.room_bounds=Rect2(42,174,604,174)
			if id=="garage90":
				w.room_bounds=Rect2(35,180,618,168)
				banks([291],171,239,43)
			elif id!="depot":banks([253,310],155,191,16)
			host(315,203)
		"center7":
			banks([176,283],179,211,34)
			host(301,219)
		"subdi","village","woods","island":
			w.room_bounds=Rect2(51,140,586,208)
			banks([164,292],126,149,63)
		"pier":
			w.room_bounds=Rect2(75,246,538,101)
			banks([275],172,182,35)
			host(299,274)
		"bank","drain":
			w.room_bounds=Rect2(262,88,164,260)
			host(313,180)
		"mall","mall2","mall3","mall4":
			w.room_bounds=Rect2(43,170,602,178)
			portals.floors=Vector2(344,195)
			for j in 4:portals[id+"_"+str(j)]=Vector2([132,255,433,556][j],174)
			banks([265],151,152,22)
			host_if_parent(301,228)
		"convent":
			portals.cloister=Vector2(344,158)
			banks([249],155,138,18)
			host(292,189)
		"cloister":
			banks([227,280],166,157,27)
		_:
			if id in RIDES:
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
	if plan.family:w.npc_positions[id]=Vector2(301,177)
	else:w.rest_point(plan.point(Vector2(171,190)))
	for x in [253,435]:
		block(x-10,90,20,108)
		block(x-10,279,20,70)
	block(287,105,117,49)
	block(309,198,70,23)
	for foot in [Rect2(91,123,64,88),Rect2(184,108,45,65),Rect2(100,271,109,38),Rect2(458,106,139,45),Rect2(465,246,122,47),Rect2(375,288,48,35)]:
		w.solids.append(plan.footprint(foot))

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

func street():
	if id=="court":
		hoops(Rect2(105,117,478,207))
		w.exits.exit=Vector2(344,350)
		block(0,0,688,125)
		for x in [165,515]:w.add_night_light(Vector2(x,185),163,.83)
		return
	var hub:=id=="hub"
	layer("posts0" if hub else "posts1",405)
	w.asphalt_line=Curve2D.new()
	for x in range(0,697,8):
		w.asphalt_line.add_point(Vector2(x,round(196.-2.*sin(x/74.)+1.55*sin(x/43.))))
	for y in [161,237]:
		for x in [53,219,471,655]:w.add_night_light(Vector2(x,y),73,.79)
	if hub:
		hoops(Rect2(468,275,186,83))
		w.exits={"store":Vector2(152,150),"hall":Vector2(345,150),"hardware":Vector2(551,150),"junk":Vector2(105,327),"home":Vector2(284,350),"court":Vector2(558,305)}
		w.place_names={"store":"Tindahan ni Aling Nena","hall":"Barangay Hall","hardware":"Hardware","junk":"Junk Shop","home":"Paupahan","court":"Barangay Court"}
		for x in [121,344,548]:block(x-58,62,116,78)
		block(74,263,96,52)
		block(217,264,102,77)
	else:
		w.exits={"apartment":Vector2(340,147),"maya_home":Vector2(572,147),"albularyo_home":Vector2(103,147),"driver_home":Vector2(559,328),"nico_home":Vector2(161,350)}
		for key in w.exits:w.place_names[key]="Pumasok sa bahay"
		for x in [80,317,548]:block(x-56,49,112,84)
		block(82,260,109,81)
		block(488,266,101,53)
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
