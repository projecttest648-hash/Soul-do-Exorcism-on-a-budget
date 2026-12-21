extends RefCounted
## Sized in map pixels. Keep the central passage through x=344 clear for
## quest markers, entrances and scripted encounters.
const Art=preload("res://scripts/bayan_art.gd")
const G=preload("res://scripts/gamit.gd")
const D=preload("res://scripts/district_data.gd")

func build(builder):
	var w=builder.w
	var id=builder.id
	w.npc_positions[id]=Vector2(333,178)
	for x in [125,184,242,288,402,455,506,559]:
		for y in [163,185,247,273,296]:
			w.walk_points.append(Vector2(x,y))
	if not preload("res://scripts/ayos.gd").new().furnish(builder):
		push_warning("Missing interior plan for "+id)

# Additional fixtures for the hand-built maps. Keep all existing quest props,
# animated transport bays, and door coordinates in their original layers.
static func established(w):
	var site=w.kind
	if D.hall(site):
		var color=["486f65","805445","446785","796342","62516e"][int(site.right(1))-1]
		for x in [265,423]:
			G.put(w,"locker",x,232,76,14,color,.8)
		G.put(w,"mat",344,249,0,0,color,.79,-4)
	match site:
		"store":
			G.put(w,"showcase",232,304,103,22,"snacks",.94)
			G.put(w,"timbang",425,225,70,18,"",.82)
		"hardware":
			G.put(w,"locker",437,312,81,17,"5c6863",.87)
		"junk":
			G.put(w,"timbang",424,320,78,16,"",.92)
		"hall":
			G.put(w,"rack",463,143,63,15,"",.88)
		"hospital":
			for x in [134,551]:
				for y in [217,285]:G.put(w,"monitor",x,y,21,12,"",.91)
			for x in [114,393]:
				for y in [176,244]:
					w.box(Rect2(x,y,180,2),Color("60898591"),-4)
		"police":
			for x in [205,486]:G.put(w,"seat",x,234,22,10,"435665")
			Art.put(w,"flag",281,149,"",Vector2(16,8))
		"tower","wing_tower":
			for x in [207,488]:
				for y in [240,317]:G.put(w,"seat",x,y,22,10,"485760")
		"net":
			for x in [162,255,432,526]:
				for y in [129,210,283]:
					w.box(Rect2(x-37,y,74,44),Color("1836488d"),-9)
					w.box(Rect2(x-34,y+42,68,1),Color("64c0c289"),-8)
	if site in ["terminal","store","hardware","junk","police","hospital","tower","wing_tower","net"]:
		G.put(w,"mat",344,331,0,0,"2e5657" if site not in ["hardware","junk"] else "794c38",.75,-3)
	if site in ["hardware","junk"]:
		for x in [191,492]:
			G.put(w,"bumper",x,328,0,0,"",1.05,-4)
	var retail=site in ["store","hardware","junk"]
	if site=="hall" or retail:
		for x in [106,392]:
			w.box(Rect2(x,104,190,215),Color("58412f19"),-12)
			w.box(Rect2(x+1,104,188,2),Color("eed29a75"),-11)
		if site=="hall":
			w.box(Rect2(295,195,98,145),Color("27565288"),-12)
			for x in [298,387]:w.box(Rect2(x,195,2,145),Color("dcb776"),-11)
			Art.put(w,"flag",238,146,"",Vector2(19,10))
			Art.put(w,"mark",344,72,"",Vector2.ZERO,97)
		else:
			var badge={"store":"ALING NENA","hardware":"EDDIE","junk":"BOY"}
			Art.put(w,"plaque",344,70,badge[site])
	if site in ["hospital","police","terminal","tower","wing_tower","net"]:
		for x in [118,406]:
			for y in [174,247]:
				if site in ["terminal","net"]:continue
				w.box(Rect2(x,y,162,59),Color("31474724"),-13)
				w.box(Rect2(x+3,y+55,156,1),Color("dae8cc50"),-12)
		if site=="terminal":
			for x in [179,465]:
				w.box(Rect2(x-36,191,128,3),Color("f0b958"),-6)
				for j in range(0,130,12):w.box(Rect2(x-36+j,194,6,4),Color("392f32"),-6)
		if site=="net":
			for x in [109,578]:
				for y in [150,229,298]:
					w.box(Rect2(x,y,2,24),Color("408e97"),-5)
	if site in ["plaza","estates","works","harbor","hills","salina","silong","avenida","central","rosario","bridge"]:
		for at in D.DOORS[site].values():
			var x=at.x
			var y=at.y-12
			if site=="avenida" and x==344:continue
			# Front steps meet the original entrance, without changing interact distance.
			G.put(w,"mat",x,y+6,0,0,"554344" if site in ["estates","plaza","rosario"] else "315353",.36,int(y)+1)
			if site in ["estates","plaza","hills","silong","salina"]:
				for dx in [-57,57]:
					G.put(w,"rail",x+dx,y+2,0,0,"",.35)
					w.flowers(Vector2(x+dx,y+3))
	match site:
		"works":
			for x in [120,564]:
				G.put(w,"bumper",x,315,0,0,"",.78,4)
				G.put(w,"valve",x+(-43 if x<344 else 43),286,14,6,"",.51)
			w.frontage(Rect2(268,259,150,62))
			for x in [298,391]:
				G.put(w,"bumper",x,317,0,0,"",.34,4)
				w.furnishing(w.STREET_PROPS,15,Vector2(x,299),Vector2(49,38),Vector2(38,11))
		"salina","silong":
			w.frontage(Rect2(273,268,129,43))
			G.put(w,"pew",337,299,57,7,"426265" if site=="salina" else "753939",.54)
		"hills":
			for x in [254,434]:
				w.shrub(Vector2(x+22,311))
				w.flowers(Vector2(x-20,317))
				G.put(w,"pew",x,308,58,8,"795037",.56)
		"harbor":
			for x in [314,376]:G.put(w,"parola",x,320,6,4,"",.55)
		"plaza":
			w.frontage(Rect2(185,264,318,53))
			for x in [193,496]:G.put(w,"parola",x,302,7,5,"",.65)
	if site in D.ROUTE:
		# Benches and plantings scale down with the exterior actors. Keep
		# the turnouts, pedestrian lane and edge crossings unobstructed.
		if site in ["bayan","campus","rosario","plaza","avenida","central","estates"]:
			var x1=224 if site not in ["estates","avenida","central"] else 139
			for x in [x1,688-x1]:
				Art.put(w,"planter",x,352,"",Vector2(57,7))
		if site in ["palengke","hub","apartment_map","salina","silong"]:
			var points:Array[Vector2]=[Vector2(83,360),Vector2(126,355),Vector2(540,349),Vector2(591,351)]
			w.garden_details(points)
		if site in ["bridge","works","harbor","hills"]:
			for x in [46,639]:
				w.plant(4,Vector2(x,338),Vector2(42,33))
				w.plant(11,Vector2(x+6,335),Vector2(19,17))

