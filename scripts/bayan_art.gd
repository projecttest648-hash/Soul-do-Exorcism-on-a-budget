extends Node2D
## Pixel fixtures. Origins are at the middle of the base, in 688 × 384 map pixels.
const D=preload("res://scripts/district_data.gd")
const INK="252532"
const DARK="332834"
const PINE="1d4645"
const GOLD="e2ae62"
const PAPER="ffedc7"
const OAK="975737"
const EDGE="562f29"
const MINT="98cbb2"
var kind=""
var detail=""

static func put(w,key,x,y,caption="",foot=Vector2.ZERO,z=-999):
	var item=new()
	item.kind=key
	item.detail=caption
	item.position=Vector2(x,y)
	item.z_index=y if z==-999 else z
	w.add_child(item)
	if foot.x>0:
		w.contact_shadow(Vector2(x,y-1),Vector2(foot.x*.55,4),.23)
		w.solids.append(Rect2(x-foot.x*.5,y-foot.y,foot.x,foot.y+1))
	return item

func r(x,y,width,height,c):
	draw_rect(Rect2(x,y,width,height),Color(c))
func frame(x,y,width,height,fill,border=INK):
	r(x,y,width,height,border)
	r(x+1,y+1,width-2,height-2,fill)
func oval(x,y,rx,ry,c):
	for j in range(-ry,ry+1):
		var half=roundi(rx*sqrt(maxf(0,1-pow(j/float(ry+.25),2))))
		r(x-half,y+j,2*half+1,1,c)
func title(s,x,y,width,px,c=PAPER):
	var font=ThemeDB.fallback_font
	while px>6 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_CENTER,-1,px).x>width:px-=1
	draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER,width,px,Color(c))
func plaque(s,x,y,width,c=PINE):
	frame(x,y,width,16,"ae7d45",DARK)
	frame(x+2,y+2,width-4,12,c,"593b28")
	r(x+1,y+1,width-2,1,GOLD)
	title(s,x+3,y+11,width-6,9)
func wood(x,y,width,h):
	frame(x,y,width,h,OAK,EDGE)
	r(x+1,y+1,width-2,2,"d49a5f")
	r(x+2,y+h-4,width-3,3,"6a372c")
	for j in range(5,h-2,5):
		r(x+2,y+j,width-4,1,"6c37274f")
		if width<10:continue
		var dx=posmod(13*j,width-9)
		r(x+dx+2,y+j-1,6,1,"e5995152")
func panel(x,y,width,h,c):
	frame(x,y,width,h,"c68d54",EDGE)
	frame(x+2,y+2,width-4,h-4,c,"6c402c")
	r(x+3,y+h-4,width-6,1,"ffffff25")
func lamp(x,y):
	r(x-1,y-14,2,15,INK)
	frame(x-4,y,9,11,"dba161")
	r(x-2,y+2,5,7,"fff3b3")
	r(x-5,y-1,11,2,EDGE)
	for j in [16,12,8]:oval(x,y+5,j,j,"ffe98b11")
func seal(x,y,scale_px=1.):
	draw_set_transform(Vector2(x,y),0,Vector2.ONE*scale_px)
	for spec in [[27,PINE],[25,GOLD],[23,"305d5a"],[19,"d6ad67"],[18,"4e8580"]]:
		oval(0,0,spec[0],spec[0],spec[1])
	oval(0,-7,6,6,"ffdc83")
	for j in 12:
		var dx=roundi(cos(j*TAU/12)*21)
		var dy=roundi(sin(j*TAU/12)*21)
		r(dx-1,dy-1,2,2,PAPER)
	for j in 8:
		r(-14+2*j,-j,28-4*j,1,"fff2c1")
	r(-13,1,26,2,PAPER)
	for j in [-10,-4,3,9]:r(j,3,3,6,PAPER)
	r(-12,10,24,2,GOLD)
	r(-8,13,16,1,PAPER)
	draw_set_transform(Vector2.ZERO)
