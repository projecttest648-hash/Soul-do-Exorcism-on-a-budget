extends "res://scripts/interior_art.gd"
var part=""
const KEYS=["municipio","civil","treasury","mayor","welfare","permits","engineering"]
const DEPS=["MUNISIPYO","REHISTRONG SIBIL","INGAT-YAMAN","OPISINA NG ALKALDE","AYUDA","MGA PERMIT","INHINYERIYA"]
const NAMES=["IMPORMASYON","ALMA","MANG LANDO","SEC ROSA","LIA","ATE GINA","ENGR CRUZ"]
const TONES=["1b5556","285e51","254661","732e39","52643d","93432a","26556a"]
const BGS=["506763","405e59","385367","684335","71805c","805c42","435f67"]
const SIDES=[178,203,485,485,485,203,203]
var room_id
var key
var wall
var other
var host
var guest_id=12

static func setup_office(w,id):
	var items=[]
	var i=KEYS.find(id)
	for pair in [["wall",-13],["rear",143],["service",226],["lobby_row",268],["lobby_sit",269],["front",312],["sit",318],["glow",390]]:
		if i!=0 and pair[0].begins_with("lobby_"):continue
		var p=new()
		p.part=pair[0]
		p.room_id=id
		p.key=i
		p.wall=BGS[i]
		p.seat=TONES[i]
		p.seat_hi=Color(p.seat).lightened(.16)
		p.host=SIDES[i]
		p.other=688-p.host
		p.z_index=pair[1]
		if i==0:
			p.z_index={"service":204,"front":317,"sit":318}.get(p.part,p.z_index)
		w.add_child(p)
		items.append(p)
	var flora=[["orchid",555,148],["leaf",130,312],["snake",557,312]]
	match id:
		"municipio":flora=[["leaf",59,213],["pink",628,214],["school",625,317],["snake",63,318]]
		"mayor":flora=[["pink",553,147],["leaf",126,312],["leaf",559,312]]
		"engineering":flora=[["snake",558,144],["leaf",130,311]]
		"welfare":flora=[["leaf",558,147],["school",130,314],["orchid",557,315]]
		"treasury":flora=[["snake",557,145],["leaf",124,312],["school",560,314]]
		"permits":flora=[["leaf",558,149],["snake",130,310],["pink",560,312]]
	for f in flora:
		var node=Leaf.new("cool" if f[0]=="school" else "plant",f[0])
		node.position=Vector2(f[1],f[2])
		node.z_index=f[2]
		w.add_child(node)
		items.append(node)
	var shade=ColorRect.new()
	shade.size=Vector2(688,384)
	shade.z_index=488
	shade.name="Oras"
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""
shader_type canvas_item;
uniform float gabi=0.0;
uniform float service=0.;
uniform bool mainhall=false;
float pool(vec2 p,vec2 at,vec2 rangexy){
	vec2 d=(p-at)/rangexy;
	return exp(-dot(d,d)*1.7);
}
void fragment(){
	vec2 p=floor(UV*vec2(688.,384.));
	vec2 d=abs(p-vec2(344.,196.));
	float edge=max(d.x-(mainhall?299.:233.),d.y-144.);
	float lights=0.;
	if(mainhall){
		lights=.58*pool(p,vec2(344.,82.),vec2(81.,90.));
		for(int i=0;i<2;i++){
			float l=float(i)*410.;
			lights+=.43*pool(p,vec2(139.+l,165.),vec2(90.,77.));
			lights+=.46*pool(p,vec2(169.+l,61.),vec2(114.,57.));
		}
	}else{
		lights=.47*(pool(p,vec2(238.,73.),vec2(72.,92.))+pool(p,vec2(450.,73.),vec2(72.,92.)));
		lights+=.19*pool(p,vec2(344.,64.),vec2(138.,80.));
		lights+=.45*pool(p,vec2(service-16.,179.),vec2(114.,83.));
		lights+=.34*pool(p,vec2(688.-service,185.),vec2(93.,68.));
	}
	float dim=clamp(.08*smoothstep(-45.,20.,edge)+gabi*(.38+.1*smoothstep(-64.,4.,edge)-lights),0.,.51);
	COLOR=vec4(.018,.045,.155,dim);
}"""
	mat.set_shader_parameter("mainhall",i==0)
	mat.set_shader_parameter("service",float(SIDES[i]))
	shade.material=mat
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
	for x in ([238,450] if room_id in ['treasury','welfare'] else [255] if room_id in ["civil","mayor"] else [238]):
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
	if room_id=="mayor":parquet()
	carpet(119)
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
	var blink=phase==(guest_id+3)%24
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
func _draw():
	rng.seed=928+key*70
	if key==0:
		lobby()
		return
	match part:
		"wall":
			house()
			for x in ([155,465] if room_id=='welfare' else [465] if room_id=='treasury' else [] if room_id=='mayor' else [155]):
				pane(x,57,69)
				strip(x-2,54,73,WOOD,SUN,"3c2727")
			dept_sign()
		"rear":
			backwall()
			draw_set_transform(Vector2(-116,1))
			bandila()
			draw_set_transform(Vector2.ZERO)
		"service":
			reception(host,225,NAMES[key],key)
			special()
		"front":chairs()
		"sit":
			if room_id in ["welfare","civil","permits","engineering"]:
				guest_id={"welfare":12,"civil":21,"permits":14,"engineering":19}[room_id]
				waiting((host if room_id in ["civil","welfare"] else other),306)
		"glow":
			light(host-55,174)
			if room_id in ["civil","permits"]:light(other+50,174)
			if night:bloom(host+36,177,26,29,"9ce8d6",.17)
			if room_id=="treasury":bloom(210,105,28,22,"83ebe2",.14 if night else .03)
func light(x,y):
	bloom(x,y+7,37,29,"ffc75b",.39 if night else .105)
func carpet(y):
	var tone=Color(seat)
	var h=344-y
	b(298,y+1,94,h-1,"27183053")
	frame(300,y,88,h,seat,"44272c")
	frame(302,y+2,84,h-4,tone.lightened(.08),"d89656")
	frame(305,y+4,78,h-8,seat,"e6b569")
	frame(311,y+8,66,h-16,tone.darkened(.06),"ba995d")
	for i in range(y+10,338,2):b(312,i,64,1,"1c1a2910")
	for x in [308,379]:
		for j in range(y+12,339,17):
			rhomb(x,j,2,"f5d180");rhomb(x,j,1,"834839")
			b(x,j+5,1,2,"b08e56");b(x,j+11,1,2,"b08e56")
	for i in range(y+23,328,34):
		for x in [319,368]:
			rhomb(x,i,3,tone.lightened(.17));rhomb(x,i,2,seat)
			b(x,i,1,1,GOLD)
	for r in [26,24,21,20,17,15]:
		rhomb(344,208,r,("d8b971" if r==21 else tone.lightened(.18)) if r in [26,21,17] else seat)
	seal(344,208)
	for i in [156,165,174,242,251,260,320]:rhomb(344,i,2 if i%2 else 1,"ffda86")
	for x in range(302,388,3):b(x,343,1,3,"e9b263")
func dept_sign():
	var nameplate=DEPS[key]
	var size=2 if nameplate.length()<13 else 1
	var dx=maxi(63,ceili(nameplate.length()*3*size)+9)
	panel(344-dx,55,dx*2,43,Color(seat).darkened(.29))
	txt(344,63,"SAN ISIDRO","efb660")
	for d in [-1,1]:
		rhomb(344+d*38,66,2,"e6b566");b(344+(42 if d>0 else -52),66,11,1,"b99358")
	var h=74 if size==2 else 76
	txt(345,h+1,nameplate,"241e29",size);txt(344,h,nameplate,"fff2c0",size)
	if size==1:b(306,87,76,1,"c08046")
	b(322,52,44,3,WOOD);b(325,52,38,1,"d79a4d")
	for i in 3:rhomb(336+i*8,52,3 if i==1 else 1,"ffce70")
	# Carved wainscot under the office name.
	for x in range(282,393,22):
		trim(x,103,16,14,"875338","583331","ba7a44")
		b(x+4,107,8,6,"a0633b")
func reception(x,y,label,mode):
	var w=147 if mode!=3 else 159
	var a=x-floori(w*.5)
	contact(a+4,y,w-8,17)
	plank(a+4,y-32,w-8,32)
	for i in range(9,w-9,6):b(a+i,y-25,3,22,"482b2a")
	for u in [a+4,a+w-17]:
		trim(u,y-28,13,26,"9b5231","ea9150","4b2823")
		for d in [3,6,9]:b(u+d,y-24,1,19,"54292b")
		strip(u-1,y-6,15,MID,SUN,WOOD)
	strip(a+3,y-3,w-6,WOOD,"d79257","54292a")
	top(a,y-41,w,16)
	strip(a,y-27,w,MID,"f6b96a","61312b")
	var c=("794532" if label=="BAYARAN" else seat)
	panel(x-45,y-23,90,20,c)
	txt(x,y-16,label,"fff0b2")
	for signum in [-1,1]:rhomb(x+signum*37,y-13,2,"efba62")
	trim(x-28,y-41,58,14,Color(seat).darkened(.1),"b4a76c","1e373d")
	lamp(x-55,y-31);penjar(x-35,y-31)
	match mode:
		6:blue_sheet(x-24,y-41,37,13)
		5:
			notice(x-23,y-43,26,13,1);oval(x-5,y-34,3,3,"ad453c");b(x-6,y-34,3,1,PALE)
		4:
			frame(x-22,y-43,26,14,"f7dfaa")
			linep(x-21,y-42,x-9,y-35,"96613e");linep(x-9,y-35,x+2,y-42,"96613e")
			rhomb(x-9,y-35,3,"b74c3e")
		3:phone(x-6,y-30)
		2:
			papers(x-21,y-31,23,3);coins(x+7,y-33,3)
		_:book(x-20,y-41)
	if label=="BAYARAN":coins(x+16,y-30,4)
	elif mode==4:papers(x+11,y-31,14,3)
	elif mode==2:coins(x+18,y-30,4)
	else:stamp(x+18,y-31)
	display_unit(x+42,y-35,mode)
	if mode==2:
		for q in [-69,-43,-29,24,46,66]:
			var height=45 if q in [-69,66] else 8
			b(x+q,y-84,3,height,"293543");b(x+q+1,y-84,1,height,"9aa8a2")
		strip(x-70,y-87,140,seat,"b7c6b1","20263a")
		strip(x-68,y-79,136,seat,"b7c6b1","20263a")
func backwall():
	match room_id:
		"civil":
			drawers(167,143,106,34)
			binders(171,112,6);papers(217,112,24,5);stamp(259,111)
			shelf_case(414,144,119,3)
			for j in 3:
				binders(421,139-j*21,10 if j%2==0 else 6)
				papers(493,138-j*21,30,5)
			drawer(465,101,25,14)
			label_strip(473,62,"ARKIBO",seat)
		"treasury":
			vault(157,145)
			drawers(418,145,104,34)
			binders(426,113,5)
			for k in 3:coins(467+k*10,112,4+k%3)
			papers(499,114,19,4)
			for a in range(474,530,10):b(a,60,2,40,"302835")
		"welfare":
			shelf_case(164,143,115,3)
			for j in range(3):
				for k in range(3):
					if k==2 and j==1:papers(236,116,27,4)
					elif k==1 and j!=1:blanket(225,137-21*j)
					else:aidbox(173+k*34,137-21*j)
			label_strip(221,62,"DONASYON",seat)
			drawers(414,144,108,33)
			frame(455,82,67,31,"a66a40");frame(457,84,63,27,"bf8455","733929")
			for j in 3:notice(461+19*j,88,16,18,j)
			papers(418,113,30,5);papers(462,113,21,3)
		"mayor":
			shelf_case(166,144,92,3)
			for j in range(2):binders(172,138-21*j,7);papers(224,138-21*j,25,5)
			for i in range(3):trophy(187+i*25,96,i+1)
			label_strip(212,63,"PARANGAL",seat)
			drawers(414,144,105,32)
			landscape(422,63,76,41)
			wall_clock(537,75)
			papers(425,115,23,3);penjar(456,114)
			phone(492,113)
		"permits":
			drawers(165,144,107,31)
			for j in 3:
				var x=169+33*j
				papers(x,114,29,3+j)
				b(x-1,114,30,3,"453334")
				trim(x-1,110,30,8,["984437","466658","395670"][j],PALE,I)
				b(x+9,112,10,3,X)
			panel(417,58,109,79,"be884f")
			for j in 2:
				for k in 4:
					notice(426+23*k,79+j*25,18,21,j+k)
					oval(440+k*23,96+j*25,3,3,"b4452e" if (j+k)%3==0 else "277a63")
					b(439+k*23,96+j*25,3,1,"fce5ac")
			label_strip(471,59,"MGA PUWESTO",seat)
			strip(415,137,114,WOOD,SUN,DARK)
		"engineering":
			drawers(163,143,110,32)
			rolls(168,114);helmet(215,113)
			toolbox(233,114)
			panel(418,59,127,79,"1c485d")
			bridge(424,66,115,64)
			strip(417,138,129,WOOD,SUN,I)
func vault(x,y):
	contact(x,y,109)
	trim(x,y-78,112,78,"434c5d","a8b6af","1a2533")
	for i in range(5):
		trim(x+3,y-73+i*14,20,14,"526477","acbdbc","2a3645")
		trim(x+89,y-73+i*14,20,14,"526477","acbdbc","2a3645")
		for j in [x+9,x+95]:
			b(j,y-68+i*14,8,4,"242133");b(j+1,y-68+i*14,6,2,"d9b878")
			b(j+3,y-65+i*14,2,2,"e3c578")
	var cx=x+56
	var cy=y-38
	trim(x+23,y-75,66,72,"263a4a","96a8ac","192131")
	trim(x+26,y-71,60,65,"385067","71878f","142231")
	for i in [0,1]:
		trim(x+23,y-65+39*i,7,14,"8a9291","bdc4ac","424352")
		for j in [x+32,x+79]:dot(j,y-67+55*i)
	for r in [[24,I],[22,"a7aca2"],[20,"3d4854"],[17,"75868e"],[15,"233141"]]:oval(cx,cy,r[0],r[0],r[1])
	for i in 24:
		var d=Vector2.from_angle(i*TAU/24.)*19
		b(cx+roundi(d.x),cy+roundi(d.y),1,1,"d4c788")
	for i in 5:
		var d=Vector2.from_angle(i*TAU/5.+.3)*13
		for off in [-1,0,1]:linep(cx+off,cy,cx+roundi(d.x)+off,cy+roundi(d.y),SUN if off==0 else "986538")
		oval(cx+roundi(d.x),cy+roundi(d.y),2,2,"e2b86a")
	oval(cx,cy,7,7,I);oval(cx,cy,6,6,"9e6437");oval(cx-1,cy-1,4,4,"f1c478")
	b(cx+16,y-69,5,2,"89f6c1" if phase%12<8 else GREEN)
	strip(x,y-4,112,"6a7679","b4b49c","2c3745")
func special():
	var x=other
	match room_id:
		"civil":
			table(x,229,139)
			lamp(x+50,197)
			papers(x-62,201,29,4)
			binders(x-60,190,4)
			# Open register and a hand lens.
			frame(x-30,181,67,23,"7e4132")
			for j in [x-27,x+4]:
				frame(j,180,31,21,"f9dfa0","b88450")
				b(j+2,182,25,2,"b78857")
				for m in range(5):b(j+3,186+m*3,21-m%3*3,1,"9f7a57")
				b(j+6,184,1,16,"bc8b5d")
			b(x+4,196,2,9,"aa3a33")
			for r in [8,7,6]:
				oval(x+14,191,r,r,["70aeb4","c89550",I][r-6])
			b(x+11,188,5,2,"e3fff3");b(x+10,190,2,2,"f1faf2")
			for j in 4:linep(x+18+j,196,x+27+j,204,WOOD if j==1 else I)
			label_strip(x,209,"REHISTRO",seat)
		"treasury":
			table(x,228,133)
			drawer(x-57,205,52,15);drawer(x+6,205,52,15)
			for i in range(3):
				papers(x-60+i*2,197-i*4,30,2)
				b(x-49+i*2,190-i*4,4,7,"dbbf85")
			for i in 3:coins(x-18+i*10,197,3+i)
			trim(x+11,165,48,36,"64737a","bcc2a6","202a39")
			frame(x+14,168,42,12,"273b40")
			for i in 4:
				b(x+19+i*9,170,5,8,"7febbd")
				b(x+20+i*9,171,3,6,"213b3e")
			for i in 3:
				for j in range(5):b(x+17+6*j,183+i*5,4,3,"cacdaf" if j<4 else "c28a51")
			var v=(phase/6) as int
			trim(x+21,155-v,27,15+v,"ede7cb","fff0c6","928576")
			for z in range(4):b(x+25,158-v+3*z,16-z,1,"7b8a7c")
			b(x+12,167,44,2,I)
		"mayor":
			contact(135,229,135)
			for u in [x-40,x+40]:
				armchair(u,190)
			for r in [0,1,2,3]:
				oval(x,202-r*2,72,23,[I,"6d3327","f3bd6a","b36438"][r])
			oval(x,196,65,20,"774433");oval(x,196,63,19,"a95f37")
			for signum in [-1,1]:
				book(x+34*signum-15,190)
				oval(x+51*signum,192,4,2,"ffebc0")
				trim(x+51*signum-3,183,7,10,"c6d5c6","ffecce","638083")
			b(x-9,177,18,38,"78343a");b(x-6,178,1,36,GOLD);b(x+5,178,1,36,GOLD)
			oval(x,197,7,5,"e4c18c")
			for m in range(-2,3):
				linep(x,193,x+4*m,182+abs(m)*3,"355d3d")
				oval(x+4*m,182+abs(m)*3,3,3,"bf374d" if m%2 else "f5a031")
				b(x+4*m,181+abs(m)*3,2,2,"fff397")
			trim(x-5,189,11,9,"377777","9cccb3","26494a")
			for u in [x-40,x+40]:armchair(u,240)
		"permits":
			table(x,228,139)
			lamp(x+50,196);penjar(x+29,198)
			trim(x-63,158,45,42,"48322d","efaf64","261f2f")
			for i in 3:
				trim(x-61,162+i*12,41,11,"995638","de9b58","442230")
				papers(x-58,168+i*12,34,2)
			label_strip(x-41,207,"PASA",seat)
			frame(x-12,176,34,26,"ae6040")
			notice(x-10,178,29,22,0);stamp(x+16,202)
			label_strip(x+33,207,"KUHA",seat)
		"welfare":
			drawers(136,223,136,34)
			for z in range(2):aidbox(140+z*31,191)
			blanket(220,192);blanket(248,192);blanket(232,177)
			aidbox(156,175)
			label_strip(x,199,"PAMAHAGI",seat)
			for m in [0,1]:
				var u=256+21*m
				oval(u,224,14,4,"201c2d63")
				oval(u,212,12,13,I);oval(u,212,11,12,"c3935e")
				oval(u-2,211,8,11,"e9c48c");b(u-5,196,10,6,"fbe0a6");b(u-5,200,10,2,"9a482a")
				b(u-7,210,15,6,"fff2ce");rhomb(u,213,3,"72934f")
		"engineering":
			table(x-13,224,116)
			drawer(x-62,201,49,14);drawer(x-11,201,49,14)
			plank(x-70,158,111,40)
			blue_sheet(x-67,160,105,34)
			trim(x-64,181,97,4,"c9944e","ffe7a1","79422c")
			for j in range(-60,31,5):b(x+j,182,1,2,I)
			for k in range(3):
				linep(x+2,164+k,x+2,180,"ffdd85")
				linep(x+2,164+k,x+22,180,"ffdd85")
				b(x+2+k,178+k,21-k,1,"ffdd85")
			b(x-56,161,3,31,"e0b579");linep(x-38,189,x-21,176,"fac243")
			rolls(x-82,223)
			trim(x-84,209,27,15,"704e39","dba767","36252c")
			tripod(x+64,226)
func chairs():
	if room_id=="mayor":
		for x in [201,487]:
			for d in [-42,42]:trim(x+d-2,296,6,12,WOOD,SUN,DARK)
			contact(x-49,306,99)
			trim(x-48,268,96,32,"672332","c4865c","442136")
			for d in [-41,-14,13]:
				trim(x+d,271,28,19,"91424a","c77d65","683340")
				for j in [8,17]:dot(x+d+j,279)
				trim(x+d,289,28,9,"94454a","d78566","673141")
			for d in [-49,42]:trim(x+d,284,8,17,WOOD,SUN,I)
		return
	for x in [203,485]:
		if x==other and room_id=="civil":
			drawers(421,306,112,32);papers(429,277,24,4);penjar(466,277)
			draw_set_transform(Vector2(-34,159));printer();draw_set_transform(Vector2.ZERO)
		elif x==host and room_id=="engineering":
			drawers(158,306,109,33)
			toolbox(168,277);rolls(234,276);helmet(218,275)
		elif x==other and room_id=="welfare":
			table(204,309,114);penjar(164,274);book(182,263);aidbox(224,278)
			label_strip(204,289,"LIHAM",seat)
		else:bench(x,306)

func number(x,y,digit,c,s=1):
	var mask=[119,36,93,109,46,107,123,37,127,111][digit]
	for i in 7:
		if (mask & (1<<i))==0:continue
		var p=[[1,0,3,1],[0,1,1,2],[4,1,1,2],[1,3,3,1],[0,4,1,2],[4,4,1,2],[1,6,3,1]][i]
		b(x+p[0]*s,y+p[1]*s,p[2]*s,p[3]*s,c)
func doorway(x,index):
	var tone=TONES[index]
	plank(x-30,57,60,69)
	trim(x-26,60,52,64,"733c28","d18446","321f29")
	for a in [x-21,x+1]:
		trim(a,64,20,30,"2b4148","342328","c78552")
		for i in 2:
			for j in 3:
				var q=a+2+i*8
				var t=67+j*8
				b(q,t,7,7,"294953" if night else ["588481","6c8f84","71978c"][j])
				b(q,t,6,1,"e9f4b257");b(q,t,1,6,"a5d7bf65")
		trim(a,98,20,22,"895039","442328","c28141")
		trim(a+3,101,14,15,"85442d","be7745","652c23")
	for a in [x-31,x+26]:
		trim(a,50,6,77,"82503a","db9d59","48292a")
		strip(a-1,120,8,MID,SUN,DARK)
	strip(x-32,124,64,WOOD,"eaab66",DARK)
	trim(x+15,93,8,11,"713c27",MID,DARK)
	oval(x+18,97,2,2,GOLD);b(x+16,96,2,1,"fff7b1")
	var s=["","SIBIL","INGAT-YAMAN","ALKALDE","AYUDA","PERMIT","INHINYERIYA"][index]
	trim(x-38,39,76,21,tone,"d8ab6c","311d2d")
	b(x-36,42,72,1,"ffd38e56")
	txt(x,47,s,"fff1c5")
	rhomb(x,37,9,"221d29");rhomb(x,37,8,"d79759");rhomb(x,37,7,tone)
	number(x-2,34,index,"ffe699")
	# inlaid marks on the approach
	for j in range(3):
		b(x-18,131+j*2,37,2,Color(tone).lightened(j*.08))
	b(x-16,133,33,1,"f1bc77")
func lobby():
	match part:
		"wall":
			b(0,0,688,384,"0b1826")
			for y in range(0,384,12):
				for x in [12,36,628,652,676]:
					linep(x,y,x+12,y+12,"132336");linep(x,y,x-12,y+12,"132336")
			frame(31,18,626,345,"603727")
			b(36,24,616,321,"214246")
			for i in range(44,644,8):
				b(i,25,7,94,"375b5c" if i%3 else "365455");b(i+1,25,1,84,"e7dea621")
			plank(42,100,604,25)
			plank(42,119,604,9)
			b(40,126,608,229,"998675")
			for j in 10:
				for k in 26:
					var x=45+k*23
					var y=126+j*23
					var tone=["c6b699","bbae94","cbbda3","c4b199"][rng.randi_range(0,3)]
					b(x,y,22,22,tone)
					b(x,y,22,1,"e9d4ad");b(x,y+1,1,21,"e1cdab")
					speck(x+2,y+1,19,20,9,["68443222","ffebc94e"])
					if j in [1,8] or k in [0,25]:
						frame(x+2,y+2,18,18,tone,"93734e")
						rhomb(x+11,y+10,5,"536b61");rhomb(x+11,y+10,3,tone);rhomb(x+11,y+10,1,"895134")
					elif not k%2 and not j%2:rhomb(x-1,y-1,2,"896249")
			for i in 10:b(42,125+i*2,600,2,Color(.13,.06,.13,.31-.029*i))
			for a in [34,640]:
				plank(a,20,14,342)
				for y in [27,117,206,346]:
					trim(a-1,y,16,9,"413339","bd904f","291f2c");dot(a+5,y+3)
			for a in [32,380]:plank(a,353,276,9)
			trim(308,352,72,10,"965637","fac478","3c2429")
			for k in range(311,377,4):b(k,356,2,5,"5d372c")
			plank(31,18,626,9)
			carpet(141)
			for i in 6:doorway([101,181,261,427,506,586][i],i+1)
			for x in [56,302,386,630]:
				plank(x-4,27,9,99)
				trim(x-5,62,11,18,"945531","c18958","462625")
				b(x-3,65,7,11,"ffcb6c");b(x-1,65,3,10,"fff1b1")
				bloom(x,70,24,35,"fec257",.37 if night else .18)
			panel(307,34,75,33,seat)
			txt(344,42,"SAN ISIDRO",PALE);txt(344,53,"MUNISIPYO",X)
			draw_set_transform(Vector2(89,-5))
			bandila()
			draw_set_transform(Vector2.ZERO)
		"service":
			var pose=37+4*Walk.MOODS[12] if phase==9 else 32
			draw_texture_rect_region(Walk.ART,Rect2(481,117,64,64),Rect2(64*pose,12*64,64,64))
			reception(178,204,"IMPORMASYON",0);reception(510,204,"BAYARAN",0)
			var stamp=roundi(6*maxf(0.,1.-absf(phase-11.)/3.))
			# The wrist follows the handle and the elbow remains behind the ledger.
			var elbow=Vector2(523,149)
			var wrist=Vector2(516,155+stamp)
			draw_line(elbow,wrist,Color(I),8.)
			draw_line(elbow,wrist,Color("b893be"),5.)
			trim(515,154+stamp,7,10,"503129","a37846",I)
			trim(512,162+stamp,13,4,"283448","827976",I)
			oval(516,156+stamp,5,4,I);oval(516,156+stamp,4,3,"d28b61");b(514,154+stamp,4,1,"f4bc88")
			# Number roll for Pilar's real ticket desk.
			trim(71,170,28,35,"4d6b70","8c9b8a","303135")
			trim(69,153,32,29,"205059","c8badb",I)
			frame(72,156,26,13,"152932")
			number(79,159,0,GOLD);number(86,159,8 if phase<18 else 9,GOLD)
			b(76,173,18,3,I);b(79,174,12,7+int(phase*.18),"ffe5a8")
			b(81,176,8,1,"816349")
		"lobby_row","front":
			for x in [132,229,459,556]:bench(x,268 if part=="lobby_row" else 317)
		"lobby_sit":
			guest_id=14;waiting(132,268)
			guest_id=12;waiting(459,268)
		"sit":
			guest_id=21;waiting(229,317)
		"glow":
			light(123,151);light(455,151)

func wall_clock(x,y):
	oval(x+1,y+2,14,14,"23162860")
	for r in [[14,I],[13,"c89954"],[11,"58312a"],[10,"ffedbd"]]:oval(x,y,r[0],r[0],r[1])
	for i in 12:
		var p=Vector2.from_angle(i*PI/6.)*8.
		b(x+roundi(p.x),y+roundi(p.y),1,1,"604132")
	linep(x,y,x-5,y-4,DARK);linep(x,y,x+3,y-6,DARK)
	var t=Vector2.from_angle(phase*TAU/24.)*6
	linep(x,y,x+roundi(t.x),y+roundi(t.y),"b4452f");b(x,y,1,1,I)
