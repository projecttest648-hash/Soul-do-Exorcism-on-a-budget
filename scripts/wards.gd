extends Node2D
## San Isidro General. Coordinates are feet in the 688 x 384 room.
const D=preload("res://scripts/district_data.gd")
const K=preload("res://scripts/kanto_details.gd")
const G=preload("res://scripts/gamit.gd")
const COLORS=["287775","346f86","51765c","68587c"]
var site=""
var level=1
var accent=""
var ward=false
var isolated=false
const Props=preload("res://scripts/ward_props.gd")
const Bed=preload("res://scripts/bedside.gd")

static func furnish(b):
	var w=b.w
	var a=new()
	w.unit=preload("res://scripts/hospital_unit.gd").new()
	w.add_child(w.unit)
	w.unit.setup(w)
	if b.id in D.UNITS or D.restroom(b.id):
		a.free()
		return
	a.site=b.id
	a.ward=D.patient(b.id)
	a.isolated=a.ward and b.id.ends_with("4")
	a.level=int(b.id.right(3).left(1)) if a.ward else D.HOSPITAL.find(b.id)+1
	if b.id in ["triage_er","doctor_office"]:a.level=1
	a.accent="a44946" if b.id=="triage_er" else COLORS[a.level-1]
	a.z_index=-3
	w.add_child(a)
	var spot=Vector2(208,114)
	if a.ward:
		spot=Vector2(194,198)
		Bed.install(w,Vector2(206,201),a.accent,int(b.id.right(3)),a.isolated)
		w.unit.monitor=G.put(w,"monitor",140,189,22,12,"",.9)
		var num=int(b.id.right(3))
		var left=131+(num%3)*13
		G.put(w,"end",left,282,31,16,"bare",.86)
		G.put(w,"seat",left+54,286,22,12,a.accent,.92)
		w.unit.bedside(w,left,num)
		Props.put(w,"dispenser",563,156,22,14)
		if a.isolated:
			G.put(w,"locker",462,151,64,16,a.accent,.78)
			K.piece(w,"files",474,224,"PPE",104,20).scale=Vector2(.84,.89)
			G.put(w,"mat",470,283,0,0,a.accent,1.25,-2)
			G.put(w,"monitor",262,288,20,12,"",.8)
		else:
			G.put(w,"rug",209,295,0,0,a.accent,.75,-2)
			var row=int(b.id.right(1))
			var bench_y=[0,190,295,229][row]
			var desk_y=[0,285,193,302][row]
			G.put(w,"pew",456,bench_y,88,15,a.accent,.82)
			G.put(w,"end",525,bench_y,30,16,"bare",.82)
			w.unit.art(w,"vase",525,bench_y-18,0,0,num)
			K.piece(w,"desk",455,desk_y,"office",92,22).scale=Vector2(.85,.88)
			G.put(w,"seat",455,desk_y+18,22,12,a.accent,.9)
			Props.put(w,"orchid",556,desk_y,18,11,num)
			Props.put(w,"landscape",462,52,0,0,a.level+int(b.id.right(1)))
	elif b.id=="doctor_office":
		# Consultation desk at left, examination area at right.
		spot=Vector2(205,151)
		w.service_area=Rect2(153,177,132,39)
		K.piece(w,"counter",220,177,"DRA. FLORES",137,21)
		G.put(w,"seat",168,237,21,11,a.accent,.91)
		G.put(w,"seat",265,237,21,11,a.accent,.91)
		K.piece(w,"files",223,311,"RECORDS",108,18).scale=Vector2(.83,.81)
		Props.put(w,"certificate",222,53)
		Props.put(w,"lightbox",454,53)
		Props.put(w,"exam",459,181,84,24)
		G.put(w,"monitor",531,178,22,12,"",.91)
		G.put(w,"screen",456,228,44,10)
		G.put(w,"locker",503,307,72,18,a.accent,.89)
		G.put(w,"end",412,305,32,14,"vase",.86)
		Props.put(w,"orchid",124,150,18,11,2)
		Props.put(w,"dispenser",123,305,22,14)
	elif b.id=="triage_er":
		K.piece(w,"counter",211,141,"TRIAGE",139,21)
		Bed.install(w,Vector2(205,252),a.accent)
		Bed.install(w,Vector2(466,172),a.accent)
		for p in [Vector2(143,240),Vector2(407,163)]:G.put(w,"monitor",p.x,p.y,22,14,"",.9)
		G.put(w,"locker",491,281,71,18,a.accent,.83)
		K.resident(w,528,190,5,"nurse",Vector2.LEFT)
	else:
		K.piece(w,"lift",D.LIFT_DOOR.x,D.LIFT_DOOR.y,str(a.level)+"F",77,11)
		if a.level==1:
			K.piece(w,"counter",211,141,"RECEPTION",147,21).z_index=147
			w.exits.doctor_office=D.DOCTOR_DOOR
			Props.put(w,"orchid",124,150,18,11,2)
		else:
			spot=Vector2(195,237)
			for i in 4:
				var key="patient"+str(a.level*100+i+1)
				w.exits[key]=D.ward_door(key)
			K.piece(w,"counter",195,264,"NURSE",139,21)
		Props.put(w,"dispenser",559,166,22,14)
		if a.level==1:
			G.put(w,"end",127,250,30,13,"vase")
		for x in ([207,458] if a.level==1 else [458]):
			for y in [224,289]:
				w.furnishing(w.INTERIOR,4,Vector2(x,y),Vector2(89,57),Vector2(75,17))
		for x in [125,560]:Props.put(w,"orchid",x,317,18,11,a.level+x%2)
		for x in [122,280,403,542]:
			for y in [180,252,320]:w.walk_points.append(Vector2(x,y))
	w.npc_positions[b.id]=spot
	w.host_path.assign([spot] if a.ward or b.id=="doctor_office" else [spot,spot+Vector2(11,0),spot-Vector2(9,0)])
	G.put(w,"mat",344,332,0,0,a.accent,.74,-2)