func office_door(x,label_text):
	r(x-24,82,51,59,"301f254a")
	wood(x-23,78,46,61)
	frame(x-19,81,38,57,DARK)
	for xx in [x-18,x+1]:
		wood(xx,83,17,54)
		frame(xx+2,86,13,24,"376266")
		r(xx+3,87,11,7,"68928a")
		r(xx+4,88,2,18,"cde3c345")
		for j in [94,101]:r(xx+2,j,13,1,EDGE)
		r(xx+8,86,1,23,EDGE)
		panel(xx+2,112,13,22,"75412d")
		frame(xx+12 if xx<x else xx+2,111,3,6,GOLD)
	wood(x-25,76,50,6)
	r(x-25,137,50,3,"564941")
	r(x-25,138,50,1,"e3c895")
	frame(x-23,142,46,9,"42736b","72634c")
	r(x-19,144,38,1,"81a18a")
	plaque(label_text,x-41,61,82)
func lobby():
	r(0,0,688,384,"0a1724")
	frame(29,39,630,314,"594636")
	frame(33,42,622,308,"c6b999")
	for i in 22:
		for j in 11:
			var x=36+28*i
			var y=137+j*19
			r(x,y,27,18,"cdbf9e" if (i+j)%2 else "c5b999")
			r(x,y,27,1,"e3d5b7")
			r(x,y,1,18,"e3d5b7")
			r(x-1,y-1,2,2,"928574")
	for x in [46,285,400,639]:
		r(x,139,3,205,"486862")
		r(x+4,139,1,205,"8a613d")
	for y in [185,192,331]:r(37,y,614,2,"8d7855")
	frame(294,199,100,133,"234d4b","67432a")
	frame(297,202,94,127,"2f6660","e0b575")
	frame(301,206,86,119,"30625e","b3925d")
	for y in range(210,325,7):
		for x in [305,382]:r(x,y,2,3,"d3bd89")
	seal(344,235)
	for side in [-1,1]:
		for j in 6:r(343+side*(6+j*3),279-j,3,2,GOLD)
	r(35,43,618,94,"c99a67")
	r(35,48,618,88,"ddc494")
	r(35,59,618,7,"b59a71")
	wood(35,106,618,33)
	for x in range(36,642,12):r(x,111,2,26,"613b2c")
	wood(35,105,618,5)
	wood(35,135,618,5)
	for x in [35,103,193,283,373,463,553,643]:
		frame(x-4,57,11,83,"c2a479","5e473c")
		r(x-2,59,4,80,"ffe6b4")
		for y in [59,124,134]:wood(x-7,y,17,6)
		if x>103 and x<643:lamp(x,86)
	wood(30,40,628,7)
	frame(36,46,616,14,PINE,"996432")
	r(37,47,614,1,"deb877")
	title("SAN ISIDRO   •   "+tr("Munisipyo").to_upper(),198,57,292,11,"ffdea1")
	for key in D.DEPARTMENTS:office_door(D.DEPARTMENTS[key].x,tr(D.ROOMS[key][0]).to_upper())
	for x in [31,648]:
		wood(x,139,9,207)
		for y in range(142,333,45):r(x,y,9,2,GOLD)
	for x in [31,365]:wood(x,345,292,7)
	r(323,345,42,6,"a58260")
	r(323,347,42,2,PAPER)
func flag():
	oval(0,-2,9,3,DARK)
	r(-1,-68,3,66,EDGE)
	r(0,-67,1,63,GOLD)
	oval(0,-68,2,2,GOLD)
	r(2,-63,24,33,"274f94")
	r(2,-46,24,17,"b03a37")
	for i in 13:r(2+i,-63+i,1,33-i*2,"fbefd1")
	oval(6,-46,3,3,"f2b44b")
	r(21,-63,3,34,"28212244")
func papers(x,y):
	frame(x,y,19,10,"cfa364",EDGE)
	r(x+2,y+1,15,8,PAPER)
	r(x+7,y,6,2,"606463")
	for j in 3:r(x+4,y+3+2*j,10-j,1,"948a73")
