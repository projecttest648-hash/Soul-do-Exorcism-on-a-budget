extends "res://scripts/school_interior.gd"
const Grip=preload("res://scripts/kumpas.gd")
const MOVIE=preload("res://scripts/ligaya_reel.gd")
const SHADE=preload("res://scripts/avenida_enamel.gdshader")
const BLUE="15283c"
const INK2="101527"
const CYAN="67e2de"
const PINK="fa95b6"
const WINE="792d41"
const THEMES=["a33e46","1e7475","3a558b","823f75"]
const PC_X=[95,182,269,419,506,593]
# -2 maintenance, -1 free, otherwise the identity of the person sitting.
const USERS=[14,-1,12,5,-1,17,-2,11,-1,23,8,-1]
var row_index:=-1
var shadow_frame:=0.
var strokes:=0.
var fallen:=false
var station_session:=-1
var terminal_sprite
var terminal_skin:Color
var terminal_shirt:Color
var surge_age:=-1.
var front:=false
var film
var mood
func _ready():
	if front or row_index>=0:return
	mood=ColorRect.new()
	mood.size=Vector2(688,384)
	mood.z_index=490
	mood.mouse_filter=Control.MOUSE_FILTER_IGNORE
	mood.color=Color("10164027")
	add_child(mood)
static func configure(w,id):
	var a=new()
	a.room_id=id
	a.z_index=-6
	a.key=D.SCREENS.find(id)
	a.seat="305860"
	a.seat_hi="518586"
	w.add_child(a)
	if a.key>=0:
		a.film=MOVIE.new()
		a.film.position=Vector2(222,55)
		a.film.number=a.key
		a.add_child(a.film)
	if id=="net":
		for j in 2:
			var row=new()
			row.room_id=id
			row.row_index=j
			row.z_index=157+j*83
			w.add_child(row)
	if id=="terminal":
		for x in [163,525]:
			var jeep=w.object(w.STREET_PROPS,3,Vector2(x,184),Vector2(182,118))
			var portal=Control.new()
			portal.name="WestPortal" if x==163 else "EastPortal"
			portal.z_index=-3
			portal.position=Vector2(72 if x==163 else 414,86)
			portal.size=Vector2(202,121)
			portal.mouse_filter=Control.MOUSE_FILTER_IGNORE
			portal.clip_contents=true
			w.add_child(portal)
			jeep.reparent(portal)
			jeep.z_index=0
			jeep.set_meta("depot",true)
			jeep.name="WestBay" if x==163 else "EastBay"
			if x>300:
				jeep.flip_h=true
				var color=ShaderMaterial.new()
				color.shader=SHADE
				jeep.material=color
				jeep.get_node("RunningGear").align_wheels()
	if id in ["net","terminal","cinema"]:
		var desk=new()
		desk.room_id=id
		desk.front=true
		desk.z_index={"net":322,"terminal":171,"cinema":181}[id]
		w.add_child(desk)
	return [a]

func _draw():
	if row_index>=0:
		rng.seed=211+row_index
		for i in 6:
			var slot=row_index*6+i
			station_pc(PC_X[i],136+row_index*83,slot+1,99 if station_session==slot else USERS[slot])
		return
	if front:
		rng.seed=1987
		cashier_desk()
		return
	rng.seed=9917+key
	mood.visible=night and key<0
	b(0,0,688,384,"0a1120")
	for y in range(0,384,16):
		for x in range(0,688,16):
			if x>44 and x<642 and y>27 and y<348:continue
			rhomb(x,y,4,"101c2a");rhomb(x,y,2,"0c1423")
	match room_id:
		"net":cyber()
		"wing_net":data_center()
		"terminal":pasada()
		"wing_terminal":garahe()
		"cinema":ligaya()
		"ligaya_2f":foyer()
		"wing_cinema":projectors()
		_:theatre()

func base(plaster,tile,rim,after=false):
	frame(33,22,622,344,"141728","070e1c")
	b(40,29,608,88,plaster)
	for i in range(41,641,9):
		b(i,30,7,77,Color(plaster).lightened(rng.randf_range(.02,.07)))
		b(i,30,1,77,"c8f7f61b")
	b(40,105,609,248,"101624")
	for j in 11:
		for k in 25:
			var x=44+24*k;var y=104+j*23
			var shade=Color(tile).lightened(rng.randf_range(.005,.033))
			if (k+j)%2==0:shade=shade.darkened(.05)
			b(x,y,24,23,shade)
			if not after:
				b(x,y,24,1,"0a112d59");b(x,y,1,22,"10162273")
				b(x+1,y+1,22,1,"ffebe638")
				speck(x+1,y+1,20,20,4,["fad39319","12122219"])
	for x in [35,638]:
		trim(x,23,15,335,rim,"867c6f","0b1826")
		for y in [33,96,242,340]:
			trim(x-1,y,17,8,"525367","878589",BLUE);dot(x+6,y+3)
	for y in [22,98]:
		trim(41,y,606,8,rim,"c49a6e",INK2)
	for x in [41,387]:
		trim(x,352,260,9,rim,"978473","1b1424")
	trim(301,353,86,9,"67626a","bfad8b",INK2)
	for i in 8:
		b(50,105+i*3,588,3,Color(.03,.02,.12,.32-.04*i))
		for x in [50+i*2,636-i*2]:b(x,106,2,245,Color(.03,.02,.11,.27-.031*i))
	if night:b(50,30,588,322,"0713344b")
