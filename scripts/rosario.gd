extends "res://scripts/bayan_art.gd"
## San Rosario. All artwork uses integer map pixels, with separate depth for each row.
const BRONZE="986033"
const HONEY="f3c476"
const GILT="c28b46"
const IVORY="fff2c9"
const WALNUT="522e2c"
const RED="7f3040"
const JADE="21505a"
const ROWS=[214,263,312]
const BANKS=[213,475]
const WINDOWS=[146,218,470,542]
const FLAMES=[[253,110],[259,104],[265,111],[310,106],[316,112],[372,112],[378,106],[423,111],[429,104],[435,110]]
var choir=false
var age=0.0
var pane_texture: ImageTexture

static func layer(w,part,z):
	var piece=new()
	piece.kind=part
	piece.choir=w.kind=="wing_church"
	piece.name=part+str(z)
	piece.z_index=z
	piece.set_process(part=="Candles")
	w.add_child(piece)
	return piece

static func furnish(w):
	w.exits.exit=Vector2(344,338)
	w.place_names.exit="Lumabas"
	# The altar rail is set back so the church records at (344,126) remain in reach.
	w.room_bounds=Rect2(111,149,466,196)
	# Show the chancel and both stands in the indoor map.
	w.solids.append(Rect2(289,114,110,30))
	w.solids.append(Rect2(155,124,54,20))
	w.solids.append(Rect2(483,124,46,21))
	if w.kind=="church":
		# The choir is also reachable after the investigation menu advances.
		w.exits.wing_church=Vector2(506,155)
	w.npc_positions[w.kind]=Vector2(299,211)
	w.host_path.assign([Vector2(299,211),Vector2(301,248),Vector2(292,184)])
	for x in [124,181,242,446,560]:
		for y in [177,232,282]:
			w.walk_points.append(Vector2(x,y))
	layer(w,"Rosario",-10)
	layer(w,"Candles",146)
	for y in ROWS:
		var row=layer(w,"Pews",y)
		row.position.y=y
		for x in BANKS:
			w.solids.append(Rect2(x-65,y-16,130,17))
			w.contact_shadow(Vector2(x+1,y+1),Vector2(68,5),.33)
	for x in [126,562]:
		w.solids.append(Rect2(x-10,316,20,12))
		w.contact_shadow(Vector2(x,328),Vector2(13,4),.32)
	layer(w,"Palms",328)
	var light=ColorRect.new()
	light.name="Silaw"
	light.size=w.S
	light.z_index=490
	light.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://scripts/rosario_light.gdshader")
	mat.set_shader_parameter("choir",w.kind=="wing_church")
	light.material=mat
	w.add_child(light)

func _process(delta):
	var last=floori(age*9.0)
	age+=delta
	if last!=floori(age*9.0):queue_redraw()

func _draw():
	match kind:
		"Rosario":
			nave()
			rear_wall()
			steps()
			if choir:organ()
			else:retablo()
			for x in [253,435]:
				silver_vase(x,136)
			if choir:
				hymnals(182)
				hymnals(506)
			else:
				votives(182)
				ambo(506)
			for x in [103,585]:
				for y in [181,255,330]:sconce(x,y)
		"Pews":
			for x in BANKS:pew(x)
		"Palms":
			for x in [126,562]:palm(x,328)
		"Candles":candlelight()

func lozenge(x,y,n,tone):
	for i in range(-n,n+1):
		var radius=n-absi(i)
		r(x-radius,y+i,2*radius+1,1,tone)

func flower(x,y,col):
	r(x-1,y-3,3,7,col)
	r(x-3,y-1,7,3,col)
	r(x-1,y-1,3,3,BRONZE)
	r(x,y,1,1,HONEY)

