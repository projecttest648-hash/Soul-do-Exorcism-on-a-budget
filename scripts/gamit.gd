extends Node2D
## Draw at the floor contact point. Sizes below are for a 48px adult.
const INK="211f2a"
const DARK="412e2a"
const OAK="945d40"
const EDGE="e2ae70"
const MILK="efdfbd"
const TEAL="346363"
const METAL="606a70"
const SKY="9dc2bc"
var kind=""
var detail=""
var surface:CanvasItem
static func put(w,what,x,y,width=0,depth=0,style="",factor=1.,layer=-999):
	var p=new()
	p.kind=what
	p.detail=style
	p.scale=Vector2.ONE*factor
	p.position=Vector2(x,y)
	p.z_index=int(y) if layer==-999 else layer
	w.add_child(p)
	if width>0:
		w.solids.append(Rect2(x-width*.5,y-depth,width,depth+1))
		w.contact_shadow(Vector2(x,y-2),Vector2(width*.56,4*factor),.26)
	return p
func _draw():
	paint(self,kind,detail)
func r(x,y,w,h,col):
	surface.draw_rect(Rect2(roundf(x),roundf(y),roundf(w),roundf(h)),Color(col))
func ring(x,y,radius,col):
	surface.draw_circle(Vector2(x,y),radius,Color(col))
func stroke(x,y,a,b,col,thick=1):
	surface.draw_line(Vector2(x,y),Vector2(a,b),Color(col),thick)
func box(x,y,w,h,col,light="",outline=INK):
	r(x,y,w,h,outline)
	r(x+1,y+1,w-2,h-2,col)
	if light!="":r(x+2,y+1,w-4,1,light)
	r(x+1,y+h-3,w-2,2,"120f1e40")
func words(s,x,y,w,sz=8,col=MILK):
	surface.draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER,w,sz,Color(col))
func wood(x,y,w,h):
	box(x,y,w,h,OAK,EDGE)
	for u in range(x+4,x+w-2,7):
		r(u,y+2,1,h-3,"45262888")
		r(u+1,y+4,1,h-6,"eaa86e5e")
	for j in range(2,h-3,6):r(x+2+posmod(j*19,w-12),y+j,7,1,"42242962")
func trim(x,y,w):
	box(x,y,w,6,"a26843","efc18b")
	r(x+3,y+4,w-6,1,DARK)
func mat(w,h,color,thread):
	var x=-roundi(w*.5)
	r(x,-h,w,h,"281c2180")
	r(x+1,1-h,w-2,h-2,color)
	for off in [3,6]:
		for y in [-h+off,-off-1]:r(x+off,y,w-off*2,1,thread)
		for a in [x+off,-x-off-1]:r(a,-h+off,1,h-2*off,thread)
	for j in range(x+11,-x-7,11):
		for y in [-h+4,-5]:r(j,y,4,1,thread)
	for j in range(x+15,-x-9,15):
		var y=-roundi(h*.5)
		for k in range(-3,4):r(j-3+abs(k),y+k,7-abs(k)*2,1,"f2cb873a")
		r(j-1,y-1,3,3,"44233255")
func shade(x,y,color):
	for j in 5:ring(x,y,23-j*4,Color(color,.046))
func lamp(x,y):
	box(x-6,y-3,12,3,DARK,EDGE)
	r(x-1,y-20,3,17,INK);r(x,y-19,1,16,"b88c5d")
	for j in 6:r(x-6-floori(j*.67),y-27+j*2,12+floori(j*.67)*2,2,"cd8543" if j==5 else "f0bd69")
	r(x-3,y-26,4,8,"fbe7a3");shade(x,y-19,"fbd18b")
func blossom(x,y,col):
	for j in range(-1,2):
		r(x+j*2-1,y-1,3,3,col)
		r(x-1,y+j*2-1,3,3,col)
	r(x,y-1,2,2,"f9cc76")