func register(x,y):
	frame(x-12,y-6,26,7,"717574")
	r(x-9,y-3,20,1,INK)
	r(x-4,y-12,8,6,DARK)
	frame(x-14,y-24,28,16,"657b76")
	frame(x-12,y-22,24,12,"173b44")
	r(x-10,y-21,18,2,"498280")
	for j in 3:r(x-9,y-18+2*j,10-j,1,MINT)
	r(x+4,y-14,6,2,"ffce7d")
func reception():
	wood(-64,-28,128,28)
	for x in [-60,42]:panel(x,-21,18,17,OAK)
	plaque(detail,-40,-21,80)
	wood(-68,-39,136,16)
	r(-67,-37,134,9,"d5a66c")
	r(-66,-28,133,2,"fee2a5")
	register(37,-30)
	papers(-41,-39)
	oval(6,-33,6,2,INK)
	oval(6,-35,4,3,"b08243")
	r(4,-38,3,2,PAPER)

func cup(x,y):
	oval(x,y,6,2,"663f34")
	oval(x,y-1,6,2,"f7dcae")
	frame(x+2,y-6,5,5,PAPER)
	r(x+3,y-5,3,2,OAK)
	frame(x-4,y-8,9,8,"cdb892")
	r(x-3,y-7,5,5,PAPER)
	r(x-3,y-7,7,2,EDGE)
	r(x-1,y-7,3,1,GOLD)

func cafe_wall():
	# Hand-painted chalk menu, subway tile and cup rails.
	r(103,92,481,40,"8a573c")
	for j in 5:
		for i in 31:
			r(104+15*i+7*(j%2),95+7*j,14,6,["b5825d","bb8f63","ce9b70"][(j*3+i*5)%3])
	wood(103,125,482,9)
	for x in [119,191,431,507]:
		for y in [108,125]:
			wood(x,y,62,4)
			for j in 4:
				var px=x+7+j*13
				if y==108:cup(px,y)
				else:
					frame(px-4,y-11,10,11,["743a29","38615a","b77446","945b36"][j])
					r(px-3,y-12,8,2,GOLD)
					r(px-2,y-8,6,4,"ffe1a5")
					r(px,y-7,3,2,EDGE)
	wood(276,51,136,70)
	frame(279,54,130,64,"183936")
	frame(282,57,124,58,"1a3c37","ae8d5c")
	title("KAPE NI KIKO",285,71,118,13,"ffdfa2")
	r(294,76,99,1,"ac996d")
	title(tr("Kape").to_upper()+"    •    "+tr("Salabat").to_upper(),285,90,118,9,"eee2be")
	title("PANDESAL",287,105,114,9,"9bd6bb")
	for x in [289,396]:r(x,65,3,3,GOLD)
	for x in [141,232,456,547]:
		r(x-1,46,2,21,INK)
		for i in 7:r(x-3-i,66+i,7+2*i,1,"653629")
		r(x-10,73,21,2,"ffc774")
		oval(x,76,4,3,"fff3c5")
		for j in [17,13,10,7]:oval(x,77,j,j,"ffc75e18")
func espresso(x,y):
	frame(x-20,y-27,41,27,"8b4d3d")
	frame(x-18,y-20,36,18,DARK)
	frame(x-21,y-29,43,10,"c8b78c")
	r(x-18,y-27,37,1,PAPER)
	for dx in [-14,-4,5,14]:oval(x+dx,y-24,2,2,"386457" if dx<0 else "863f30")
	for dx in [-9,9]:
		r(x+dx-4,y-19,9,3,"cbc5ab")
		r(x+dx-1,y-16,3,4,"879489")
		cup(x+dx,y-3)
		cup(x+dx,y-29)
	frame(x-21,y-4,43,5,"b6c7ba")
	for i in range(-18,19,4):r(x+i,y-3,2,3,"4a5651")
