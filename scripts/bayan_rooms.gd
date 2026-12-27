extends RefCounted
const A=preload("res://scripts/bayan_art.gd")
const D=preload("res://scripts/district_data.gd")
const K=preload("res://scripts/kanto_details.gd")

static func furnish(b):
	match b.id:
		"municipio":lobby(b)
		"kapehan":coffee(b)
		_:department(b)

static func lobby(b):
	var w=b.w
	A.put(w,"lobby",0,0,"",Vector2.ZERO,-6)
	for k in D.DEPARTMENTS:w.exits[k]=D.DEPARTMENTS[k]
	A.put(w,"flag",63,150,"",Vector2(19,10))
	for x in [94,638]:b.pot(Vector2(x,153))
	# Public assistance island. The doorway to each office stays accessible
	# from the east-west gallery, even if the clerk is talking to someone.
	A.put(w,"desk",206,241,b.tr("Impormasyon").to_upper(),Vector2(132,30))
	w.npc_positions.municipio=Vector2(200,211)
	w.host_path.assign([Vector2(200,211),Vector2(220,211),Vector2(182,211)])
	w.service_area=Rect2(143,242,126,27)
	w.furnishing(w.INTERIOR,5,Vector2(80,238),Vector2(59,66),Vector2(31,19))
	w.furnishing(w.INTERIOR,5,Vector2(110,238),Vector2(59,66),Vector2(31,19))
	K.piece(w,"queue_no",80,204)
	for x in [435,523]:
		w.furnishing(w.ORIGIN_PROPS,5,Vector2(x+15,242),Vector2(81,65),Vector2(68,29))
	w.furnishing(w.INTERIOR,7,Vector2(617,242),Vector2(45,55),Vector2(26,17))
	for x in [112,209,479,576]:
		w.furnishing(w.INTERIOR,4,Vector2(x,312),Vector2(89,63),Vector2(71,20))
	for x in [52,266,422,636]:b.pot(Vector2(x,312),true)
	for x in [82,144,267,404,477,545,609]:
		for y in [191,274]:w.walk_points.append(Vector2(x,y))

static func coffee(b):
	var w=b.w
	A.put(w,"coffee",0,0,"",Vector2.ZERO,129)
	A.put(w,"counter",344,190,"",Vector2(351,28))
	w.box(Rect2(101,133,486,57),Color("33222940"),-8)
	for x in [136,552]:
		w.furnishing(w.INTERIOR,1 if x<200 else 8,Vector2(x,187),Vector2(88,74),Vector2(62,40))
	# Continuous counter closes the staff side. A legacy position behind it
	# fails free_at and uses the normal customer entrance instead.
	w.solids.append(Rect2(102,97,485,58))
	for x in [103,517]:w.solids.append(Rect2(x,151,68,40))
	w.solids.append(Rect2(167,152,354,14))
	w.npc_positions.kapehan=Vector2(316,166)
	w.host_path.assign([Vector2(316,166),Vector2(376,166),Vector2(348,166)])
	w.service_area=Rect2(237,191,215,33)
	for x in [172,516]:
		w.box(Rect2(x-52,219,104,100),Color("6d412d40"),-6)
		A.put(w,"booth",x,263,"",Vector2(87,39))
		for xx in [x, x+(-103 if x>344 else 103)]:
			w.furnishing(w.INTERIOR,0,Vector2(xx,323),Vector2(103,77),Vector2(84,39))
		b.pot(Vector2(x+(-53 if x<344 else 53),260))
		b.pot(Vector2(x+(57 if x<344 else -57),254),true)
	for x in [259,298,393,429]:
		for y in [236,271]:w.walk_points.append(Vector2(x,y))
	for x in [162,524]:w.walk_points.append(Vector2(x,214))
	w.object("decor-v3.png",2,Vector2(344,319),Vector2(61,52)).z_index=-6

static func department(b):
	var w=b.w
	var id=b.id
	var n=D.DEPARTMENTS.keys().find(id)
	var accent=["3b7167","22475b","8a5738","597352","356581","8a3540"][n]
	w.box(Rect2(302,98,84,247),Color(accent,.62),-9)
	for x in [306,380]:w.box(Rect2(x,99,2,245),Color("efca86"),-8)
	A.put(w,"mark",344,209,"",Vector2.ZERO,-4)
	b.prop("board",Vector2(344,89),b.tr(D.ROOMS[id][0]).to_upper())
	A.put(w,"flag",128,150,"",Vector2(15,10))
	var side=1 if n%2 else -1
	var office=344+side*141
	var public_x=344-side*141
	w.npc_positions[id]=Vector2(office,194)
	w.host_path.assign([Vector2(office,194),Vector2(office+22,194),Vector2(office-17,194)])
	w.service_area=Rect2(office-65,226,130,30)
	A.put(w,"desk",office,225,D.ROOMS[id][2].to_upper(),Vector2(133,30))
	for x in [193,259,431,497]:
		if id=="welfare":
			b.stuff(w.ORIGIN_PROPS,4 if x<300 else 7,x,142,75,67)
		elif id=="engineering":
			if x<300:b.stuff(w.INTERIOR,13,x,144,69,64)
			else:b.stuff(w.PROPS,5,x,140,79,56)
		elif id=="mayor":b.prop("shelf",Vector2(x,144),"",x,Vector2(44,18))
		elif id=="treasury":b.stuff(w.INTERIOR,5,x,142,74,71)
		else:A.put(w,"archive",x,145,"",Vector2(58,22))
	b.pot(Vector2(555,148),true)
	if id=="engineering":
		K.piece(w,"desk",public_x,222,"office",106,24)
	elif id=="welfare":
		b.stuff(w.INTERIOR,10,public_x-33,216,72,54)
		b.stuff(w.ORIGIN_PROPS,7,public_x+39,214,73,62)
	elif id=="mayor":
		b.stuff(w.INTERIOR,6,public_x,218,126,72)
		for x in [-46,47]:b.prop("seat",Vector2(public_x+x,239),"",0,Vector2(19,10))
	elif id=="civil":
		for x in [-37,37]:A.put(w,"archive",public_x+x,229,"",Vector2(59,20))
	else:
		b.stuff(w.ORIGIN_PROPS,5,public_x,228,91,74)
		b.stuff(w.INTERIOR,5,public_x+61,222,64,61)
	for x in [office,public_x]:
		w.furnishing(w.INTERIOR,4,Vector2(x,306),Vector2(91,60),Vector2(71,19))
	for x in [131,552]:b.pot(Vector2(x,310))
	for x in [145,236,286,402,455,537]:
		for y in [169,267]:w.walk_points.append(Vector2(x,y))