func pot(x,y,bloom=false):
	box(x-7,y-12,14,12,"945342","c08061")
	box(x-9,y-14,18,5,"a7573d","edb98b")
	r(x-5,y-8,2,5,"d3895b")
	for j in 7:
		var u=x-10+posmod(j*5,22)
		var v=y-18-(13*j)%15
		stroke(x,y-13,u,v,"45603a",2)
		r(u-3,v-2,6,6,"263d30");r(u-2,v-3,6,5,"587643");r(u-1,v-3,4,2,"95a25d")
		if bloom and j%2==0:blossom(u,v-3,"b05056")
func book(x,y,n=0):
	var col=["a3473c","427574","ae8245","516480","6f7948","aa6548"][n%6]
	box(x,y-5,16,6,col)
	r(x+3,y-4,11,2,"d6c29a")
func bench(w,col):
	for u in [-w+4,w-9]:
		box(u,-10,6,10,"724430",EDGE)
	box(-w,-29,w*2,21,col,"ce975e")
	for j in range(-w+3,w-3,8):
		r(j,-26,1,9,"291b2555")
		r(j+1,-25,1,8,"efb8773b")
	box(-w,-14,w*2,10,"a56946",EDGE)
	r(-w+1,-9,w*2-2,1,"6b3f34")
	for u in [-w-1,w-6]:box(u,-18,7,14,"75412c",EDGE)
func table(w):
	for j in [-w+4,w-10]:box(j,-16,6,16,OAK,EDGE)
	wood(-w+1,-22,w*2-2,13)
	box(-w,-28,w*2,13,"ad7750",EDGE)
	r(-w+3,-19,w*2-6,1,"cd945c")
	for j in range(-w+4,w-8,17):r(j,-24+(j%3),7,1,"64413155")
func tea(x,y):
	r(x+3,y-7,4,6,"773d28")
	r(x+4,y-6,2,3,MILK)
	box(x-4,y-8,9,9,"dbc7a0","fff1cc")
	r(x-2,y-7,5,2,"674533");r(x-2,y-4,2,3,MILK)
func drawer(x,y,w):
	box(x,y,w,13,"86513a","bb7950",DARK)
	r(x+w*.5-3,y+5,6,3,DARK);r(x+w*.5-2,y+5,4,1,EDGE)
func chair(col):
	for x in [-10,6]:r(x,-10,4,10,DARK)
	box(-12,-17,24,11,"b28150",EDGE)
	box(-12,-25,24,14,col,"ce9c6a")
	for x in [-10,7]:r(x,-23,3,18,"58352d")
	r(-7,-15,13,1,"2e192745")
func reel(x,y):
	ring(x,y,12,INK);ring(x,y,10,"8a9193")
	ring(x,y,8,"51525e");ring(x,y,7,"aabeac")
	for i in 5:ring(x+roundf(5*cos(TAU*i/5)),y+roundf(5*sin(TAU*i/5)),2,"313443")
	ring(x,y,2,INK)
func bowl(x,y):
	r(x-9,y-4,18,4,"544639")
	r(x-8,y-6,16,5,MILK);r(x-6,y-7,12,4,"b97938")
	for k in 4:r(x-5+3*k,y-7+k%2,2,2,["ae4224","758744","e5af5c","b8442e"][k])
