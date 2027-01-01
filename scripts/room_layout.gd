extends RefCounted
## 688 × 384 local coordinates. Only the feet of an object block movement.
const D=preload("res://scripts/district_data.gd")
const School=preload("res://scripts/school_interior.gd")
const Offices=preload("res://scripts/municipal_interior.gd")
const Avenue=preload("res://scripts/avenida_interior.gd")
const AVENIDA=["net","wing_net","terminal","wing_terminal","cinema","ligaya_2f","wing_cinema"]
var w
var id:String

static func serves(key:String)->bool:
	return key in ["store","hall"] or D.school_room(key) or D.hall(key) or key in Offices.KEYS or key in AVENIDA or key in D.SCREENS

func block(x,y,width,height):
	w.solids.append(Rect2(x,y,width,height))

func base(x,y,width,depth):
	block(x-width*.5,y-depth,width,depth+2)

func contact(x,y):
	var p:=Vector2(x,y)
	w.npc_positions[id]=p
	w.host_path.assign([p,p-Vector2(9,0),p+Vector2(9,0)])

func install(world):
	w=world
	id=w.kind
	w.exits.exit=Vector2(344,338)
	w.place_names.exit="Lumabas"
	w.room_bounds=Rect2(108,128,472,217)
	match id:
		"store":
			preload("res://scripts/nena_interior.gd").install(w)
			contact(258,180)
			base(162,148,106,22)
			base(454,148,100,23)
			base(545,149,65,24)
			base(375,138,16,12)
			base(134,245,50,65)
			base(243,222,139,36)
			base(486,223,168,32)
			base(230,303,117,45)
			base(466,300,127,23)
			base(133,302,23,16)
			base(562,302,21,17)
		"hall":
			preload("res://scripts/hall_interior.gd").install(w)
			contact(344,152)
			base(148,151,72,28)
			base(541,139,72,21)
			base(198,186,22,12)
			base(344,188,150,30)
			for x in [175,505]:base(x,238,95,27)
			base(493,304,96,28)
			base(174,305,111,38)
			for p in [Vector2(129,192),Vector2(559,307),Vector2(558,195)]:base(p.x,p.y,23,18)
		_:
			if D.hall(id) or D.school_room(id):school()
			elif id in Offices.KEYS:municipal()
			else:avenue()
	if id not in ["hall","store"]:
		for x in [118,185,244,302,384,449,492,557]:
			for y in [155,181,236,257,276,299]:
				w.walk_points.append(Vector2(x,y))

func school():
	School.present(w,id)
	if D.hall(id):
		var level:=int(id.right(1))
		w.room_bounds=Rect2(108,141,472,204)
		for n in range(1,6):w.exits[str(level*100+n)]=D.floor_door(n)
		if level<5:w.exits["floor"+str(level+1)]=Vector2(537,274)
		if level>1:w.exits["floor"+str(level-1)]=Vector2(151,274)
		for x in [151,537]:base(x,261,67,55)
		for x in [205,483]:base(x,230,22,15)
		for x in [265,423]:base(x,232,78,33)
		for x in [225,464]:base(x,312,93,26)
		for x in [142,546]:base(x,313,22,15)
		return
	contact(332,168)
	var k:=int(id)
	if k in [202,203,204,302]:
		# Four distinct seats per row, with a full central aisle.
		for x in ([163,246,442,525] if k!=302 else [159,243,445,529]):
			for y in [210,299 if k==302 else 298]:
				base(x,y,77 if k==302 else 71,39)
				base(x,y+(17 if k==302 else 15),33,23)
		if k==302:
			for x in [201,487]:base(x,144,148,21)
		else:
			block(157,123,137,24)
			if k==202:base(490,148,101,25)
		return
	if k==305:
		for x in [208,481]:
			for y in [160,233,306]:base(x,y,157,23)
		for x in [119,569]:base(x,308,19,14)
		return
	# Back cabinets, display boards and shelving differ across subjects.
	for r in {
		101:[[155,139],[440,100]],102:[[151,138],[408,138]],103:[[440,100]],
		104:[[151,100],[409,138]],201:[[150,140],[402,140]],205:[[410,139]],
		301:[[158,130],[440,130]],304:[[161,110],[442,100]],401:[[151,105],[415,135]],
		403:[[148,108],[434,108]],404:[[170,104],[439,100]],405:[[167,105],[440,105]],
		501:[[150,120],[415,128]],502:[[150,120],[415,128]],503:[[150,120]],505:[[141,135],[420,125]]
	}.get(k,[]):block(r[0],122,r[1],28)
	if k==102:
		base(210,222,140,39)
		base(214,301,95,29)
		base(466,289,72,102)
		base(535,223,41,31)
		for x in [137,547]:base(x,304,23,16)
		return
	if k in [103,205,503]:
		base(208,212,120,29)
		base(209,272,116,39)
		for x in [174,241]:base(x,306,32,29)
	if k==103:
		base(481,221,140,39)
		base(476,304,120,31)
		base(562,304,21,14)
		return
	for x in [208,481]:
		if k in [103,205,503] and x==208:continue
		if k==504:base(x,222,68,35)
		elif k==303:
			for dx in [-42,42]:base(x+dx,211,48,32)
		elif k==405:base(x,223,122 if x>300 else 46,39)
		else:
			var top:=224 if k in [304,402] else (221 if k in [101,105,201] else 216)
			base(x,top,148,39)
			if k in [104,403] or (k in [201,205,503] and x>300):
				for dx in [-36,36]:base(x+dx,top+15,34,22)
			elif k in [404,501] and x<300:base(x,232,34,23)
		if k==101 or (k==405 and x<300):base(x,308 if k==405 else 301,95,30)
		elif k==402 and x>300:
			for seat in [437,483,529]:base(seat,302,33,23)
		else:
			base(x,304,148,42)
			if k in [105,201,205,303,304,401,403,404,501,503,504] or (k in [104,502,505] and x<300):
				for dx in [-36,36]:base(x+dx,316,35,23)

