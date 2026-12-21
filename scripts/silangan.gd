extends Control
const Walk=preload("res://scripts/human_walk.gd")
const NAVY=Color("091b29")
const MINT=Color("8ce3c5")
const GOLD=Color("f4c977")
const PALE=Color("f6f2de")
const TONES=["3e756d","7c4e54","485e83","895339","994a36","2e6177","586f47","376568","476757","816346"]
const RECORD=[Vector2(147,219),Vector2(198,187),Vector2(155,193),Vector2(212,207),Vector2(134,174),Vector2(191,222),Vector2(194,192),Vector2(202,187),Vector2(155,181),Vector2(212,192)]
const SECRET=[Vector2(557,290),Vector2(560,287),Vector2(478,279),Vector2(535,297),Vector2(565,278),Vector2(530,279),Vector2(108,282),Vector2(517,268),Vector2(537,289),Vector2(573,270)]
const SPIRIT=[Vector2(440,203),Vector2(464,195),Vector2(526,210),Vector2(445,227),Vector2(474,208),Vector2(460,219),Vector2(492,201),Vector2(443,231),Vector2(438,215),Vector2(444,208)]
var b
var g
var d
var id
var pal
var ticks=0.
var acc=0.
var pos
var frame=13
var facing=3
var walking=false
var atlas={}
var walls=[]
var art=[]
var last=0.
var opened=0.
var flags
var label_top
var caption
var hint
var hero
var shade
var low
var moved=0.
var npc
const LOOK=[0,2,5,3,4,7,0,6,7,5]
var active=true
func t(a,c):return b.t(a,c)
var painter=preload("res://scripts/gamit.gd").new()
func setup(book):
	add_child(painter)
	painter.hide()
	b=book
	g=b.g
	d=b.d
	id=d.room
	pal=Color(TONES[id])
	hero=g.avatar.texture
	shade=g.tex("barangay-spirits-v11.png")
	npc=preload("res://scripts/human_walk.gd").SHEET
	low=b.v.prefs.low
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	scale=Vector2(2,2)
	size=Vector2(688,384)
	pos=Vector2(d.spot[0],d.spot[1])
	flags=id!=2 or d.floor==13
	furnish()
	if not can_stand(pos):pos=Vector2(344,298)
	label_top=label_at(30,19,960,53,20,GOLD)
	caption=label_at(1002,19,344,53,17,MINT)
	hint=label_at(274,680,828,61,18,PALE)
	label_top.text=b.place(id)+("    ·    "+str(d.floor)+"F" if id==2 else "")+"     /     "+b.title(id)
	caption.text=t("GABI    ·    Esc   Mga opsyon","NIGHT    ·    Esc   Options")
func label_at(x,y,w,h,sz,c):
	var l=Label.new()
	l.scale=Vector2(.5,.5)
	l.position=Vector2(x*.5,y*.5)
	l.size=Vector2(w,h)
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",sz)
	l.add_theme_color_override("font_color",c)
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l
func prop(kind,k,x,y,w,h,solid=true):
	var files=[g.world.INTERIOR,g.world.PROPS,g.world.STREET_PROPS,g.world.FLORA,g.world.BUILDINGS,g.world.ORIGIN_PROPS]
	var tex=g.world.atlas(files[kind],k)
	var drop=h*(1.-(g.world.baseline(files[kind],k)+1.)/g.world.cell_size(files[kind]))
	art.append([tex,Rect2(x-w*.5,y-h+drop,w,h),y,kind==3])
	if solid:walls.append(Rect2(x-w*.33,y-minf(18,h*.31),w*.66,minf(21,h*.34)))
func fixture(what,x,y,width,depth,style="",sz=.82):
	art.append([null,Vector2(x,y),y,false,what,style,sz,width])
	if width>0:walls.append(Rect2(x-width*.5,y-depth,width,depth))
func ornament(what,x,y,style="",sz=.82):
	draw_set_transform(Vector2(x,y),0.,Vector2.ONE*sz)
	painter.paint(self,what,style)
	draw_set_transform(Vector2.ZERO)