func r(x,y,width,height,c):
	draw_rect(Rect2(x,y,width,height),Color(c))
func board(x,y,width,s):
	r(x-1,y-1,width+2,18,"192e39")
	r(x,y,width,15,accent)
	r(x,y,width,1,"aad9c8")
	draw_string(ThemeDB.fallback_font,Vector2(x,y+11),s,HORIZONTAL_ALIGNMENT_CENTER,width,9,Color("fff7da"))
func door(x,n):
	var office=n==0
	r(x-32,54,64,62,"1b3440")
	r(x-30,56,60,59,"abbdbc")
	r(x-27,59,54,55,"455964")
	r(x-25,60,50,53,"c5d5cd")
	r(x-25,95,50,13,accent)
	r(x-20,64,21,25,"2a414a")
	r(x-18,66,17,21,"679aa6")
	for i in 5:r(x-18,69+3*i,17,1,"a8cec5")
	r(x+11,83,4,11,"526776")
	r(x+6,86,10,2,"f9dca4")
	r(x-26,111,52,2,"7d9494")
	r(x-29,115,58,2,"192e3955")
	if office:
		board(x-31,47,62,"DOCTOR")
		r(x-17,72,13,4,"e6f7ea")
		r(x-13,68,5,12,"e6f7ea")
		r(x-19,114,38,3,"a1bdb7")
	else:board(x-18,47,36,str(n))
	r(x+34,76,6,11,"35414a")
	r(x+35,78,4,4,"9af6cc")

