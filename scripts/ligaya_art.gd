extends "res://scripts/bayan_art.gd"
const Details=preload("res://scripts/kanto_details.gd")
const Reel=preload("res://scripts/ligaya_reel.gd")
const BRASS="c38b50"
const CREAM="ffe3a4"
const DARK_RED="471f34"
const COLORS=["bd6240","307574","326487","874576"]
const VELVET=["983b40","23606b","2a4374","673463"]
var number=0
var english=false

static func layer(w,part,depth,i=0):
	var obj=new()
	obj.kind=part
	obj.number=i
	obj.z_index=depth
	w.add_child(obj)
	return obj

static func furnish(builder):
	var w=builder.w
	var id=w.kind
	w.exits.exit=Vector2(344,338)
	w.place_names.exit="Lumabas"
	w.room_bounds=Rect2(86,149,516,196)
	w.box(Rect2(Vector2.ZERO,w.S),Color("08131e"),-32)
	var backdrop=layer(w,id,-8)
	var en=TranslationServer.get_locale().begins_with("en")
	backdrop.english=en
	if id=="cinema":
		w.exits.ligaya_2f=Vector2(344,154)
		w.solids.append(Rect2(85,98,211,85))
		w.solids.append(Rect2(392,98,212,85))
		w.solids.append(Rect2(295,103,98,52))
		w.npc_positions.cinema=Vector2(197,156)
		w.host_path.assign([Vector2(197,156),Vector2(214,156),Vector2(181,156)])
		Details.resident(w,490,155,4)
		layer(w,"counters",182).english=en
		for x in [132,254,432,554]:
			w.solids.append(Rect2(x-5,214,10,50))
			w.contact_shadow(Vector2(x,264),Vector2(11,3),.3)
		layer(w,"ropes",263)
		for x in [108,193,277,409,490,578]:
			w.walk_points.append(Vector2(x,286))
		for x in [102,586]:
			builder.pot(Vector2(x,316),true)
	elif id=="ligaya_2f":
		w.room_bounds=Rect2(86,168,516,177)
		w.place_names.exit="Downstairs to 1F" if en else "Bumaba sa 1F"
		for i in 4:w.exits[D.SCREENS[i]]=Vector2(177+125*i,171)
		Details.piece(w,"access",572,246,"REEL",38,8)
		w.exits.wing_cinema=Vector2(564,259)
		for x in [108,580]:
			builder.pot(Vector2(x,306),true)
	else:
		var i=D.SCREENS.find(id)
		backdrop.number=i
		w.place_names.exit="Return to hallway" if en else "Bumalik sa pasilyo"
		w.room_bounds=Rect2(86,166,516,179)
		var projection=Reel.new()
		projection.name="Projection"
		projection.position=Vector2(222,61)
		projection.number=i
		projection.z_index=-6
		w.add_child(projection)
		for y in [211,258,305]:
			var row=layer(w,"seats",y,i)
			row.position.y=y
			for x in [208,480]:
				w.solids.append(Rect2(x-96,y-15,192,17))
				w.contact_shadow(Vector2(x,y),Vector2(95,4),.35)
		w.box(Rect2(80,43,528,301),Color("05091e43"),454)
		w.box(Rect2(222,61,244,88),Color("c3fff510"),455)

func _draw():
	match kind:
		"cinema":lobby_floor()
		"counters":sales()
		"ropes":lanes()
		"ligaya_2f":upstairs()
		"seats":chairs()
		_:auditorium()

func dot(x,y):
	r(x-1,y-1,3,3,"d28a46")
	r(x,y-1,1,3,"ffe8a1")
	r(x-1,y,3,1,"ffe8a1")

func fan(x,y,clr):
	for d in [-1,1]:
		for j in 4:
			r(x+d*(j+1)*3-1,y+j*2,2,12-2*j,clr)
	r(x-1,y-4,3,16,clr)
	dot(x,y+10)