static func grounds(w):
	match w.kind:
		"bank","pier","island":
			for x in [246,444]:
				w.furnishing(w.STREET_PROPS,5,Vector2(x,287),Vector2(48,47),Vector2(35,14))
				w.furnishing(w.STREET_PROPS,13,Vector2(x,322),Vector2(56,38),Vector2(41,15))
		"fair":
			for x in [135,549]:
				w.street_prop(4,Vector2(x,279),Vector2(58,60),Rect2(x-18,260,36,19))
				w.add_night_light(Vector2(x,254),72,.78)
		"busport","depot":
			for x in [172,516]:
				w.frontage(Rect2(x-67,254,134,66))
				G.put(w,"bumper",x,315,0,0,"",.83,5)
				if w.kind=="depot":
					w.furnishing(w.ORIGIN_PROPS,7,Vector2(x,175),Vector2(70,55),Vector2(52,14))
		"subdi","village","woods":
			for x in [150,532]:
				if w.kind!="woods":
					w.path([Vector2(x,189),Vector2(x,219),Vector2(344,219)],19,false)
					Art.put(w,"planter",x,311,"",Vector2(55,8))
				var points:Array[Vector2]=[Vector2(x-33,355),Vector2(x,364),Vector2(x+31,357)]
				w.plant_border(points)
				if w.kind=="woods":
					var trail_x=262 if x<344 else 426
					w.path([Vector2(trail_x,252),Vector2(344,237)],18,false)
					w.street_prop(7,Vector2(trail_x,265),Vector2(57,48),Rect2(trail_x-20,255,40,10))
					for y in [109,151,292]:w.shrub(Vector2(trail_x-13,y))
					w.add_night_light(Vector2(trail_x,252),48,.55)
		"drain":
			for x in [252,437]:
				Art.put(w,"pipe",x,96,"",Vector2.ZERO,5)
				w.add_night_light(Vector2(x,167),76,.54)
	var id=w.kind
	if id in ["pier","island"]:
		for x in [192,498]:
			if id=="island":
				w.object(w.HOMES,0 if x<344 else 6,Vector2(x,196),Vector2(149,115))
				w.block_house(Vector2(x,196),Vector2(116,65))
				for dx in [-64,64]:w.shrub(Vector2(x+dx,192))
			else:
				G.put(w,"pew",x,296,79,9,"54473f",.76)
	if id in ["busport","depot"]:
		w.frontage(Rect2(74,105,540,222))
		for y in [160,244]:
			w.box(Rect2(82,y,524,3),Color("645745"),-4)
			for x in range(85,608,16):w.box(Rect2(x,y,9,3),Color("d4ab60"),-3)
		for x in [110,580]:
			w.furnishing(w.STREET_PROPS,13,Vector2(x,314),Vector2(51,42),Vector2(38,11))
	if id=="fair":
		G.put(w,"banderitas",195,81,0,0,"",1.,233)
		G.put(w,"banderitas",467,81,0,0,"",1.,233)
		for x in [165,522]:
			w.path([Vector2(x,172),Vector2(x,225),Vector2(x,307)],27,false)
			for dx in [-63,63]:w.shrub(Vector2(x+dx,174))
	if id=="subdi" or id=="village":
		for x in [166,519]:
			for dx in [-54,54]:
				G.put(w,"rail",x+dx,191,57,6,"",.62)
				w.flowers(Vector2(x+dx,197))
	if id=="woods":
		for x in [124,210,475,555]:
			for y in [52,346]:
				w.tree(Vector2(x,y))
			for y in [139,202,296]:w.shrub(Vector2(x+11,y))
	if id=="drain":
		for x in [65,620]:
			for y in [124,237,332]:
				G.put(w,"valve",x,y,23,12)
		for x in [255,432]:
			for y in [120,229,330]:
				G.put(w,"bumper",x,y,0,0,"",.28,3)
				w.box(Rect2(x-5,y-66,10,50),Color("273137"),-5)
				for k in range(0,46,5):w.box(Rect2(x-4,y-65+k,8,2),Color("516064"),-4)
	if id in ["fair","depot","busport","island","pier","subdi","village","woods","bank"]:
		for x in [226,462] if id=="woods" else [289,399]:
			for y in [192,315]:
				G.put(w,"parola",x,y,9,6,"",.85)
				w.add_night_light(Vector2(x,y-41),73,.66)
