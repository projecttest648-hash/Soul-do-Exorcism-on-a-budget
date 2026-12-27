extends Node2D
## Pixel scenery in native map coordinates. The world positions each prop by its feet.
# Native 136 x 100 cells. The two lower rows are closed shopfronts.
const MARKET_ATLAS=preload("res://assets/palengke91.png")
const MARKET_INDEX={"fish":0,"fruit":1,"books":2,"bakery":3,"rice":4,"flowers":5}
const Ball=preload("res://scripts/basketball.gd")
const INK:=Color("#242333")
const WOOD:=Color("#764534")
const BRICK:=Color("#ab5440")
const MID:=Color("#b57c50")
const LIGHT:=Color("#e5c593")
const CREAM:=Color("#ffe5b0")
const TEAL:=Color("#286761")
const DARK:=Color("#213a40")
const GOLD:=Color("#ffbd50")
const BLUE:=Color("#3f7187")
const MINT:=Color("#82ad87")
const WHITE:=Color("#f5edde")
const RED:=Color("#c7443b")
var kind:String
var style:String
var k:int
var t:=0.0
var minute:=0
var closed:=false
var storm_closed:=false

func _init(id: String, variant:="",index:=0) -> void:
	kind=id
	style=variant
	k=index
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	if kind=="ball":
		for j in 4:
			var ball:=Ball.new(7,28)
			ball.position=Vector2(-21+j*14,-12)
			ball.spin(j*0.87-0.5)
			add_child(ball)
	set_process(kind in ["fountain","radio","stars","clock"])

func _process(delta:float) -> void:
	if kind=="stall" and closed: return
	t+=delta
	if int(t*8)!=int((t-delta)*8): queue_redraw()

func b(x:float,y:float,w:float,h:float,c:Color) -> void:
	draw_rect(Rect2(x,y,w,h),c)

func frame(x:int,y:int,w:int,h:int,c:Color,rim:=INK) -> void:
	b(x-1,y-1,w+2,h+2,rim)
	b(x,y,w,h,c)

func txt(s:String,x:int,y:int,w:int,h:int,col:=CREAM) -> void:
	var f:=ThemeDB.fallback_font
	var px:=h
	while px>6 and f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>w: px-=1
	draw_string(f,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER,w,px,col)

func stucco(x:int,y:int,w:int,h:int) -> void:
	# Small patches of plaster, a shaded base and fine joints in the stone.
	for row in range(0,h,8):
		b(x,y+row,w,1,Color("#63493216"))
		for u in range(x+(row%16),x+w,17):
			b(u,y+row,1,mini(8,h-row),Color("#69483215"))
	for i in range(int(w*h/54.0)):
		var dx:=(i*163+i*i*17)%(w-4)
		var dy:=(i*37+i*i*11)%h
		b(x+dx,y+dy,i%3+1,1,Color("#73503e24") if i%3 else Color("#ffeec938"))
	b(x,y+h-5,w,5,Color("#5a383753"))
	b(x,y+h-5,w,1,Color("#f6c891"))
	b(x,y,5,h,Color("#70442d33"))
	b(x+w-4,y,4,h,Color("#74402338"))

func pane(x:int,y:int,w:int,h:int,lit:bool) -> void:
	frame(x,y,w,h,WOOD)
	b(x+1,y+1,w-2,h-2,INK)
	var tint:=Color("#eab36d") if lit else Color("#60818b")
	b(x+2,y+2,w-4,h-4,tint)
	b(x+2,y+2,w-4,3,tint.darkened(0.36))
	b(x+3,y+6,2,h-9,tint.lightened(0.26))
	for i in range(4,w-3,4):
		b(x+i,y+3,1,h-6,Color("#30213920"))
	if w>=12 and h>=12:
		for i in range(4,mini(w-3,h-3)):
			b(x+i-1,y+h-i-1,2,2,Color("fff5cd3d"))
		b(x+2,y+2,1,h-4,Color("291f3052"))
		b(x+w-3,y+3,1,h-5,Color("fff4c446"))
		b(x-1,y-1,w+2,1,Color("553a30"))
		b(x,y,w,1,Color("e3b37e"))
	b(x+2,y+h-4,w-4,2,Color("#2b273c3d"))
	b(x+int(w/2.0)-1,y+1,2,h-2,WOOD)
	b(x+1,y+int(h/2.0),w-2,1,WOOD)
	b(x-2,y+h,w+4,2,LIGHT)
	b(x-2,y+h+2,w+4,1,WOOD)
	b(x-1,y+h+3,w+4,2,Color("#40172642"))

func door(x:int,y:int,w:int,h:int) -> void:
	frame(x-2,y-2,w+4,h+2,WOOD)
	frame(x,y,w,h,MID)
	for i in 2:
		var u:=x+2+i*(int(w/2.0))
		pane(u,y+2,int(w/2.0)-4,int(h/2.0)-2,false)
		frame(u,y+int(h/2.0)+5,int(w/2.0)-4,int(h/2.0)-7,WOOD,MID.darkened(0.23))
	b(x+int(w/2.0)-1,y,2,h,INK)
	b(x+int(w/2.0)+2,y+int(h/2.0)+3,2,2,GOLD)
	b(x+int(w/2.0)-4,y+int(h/2.0)+3,2,2,GOLD)

func cornice(x:int,y:int,w:int,col:Color) -> void:
	frame(x,y,w,5,col)
	b(x,y,w,1,col.lightened(0.42))
	b(x,y+4,w,1,col.darkened(0.38))
	b(x+3,y+6,w-6,3,Color("#201c2b54"))

func flag(x:int,y:int) -> void:
	b(x,y,2,26,INK)
	b(x-1,y-1,3,3,GOLD)
	b(x+2,y+2,18,6,Color("#29508b"))
	b(x+2,y+8,18,6,RED)
	for i in 7: b(x+2+i,y+2+i,1,12-2*i,WHITE)
	b(x+4,y+7,2,2,GOLD)