func base_room(up):
	frame(73,38,542,315,"45303b","0a1019")
	frame(77,41,534,307,"714538","a37950")
	r(81,45,526,299,"292638")
	var base=163 if up else 147
	for y in range(base,344,18):
		for x in range(82,604,18):
			var col="574049" if (x+y-base)%36==10 else "61454a"
			r(x,y,17,mini(17,344-y),col)
			r(x,y,17,1,"ffd79118")
			r(x,y,2,2,"b47e59")
	r(81,base,526,7,"100e2038")
	for x in [81,601]:
		r(x,base,5,344-base,"342335")
		r(x+1,base,1,344-base,BRASS)
	r(81,45,526,base-45,"412438")
	for j in range(82,607,8):
		r(j,50,2,base-51,"673543")
		r(j+2,50,1,base-51,"2d1a2d")
	for y in [45,50,base-6,base-2]:
		r(81,y,526,2,BRASS)
		r(81,y,526,1,"ffe6a670")
	for x in [85,595]:
		frame(x,49,9,base-48,"915742")
		r(x+3,50,1,base-50,GOLD)
	r(324,344,40,9,"714439")
	r(324,346,40,2,"c89763")

func carpet(x,y,width,h,color):
	r(x-3,y,width+6,h,"191425")
	r(x,y,width,h,color)
	for i in [2,5,width-6,width-3]:
		r(x+i,y,1,h,"e9b06a" if i==2 or i==width-3 else "ae634b")
	for j in range(y+10,y+h-4,19):
		for i in [6,width-7]:dot(x+i,j)

func marquee(x,y,width,caption,px):
	frame(x-4,y+4,width+8,22,"a2683e")
	frame(x,y,width,31,"da9552")
	frame(x+2,y+2,width-4,27,"281e2b")
	for i in range(x+6,x+width-3,8):
		dot(i,y+4)
		dot(i,y+26)
	title(caption,x+5,y+16+int(px*.34),width-10,px,CREAM)

func poster(x,y,i):
	frame(x-19,y,39,52,"e1ac66",DARK)
	frame(x-17,y+2,35,48,"0d182a")
	r(x-15,y+4,31,38,COLORS[i])
	for j in 6:r(x-15,y+4+j*6,31,6,Color("190f30",.42-j*.066))
	oval(x+4,y+16,7,7,"ffdc93")
	match i:
		0:
			for j in 4:
				r(x-15,y+24+4*j,31,3,"4a546b")
				r(x+j,y+24+4*j,5,1,"fac37c")
			r(x-8,y+21,2,15,"1f1e35")
			for j in 5:r(x-14+j,y+21-j,16-2*j,1,"f34d3c")
			r(x-10,y+26,6,12,"291f34")
		1:
			for d in [-1,1]:draw_line(Vector2(x,y+25),Vector2(x+12*d,y+41),Color(CREAM),2)
			frame(x-10,y+17,21,17,"233345")
			r(x-7,y+20,15,5,"80bead")
			dot(x-5,y+29)
			dot(x+5,y+29)
		2:
			r(x-15,y+34,31,8,"1c3652")
			for j in 4:r(x-10,y+14+5*j,7,5,"f5cc83" if j%2 else "af4944")
			r(x-11,y+10,9,4,DARK)
			r(x-9,y+11,5,2,CREAM)
			r(x+2,y+34,10,3,DARK)
		3:
			draw_arc(Vector2(x,y+22),13,0,TAU,24,Color(DARK),2)
			for j in 8:
				var a=Vector2.from_angle(j*PI*.25)
				draw_line(Vector2(x,y+22),Vector2(x,y+22)+a*13,Color(DARK))
				dot(x+roundi(a.x*13),y+22+roundi(a.y*13))
			r(x-2,y+22,4,18,DARK)
	for j in range(-11,11,4):r(x+j,y+45,2,1,GOLD)

func lobby_floor():
	base_room(false)
	carpet(300,149,88,196,"742737")
	for x in [99,392]:
		frame(x,55,197,91,"472333","8d5b42")
		frame(x+4,59,189,84,"2c2734","bb774b")
		for y in [61,89,122,135]:r(x+7,y,183,2,"986347")
	for i in 4:poster([129,262,421,558][i],83,i)
	for x in [195,489]:
		marquee(x-80,55,160,("TICKETS" if english else "TAKILYA") if x==195 else ("SNACKS  &  DRINKS" if english else "MERYENDA"),12)
		for dx in [-42,42]:lamp(x+dx,98)
		for radius in [32,27,21,15]:
			for offset in [-42,42]:oval(x+offset,105,radius,radius,"fcc37108")
		frame(x-29,90,58,42,"432836","775143")
		fan(x,94,BRASS)
	frame(298,65,92,88,"171828",BRASS)
	for j in 9:
		var y=94+7*j
		r(311-j,y,66+j*2,7,"865034")
		r(315-j,y,58+j*2,7,"742333" if j%2 else "8f3443")
		r(311-j,y,66+j*2,2,"d19858")
		r(315-j,y,58+j*2,1,"ed9778")
	for x in [301,382]:
		frame(x,97,6,62,"bb804b")
		r(x+2,99,1,58,"ffdd88")
		oval(x+3,142,5,5,BRASS)
		oval(x+2,141,3,3,CREAM)
	plaque("2F",319,75,50,"692534")
	marquee(281,40,126,"SINE LIGAYA",12)
	for y in [196,292]:
		fan(344,y,"b6724e")
	for x in [94,582]:
		for j in 6:
			r(x+4,197+17*j,7,7,"9e695943")
			r(x+6,199+17*j,3,3,"dda66b60")