func pastry(x,y):
	frame(x,y-38,88,38,"255452")
	for j in 2:
		var yy=y-5-15*j
		r(x+2,yy,84,2,"ceab75")
		for i in 6:
			var xx=x+9+14*i
			oval(xx,yy-2,6,2,"572f23")
			if j:
				oval(xx,yy-5,6,5,"9b522f")
				oval(xx,yy-6,5,4,"dfa152")
				r(xx-3,yy-8,4,2,"ffdd87")
			else:
				r(xx-5,yy-9,11,8,"84402c")
				for n in [4,9]:r(xx-5,yy-n,11,2,"ffdfac")
				r(xx-1,yy-11,4,3,"d26144")
	r(x+1,y-37,86,36,"acdbe520")
	for dx in [8,30,62]:
		for i in 30:r(x+dx+15-int(i*.5),y-34+i,3,1,"ecfef42e")
	r(x+42,y-37,3,36,"a9b6a6")
	r(x,y-38,88,2,"f1deb7")
func coffee_bar():
	wood(-175,-27,350,27)
	for x in range(-173,170,6):r(x,-25,1,22,"673825")
	for x in [-150,65]:
		panel(x,-24,88,20,"76412c")
		for dx in range(5,84,6):r(x+dx,-21,1,14,"ae6b3b")
	wood(-178,-39,356,15)
	r(-176,-37,352,8,"e2be86")
	r(-176,-29,352,2,"ffe7ab")
	panel(-52,-23,104,20,PINE)
	for ox in [-42,19]:
		r(ox,-13,23,1,GOLD)
		r(ox+5,-11,13,1,"ae8152")
	for ox in [-9,0,9]:
		oval(ox,-13,3,5,GOLD)
		r(ox,-16,1,6,EDGE)
	espresso(-122,-32)
	pastry(81,-31)
	register(45,-30)
	for x in [-56,-36]:cup(x,-32)
	papers(-8,-39)
func booth():
	# Padded banquette and two place settings.
	for dx in [-41,34]:
		wood(dx,-21,7,20)
	wood(-46,-59,92,48)
	frame(-44,-56,88,29,"834031")
	for i in range(-41,40,14):
		r(i,-53,12,22,"af5b45")
		r(i+1,-52,10,2,"dc8256")
		r(i+6,-43,2,2,"773e32")
	frame(-45,-33,90,15,"c67d52")
	for dx in [-30,23]:wood(dx,-19,6,19)
	wood(-36,-32,72,18)
	r(-34,-30,68,12,"c38a52")
	r(-34,-19,68,2,"ffd185")
	for i in [-21,20]:
		oval(i,-23,10,4,EDGE)
		oval(i,-24,10,4,PAPER)
		oval(i,-25,6,3,"d89a54")
		r(i-3,-26,3,1,PAPER)
		cup(i+8,-28)
	frame(-4,-35,8,11,PINE)
	r(-2,-34,3,8,"78987b")
	for j in range(-4,5,4):
		r(j,-40,1,6,"527553")
		oval(j,-41+posmod(j,3),2,2,GOLD if j else "ffd3b3")
func server():
	frame(-24,-65,48,65,"526371")
	for i in 7:
		var y=-62+i*8
		frame(-21,y,42,8,"25323d")
		for j in 7:r(-18+j*3,y+2,1,4,"74828b")
		r(10,y+2,4,2,GOLD if i%3 else MINT)
		r(16,y+2,2,2,MINT)
	r(-19,-4,38,2,INK)
func archive():
	wood(-30,-63,60,63)
	for j in 3:
		var y=-59+j*18
		frame(-27,y,54,17,DARK)
		for i in 6:
			var c=["b5a16c","6c8d84","66798b","a36a4a"][posmod(i+j,4)]
			r(-25+i*8,y+2,7,14,c)
			r(-24+i*8,y+4,5,4,PAPER)
			r(-23+i*8,y+12,3,1,DARK)
	wood(-32,-65,64,5)