func nave():
	# Cutaway walls, tiled floor and the threshold to Rosario.
	r(0,0,688,384,"091421")
	frame(89,40,510,315,"312730","080f1a")
	r(93,43,502,306,"805441")
	r(98,98,492,247,"776453")
	var tiles=["958371","988674","a08d79","998673","a28e7c","998978"]
	for j in 12:
		for i in 22:
			var x=102+i*22
			var y=106+j*20
			var k=posmod(i*31+j*13+i*j*7+int(i*i*.55),47)
			r(x,y,21,19,tiles[k%6])
			r(x,y,21,1,"ffe7b344")
			r(x,y,1,18,"fbe3b020")
			r(x+1,y+18,20,1,"35233323")
			if k%3==0:r(x+2+k%11,y+6,3,1,"46343626")
			if (i+j)%2==0:
				lozenge(x-1,y-1,2,"62554f")
				r(x-1,y-1,1,1,"d6bc8f")
	for x in [103,585]:
		r(x-9,46,18,300,"261f2a")
		r(x-6,46,12,300,"735047")
		r(x-2,46,4,300,"9a7259")
		for y in range(119,344,25):
			frame(x-6,y,12,24,"614436",DARK)
			r(x-5,y+1,10,1,"aa7a55")
	for x in BANKS:
		# Brass inlay surrounds each bank and leaves the side aisles clear.
		r(x-74,168,148,162,"49374134")
		for y in [166,328]:
			r(x-76,y,152,3,"48373a")
			r(x-75,y+1,150,1,"c49662")
		for dx in [-76,73]:
			r(x+dx,166,3,165,"48373a")
			r(x+dx+1,167,1,163,"c49662")
		for dx in [-74,73]:
			for y in [168,327]:
				lozenge(x+dx,y,5,"4d3433")
				lozenge(x+dx,y,3,GILT)
				lozenge(x+dx,y,1,"ffe3a0")
		for y in ROWS:
			r(x-64,y-12,131,19,"33203430")
			r(x-59,y+6,120,3,"3820321d")
	carpet()
	for x in [92,366]:
		frame(x,345,230,9,WALNUT)
		r(x+1,346,228,2,"c08a58")
		r(x+1,350,228,2,"83553d")
		for j in range(x+5,x+226,18):r(j,349,2,4,DARK)
	r(322,344,44,10,"6f605a")
	r(322,344,44,2,"d4bb99")
	r(322,349,44,1,"342c34")

func carpet():
	var fabric="27585c" if choir else RED
	frame(304,139,80,206,fabric,"3d2831")
	r(310,145,68,199,"2d16224d")
	r(314,145,60,199,fabric)
	for x in [306,312,375,381]:
		r(x,149,1,195,"dca662")
	for y in range(156,343,8):
		for x in [309,378]:lozenge(x,y,1,"e8bb77")
	for y in range(166,329,26):
		lozenge(344,y,12,"f8d89728")
		lozenge(344,y,11,fabric)
		lozenge(344,y,8,"210e201f")
		flower(344,y,"e1ac6750")
		for x in [321,367]:
			lozenge(x,y,3,"e8bd8827")
			lozenge(x,y+12,1,"cca05c69")
	for y in range(161,345,3):r(315,y,58,1,"2b13200d")
	r(305,341,78,1,"e1b273")

# Rounded stone and timber arches with crisp stepped edges.
func arch(x,y,rx,ry,bottom,col):
	for dy in ry:
		var half=roundi(rx*sqrt(1.0-pow((ry-dy-.4)/ry,2)))
		r(x-half,y+dy,half*2+1,1,col)
	r(x-rx,y+ry,rx*2+1,bottom-y-ry+1,col)

func rear_wall():
	r(99,44,490,85,"574d4b")
	var blocks=["96806a","9c8872","a38d77","a8967b","988775"]
	for j in 8:
		for i in 18:
			var x=99+i*29-(14 if j%2==0 else 0)
			var y=45+j*10
			var start=maxi(x,99)
			var width=mini(x+28,589)-start
			if width<2:continue
			r(start,y,width,9,blocks[(i+3*j+i*j)%5])
			r(start,y,width,1,"f1cc9e54")
	r(99,106,490,22,WALNUT)
	for x in range(100,580,17):
		frame(x,108,16,18,"734330",DARK)
		r(x+2,109,12,1,"b57749")
		r(x+3,112,10,12,"593328")
	r(99,104,490,2,GILT)
	r(99,127,490,2,"312430")
	r(107,129,474,3,"392b3763")
	for x in WINDOWS:glass_window(x)
	for x in [105,182,242,446,506,583]:pilaster(x)
	frame(91,40,506,7,"69412d")
	r(93,41,502,1,GILT)
	r(93,45,502,1,BRONZE)
	for x in range(110,580,7):
		r(x,47,4,3,WALNUT)
		r(x,47,3,1,"b88350")
	for x in [182,506]:lantern(x)