func post(x,y):
	oval(x,y,6,2,"2a1927")
	r(x-4,y-3,9,3,"bb7345")
	r(x-2,y-24,5,22,"8b5636")
	r(x-1,y-24,2,21,"eabf70")
	oval(x,y-25,4,4,BRASS)
	dot(x-1,y-26)

func lanes():
	for x in [132,254,432,554]:
		post(x,216)
		for i in range(44):
			var shift=roundi(5*sin(PI*i/44.0))*(1 if x<344 else -1)
			r(x-2+shift,192+i,5,1,"40182c")
			r(x-1+shift,192+i,2,1,"b34652")
		post(x,263)

func sales():
	for x in [193,495]:
		frame(x-94,146,188,37,"754032",INK)
		r(x-93,148,186,4,"ffce84")
		for j in 18:
			r(x-89+10*j,155,8,22,"562936")
			r(x-89+10*j,155,2,22,"ad6b43")
		r(x-92,178,184,2,BRASS)
		plaque("SINE   •   01 – 04" if x<344 else ("SNACK BAR" if english else "PAGKAIN  •  INUMIN"),x-47,158,94,DARK_RED)
		for i in [-72,72]:fan(x+i,158,"bb7543")
	register(144,146)
	frame(225,111,48,35,"122333",BRASS)
	title("1   2   3   4",227,122,44,8,CREAM)
	for j in 4:
		for i in 6:r(230+i*7,126+j*4,4,3,"ba7755" if (j*7+i)%4==0 else MINT)
	for i in 3:
		frame(170+i*9,141,13,7,"ecc694")
		r(174+i*9,143,6,1,"af5350")
	frame(408,102,49,46,"386266",BRASS)
	frame(407,98,51,13,"aa3544")
	title("POPCORN",408,108,49,8,CREAM)
	for j in 8:
		for i in 12:
			var xx=411+i*3+posmod(i*j+3*j,3)
			var yy=143-3*j+posmod(i*7+j*3,4)+int(absf(xx-431)*.24)
			if yy>145:continue
			oval(xx,yy,2,2,["f0ae47","ffc455","e59838"][posmod(i+3*j,3)])
			r(xx-1,yy-1,2,2,"ffeca2")
	r(415,112,2,31,"fdf6e451")
	r(418,112,1,31,"fdf6e436")
	for x in [409,454]:r(x,111,2,35,"f7c071")
	for x in [514,532,550,568]:
		frame(x,119,13,29,"1e2534")
		r(x+2,122,9,16,["a44235","529580","c58d42","5191b1"][int((x-514)/18.0)])
		r(x+4,122,2,14,"fffcef45")
		r(x+5,139,4,3,BRASS)
		r(x+3,143,7,4,"f1daa5")
	for x in [462,475]:
		r(x,135,11,13,"e9d29c")
		for i in [1,5,9]:r(x+i,135,2,13,"c84144")
		for i in 8:r(x+posmod(i*5,10),132+i%3,3,4,"fcda86")
	frame(488,136,25,12,"77868b")
	for j in [138,142]:
		r(490,j,20,3,"cc7241")
		r(491,j,18,1,"fbc270")
		r(492,j+1,16,1,"8d3424")

