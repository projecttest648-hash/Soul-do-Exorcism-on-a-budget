extends "res://scripts/interior_art.gd"
var part=""

static func install(w):
	var items=[]
	for pair in [["house",-12],["back",141],["live_flag",142],["desk",188],["rows",238],["live_guest",239],["forms",305],["live_clerk",193],["live_letter",208],["light",390]]:
		var panel=new()
		panel.part=pair[0]
		panel.z_index=pair[1]
		w.add_child(panel)
		items.append(panel)
	for item in [["leaf",129,192],["orchid",559,307],["school",558,195]]:
		var thing=Leaf.new("cool" if item[0]=="school" else "plant",item[0])
		thing.position=Vector2(item[1],item[2])
		thing.z_index=item[2]
		w.add_child(thing)
		items.append(thing)
	var shade=ColorRect.new()
	shade.size=Vector2(688,384)
	shade.z_index=488
	shade.name="Oras"
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var paint=ShaderMaterial.new()
	paint.shader=Shader.new()
	paint.shader.code="""
shader_type canvas_item;
uniform float gabi=0.0;
float lightpatch(vec2 p,vec2 at,vec2 size){
	vec2 d=(p-at)/size;
	return exp(-dot(d,d)*1.9);
}
void fragment(){
	vec2 p=floor(UV*vec2(688.,384.));
	vec2 d=abs(p-vec2(344.,196.));
	float outside=max(d.x-243.,d.y-149.);
	float lamps=lightpatch(p,vec2(258.,72.),vec2(54.,65.))+lightpatch(p,vec2(494.,72.),vec2(54.,65.));
	float bread=lightpatch(p,vec2(185.,265.),vec2(93.,54.));
	float ref=lightpatch(p,vec2(445.,76.),vec2(60.,84.));
	float stalls=lightpatch(p,vec2(296.,145.),vec2(107.,83.))+lightpatch(p,vec2(385.,140.),vec2(83.,92.));
	float opening=lightpatch(p,vec2(344.,315.),vec2(65.,88.));
	float corners=smoothstep(-65.,4.,outside);
	float shade=clamp((.39+.15*corners-.42*lamps-.40*bread-.52*ref-.37*stalls)*gabi+.05*corners-.11*opening,0.,.53);
	COLOR=vec4(vec3(.015,.065,.19),shade*(1.-smoothstep(1.,10.,outside)));
}
"""
	shade.material=paint
	w.add_child(shade)
	return items