func roof(x:int,y:int,w:int,h:int,c:Color) -> void:
	# Hip roof. Ridged sheets on commercial buildings, overlapping tiles on clay.
	var clay:=c.r>c.g*1.12
	var bevel:=mini(h-1,7)
	for j in range(h):
		var inset:=roundi(bevel*(1.-j/float(h)))
		b(x+inset-1,y+j,w-inset*2+2,1,INK)
		b(x+inset,y+j,w-inset*2,1,c.lightened(.25-.21*j/h))
		for i in range(3,w-1,5 if clay else 4):
			var u:=x+i+roundi(inset*(1.-2.*i/w))
			b(u,y+j,1,1,c.darkened(.27 if clay else .36))
			b(u-1,y+j,1,1,c.lightened(.35 if i%3 else .21))
			if j%5==4 and clay:b(u-3,y+j,3,1,c.darkened(.24))
		b(x+inset,y+j,2,1,c.lightened(.47))
		b(x+w-inset-2,y+j,2,1,c.darkened(.31))
	b(x+bevel-2,y-2,w-2*bevel+4,2,INK)
	b(x+bevel-1,y-2,w-2*bevel+2,1,c.lightened(.48))
	cornice(x-1,y+h,w+2,c.darkened(.24))
	b(x+1,y+h+2,w-2,1,c.lightened(.1))
	for j in range(x+5,x+w-3,11):
		b(j,y+h+4,3,3,INK)
		b(j,y+h+4,2,2,c.lightened(.15))

func canopy(x:int,y:int,width:int,c:Color) -> void:
	b(x-1,y-1,width+2,16,INK)
	b(x,y+16,width,6,Color("1c192b38"))
	for i in range(0,width,9):
		var s:=c if (int(i/9.0))%2==0 else WHITE
		var span:=mini(9,width-i)
		b(x+i,y,span,13,s)
		b(x+i,y,span,2,s.darkened(.31))
		b(x+i,y+2,span,2,s.darkened(.12))
		b(x+i,y+4,1,8,s.darkened(.15))
		b(x+i,y+9,span,2,s.lightened(.16))
		b(x+i,y+11,span,6,s.darkened(.28))
		b(x+i,y+12,span,1,s.darkened(.46))
		if span>2:
			b(x+i+1,y+16,span-2,2,s.darkened(.31))
			b(x+i+1,y+18,span-2,1,INK)
			b(x+i+1,y+15,span-2,1,s.lightened(.14))

func sill(x:int,y:int,w:int,seed_px:int) -> void:
	frame(x,y,w,4,Color("99523b"))
	b(x,y,w,1,Color("eaa467"))
	b(x+1,y+3,w-2,1,Color("6f392f"))
	for j in range(1,w,3):
		var h:=3+(j*3+seed_px)%4
		b(x+j-1,y-h,3,h,Color("264137"))
		b(x+j-2,y-h,3,3,Color("598246"))
		b(x+j-1,y-h-1,2,2,Color("a9c25e"))
		if j%4==0:
			b(x+j-1,y-h-2,3,2,Color("d96154"))
			b(x+j,y-h-3,1,2,Color("ffe5a8"))

func sconce(x:int,y:int) -> void:
	for r in [11,8,5]:draw_circle(Vector2(x,y),r,Color(GOLD,.062))
	frame(x-2,y-4,5,8,WOOD)
	b(x-1,y-3,3,5,GOLD)
	b(x,y-3,1,5,WHITE)
	b(x-3,y-4,7,1,LIGHT)
	b(x,y-6,1,2,INK)
	b(x,y+4,1,2,INK)

func balustrade(x:int,y:int,w:int,c:Color) -> void:
	b(x+1,y+2,w,9,Color("231d2d55"))
	for u in range(x,x+w,5):
		b(u,y,2,8,INK)
		b(u,y+1,1,6,c)
	b(x-1,y-1,w+2,2,INK)
	b(x,y-1,w,1,c.lightened(.36))
	b(x-2,y+7,w+4,3,INK)
	b(x-1,y+7,w+2,1,c.lightened(.19))

func plaque(title:String,x:int,y:int,w:int,h:int,paint:Color,px:int) -> void:
	frame(x,y,w,h,paint.darkened(.25))
	b(x+1,y+1,w-2,1,paint.lightened(.55))
	b(x+1,y+h-2,w-2,1,paint.lightened(.22))
	for edge in [x+2,x+w-4]:
		b(edge,y+2,2,h-4,paint.lightened(.19))
		b(edge,y+3,2,2,LIGHT)
		b(edge,y+h-5,2,2,LIGHT)
	txt(title,x+5,y+h-4,w-10,px,WHITE)

func vent(x:int,y:int) -> void:
	frame(x,y,20,10,Color("a4a39a"))
	b(x,y,20,1,WHITE)
	b(x+1,y+2,10,7,Color("454753"))
	for j in 3:b(x+2,y+2+j*2,8,1,Color("899092"))
	b(x+14,y+2,4,6,Color("666e73"))
	b(x+15,y+3,2,2,MINT)

func vines(x:int,y:int,n:int) -> void:
	for i in n:
		var a:=x+roundi(sin(i*.6)*1.5)
		b(a,y+i,1,2,Color("35432b"))
		if i%2==0:
			var dx:=1 if i%4==0 else -3
			b(a+dx,y+i,3,3,Color("2d482e"))
			b(a+dx,y+i,2,2,Color("819844") if i%3 else Color("537638"))
			if i%6==0:b(a+dx,y+i,1,1,Color("c4c768"))