func glass_window(x):
	arch(x,49,23,21,114,"493436")
	arch(x,50,21,21,112,"c29a6b")
	arch(x,52,19,19,111,"604338")
	arch(x,53,18,18,110,"162136")
	arch(x,55,16,16,109,"34728b")
	# Reuse one pixel texture for the four leaded panes.
	if not pane_texture:
		var pane=Image.create(31,54,false,Image.FORMAT_RGBA8)
		for i in range(-15,16):
			var y0=71-roundi(sqrt(256-i*i))
			for y in range(y0,109):
				var a=posmod(i+y,12)
				var b=posmod(i-y,12)
				var c="427b99" if a>b else "59a1ad"
				if a+b<8:c="4b6895"
				if absi(i)>=13 or y<y0+3:c="e5a350" if y%8<6 else "b65044"
				if a==0 or b==0 or absi(i)==12 or y==y0+3:c="21314a"
				pane.set_pixel(i+15,y-55,Color(c))
		pane_texture=ImageTexture.create_from_image(pane)
	draw_texture(pane_texture,Vector2(x-15,55))
	for j in [-6,0,6]:r(x+j,74,1,36,"1c283d")
	for y in [82,102]:r(x-16,y,33,1,"1c283d")
	for dx in [-8,8]:
		lozenge(x+dx,92,5,"203045")
		lozenge(x+dx,92,4,"ad4844")
		lozenge(x+dx,92,2,"ffe29b")
	oval(x,70,12,12,"192838")
	oval(x,70,11,11,"cb8d43")
	oval(x,70,10,10,"1d3e5b")
	for i in 8:
		var p=Vector2.from_angle(i*TAU/8)*7
		lozenge(x+roundi(p.x),70+roundi(p.y),2,"ffdc71" if i%2==0 else "5dd2c3")
	oval(x,70,4,4,"df7848")
	lozenge(x,70,2,"fff1b3")
	frame(x-24,110,49,5,"a88260")
	r(x-23,111,47,1,"eed3a0")
	r(x-21,115,43,2,"281f2b75")

func pilaster(x):
	frame(x-8,46,17,84,"635054")
	r(x-6,48,12,80,"ad9070")
	for dx in [-5,-1,3]:
		r(x+dx,55,2,60,"765c50")
		r(x+dx,55,1,60,"e1bd8c")
	for y in [48,54,114,119,125]:
		frame(x-10,y,21,6,"926843")
		r(x-9,y+1,19,1,"edc182")

func lantern(x):
	r(x,47,1,30,DARK)
	for y in range(52,77,5):r(x-1,y,3,2,GILT)
	lozenge(x,88,11,WALNUT)
	lozenge(x,88,9,GILT)
	frame(x-7,81,15,13,"b55c31")
	r(x-5,82,11,10,HONEY)
	r(x-3,82,7,10,IVORY)
	for dx in [-4,4]:r(x+dx,82,1,11,"b17438")
	for y in [80,93]:
		r(x-8,y,17,2,DARK)
		r(x-7,y,15,1,GILT)
	lozenge(x,99,2,GOLD)

func steps():
	for j in 3:
		var half=122-j*7
		var y=151-7*j
		frame(344-half,y,half*2,8,"9a816d","513d3b")
		r(345-half,y+1,half*2-2,3,"d6ba90")
		r(345-half,y+1,half*2-2,1,"f8dca9")
		for dx in range(18,half,32):
			for side in [-1,1]:r(344+dx*side,y+1,1,6,"60464b6e")
		r(311,y,66,7,"55283b" if not choir else "193645")
		r(311,y,66,3,"994338" if not choir else "33675d")
		for x in [314,373]:r(x,y,1,7,GOLD)
	r(237,118,214,18,"b59976")
	r(238,118,212,5,"5034316b")
	for x in [182,253,344,435,506]:
		oval(x,137,50 if x==344 else 21,5,"2318296b")

func column(x):
	frame(x-6,57,13,67,WALNUT)
	r(x-4,61,9,53,"a46334")
	for dx in [-4,-1,2]:
		r(x+dx,63,2,51,BRONZE)
		r(x+dx,63,1,50,HONEY if dx<1 else GILT)
	for y in [53,58,109,114,119]:
		frame(x-8,y,17,5,"a66a39",WALNUT)
		r(x-7,y+1,15,1,HONEY)
	for dx in [-6,6]:lozenge(x+dx,59,2,GOLD)