func house():
	b(0,0,688,384,"0b1826")
	for y in range(0,384,9):
		for x in range(0,688,18):
			var k=x+int(y/9.)%2*9
			if k>103 and k<580 and y>53 and y<345:continue
			linep(k,y,k+9,y+9,"122334");linep(k,y,k-9,y+9,"122334")
	frame(93,40,502,313,"402b2b","0d111f")
	b(99,48,490,77,"203536")
	for i in range(99,589,7):
		b(i,47,6,76,["325c61","345961","355c5d","335959"][rng.randi_range(0,3)])
		b(i+1,48,1,70,"91b28a36")
		b(i+1,rng.randi_range(55,93),1,13,"1b383755")
	strip(99,93,490,"976443","c69859","512c2d")
	for i in range(100,588,9):
		b(i,98,8,22,"654338");b(i+1,98,1,22,"92613f")
	plank(96,116,496,10)
	b(97,124,493,224,"908471")
	for j in range(10):
		for i in 22:
			var x=102+22*i
			var y=126+22*j
			var c=["bdb39e","c3b8a3","c9beaa","c5b69b","c8baa1"][rng.randi_range(0,4)]
			if (i+j)%2==0:c=Color(c).darkened(.05)
			b(x,y,21,21,c)
			b(x+1,y,19,1,"e3d8bf");b(x,y+1,1,19,"d5c9b0")
			b(x+1,y+20,19,1,"7e52402d");b(x+20,y+1,1,19,"84594129")
			speck(x+2,y+2,18,16,9,["90684422","fff1b83d","84604116"])
			if (j==9 or i==1 or i==20 or j==0) and not (i in [9,10,11,12] and j==9):
				b(x+2,y+2,17,17,"335e5d7f");b(x+3,y+3,15,15,c)
				for side in [-1,1]:
					for k in 4:
						b(x+10+side*(k+2),y+9+k%3,1,2,"80584295")
						b(x+9+k%3,y+10+side*(k+2),2,1,"80584295")
				oval(x+10,y+10,2,2,"496860")
				b(x+10,y+10,1,1,"edc582")
			if i%2 and j%2 and i not in [1,21]:
				for k in 3:b(x-1-k,y+k-2,1+2*k,1,"9a725c")
				b(x-2,y+1,3,1,"9a725c");b(x-1,y+2,1,1,"9a725c");b(x-1,y,1,1,"d0ac7e")
	for i in 12:
		b(100+i,124+i*2,490-i*2,2,"21172a%02x"%maxi(1,95-9*i))
		for r in [99+i,588-i]:b(r,124,1,221,"452430%02x"%(70-6*i))
	for j in ([] if night else [193,514]):
		for n in 38:
			var x=j+floori(n*.85)*(1 if j<300 else -1)
			for q in [0,27]:
				b(x+q,131+n*2,24,2,Color(1.,.83,.49,.18*(1.-n*.026)))
	for x in [95,582]:
		plank(x,43,11,305)
		for y in [49,116,238,337]:
			trim(x-1,y,13,9,"3c464a","8e8e77","252b32")
			dot(x+4,y+3)
	for x in [94,380]:
		plank(x,344,214,8)
		b(x+2,345,210,1,"e5a062")
	trim(308,344,72,9,"87664c","e1b576","573735")
	for x in range(311,378,4):b(x,347,2,4,"583c37")
	plank(94,40,500,8)
	b(102,48,484,4,"130f2180")
	for i in range(9):
		var d=2*i
		b(104,126+d,480,2,Color(.18,.08,.12,.17-i*.017))
		b(104,342-d,480,2,Color(.15,.04,.04,.13-i*.014))
	b(102,52,484,4,"150e222e")
	for x in [107,185,255,399,492,572]:plank(x,46,7,76)
	for x in [258,494]:
		b(x-1,45,3,19,INK)
		trim(x-3,61,7,6,"765234","e7be76","402e2f")
		oval(x,70,5,7,DARK)
		oval(x,70,4,6,"ffb94e");oval(x,70,3,4,"fff5b4")
		for k in 6:
			b(x-4-k,64+k,9+2*k,1,DARK)
			b(x-3-k,64+k,7+2*k,1,["83ba95","417c6e","3e7568","2a5755","1f4848","14323a"][k])
		b(x-10,69,21,2,"392832");b(x-9,70,19,1,SUN)
		bloom(x,74,31,32,"ffb640",.34)
		b(x-3,71,7,2,"fff7bd")
	runner()
func _draw():
	rng.seed=3423
	match part:
		"house": house()
		"back":
			pane(181,55,69)
			pane(504,55,69)
			for x in [181,504]:
				strip(x-2,53,73,WOOD,SUN,DARK)
				for k in range(5,66,5):b(x+k,58,3,1,"e2b370")
				for k in [0,67]:
					b(x+k,58,2,39,"4f302b")
			town_sign()
			archive()
			board()
			draw_set_transform(Vector2(0,-6))
			print_table()
			draw_set_transform(Vector2.ZERO)
			desk_fan()
		"live_flag":
			draw_set_transform(Vector2(-10,0))
			bandila()
			draw_set_transform(Vector2.ZERO)
			draw_set_transform(Vector2(0,-6))
			printer()
			draw_set_transform(Vector2.ZERO)
			blades()
		"desk": service()
		"rows":
			bench(175,238)
			bench(505,238)
		"forms":
			bench(493,304)
			forms()
		"live_guest": waiting(505,238)
		"live_clerk": office()
		"live_letter": gleam()
		"light":
			for lamp in [[283,132],[191,251]]:
				bloom(lamp[0],lamp[1]+10,31,23,"ffd15a",.30 if night else .08)
			if night:
				bloom(390,134,28,24,"80ceb8",.23)
				bloom(445,65,32,26,"ffb43f",.21)
				bloom(344,87,49,64,"ffcf64",.18)
			else:
				for x in [212,536]:bloom(x,84,48,44,"ffdfa9",.09)
func runner():
	b(298,181,94,165,"231b2e40")
	frame(299,180,90,165,"183b42","392735")
	frame(301,182,86,161,"215455","d79852")
	frame(305,184,78,157,"246060","daa05b")
	frame(311,185,66,150,"265956","f3c375")
	for x in [303,384]:
		for y in range(185,343,4):b(x,y,1,1,"ecb95d")
	for i in range(7):
		for x in [308,379]:
			var y=200+i*21
			rhomb(x,y,3,"b27a48");rhomb(x,y,2,"ffdb80");rhomb(x,y,1,"a05837")
			for dy in [-7,-4,4,7]:b(x,y+dy,1,1,"f7d181")
		for x in [318,369]:
			rhomb(x,y0(i),2,"689573");b(x,y0(i),1,1,"d8b880")
	for y in range(188,343,2):b(313,y,62,1,"191d350f")
	for y in [221,267,313]:
		for r in [14,13,10,9,4,2]:
			rhomb(344,y,r,"4d7b66" if r%2==0 and r!=2 else "265956")
		for s in [-1,1]:
			rhomb(344+s*17,y,2,"678969")
			rhomb(344,y+17*s,1,"678969")
			rhomb(344+s*23,y,1,"caab60")
	for x in range(301,388,3):b(x,344,1,2,"f4c780")
	b(306,339,76,1,"cc9858")
	for x in range(310,380,6):b(x,337,3,1,"ddaf67")