func skyline(height:int,stone:Color,tint:Color) -> void:
	match style:
		"hospital","police","tower","net":
			cornice(-76,-height-8,152,tint.darkened(.26))
			frame(-75,-height-5,150,7,stone)
			b(-74,-height-4,148,1,WHITE)
			for u in range(-70,73,14):b(u,-height-3,2,5,stone.darkened(.25))
			cornice(-77,-height+2,154,tint)
			vent(24,-height-19)
			if style=="net":
				vent(45,-height-19)
				screen_sign(-37,-height-23)
			if style in ["police","tower"]:
				b(-48,-height-29,2,21,INK)
				for i in 3:b(-54-i,-height-28+4*i,14+2*i,1,INK)
				b(-47,-height-29,1,20,Color("afada7"))
			if style=="hospital":
				frame(-51,-height-14,27,6,Color("666760"))
				for u in range(-50,-25,4):b(u,-height-13,1,5,LIGHT)
		"cinema":
			for i in 4:
				var wide:=72-i*17
				frame(-wide,-height-2-5*i,wide*2,9,tint.darkened(.19))
				b(-wide,-height-2-5*i,wide*2,1,GOLD)
			for side in [-1,1]:
				for j in 3:
					b(side*(58+j*4),-height-j*2+2,2,19,Color("ffb46a"))
			for y in range(-height-9,-height+4,3):
				b(-14,y,28,1,LIGHT)
			draw_circle(Vector2(0,-height-6),9,INK)
			draw_circle(Vector2(0,-height-6),7,GOLD)
			for n in 5:draw_circle(Vector2(0,-height-6)+Vector2.from_angle(n*TAU/5.)*4,1.75,WOOD)
			b(-1,-height-7,2,2,WOOD)
		"old":
			roof(-78,-height-17,156,17,Color("7e5c53"))
			for x in [-48,34]:
				b(x,-height-11,12,8,Color("372934"))
				b(x+4,-height-13,13,6,Color("906e58"))
				for j in 4:b(x+5+j*3,-height-14,1,8,MID)
		"terminal":
			roof(-78,-height-19,156,20,Color("43746a"))
			frame(-29,-height-26,58,13,Color("354044"))
			for j in 4:b(-27,-height-24+j*3,54,1,Color("839585"))
			roof(-32,-height-34,64,8,Color("43746a"))
		_:
			roof(-77,-height-12,154,13,tint)

func screen_sign(x:int,y:int) -> void:
	frame(x,y,22,14,INK)
	b(x+1,y+1,20,11,Color("64c7bd"))
	b(x+2,y+2,18,9,Color("244652"))
	for k2 in 3:b(x+4+k2,y+4+k2,2,1,MINT)
	b(x+10,y+8,6,1,WHITE)
	b(x+8,y+14,6,2,DARK)

func landmark_trim(height:int,stone:Color,tint:Color) -> void:
	for x in [-69,63]:
		frame(x-1,-7,8,7,stone.darkened(.38))
		b(x-1,-7,8,1,stone.lightened(.34))
		b(x-1,-8,8,1,INK)
		if style!="church":
			b(x,-height+5,6,2,Color("2d203662"))
	match style:
		"church":
			for side in [-1,1]:
				var u:int=67*side
				for i in 20:
					var width:=16-roundi(.8*i)
					b(u-width-1,-125-i,2*width+2,1,INK)
					b(u-width,-125-i,2*width,1,BRICK if i%4 else BRICK.darkened(.31))
					b(u-width,-125-i,width,1,Color("f8b36858"))
				cornice(u-14,-125,28,MID)
				frame(u-9,-118,18,22,Color("e8bc7e"))
				draw_circle(Vector2(u,-109),7,WOOD)
				b(u-7,-109,14,12,WOOD)
				b(u,-115,1,4,INK)
				b(u-3,-111,7,8,Color("7f542f"))
				b(u-2,-111,4,8,GOLD)
				b(u-4,-105,9,2,GOLD)
				b(u-5,-103,11,2,Color("ffdd86"))
				b(u,-101,1,2,INK)
				cornice(u-13,-97,26,MID)
				cornice(u-13,-64,26,MID)
				sconce(u,-35)
			draw_circle(Vector2(0,-106),12,Color("5b342d"))
			draw_circle(Vector2(0,-106),10,Color("263548"))
			for i in 8:
				var p:=Vector2(0,-106)+Vector2.from_angle(TAU*i/8.)*6
				draw_circle(p,2,Color("8cd3c7") if i%2 else GOLD)
			draw_circle(Vector2(0,-106),3,CREAM)
			for i in 32:
				for side in [-1,1]:
					b(i*side*2-1,-131+i,4,2,WOOD)
					b(i*side*2-1,-131+i,4,1,CREAM)
		"police":
			for i in 12:b(-7+maxi(0,i-6),-88+i,14-2*maxi(0,i-6),1,GOLD)
			for j in 3:b(-4,-86+j*3,8,1,BLUE)
			b(-2,-85,4,5,CREAM)
		"tower","old","woods":
			if custom_sign=="":
				for x in [-64,-57,60]:
					vines(x,-height+8,31 if x<0 else 20)
				for x in [-58,21]:vines(x,-37,19)
				b(-47,-67,17,1,Color("51352a"))
			else:
				for j in 2:balustrade(-57,-height+19+29*j,114,BLUE)
		"mansion","subdi","motel","village":
			for u in [-58,19]:
				balustrade(u,-76,39,LIGHT)
				sill(u+7,-68,24,u+60)
			if style=="mansion":
				sconce(-29,-30)
				sconce(29,-30)
		"hospital","mall","pier":
			for x in [-58,28]:
				if style!="mall":sill(x,-69,30,absi(x))
			for u in [-68,62]:b(u,-38,5,30,tint.darkened(.14))
		"warehouse","plant":
			for u in [-69,64]:
				for j in 7:
					b(u,-36+4*j,6,2,GOLD if j%2 else INK)
			for u in [-55,41]:
				b(u,-34,14,2,INK)
				b(u+1,-33,12,1,WHITE)
		"cinema":
			for u in [-68,64]:
				b(u,-86,4,79,Color("753234"))
				b(u,-85,1,77,LIGHT)
				for i in 13:b(u+2,-83+6*i,2,2,GOLD)
		"terminal":
			for u in [-66,61]:b(u,-38,5,36,Color("447465"))

func school() -> void:
	for side in [-1,1]:
		var edge:int=side*150-20
		frame(edge,-134,40,131,Color("#c49569"))
		stucco(edge,-134,40,131)
		roof(edge-3,-141,46,8,TEAL)
		for j in 4: pane(edge+9,-122+j*30,22,18,j%2==0)
	frame(-134,-150,268,148,Color("#d9bd8e"))
	stucco(-134,-150,268,148)
	roof(-136,-157,272,7,TEAL)
	for floor_no in range(5):
		var y:=-148+floor_no*29
		b(-133,y,266,4,Color("#957756"))
		for col in range(-4,5):
			pane(col*28-9,y+5,18,15,(col+floor_no*2)%3==1 or col==-2)
		for x in [-131,-72,69,127]:
			b(x,y,5,26,Color("#9d7150"))
			b(x,y,3,26,CREAM)
		if floor_no<4:
			b(-135,y+20,270,2,DARK)
			for x in range(-133,133,6): b(x,y+21,1,6,DARK)
		cornice(-137,y+25,274,TEAL)
	frame(-38,-59,76,56,LIGHT)
	pane(-32,-54,64,12,true)
	door(-16,-32,32,31)
	for x in [-32,25]:
		frame(x,-34,7,32,CREAM,WOOD)
		b(x+5,-33,2,30,LIGHT)
	frame(-55,-42,110,12,DARK)
	txt("SAN ISIDRO HIGH SCHOOL",-54,-33,108,8)
	cornice(-56,-45,112,TEAL)
	for j in 3: cornice(-31-j*3,-4+j*3,62+j*6,Color("#999383"))
	for edge in [-170,130]:
		for u in [edge+1,edge+34]:
			b(u,-127,5,123,Color("835637"))
			b(u+1,-127,2,122,LIGHT)
		for n in 4:
			var y:=-105+n*30
			cornice(edge-1,y,42,TEAL)
			if n%2==0:sill(edge+9,y-1,22,n)
		sconce(edge+36,-24)
	flag(45,-31)