func municipal():
	var panels=Offices.setup_office(w,id)
	for p in panels:
		if p is Sprite2D:base(p.position.x,p.position.y,23,16)
	if id=="municipio":
		w.room_bounds=Rect2(51,128,585,220)
		w.exits.merge(D.DEPARTMENTS)
		w.service_area=Rect2(90,205,168,26)
		contact(146,154)
		for x in [178,510]:base(x,204,145,44)
		for x in [132,229,459,556]:
			for y in [268,317]:base(x,y,95,28)
		base(85,199,28,33)
		base(513,165,28,12)
		return
	var x:int=Offices.SIDES[Offices.KEYS.find(id)]
	contact(x,179)
	base(x,225,145,41)
	base(688-x,225,141,46)
	for side in [203,485]:
		base(side,148,107,23)
		var desk:bool=(id in ["civil","welfare"] and side==485) or (id=="engineering" and side==203)
		base(side,306,115 if desk else 96,36 if desk else 27)

func avenue():
	Avenue.configure(w,id)
	w.room_bounds=Rect2(51,121,585,226)
	match id:
		"terminal":
			w.room_bounds=Rect2(51,125,585,222)
			contact(344,135)
			w.exits.wing_terminal=Vector2(526,332)
			base(344,171,152,31)
			for x in [163,525]:base(x,207,222,90)

			for x in [114,211,477,574]:base(x,313,95,31)
			for x in [150,535]:base(x,250,130,13)
			for x in [272,417]:base(x,322,23,16)
		"net":
			w.exits.wing_net=Vector2(344,127)
			contact(166,270)
			for x in [95,182,269,419,506,593]:
				for y in [136,219]:
					base(x,y,85,40)
					base(x,y+22,34,26)
			base(177,322,237,47)
			base(603,315,23,16)
			base(477,315,117,33)
			for x in [398,560]:base(x,317,24,18)
		"cinema":
			w.exits.ligaya_2f=Vector2(344,170)
			contact(157,143)
			for x in [167,520]:base(x,181,187,33)
			for x in [93,247,438,592]:base(x,286,11,68)
			for x in [80,261,429,606]:base(x,330,25,20)
			block(426,121,188,29)
		"ligaya_2f":
			w.room_bounds=Rect2(53,161,582,186)
			for i in 4:w.exits[D.SCREENS[i]]=Vector2(160+140*i,172)
			w.exits.wing_cinema=Vector2(531,261)
			base(580,316,69,82)
			for x in [136,237,446]:base(x,304,95,28)
			for x in [78,507]:base(x,305,20,14)
		"wing_terminal":
			contact(368,242)
			base(195,248,255,108)
			base(161,312,161,34)
			for x in [438,565]:base(x,203,115,35)
			base(504,303,172,44)
		"wing_net":
			contact(345,192)
			for x in [185,509]:
				base(x,201,208,96)
				base(x,301,193,44)
			base(185,315,33,18)
		"wing_cinema":
			contact(344,194)
			for x in [180,508]:
				base(x,214,168,52)
				base(x,303,178,39)
		_:
			w.room_bounds=Rect2(55,161,578,186)
			for x in [198,494]:
				for y in [210,259,308]:base(x,y+6,215,30)
