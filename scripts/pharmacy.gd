extends Node2D
## The Bayan pharmacy uses the same tile scale and feet depth as the other shops.
const INK = "23343b"
const DARK = "163337"
const GREEN = "22635f"
const MINT = "87cabc"
const BONE = "eadfc4"
const BRASS = "d5a059"
const PAPER = "fff3d5"
const CASE_COLORS = ["5da59c","c6704c","6997b3","c79446","8c7eac","74a37c"]
const COUNTER = Rect2(176,178,336,35)
const SERVICE = Rect2(239,213,210,34)
const STAFF = Vector2(313,182)

enum Layer { WALL, COUNTERTOP, RACK }
var layer := Layer.WALL

static func furnish(room):
	var w = room.w
	# Keep the staff aisle behind the counter. Visitors stay on either side
	# of the main path, clear of the cashier and the exit.
	for above in [false,true]:
		var art = new()
		art.layer = Layer.COUNTERTOP if above else Layer.WALL
		art.name = "DispensingCounter" if above else "MedicineShelves"
		art.z_index = 211 if above else 138
		w.add_child(art)
	w.solids.append(Rect2(101,98,486,44))
	w.solids.append(COUNTER)
	for x in [101,510]:w.solids.append(Rect2(x,134,77,79))
	w.npc_positions.botika = STAFF
	for x in [148,197,249,282,408,438,486,538]:
		for y in [245,289]:
			if SERVICE.has_point(Vector2(x,y)):continue
			w.walk_points.append(Vector2(x,y))
	for x in [154,258,431,530]:
		w.walk_points.append(Vector2(x,266))
	# A low retail island and the customer seating leave the middle open.
	var rack = new()
	rack.layer = Layer.RACK
	rack.name = "FirstAidShelf"
	rack.z_index = 305
	w.add_child(rack)
	w.solids.append(Rect2(149,277,96,30))
	w.furnishing(w.INTERIOR,4,Vector2(472,300),Vector2(83,61),Vector2(64,17))
	w.furnishing(w.INTERIOR,7,Vector2(553,310),Vector2(43,59),Vector2(25,17))
	room.pot(Vector2(126,320),false)
	room.pot(Vector2(401,304),true)
	room.pot(Vector2(273,307),true)

func r(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))

func edge(x,y,w,h,c,outline=INK):
	r(x,y,w,h,outline)
	r(x+1,y+1,w-2,h-2,c)

func cross_mark(x,y,u,c):
	r(x-u,y-3*u,2*u,6*u,c)
	r(x-3*u,y-u,6*u,2*u,c)

func bevel(x,y,w,h,c,lit,shade):
	edge(x,y,w,h,c)
	r(x+1,y+1,w-2,1,lit)
	r(x+1,y+2,1,h-3,lit)
	r(x+w-3,y+2,2,h-3,shade)
	r(x+2,y+h-2,w-3,1,shade)

func signboard():
	# Enamel fascia, matching brass brackets and a lit green cross.
	for x in [295,389]:
		r(x,46,4,13,DARK)
		r(x+1,46,1,13,BRASS)
	r(276,59,139,32,"11212758")
	bevel(275,55,138,33,"875735","ddb277","543d33")
	edge(278,58,132,27,"144846")
	r(280,60,128,1,"528581")
	r(280,82,128,1,"123436")
	for x in [293,395]:
		cross_mark(x,72,2,"0e3639")
		cross_mark(x,71,2,"9bedd0")
		r(x-1,66,1,9,"e1f9cc")
		r(x-5,70,10,1,"e1f9cc")
	draw_string(ThemeDB.fallback_font,Vector2(303,76),tr("Botika").to_upper(),HORIZONTAL_ALIGNMENT_CENTER,82,13,Color(PAPER))