func townhall() -> void:
	frame(-102,-87,204,87,Color("#e1ba85"))
	stucco(-102,-87,204,87)
	roof(-106,-102,212,17,BRICK)
	for x in [-92,-65,-37,17,45,72]:
		pane(x,-73,20,22,true)
		pane(x,-36,20,23,false)
	cornice(-106,-47,212,Color("#ac724e"))
	for x in [-100,-70,64,95]:
		frame(x,-81,5,80,CREAM,WOOD)
	frame(-24,-121,48,84,LIGHT)
	stucco(-24,-121,48,84)
	roof(-28,-130,56,10,BRICK)
	for i in range(15):
		var span:=28-i*2
		b(-span-1,-132-i,span*2+2,2,INK)
		b(-span,-132-i,span*2,2,BRICK.lightened(.20 if i%3==0 else .02))
		b(-span,-132-i,span,1,Color("ffc88045"))
	draw_circle(Vector2(0,-98),16,INK)
	draw_circle(Vector2(0,-98),14,WOOD)
	draw_circle(Vector2(0,-98),12,CREAM)
	for i in 12:
		draw_circle(Vector2(0,-98)+Vector2.from_angle(TAU*i/12)*10,1,WOOD)
	var dial:=Vector2(0,-98)
	draw_line(dial,dial+Vector2.UP.rotated(minute*TAU/720)*6,INK,2)
	draw_line(dial,dial+Vector2.UP.rotated(minute*TAU/60)*9,INK,1.5)
	draw_circle(dial,1.6,BRICK)
	for i in 20: b(-44+i*2,-56-i,88-4*i,2,Color("#956143") if i<2 else LIGHT)
	door(-15,-39,30,36)
	for x in [-40,-26,18,32]:
		frame(x,-46,8,41,CREAM,WOOD)
		b(x+5,-45,3,40,LIGHT)
		cornice(x-2,-10,12,MID)
	for i in 3: cornice(-42-i*3,-6+3*i,84+6*i,Color("#a79682"))
	for edge in [-92,46]:
		balustrade(edge,-56,46,LIGHT)
		sill(edge+2,-12,19,3)
		sill(edge+28,-12,18,7)
	for u in [-100,-70,64,95,-40,-26,18,32]:
		var top:=-81 if absi(u)>55 else -46
		b(u,top,2,absi(top)-9,Color("ffedc0"))
		b(u+3,top,2,absi(top)-9,Color("b68c62"))
		cornice(u-2,top,10,LIGHT)
		cornice(u-2,-8,10,MID)
	for u in [-21,20]:
		b(u,-118,2,48,Color("fbe4a6"))
		b(u+2,-118,1,48,WOOD)
		sconce(u,-30)
	for i in 6:
		b(-19+i*2,-114-2*i,39-i*4,1,Color("a66e43"))
	b(-4,-74,8,5,TEAL)
	b(-2,-73,4,4,GOLD)
	plaque("MUNISIPYO",-47,-61,94,15,TEAL,9)
	flag(50,-71)

func shop() -> void:
	var tint:=TEAL if style=="botika" else BRICK
	frame(-60,-91,120,91,Color("#d5b87f"))
	stucco(-60,-91,120,91)
	roof(-64,-107,128,16,tint)
	for x in [-48,-12,24]: pane(x,-82,24,19,x!=-12)
	door(12,-35,25,35)
	pane(-51,-35,52,28,true)
	canopy(-63,-53,126,tint)
	if style=="botika":
		frame(39,-69,17,17,CREAM)
		b(45,-67,5,13,TEAL)
		b(41,-63,13,5,TEAL)
	else:
		for i in 3: b(-47+i*15,-19,9,6,WHITE)
	b(-50,-32,48,22,Color("#553931"))
	for row in 2:
		var y:=-29+row*10
		for i in 6:
			var x:=-48+i*8
			var col:Color=[WHITE,TEAL,RED,GOLD][(row+i)%4]
			if style=="botika":
				b(x+1,y,3,2,WHITE)
				b(x,y+2,5,5,col)
				b(x,y+3,4,2,CREAM)
			else:
				b(x+4,y+2,3,3,CREAM)
				b(x,y+1,5,5,CREAM if i%2==0 else LIGHT)
				b(x,y+1,5,1,WOOD)
				b(x-1,y+6,7,1,WHITE)
		b(-50,y+7,48,2,LIGHT)
	for x in [-51,-25,-3]: b(x,-32,2,23,WOOD)
	b(-60,-33,120,5,Color("#1d101f31"))
	cornice(5,-3,38,LIGHT)
	for u in [-57,53]:
		b(u,-85,5,84,Color("705042"))
		b(u+1,-84,2,80,LIGHT)
		sconce(u,-23)
	for u in [-45,26]:sill(u,-63,17,u+45)
	if style=="kapehan":
		frame(38,-74,18,18,WOOD)
		draw_circle(Vector2(51,-65),3,CREAM)
		draw_circle(Vector2(51,-65),2,WOOD)
		b(41,-68,10,6,WHITE)
		b(42,-67,8,1,MID)
		b(40,-61,13,1,LIGHT)
		b(42,-60,9,1,LIGHT)
		for j in 2:b(43+j*4,-72,1,3,CREAM)
	plaque({"botika":"BOTIKA","fair":"PERYA","tickets":"TIKET"}.get(style,"KAPEHAN"),-34,-67,68,15,DARK,10)