func furnish():
	match id:
		0:
			for i in 3:
				var x=117+228*i
				if i==1:
					fixture("rack",x-26,150,49,13)
					fixture("mirror",x+38,150,34,9)
				elif i==2:fixture("rx",x,148,67,11)
				else:
					for dx in [-34,34]:prop(0,8,x+dx,150,62,70)
				fixture("showcase",x,192,96,17,["snacks","bag","rx"][i],.88)
			for x in [162,526]:
				fixture("pew",x,273,89,12,"386369")
				prop(2,10,x-64,274,38,48)
		1:
			for x in [110,573]:prop(2,10,x,147,43,51)
			for x in [245,441]:fixture("wreath",x,161,26,11)
			prop(5,0,344,144,96,68)
			fixture("kabaong",344,190,116,33,"",.98)
			fixture("reader",149,159,93,19)
			for j in [184,500]:
				for i in 2:fixture("pew",j,230+i*46,105,13,"663b37",.98)
		2:
			pal=pal.lerp(Color("81544c"),(d.floor%5)*.12)
			prop(0,4,124,161,93,61)
			prop(0,7,179,160,44,56)
			fixture("keybox",530,144,52,8,"",.73)
			prop(2,9,602,176,62,66)
			if d.floor!=7 and d.floor%3==0:
				prop(2,7,488,267,107,64)
				prop(2,10,131,258,46,53)
			elif d.floor%3==2:
				prop(0,3,487,239,55,61)
				prop(0,10,143,267,69,57)
			else:
				fixture("console",512,254,74,14)
				fixture("pew",154,254,86,14,"405f66")
		3:
			prop(4,2,512,155,182,127)
			prop(2,3,120,238,135,78)
			fixture("bumper",118,291,93,6,"",.69)
			fixture("bumper",556,308,93,6,"",.69)
			prop(2,15,520,281,96,62)
			prop(5,3,413,149,65,62)
			for j in [211,286]:walls.append(Rect2(j-14,171,28,15))
		4:
			for i in 4:prop(2,7,174+113*i,137,106,54)
			for j in [73,613]:prop(1,13,j,218,86,116)
			fixture("trophy",87,135,69,12,"",.7)
			fixture("locker",596,135,70,12,"733e37",.74)
		5:
			prop(2,5,154,199,84,65)
			fixture("banka",209,135,0,0,"803a35",.63)
			fixture("rail",317,162,77,8)
			fixture("rail",405,162,77,8)
			prop(2,7,526,247,111,64)
			prop(2,13,585,292,58,52)
			prop(1,15,59,214,66,115)
			walls.append(Rect2(478,117,60,59))
		6:
			for j in 3:
				prop(4,[4,5,6][j],145+j*202,165,183,119)
				prop(2,10,89+j*202,170,37,38)
			prop(2,1,163,253,118,58)
			prop(2,2,536,257,93,65)
			for base in [145,347,549]:
				for delta in [-52,52]:fixture("rail",base+delta,178,61,6,"",.63)
			for x in [248,447]:fixture("parola",x,179,10,5)
			fixture("pew",341,260,86,11,"4b6050")
		7:
			for x in [97,585]:prop(2,5,x,247,80,70)
			prop(1,8,173,159,76,60)
			prop(5,6,545,154,78,61)
			for x in [94,600]:fixture("valve",x,206,22,9)
			for x in [152,534]:fixture("bumper",x,304,108,5)
			fixture("mix",525,248,79,15,"",.8)
		8:
			prop(4,6,184,154,194,119)
			fixture("pew",478,173,81,11,"6e4841")
			fixture("end",545,172,31,10,"vase")
			for x in [275,401]:fixture("parola",x,187,9,6)
			for x in [123,534]:fixture("rail",x,317,81,6)
			fixture("pew",162,277,81,11,"496968")
			walls.append(Rect2(286,199,102,55))
			prop(3,5,602,268,59,50)
			prop(3,12,96,227,90,72)
			fixture("pew",524,277,81,11,"496968")
			prop(3,14,235,276,49,50)
		9:
			prop(5,5,211,167,108,82)
			prop(5,4,112,150,85,91)
			prop(5,0,523,162,91,71)
			prop(0,0,504,264,118,82)
			prop(1,14,602,177,60,52)
			fixture("console",117,259,73,12)
			fixture("seat",245,184,21,11)
			fixture("pew",188,297,89,13,"633938")
			fixture("end",593,260,32,11)
			fixture("mirror",362,142,42,8)
	if id in [3,5,6,8]:
		for j in [24,666]:
			for i in 4:prop(3,[2,0,1,2][i],j,128+i*71,109,138,false)
	else:
		for j in [38,652]:prop(1,14,j,149,52,56,false)
	art.sort_custom(func(a,c):return a[2]<c[2])