func signage(x,y,w,msg,c,light=PALE,size=1):
	trim(x-w/2.,y,w,20+(size-1)*9,c,"c99554","171728")
	frame(x-w/2.+3,y+3,w-6,14+(size-1)*9,c,"997344")
	txt(x,y+7,msg,light,size)
func neon(x,y,w,msg,c):
	bloom(x,y+12,int(w*.74),35,c,.15 if not night else .29)
	trim(x-w/2.,y,w,30,BLUE,"567489","0e1224")
	b(x-w/2.+3,y+3,w-6,1,c);b(x-w/2.+3,y+26,w-6,1,c)
	txt(x+1,y+9,msg,"143548",2)
	txt(x,y+8,msg,c,2)
func bulb(x,y,c,width=32):
	trim(x-width/2.-2,y-3,width+4,9,"635255","b08e69","1d2035")
	b(x-width/2.,y,width,3,c)
	bloom(x,y+3,width+11,26,c,.23 if not night else .52)
func actor(x,y,row,facing=0):
	var pose=32+facing
	if facing==0 and (phase+row)%12==1:pose=37+4*Walk.MOODS[row]
	oval(x,y,16,4,"1a18275c")
	draw_texture_rect_region(Walk.ART,Rect2(x-32,y-57,64,64),Rect2(64*pose,row*64,64,64))
func counter_at(x,y,w,accent,sign):
	var a=int(x-w/2.)
	contact(a,y,w)
	trim(a+3,y-36,w-6,36,accent,"e0b274","261e2b")
	for u in range(a+8,a+w-10,6):
		b(u,y-30,3,24,"120d223b");b(u+3,y-30,1,24,"eefaec19")
	b(a+5,y-6,w-10,2,"d49655")
	top(a,y-47,w,16)
	label_strip(x,y-24,sign,BLUE)
func backchair(x,y,accent,person=-1):
	oval(x+2,y+1,19,4,"1314247a")
	for d in [-1,1]:
		b(x+d*10-3,y-4,7,6,I)
		b(x+d*10-2,y-3,4,2,"768394")
		linep(x,y-7,x+d*12,y-4,"9295a0")
	trim(x-2,y-15,6,11,"4a5667","96a0b0","172133")
	trim(x-14,y-15,29,6,"252536","676576",INK2)
	if person>=0:
		var hero=person==99
		var art=terminal_sprite if hero else Walk.ART
		var uv=Vector2(64,192) if hero else Vector2(35*64,person*64)
		var delay=.07+.00042*absf(506-x)+row_index*.075
		var turn=smoothstep(delay,delay+.45,shadow_frame)
		var jump=roundi(5.*sin(PI*turn))
		var facing=2 if x<506 else 1 if x>506 else 3
		var direction=signi(506-x)
		var swivel=turn>=.48
		var shift=roundi(3*turn*direction)
		var skin=terminal_skin if hero else Color(Walk.SKIN[person])
		var shirt=terminal_shirt if hero else Color(Walk.SHIRTS[person])
		var beat=strokes+person*1.3+x
		var neck=y-59-jump+roundf(2.*turn)
		draw_texture_rect_region(art,Rect2(x-32,neck+25,64,13),Rect2(uv+Vector2(0,25),Vector2(64,13)))
		for side in [-1,1]:
			var pulse=sin(beat*10.)
			var key=side<0
			var tip=Vector2(x-15+sin(beat*4.)*.95 if key else x+17.5+sin(beat*3.)*1.1,y-40.8+(pulse*.65 if key else cos(beat*3.)))
			tip=tip.lerp(Vector2(x+side*13+shift,neck+22),turn)
			var shoulder=Vector2(x+9*side,neck+29)
			var wrist=Grip.arm(self,shoulder,tip,side,skin,shirt,Vector2(side,1.))
			var pose=("keys" if pulse<.35 else "tap") if key else "mouse"
			Grip.palm(self,wrist,side,skin,"open" if turn>.4 else pose)
		var head=uv+(Vector2(0,(facing-3)*64) if hero else Vector2((facing-3)*64,0)) if swivel else uv
		draw_texture_rect_region(art,Rect2(x-32+shift,neck,64,27),Rect2(head,Vector2(64,27)))
		for side in [-1,1]:
			if swivel and direction!=0 and side==direction:continue
			var ear=x+shift+side*(6 if swivel and direction!=0 else 12)
			trim(ear-3,neck+14,7,10,"242637","8496aa",INK2)
			b(ear-1,neck+16,2,5,accent)
	y+=5 if person>=0 else 0
	trim(x-13,y-29,27,19,"252a3a","7f8797",INK2)
	for s in [-1,1]:
		b(x+s*10-1,y-27,3,15,accent)
		b(x+s*14-1,y-19,4,4,INK2)
	b(x-5,y-26,11,2,"4e556d");rhomb(x,y-20,3,"49556f");rhomb(x,y-20,1,accent)