# Draw only the moving highlights. The map thumbnails use the static atlas.
func market_detail() -> void:
	var tick:=int(t*8)
	if style=="bakery":
		var heat:=0.13+0.04*sin(t*5.5)
		draw_circle(Vector2(-1,-47),10,Color(1.0,0.47,0.10,heat))
		for i in 7:
			var h:=2+roundi(1.3*sin(tick*0.85+i*2.4)+1.2*cos(tick*0.42-i))
			var x:=i*2-7
			b(x,-43-h,2,h+2,Color("#e65b23"))
			b(x,-43-h,1,h+1,Color("#ffab35"))
			b(x+1,-43,1,2,Color("#ffe684"))
		var rise:=tick%9
		if rise<7: b((tick%3)-1,-48-rise,1,1,Color("#ffd05d"))
	elif style=="fish":
		var glint:=tick%24
		if glint>3: return
		var spots:=[Vector2(-48,-38),Vector2(12,-30),Vector2(44,-36),Vector2(-24,-29)]
		var at:Vector2=spots[int(t/3.0)%spots.size()]
		b(at.x,at.y,1,1,Color("#f0ffff"))
		if glint in [1,2]:
			b(at.x-1,at.y,3,1,Color("#ebffff"))
			b(at.x,at.y-1,1,3,Color("#ebffff"))

func stall() -> void:
	if MARKET_INDEX.has(style):
		var cell:int=MARKET_INDEX[style]
		var row:int=(1 if cell>=3 else 0)+(2 if closed else 0)
		var source:=Rect2((cell%3)*136,row*100,136,100)
		var dest:=Rect2(-68,-102 if cell<4 else -96,136,100)
		draw_texture_rect_region(MARKET_ATLAS,dest,source)
		if storm_closed:
			var cy:=(-36 if cell<4 else -31)
			frame(-22,cy-8,44,16,Color("#23364a"))
			b(-21,cy-7,42,1,CREAM)
			for j in 3:
				b(-17+j*3,cy-2+j%2,2,3,Color("#97dfeb"))
			txt("BAGYO" if not TranslationServer.get_locale().begins_with("en") else "STORM",-8,cy+3,27,7)
		if is_processing() and not closed: market_detail()
		return
	var col:Color=[BLUE,TEAL,BRICK,Color("#ae772c"),Color("#816343"),Color("#a24c69")][k]
	var names:=["ISDA","PRUTAS","AKLAT","PAN DE SAL","BIGAS","BULAKLAK"]
	if style=="pasada":names[2]="TIKET" if position.x<340 else "PASALUBONG"
	frame(-54,-63,108,59,WOOD)
	for x in range(-53,54,7): b(x,-61,1,54,WOOD.darkened(0.28))
	for x in [-54,50]: frame(x,-69,4,68,MID)
	for y in [-39,-25]:
		b(-48,y,96,3,LIGHT)
		for i in 16:
			var p:=-46+i*6
			var fill:Color=[GOLD,TEAL,BRICK,BLUE,CREAM][(i+abs(y))%5]
			b(p,y-9,4,9,fill)
			b(p+1,y-7,2,1,WHITE)
	canopy(-63,-71,126,col)
	frame(-35,-83,70,14,DARK)
	txt(names[k],-35,-72,70,9)
	frame(-55,-20,110,19,MID)
	for i in range(-52,54,9): b(i,-18,1,18,WOOD)
	b(-52,-16,104,2,LIGHT)
	for i in 3:
		var x:=-50+i*34
		frame(x,-25,31,12,WOOD)
		if k==2:
			for j in 6:
				b(x+2+j*5,-31+(j%2),4,13,[TEAL,BLUE,RED,CREAM][(j+i)%4])
				b(x+2+j*5,-24,4,1,LIGHT)
		elif k==4:
			draw_circle(Vector2(x+15,-25),13,CREAM)
			b(x+2,-21,26,6,Color("#d4b480"))
			b(x+5,-19,20,2,BRICK)
		elif k==0:
			for j in 3:
				b(x+3,-24+j*3,23,2,Color("#93c6cb"))
				b(x+5,-24+j*3,2,1,INK)
				b(x+24,-25+j*3,4,3,BLUE)
		else:
			for j in 9:
				var p:=Vector2(x+4+(j%4)*7,-21-int(int(j/4.0))*5)
				var tone:Color=([RED,GOLD,MINT] if k==1 else [Color("#ff919c"),WHITE,GOLD])[i]
				if k==3: tone=Color("#e6aa5e")
				draw_circle(p,4,tone.darkened(0.3))
				draw_circle(p-Vector2(0,1),3,tone)
				draw_circle(p-Vector2(1,2),1,CREAM)
	b(-56,-14,112,3,MID)
	b(-54,-53,108,6,Color("#200f2259"))
	b(-54,-11,108,3,Color("#1e132339"))
	for x in range(-51,50,9):
		b(x,-9,1,8,LIGHT)
		b(x+2,-6,2,1,WOOD)
		b(x+5,-4,2,1,Color("#fca75e68"))
	for x in [-38,0,38]:
		frame(x-7,-15,14,7,CREAM)
		b(x-4,-13,3,1,WOOD)
		b(x+1,-13,3,1,WOOD)
		b(x-4,-11,8,1,WOOD)
	if closed:
		frame(-49,-51,98,39,DARK)
		for j in range(9):
			b(-48,-50+4*j,96,3,Color("#657578"))
			b(-48,-50+4*j,96,1,Color("#a8a698"))
		frame(-21,-35,42,12,WOOD)
		txt("6 AM",-18,-26,36,8)
	for x in [-44,44]:
		b(x,-52,1,5,INK)
		draw_circle(Vector2(x,-46),3,CREAM)