func retablo():
	# A gilded wooden retablo with shallow side niches.
	frame(253,58,183,67,"633327",DARK)
	for x in [277,411]:
		arch(x,51,20,14,119,WALNUT)
		arch(x,54,19,13,118,GILT)
		arch(x,56,17,12,117,"552829")
		arch(x,59,14,15,110,"391f2c")
		arch(x,62,12,16,110,"852f36")
		for i in [-10,-6,7,10]:r(x+i,75,2,35,"602637")
		for i in range(-8,9,4):
			lozenge(x+i,74-abs(i),1,HONEY)
		r(x,82,1,18,GILT)
		for k in 3:
			lozenge(x-3,85+5*k,2,GILT)
			lozenge(x+3,85+5*k,2,GILT)
		flower(x,79,HONEY)
		for y in [101,106,116]:
			frame(x-16,y,33,4,BRONZE,WALNUT)
			r(x-14,y+1,29,1,HONEY)
	frame(295,49,99,75,DARK)
	arch(344,37,48,28,119,"3a2427")
	arch(344,39,46,27,117,GILT)
	arch(344,41,44,25,116,"653623")
	arch(344,44,40,24,115,"b27839")
	arch(344,46,38,23,114,"162832")
	arch(344,48,35,21,113,JADE)
	for j in 32:
		var angle=TAU*j/32.
		var dir=Vector2.from_angle(angle)
		var len=29 if j%2==0 else 24
		for d in range(13,len):
			var p=(dir*d).round()
			r(344+p.x,74+p.y,1,1,"ebad52" if j%2==0 else "ad7840")
	oval(344,74,16,16,"b67634")
	oval(344,74,15,15,"70432c")
	oval(344,74,14,14,"f1b94d")
	oval(344,74,12,12,"ffd97e")
	for x in [256,298,390,432]:column(x)
	for x in [308,380]:
		r(x-2,71,5,43,BRONZE)
		r(x-1,71,1,43,HONEY)
	for x in range(262,434,9):lozenge(x,119,2,GOLD)
	# Bevels, caps and a dark edge keep the cross readable in the candle glow.
	for spec in [[5,"382129"],[4,"ffc767"],[3,"8a4a29"],[2,"a9592e"]]:
		var n=spec[0]
		r(344-n,56,n*2+1,52,spec[1])
		r(326,73-n,37,n*2+1,spec[1])
	r(342,57,1,48,"de9246")
	r(326,71,36,1,"edac5a")
	for at in [Vector2(344,56),Vector2(326,73),Vector2(362,73)]:
		lozenge(at.x,at.y,5,WALNUT)
		lozenge(at.x,at.y,4,HONEY)
		lozenge(at.x,at.y,2,BRONZE)
	lozenge(344,73,3,IVORY)
	frame(331,104,27,6,GILT,WALNUT)
	frame(326,108,37,7,BRONZE,WALNUT)
	frame(294,117,101,26,WALNUT)
	for x in [302,367]:
		panel(x,120,20,21,"75412e")
		flower(x+10,131,GILT)
	frame(291,139,107,5,BRONZE,WALNUT)
	r(293,140,103,1,HONEY)
	frame(290,114,109,13,"dcbe92",WALNUT)
	r(291,115,107,5,IVORY)
	for x in range(292,396,5):
		r(x,121,3,7,"fcebbf")
		r(x+1,124,1,1,"a78058")
	frame(331,115,27,26,"91293a",GILT)
	for x in [334,354]:r(x,116,1,22,HONEY)
	r(343,120,3,16,GOLD)
	r(338,125,13,2,HONEY)
	book(344,116)
	for a in FLAMES:candle(a[0],a[1],116 if abs(a[0]-344)<40 else 123)

func book(x,y):
	frame(x-11,y-5,23,7,"723a30")
	for dx in [-9,1]:
		r(x+dx,y-6,9,6,IVORY)
		r(x+dx+1,y-4,6,1,"956448")
		r(x+dx+1,y-2,5,1,"c69266")
	r(x,y-5,1,6,BRONZE)
	r(x+2,y-2,1,6,RED)