func tower_case(x,y,tint):
	trim(x-8,y-27,17,29,"1d2436","576976","101524")
	b(x-5,y-24,11,22,"0d1624")
	for d in [-17,-7]:
		oval(x,y+d,5,5,tint);oval(x,y+d,4,4,"293b55")
		for j in 3:
			var a=Vector2.from_angle(j*TAU/3.+phase*PI/6.)
			b(x+roundi(a.x*3),y+d+roundi(a.y*3),2,2,tint)
	b(x-6,y-25,4,1,"e9ebcf")
func station_pc(x,y,idx,guest=-1):
	var accent=[CYAN,"c1a1fd","66e5ac","ffbb73"][(idx-1)%4]
	contact(x-40,y,80)
	for u in [x-42,x+37]:trim(u,y-26,6,30,"323442","8291a3",INK2)
	trim(x-43,y-36,87,22,"464157","8a8481","212139")
	b(x-42,y-18,85,2,accent)
	tower_case(x+31,y-30,accent)
	if guest<0:headphones(x-32,y-27)
	trim(x-12,y-35,27,4,"5b687a","77859c",INK2)
	trim(x-5,y-39,9,6,"3a5663","879997",INK2)
	trim(x-22,y-60,45,25,"182032","8895a1","0d1021")
	var t=(idx+phase)%12
	b(x-19,y-57,39,19,["23425a","3c3155","185054","463043"][idx%4])
	if idx%3==1:
		for j in 8:
			var a=posmod(j*13-t*3,36)
			var h=(j*7)%9+4
			b(x-18+a,y-38-h,3,h,"101d32");b(x-17+a,y-37-h,1,2,accent)
		b(x-12,y-47,5,2,"ffe198")
	else:
		for j in 4:
			b(x-16,y-54+j*4,2,2,"faac69")
			b(x-12,y-54+j*4,8+posmod(idx+j*11,18),1,accent)
		if t<6:b(x+11,y-42,2,2,"def4e4")
	bloom(x,y-48,25,17,accent,.10 if not night else .24)
	trim(x-24,y-29,39,8,"172335","556476",INK2)
	for j in 12:
		b(x-22+j*3,y-27,2,1,accent);b(x-22+j*3,y-25,2,1,"cccee5")
	var mouse_x=x+21 if guest<0 else x+18
	oval(mouse_x,y-24,3,4,"12172b")
	b(mouse_x,y-26,1,3,accent)
	frame(x-39,y-13,17,10,BLUE);numerals(x-36,y-12,"%02d"%idx,"ffe7a9")
	backchair(x+(roundi(12*shadow_frame) if idx==5 and guest==-1 else 0),y+19,accent,guest)
	var lamp_color="ffae63" if guest>=0 else "72f5b8" if guest==-1 else "ec716c"
	trim(x-39,y-19,17,6,"132233","5c7484",INK2)
	for k in range(1 if guest==-2 else 2 if guest>=0 else 3):
		b(x-36+4*k,y-17,3,2,lamp_color)
	if guest==-2:
		b(x-19,y-57,39,19,"1c2433")
		for j in 8:
			b(x-4+j,y-52+j,2,2,lamp_color)
			b(x-4+j,y-45-j,2,2,lamp_color)
	if guest==-1:
		b(x-1,y-50,2,5,"77eeb6");b(x-3,y-47,6,1,"77eeb6")
	if idx==5:
		var slip=1. if fallen else smoothstep(.04,.72,shadow_frame)
		var cup=Vector2(x+23+roundi(slip*10.),y-30+roundi(slip*slip*44.))
		oval(cup.x,y+14,5,2,"12172b65")
		draw_set_transform(cup,slip*PI*.5)
		trim(-3,-7,7,10,"c15c4b","ffd276","492834")
		b(-2,-3,5,3,"fbe7bd")
		draw_set_transform(Vector2.ZERO)
	if surge_age>.96 and surge_age<3.56 and guest!=-2:
		var tick=int(surge_age*20.)
		var noise=surge_age<1.53 or surge_age>3.13
		b(x-19,y-57,39,19,"0b1021")
		if noise:
			for j in 42:
				var k=posmod(j*j*71+tick*37*(j+11)+idx,277)
				b(x-19+k%32,y-57+posmod(j*11+k+tick,19),2+k%6,1,"76c5da" if j%4==1 else "455169")
			b(x-19,y-57+tick%17,39,2,"baf8ef6a")
		elif idx!=5:b(x-6,y-48,12,1,"233441")
	if idx==5 and shadow_frame>0:
		var dx=x+roundi(sin(surge_age*5))
		var top=y-58+roundi(5.*(1.-shadow_frame))
		b(x-19,y-57,39,19,"142735")
		oval(dx,top+9,12,9,"22505e")
		oval(dx,top+9,9,10,INK2)
		oval(dx,top+9,6,8,"75a9a7")
		oval(dx,top+8,5,7,"c8eadd")
		for s in [-1,1]:
			b(dx+s*5-1,top+1,3,9,INK2)
			b(dx+s*3-2,top+6,4,4,"102031")
			b(dx+s*3-1,top+10,1,4,"42717b")
			if surge_age>1.63:b(dx+s*3-1,top+7,2,1,"cefffe")
		b(dx-1,top+12,3,2,INK2)
		b(dx-3,top,4,4,INK2)
		for k in range(2,18,3):b(x-19,y-58+k,39,1,"70f4fe37")
		b(x-19,y-57+int(19*surge_age)%18,39,1,"93ffe571")