func y0(i):return 200+i*21
func town_sign():
	b(274,55,133,48,"16162a60")
	trim(273,53,134,45,"8a492b","e3ae68","482533")
	trim(275,55,130,40,"6b392b","fec579","351e27")
	frame(278,58,124,34,"183839","543324")
	frame(279,59,122,32,"124348","c38a49")
	b(281,61,118,1,"428077")
	for x in [277,401]:
		for y in [56,91]:dot(x,y)
	txt(341,69,"SAN ISIDRO","121c2c",2)
	txt(340,67,"SAN ISIDRO","cd935a",2)
	txt(340,66,"SAN ISIDRO","ffe8a0",2)
	for x in [293,387]:rhomb(x,86,2,"efac5c")
	txt(340,83,"BARANGAY HALL","eee2b6")
	for x in [304,376]:
		b(x,97,3,4,DARK)
	# Crown and two brass anchors.
	for i in 5:b(310+i*5,54-i,61-i*10,1,"bc7942")
	b(327,50,27,1,PALE)
func board():
	b(410,54,76,56,"12152560")
	plank(408,51,76,56)
	trim(411,54,70,50,"a46842","4d312a","eca764")
	b(413,56,66,35,"bc8651")
	speck(413,56,65,35,157,["562c324a","ffde8040","76452d3b"])
	notice(415,60,13,14,0);notice(416,77,18,12,1);notice(437,79,16,10,2)
	notice(458,60,18,12,2);notice(457,75,17,13,0)
	b(433,66,24,8,"6a3b2980")
	trim(410,91,72,14,"243e43","f5bc6b","502c26")
	txt(446,95,"RAKET BOARD","ffdf9d")
	for x in [408,480]:
		for y in [51,103]:
			frame(x,y,5,5,MID);dot(x+1,y+2)
func gleam():
	if phase in [1,2,3,4,5,6,18,19,20]:
		var sz=1 if phase in [1,6,18,20] else 3 if phase in [3,4,19] else 2
		var x=452 if phase<10 else 437
		var y=59 if phase<10 else 68
		bloom(x,y,sz*3,sz*3,"ffc759",.53)
		b(x-sz,y,sz*2+1,1,"ffe298");b(x,y-sz,1,sz*2+1,"fff3b5");b(x,y,1,1,"ffffff")
func archive():
	contact(113,151,68)
	b(114,68,76,58,"140f2277")
	plank(111,62,73,88)
	frame(115,66,65,52,"412b2a")
	strip(109,60,77,WOOD,SUN,"633626")
	for x in [112,179]:
		b(x,65,2,80,"bd7744");b(x+2,65,1,81,"4a2527")
		b(x-1,149,6,3,DARK)
	trim(119,67,57,14,"1a4244","cd8a50","301f23");txt(148,70,"MGA TALA","f9de9b")
	binders(117,99,6);papers(160,98,18,4)
	strip(114,98,67,WOOD,SUN,"482630")
	for x in [117,138]:
		trim(x,105,20,13,"c08747","efbd7c","815037")
		frame(x+4,108,11,6,"e0cf9e","8d5531")
		b(x+6,110,7,1,"82644d")
	binders(159,118,3)
	strip(113,117,69,WOOD,SUN,"63372c")
	for x in [115,148]:
		for y in [121,134]:drawer(x,y,32,13)
	strip(111,146,73,WOOD,SUN,DARK)
func print_table():
	contact(507,145,69)
	plank(507,119,68,25)
	frame(540,121,31,20,"432932")
	binders(542,141,4)
	drawer(510,121,28,20)
	strip(506,140,70,WOOD,SUN,DARK)
	top(503,111,76,10)
	papers(508,117,16,3)
