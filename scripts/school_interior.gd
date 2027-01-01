extends "res://scripts/interior_art.gd"
var room_id
var key
var wall
var other
var host
var guest_id=12
const D=preload("res://scripts/district_data.gd")
const ACCENTS=["256059","894636","205571","826027","57436a"]
const WALLS=["4a7169","865943","476678","876949","605470"]
const COLORS=["e07348","d69d40","4a8e70","537b9b","904955","dec477"]
const SHORT=[["TANGGAPAN","KLINIKA","GABAY","MGA GURO","KANTINA"],["AKLATAN","FILIPINO","KASAYSAYAN","MATEMATIKA","BASAHAN"],["AGHAM","KOMPYUTER","SINING","MUSIKA","HALAMANAN"],["PAGLULUTO","PAG-AAYOS","PANANAHI","NEGOSYO","PALAKASAN"],["PAHAYAGAN","MGA TALA","SAMAHAN","PAGMAMASID","RADYO"]]
var hall=false
var level
var wood_floor
var title

static func present(w,id):
	var layer=new()
	layer.room_id=id
	layer.hall=D.hall(id)
	layer.level=int(id.right(1)) if layer.hall else int(id.left(1))
	layer.key=layer.level*100 if layer.hall else int(id)
	layer.title="SAN ISIDRO" if layer.hall else D.ROOMS[id][0].to_upper()
	layer.wall=WALLS[layer.level-1]
	layer.seat=ACCENTS[layer.level-1]
	if layer.key==305:layer.wall="54705d";layer.seat="28604c"
	if layer.key==504:layer.wall="34395b";layer.seat="2b3c67"
	layer.seat_hi=Color(layer.seat).lightened(.16)
	layer.wood_floor=layer.key in [103,104,201,202,203,204,205,303,304,305,402,403,501,502,503,504,505]
	layer.z_index=-10
	w.add_child(layer)
	var shade=ColorRect.new()
	shade.name="Oras"
	shade.size=Vector2(688,384)
	shade.z_index=480
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""
shader_type canvas_item;
uniform float gabi=0.;
uniform vec2 fixtures=vec2(248.,440.);
float pool(vec2 p,vec2 loc,vec2 extent){
	vec2 r=(p-loc)/extent;
	return exp(-dot(r,r)*1.7);
}
void fragment(){
	vec2 p=floor(UV*vec2(688.,384.));
	vec2 d=abs(p-vec2(344.,195.));
	float f=max(d.x-230.,d.y-141.);
	float lit=.40*(pool(p,vec2(fixtures.x,78.),vec2(92.,101.))+pool(p,vec2(fixtures.y,78.),vec2(92.,101.)));
	lit+=.19*pool(p,vec2(344.,142.),vec2(90.,120.));
	lit+=.28*(pool(p,vec2(205.,191.),vec2(106.,85.))+pool(p,vec2(484.,191.),vec2(106.,85.)));
	float c=smoothstep(-65.,18.,f);
	COLOR=vec4(.015,.042,.16,clamp(.075*c+gabi*(.37+.12*c-lit),0.,.51));
}"""
	if layer.hall:mat.set_shader_parameter("fixtures",Vector2(211,475))
	shade.material=mat
	w.add_child(shade)
	return [layer]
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
		b(i,47,6,76,Color(wall).lightened(rng.randf_range(0.,.06)))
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
	for j in ([] if night else [161,476]):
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
	for x in [107,235,446,572]:plank(x,46,7,76)
	for x in ([] if hall else [248,440]):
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
	if wood_floor:parquet()
	if not hall:doormat()
func bandila():
	oval(236,144,12,3,"1d142b70");oval(236,142,9,3,I);oval(236,141,8,2,"875635")
	trim(232,136,9,6,"7f4b34","ecba65","482e31")
	b(234,74,4,63,DARK);b(235,74,2,62,"c48b48");b(235,76,1,56,"ffe699")
	oval(236,74,3,3,I);oval(236,74,2,2,"dda452");b(235,73,2,1,"fff1ae")
	for k in 28:
		var dy=roundi(sin(k*.25-phase*TAU/12.)*1.65*k/38.)
		var y=79+dy
		b(238+k,y,1,23,"201f33")
		b(238+k,y+1,1,10,"315793")
		b(238+k,y+11,1,11,"ce4335")
		if k<15:
			var d=floori(k*.72)
			b(238+k,y+1+d,1,21-d*2,"fff1cf")
		var f=sin(k*.36-phase*TAU/12.)*.14
		b(238+k,y+1,1,21,Color(1,.9,.65,f) if f>0 else Color(.06,.09,.19,-f))
	oval(244,90,2,2,"efad32")
	for j in 8:
		var d=Vector2.from_angle(j*PI/4.)*3.6
		b(244+roundi(d.x),90+roundi(d.y),1,1,"f8bd38")
	for xy in [[240,82],[240,97],[250,90]]:b(xy[0],xy[1],2,2,"e7ad3a")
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
		trim(u-11,y-32,23,18,seat,"6b9d9b","223d50")
		b(u-9,y-30,19,3,seat_hi)
		for d in range(-5,6,5):
			b(u+d,y-27,1,8,Color(seat).darkened(.25));b(u+d+1,y-27,1,7,seat_hi)
			b(u+d,y-26,1,1,"669398")
		for j in 3:
			var w=11+j
			b(u-w-1,y-18+j*2,2*w+3,3,I);b(u-w,y-18+j*2,2*w+1,3,[seat,seat_hi,Color(seat_hi).lightened(.16)][j])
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
	var blink=phase==(guest_id+3)%12
	draw_texture_rect_region(Walk.ART,Rect2(x-32,y-57,64,41),Rect2((37+4*Walk.MOODS[guest_id] if blink else 32)*64,guest_id*64,64,41))
	var p=y-26-int(phase>=8 and phase<=16)
	if guest_id in [14,19]:
		trim(x-12,p+2,25,12,"855037","df9c60","472929")
		b(x-11,p+6,23,2,"683531");frame(x-2,p+5,5,5,GOLD)
		for d in [-1,1]:
			var q=x+d*10
			trim(q-3,p,7,6,"c38058","f4ba70","794331")
		return
	trim(x-9,p,19,12,"ebdeb5","fff4d2","ae926d")
	for k in [2,5,7]:b(x-6,p+k,9 if k==2 else 12,1,"8b7771")
	for d in [-1,1]:
		var u=x+d*10
		b(u-1,p+3,3,6,I);frame(u-3,p+4,7,6,"d58a56");b(u-2,p+5,5,2,"ffcb93");b(u-1,p+7,3,1,"efaf79")
func number(x,y,digit,c,s=1):
	var bits=["0e11131519110e","040c040404040e","0e11010204081f","1e01010e01011e","02060a121f0202","1f10101e01011e","0e10101e11110e","1f010204080808","0e11110e11110e","0e11110f01010e"][digit]
	for j in 7:
		var m=bits.substr(j*2,2).hex_to_int()
		for i in 5:
			if m&(16>>i):b(x+s*i,y+s*j,s,s,c)
func wall_clock(x,y):
	oval(x+1,y+2,14,14,"23162860")
	for r in [[14,I],[13,"c89954"],[11,"58312a"],[10,"ffedbd"]]:oval(x,y,r[0],r[0],r[1])
	for i in 12:
		var p=Vector2.from_angle(i*PI/6.)*8.
		b(x+roundi(p.x),y+roundi(p.y),1,1,"604132")
	linep(x,y,x-5,y-4,DARK);linep(x,y,x+3,y-6,DARK)
	var t=Vector2.from_angle(floori(phase/4.)*TAU/60.)*6
	linep(x,y,x+roundi(t.x),y+roundi(t.y),"b4452f");b(x,y,1,1,I)

func _draw():
	rng.seed=1800+key
	house()
	if hall:
		corridor()
		return
	class_wall()
	if level==1:services()
	elif level==2:lessons()
	elif level==3:studios()
	elif level==4:skills()
	else:clubs()
func numerals(x,y,n,c,z=1):
	var t=str(n)
	for i in t.length():number(x+i*6*z,y,int(t[i]),c,z)
func rug(x,y,w,h,tone):
	var a=x-int(w*.5)
	frame(a,y,w,h,tone,I)
	frame(a+2,y+2,w-4,h-4,tone,"dda75c")
	frame(a+6,y+6,w-12,h-12,Color(tone).lightened(.043),"d7a65b")
	for j in range(a+9,a+w-7,8):
		for m in [3,h-5]:b(j,y+m,2,2,"edd184")
	for d in [-1,1]:
		for m in range(13,h-10,12):rhomb(x+d*(int(w*.5)-11),y+m,2,"dba960")
	for j in range(a+15,a+w-10,17):rhomb(j,y+int(h*.5),3,Color(tone).lightened(.18))
func doormat():
	rug(344,313,76,26,seat)
	for j in [0,1,2]:rhomb(344,326,8-j*3,[GOLD,seat,"ffc17b"][j])
	for dx in [-22,-16,16,22]:rhomb(344+dx,326,2,PALE)
func lamp_glow(x,y):
	lamp(x,y)
	bloom(x,y-10,32,27,"ffcd61",.4 if night else .11)
func fan(x,y):
	oval(x+1,y+1,16,16,"22182f55")
	oval(x,y,15,15,I);oval(x,y,14,14,"889f96");oval(x,y,13,13,"23343c")
	for k in 4:
		for d in range(3,12):
			var p=Vector2.from_angle(phase*PI/8.+k*PI*.5+d*.026)*d
			var q=3 if d>=6 and d<11 else 2
			oval(x+roundi(p.x),y+roundi(p.y),q,q,"6a9792")
	for i in 12:
		var p=Vector2.from_angle(i*PI/6.)*13
		linep(x,y,x+roundi(p.x),y+roundi(p.y),"f6eece4a")
	oval(x,y,3,3,DARK);oval(x,y,2,2,SUN)
func green(x,y,style=0):
	oval(x+1,y,14,3,"2d1e3069")
	for i in 9:
		var d=(i%2)*2-1
		var u=x+d*(10-i)+roundi(sin(phase*PI/6.+x+i))
		var v=y-19-i*2-(x+i)%4
		linep(x,y-7,u,v,"253a2d")
		for j in 8:
			var p=u+d*int(j*.46)
			var a=mini(3,mini(j,7-j))
			b(p-a-1,v-j,a*2+3,1,"183630")
			b(p-a,v-j,a*2+1,1,["498747","719951","39805d","7a9c4a"][i%4])
			b(p,v-j,1,1,"b1bd62")
		if style and i%3==0:
			oval(u,v-5,4,3,"553041");oval(u,v-6,3,3,"e2873b" if style==2 else "c55275");b(u-1,v-7,3,2,"ffe289")
	for i in 11:
		var r=6+int(i/4.)
		b(x-r,y-1-i,2*r+1,1,DARK);b(x-r+1,y-1-i,2*r-1,1,"ac6039")
		b(x-r+2,y-i-1,2,1,"e4965b");b(x+r-3,y-i-1,2,1,"733d2f")
	trim(x-10,y-15,21,6,"b1643d","f2c083","6d332a")
	b(x-6,y-6,13,1,PALE)
func bay(x,y,w):
	var glass=["b7dfd2","88beb2","699b85"]
	frame(x,y,w,53,"613830")
	for u in range(x+3,x+w-3,1):
		var h=roundi(8+4*sin(u*.15))
		b(u,y+3,1,43,"193055" if night else glass[0])
		b(u,y+25-h,1,h+20,"16293a" if night else glass[1])
		b(u,y+35-h,1,h+10,"1c3641" if night else glass[2])
		if u%9==0 and night:b(u,y+19+u%5,1,1,"ffedac")
	for i in range(4,w-4,11):
		b(x+i,y+3,2,43,"513c34");b(x+i,y+4,1,41,"895e41")
	for i in [17,32]:b(x+3,y+i,w-6,2,"574435")
	strip(x-3,y-2,w+6,WOOD,SUN,DARK);strip(x-3,y+45,w+6,MID,PALE,DARK)
	for d in [0,1]:
		for k in range(2,47):
			var r=5+int(abs(29-k)*.26)
			var a=x+w-r if d else x
			b(a,y+k,r,1,seat);b(a+1,y+k,1,1,"f8cd9b55");b(a+4,y+k,2,1,"29142a55")
		b(x+w-7 if d else x-1,y+30,8,3,SUN)
func corridor():
	b(107,47,475,88,"452c2a")
	for i in range(108,580,9):
		b(i,49,8,71,wall);b(i+1,49,1,70,"ffdda630")
	plank(107,116,475,19)
	strip(106,132,476,WOOD,SUN,I)
	for ix in range(1,6):
		var x=170+87*(ix-1)
		if ix<5:
			bay(x+32,77,23)
		trim(x-30,74,60,65,"8d482c","efb464","4b282c")
		for d in [-1,1]:
			var a=x+d*13
			trim(a-12,79,24,55,"7e492f","bd7950","371e2b")
			frame(a-9,82,18,27,"264349")
			for k in range(2):
				for l in range(3):b(a-8+8*k,83+8*l,7,7,"294859" if night else ["95b9aa","719e95","648e84"][l])
			trim(a-9,112,18,18,"74412f","4c252d","d0884f")
			b(a-6,115,12,12,"904f34")
			b(a-d*9,111,2,7,GOLD)
		strip(x-31,134,62,WOOD,SUN,I)
		trim(x-34,62,69,16,seat,"f3b567",I)
		txt(x,67,SHORT[level-1][ix-1],"fff2be")
		trim(x-15,49,30,15,"382929","dca957","1e2029")
		numerals(x-8,53,key+ix,PALE)
		b(x-28,139,56,4,"35223350")
		for k in range(4):b(x-4+k,150+k,9-2*k,1,"a16c3b")
	for x in [120,566]:
		trim(x-11,56,22,64,seat,"f1bd79",I)
		txt(x,63,"F",PALE,2);number(x-5,84,level,GOLD,2)
		b(x-6,106,13,1,SUN)
	for j in [0,1]:
		var x=265+158*j
		contact(x-37,232,74)
		for l in range(4):
			var a=x-38+l*19
			trim(a,178,20,54,seat,"b6c3ae","162b39")
			trim(a+2,180,16,47,seat_hi,"506266","9ba890")
			b(a+4,183,11,5,X);b(a+6,185,6,1,"836151")
			for n in [191,194,197,217,220]:b(a+5,n,10,1,"233343")
			b(a+4,204,2,8,I);b(a+5,205,2,5,GOLD)
		strip(x-39,175,79,seat,"b1c4b7",I)
		green(205+j*278,230,j)
		if (j==1 and level<5) or (j==0 and level>1):stairs(151+j*386,level+2*j-1,j==1)
		else:
			display_nook(151+386*j,254)
	rug(344,197,78,54,seat)
	seal(344,217)
	txt(344,235,"SAN ISIDRO",PALE)
	for x in [225,464]:bench(x,312)
	guest_id=[12,19,21,14,8][level-1]
	waiting(225 if level%2 else 464,312)
	green(142,313,2);green(546,313,1)
func display_nook(x,y):
	drawers(x-35,y,71,35)
	panel(x-34,y-81,68,49,"ad714a")
	for ix in 3:notice(x-28+19*ix,y-64+ix%2*4,16,20,ix)
	label_strip(x,y-80,"BALITA" if level==1 else "PISTA",seat)
	papers(x-25,y-32,21,3);penjar(x+18,y-32)
func stairs(x,dest,up):
	contact(x-33,263,66)
	frame(x-33,185,66,77,"201e2d")
	for j in range(9):
		var w=24+j
		var y=198+7*j
		var t=j if up else 8-j
		b(x-w,y,2*w,7,Color("574840").lightened(.017*t))
		b(x-w,y+1,2*w,4,Color("7e776b").lightened(.053*t))
		b(x-w,y+4,2*w,1,"eac88e")
		for d in [-1,1]:
			var a=x+d*w
			b(a-2,y-4,5,11,"252234");b(a-1,y-3,3,10,"94603f");b(a,y-3,1,8,"e7ac5f")
			if j in [0,8]:
				trim(a-4,y-7,9,13,"865331",SUN,I);oval(a,y-8,4,4,DARK);oval(a,y-9,3,3,SUN)
	trim(x-36,178,72,17,seat,"f2ce90",I)
	txt(x-9,183,"AKYAT" if up else "BABA",X)
	txt(x+15,183,"F",GOLD);number(x+19,183,dest,GOLD)
func class_wall():
	if key not in [103,201,303,402,405,502,504]:bay(145,57,84)
	if key not in [201,203,204,205,303,402,501,502,503,504]:bay(462,57,84)
	if key not in [401,504,105]:
		draw_set_transform(Vector2(-119,-3))
		bandila()
		draw_set_transform(Vector2.ZERO)
	if key!=504:
		if key in [102,103]:wall_clock(563,72)
		else:fan(563,72)
	panel(258,52,172,66,"1a4141" if key!=504 else "213757")
	speck(267,59,151,50,65,["ffffff0c","d4f5d91a"])
	trim(268,60,31,15,seat,"d6b988",DARK)
	numerals(275,64,key,"ffe4a6")
	txt(361,64,title,"ffefbe",1)
	b(268,78,152,1,"a0bea85d")
	var sayings={101:"SAN ISIDRO",102:"KALUSUGAN",103:"KUMUSTA KA",104:"ARALIN",105:"MERYENDA",201:"HIRAM AT SAULI",202:"MGA ALAMAT",203:"SAN ISIDRO",204:"PAMASAHE",205:"PAGBASA",301:"TUBIG SA ILOG",302:"DIGITAL NA TALA",303:"ANG PALENGKE",304:"ENSAYO",305:"KALAMANSI",401:"SUMAN",402:"GAWAING KAHOY",403:"BANDERITAS",404:"PUHUNAN AT KITA",405:"KOPONAN",501:"BALITANG BAYAN",502:"ARKIBO",503:"PISTA SA PLAZA",504:"MGA BITUIN",505:"NASA ERE"}
	var line=sayings[key]
	var scale_txt=2 if line.length()<=11 else 1
	txt(344,87 if scale_txt==2 else 91,line,("ffb8a4" if phase<9 else "e77a66") if key==505 else "ace3c8",scale_txt)
	for x in [271,416]:rhomb(x,94,2,GOLD)
	strip(256,115,176,WOOD,SUN,I)
	b(400,113,13,2,"d9af6e");b(379,113,8,2,"ece8cd")
	if key==504:
		for x in [114,453]:
			panel(x,53,119,62,"1a2a49")
			speck(x+7,61,105,46,42,["83aec0","d4d4ad","c3cabd"])
			var stars=[[18,85],[36,96],[54,78],[72,80],[90,100]] if x<200 else [[20,74],[34,79],[44,90],[61,91],[84,78],[96,95],[71,102],[61,91]]
			for k in stars.size():
				var a=x+stars[k][0]
				var sy=stars[k][1]
				if k:linep(x+stars[k-1][0],stars[k-1][1],a,sy,"5b95aa")
				rhomb(a,sy,1+int(phase==k*2),"fff3be")

func chair(x,y):
	oval(x+1,y,19,4,"26172843")
	for a in [x-12,x+9]:
		trim(a,y-17,5,19,WOOD,SUN,DARK)
	trim(x-16,y-19,33,10,"8d472d","f6be79","4d2727")
	trim(x-14,y-24,29,12,seat,"c79155","402530")
	b(x-11,y-21,23,2,seat_hi)
	dot(x-12,y-17);dot(x+10,y-17)
func seatpair(x,y):
	for u in [x-36,x+36]:chair(u,y+15)
func filled(x,y,w,mode,rows=2):
	if y<155:
		x=148 if x<300 else 436
		w=108
	shelf_case(x,y,w,rows)
	for j in rows:
		for i in range(int((w-10)/32.)):
			var u=x+6+i*32
			var v=y-6-j*21
			match mode:
				"read":
					if (i+j+int(x/10.))%3:binders(u,v,4)
					else:papers(u,v,27,4)
				"files":
					trim(u,v-16,30,16,"b48652","f9d18f","744839");b(u+2,v-14,26,1,"79432f")
					frame(u+6,v-11,18,8,X,"654031");b(u+10,v-8,10,1,"86533b")
				"med":
					for k in 3:vial(u+4+k*10,v,10+(k+j)%3*3,k+j)
				"fabric":
					for k in 4:trim(u,v-4*(k+1),30,5,COLORS[(k+j+2*i)%6],"ffe29b","4c3031")
				"wins":trophy(u+14,v,1+(i+j)%3)
				"plants":b(u+7,v-9,18,8,"985536");oval(u+16,v-12,9,6,"62964e")
func vial(x,y,h,i):
	var color=COLORS[i%6]
	trim(x-4,y-h,9,h,color,"dddbaa","3e3234")
	b(x-2,y-h-3,5,4,I);b(x-2,y-h-2,5,2,"f6d891");b(x-3,y-8,7,4,"eee8d3");b(x-2,y-6,4,1,color)
func reading(x,y,k=0):
	table(x,y,129)
	book(x-16,y-42)
	papers(x+27,y-30,28,3+k%2)
	if k%2:penjar(x-40,y-32)
	else:lamp_glow(x-46,y-33)
	seatpair(x,y)
func suite(x,y,z=1):
	table(x,y,141);display_unit(x+34,y-37,z)
	book(x-30,y-41);lamp_glow(x-53,y-32);penjar(x+5,y-32)
	drawer(x+12,y-21,47,15)
func couch(x,y):
	contact(x-59,y,118)
	for u in [-51,45]:trim(x+u,y-10,7,12,WOOD,SUN,I)
	trim(x-59,y-35,118,30,seat,"e0ae6d","202334")
	for i in 3:
		trim(x-52+35*i,y-31,35,20,seat_hi,"dcb479","263640")
		trim(x-52+35*i,y-12,35,8,seat,"afc0a2","283138")
		for d in [-41,-30]:dot(x+d+35*i,y-23)
	for a in [-59,51]:trim(x+a,y-20,9,16,WOOD,SUN,I)
func corner(x,y):
	drawers(x-51,y,102,32);papers(x-42,y-31,29,3);binders(x+5,y-31,5)
func service_desk(x,y,s):
	suite(x,y)
	label_strip(x,y-21,s,seat)
func services():
	match key:
		101:
			filled(155,148,139,"files")
			corner(490,146)
			service_desk(212,221,"PAGPAPATALA")
			table(484,219,136)
			penjar(518,184);papers(431,188,28,4);notice(471,174,33,17,0);stamp(535,188)
			label_strip(484,198,"MGA FORM",seat)
			for x in [211,484]:bench(x,301)
			waiting(211,301)
			green(132,306,1);cooler(554,305)
		102:
			filled(151,148,138,"med")
			filled(408,148,138,"med")
			service_desk(210,222,"KLINIKA")
			bench(214,301);cooler(137,304)
			rug(482,174,159,141,"577677")
			cot(466,289)
			drawers(514,223,41,32);vial(532,191,13,2);vial(545,191,11,3)
			green(547,304)
		103:
			landscape(160,60,76,42)
			corner(490,145)
			rug(207,184,158,131,"46665e");couch(208,212)
			table(209,272,102);book(181,230);cup(242,241)
			armchair(171,306);armchair(241,306)
			service_desk(481,221,"GABAY")
			couch(476,304);green(562,304,1)
		104:
			corner(201,146);filled(409,147,138,"read")
			suite(208,214);chair(208,230)
			reading(484,215)
			reading(209,297,1)
			drawers(408,301,138,35);phone(514,269);papers(469,270,21,5)
			draw_set_transform(Vector2(-106,151));printer();draw_set_transform(Vector2.ZERO)
			green(130,311,2)
		105:
			kitchen(190,147);filled(413,147,137,"med")
			table(209,225,156)
			glass_box(138,194);coins(247,195,4);vial(264,195,14,3);vial(276,195,12,1)
			label_strip(210,205,"MERYENDA",seat)
			for p in [[483,214],[209,300],[483,300]]:
				var x=p[0];var y=p[1]
				table(x,y,127);plate(x-26,y-32);cup(x+49,y-36);plate(x+23,y-32)
				seatpair(x,y)
			green(131,306,2);cooler(563,308)
func cooler(x,y):
	oval(x,y,15,3,"27213952")
	trim(x-11,y-34,23,34,"dcd8b6","ffefc6","8b887d")
	frame(x-9,y-30,19,17,"22354c")
	for j in 2:
		trim(x-7+8*j,y-29,7,6,"cb5b3c" if not j else "428dd0",X,I);b(x-5+8*j,y-23,3,3,"d7f6ec")
	trim(x-12,y-36,25,5,"427486","94c3c9",I)
	trim(x-8,y-54,17,19,"377ca9","8dc5e0","264272")
	for k in range(3):b(x-9,y-51+5*k,19,2,"6db9d3")
	b(x-5,y-52,2,14,"bef5f284")
	b(x+1,y-38-phase,2,2,"d1faff")
	b(x-6,y-9,12,2,"867869")
func cot(x,y):
	contact(x-31,y,63,23)
	for j in [-1,1]:
		var a=x+j*28
		trim(a-3,y-95,7,96,"668690","c2d2c8","354355")
		oval(a,y,5,5,I);oval(a,y,2,2,"a6c5be")
	trim(x-31,y-109,63,23,"82999a","e6efd2","40515d")
	trim(x-28,y-98,57,89,"f8f2d5","fffcd9","acb4a7")
	trim(x-21,y-94,43,18,"faf5dd","fffce1","c7cebe")
	trim(x-28,y-69,57,59,"468b91","92c7b5","2f5e70")
	b(x-26,y-67,53,7,"afd9be");b(x-23,y-58,3,42,"6ca4a6")
	for j in [-1,1]:
		trim(x+27*j-2,y-59,6,35,"9fa79b","ebe7d3","384351")
	trim(x-32,y-22,65,16,"9cadad","dfe8cf","486371")
	b(x-4,y-15,9,2,seat);b(x-1,y-18,3,8,seat)
	trim(x-51,y-121,5,108,"759198",X,I);b(x-50,y-122,22,3,I)
	trim(x-40,y-119,12,21,"d6eee1","fbf8d9","76999b");b(x-38,y-110,8,10,"7eb6c5")
	linep(x-35,y-98,x-29,y-70,"e6e6d0")
func cup(x,y):
	oval(x+5,y-4,4,3,"f5d797");oval(x+5,y-4,2,1,WOOD)
	trim(x-5,y-10,11,11,"e4d5a1","fff5d6","a77954");b(x-3,y-9,7,2,"48272a")
func plate(x,y):
	oval(x,y,16,7,I);oval(x,y,15,6,"eee6ca");oval(x,y,12,5,"bcbea9")
	oval(x-4,y-1,7,4,"fff8df")
	for j in 3:oval(x+4+j*2,y-3+j*2,4,2,["7c4131","c8863c","59813e"][j])
func glass_box(x,y):
	trim(x,y-38,91,39,"29444a","90bbbb","362630")
	for k in 2:
		for j in range(5):
			var a=x+10+17*j;var d=y-24+17*k
			if k:oval(a,d,7,4,"c47d33");oval(a-1,d-2,6,3,"ffca6f");b(a-3,d-4,4,1,X)
			else:oval(a,d,7,4,"427348");oval(a-1,d-3,5,5,["dc5141","efad2f","e9bb3c"][j%3]);b(a-3,d-6,3,2,PALE)
		strip(x+2,y-22+17*k,87,WOOD,SUN,I)
	for a in [x+15,x+60]:
		for j in 4:linep(a+j,y-35,a-11+j,y-3,"ffffff26")
func kitchen(x,y):
	drawers(x-64,y,128,35)
	for a in [x-51,x-13]:
		b(a,y-40,31,6,I)
		trim(a+2,y-53,27,17,"758390","e8e3c8","374452")
		b(a+5,y-51,4,13,"c1cccc");b(a,y-54,31,2,"455565")
		oval(a+15,y-55,14,3,"c6d2cc");b(a+13,y-60,6,4,I)
		for j in range(3):
			var s=(j*4+phase)%12
			b(a+12+roundi(sin(s*.6)*3),y-61-s,3,3,Color(1.,1.,.9,.47-.035*s))
	vial(x+31,y-35,15,2);vial(x+45,y-35,13,0)

func lesson(x,y,k):
	table(x,y,71)
	if k==0:book(x-22,y-42);penjar(x+20,y-32)
	elif k==1:papers(x-24,y-33,23,3);book(x,y-42)
	else:
		notice(x-22,y-44,32,15,1)
		linep(x+18,y-28,x+25,y-43,I);linep(x+19,y-28,x+26,y-43,"ffc256")
	chair(x,y+15)
func lessons():
	if key==201:
		for x in [150,402]:filled(x,148,140,"read",3)
		service_desk(211,222,"HIRAMAN")
		reading(480,214)
		reading(209,299)
		reading(480,299,1)
	elif key==205:
		filled(410,150,139,"read",3)
		rug(210,182,168,135,seat)
		couch(209,208);guest_id=21;waiting(209,208)
		table(207,270,116);papers(167,237,26,4);book(207,230)
		armchair(177,306);armchair(242,306)
		reading(483,218)
		reading(483,299)
		green(135,151,2)
	else:
		filled(157,146,137,"read")
		match key:
			202:
				corner(490,148);b(478,114,17,3,seat)
			203:
				landscape(436,63,107,53)
				plank(436,118,107,15)
				numerals(460,122,1896,PALE);b(487,125,4,1,GOLD);numerals(495,122,1898,PALE)
			204:
				draw_set_transform(Vector2(23,10))
				panel(409,66,121,69,"234443")
				numerals(427,83,8,PALE,2);b(444,89,10,2,X);b(448,85,2,10,X)
				numerals(460,83,8,PALE,2);b(475,87,10,2,X);b(475,91,10,2,X);numerals(493,83,16,GOLD,2)
				for j in 8:oval(428+11*j,113,4,4,COLORS[j%6])
				draw_set_transform(Vector2.ZERO)
		for side in 2:
			for k in range(2):
				for j in range(2):lesson(163+side*279+j*83,210+k*88,(key+side+k+j)%3)
	green(568,319,1) if key in [201,205] else null

func studios():
	match key:
		301:
			filled(158,146,130,"med");filled(440,146,130,"med")
			for x in [208,480]:
				for y in [216,303]:
					lab_bench(x,y)
					if (x==208)==(y==216):
						microscope(x-35,y-30);rack_tubes(x+3,y-29)
					else:
						flask(x-45,y-30,0);flask(x-16,y-30,1);display_unit(x+34,y-37,2)
			green(563,309)
		302:
			for x in [201,487]:
				server(x,144)
				for d in [-42,42]:
					for y in [210,299]:
						table(x+d,y,77);display_unit(x+d-5,y-37,6 if x+d<206 else 3)
						chair(x+d,y+17);headphones(x+d+24,y-31)
		303:
			landscape(151,64,83,42)
			panel(461,62,81,44,"efdcaa")
			for j in 6:
				var sx=473+(j%3)*22
				var sy=71+int(j/3.)*14
				trim(sx,sy,14,12,COLORS[j],"fff4cc","774836")
			for x in [167,252,441,526]:
				easel(x,212,(x+1)%3)
			for x in [204,484]:
				table(x,295,141);seatpair(x,295)
				palette(x-35,258);penjar(x+53,265);notice(x-7,249,43,18,1)
				linep(x+18,264,x+38,248,DARK)
				for i in 4:b(x+i*7,255,5,6,COLORS[i])
			green(124,300)
		304:
			filled(161,146,110,"wins");corner(492,146)
			upright(209,225)
			drums(478,222)
			for x in [211,481]:
				for k in [-39,39]:
					table(x+k,299,70);keys(x+k-29,258,58)
					chair(x+k,314)
			green(566,312,1)
		305:
			for x in [208,481]:
				for j in range(3):planter(x,160+73*j,j)
			green(119,308);green(569,307,2)
func lab_bench(x,y):
	contact(x-69,y,138)
	trim(x-67,y-36,135,37,"386269","b7e4db","1e3c49")
	for d in [-1,1]:
		trim(x+d*32-31,y-30,61,27,"497d7a","88ae9e","314859")
		b(x+d*11,y-24,2,10,"f1d691")
	trim(x-73,y-47,147,21,"879fa5","dce1c7","344654")
	b(x-71,y-32,143,3,"d8deca")
func flask(x,y,t):
	oval(x,y,14,3,"23213959");oval(x,y-9,10,10,I)
	oval(x,y-9,9,9,"beddd8")
	trim(x-4,y-29,9,13,"89afb7","cde6d8","385569")
	b(x-5,y-29,11,3,"d9eddb")
	for j in range(12):
		var d=roundi(sqrt(64-(4-j)*(4-j)))
		b(x-d,y-12+j,d*2,1,"367c87" if t else "408872")
	for k in range(2):
		var p=(phase+k*5)%10
		b(x+k*5-3,y-4-p,2,2,X)
	b(x-7,y-11,2,5,"d5f7ef")
func rack_tubes(x,y):
	for i in range(5):
		var a=x+i*10
		trim(a,y-24,7,21,"a6d4d7","fffcd7","3c5563")
		b(a+1,y-12-i,5,8+i,"5a92c3" if i%2 else "388474")
		b(a-1,y-25,9,3,"d1eeed");b(a+2,y-19,1,11,X)
	strip(x-4,y-15,54,WOOD,SUN,DARK);strip(x-4,y-4,54,MID,SUN,DARK)
func microscope(x,y):
	trim(x-19,y-7,40,8,"42616e","b6bba8","242636")
	trim(x+7,y-31,9,29,"c8c4aa","fff2c9","727e82")
	for i in range(8):
		linep(x+i-20,y-41,x+i-2,y-24,"374653" if i in [0,7] else "85a0a7")
		linep(x+i+13,y-34,x+i-7,y-28,"c6b899" if i<6 else I)
	trim(x-21,y-45,10,8,"283447","95a0a2",I)
	trim(x-6,y-26,8,9,"445667","d1d7c0",I)
	trim(x-14,y-16,27,5,"586267",X,I)
	oval(x+11,y-25,5,5,I);oval(x+11,y-25,3,3,SUN)
func server(x,y):
	contact(x-41,y,83)
	trim(x-41,y-43,82,44,"313b4e","849da2","1f2638")
	for j in range(4):
		trim(x-38,y-39+j*9,76,9,"20343e","647d87",I)
		for n in range(11):b(x-34+n*4,y-36+j*9,2,4,"112128")
		for k in range(4):b(x+16+k*5,y-36+j*9,2,2,"6cecc1" if (phase+j+k)%4 else SUN)
func headphones(x,y):
	oval(x,y-11,9,11,I);oval(x,y-11,7,9,"534239")
	b(x-1,y-18,3,18,"c5a679")
	for d in [-1,1]:
		trim(x+7*d-3,y-13,7,12,"344555","83a5a7","19222e")
		b(x+7*d-1,y-11,3,6,AQUA)
	b(x-6,y-2,13,3,I)
func palette(x,y):
	oval(x,y,20,9,I);oval(x,y-1,18,8,"efcc8d");oval(x+7,y+2,4,2,WOOD)
	for i in 5:oval(x-12+i*6,y-3+(i-2)*(i-2),3,2,COLORS[i])
func easel(x,y,m):
	oval(x+1,y,39,4,"2918284d")
	for d in [-1,1]:
		for k in range(5):linep(x+d*26+k,y,x+d*9+k,y-66,WOOD if k in [1,2,3] else I)
	trim(x-3,y-73,8,67,WOOD,SUN,DARK)
	trim(x-32,y-65,65,47,"e4d4ad","fff6d4","967052")
	if m==2:landscape(x-31,y-65,63,46)
	else:
		for i in 2:
			var a=x-25+23*i
			b(a,y-42,22,17,"8c5b39");b(a+2,y-41,18,12,"5d4330")
			for j in range(7):b(a-3+j*4,y-51,4,11,COLORS[(m*2+i)%6] if j%2 else "ffefa7")
			for k in range(4):oval(a+4+k*4,y-31,2,2,COLORS[(i+k+m)%6])
		b(x-22,y-56,46,5,seat)
	strip(x-33,y-21,67,WOOD,SUN,I)
func keys(x,y,w):
	trim(x,y,w,16,"302637","b2906b","210f22")
	for i in range(2,w-3,3):
		b(x+i,y+3,2,11,X)
		if i%21 not in [8,20]:b(x+i+1,y+3,2,6,I)
func upright(x,y):
	contact(x-74,y,148)
	trim(x-67,y-67,134,68,"573534","97614a","281e29")
	trim(x-62,y-63,124,31,"674035","b98454","352029")
	for d in [-40,0,40]:rhomb(x+d,y-50,6,"b57b4f");rhomb(x+d,y-50,4,"603e36")
	book(x-15,y-47);keys(x-69,y-36,138)
	strip(x-70,y-21,140,WOOD,SUN,DARK)
	for a in [-64,54]:trim(x+a,y-17,11,18,WOOD,MID,I)
	for a in [-8,-2,4]:b(x+a,y-8,4,6,SUN)
func drums(x,y):
	for d in [-1,1]:
		var u=x+51*d
		trim(u-2,y-46,5,43,"90a4a6","eae3bf",I)
		for j in [-1,1]:linep(u,y-11,u+13*j,y,I)
		oval(u,y-50,20,5,I);oval(u,y-51,19,4,"d79445");oval(u,y-53,6,3,"f6cb70")
		trim(x+22*d-16,y-51,33,29,"aa443c","d99952","522b31")
		oval(x+22*d,y-49,16,5,I);oval(x+22*d,y-50,15,4,X)
	for rad in [[23,I],[21,"bf824e"],[18,"dbd4ae"],[15,"21303b"]]:oval(x,y-21,rad[0],rad[0],rad[1])
	rhomb(x,y-21,7,SUN);rhomb(x,y-21,4,seat)
func planter(x,y,row):
	contact(x-77,y,154)
	plank(x-76,y-20,153,20)
	for j in range(8):
		var a=x-67+j*19
		var k=y-27-(j*5+row*3+x)%15
		var sway=roundi(1.4*sin(j+phase*PI/6.))
		b(a,y-17,2,14,"592f27");b(a+2,y-16,1,12,"c47d40")
		linep(a,y-20,a+sway,k-10,"253a27")
		for i in 8:
			var q=a+sway+(i%3-1)*7;var t=k+8-int(i/3.)*6
			oval(q,t,6,5,"27422f");oval(q-1,t-2,5,4,["3c7045","649246","799e50","367958"][(i+j)%4]);b(q-3,t-4,4,1,"afd55a")
		if row<2 or j%2==1:
			oval(a+sway,k-3,4,4,"386141")
			oval(a+sway,k-3,3,3,["b1c943","eba74d","dc7789"][row]);b(a+sway-1,k-5,2,1,PALE)
	strip(x-79,y-22,159,WOOD,SUN,DARK)
	trim(x-16,y-15,33,11,"ede0ad",PALE,WOOD)
	numerals(x-2,y-13,row+1,seat)

func skills():
	match key:
		401:
			drawers(146,148,105,29)
			for j in 5:vial(159+j*20,120,13+j%2*4,j%3)
			filled(439,147,103,"med")
			for x in [204,484]:
				kitchen(x,226)
				table(x,302,145);seatpair(x,302)
				trim(x-58,258,66,18,"527448","9ca35d","314635")
				for j in 4:
					var a=x-53+j*15
					trim(a,260,11,14,"b8a54a","edce7a","6d6a2c")
					b(a+2,266,8,2,"634331")
				oval(x+24,267,12,7,"754336");oval(x+24,264,12,6,"f9e6b6")
				vial(x+52,271,16,2)
		402:
			for x in [201,489]:
				pegboard(x,143)
				table(x,224,145)
				toolbox(x-59,193);hammer(x-13,191);helmet(x+46,192)
				drawer(x-50,202,47,14);drawer(x+3,202,47,14)
			drawers(139,304,125,33);rolls(151,274);toolbox(201,274)
			for x in [437,483,529]:chair(x,302)
		403:
			for x in [202,488]:
				filled(x,143,108,"fabric",2)
				for j in 2:
					var y=215+j*86
					table(x,y,147);seatpair(x,y)
					sewing(x-31,y-32)
					blanket(x+46,y-32)
					oval(x+16,y-34,6,3,DARK);b(x+12,y-46,9,12,COLORS[(j+int(x/4.))%6])
					b(x+11,y-46,11,2,X);b(x+11,y-36,11,2,X)
			for k in range(13):
				var x=264+13*k;var y=114+roundi(sin(k*PI/12.)*6.)
				for j in range(8):b(x-4+int(j*.5),y+j,9-2*int(j*.5),1,COLORS[k%6])
		404:
			filled(170,147,104,"files")
			corner(489,147)
			suite(211,217,2);chair(211,232)
			table(487,218,143);glass_box(421,187)
			for i in range(3):coins(517+11*i,188,2+i)
			for x in [208,482]:reading(x,301,1)
		405:
			filled(167,147,105,"wins",3)
			lockers(440,145)
			court_hoop(204,224)
			gear(481,221)
			bench(202,308)
			guest_id=14;waiting(202,308)
			table(476,306,141)
			trophy(438,270,2);book(466,264);ball(525,265,10)
func pegboard(x,y):
	panel(x-52,y-58,104,58,"ad7548")
	for j in range(7):
		for i in 14:b(x-44+i*7,y-51+j*7,2,1,"5d392e")
	for i in range(5):
		var a=x-38+i*19
		trim(a-3,y-43,7,31,"afb3a0",X,"484555")
		if i%2:
			trim(a-5,y-30,11,18,"a74735",SUN,DARK)
			b(a-1,y-49,3,11,X)
		else:
			oval(a,y-43,7,7,I);oval(a,y-43,6,6,"c1bda0");b(a-3,y-50,7,10,"a06841")
func hammer(x,y):
	trim(x,y-7,38,6,"a8542b",SUN,I);trim(x-2,y-16,11,23,"536476","a8ada4",I)
func sewing(x,y):
	trim(x-27,y-5,58,8,"463232","c78b56",I)
	trim(x+10,y-32,16,30,"27545c","76a192","15313b")
	trim(x-20,y-34,44,13,"2f5556","6e9c84","20263b")
	trim(x-21,y-32,11,19,"2d4d4b","709580",I)
	oval(x+20,y-24,10,10,I);oval(x+20,y-24,8,8,"a1a392");oval(x+20,y-24,6,6,"324c4f")
	b(x+18,y-27,4,5,GOLD)
	b(x-24,y-8,28,6,"df8676");b(x-15,y-14,1,7,X)
	b(x+4,y-43,7,9,"bf4339");b(x+3,y-44,9,2,PALE)
	linep(x+4,y-40,x-15,y-34,X)
func lockers(x,y):
	contact(x,y,105)
	for i in range(4):
		var a=x+i*26
		trim(a,y-54,27,54,"42667a","adbbb0","223446")
		for k in range(3):b(a+6,y-48+k*3,15,2,"263746")
		trim(a+5,y-32,17,14,X,"f6db90",I);number(a+11,y-29,i+1,I)
		b(a+4,y-16,3,7,SUN)
func ball(x,y,r):
	oval(x,y+2,r+1,r,I);oval(x,y,r,r,"c65328");oval(x-2,y-2,r-2,r-2,"e77e31")
	for k in range(-r+1,r):
		var a=int((k*k)/float(r)*.6)
		b(x+k,y+2-a,1,1,DARK);b(x+a-2,y+k,1,1,DARK);b(x-k,y+7-a,1,1,DARK)
	b(x-4,y-6,4,2,"ffbc64")
func court_hoop(x,y):
	oval(x+2,y,35,5,"33223753")
	trim(x-21,y-11,42,12,"3a5459","ccb067",I)
	trim(x-4,y-53,9,48,"58676e","bdc3ad","263a46")
	trim(x-34,y-72,68,44,"ddd9b8","fff1bf","77583a")
	frame(x-18,y-56,36,24,"ede8d2","bb4e2d")
	oval(x,y-34,20,5,DARK);oval(x,y-35,19,4,"d15326");oval(x,y-35,15,2,"77372a")
	for i in range(-15,16,5):linep(x+i,y-32,x+int(i*.7),y-16,X)
	for j in range(4):b(x-15+j,y-30+j*4,31-j*2,1,"d7c8ae")
	ball(x+38,y-10,12)
func gear(x,y):
	contact(x-64,y,128)
	frame(x-63,y-49,126,45,"3d4855")
	for j in [0,1]:
		for i in range(5):ball(x-48+24*i,y-15-21*j,10)
		trim(x-65,y-8-22*j,130,6,"436875","9bb1ae",I)
	for a in [-62,57]:trim(x+a,y-49,6,51,"42696c","aeb9ae",I)

func clubs():
	match key:
		501:
			filled(150,148,108,"read")
			bulletin(491,145)
			suite(209,219);chair(209,236)
			table(481,219,145)
			press(482,192)
			table(209,302,143);seatpair(209,302)
			for i in 3:news(150+i*42,258,i)
			reading(484,302)
		502:
			for x in [202,487]:
				filled(x,146,141,"files",3)
				drawers(x-64,219,129,32)
				binders(x-56,189,7)
				papers(x+9,188,31,4)
				penjar(x+51,188)
				trim(x-28,197,56,14,seat,SUN,I)
				numerals(x-12,200,1948 if x==202 else 1986,GOLD)
			reading(203,300)
			filled(420,304,140,"read",3)
			green(132,310)
		503:
			corner(204,150);bulletin(487,145)
			rug(210,188,165,132,"53435e")
			couch(211,219);guest_id=12;waiting(211,219)
			table(211,279,122)
			book(191,238);penjar(255,242);cup(167,244)
			armchair(179,307);armchair(243,307)
			reading(481,219);reading(481,305,1)
			green(569,299,1)
		504:
			for x in [201,488]:
				telescope(x,218,-1 if x==201 else 1)
				reading(x,302)
			green(130,314);green(559,314)
		505:
			for x in [202,487]:
				server(x,147)
				for u in [-59,58]:speaker(x+u,147)
			table(210,222,152)
			mixer(144,166)
			mic(265,190)
			label_strip(210,202,"RADYO ISIDRO",seat)
			table(480,222,151)
			display_unit(490,183,2);mic(428,189);headphones(532,191)
			chair(480,237)
			reading(210,305,1)
			drawers(412,306,135,39)
			binders(424,267,5);tape(495,268)
			green(566,308)
func speaker(x,y):
	trim(x-15,y-47,31,47,"423d4c","796756","1f2332")
	for j in range(2):
		var d=y-14-j*21;var r=10-j*3
		oval(x,d,r+2,r+2,I);oval(x,d,r,r,"606779");oval(x,d,r-2,r-2,"252d3b")
		oval(x,d,3,3,"dd984d")
func mixer(x,y):
	trim(x,y,100,32,"324253","8fa4a1","111d32")
	for k in range(11):
		var a=x+6+k*8
		b(a,y+5,4,5,COLORS[k%5])
		b(a+1,y+13,2,15,"0a1c2a")
		trim(a-1,y+13+(k*7)%11,6,5,"b7b59e",X,I)
		var d=(k*3+phase)%9
		b(a,y+2,4,1,"a9ed88" if d<5 else "ff9345")
	trim(x+7,y-16,83,16,"142f39","58888b",I)
	for k in range(18):
		var d=2+abs(int(sin(k*1.1+phase*PI/6.)*8))
		b(x+12+4*k,y-3-d,3,d,"e59a47" if d>8 else "6cc798")
func mic(x,y):
	oval(x,y-1,11,3,I);oval(x,y-2,9,2,"506671")
	trim(x-2,y-28,5,25,"80908d",X,I)
	trim(x-7,y-39,15,23,"253141","549193",I)
	for j in range(6):b(x-5,y-35+3*j,11,1,"869790")
	b(x-5,y-22,11,2,SUN)
func tape(x,y):
	trim(x-34,y-30,68,31,"404854","a5b9b1",I)
	for d in [-1,1]:
		oval(x+d*15,y-17,10,10,"152136");oval(x+d*15,y-17,8,8,"b5a58d")
		for j in range(3):
			var a=Vector2.from_angle(j*TAU/3.+phase*TAU/12.)
			oval(x+d*15+roundi(a.x*5),y-17+roundi(a.y*5),2,2,"3e3139")
	b(x-25,y-5,50,1,"84aeaf")
func telescope(x,y,d):
	oval(x+3,y,41,5,"19173143")
	for k in [-1,0,1]:
		for j in range(6):linep(x-2+j,y-51,x+k*30-2+j,y-abs(k)*3,"aa9463" if j in [1,2] else I)
		b(x+k*30-4,y-6-abs(k)*2,10,6,"303748")
	oval(x,y-52,10,10,I);oval(x,y-52,6,6,"b58147")
	for i in range(-36,44):
		var h=5 if i< -20 else 10
		var v=y-63-int(i*.57)
		b(x+d*i,v-h,1,2*h+1,I)
		b(x+d*i,v-h+1,1,2*h-1,"2c4058" if i< -16 or i in range(4,10) or i>33 else "d3c6a3")
		b(x+d*i,v-h+3,1,2,"849b9b" if i< -16 else "f3e8b5")
	oval(x+d*44,y-87,7,10,I);oval(x+d*44,y-87,5,8,"436886");b(x+d*44-2,y-92,3,4,"afede3")
func bulletin(x,y):
	panel(x-53,y-68,106,65,"ae7549")
	for j in 2:
		for i in 4:notice(x-45+23*i,y-60+j*25,20,21,(j+i)%3)
	strip(x-55,y-4,110,MID,SUN,WOOD)
func news(x,y,n):
	frame(x,y,34,20,"e8dfbe")
	b(x+2,y+2,29,2,"523835")
	b(x+3,y+6,11,10,COLORS[n])
	for k in 5:b(x+16,y+6+k*2,14-2*(k%2),1,"75564a")
func press(x,y):
	trim(x-59,y-31,119,33,"344c5c","799695",I)
	trim(x-49,y-45,97,21,"5f7581","c7c7af",I)
	for k in 4:b(x-43,y-41+4*k,85,1,"adbdaf")
	frame(x-51,y-26,103,15,"142835")
	for k in 2:news(x-39+k*42,y-23+int(phase*.6),k)
	b(x-46,y-26,93,3,"647e87")
	b(x-57,y-19,4,4,"9df699" if phase%6 else "edb353")