func desk() -> void:
	var w:=38 if style=="class" else 56
	var x:=-int(int(w/2.0))
	for a in [x+2,-x-5]: frame(a,-16,4,16,WOOD)
	frame(x,-23,w,17,MID)
	b(x+1,-22,w-2,10,Color("#d89f68"))
	b(x,-12,w,2,WOOD)
	b(x,-8,w,2,LIGHT)
	match style:
		"pc","radio","stars":
			frame(-13,-39,26,18,INK)
			b(-11,-37,22,14,Color("#2b515f"))
			for j in 4: b(-9,-35+j*3,7+int((j*7)%11),1,MINT)
			b(-5,-21,10,2,DARK)
			frame(-10,-17,20,3,Color("#857a73"))
			if style=="radio":
				for i in 4: b(16+i*2,-20-(i+k)%4,1,4+(i+k)%4,GOLD)
				b(-21,-33,2,17,INK)
				draw_circle(Vector2(-20,-34),4,DARK)
		"lab","clinic":
			for i in 5:
				var a:=-22+i*9
				var h:=10+i%3*3
				frame(a,-18-h,7,h,WHITE)
				b(a,-18-h,7,3,[BRICK,BLUE,TEAL][i%3])
				b(a,-23,7,5,Color("#74b6ad"))
		"music":
			frame(-24,-28,48,13,WHITE)
			for i in 16:
				b(-24+i*3,-28,1,13,INK)
				if i%7 in [1,2,4,5,6]: b(-24+i*3,-28,2,7,INK)
		"art","history":
			frame(-15,-46,30,28,CREAM,WOOD)
			b(-13,-44,26,14,BLUE)
			draw_circle(Vector2(7,-38),4,GOLD)
			for j in 12: b(-12+j,-30-j,2*j+1,1,TEAL)
			b(-13,-29,26,9,MINT)
		"fabric":
			for j in 4: frame(-18,-20-j*5,36,4,[MINT,BLUE,BRICK,CREAM][j])
		_:
			for a in [-12,0]:
				frame(a,-23,11,8,WHITE,WOOD)
				b(a+2,-21,7,1,BLUE)
				b(a+2,-19,5,1,MID)
			b(15,-22,1,7,BRICK)

func _draw() -> void:
	match kind:
		"landmark":landmark()
		"iron":iron()
		"pew":pew()
		"pane":
			pane(-18,-44,36,43,false)
			for x in [-24,16]:frame(x,-49,8,48,BRICK)
			cornice(-26,-51,52,MID)
		"screen":
			frame(-72,-46,144,44,INK)
			frame(-68,-43,136,38,Color("#d8d5b2"))
			for j in 18:b(-65+(j*51)%122,-41+(j*31)%34,2,1,Color("#675f574d"))
			txt("L I G A Y A", -63,-19,126,12,WOOD)
		"stone":
			frame(-13,-18,26,15,Color("#858074"))
			frame(-11,-24,22,19,Color("#b8b4a3"))
			b(-1,-22,2,10,DARK)
			b(-4,-19,8,2,DARK)
			b(-6,-10,12,1,WOOD)
			frame(-16,-5,32,5,Color("#66615a"))
			for j in 4:b(8+j*2,-6-j,2,2,[GOLD,WHITE,RED,MINT][j])
		"school": school()
		"townhall": townhall()
		"shop": shop()
		"stall": stall()
		"desk","radio": desk()
		"seat":
			frame(-9,-10,18,8,MID)
			frame(-9,-16,18,8,Color("#975f43"))
			b(-7,-14,14,1,LIGHT)
			for x in [-9,7]: b(x,-5,2,6,WOOD)
		"plaza":
			for y in range(0,77,11):
				b(-150,y,300,1,Color("#42382939"))
				b(-150,y+1,300,1,Color("#e3decb3d"))
				for x in range(-150+y%22,150,22):
					b(x,y,1,11,Color("#39271630"))
			for y in [0,73]:
				for x in range(-150,150,10):
					b(x,y,9,4,Color("#845f48a3"))
					b(x,y,9,1,Color("#fee4b4ac"))
		"board":
			frame(-64,-33,128,33,WOOD)
			frame(-61,-31,122,28,Color("#28534b"))
			txt(style,-56,-15,112,10,WHITE)
			b(-44,-9,88,1,MINT)
			b(25,-3,8,1,WHITE)
		"door":
			frame(-22,-61,44,60,WOOD)
			door(-16,-51,32,51)
			frame(-22,-69,44,13,DARK)
			txt(style,-21,-59,42,10)
		"stairs":
			frame(-27,-48,54,48,DARK)
			for i in range(8):
				var a:=i if k==1 else 7-i
				b(-24,-42+5*i,49,5,Color("#66655f").lightened(a*0.04))
				b(-24,-42+5*i,49,1,CREAM)
			frame(-26,-62,52,15,TEAL)
			txt(style,-25,-51,50,10)
		"toda":
			frame(-2,-48,4,48,DARK)
			frame(-17,-52,34,17,Color("#164843"))
			txt("TODA",-16,-41,32,9)
			b(-14,-38,28,1,GOLD)
			b(-4,-3,8,3,INK)
		"fountain":
			for j in 22:
				var w:=roundi(45*sqrt(1.0-pow((j-11.0)/11,2)))
				b(-w,j-22,w*2,5,Color("#796e65"))
				b(-w,j-24,w*2,3,Color("#d7bda0"))
				b(-w+4,j-24,maxi(0,w*2-8),2,Color("#478b9a"))
			for j in 16:
				var dx:=((j*13)%63)-31
				var dy:=((j*11)%13)-18
				b(dx+roundi(sin(t*3+j)*2),dy,3+j%5,1,Color("#9ee8ec"))
			frame(-12,-17,24,8,WOOD)
			frame(-10,-19,20,7,LIGHT)
			frame(-6,-42,12,31,Color("#c0ac88"))
			b(2,-39,4,27,Color("#887159"))
			b(-5,-39,2,25,CREAM)
			cornice(-10,-35,20,MID)
			cornice(-10,-21,20,MID)
			frame(-20,-42,40,5,CREAM)
			b(-19,-41,38,2,BLUE)
			cornice(-8,-47,16,LIGHT)
			draw_circle(Vector2(0,-52),6,WOOD)
			draw_circle(Vector2(0,-53),5,GOLD)
			b(-2,-56,3,3,CREAM)
			for a in [-1,1]:
				for j in 15:
					var u:=fposmod(t*0.95+j/15.0,1.0)
					b(round(a*23*u),round(-42-54*u+79*u*u),2,3,Color("#acede9"))
					b(a*16,round(-36+u*22),2,2,Color("#b1e6f0"))
		"stars":
			for i in 3:
				draw_line(Vector2(0,-26),Vector2(-15+i*15,0),INK,3)
			for i in 26: b(i-14,-42+i*0.63,5,8,BLUE if i%12>2 else INK)
			frame(-16,-45,8,11,DARK)
		"shelf":
			frame(-21,-50,42,49,WOOD)
			for row in 3:
				for col in 7:
					var x:=-18+col*5
					var y:=-46+row*15
					b(x,y,4,11,[BLUE,BRICK,TEAL,GOLD,CREAM][(row*3+col+k)%5])
					b(x,y+2,4,1,WHITE)
				b(-20,-34+row*15,40,2,MID)
		"ball":
			frame(-31,-6,62,5,DARK)