func can_stand(pt):
	if not Rect2(58,146,574,178).has_point(pt):return false
	for r in walls:
		if r.grow(5).has_point(pt):return false
	return true
func near():
	if pos.y>305 and absf(pos.x-344)<55:return 4
	if id==2 and pos.distance_to(Vector2(344,168))<43:return 3
	if (id!=2 or d.floor==7) and pos.distance_to(SECRET[id])<32:return 2
	if flags and pos.distance_to(RECORD[id])<37:return 0
	if flags and pos.distance_to(SPIRIT[id])<41:return 1
	if id==2 and pos.y<180 and (absf(pos.x-233)<30 or absf(pos.x-448)<30):return 5
	return -1
func act():
	if not active:return
	var k=near()
	if k<0:return
	active=false
	if k==4:b.exit_trip()
	else:b.inspect_spot(k)
func _process(dt):
	if not active or not is_instance_valid(g.modal) or not g.modal.is_ancestor_of(self):return
	dt=minf(dt,.05)
	ticks+=dt
	acc+=dt
	b.v.time_frac+=dt
	if b.v.time_frac>=1:d.seconds+=1;b.v.time_frac-=1
	var vec=g.ext.input.direction()
	var run=g.ext.input.sprint() and g.life.can_run()
	walking=vec.length()>.05
	if walking:
		facing=Walk.direction_row(vec)
		var step=vec.normalized()*dt*(108 if run else 63)
		for delta in [Vector2(step.x,0),Vector2(0,step.y)]:
			if can_stand(pos+delta):pos+=delta;moved+=delta.length()
		if moved>16:
			moved=0.
			if run:g.life.tiredness(-.45)
			g.mission.sounds.play("shoe" if id in [0,1,2,4,9] else "sandal",-13,.78 if id==7 else 1.05)
		d.spot=[roundi(pos.x),roundi(pos.y)]
	frame=Walk.pose(facing,ticks,walking)
	if ticks>1.5 and not has_meta("captured"):
		set_meta("captured",true)
		b.v.capture(self)
	if ticks-last>=45:last=ticks;g.save_progress(true)
	if acc<(1./24 if low else 1./45):return
	acc=0.
	var k=near()
	var text=[b.p(b.Files.DOCS[id]),b.Files.NAMES[id],t("Siyasatin ang kislap","Inspect the glint"),t("Elevator","Lift"),t("Bumalik sa bayan","Return to town"),t("Siyasatin ang pinto","Inspect the door")]
	if k>=0:hint.text=b.v.hint(5)+"   "+text[k]
	elif not flags:hint.text=t("Sumakay sa elevator sa gitna. Umakyat sa 13F.","Use the center elevator to reach 13F.")
	elif id!=d.episode:hint.text=t("Binalikan   ·   Hanapin ang natatagong tala.","Revisit   ·   Look for a hidden record.")
	else:hint.text=[t("Hanapin   ·   ","Find   ·   ")+text[0],t("Siyasatin   ·   ","Inspect   ·   ")+text[0],t("Kausapin si ","Speak to ")+text[1]][d.stage]+"     ·     "+t("Labasan sa ibaba","Exit below")
	if k==1 and (d.stage==2 or id<d.episode) and id not in d.seen:d.seen.append(id)
	queue_redraw()
func box(x,y,w,h,c):draw_rect(Rect2(roundf(x),roundf(y),roundf(w),roundf(h)),c if c is Color else Color(c))
func line(x,y,a,c,color,w=1.):draw_line(Vector2(x,y),Vector2(a,c),Color(color),w)
func glow(pt,col,r):
	for k in 12:draw_circle(pt,r*(1.-k*.077),Color(col,.012+.004*k))
func lamp(x,y):
	box(x-4,y-10,8,13,"191a24")
	box(x-2,y-8,4,9,"ffebae")
	glow(Vector2(x,y-4),GOLD,32)
