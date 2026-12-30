extends RefCounted
## Furniture plans in the same pixel space as the actor's feet.
const G=preload("res://scripts/gamit.gd")
const A=preload("res://scripts/bayan_art.gd")
const K=preload("res://scripts/kanto_details.gd")
const D=preload("res://scripts/district_data.gd")
var w
var b
var id
func item(type,x,y,width=0,depth=0,style="",sz=1.):
	return G.put(w,type,x,y,width,depth,style,sz)
func fabric(type,x,y,tint):
	G.put(w,type,x,y,0,0,tint,1.,-5)
func prop(file,index,x,y,wide,high,base,deep):
	w.furnishing(file,index,Vector2(x,y),Vector2(wide,high),Vector2(base,deep))
func plant(x,y,flower=false):b.pot(Vector2(x,y),flower)
func signboard(type,x,y,title="",wide=0,deep=0):
	A.put(w,type,x,y,title,Vector2(wide,deep))
func desk(x,y):
	K.piece(w,"desk",x,y,"office",106,23)
	item("seat",x,y+21,24,12,"41616c")
func station(x,y):
	prop(w.ORIGIN_PROPS,5,x,y,86,67,66,29)
func sofa(x,y):
	item("pew",x,y,105,16,"35635f")
func sleep_zone(x,y,col):
	fabric("rug",x,y+19,col)
	prop(w.PROPS,0,x-23,y,77,95,57,64)
	item("end",x+39,y-14,40,16)
func briefing(x,y):
	item("reader",x,y,115,26)
	for dx in [-31,31]:item("seat",x+dx,y+20,24,11,"45655c")
func wall(file,x,y,width,high,index):
	w.object(file,index,Vector2(x,y),Vector2(width,high)).z_index=94
func furnish(builder):
	w=builder.w
	b=builder
	id=w.kind
	if id in ["hotel90","center7","orphan","garage90","jail90","convent"]:
		w.room({"convent":"albularyo_home","hotel90":"apartment","center7":"hardware","orphan":"nico_home","garage90":"hardware","jail90":"hall"}[id],true)
		b.prop("board",Vector2(344,90),b.tr(D.ROOMS[id][0]).to_upper())
		w.npc_positions[id]=Vector2(333,178)
		for x in [123,207,274,333,366,436,492,560]:
			for y in [177,199,253,270,326]:w.walk_points.append(Vector2(x,y))
		coast()
		return true
	if id in ["mansion","motel","warehouse","mall","plant","wing_cinema","wing_bank","wing_old","wing_net","wing_hospital","wing_terminal","floor4a","floor5a","floor3a","wing_police","old"]:
		annex()
		return true
	if D.school_room(id):
		school()
		return true
	return false
func coast():
	match id:
		"hotel90":
			fabric("runner",344,343,"763741")
			item("keybox",150,141,78,19)
			item("mirror",253,150,51,13)
			signboard("desk",206,220,"MARILAG",134,28)
			sofa(198,303)
			plant(278,305,true)
			A.put(w,"plaque",485,113,"404")
			sleep_zone(489,209,"3c5059")
			item("divider",483,244,180,13)
			station(458,310)
			prop(w.INTERIOR,2,552,312,62,66,42,20)
		"orphan":
			fabric("runner",344,342,"315e63")
			for x in [195,472]:
				sleep_zone(x,184,"9c4d3c" if x<300 else "3e6264")
				item("divider",x+10,213,174,13)
			for j in 2:b.desk(162+j*82,274,"class")
			item("rack",529,290,68,21)
			fabric("mat",435,313,"ad733e")
			b.prop("ball",Vector2(437,298),"",0,Vector2(54,13))
			plant(131,321)
			for x in [261,422]:wall(w.PROPS,x,92,48,37,5)
		"convent":
			fabric("runner",344,343,"7b343b")
			prop(w.ORIGIN_PROPS,0,344,144,121,84,97,23)
			for x in [262,426]:item("end",x,147,39,16,"vase")
			for x in [157,532]:item("console",x,153,84,22)
			for x in [207,481]:
				for y in [204,258,313]:item("pew",x,y,126,19,"804231",1.18)
			for x in [121,567]:plant(x,314,true)
		"center7":
			w.box(Rect2(100,98,488,248),Color("112537a0"),-16)
			for x in [200,488]:
				for dx in [-59,0,59]:signboard("server",x+dx,145,"",46,18)
				for y in [213,292]:
					for dx in [-43,43]:
						K.piece(w,"desk",x+dx,y,"game",80,21)
						item("seat",x+dx,y+22,23,12,"294862")
				w.box(Rect2(x-87,165,174,2),Color("72d9c5"),-6)
			for x in [298,390]:
				w.box(Rect2(x,100,2,242),Color("58a7bf"),-7)
		"garage90":
			w.box(Rect2(100,97,488,248),Color("182534a9"),-16)
			for x in [201,487]:
				for y in [172,267]:
					w.box(Rect2(x-82,y-42,164,49),Color("26343e"),-8)
					for side in [-82,80]:w.box(Rect2(x+side,y-43,2,50),Color("dfbf74"),-6)
					w.box(Rect2(x-82,y+7,164,2),Color("d3c5a0"),-6)
				prop(w.STREET_PROPS,3 if x==201 else 2,x,171,161 if x==201 else 106,107 if x==201 else 82,140 if x==201 else 88,34)
				for dx in [-36,36]:prop(w.STREET_PROPS,15,x+dx,267,73,59,59,25)
				item("bumper",x,315,139,8)
			for x in [125,565]:plant(x,326)
		"jail90":
			for x in [201,487]:
				item("cell",x,170,163,47)
				item("divider",x,189,180,14)
			signboard("desk",198,262,"TANOD",134,23)
			signboard("archive",543,267,"",55,17)
			b.desk(432,248,"radio")
			sofa(483,321)
			item("locker",198,332,96,17,"526070")
	for x in [224,464]:w.add_night_light(Vector2(x,172),101,.75)