func bandila():
	oval(236,144,12,3,"1d142b70");oval(236,142,9,3,I);oval(236,141,8,2,"875635")
	trim(232,136,9,6,"7f4b34","ecba65","482e31")
	b(234,74,4,63,DARK);b(235,74,2,62,"c48b48");b(235,76,1,56,"ffe699")
	oval(236,74,3,3,I);oval(236,74,2,2,"dda452");b(235,73,2,1,"fff1ae")
	for k in 38:
		var dy=roundi(sin(k*.25-phase*TAU/24.)*1.65*k/38.)
		var y=79+dy
		b(238+k,y,1,23,"201f33")
		b(238+k,y+1,1,10,"315793")
		b(238+k,y+11,1,11,"ce4335")
		if k<17:
			var d=floori(k*.64)
			b(238+k,y+1+d,1,21-d*2,"fff1cf")
		var f=sin(k*.36-phase*TAU/24.)*.14
		b(238+k,y+1,1,21,Color(1,.9,.65,f) if f>0 else Color(.06,.09,.19,-f))
	oval(244,90,2,2,"efad32")
	for j in 8:
		var d=Vector2.from_angle(j*PI/4.)*3.6
		b(244+roundi(d.x),90+roundi(d.y),1,1,"f8bd38")
	for xy in [[240,82],[240,97],[250,90]]:b(xy[0],xy[1],2,2,"e7ad3a")
func desk_fan():
	oval(198,185,14,3,"211a2e45")
	oval(198,184,11,3,I);oval(198,183,10,2,"456465")
	trim(195,160,7,24,"34645e","d4cda3","193647")
	b(196,175,4,2,"d89d59")
	oval(198,157,16,16,I);oval(198,157,15,15,"8ca6a1")
	oval(198,157,14,14,"1e3841")
func blades():
	for i in 4:
		var t=(phase*TAU/24.*2.25+PI*.5*i)
		for d in range(3,13):
			var a=Vector2.from_angle(t+d*.025)*d
			var z=1+int(d>5)+int(d>8 and d<12)
			oval(198+roundi(a.x),157+roundi(a.y),z,z,"589890" if d<12 else "8cb8ac")
	for i in 12:
		var a=Vector2.from_angle(i*TAU/12.)*14
		linep(198,157,198+roundi(a.x),157+roundi(a.y),"dfeece45")
	oval(198,157,4,4,"20333a");oval(198,157,3,3,"d2a05c");b(197,155,3,2,"ffebbb")
func service():
	contact(272,188,143,13)
	plank(272,154,144,34)
	for x in [275,399]:
		trim(x,160,14,25,"693731","e6a455","49222a")
		for a in range(3,13,3):b(x+a,162,1,20,"ba7043")
		for y in [159,182]:strip(x-1,y,16,MID,"ffc771","703731")
	for x in [290,359]:
		trim(x,161,39,23,"7f442d","d68e4f","593028")
		frame(x+3,164,33,17,"75402c","4f2928")
		b(x+4,165,31,1,"b57340")
		for i in [-1,1]:
			var k=x+19+i*10
			rhomb(k,172,2,"cb8743")
			b(k-2,172,5,1,"e5a85d")
		rhomb(x+19,172,5,"46282a");rhomb(x+19,172,4,"d08e54")
		rhomb(x+19,172,3,"844331");rhomb(x+19,172,1,"ffd373")
	strip(270,184,148,WOOD,"bb713f",DARK)
	top(267,146,154,15)
	strip(267,158,154,MID,"efb563","60302c")
	trim(307,146,67,12,"35625b","5d8a6e","12333c")
	penjar(302,155);book(317,144)
	stamp(359,155)
	# brass desk bell
	oval(405,155,6,2,DARK);oval(405,153,4,3,"e89c42")
	b(403,151,3,2,"fff2b4");b(404,149,3,1,I)
	seal(344,173)
func office():
	lamp(283,154)
	b(378,148,20,3,"193646")
	trim(384,139,7,10,"526171","91a6a1","2f3244")
	trim(370,122,34,23,"263546","839493","17192b")
	frame(372,124,30,17,"1f535e")
	b(373,125,28,2,"729b92")
	for i in range(4):
		b(375,129+i*3,3,1,["f6b156","83dfca","e87d46","9fe1cf"][i])
		b(380,129+i*3,10+i%3*3,1,"75baae")
	if phase%8<5:b(394,137,2,2,"e9ffdf")
	b(399,142,2,1,"a0ffbb")
	trim(370,151,25,6,"415363","879795",DARK)
	for x in range(372,393,3):
		for y in [152,154]:b(x,y,2,1,"b9c8b7")
	# Landline and receiver
	trim(404,136,14,12,"485267","9ba79d","262338")
	for i in range(3):
		for j in range(3):b(409+i*3,139+2*j,2,1,"d7cfaa")
	trim(402,134,6,15,"283947","8facae","1c1b2a")
	for y in [133,144]:trim(401,y,8,6,"425468","95b7b2","1c2533")
	for j in 5:b(409+j*2,148+j%2,2,1,"372f39")