func upstairs():
	base_room(true)
	carpet(301,212,86,133,"6f2237")
	r(83,167,522,84,"1a1724")
	r(86,169,516,79,"76243b")
	for y in [172,175,242,245]:r(87,y,514,1,"d99955")
	for j in 4:
		var x=156+125*j
		var paint=Color(COLORS[j])
		frame(x-55,52,110,110,"24172b",BRASS)
		r(x-53,54,106,106,paint.darkened(.52))
		for dx in [-46,0,46]:r(x+dx,55,2,103,"06081940")
		poster(x-31,94,j)
		frame(x-8,90,58,72,"412434",GOLD)
		frame(x-5,92,52,68,"0f1624",DARK)
		for xx in [x-3,x+21]:
			frame(xx,94,24,65,paint.darkened(.44))
			frame(xx+3,98,18,29,"172336",BRASS)
			r(xx+5,100,3,24,"426171")
			r(xx+3,151,18,4,BRASS)
		r(x+14,129,2,12,CREAM)
		r(x+25,129,2,12,CREAM)
		frame(x-49,54,98,33,"171526",BRASS)
		title(("CINEMA   " if english else "SINE   ")+"0"+str(j+1),x-48,68,96,12,CREAM)
		title(D.FILMS[j][int(english)].to_upper(),x-46,81,92,8,"fff1ca")
		for dx in [-45,45]:dot(x+dx,59)
		for dx in [-53,53]:r(x+dx,90,2,64,"ffc88773")
		for radius in [20,16,12,7]:oval(x+20,164,radius,radius,"ffcd680f")
		r(x-8,162,59,4,GOLD)
		for i in range(-2,3):
			var cx=x+21+i*4
			r(cx,180-abs(i)*3,3,3,CREAM)
		fan(x+21,205,"b16f48")
	for x in [157,530]:
		for j in range(6):r(x-32+12*j,283,6,1,"ecad745c")
		fan(x,273,BRASS)
	plaque("1F",320,303,48,"412234")

func auditorium():
	var tone=Color(VELVET[number])
	frame(75,40,538,313,"191724","07111b")
	frame(79,43,530,305,"101020","6f4942")
	r(82,163,524,181,"171523")
	for y in [178,224,271]:
		r(86,y,516,39,"21192c")
		r(86,y+37,516,2,"0f101d")
		for x in [96,585]:
			r(x,y+38,7,2,"c08955")
			oval(x+3,y+39,9,5,"e8943b13")
	for side in [-1,1]:
		var x=344+side*221
		for i in range(-3,4):
			r(x+i*11,49,6,111,tone.darkened(.68))
		frame(x-18,104,36,44,"160f1f","805342")
		title("0"+str(number+1),x-17,134,34,19,"ffcf88")
		for j in [4,8,13,23]:oval(x,78,j,j,"ffb45110")
		r(x-3,71,7,16,"d18353")
		r(x-1,71,3,16,CREAM)
		for dx in range(34):
			var end=157-posmod(dx,5)
			r(344+side*(126+dx),51,1,end-51,tone.darkened(.13+.115*posmod(dx,6)))
			r(344+side*(126+dx),end,1,2,BRASS)
		for dx in [132,138,144,150,156]:
			r(344+side*dx,111,2,6,BRASS)
	for j in range(12):
		var x=201+j*26
		oval(x,51,18,8,tone.darkened(.21))
	r(208,46,274,4,tone.lightened(.08))
	frame(217,56,254,98,"0a0c18","a99076")
	for k in range(7):
		r(221-k*8,154+k*3,246+k*16,3,Color("87bdc8",.24-.029*k))
	for i in range(8):
		r(129,171+i*5,430,5,Color("81aacf",.14-i*.016))
	carpet(311,175,66,169,tone.darkened(.48))
	for x in [310,375]:
		for y in range(186,335,15):
			oval(x,y,5,4,"ffad4b1c")
			r(x-1,y,4,2,"ffdd93")
	r(324,344,40,9,"432535")
	r(325,347,38,1,BRASS)

func chairs():
	var tone=Color(VELVET[number])
	for side in [128,400]:
		for i in 6:
			var x=side+32*i
			frame(x-12,-21,25,22,"130f1c","0c0b13")
			frame(x-13,-27,27,21,tone.darkened(.18),"090d1c")
			r(x-10,-28,21,2,tone.lightened(.34))
			r(x-11,-25,23,11,tone)
			for j in [-8,-4,0,4,8]:
				r(x+j,-24,1,13,tone.darkened(.25))
			r(x-11,-11,23,2,tone.darkened(.54))
			r(x-11,-8,23,5,tone.darkened(.39))
			r(x-10,-8,21,1,tone.lightened(.17))
			for j in [-15,12]:
				frame(x+j,-15,5,12,"322332","0e101a")
				r(x+j+1,-15,3,2,BRASS)
			r(x-8,-1,17,2,"090b18")