func sewing():
	wood(-29,-24,58,24)
	panel(-26,-21,52,17,"80472e")
	wood(-32,-29,64,10)
	for i in 6:
		r(-23+i*7,-32,7,24,["558c86","dad2ad","aa5044"][i%3])
		r(-22+i*7,-31,2,24,"ffeca339")
	frame(-16,-48,30,9,"37414a")
	frame(6,-46,10,20,"3f4546")
	r(-14,-40,6,6,INK)
	r(-11,-36,1,9,PAPER)
	r(-12,-46,21,1,GOLD)
	oval(14,-41,5,6,INK)
	oval(14,-41,3,4,"919b99")
	frame(-2,-54,6,7,"ba5747")
func bell():
	wood(-32,-72,8,72)
	wood(24,-72,8,72)
	wood(-35,-77,70,9)
	r(-3,-69,6,18,DARK)
	for j in 32:
		var dx=roundi(11+pow(j/31.,4)*8)
		r(-dx,-55+j,2*dx,1,"ab773b")
		r(-dx,-55+j,3,1,"653f2b")
		r(4,-55+j,4,1,"e8b654")
	frame(-21,-25,42,5,GOLD)
	oval(0,-19,5,4,"8b5a31")
	r(-1,-16,2,16,"ad9463")
func _draw():
	match kind:
		"lobby":lobby()
		"coffee":cafe_wall()
		"counter":coffee_bar()
		"flag":flag()
		"desk":reception()
		"booth":booth()
		"server":server()
		"archive":archive()
		"sewing":sewing()
		"bell":bell()
		"chalk":
			wood(-60,-36,120,36)
			frame(-57,-33,114,30,"244944")
			var subject={"204":"x² + y² = r²","202":"A  E  I  O  U","203":"1896    •    1898","301":"H₂O     •     O₂"}.get(detail,"")
			title(subject,-52,-15,104,12,"f2edca")
			r(-25,-5,11,2,PAPER)
			r(30,-7,15,4,EDGE)
		"counter_small":
			reception()
			pastry(-55,-33)
		"dispensary":
			wood(-40,-57,80,57)
			for j in 3:
				frame(-37,-54+j*13,74,13,PINE)
				for i in 8:
					var x=-34+i*9
					var y=-52+j*13
					r(x,y,7,10,PAPER)
					r(x,y+3,7,3,["b56146","578b87","c48a43"][(i+j)%3])
					r(x+1,y+8,3,1,INK)
			panel(-38,-14,76,13,PINE)
			r(-1,-12,3,9,MINT)
			r(-4,-9,9,3,MINT)
		"planter":
			frame(-30,-8,60,9,"9b5d43")
			r(-28,-2,56,2,"65352e")
			for x in range(-27,30,7):
				r(x,-6,1,5,"6c4231")
				r(x+1,-5,1,3,"bd7751")
			for x in [-27,23]:
				r(x,-7,4,7,DARK)
				r(x+1,-5,1,1,GOLD)
			r(-31,-8,62,2,"d1945a")
			for j in 19:
				var x=j*3-27
				var y=-10-posmod(j*3+int(position.x),5)
				oval(x,y,4,4,"234436")
				r(x-2,y,4,3,"416433")
				r(x-3,y-2,3,2,"81a344")
				r(x+1,y+1,3,2,"658943")
				if j%2:
					var c=["df6a48","ffeceb","f4ac4e"][posmod(j+int(position.x),3)]
					r(x-1,y-5,3,4,c)
					r(x-2,y-4,5,2,c)
					r(x,y-4,1,2,"ffe376")
		"pipe":
			frame(-9,-98,18,98,"548084")
			r(-7,-98,3,95,"98a491")
			r(4,-98,4,95,"28525b")
			for y in [-47,-14]:
				frame(-12,y,24,9,"647976")
				r(-10,y+1,20,1,GOLD)
			oval(0,0,10,5,DARK)
		"mark":seal(0,0,.8)
		"plaque":plaque(detail,-41,-16,82)