func bench(x,y):
	oval(x+3,y-2,50,6,"20162932")
	b(x-43,y-8,90,10,"2f1c2e36")
	for side in [-1,1]:
		var a=x+side*38
		oval(a,y,7,2,"1b1a303f")
		trim(a-3,y-16,6,16,"43505d","9da99c","282539")
		trim(a-5,y-3,10,4,"606966","a99474","312d38")
	trim(x-44,y-14,88,7,"515d63","b7bba5","363343")
	for k in [-1,0,1]:
		var u=x+k*30
		trim(u-13,y-34,27,23,"35556a","b0b6a2","293945")
		b(u-12,y-35,25,2,I)
		b(u-11,y-34,23,2,"a3b9a9")
		trim(u-11,y-32,23,18,"25606e","6b9d9b","223d50")
		b(u-9,y-30,19,3,"347482")
		for d in range(-5,6,5):
			b(u+d,y-27,1,8,"1a4958");b(u+d+1,y-27,1,7,"497983")
			b(u+d,y-26,1,1,"669398")
		for j in 3:
			var w=11+j
			b(u-w-1,y-18+j*2,2*w+3,3,I);b(u-w,y-18+j*2,2*w+1,3,["3a7380","4d8e92","69a39f"][j])
		b(u-13,y-12,27,2,"283e51")
		b(u-11,y-13,23,1,"9fc1af")
		b(u-9,y-9,18,1,"98aaa4")
	for a in [x-45,x+45]:
		trim(a-2,y-20,5,13,"4a5b6a","d1c5a0","343543")
		trim(a-3,y-23,7,9,WOOD,SUN,"4a2826")
func waiting(x,y):
	oval(x,y,14,3,"1b172a50")
	for d in [0,1]:
		var u=x+d*11-5
		trim(u-5,y-17,10,10,"424059","736372","292337")
		trim(u-4,y-9,8,8,"d89168","f6bc87","8c513e")
		b(u-3,y-7,6,3,"ffe4ac");b(u-3,y-10,6,1,"685e71")
		trim(u-5,y-4,10,6,"523535","89664a","221828")
		b(u-3,y-1,7,1,"bc9971")
	var blink=phase==15
	draw_texture_rect_region(Walk.ART,Rect2(x-32,y-57,64,41),Rect2((37 if blink else 32)*64,12*64,64,41))
	var p=y-26-int(phase>=8 and phase<=16)
	trim(x-9,p,19,12,"ebdeb5","fff4d2","ae926d")
	for k in [2,5,7]:b(x-6,p+k,9 if k==2 else 12,1,"8b7771")
	for d in [-1,1]:
		var u=x+d*10
		b(u-1,p+3,3,6,I);frame(u-3,p+4,7,6,"d58a56");b(u-2,p+5,5,2,"ffcb93");b(u-1,p+7,3,1,"efaf79")
func forms():
	contact(120,306,110,12)
	for x in [123,212]:
		trim(x,280,13,27,WOOD,SUN,"3f2426")
		b(x+3,288,4,15,"ac6038");strip(x-1,303,15,WOOD,"ab6737",I)
	plank(128,278,91,22)
	trim(134,282,80,16,"16494b","ddad64","3a2927")
	txt(174,287,"MGA FORM","ffe3a0")
	for x in [141,206]:rhomb(x,290,2,GOLD)
	top(118,264,112,18)
	trim(124,258,28,17,"27474a","836d52","2c2430")
	for j in range(3):
		trim(126,254+j*6,24,8,["ebb96f","a2c3b3","f1deb4"][j],"ffffc9","493734")
		b(128,256+j*6,17-j*3,1,"9b7454")
		b(125,259+j*6,26,3,"52312c");b(126,259+j*6,24,1,"d9934a")
	penjar(160,273)
	lamp(191,272)
	trim(168,266,20,11,"fff0bf","fff4d0","a57b60")
	b(170,268,9,1,"b6593e")
	for j in [270,272,274]:b(170,j,16,1,"a89379")
	linep(182,276,189,269,I);linep(183,276,190,269,"4792a0")
	b(182,276,2,1,GOLD)
	papers(202,274,22,3)
	trim(201,260,22,8,"eee0b9","fff4cf","ad915e")
	b(203,262,10,1,"558789");b(203,264,15,1,"8a7466")