func paint(canvas,what,style=""):
	surface=canvas
	match what:
		"runner":mat(88,218,style,"cca569")
		"rug":mat(156,62,style,"c99963")
		"mat":mat(88,34,style,"d4ae76")
		"seat":chair(style if style!="" else "965941")
		"pew":bench(53,style if style!="" else "754131")
		"end":
			table(20);drawer(-16,-17,32)
			if style=="vase":pot(0,-23,true)
			elif style!="bare":lamp(0,-23)
		"reader":
			table(57);lamp(-40,-23);book(26,-21,2);book(25,-26)
			box(-23,-33,38,14,"dac59b","f3dfb3",DARK)
			r(-5,-32,1,12,OAK)
			for y in [-30,-27,-24]:
				for x in [-20,-1]:r(x,y,12,1,"987450")
			tea(20,-22)
		"console":
			wood(-42,-28,84,27)
			for k in [-39,0]:drawer(k,-26,39);drawer(k,-14,39)
			trim(-45,-31,90)
			lamp(-30,-30);pot(30,-30,true)
			box(-10,-54,20,24,"704132",EDGE)
			r(-7,-51,14,17,"32434b");ring(0,-45,4,"dbac80");r(-5,-40,10,6,"728376")
		"mirror":
			box(-25,-79,50,77,"744332","e1ab72")
			box(-21,-75,42,67,"3a5b66","9ac0c2",DARK)
			for j in [0,4,19]:
				stroke(-18,-33-j,17,-64-j*.5,"a4c8bd6f",2)
			trim(-28,-8,56)
		"rack":
			wood(-35,-61,70,59)
			box(-32,-58,64,51,"452e30")
			for y in [-34,-11]:
				for i in 5:
					var x=-30+i*12
					var high=13+(i*7+y)%6
					box(x,y-high,12,high,["9f6445","b38459","527572","607291","817957"][i],EDGE)
					r(x+2,y-high+4,8,4,MILK)
				trim(-34,y,68)
			trim(-37,-64,74)
		"divider":
			for j in range(-90,90,9):box(j,-13,9,12,"895534","cb8853",DARK)
			trim(-93,-17,186)
			for x in [-92,87]:box(x,-22,7,22,"694232",EDGE)
		"screen":
			for x in [-22,18]:box(x,-44,4,44,METAL,SKY)
			box(-21,-49,42,43,"78a299","cce2cf")
			for x in range(-18,19,6):
				r(x,-46,2,38,"547975");r(x+2,-46,2,38,"90b8a8")
			for x in [-20,20]:ring(x,0,3,INK)
		"monitor":
			box(-11,-24,22,24,"8d9d96",MILK)
			r(-10,-18,20,2,METAL);r(-3,-14,6,3,SKY)
			for x in [-9,6]:ring(x,0,2,INK)
			box(-13,-42,26,19,METAL,MILK)
			r(-10,-39,20,11,"163b40")
			for u in 18:r(-9+u,-33+[0,0,0,-2,2,-4,1,0,0][u%9],1,2,"96ffab")
			r(7,-26,3,2,"efaa5a")
		"projector":
			table(48)
			box(-23,-49,45,26,"4d5962","abbaaf")
			for k in 6:r(-19+k*3,-43,2,9,INK)
			box(20,-46,12,12,"303747","889598");box(29,-48,6,15,"7c877f",MILK)
			reel(-14,-57);reel(10,-57)
			r(12,-31,4,3,"f3bd68");shade(34,-41,"f8d397")
		"mix":
			table(48)
			box(-38,-37,76,20,"38424c",SKY)
			for j in 10:
				r(-33+j*7,-33,2,13,INK)
				r(-34+j*7,-32+posmod(j*3,10),5,3,["dbad73","cb8267","92c1bb"][j%3])
			stroke(-41,-23,-41,-43,INK,3);stroke(-41,-43,-21,-51,METAL,3)
			ring(-20,-51,5,INK);r(-23,-53,5,2,SKY)
		"press":
			table(49)
			box(-38,-51,76,27,METAL,SKY)
			box(-26,-62,53,18,"5d666d",SKY)
			r(-22,-60,44,11,MILK)
			for i in 5:r(-19,-58+i*2,24+i*3,1,METAL)
			box(-40,-46,80,14,"b2b3a6",MILK)
			r(-27,-36,54,7,INK);r(-22,-33,43,11,MILK)
			r(-18,-32,16,8,METAL)
			for k in 3:r(1,-31+3*k,17,1,METAL)
			r(24,-42,8,4,TEAL)
		"locker":
			for j in 4:
				var x=-48+24*j
				box(x,-58,24,58,style,"b4c7b9")
				r(x+3,-55,18,50,"132a352d")
				for i in 3:r(x+6,-51+i*3,12,1,"263540")
				r(x+7,-40,10,5,MILK);r(x+9,-38,6,1,DARK)
				r(x+16,-26,3,7,INK);r(x+16,-26,1,6,SKY)
				for y in [-11,-8]:r(x+6,y,12,1,"273b45")
		"garden":
			wood(-75,-23,150,22);trim(-78,-26,156)
			for x in [-56,-28,0,28,56]:pot(x,-24,x%3==0 or style=="flowers")
		"lesson":
			table(27)
			box(-20,-31,21,11,MILK,"fff0c7",DARK)
			r(-10,-30,1,9,"b27751")
			for j in 3:r(-18,-29+j*2,6,1,"b27751")
			book(5,-21,2);book(6,-26,3)
		"keybox":
			wood(-41,-44,82,42)
			for y in [-33,-16]:
				for x in range(-32,33,13):
					r(x-5,y-6,11,13,"4f3831");r(x-2,y-5,6,3,MILK)
					ring(x,y+1,2,EDGE);r(x,y+2,1,5,"ce9464")
			trim(-44,-47,88)
		"trophy":
			box(-48,-53,96,53,OAK,EDGE)
			box(-44,-48,88,41,"2c4451",SKY)
			for j in range(-32,33,16):
				var y=-14-posmod(j*5,11)
				box(j-6,-15,12,7,DARK,EDGE);r(j-1,y-6,3,-y-6,"d09c54")
				box(j-6,y-15,13,10,"cf9843","ffde89")
				r(j-3,y-6,7,3,"e1aa57")
				r(j-4,y-13,2,5,"ffde89")
			for x in [-36,-8,18]:stroke(x,-9,x+19,-46,"badce23a",3)
			trim(-50,-57,100)
		"deskbell":
			box(-12,-4,24,5,DARK,EDGE);ring(0,-5,7,"d29c50");r(-3,-13,6,3,INK);r(-4,-9,5,2,"fce2a3")
		_:street(what,style)
	surface=null