func word(x,y,w,s,sz=10,c=PALE):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER,w,sz,c)
func moonlit_water():
	# Snap the wave cycle to the same cadence as the overworld.
	var t=floor(ticks*12.)/12.
	for j in 13:
		box(0,114+2*j,688,2,Color("163245").lerp(Color("23606b"),float(j)/14.))
	for i in 146:
		var y=115+posmod(i*17,24)
		var x=posmod(i*109+int(t*4+sin(i+t)*5),689)
		box(x,y,3+i%17,1,"599698" if i%5==0 else "275366")
	for src in [381,512]:
		if src==512 and id!=5:continue
		for j in 12:
			var x=src+sin(j*2.3-t*1.5)*(.6+j*.66)
			var wide=4.+j*.7+sin(t*3+j)*4
			box(x-wide*.5,115+j*2,wide,1,"94c9bc" if src==381 else "dba96d")
			box(x-wide-4,116+j*2,wide*.6,1,"629c9d")
	for j in 3:
		var x=80.+j*211.+sin(t*.28+j)*11.
		var y=121.+j%2*5.+roundf(sin(t*1.5+j))
		box(x-14,y,29,2,"102539");box(x-11,y+2,23,2,"112639")
		box(x-6,y-5,11,5,"162839");box(x-8,y-6,15,2,"101f2e")
		box(x-3,y-4,4,2,"ecc681");box(x+4,y-10,1,6,"142c39")
		box(x-4+sin(t*3)*3,y+5,6,1,"be9c63")
	if id==8:
		for i in range(0,690,5):
			var y=137+roundi(sin(i*.08+t*1.2))
			box(i,y,5,3,"398381")
			box(i,y,5,1,"89b9ab")