func packages(x,y,w,seed_id):
	# Mix boxes, small amber bottles and blister packs in facing groups.
	var px = x
	var group = seed_id
	while px+5<=x+w:
		var c = CASE_COLORS[posmod(group*5+seed_id*2,6)]
		var bottle = posmod(group,4)==1
		var width = 6 if bottle else 5+posmod(group*7,4)
		var h = 8+posmod(group*3,5)
		for unit in range(2+posmod(group,2)):
			if px+width>x+w:return
			var top = y-h
			if bottle:
				r(px+1,top+1,4,h-1,"593933")
				r(px,top+3,6,h-4,"603b2a")
				r(px+1,top+3,4,h-4,"a16033")
				r(px+1,top,4,2,PAPER)
				r(px+1,top+3,1,2,"ffc973")
				r(px,top+5,6,3,c)
				r(px+1,top+5,3,1,BONE)
			else:
				r(px,top,width,h,"9d9b87")
				r(px,top,width-1,h-1,BONE)
				r(px,top,width,1,PAPER)
				r(px,top+2,width-1,3,c)
				r(px+1,top+6,width-3,1,"768689")
				r(px+1,y-2,2,1,c)
			px+=width+1
		px+=2
		group+=1

func glass(x,y,w,h):
	r(x,y,w,h,"84c6c51c")
	r(x,y,w,3,"11213440")
	for offset in [6,w-22]:
		for i in range(mini(h,21)):
			r(x+offset+10-int(i*.5),y+i,3,1,"cef4f227")
			r(x+offset+15-int(i*.5),y+i,1,1,"ecfffa39")
	r(x+1,y+1,w-2,1,"b4e8db73")

func cabinet(x,y,w,k):
	r(x+3,y+5,w,61,"13222b65")
	bevel(x,y,w,60,"bda47d","f7d49c","8c674c")
	edge(x+3,y+4,w-6,41,"405557")
	for i in 3:
		var base=y+17+i*13
		packages(x+5,base,w-10,k*5+i)
		r(x+4,base,w-8,1,"e1c394")
		r(x+4,base+1,w-8,1,"3d4241")
	glass(x+4,y+5,w-8,39)
	var half=floori(w*.5)
	r(x+half-1,y+4,2,41,"5b5344")
	r(x+half,y+5,1,39,BONE)
	for dx in [4,half+1]:
		bevel(x+dx,y+46,half-4,11,"43827c","85bbb0","2c5b5a")
		r(x+dx+floori(half*.5)-6,y+50,8,3,DARK)
		r(x+dx+floori(half*.5)-6,y+50,8,1,BRASS)
	bevel(x-1,y-2,w+2,6,GREEN,MINT,DARK)

func backdrop():
	draw_set_transform(Vector2(0,-6))
	signboard()
	draw_set_transform(Vector2.ZERO)
	# Small wall cupboards beneath the windows, full-height shelving in between.
	for k in 5:
		cabinet(217+51*k,84,50,k)
	for x in [109,482]:
		bevel(x,95,97,43,"b39770","f3ce91","654b39")
		edge(x+3,98,91,22,"3c5656")
		for i in 2:packages(x+5,108+i*11,88,x+i)
		r(x+4,108,89,1,BONE)
		glass(x+4,99,89,20)
		for i in 3:
			bevel(x+3+31*i,121,29,14,GREEN,MINT,DARK)
			r(x+13+31*i,125,9,2,BRASS)
		bevel(x-1,92,99,6,"ac875b",BONE,"644a36")
	# Shaded work floor and step mat.
	r(103,144,481,34,"2540492c")
	r(263,156,162,19,"34585e9e")
	r(266,158,156,1,"81ada37d")
	for x in range(276,420,7):r(x,160,1,13,"102c3b3c")
	r(297,270,94,41,"1f333447")
	edge(298,268,92,41,"396865","385658")
	r(301,271,86,35,"65968a")
	r(302,272,84,33,"295657")
	for y in range(274,305,3):r(303,y,82,1,"d3e2bc14")
	cross_mark(344,288,3,"83ab94")
	for x in [313,363]:r(x,287,12,2,"b8b68a")

