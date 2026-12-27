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

static func furnish(b):
	var w=b.w
	var a=new()
	a.site=b.id
	a.ward=D.patient(b.id)
	a.level=int(b.id.right(3).left(1)) if a.ward else D.HOSPITAL.find(b.id)+1
	a.accent=COLORS[a.level-1]
	a.z_index=-3
	w.add_child(a)
	var spot=Vector2(208,119)
	if a.ward:
		spot=Vector2(271,212)
		K.piece(w,"bed",203,207,"",109,36)
		G.put(w,"monitor",134,188,24,14)
		G.put(w,"end",150,268,36,19,"vase")
		G.put(w,"seat",207,278,24,13,a.accent)
		G.put(w,"rug",216,301,0,0,a.accent,.76,-2)
		G.put(w,"end",540,206,32,16,"vase")
		if int(b.id.right(1))%2==0:b.pot(Vector2(123,131),true)
		else:G.put(w,"rack",139,135,48,14,"",.69)
		G.put(w,"locker",530,149,74,17,a.accent,.9)
		K.piece(w,"desk",458,292,"office",109,26)
		G.put(w,"seat",456,312,24,12,a.accent)
		G.put(w,"pew",464,196,96,16,a.accent,.91)
		b.pot(Vector2(554,306),true)
		w.furnishing(w.INTERIOR,7,Vector2(403,139),Vector2(38,49),Vector2(24,16))
		w.solids.append(Rect2(292,106,12,103))
	else:
		K.piece(w,"lift",D.LIFT_DOOR.x,D.LIFT_DOOR.y,str(a.level)+"F",77,11)
		if a.level==1:
			K.piece(w,"counter",211,141,"RECEPTION",147,21)
			w.furnishing(w.INTERIOR,7,Vector2(554,230),Vector2(38,49),Vector2(24,16))
			b.pot(Vector2(124,150))
		else:
			spot=Vector2(195,239)
			for i in 4:
				var key="patient"+str(a.level*100+i+1)
				w.exits[key]=D.ward_door(key)
			K.piece(w,"counter",195,264,"NURSE",139,21)
			w.furnishing(w.INTERIOR,7,Vector2(553,231),Vector2(38,49),Vector2(24,16))
		if a.level==1:
			G.put(w,"rack",410,143,51,15,"",.71)
			G.put(w,"end",127,250,30,13,"vase")
		for x in ([207,458] if a.level==1 else [458]):
			for y in [224,289]:
				w.furnishing(w.INTERIOR,4,Vector2(x,y),Vector2(105,66),Vector2(88,20))
		for x in [125,560]:b.pot(Vector2(x,319),true)
		for x in [122,280,403,548]:
			for y in [180,252,320]:w.walk_points.append(Vector2(x,y))
	w.npc_positions[b.id]=spot
	w.host_path.assign([spot,spot+Vector2(11,0),spot-Vector2(9,0)])
	G.put(w,"mat",344,332,0,0,a.accent,.74,-2)

func r(x,y,width,height,c):
	draw_rect(Rect2(x,y,width,height),Color(c))
func board(x,y,width,s):
	r(x-1,y-1,width+2,18,"192e39")
	r(x,y,width,15,accent)
	r(x,y,width,1,"aad9c8")
	draw_string(ThemeDB.fallback_font,Vector2(x,y+11),s,HORIZONTAL_ALIGNMENT_CENTER,width,9,Color("fff7da"))
func door(x,n):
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
	board(x-18,47,36,str(n))
	r(x+34,76,6,11,"35414a")
	r(x+35,78,4,4,"9af6cc")
func _draw():
	r(100,99,488,246,"d1ece331")
	for x in [310,376]:
		r(x,111,2,221,accent+"a7")
		r(x+2,111,1,221,"fff9e485")
	if ward:
		board(270,62,148,"SAN ISIDRO    /    "+site.right(3))
		r(110,115,174,113,accent+"25")
		r(113,221,170,1,accent)
		r(399,247,138,77,accent+"27")
		# Oxygen outlets and reading light above the bed.
		r(157,102,82,6,"3c5960")
		r(159,103,78,3,"fff5c3")
		for j in 5:r(153-j*3,108+j*8,90+j*6,8,"ffef9a12")
		for j in 3:
			r(168+j*19,134,11,10,"435c63")
			r(169+j*19,135,9,8,"e7e3cc")
			r(172+j*19,137,4,4,["539d86","bd6756","e8ba58"][j])
		r(115,123,160,4,accent)
		for i in 4:
			r(162+i*23,115,15,9,"f6f2db")
			r(166+i*23,117,6,4,"748f94")
		# Keepsakes on the wall by the visitor's bench.
		var room=int(site.right(1))
		for j in range(1+room%3):
			var x=424+j*19
			r(x,110+j%2*3,16,19,"364450")
			r(x+2,112+j%2*3,12,15,"f4e7bd")
			r(x+3,113+j%2*3,10,8,COLORS[(j+room)%4])
			r(x+6,114+j%2*3,4,4,"e2b087")
			r(x+4,119+j%2*3,8,3,"b9d3c3")
			r(x+4,124+j%2*3,7,1,"836859")
		# Ceiling rail with folded privacy curtain along the side of the bed.
		r(295,80,4,129,"1f404a")
		for i in 11:
			var y=84+i*10
			r(289,y,16,14,"324855")
			r(290,y,13,11,accent)
			r(291,y,3,10,"9acbbd")
			r(295,y,2,11,"679d99")
			r(300,y,2,11,"315459")
		r(295,199,6,11,"193c4a")
		r(287,209,20,3,"3144506a")
		return
	if level==1:
		board(271,59,111,"SAN ISIDRO    /    1F")
		for x in [147,386]:
			r(x,54,54,38,"223645")
			r(x+2,56,50,34,"94bec3")
			for j in 6:r(x+3,57+j*5,48,3,"456774")
			r(x+25,56,3,34,"b9c9b9")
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