func wall():
	box(0,0,688,384,NAVY)
	var outside=id in [3,5,6,8]
	if outside:
		for i in 36:box(0,i*4,688,4,Color("0a162a").lerp(Color("366577"),float(i)/36))
		draw_circle(Vector2(383,62),17,Color("fbeaba"))
		draw_circle(Vector2(390,58),16,Color("203f53"))
		for j in 50:box((j*89)%687,43+(j*31)%53,1,1,"aad2d8")
		for i in 43:
			var height=15+posmod(i*i*13,30)
			box(i*16,130-height,16,height,"10293b")
			if i%3==0:box(i*16+4,135-height,4,4,"ccb283")
		if id in [5,8]:moonlit_water()
	else:
		box(0,29,688,115,pal.darkened(.56))
		for x in range(0,689,23):
			box(x,42,2,98,pal.darkened(.4))
			box(x+2,42,1,98,"132530")
		for y in [42,48,134]:box(0,y,688,4,"141f2d");box(0,y,688,1,pal.lightened(.12))
		for j in 5:
			var x=46+132*j
			box(x,61,66,60,"142335")
			box(x+4,65,58,50,"2b4b5d")
			for z in 3:box(x+16+z*16,65,2,51,"142432")
			for z in 2:box(x+4,80+z*18,58,2,"142432")
			box(x-3,119,72,3,pal.lightened(.27))
	var floor_color=Color(["3b5360","543c42","364557","343e4a","785441","735443","45584b","384850","485c50","654c42"][id])
	var wood=id in [1,4,5,9]
	for j in 20:
		for k in 19:
			var wide=56 if wood else 38
			var x=k*wide-(j%2)*18
			var y=140+j*(12 if wood else 22)
			var tone=floor_color.lightened(.01*posmod(j*53+k*37,6))
			box(x,y,wide,12 if wood else 22,tone.darkened(.28))
			box(x+1,y+1,wide-1,11 if wood else 21,tone)
			box(x+5,y+3,14,1,tone.lightened(.02))
	for i in 220:
		var y=145+(i*19)%220
		box((i*83)%688,y,i%5+1,1,Color("150f201e"))
	if id in [1,9]:
		box(270,141,148,206,"362a37")
		box(274,143,140,202,"753b43")
		for x in [279,406]:
			box(x,143,2,202,"ad835f")
			for j in 13:box(x-1,153+j*15,4,4,"d6ab76")
	match id:
		0:
			for x in [117,345,573]:
				box(x-87,140,174,65,"233743")
				box(x-86,142,172,61,"3b5157")
				for j in range(-85,85,9):box(x+j,143,1,60,"293f48")
				box(x-82,199,164,2,"ae895e")
			ornament("mat",344,321,"2a4549")
		1:
			for x in [182,501]:ornament("rug",x,296,"54323b",1.13)
		2:
			ornament("mat",344,176,"264451",1.0)
			for x in [157,510]:ornament("rug",x,279,"583c41" if d.floor%2 else "2c4b55",.88)
			box(397,98,9,17,"19232e");box(400,102,3,3,"efc77f");box(400,109,3,3,"75beac")
		6:
			for x in [146,347,549]:
				box(x-97,149,193,30,"304b3c")
				box(x-94,151,187,26,"536147")
				for j in 4:box(x-18,156+j*9,36,8,"887c69")
			for x in [87,266,469]:
				box(x,226,140,56,"36473c")
				for j in 7:box(x+1,226+8*j,138,7,"4d5e4d")
			for y in [213,296]:
				for x in range(64,613,27):box(x,y,25,8,"776f5e")
		8:
			for x in [107,472]:
				box(x,245,107,47,"866645")
				for j in 8:box(x,245+j*6,107,1,"453e34")
			for j in 16:
				var t=j*TAU/16
				box(336+cos(t)*76,225+sin(t)*43,7,3,"8e8474")
		9:
			for x in [162,513]:ornament("rug",x,295,"49373d",1.17)
	if id==0:
		for x in [14,246,478]:
			box(x,50,194,25,"202634");box(x,52,194,1,pal)
			word(x,67,194,["SARI-SARI","ESTRELLA","BOTIKA"][floori(x/232.)],10,GOLD)
	if id==2:
		box(295,48,98,97,"101e29")
		for i in 2:
			box(300+i*45,66,43,76,"70838d")
			box(303+i*45,67,5,74,"92a5a3")
		word(300,62,88,"%02d F"%d.floor,11,GOLD)
		for x in [210,425]:
			box(x-4,65,55,79,"101925")
			box(x-2,67,51,75,"735141")
			box(x,69,47,73,"3e3032")
			box(x+3,72,41,34,"5e3e35")
			for col in [4,25]:box(x+col,112,18,24,"53372e")
			box(x+19,96,6,3,"b89868")
			if x==210:box(x,141,47,1,"ffd185");glow(Vector2(x+21,141),GOLD,23)
			word(x,87,47,str(d.floor)+"0"+("1" if x<300 else "2"),9,GOLD)
			box(x+39,110,3,4,"ceb567")
	if id==3:
		box(0,214,688,66,"253241")
		for j in 15:box(j*48,248,22,2,"bab28d")
		box(139,175,218,17,"242332");box(143,176,210,12,"857763")
		for x in [211,286]:
			box(x-17,130,34,57,"1c1d2a")
			box(x-15,132,30,51,"bd5543");box(x-13,136,26,20,"d3b594")
			word(x-13,150,26,"17",10,NAVY)
			box(x-3,161,6,21,"994b42")
			box(x-11,161,22,3,"783730")
			box(x-10,168,8,7,"d7ab64")
			draw_polyline(PackedVector2Array([Vector2(x+15,142),Vector2(x+23,145),Vector2(x+24,172),Vector2(x+20,172),Vector2(x+17,153)]),Color("0b151e"),2.)
			box(x+15,145,5,9,"141822");box(x+16,146,2,7,"d8b776")
		box(145,85,201,22,"9b433b");word(146,100,199,"KM 17     •     GASOLINA")
		box(142,84,207,3,"e0b874");box(142,105,207,3,"62372d")
		for x in [154,332]:
			box(x,107,6,71,"ac9984");box(x,107,2,71,"ddd0b1")
			box(x-3,163,12,14,"8b4134")
		for x in [194,292]:
			box(x,108,21,3,"fff0c5");glow(Vector2(x+10,111),GOLD,31)
	if id==4:
		for x in [89,508]:
			box(x,202,91,60,"924c38")
			draw_rect(Rect2(x,202,91,60),Color("d1aa7b"),false,2.)
			var cx=x+91 if x==89 else x
			draw_arc(Vector2(cx,232),30,0,TAU,36,Color("c09b71"),1.5)
			var start=0. if x==89 else PI
			draw_arc(Vector2(107 if x==89 else 581,232),99,start-.92,start+.92,50,Color("d4b17d"),2.)
		draw_rect(Rect2(89,150,510,163),Color("c09b71"),false,2.)
		draw_arc(Vector2(344,232),45,0,TAU,60,Color("c09b71"),2.)
		line(344,151,344,312,"c09b71",2)
		box(287,43,116,36,"121f28")
		word(287,65,116,"42     :     37",16,GOLD)
	if id==5:
		for i in 9:box(496-i,60+i*11,32+2*i,11,"cbc1a4" if i%3!=2 else "ad4a40")
		box(490,49,44,22,"1d2a39");box(496,53,32,13,"f4bc75")
		glow(Vector2(512,60),GOLD,43)
		draw_colored_polygon(PackedVector2Array([Vector2(507,58),Vector2(220,80+sin(ticks)*12),Vector2(220,51+sin(ticks)*12)]),Color("ffe79123"))
	if id==7:
		for x in [129,341,553]:
			draw_circle(Vector2(x,112),57,Color("4a6364"))
			draw_circle(Vector2(x,112),49,Color("0a1921"))
			for k in 7:box(x-36+k*12,82,3,64,"2c454a")
		box(0,135,688,11,"203139")
		for x in [84,590]:
			box(x,50,19,155,"975f48");box(x+3,50,4,155,"b7895f")
			for y in [70,108,172]:box(x-3,y,25,6,"533e3b")
		for x in [175,505]:
			box(x,145,10,173,"24343c")
			for j in 24:box(x+1,146+j*7,8,3,"697479")
		for y in [258,311]:
			box(64,y,560,3,"272e34")
			for j in 32:box(67+j*17,y,8,2,"b49156")
		for j in 36:box(posmod(j*73+int(ticks*22),688),277+j%14*3,j%31+7,1,"557077")