func network(x,y,h=66):
	trim(x-32,y-h,65,h,"222537","7e8c9a","121524")
	for j in range(int((h-6)/10.)):
		var v=y-h+5+j*10
		frame(x-27,v,55,9,"334256")
		for k in range(9):b(x-24+3*k,v+2,2,4,"152036")
		for k in 5:b(x+8+k*3,v+3,2,2,CYAN if (j*9+k*7+phase)%6<4 else "567a80")

func side_door(x,label_txt,c):
	trim(x-31,40,62,74,c,"d3b572","151728")
	frame(x-26,60,52,51,BLUE)
	for u in [-23,1]:
		trim(x+u,63,22,47,c,"537489",INK2)
		frame(x+u+3,67,16,22,"132836")
		for r in range(6):b(x+u+5+r,69,2,18,"435e65")
	b(x-4,92,8,2,GOLD)
	label_strip(x,44,label_txt,BLUE)
	trim(x-31,110,62,6,"53696e","8a9ca6","1d2734")
func cyber():
	base("1b273e","354056","253551")
	seat="215263";seat_hi="437c91"
	for x in [61,256,379,586]:
		for j in range(8):
			b(x+j*5,39,1,53,"54396a")
			b(x+1+j*5,39,1,53,"1e1f36")
	for x in [153,508]:
		bulb(x,40,CYAN,93)
		for j in range(8):
			var a=x-42+j*12
			var h=6+int(9*sin(j*1.13+phase*PI/6.)+11)
			b(a,76-h,7,h,"1c354c")
			b(a,76-h,7,2,CYAN if j%2==0 else PINK)
			b(a,78,7,1,"5084a4")
	neon(173,42,189,"KONEK NET",CYAN)
	neon(509,42,195,"PRINT AT SCAN","d1a0ff")
	side_door(344,"SERVER","305672")
	rug(344,119,79,225,"21354c")
	for s in [-1,1]:b(343+s*35,122,2,215,CYAN)
	couch(477,315)
	guest_id=21;waiting(478,315)
	green(560,316)
	cooler(603,314)
	green(398,321,1)
func data_center():
	base("263c4c","28374b","344b65")
	neon(344,39,156,"SERVER",CYAN)
	for x in [155,532]:
		bulb(x,45,CYAN,106)
		for j in range(7):
			b(x-68,62+j*4,136,3,"101d32")
			b(x-66,62+j*4,132,1,"59707b")
	for x in [104,177,250,438,511,584]:
		contact(x-32,200,63)
		network(x,198,103)
		for k in 4:
			var u=x-21+13*k;var c=[PINK,"5480bf",CYAN,GOLD][k]
			linep(u,101,u+2,88,c);linep(u+2,88,u+8,88,c);linep(u+8,88,u+8,101,c)
		bloom(x,185,34,19,CYAN,.11)
	for s in [-1,1]:
		var x=344+s*46
		for c in [0,3,6]:
			linep(x+s*c,130,x+s*c,241,["428496","c99649","151d28"][int(c/3.)])
			linep(x+s*c,241,x+s*(52+c),262,"445b6c")
	table(180,296,212)
	display_unit(127,260,2);display_unit(179,260,4);display_unit(231,260,1)
	backchair(181,313,CYAN);headphones(89,261)
	drawers(400,303,189,47)
	toolbox(417,259);binders(554,257,4)
	for j in range(3):
		oval(500,245+j*3,18,9,INK2);oval(500,245+j*3,16,7,"358d88");oval(500,245+j*3,10,4,BLUE)
	green(614,308)