func annex():
	match id:
		"mansion":
			fabric("runner",344,344,"672c38")
			item("console",194,151,87,22)
			item("mirror",434,154,50,16)
			b.prop("shelf",Vector2(531,154),"",2,Vector2(45,19))
			plant(268,152,true)
			for x in [203,489]:
				fabric("rug",x,261,"594142")
				sofa(x,202)
				item("end",x-67,253,36,14,"",.9)
				item("reader",x+15,255,98,23,"",.85)
			station(191,321)
			prop(w.INTERIOR,0,502,327,112,70,90,34)
		"motel":
			fabric("runner",344,344,"874339")
			prop(w.INTERIOR,5,150,142,61,60,40,19)
			item("keybox",235,143,79,15)
			signboard("desk",205,211,"CHECK-IN",135,26)
			sofa(197,295)
			item("end",276,295,37,15,"vase")
			sleep_zone(482,200,"415865")
			item("divider",484,236,184,13)
			prop(w.INTERIOR,2,431,311,65,76,51,21)
			station(535,310)
		"warehouse","plant","wing_terminal","floor4a":
			for x in [202,486]:
				item("bumper",x,328,0,0,"",1.1).z_index=-4
				workpad(x)
			if id=="warehouse":
				for x in [149,235,444,534]:
					prop(w.INTERIOR,10,x,151,87,67,69,24)
					prop(w.ORIGIN_PROPS,7,x,231,86,67,69,23)
				station(208,302)
				prop(w.INTERIOR,10,485,300,92,70,75,25)
			elif id=="plant":
				for x in [151,244,442,532]:
					prop(w.ORIGIN_PROPS,1,x,145,72,70,57,20)
					signboard("sewing",x,216,"",60,22)
					item("seat",x,238,22,12,"34635e")
				for x in [202,486]:
					prop(w.ORIGIN_PROPS,7,x,307,104,71,87,22)
			else:
				for x in [201,486]:
					if x==201 or id!="floor4a":
						prop(w.INTERIOR,13,x-46,145,72,70,55,20)
						prop(w.INTERIOR,12,x+37,146,95,66,76,22)
					if id=="wing_terminal" and x==201:item("pasada",x,224,107,26,"316068",.92)
					else:prop(w.ORIGIN_PROPS,2,x,221,111,73,90,26)
					if id=="wing_terminal":
						prop(w.INTERIOR,15,x-41,302,82,70,65,20)
						prop(w.ORIGIN_PROPS,3,x+44,302,65,56,50,22)
					elif x<344:desk(x,284)
					else:item("locker",x,303,95,18,"506974")
		"mall":
			fabric("runner",344,342,"803846")
			for x in [154,247]:prop(w.ORIGIN_PROPS,1,x,146,78,72,60,22)
			for x in [437,533]:item("mirror",x,155,51,16)
			signboard("sewing",156,216,"",59,23)
			b.desk(245,212,"fabric")
			for x in [437,533]:
				item("seat",x,203,29,14,"913e38",1.27)
				item("mat",x,216,0,0,"285354",.85).z_index=-6
			prop(w.INTERIOR,4,197,303,100,66,79,20)
			signboard("desk",487,300,"LIWASAN",134,26)
			plant(273,300,true)
		"wing_cinema","wing_net","floor5a":
			var cinema=id=="wing_cinema"
			for x in [202,486]:
				workpad(x)
				if x<344 or id!="floor5a":
					for u in [-57,0,57]:
						if cinema:signboard("archive",x+u,147,"",54,18)
						else:signboard("server",x+u,147,"",46,19)
				if cinema:item("projector",x,220,95,25)
				elif id=="floor5a" and x>344:item("press",x,210,96,25)
				else:desk(x,207)
				if x==202 and id!="floor5a":item("mix",x,301,93,23)
				elif id=="floor5a":briefing(x,286)
				else:desk(x,290)
		"wing_bank":
			item("locker",191,148,94,17,"53676b")
			item("rack",494,150,69,17)
			item("mix",192,222,93,22)
			desk(487,213)
			sofa(485,303)
			station(196,304)
		"wing_hospital":
			for x in [158,246,443,531]:
				signboard("dispensary",x,146,"",73,20)
			for x in [201,486]:
				signboard("desk",x,219,"Rx" if x<344 else "BOTIKA",133,26)
				prop(w.INTERIOR,4,x,303,94,60,72,18)
			prop(w.INTERIOR,7,561,303,36,52,23,16)
		"floor3a","wing_police":
			for x in [201,486]:
				workpad(x)
				if x<300 or id=="wing_police":
					for dx in [-57,0,57]:signboard("archive",x+dx,147,"",53,21)
				if x>300:item("locker",x,224,98,19,"4f626c")
				else:
					for dx in [-52,0,52]:prop(w.INTERIOR,5,x+dx,226,63,60,37,19)
			briefing(201,296)
			desk(486,296)
		"old","wing_old":
			w.box(Rect2(100,97,488,246),Color("17233f80"),-14)
			if id=="old":
				for x in [156,527]:
					prop(w.ORIGIN_PROPS,7,x,144,89,60,63,18)
					item("locker",x+signf(344-x)*65,145,53,15,"61564f",.6)
				signboard("chalk",344,128,"203")
				for i in 4:
					var x=[158,249,439,529][i]
					for y in [203,284]:
						if x==249 and y==203:continue
						item("lesson",x,y+(i%3)*4,54,22).modulate=Color("9f998e")
						item("seat",x+3-i*3,y+24,23,10,"664835")
			else:
				for x in [198,490]:
					signboard("bell",x,165,"",61,18)
					item("divider",x,191,184,13)
					prop(w.ORIGIN_PROPS,7,x,241,100,66,72,22)
				briefing(198,302)
				item("console",489,308,84,22)