func _draw():
	wall()
	var stepped=id==8 and pos.y>=254
	for prop_data in art:
		if prop_data[2]>pos.y and not stepped:person();stepped=true
		var r=prop_data[1]
		if prop_data[0]==null:
			if prop_data[7]>0:
				draw_set_transform(r-Vector2(0,2),0.,Vector2(1,.12))
				draw_circle(Vector2.ZERO,prop_data[7]*.56,Color("0b121e66"))
				draw_set_transform(Vector2.ZERO)
			ornament(prop_data[4],r.x,r.y,prop_data[5],prop_data[6])
			continue
		draw_set_transform(Vector2(r.get_center().x,prop_data[2]-2),0,Vector2(1,.18))
		draw_circle(Vector2.ZERO,r.size.x*.34,Color("00091552"))
		draw_set_transform(Vector2.ZERO)
		draw_texture_rect(prop_data[0],r,false,Color("537074") if prop_data[3] else Color("98a5be"))
	if not stepped:person()
	if id in [3,5,6,8]:
		for x in [54,634]:
			box(x-2,120,5,85,"1f2b36")
			box(x-6,200,12,5,"0e1c27")
			lamp(x,121)
		if id==5:
			for x in [127,357,590]:
				box(x,137,6,23,"604636");box(x-1,137,8,3,"b69470")
			line(127,146,357,146,"7a6551",2);line(357,146,590,146,"7a6551",2)
			line(493,51,511,38,"332738",4);line(511,38,532,51,"332738",4)
			for y in [79,109,145]:box(503,y,7,12,"152537");box(505,y+1,2,8,"ffcf85")
	else:
		for x in [146,277,410,542]:
			box(x-1,43,2,35,"182637")
			lamp(x,82)
	for i in 18:
		var px=posmod(i*107,688)
		var lum=(1.+sin(ticks*1.2+i*.46))*.17
		box(px,140+posmod(i*51,166)+sin(i+ticks*.6)*4,1,1,Color(1,.92,.68,lum))
	if id==8:
		draw_set_transform(Vector2(338,225),0.,Vector2(1.,.53))
		for i in 6:draw_circle(Vector2.ZERO,60-i*3,Color("2d605e" if i%2 else "517d73"))
		draw_circle(Vector2.ZERO,48,Color("214c58"))
		draw_set_transform(Vector2.ZERO)
		for j in 21:box(312+j*13%49,207+j*7%36,5+3*sin(ticks+j),1,"629696")
	if id==1:
		for x in [278,410]:lamp(x,172)
	if id==9:
		for x in [211,478]:
			box(x-19,59,38,49,"251e26");box(x-17,61,34,45,"b69964");box(x-14,64,28,39,"493a36")
			draw_circle(Vector2(x,77),8,Color("d6ab85"))
			box(x-8,69,16,6,"2c2628");box(x-10,86,20,16,"857060")
	if d.final==1 and id==6:
		for x in [167,348,520]:glow(Vector2(x,125),GOLD,46)
	box(0,39,688,299,"0a193322")
	for j in 10:
		box(0,39,688,j*4,"090e1806")
		box(0,39,j*7,299,"080f1808")
		box(688-j*7,39,j*7,299,"080f1808")
	glow(pos-Vector2(0,24),Color("e0b985"),57)

	if id==8 and pos.y>=254:person()
	if flags:
		var f=SPIRIT[id]+Vector2(sin(ticks)*4.,-20+cos(2*ticks)*3)
		if d.room==d.episode and d.stage==2:glow(f,MINT,54)
		if d.room==d.episode and d.stage<2:
			f.y=SPIRIT[id].y-20
			f.x=SPIRIT[id].x
			draw_texture_rect_region(npc,Rect2(f-Vector2(22,20),Vector2(44,44)),Rect2(64,256*LOOK[id],64,64),Color(.65,.8,.87,.87))
		elif d.room<d.episode:
			draw_texture_rect_region(npc,Rect2(f-Vector2(22,20),Vector2(44,44)),Rect2(64,256*LOOK[id],64,64))
		else:
			var reveal=smoothstep(.3,1.7,ticks)
			if reveal<1:
				draw_texture_rect_region(npc,Rect2(f-Vector2(22,20),Vector2(44,44)),Rect2(64,256*LOOK[id],64,64),Color(.65,.8,.87,1.-reveal))
				for j in 24:
					var fleck=f+Vector2((j*17)%29-14+sin(ticks+j)*reveal*9,(j*7)%42-18-reveal*29)
					draw_circle(fleck,1+reveal*4,Color(MINT,.24*sin(reveal*PI)))
			draw_texture_rect_region(shade,Rect2(f-Vector2(19,24),Vector2(38,48)),Rect2(g.Haunting.SOURCE_CELLS[id%3]),Color(.83,1.,.94,reveal*(.87+.08*sin(ticks*2))))
		var r=RECORD[id]-Vector2(0,14)
		box(r.x-7,r.y-6,14,12,"543d33")
		box(r.x-6,r.y-6,12,10,"e2cba2")
		for j in 3:box(r.x-4,r.y-4+2*j,7,1,"886451")
		if d.room==d.episode:
			var at=SPIRIT[id]-Vector2(0,60) if d.stage==2 else r-Vector2(0,18)
			for j in 5:box(at.x-5+j,at.y+j+sin(ticks*3)*2,11-2*j,1,GOLD)
	if id not in d.relics and (id!=2 or d.floor==7):
		var pt=SECRET[id]
		var n=2+int(2*sin(4*ticks))
		box(pt.x-n,pt.y,2*n+1,1,PALE);box(pt.x,pt.y-n,n/4.+1,2*n+1,PALE)
	for j in 12:box(0,j*10+247,688,10,Color(0,.04,.1,.025*j))
	box(0,0,688,39,"0a1c29");box(0,38,688,1,"b18d59")
	box(0,338,688,46,"0a1c29")
	for j in 5:box(338+j,327+j,12-j*2,1,GOLD)
	if b.v.prefs.gain!=1:box(0,39,688,299,Color("ffefd815") if b.v.prefs.gain==2 else Color("00102624"))
	var a=clampf(1.-ticks/.6,0,1) if b.v.prefs.flash and not low else 0.
	if a>0:box(0,0,688,384,Color(.02,.05,.09,a))
func person():
	draw_set_transform(Vector2(pos.x,pos.y-2),0,Vector2(1,.38))
	draw_circle(Vector2.ZERO,14,Color("0b121e99"))
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect_region(hero,Rect2(pos-Vector2(25,45),Vector2(50,50)),Rect2(frame%4*64,floori(frame/4.)*64,64,64))