func rope(x,y,w,c):
	for u in [x,x+w]:
		oval(u,y,9,3,I);oval(u,y-1,8,2,"b0824d")
		trim(u-3,y-30,7,29,"bd8142",PALE,"623a2e")
		oval(u,y-32,5,5,I);oval(u,y-33,4,4,GOLD);b(u-2,y-35,2,2,"fffde5")
	for j in range(3,w-2):
		var v=y-28+roundi(8*sin(j*PI/w))
		b(x+j,v,1,5,I);b(x+j,v+1,1,2,c)
func pasada():
	base("5e847d","a7a292","3a4e4d")
	for x in [163,525]:
		frame(x-108,37,217,168,"303946")
		for y in range(79,201,8):b(x-107,y,215,1,"606a72")
		for d in [-1,1]:
			var u=x+d*98
			trim(u-9,59,18,149,"49565a","88988e",BLUE)
			trim(u-9,136,18,62,"262935","667177",INK2)
			for k in range(5):
				for j in 14:b(u-7+j,145+k*11-int(j*.52),1,5,"e4a641")
			b(x+d*85,184,2,19,"efc275")
		b(x-85,200,172,3,"ebc676")
		bulb(x,77,PALE,114)
		bloom(x,96,112,46,"faaa46",.22)
		signage(x,39,181,"KANLURAN" if x<200 else "SILANGAN","1a4948" if x<200 else "78323b",PALE,2)
		for j in 2:
			b(x+47+6*j,61,4,2,"7bffbc" if (phase<6)==(x<200) else "ffd45c")
	signage(344,37,135,"SAN ISIDRO","1a4743")
	wall_clock(344,76)
	for s in [-1,1]:
		var a=344+s*62
		for j in range(3):b(a-2,185+j*16,4,10,"eee2b8")

	for x in [114,211,477,574]:
		bench(x,313)
	for pair in [[86,14],[147,23],[214,6],[447,8],[507,19],[574,13]]:
		guest_id=pair[1];waiting(pair[0],313)
	for x in [90,475]:rope(x,249,121,"397069")
	green(272,322,2);green(417,322,1)
	rug(344,316,82,28,"29514b")
	label_strip(527,328,"GARAHE",BLUE)
func garahe():
	base("48616c","605e60","35394a")
	signage(344,42,143,"GARAHE",GREEN,GOLD,2)
	bulb(168,47,PALE,149);bulb(518,47,PALE,152)
	frame(61,72,268,184,"363c45")
	for j in range(10):
		b(66,79+j*6,258,5,"637176")
		b(67,80+j*6,256,1,"92a2a1")
	for x in [84,305]:
		trim(x-11,106,22,144,"295875","86b9d7",INK2)
		trim(x-19,237,38,11,"3f5057","d8be7c",INK2)
		b(x-4,113,5,115,"16233b")
		b(x-4,192,5,31,"e4a658")
	work_jeep(195,233)
	for j in range(2):
		var x=438+j*127
		pegboard(x,125)
		table(x,203,115)
		toolbox(x-51,169);hammer(x,162);helmet(x+39,167)
		drawer(x-48,180,96,14)
	for x in [107,164,220]:
		for j in range(3):
			var y=310-j*11
			oval(x,y,25,6,INK2)
			trim(x-24,y-12,49,13,"323342","53586a",INK2)
			for k in range(-21,22,5):b(x+k,y-10,2,8,"191c29")
			oval(x,y-12,24,6,"505460");oval(x,y-12,16,4,INK2)
			oval(x,y-12,12,3,"2c3743")
	drawers(422,306,170,44)
	rolls(440,266);toolbox(530,266)
	rug(344,320,82,24,"354e57")
func marquee(x,y,w,s):
	var a=x-int(w/2.)
	trim(a,y,w,38,"65273a","fbd579","3d172d")
	frame(a+4,y+6,w-8,26,"481a2c","c48049")
	for u in range(a+6,a+w-6,8):
		for d in [3,34]:
			var light=((int(u/8.)+int(phase/3.))%4!=0)
			b(u,y+d-1,3,3,"ffe58c" if light else "b06e39")
			if light:bloom(u+1,y+d,6,6,"ffbf54",.35)
	txt(x,y+13,s,"270f25",2);txt(x,y+12,s,"ffeaac",2)
func cinema_base():
	base("542738","4b293c","673144",true)
	for u in range(53,637,9):
		b(u,30,4,65,"7d3647");b(u+1,30,1,63,"bb7652")
		b(u+6,30,2,64,"331526")
	for x in [51,619]:
		trim(x,35,18,303,"6d303f","d1945a","2e1b2c")
		for j in [45,105,221,339]:rhomb(x+9,j,4,PALE)
	for j in range(122,345,23):
		for u in range(80,627,23):
			rhomb(u,j,3,"623342")
			rhomb(u,j,1,"905053")