func workpad(x):
	w.box(Rect2(x-90,110,180,212),Color("1e324646"),-14)
	for y in [113,318]:w.box(Rect2(x-86,y,172,2),Color("d4b77288"),-13)
func school():
	var lab=b.theme
	var shade=["516672","6f5042","4b6e64","82463c","595474"][int(id.left(1))-1]
	for x in [203,485]:workpad(x)
	for x in [111,575]:w.box(Rect2(x,105,2,220),Color(shade),-5)
	if id in ["202","203","204","301","old"]:
		A.put(w,"chalk",344,130,id,Vector2.ZERO,120)
	for x in [204,484]:
		var left=x<344
		var outer=x+(-45 if left else 45)
		var inner=x+(45 if left else -45)
		match lab:
			"class","history","lab","art","pc","music","stars","fabric","radio":
				if lab=="lab":
					prop(w.ORIGIN_PROPS,4,outer,143,69,65,51,19)
					prop(w.INTERIOR,8,inner,143,72,66,50,19)
				elif lab=="stars":
					b.prop("stars",Vector2(outer,147),"",0,Vector2(33,17))
					b.prop("shelf",Vector2(inner,147),"",0,Vector2(49,17))
				elif lab in ["pc","radio"]:
					signboard("server",outer,144,"",47,20)
					if id=="501":signboard("archive",inner,146,"",57,21)
					else:wall(w.PROPS,inner,140,72,52,5)
				elif lab=="fabric":
					prop(w.ORIGIN_PROPS,1,outer,148,76,68,51,22)
					prop(w.INTERIOR,2,inner,145,71,67,46,20)
				elif lab=="music" and left:item("trophy",x,146,100,17)
				elif lab=="art":
					station(x,149)
					plant(outer+(-18 if left else 18),147)
				else:
					if left:b.prop("shelf",Vector2(outer,145),"",2,Vector2(48,18))
					else:prop(w.INTERIOR,5,outer,147,66,65,42,17)
					wall(w.PROPS,inner,142,75,56,5)
				for y in [203,280]:
					if lab=="radio" or id=="501":
						if y==203 and left:item("mix" if lab=="radio" else "press",x,y,95,24)
						elif left or y==203:desk(x,y)
						else:briefing(x,y+8)
					elif lab=="stars" and y==280:briefing(x,288)
					elif lab=="fabric":
						signboard("sewing",x-40,y+4,"",60,22)
						item("seat",x-39,y+24,22,9,shade)
						b.desk(x+39,y,"fabric")
					elif lab in ["class","history"]:
						for dx in [-39,39]:
							item("lesson",x+dx,y,54,22)
							item("seat",x+dx,y+21,23,11,shade)
					else:
						if lab=="lab" and y==203:
							var bench=preload("res://scripts/clinical_art.gd").new()
							bench.kind="lab"
							bench.position=Vector2(x,y)
							bench.z_index=y
							w.add_child(bench)
							w.solids.append(Rect2(x-47,y-25,94,26))
							w.contact_shadow(bench.position,Vector2(54,5),.28)
						else:
							for dx in [-40,40]:b.desk(x+dx,y,lab)
			"clinic":
				if left:prop(w.ORIGIN_PROPS,4,outer,145,71,67,55,20)
				else:signboard("dispensary",outer,146,"",73,18)
				wall(w.PROPS,inner,134,75,54,5)
				K.piece(w,"bed",x,222,"",100,29)
				if left:
					item("monitor",130,213,23,13)
					prop(w.INTERIOR,4,x,300,98,61,70,20)
				else:
					item("screen",554,229,41,13)
					station(x,303)
			"office","archive":
				if left:
					for dx in [-54,0,54]:signboard("archive",x+dx,145,"",53,19)
				elif id in ["104","404"]:item("locker",x,150,97,22,shade)
				else:
					wall(w.PROPS,inner,132,73,51,5)
					prop(w.INTERIOR,5,outer,147,64,64,44,19)
				if left and id=="101":signboard("desk",x,222,b.tr("Tanggapan").to_upper(),136,28)
				elif lab=="archive":item("rack",x,222,71,20)
				elif id=="104":
					if left:briefing(x,209)
					else:item("reader",x,211,111,23)
				else:desk(x,209)
				if id in ["104","502"]:desk(x,285)
				elif id=="404":briefing(x,289)
				else:prop(w.INTERIOR,4,x,303,102,60,74,19)
			"books","lounge":
				if lab=="books":
					for dx in [-56,0,56]:b.prop("shelf",Vector2(x+dx,146),"",1,Vector2(46,17))
				elif left:item("console",x,152,84,22)
				else:item("rack",x,149,70,19)
				if (id=="205" and left) or lab=="lounge":
					fabric("rug",x,284,"59454a" if left else "335d57")
					sofa(x,206)
					item("reader",x,259,98,21,"",.84)
					for dx in [-33,33]:item("seat",x+dx,297,23,11,shade)
					plant(x-68,202,true)
				else:
					for y in [204,285]:
						if y==204 and left and id=="201":item("reader",x,y,112,23)
						else:briefing(x,y)
			"cafe","kitchen":
				prop(w.INTERIOR,1,inner,147,96,69,76,23)
				if left:prop(w.PROPS,3,outer,151,62,73,41,33)
				else:prop(w.INTERIOR,8,outer,150,80,68,57,21)
				if id=="105":
					if left:signboard("counter_small",x,222,"",136,29)
					else:signboard("booth",x,226,"",89,33)
				else:prop(w.INTERIOR,1,x,225,111,78,85,28)
				prop(w.INTERIOR,0,x,306,111,74,93,34)
			"plants":
				wall(w.PROPS,x,122,84,59,5)
				for y in [167,237,306]:item("garden",x,y,150,23,"flowers" if y==237 else "")
			"tools":
				prop(w.INTERIOR,13,outer,149,82,70,60,22)
				prop(w.ORIGIN_PROPS,2,inner,151,95,69,73,23)
				prop(w.INTERIOR,12,x,224,108,76,87,29)
				if left:item("locker",x,304,97,19,shade)
				else:
					prop(w.ORIGIN_PROPS,3,outer,304,61,57,44,21)
					prop(w.ORIGIN_PROPS,2,inner,304,90,70,67,21)
			"sport":
				if left:item("trophy",x,147,97,23)
				else:item("locker",x,150,96,17,shade)
				sofa(x,222)
				prop(w.ORIGIN_PROPS,6,outer,303,62,66,43,16)
				b.prop("ball",Vector2(inner,298),"",1,Vector2(54,15))
	if lab not in ["tools","sport","plants"]:
		plant(123,324,true)
		prop(w.INTERIOR,7,564,321,41,51,23,17)