func candle(x,y,base):
	frame(x-2,y,5,base-y+1,BRONZE,WALNUT)
	r(x-1,y,3,base-y-2,IVORY)
	r(x+1,y+1,1,base-y-3,"dc914e")
	r(x-3,base-2,7,2,GILT)
	r(x-2,base-2,4,1,HONEY)

func silver_vase(x,y):
	for i in 13:
		var dir=Vector2.from_angle(-.5-i*.18)
		for d in range(2,18+i%5):
			var v=(dir*d*Vector2(1.0,1.1)).round()
			r(x+v.x-1,y-14+v.y,3,3,["264736","5d8144","355f42"][i%3])
	for i in 14:
		var p=Vector2.from_angle(2.4*i)*(4+.7*i)
		flower(x+roundi(p.x),y-25+roundi(p.y),IVORY if i%3 else "df7471")
	oval(x,y-10,7,8,DARK)
	oval(x,y-10,6,7,"718888")
	r(x-4,y-14,2,8,"cddac2")
	for j in [-18,-4]:
		frame(x-7,y+j,15,4,GILT,WALNUT)
		r(x-5,y+j+1,9,1,HONEY)

func votives(x):
	for dx in [-21,17]:frame(x+dx,120,5,25,OAK)
	for j in 2:
		var y=113+10*j
		frame(x-27,y+7,55,6,WALNUT)
		r(x-25,y+8,51,1,GILT)
		for i in range(-21,22,7):
			frame(x+i-2,y,6,7,"962b37" if i%2 else "c6883d")
			r(x+i-1,y+1,4,2,"ffb357")
			r(x+i-1,y+3,1,2,"e97648")

func ambo(x):
	frame(x-19,141,39,5,OAK)
	panel(x-15,116,31,26,WALNUT)
	# The paired notes indicate the way to the choir loft.
	r(x-4,125,2,10,HONEY)
	r(x+5,123,2,10,HONEY)
	for i in 9:r(x-3+i,125-floori(i*.25),1,3,HONEY)
	oval(x-6,135,3,2,HONEY)
	oval(x+3,133,3,2,HONEY)
	frame(x-21,113,43,9,OAK)
	r(x-19,114,39,2,GILT)
	book(x,116)
	r(x+15,102,1,12,INK)
	r(x+12,100,3,3,INK)
	r(x+8,99,5,3,INK)

func organ():
	frame(254,48,181,83,WALNUT)
	for x in [262,301,387,426]:column(x)
	for x in [281,344,407]:
		var mid=x==344
		var span=38 if mid else 19
		var top=38 if mid else 54
		arch(x,top,span,14,115,WALNUT)
		arch(x,top+2,span-2,13,114,GILT)
		arch(x,top+5,span-4,13,112,"192c39")
		var count=5 if mid else 2
		for i in range(-count,count+1):
			var k=x+i*6
			var y=top+8+absi(i)*4
			frame(k-3,y,7,112-y,"94603a")
			r(k-2,y+2,3,106-y,GILT)
			r(k-2,y+2,1,105-y,IVORY)
			r(k-2,y+4,5,1,HONEY)
			r(k-2,97,5,4,WALNUT)
			r(k-2,98,4,1,HONEY)
		frame(x-span,109,span*2+1,6,BRONZE,WALNUT)
		r(x-span,110,span*2,1,HONEY)
	panel(292,114,104,27,WALNUT)
	for y in [117,124]:
		frame(301,y,86,8,IVORY)
		for i in 21:
			r(302+i*4,y,1,7,DARK)
			if i%7 not in [2,6]:r(303+i*4,y,2,4,INK)
	book(344,112)
	wood(312,135,64,10)

func hymnals(x):
	frame(x-33,112,66,31,WALNUT)
	for i in 14:
		var h=11+i%4
		frame(x-28+i*4,133-h,5,h,["904340","40847b","d89950"][i%3])
		r(x-27+i*4,130,3,1,HONEY)
	wood(x-34,134,68,7)
	wood(x-34,111,68,6)
	book(x+8,112)

func sconce(x,y):
	frame(x-10,y-36,21,39,WALNUT)
	frame(x-7,y-33,15,32,"886049")
	for j in [-36,-5]:
		frame(x-12,y+j,25,6,"71452e")
		r(x-11,y+j+1,23,1,GILT)
	lozenge(x,y-18,8,"38252c")
	frame(x-5,y-26,11,16,BRONZE)
	r(x-3,y-25,7,13,"ffac48")
	r(x-2,y-24,5,10,"ffefb6")
	for j in [-26,-13]:r(x-6,y+j,13,1,HONEY)
	lozenge(x,y-8,2,GILT)