func poster_at(x,y,i,w=48,h=65):
	var a=x-int(w/2.)
	trim(a-2,y-2,w+4,h+5,"9b653d",PALE,"3c1b24")
	frame(a,y,w,h,"172036")
	for j in range(h-13):b(a+2,y+2+j,w-4,1,Color("1a263e").lerp(Color(["ca7446","3f878a","4e6daa","a55671"][i]),j/float(h)))
	var k=y+h-14
	oval(x-3,k-23,10,10,"ffcb77" if i in [0,3] else "9fd8dc")
	b(a+2,k-6,w-4,9,INK2)
	match i:
		0:
			for n in 3:
				var p=x-14+n*12
				b(p-5,k-12,11,8,INK2)
				for j in 6:b(p-7+j,k-12-j,15-2*j,1,INK2)
				b(p-3,k-10,3,3,PALE)
			for n in 3:b(x-11+n*4,k+n,6,1,SUN)
		1:
			trim(x-12,k-26,25,21,BLUE,"95e0ce",INK2)
			for j in [-8,1]:frame(x+j,k-22,8,8,"78aca4");oval(x+j+3,k-10,2,2,PALE)
			for d in [-1,1]:linep(x+d*7,k-6,x+d*13,k+2,"988665")
		2:
			for j in 20:b(x+1-int(j*.18),k-26+j,6+int(j*.36),1,I)
			b(x,k-29,9,5,PALE);b(x-2,k-31,13,2,I)
			for j in 19:b(x-j,k-27-int(j/4.),1,1+int(j/2.),"ffeb9877")
		3:
			oval(x,k-19,16,16,"ffbe5e");oval(x,k-19,15,15,"6d3951")
			for j in 8:
				var p=Vector2.from_angle(j*PI/4.)*15
				linep(x,k-19,x+int(p.x),k-19+int(p.y),GOLD)
				oval(x+int(p.x),k-19+int(p.y),2,2,"fff5ca")
	b(a+1,k+4,w-2,9,THEMES[i])
	txt(x,k+5,["PAMPANG","TREN","LAOT","IKOT"][i],PALE)
func bucket(x,y):
	trim(x-9,y-17,19,18,"eec672","fff6c7","ad6435")
	for z in range(-7,9,5):b(x+z,y-16,3,15,"b03939")
	for j in 12:oval(x-8+j%6*3,y-16-int(j/6.)*3-j%3,2,2,["ffde89","fff5bd","f4b458"][j%3])
func popcorn(x,y):
	trim(x-29,y-53,58,51,"415259","dba95a",INK2)
	b(x-26,y-39,52,34,"192b3a")
	for k in range(83):
		var u=rng.randi_range(-24,23)
		var v=y-rng.randi_range(7,22)
		if k%19==0:v-=int(12*abs(sin((phase+k)*PI/12.)))
		oval(x+u,v,2,2,["ffd778","fff3ad","d69242"][k%3])
	trim(x-31,y-56,62,16,"aa3942","ffd969","37162e")
	txt(x,y-52,"POPCORN","fff3d1")
	for a in [-22,-17,17]:
		linep(x+a,y-37,x+a-3,y-7,"fff1ce55")
	trim(x-31,y-6,62,7,"af3740",PALE,"311629")
func ligaya():
	cinema_base()
	rug(344,100,96,251,WINE)
	marquee(344,33,203,"SINE LIGAYA")
	for j in 11:
		var w=40+j
		b(344-w,73+j*9,w*2,9,"281725");b(345-w,73+j*9,w*2-2,6,"8c6653")
		b(351-w,73+j*9,w*2-14,6,"aa3743");b(344-w,78+j*9,w*2,1,"eca35c")
	for d in [-1,1]:
		for j in 11:
			var a=344+(41+j)*d
			trim(a-3,69+j*9,7,13,"633e32","f5c474","291624")
			oval(a,70+j*9,2,2,GOLD)
	signage(344,126,69,"SINEHAN","4a1930")
	for j in 4:poster_at([101,205,487,587][j],35,j,48,60)
	for x in [154,536]:bulb(x,44,PALE,34)
	actor(518,148,4)
	var give=roundi(8*sin(phase*PI/12.))
	var wrist=Vector2(509+give,128+floori(give*.5))
	draw_line(Vector2(508,116),wrist,Color(I),8.)
	draw_line(Vector2(508,116),wrist,Color("367268"),5.)
	oval(wrist.x,wrist.y,5,4,I)
	oval(wrist.x,wrist.y,4,3,"dc975e")
	trim(wrist.x+1,wrist.y-3,8,5,"88a571","d6e2aa",I)
	counter_at(520,181,187,WINE,"PAGKAIN AT INUMIN")
	draw_set_transform(Vector2(456,139),0,Vector2(.79,.79))
	popcorn(0,0)
	draw_set_transform(Vector2.ZERO)
	trim(431,95,51,13,"a83942","ffdd7c",INK2)
	txt(456,98,"POPCORN","ffefcf")
	for i in 2:bucket(563+i*23,139)
	for i in 2:vial(483+12*i,141,16+i*3,3+i)
	for x in [93,247,438,592]:
		for j in range(3):b(x-3,213+j*19,6,9,"b478536b")
		for y in [238,286]:
			oval(x,y,9,3,I)
			trim(x-3,y-32,7,32,"ad693d",PALE,I)
			oval(x,y-32,5,5,DARK);oval(x,y-33,4,4,GOLD);b(x-2,y-35,2,2,PALE)
		for j in 46:b(x-2,208+j,5,1,"a53640" if j%3 else "d06552")
	for x in [80,261,429,606]:green(x,330,1)
	for x in [300,388]:
		for j in range(183,345,19):rhomb(x,j,2,PALE);bloom(x,j,9,8,GOLD,.17)