# One wall-mounted bedhead unit, clear of the patient and IV stand.
func bedhead():
	var ink="263d46"
	var metal="8fa7ab"
	var enamel="e2e5d9"
	r(155,90,104,20,"142b3559")
	r(153,87,104,20,ink)
	r(154,88,102,17,metal)
	r(155,89,100,14,enamel)
	r(155,89,100,1,"fff9e8")
	r(154,104,102,2,"546e75")
	for x in [155,253]:
		r(x,90,2,12,accent)
		r(x,92,2,1,"c2dbd9")
		r(x,100,2,1,"c2dbd9")
	# O₂ plate, flow control and translucent bottle.
	r(159,91,20,11,"305752")
	r(160,92,18,9,"387866")
	draw_string(ThemeDB.fallback_font,Vector2(161,99),"O",HORIZONTAL_ALIGNMENT_LEFT,7,8,Color.WHITE)
	draw_string(ThemeDB.fallback_font,Vector2(167,100),"2",HORIZONTAL_ALIGNMENT_LEFT,4,6,Color.WHITE)
	draw_circle(Vector2(174,96),4,Color(ink))
	draw_circle(Vector2(174,96),3,Color("d8c28b"))
	r(173,95,2,13,ink)
	r(174,96,1,12,"f2d296")
	r(169,107,10,3,ink)
	r(170,107,8,2,accent)
	r(170,110,8,10,ink)
	r(171,110,6,9,"cce0dc")
	r(171,115,6,4,"6cb1bc")
	r(172,111,1,7,"f2f8eb")
	for y in [112,114,116]:r(175,y,2,1,"528691")
	# Recessed reading lamp and a soft pool of light below the rail.
	r(181,91,47,12,ink)
	r(182,92,45,10,"62797a")
	r(184,94,41,7,"bdad7b")
	r(185,95,39,5,"ffe59e")
	r(186,97,37,3,"fffce0")
	for j in 12:
		r(183-j,107+j*3,43+2*j,3,Color(1.,.89,.55,.18*(1.-j/12.)))
	# Paired grounded sockets on a shared faceplate.
	r(230,91,21,11,"748890")
	r(231,92,19,9,"f9f6e8")
	r(240,92,1,9,"b1b8b5")
	for x in [233,243]:
		r(x,94,1,3,ink)
		r(x+4,94,1,3,ink)
		r(x+2,98,1,1,ink)

func _draw():
	r(100,99,488,246,"d1ece331")
	for x in [310,376]:
		r(x,111,2,221,accent+"a7")
		r(x+2,111,1,221,"fff9e485")
	if site=="doctor_office":
		board(272,60,144,"DRA. CELIA FLORES")
		for x in [134,391]:
			r(x,124,159,116,accent+"24")
			r(x,240,159,2,accent)
		return
	if site=="triage_er":
		board(278,60,132,"EMERGENCY   /   ER")
		for x in [121,382]:
			r(x,111 if x>300 else 191,160,72,"97443c23")
			r(x,182 if x>300 else 262,160,2,accent)
		return
	if ward:
		board(262,60,111,("ISOLATION" if isolated else "RECOVERY")+"   /   "+site.right(3))
		r(110,115,174,113,accent+"25")
		r(113,221,170,1,accent)
		r(399,247,138,77,accent+"27")
		bedhead()
		if isolated:
			board(421,262,98,"PPE")
			r(388,108,2,223,accent)
			for j in 10:r(391,112+j*22,4,12,"fff2c5")
		# The movable curtain and its track are part of the room unit.
		r(291,81,13,3,"476b77")
		return
	if level==1:
		board(271,59,111,"SAN ISIDRO    /    1F")
		door(D.DOCTOR_DOOR.x,0)
		r(147,54,54,38,"223645")
		r(149,56,50,34,"94bec3")
		for j in 6:r(150,57+j*5,48,3,"456774")
		r(172,56,3,34,"b9c9b9")
		r(336,83,16,5,"ffe9c7")
		r(342,78,5,15,"ffe9c7")
		for x in [137,388]:
			r(x,184,142,118,accent+"28")
			r(x,184,142,2,accent+"90")
	else:
		r(102,46,337,55,"445962")
		r(102,82,337,16,accent)
		for i in 4:door(148+83*i,level*100+i+1)
		r(112,125,313,1,accent+"aa")
		r(112,159,313,2,accent+"aa")
		r(390,184,140,118,accent+"28")