func register(x,y):
	r(x-15,y-1,35,4,"5b453956")
	bevel(x-14,y-8,29,10,"566368","a5aea4","37424b")
	r(x-10,y-4,21,3,INK)
	r(x-3,y-3,6,1,BRASS)
	r(x-7,y-15,8,8,INK)
	edge(x-16,y-26,26,17,"435561")
	edge(x-14,y-24,22,13,"1a4244")
	r(x-13,y-23,17,2,"609a97")
	for i in 3:r(x-11,y-20+i*2,6+i%2*4,1,"abe2bd")
	r(x+1,y-15,6,2,"f7cf75")
	r(x+10,y-16,8,10,INK)
	r(x+11,y-14,6,6,"8b958b")
	r(x+12,y-20,4,8,PAPER)
	r(x+13,y-18,2,3,"899994")

func parcel(x,y):
	r(x,y-16,15,16,"694737")
	r(x+1,y-15,13,14,"c18a53")
	r(x+1,y-12,10,11,"e7b975")
	r(x+1,y-15,13,2,"f1c883")
	r(x+5,y-17,6,2,"b18454")
	cross_mark(x+6,y-7,1,GREEN)

func counter():
	r(107,204,477,12,"18263061")
	r(112,214,467,5,"2930372c")
	for x in [107,513]:
		cabinet(x,151,68,2 if x<200 else 4)
		# Cash-side displays are kept low enough to see over.
		for i in 3:
			bevel(x+6+i*19,144-i%2*4,17,9,BONE,PAPER,"998b70")
			r(x+8+i*19,147-i%2*4,12,3,CASE_COLORS[i])
	# Glazed counter with three-tier trim.
	bevel(173,177,342,35,"926642","d2985d","624336")
	r(175,207,338,4,"4c4035")
	for i in 4:
		var x=178+i*67+(61 if i>=2 else 0)
		edge(x,186,65,21,"305657")
		packages(x+3,202,60,4+i)
		r(x+2,202,61,2,"b99165")
		glass(x+1,187,63,18)
		r(x+31,187,2,18,"53736e")
	bevel(311,182,66,29,GREEN,MINT,DARK)
	edge(314,186,60,21,"24514f","d4af6d")
	cross_mark(344,197,2,"18393b")
	cross_mark(344,196,2,"b0e5c8")
	for x in [321,356]:
		r(x,195,11,1,BRASS)
		r(x+2,198,7,1,"96afa0")
	bevel(170,169,348,16,"c8b48e",PAPER,"946c49")
	r(172,171,344,9,"e7d5b1")
	r(172,180,344,2,"fff2cd")
	r(174,184,340,2,"66413178")
	for x in range(197,510,53):
		r(x,171,1,9,"b8a483")
		r(x+1,171,1,9,"f5e6be")
	register(408,178)
	for x in [455,472]:parcel(x,178)
	# A clipboard with a pen, a refill tray, and boxes being packed.
	edge(341,169,24,10,"996a3f")
	r(343,170,19,8,PAPER)
	r(349,169,6,2,"607274")
	for j in 3:r(346,172+j*2,10-j,1,"b9b1a2")
	r(366,169,2,9,GREEN)
	r(366,169,2,2,BRASS)
	edge(250,171,29,7,"598880")
	packages(252,175,25,8)
	r(251,176,27,1,MINT)
	for i in 2:
		bevel(197+17*i,164,16,14,BONE,PAPER,"afa384")
		r(199+17*i,168,12,3,CASE_COLORS[2+i])
		r(200+17*i,173,6,1,GREEN)

func rack_front():
	r(152,298,96,12,"1e2a2c47")
	bevel(149,264,96,41,"a57b55","dfbc8c","6a4f3a")
	edge(152,268,90,32,"344c51")
	for k in 2:
		packages(155,282+15*k,84,14+k)
		r(153,282+15*k,88,2,"dcc4a0")
		for x in [162,193,222]:
			r(x,282+15*k,8,3,PAPER)
			r(x+2,283+15*k,4,1,INK)
	bevel(147,261,100,7,GREEN,MINT,DARK)
	for x in [155,212]:
		bevel(x,251,27,12,"c9bc9e",PAPER,"a8835e")
		r(x+2,255,23,4,"689995" if x==155 else "c68658")
	bevel(185,241,24,22,GREEN,MINT,DARK)
	cross_mark(197,252,2,PAPER)

func _draw():
	match layer:
		Layer.RACK:rack_front()
		Layer.COUNTERTOP:counter()
		Layer.WALL:backdrop()