func foyer():
	cinema_base()
	rug(344,174,534,66,WINE)
	rug(344,230,96,121,WINE)
	for i in 4:
		var x=134+140*i
		var c=THEMES[i]
		trim(x-63,37,128,123,"703743","ffb964","321723")
		frame(x-60,41,122,116,"2e1a30",GOLD)
		trim(x-58,45,118,33,c,GOLD,"241024")
		txt(x-8,50,"SINE",PALE);number(x+11,50,i+1,PALE)
		if i==0:
			txt(x,59,"SA KABILANG",X);txt(x,68,"PAMPANG",X)
		else:txt(x,64,D.FILMS[i][0].to_upper(),X)
		poster_at(x-32,85,i,45,63)
		for s in [0,1]:
			var a=x-3+29*s
			trim(a,85,30,68,c,"e7a360","281424")
			frame(a+5,93,20,43,Color(c).darkened(.2),"cd9652")
			trim(a+22-s*18,114,4,13,"cb8b36",GOLD,"573142")
		trim(x-8,151,68,7,"7d554a",PALE,"271520")
		for u in [x-50,x+49]:bloom(u,49,15,15,GOLD,.16)
		rhomb(x+26,201,8,c);rhomb(x+26,201,5,GOLD);rhomb(x+26,201,3,c)
	for x in [136,237,446]:bench(x,304)
	guest_id=14;waiting(136,304)
	guest_id=12;waiting(446,304)
	for x in [78,507]:green(x,305,1)
	trim(546,232,69,83,"50364a",GOLD,I)
	for j in range(8):b(552+j*7,242,5,70,"31253a")
	label_strip(580,239,"PROYEKTOR",BLUE);b(600,275,4,8,GOLD)
	label_strip(344,313,"PABABA",BLUE)
func projectors():
	base("4c3a39","654c45","3d3335")
	rug(344,112,89,235,"61303a")
	marquee(344,42,134,"PROYEKTOR")
	for x in [179,506]:
		trim(x-91,40,182,50,"40293a",GOLD,I)
		for k in 2:
			frame(x-85+k*86,46,83,36,"0f1b29")
			b(x-83+k*86,49,79,23,"385666")
			for j in range(16):b(x-80+k*86+j*5,56+j%5,3,10,"233442")
			b(x-82+k*86,73,77,2,"c67e55")
		table(x,217,162)
		for u in [-31,23]:
			oval(x+u,115,26,26,INK2);oval(x+u,115,23,23,"9b8c74");oval(x+u,115,20,20,"504543")
			for j in 5:
				var p=Vector2.from_angle(j*TAU/5.+phase*TAU/12.)*14.
				oval(x+u+int(p.x),115+int(p.y),5,5,INK2)
			oval(x+u,115,4,4,GOLD)
		trim(x-40,139,83,42,"365467","869192","161626")
		for j in range(7):b(x-31+j*4,147,2,23,INK2)
		trim(x+8,145,22,14,BLUE,X,I)
		b(x+12,152,13,2,"7ff6b9")
		trim(x+42,145,17,20,"9a805e",GOLD,I);trim(x+55,140,11,30,BLUE,X,I)
		bloom(x+65,154,20,21,"ffdc9d",.4+.1*(phase%2))
		for j in range(51):
			var a=3+int(j*.34)
			b(x+66+j,154-a,1,a*2,"ffd38453")
	table(176,309,185)
	tape(166,277);cup(231,277);lamp_glow(108,277)
	drawers(417,306,183,42)
	for j in 3:
		for k in range(3+j%2):
			trim(430+j*54,254-k*8,48,9,"596877","b2b2a3",BLUE)
			b(443+j*54,257-k*8,23,3,"e3cda1")