func street(what,style):
	match what:
		"timbang":
			wood(-41,-16,82,16)
			trim(-43,-20,86)
			box(-33,-8,9,8,DARK,EDGE);box(24,-8,9,8,DARK,EDGE)
			box(-23,-26,46,8,"54776d",SKY)
			box(-12,-48,24,22,"34655c",SKY)
			ring(0,-39,15,INK);ring(0,-39,13,"bca27b");ring(0,-39,11,MILK)
			for j in range(1,10):
				r(cos(j*PI/10.)*9,-39-sin(j*PI/10.)*9,1,2,DARK)
			stroke(0,-38,-4,-47,"a33f35",2);ring(0,-38,2,INK)
			box(-4,-59,8,7,METAL,SKY)
			for j in 4:r(-14-j*3,-58-j*2,28+j*6,2,["26363b","657c81","8c9ca1","b5cecb"][j])
			r(-24,-65,48,1,INK)
		"laruan":
			wood(-39,-20,78,20)
			box(-42,-25,84,8,"8d513c",EDGE)
			for j in 6:
				var x=-34+j*12
				var y=-28-(3*j)%5
				box(x,y-7,12,11,["99533e","416264","b28653"][j%3],EDGE)
			ring(16,-41,12,"854132");ring(16,-42,9,"c7764a")
			r(14,-50,3,19,"d8b583");r(7,-43,19,3,"d8b583")
			for j in [-34,28]:box(j,-21,6,19,DARK,EDGE)
			box(-6,-17,12,12,"c69554",MILK)
		"rx":
			wood(-41,-63,82,62)
			for y in [-57,-39,-21]:
				r(-38,y,76,15,"294952")
				for i in 7:
					var x=-36+i*10
					var c=["9e4f3e","38816f","44688b","bc8c4b"][posmod(i+y,4)]
					box(x,y+2,10,13,"dbcfa8",MILK);r(x+1,y+5,8,4,c);r(x+3,y+11,5,1,DARK)
				trim(-41,y+14,82)
			trim(-44,-65,88)
		"kabaong":
			for x in [-50,41]:box(x,-12,9,12,DARK,EDGE)
			box(-59,-10,118,6,"623b3a",EDGE)
			box(-56,-26,112,18,"8e5940",EDGE)
			for x in [-51,-16,19]:
				box(x,-24,32,13,"683b33","b9804e",DARK)
				box(x+6,-20,20,5,"b78849","ffde91")
			box(-61,-32,122,8,"aa7450","e9b67a")
			box(-56,-37,112,7,"865336",EDGE)
			box(-50,-41,100,6,"bf8453",MILK)
			for j in 9:blossom(-21+5*j,-40-j%3*2,"ece0bf" if j%2 else "a7504e")
			for x in [-49,46]:
				r(x,-46,3,9,"f9e4ac");r(x+1,-49,1,4,"ffad54");shade(x,-48,"efb257")
		"showcase":
			box(-57,-30,114,31,"62433a",EDGE)
			box(-54,-27,108,22,"22424d","597475")
			for j in 7:
				var x=-50+j*15
				var c=["9d5144","679898","c39657","758d6b"][j%4]
				if style=="rx":
					box(x,-17,11,10,MILK,"ffffff")
					r(x+2,-15,8,3,c);r(x+2,-10,5,1,DARK)
					r(x+1,-20,9,3,c)
				elif style=="bag":
					box(x+2,-21,8,9,DARK,EDGE)
					box(x,-17,13,10,c,MILK);r(x+5,-14,3,2,MILK)
				else:
					r(x+4,-23,5,4,c);box(x+2,-20,9,13,c,SKY)
					r(x+2,-16,9,5,"f1d7ab");r(x+5,-15,4,2,c)
			for x in [-41,-13,18]:stroke(x,-6,x+14,-25,"b3e0da53",3)
			for x in [-20,18]:r(x,-26,2,21,METAL)
			trim(-59,-34,118)
			box(20,-45,28,11,"344144","87b5b6")
			r(24,-42,15,5,"13313e");r(26,-41,9,2,"90dcc4")
			if style=="rx":
				r(-41,-51,6,16,"9dbf8c");r(-46,-46,16,6,"9dbf8c")
		"wreath":
			for dx in [-16,16]:stroke(0,-47,dx,0,"9b6741",3)
			for j in 22:
				var x=cos(j*TAU/22.)*16
				var y=sin(j*TAU/22.)*17-43
				ring(x,y,6,"415642");blossom(x,y,"efe3bd" if j%3 else "b86459")
			for j in 5:r(-8+j,-33+j*3,5,4,"c19c60");r(6-j,-33+j*3,5,4,"c19c60")
			r(-17,-47,34,8,"ecd4a6");r(-11,-44,23,2,"855b49")
		"pasada":
			# Capiz side panels, galvanized canopy and a recessed service window.
			wood(-56,-57,112,57)
			box(-52,-54,69,34,"273839","8aa594")
			for x in [-48,-35,-22,-9,4]:
				r(x,-50,11,15,"496465");r(x,-49,10,2,"699890")
			r(-51,-33,67,12,"202a2d")
			box(19,-54,34,49,"e0cca0",MILK)
			r(21,-51,30,8,"38575b")
			for j in 5:
				r(23,-39+j*6,15-j%3*3,2,"805942");r(42,-39+j*6,8,2,DARK)
			wood(-56,-24,75,6)
			box(-42,-33,14,9,"868879",MILK)
			r(-40,-31,9,3,"214451");r(-13,-28,18,4,MILK)
			box(-62,-71,124,18,style,"9dcac1")
			for j in range(-60,60,6):r(j,-69,2,14,"18222864")
			r(-61,-57,122,2,SKY);r(-59,-54,118,3,"1e1b2860")
			box(-41,-78,82,15,"15373c","dda76b")
			words("BILIHAN NG TIKET",-41,-67,82,8)
			for x in [-52,52]:r(x-3,-54,6,3,"ffd27b");shade(x,-52,"ffc56a")
		"rail":
			for y in [-16,-9]:box(-49,y,98,5,"654633","c98952")
			for x in [-46,0,46]:
				box(x-4,-23,9,24,"82573e","deb477")
				r(x-3,-19,2,17,"a77752")
				for y in [-16,-9]:r(x,y+2,2,1,INK)
		"parola":
			box(-5,-6,10,7,"525152",SKY)
			box(-3,-42,6,38,"5b5142","bd9871")
			r(-2,-38,1,32,"ab8362")
			box(-7,-57,15,18,"8b6641",EDGE)
			r(-5,-55,11,13,"dea666");r(-3,-55,6,12,"ffe9a5")
			for i in 4:r(-2-2*i,-63+2*i,5+4*i,2,"384044")
			r(-10,-56,21,2,INK);shade(0,-49,"ffc775")
		"banka":
			for x in [-32,28]:stroke(x,-26,x-7,0,"493732",3);stroke(x,-26,x-7,0,"d5a16b")
			box(-46,-3,92,4,"978054","ead6a0")
			box(-42,-29,94,4,"70604f",MILK)
			for j in 8:r(-55+j*2,-21+j*2,110-j*4,2,[INK,MILK,"4e898f","265164","a25336","ba6b42",DARK,INK][j])
			for x in [-33,28]:r(x,-39,3,19,DARK)
			box(-38,-42,75,6,style,"e9b263")
			for j in range(-36,36,7):r(j,-41,3,4,"f6db9c55")
		"valve":
			box(-8,-52,16,52,"776456","c2aaa0")
			r(-6,-49,4,47,"ad8863");r(3,-49,3,47,"4b3e38")
			for y in [-50,-11]:box(-12,y,24,8,METAL,SKY)
			for j in 4:ring(0,-27,18-j,["202635","d59364","b65139","25333b"][j])
			for j in 6:stroke(0,-27,cos(j*TAU/6)*15,-27+sin(j*TAU/6)*15,"c15d41",3)
			ring(0,-27,5,INK);ring(0,-27,3,"e7b57d")
		"banderitas":
			for i in 17:
				var x=i*16-128
				var y=-roundi(x*x/1070.)
				stroke(x,y,x+16,-roundi((x+16)*(x+16)/1070.),DARK)
				for j in 6:r(x+j,y+1+j*2,12-j*2,2,["c34f47","d7ac51","457d80","e0ce9a"][i%4])
		"bumper":
			box(-70,-8,140,8,"353735","b29e66")
			for j in range(-68,62,12):
				for n in 5:r(j+n,-2-n,6,1,"e2b657")
		"cell":
			box(-82,-67,164,67,"243039",METAL)
			for y in range(-60,-18,9):r(-78,y,154,1,"364149")
			for a in [-68,5]:
				for j in [-1,1]:box(a+32+j*26,-19,4,15,METAL,SKY)
				box(a,-25,61,12,"889688","dbc9a6")
				box(a+3,-29,16,9,"bbb295",MILK)
			for x in range(-80,82,10):box(x,-65,4,63,"545f62",SKY);r(x+1,-63,1,60,"96a59e")
			for y in [-66,-35,-8]:box(-82,y,164,5,METAL,SKY)
			box(4,-42,14,15,"a1834b",EDGE)
			r(10,-37,3,6,DARK)