func pew(x):
	# Back rail, hymn-book rack, carved end cheeks and a kneeler.
	r(x-62,-2,124,5,"24182368")
	frame(x-62,-23,124,18,"75412b")
	r(x-60,-21,120,3,"c98a51")
	r(x-59,-18,118,7,"372734")
	for i in range(-53,56,12):r(x+i,-19,5,8,"603b2e")
	frame(x-62,-14,124,11,"90533a")
	r(x-60,-13,120,3,"b97346")
	r(x-60,-11,120,1,"d89455")
	frame(x-63,-26,126,13,"79412e")
	r(x-62,-25,124,2,"d39456")
	r(x-62,-23,124,1,"9e5832")
	for offset in [-57,-18,21]:
		frame(x+offset,-21,36,7,"723c2c",WALNUT)
		r(x+offset+2,-16,32,1,"a66238")
		r(x+offset+4,-20,12,1,"ad63354a")
	r(x-50,-4,100,2,"341f24")
	for dx in [-59,59]:
		frame(x+dx-6,-26,13,27,WALNUT)
		frame(x+dx-5,-24,11,20,OAK,WALNUT)
		r(x+dx-4,-23,1,18,"cc8148")
		oval(x+dx,-26,6,5,DARK)
		oval(x+dx,-26,5,4,"955635")
		r(x+dx-3,-29,6,1,HONEY)
		lozenge(x+dx,-25,2,GILT)
		r(x+dx-1,-20,2,11,"5b3026")
		r(x+dx-3,-17,6,2,"5b3026")
		frame(x+dx-7,-4,15,5,"78452e")
	if choir:
		for dx in [-29,29]:
			frame(x+dx-2,-39,5,19,DARK)
			frame(x+dx-13,-43,27,10,DARK)
			book(x+dx,-37)
	else:
		var at=x+(-34 if (int(position.y)+x)%3==0 else 30)
		frame(at-7,-19,15,6,RED if x<344 else JADE)
		r(at-5,-18,11,1,"e6bd7b")
		r(at-9,-15,19,2,WALNUT)

func palm(x,y):
	for i in 11:
		var d=Vector2.from_angle(-.23-i*.27)
		for j in range(23):
			var p=Vector2(roundi(j*d.x*.63),roundi(j*d.y*1.5+j*j*.035))
			var width=2 if j>14 or j<6 else 4
			r(x+p.x-1,y-20+p.y,width,3,["294537","567441","87a351","304931"][i%4])
			if j%3==0:r(x+p.x,y-20+p.y,1,2,"8f9a5b")
	frame(x-8,y-15,17,16,"885039")
	frame(x-10,y-17,21,5,"ab6943")
	r(x-7,y-16,15,1,"e2a55e")
	r(x-5,y-12,2,9,"c48352")
	r(x+3,y-12,4,10,WALNUT)

func flame(x,y,i):
	var shift=roundi(sin(age*5+i)*.8)
	var h=3+roundi(sin(age*8+i*1.4))
	oval(x,y-3,5,5,"ff9e401b")
	r(x-1,y-h-1,3,h,"ff903b")
	r(x+shift,y-h-2,1,2,HONEY)
	r(x,y-h,1,h,IVORY)

func candlelight():
	for i in WINDOWS.size():
		var glow=Color(["7ce1df","edac72","e18b94","79bde5"][i%4])
		for j in 5:
			glow.a=.07+.022*sin(age*.6+i)
			draw_rect(Rect2(WINDOWS[i]-13+j*3,133+j*5,21,4),glow)
	if not choir:
		for i in FLAMES.size():flame(FLAMES[i][0],FLAMES[i][1],i)
		for j in 2:
			for i in range(-21,22,7):
				if (i+j)%4!=0:flame(182+i,114+10*j,i+3*j)
	for i in 32:
		var p=Vector2(WINDOWS[i%4]+sin(i*2.6+age*.39)*16,95+fposmod(i*26.84-age*3,112))
		var a=maxf(0,sin(i*3.77+age*1.05))*.45
		draw_rect(Rect2(p.round(),Vector2.ONE),Color(1,.88,.61,a))