func theatre():
	base("38233a","20182b","382635",true)
	var tint=THEMES[key]
	rug(344,153,74,196,Color(tint).darkened(.44))
	b(62,31,564,126,"131023")
	for s in [-1,1]:
		var x=344+s*191
		for j in range(8):
			var a=x-44+j*12
			trim(a,33,13,121-j%3*3,Color(tint).darkened(.38),"833e48","160f21")
			b(a+3,34,2,111,"fff7dd18")
		trim(x-18,61,37,46,"181426","ae754c",I)
		number(x-7,72,key+1,"ffc26d",3)
		for y in [71,120,190,239,288]:
			bulb(344+278*s,y,PALE,14)
		for j in range(9):rhomb(344+s*33,169+21*j,1,"fbc774")
	trim(210,39,268,117,"1c172d","c39c64",INK2)
	frame(218,51,252,96,"161731","a98c77")
	bloom(344,143,189,48,"76aedd",.25)
	for j in 3:
		var y=210+j*49
		for x in [94,390]:
			b(x-6,y-16,221,31,"171423")
			b(x-6,y+13,221,2,"382437")
			for k in 6:
				var a=x+14+k*35
				if (k*11+j*7+key*3+x)%7==1:
					draw_texture_rect_region(Walk.ART,Rect2(a-29,y-41,58,34),Rect2(35*64,(4+(k*3+j+key)%14)*64,64,38))
				trim(a-14,y-23,29,27,Color(tint).darkened(.25),"b5826c","100e1e")
				trim(a-12,y-22,25,18,tint,Color(tint).lightened(.3),Color(tint).darkened(.55))
				b(a-9,y-17,19,1,"f9d39422")
				b(a-14,y+3,29,3,INK2)
				for d in [-1,1]:
					trim(a+d*15-2,y-11,5,17,"533342","da9252","0e1225")
					oval(a+d*15,y-9,2,2,"111422")
	b(51,30,586,320,"05082142" if not night else "04051b67")
	label_strip(344,325,D.FILMS[key][0].to_upper(),"251831")
func work_jeep(x,y):
	oval(x,y+6,97,12,"0d0f1b8c")
	for d in [-1,1]:
		var a=x+65*d
		trim(a-33,y-11,66,15,"354b62","798fa7","1f1e29")
		for j in range(7):b(a-29+j*9,y-9,4,9,"edb750")
		trim(a-14,y-43,29,40,"2b303e","5a5e68","111522")
		for j in range(-11,12,5):b(a+j,y-38,2,33,"141825")
		trim(x+d*78-3,y-82,7,39,"778086",X,BLUE)
		trim(x+82*d-6,y-80,14,22,"465668","c9d6d8",I)
	trim(x-73,y-91,146,73,"215361","baddd7","131d33")
	trim(x-79,y-98,158,12,"7e8689",X,"344053")
	trim(x-77,y-89,154,9,"c24c35","ffb056","6d2b33")
	for j in range(10):b(x-69+15*j,y-87,4,3,GOLD)
	for a in [x-65,x+3]:
		trim(a,y-78,63,32,"1a3746","b9c2bc","0d1b30")
		for j in range(15):linep(a+5+j,y-51,a+33+j,y-75,"497287")
		linep(a+25,y-50,a+52,y-64,"13212d")
	signage(x,y-105,100,"SAN ISIDRO","342d37",PALE)
	trim(x-67,y-46,134,25,"2d7278","adcaca",BLUE)
	for d in [-1,1]:
		var a=x+53*d
		trim(a-23,y-42,46,21,"9baba9","ecd4a4","483d40")
		oval(a,y-32,10,10,I);oval(a,y-32,8,8,"887d62");oval(a,y-32,6,6,"e3cf9c")
		b(a-4,y-35,6,2,X)
	trim(x-87,y-25,174,10,"97a0a0",X,"333745")
	trim(x-36,y-49,72,33,"37475a","dcdac9","1a1b2f")
	for j in range(-30,31,6):
		b(x+j,y-46,4,25,"95a2a4");b(x+j,y-46,1,25,X)
	trim(x-16,y-20,32,12,"eabc53","ffeaae","835530");numerals(x-9,y-18,812,BLUE)

func cashier_desk():
	match room_id:
		"net":
			counter_at(177,322,237,"22616c","BAYARAN")
			display_unit(103,277,2)
			draw_set_transform(Vector2(-305,158));printer();draw_set_transform(Vector2.ZERO)
			coins(257,281,3);penjar(278,279)
			b(65,319,223,1,CYAN)
			bloom(180,311,72,19,"3cd9ce",.13)
		"terminal":
			counter_at(344,171,137,"245953","TIKET")
			trim(340,127,9,6+int(phase*.7),"f7d791",PALE,I)
			display_unit(393,129,0);coins(298,132,3);papers(314,133,18,2)
		"cinema":
			counter_at(167,181,187,WINE,"TIKET")
			display_unit(110,138,0);coins(188,140,4)
			draw_set_transform(Vector2(-321,23));printer();draw_set_transform(Vector2.ZERO)
			trim(193,151,45,16,BLUE,PALE,DARK);txt(205,155,"P",GOLD);numerals(213,155,15,PALE)