func iron():
	for x in range(-80,80,9):
		frame(x,-21,3,21,BLUE)
		b(x,-21,1,20,CREAM)
	for y in [-21,-8]:frame(-81,y,163,3,DARK)
	b(-81,-21,163,1,LIGHT)

func pew():
	for x in [-53,47]:frame(x,-8,6,8,WOOD)
	frame(-59,-12,118,7,MID)
	frame(-59,-24,118,12,BRICK.darkened(.25))
	b(-58,-23,116,2,LIGHT)
	for x in range(-54,58,9):b(x,-21,1,8,WOOD)

var custom_sign=""
func landmark():
	var paint={"subdi":"956956","pier":"507c83","mansion":"b89070","warehouse":"94684a","mall":"58828a","motel":"a3645b","plant":"76504a","drain":"547070","woods":"386453","village":"ba8c4b","cinema":"934139","old":"90816a","hospital":"d7dcd1","net":"47637a","church":"d4b785","police":"8798a1","tower":"817d75","terminal":"d4974d","cemetery":"7d8179","bank":"64645e"}
	var stone:=Color("#"+str(paint[style]))
	var tint:Color={"subdi":TEAL,"pier":BLUE,"mansion":WOOD,"mall":TEAL,"motel":BRICK,"warehouse":Color("#6d4b41"),"woods":Color("#334c3c"),"plant":Color("#485761"),"village":Color("#965035"),"church":BRICK,"police":BLUE,"hospital":TEAL,"cinema":RED,"net":DARK,"old":WOOD}.get(style,Color("#495457"))
	var facade_text:String={"subdi":"ACACIA","mansion":"CASA VERGARA","pier":"DAUNGAN","warehouse":"ASUKAL","mall":"LIWASAN","motel":"PAHINGAHAN","plant":"TELAHAN","drain":"LAGUSAN","woods":"BALETE","village":"MALIGAYA","church":"SAN ROSARIO","terminal":"SAN ISIDRO   •   JEEP","old":"PAARALAN  1948","police":"PULISYA","cinema":"S I N E   L I G A Y A","hospital":"OSPITAL","cemetery":"CAMPO SANTO","net":"KONEK  /  NET","tower":"LUNTIAN","bank":"PANTALAN"}[style]
	if custom_sign!="":facade_text=custom_sign
	if style in ["bank","cemetery"]:
		iron()
		for x in [-40,40]:
			frame(x-7,-58,14,58,stone)
			stucco(x-7,-58,14,58)
			cornice(x-10,-59,20,stone)
			b(x-6,-51,3,42,stone.lightened(.23))
			b(x+3,-51,3,42,stone.darkened(.23))
			for j in range(-42,-8,7):
				b(x-6,j,12,1,stone.darkened(.4))
				b(x-6,j+1,12,1,stone.lightened(.14))
			sconce(x,-32)
		for x in [-40,40]:
			frame(x-5,-60,10,3,LIGHT)
			sconce(x,-68)
			frame(x-9,-9,18,9,stone.darkened(.22))
		for i in 23:
			b(-36+i*3,-43+roundi(sin(i*.14)*(-7)),2,5,WOOD)
		plaque(facade_text,-52,-59,104,15,DARK,9)
		for i in range(-29,30,6):
			var y:=-34+int(absi(i)/5.)
			frame(i,y,2,-2-y,DARK)
			b(i,y,1,-3-y,Color("8c8c76"))
			b(i-1,y-1,4,2,MID)
			b(i,y-3,2,2,LIGHT)
		for y in [-23,-8]:
			frame(-31,y,64,2,Color("445354"))
			b(-31,y,64,1,Color("97a097"))
		for u in [-27,22]:frame(u,-20,6,11,WOOD)
		b(0,-32,2,29,INK)
		return
	var rows:=3 if style=="tower" else (1 if style in ["terminal","net"] else 2)
	if style=="hospital":rows=4
	var height:=137 if style=="hospital" else rows*30+36
	frame(-74,-height,148,height,stone)
	stucco(-74,-height,148,height)
	for i in range(1,rows):
		var pitch=23 if style=="hospital" else 29
		for x in [-61,-33,-5,23,51]:
			pane(x,-height+4+(i-1)*pitch if style=="hospital" else -height+7+(i-1)*pitch,14,14 if style=="hospital" else 16,(x+i)%3!=0 and style not in ["old","tower"])
		cornice(-76,-height+(19 if style=="hospital" else 27)+(i-1)*pitch,152,tint)
	skyline(height,stone,tint)
	for x in [-69,63]:
		frame(x,-height,6,height,stone.darkened(.26))
		b(x+1,-height,1,height,stone.lightened(.39))
	for x in [-54,31]:pane(x,-35,23,21,style not in ["old","tower"])
	door(-14,-39,28,39)
	if style in ["old","tower"] and custom_sign=="":
		for x in [-54,-10,31]:
			for i in 28:
				b(x+i,-40+i*.59,2,4,WOOD)
				b(x+i,-37+i*.59,1,1,MID)
		for i in 8:
			for j in 7:b(-71+18*i+(j%2),-height+6*j,3,8,Color("#362f2945"))
	if style=="terminal":
		for x in [-58,5]:frame(x,-39,53,39,INK)
		for x in range(-54,58,13):frame(x,-6,4,6,WOOD)
	if style=="church":
		for y in 34:b(-66+y*2,-height-y,134-4*y,1,stone if y%6 else MID)
		frame(-2,-height-56,4,25,GOLD)
		frame(-10,-height-49,20,4,GOLD)
		draw_circle(Vector2(0,-height-10),10,WOOD)
		draw_circle(Vector2(0,-height-10),7,CREAM)
		for x in [-67,67]:
			frame(x-12,-125,24,126,stone)
			pane(x-7,-117,14,23,true)
			for y in 20:b(x-16+y*.8,-125-y,32-y*1.6,1,BRICK)
	if style=="hospital":
		frame(-63,-37,24,24,WHITE)
		b(-54,-34,6,18,RED)
		b(-60,-28,18,6,RED)
	if style=="net":
		canopy(-65,-42,130,TEAL)
		for x in [-51,31]:frame(x,-32,21,14,Color("#70c6b9"))
	if style=="police":flag(61,-height-8)
	if style in ["warehouse","plant"]:
		for x in [-62,21]:
			frame(x,-39,41,39,DARK)
			for i in range(12 if style=="warehouse" else 9):
				b(x+1,-38+3*i,39,3,Color("#697374"))
				b(x+1,-38+3*i,39,1,Color("#96968a"))
			for j in 4:
				for h in 3:b(x+j*10+h,-5-h,5,1,GOLD)
		for x in range(-62,62,29):
			frame(x,-89,22,15,DARK)
			for j in 4:b(x+1,-88+j*3,20,2,Color("#778084"))
		if style=="warehouse":
			for h in 23:
				b(-76+3*h,-104-h,152-6*h,2,WOOD if h%4 else MID)
			frame(-9,-117,18,12,DARK)
			for j in 4:b(-8,-116+j*3,16,1,LIGHT)
	if style in ["mall","pier","motel"]:
		for x in [-61,21]:
			frame(x,-40,40,36,DARK)
			for j in 3:
				var px=x+2+j*12
				b(px,-38,10,32,Color("#537a81") if style=="mall" else Color("#cc844d"))
				for k2 in 9:b(px+k2,-18-k2,2,4,Color("#ffffdd40"))
				b(px,-11,10,4,Color("#2e384058"))
				if style=="pier":
					for r in 3:b(px+1,-26+r*6,8,2,CREAM)
		if style=="pier":canopy(-68,-41,135,BLUE)
		elif style=="mall":
			for j in 11:
				frame(-65+12*j,-93,11,24,Color("#4a7882"))
				b(-64+12*j,-91,2,19,Color("#b6d5d134"))
			cornice(-77,-96,154,CREAM)
			cornice(-68,-11,136,DARK)
			door(-14,-39,28,39)
		else:
			for x in range(-66,67,6):b(x,-78,2,14,CREAM)
			frame(-67,-79,135,2,WOOD)
			canopy(-23,-41,45,BRICK)
	if style in ["mansion","village","subdi","woods"]:
		for y in 22:
			var trim=3*y if style in ["mansion","subdi"] else 2*y
			b(-78+trim,-103-y,156-trim*2,2,tint.lightened(.16) if y%4==0 else tint)
		if style=="mansion":
			for x in [-61,-22,22,61]:
				frame(x-3,-92,6,93,CREAM)
				b(x,-89,2,89,LIGHT)
				for y in [-91,-7]:frame(x-5,y,10,6,LIGHT)
			draw_circle(Vector2(0,-110),8,WOOD)
			draw_circle(Vector2(0,-110),6,CREAM)
			b(0,-114,1,5,INK)
			b(0,-110,4,1,INK)
		else:
			for x in [-65,-22,19,62]:frame(x,-41,4,42,WOOD)
			for x in [-60,26]:
				for j in 6:frame(x+j*6,-16,2,16,MID)
				frame(x-3,-18,38,2,WOOD)
			if style=="village":roof(-72,-43,144,10,BRICK)
			if style=="woods":
				for x in [-66,-51,48,61]:
					for j in 7:b(x+sin(j)*2,-94+j*5,6,7,Color("#46633f") if j%2 else MINT)
	if style=="drain":
		for x in [-45,45]:
			draw_circle(Vector2(x,-22),19,INK)
			draw_circle(Vector2(x,-22),16,Color("#737870"))
			draw_circle(Vector2(x,-22),13,DARK)
			for j in range(-9,10,5):b(x+j,-32,2,20,Color("#78898b"))
	# Metal soffit, recessed windows and side lamps keep the entrance legible at dusk.
	for i in range(4):
		b(-62,-39+i,124,1,Color(INK,.33-i*.065))
	for x in [-69,63]:
		for y in range(-height+6,-10,20):
			b(x,y,6,2,Color(INK,.47))
			b(x+1,y+1,5,1,Color(WHITE,.35))
	if style in ["police","hospital","mall","cinema","net","terminal","motel","church","pier"]:
		for x in [-22,22]:
			for r in [11,8,5]:draw_circle(Vector2(x,-30),r,Color(GOLD,.056))
			frame(x-2,-36,5,9,INK)
			b(x-1,-35,3,6,CREAM)
			b(x,-34,1,5,WHITE)
			b(x-1,-28,3,1,GOLD)
	if style=="net":
		for x in [-50,32]:
			b(x,-31,19,12,Color("1f3347"))
			for j in 3:
				b(x+1+j*6,-30,5,6,Color("399894"))
				b(x+2+j*6,-29,3,3,Color("acf6e8"))
				b(x+1+j*6,-21,5,1,Color("d984b8"))
			b(x-1,-18,21,2,Color("496472"))
	if style=="terminal":
		for x in [-56,7]:
			for j in 6:b(x,-38+j*3,49,2,Color("304356").darkened(j*.09))
			b(x,-37,49,1,Color("dac58b"))
			for k in range(0,49,12):b(x+k,-20,2,12,Color("404d56"))
	landmark_trim(height,stone,tint)
	plaque(facade_text,-65,-60,130,17,tint,10)
	cornice(-70,-44,140,tint)
	if style=="cinema":
		for x in range(-63,66,6):
			for y in [-61,-43]:b(x,y,3,3,GOLD if x%4 else WHITE)
		for x in [-60,39]:
			frame(x,-36,21,31,CREAM)
			frame(x+2,-34,17,27,TEAL if x<0 else BRICK)
			draw_circle(Vector2(x+11,-24),6,GOLD)
			for j in 5:b(x+4+j*3,-17-j%3,3,4+j%3,INK)
			draw_circle(Vector2(x+9,-21),3,INK)
			b(x+6,-21,6,6,INK)
			for j in 3:b(x+3+j*5,-32,4,1,LIGHT)
			b(x+4,-12,13,2,LIGHT)
	for i in 3:frame(-18-i*3,i*2,36+i*6,2,stone.lightened(.2))
