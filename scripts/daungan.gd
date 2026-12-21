extends Node2D
## Original artwork on the 688 x 384 world pixel grid.
const INK="212835"
const OAK="875437"
const WOOD="50332b"
const SAND="dfb77a"
const BRASS="c59048"
const CAP="e1d1a4"
const STONE="998a72"
const DARK="514d48"
const WHITE="f7e6bd"
var kind=""
var section=""
var shoreline=PackedVector2Array()
var far_shore=PackedVector2Array()
var seed_px=0
var age=0.
var base=Vector2.ZERO
var frame=0
var paint="b6543d"
var rng=RandomNumberGenerator.new()

static func place(w,key,x,y,layer,sz=1.,variant=0):
	var art=new()
	art.kind=key
	art.seed_px=variant
	art.position=Vector2(x,y)
	art.base=art.position
	art.scale=Vector2.ONE*sz
	art.z_index=layer
	art.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	w.add_child(art)
	art.set_process(key in ["banca","ripples","drifter"])
	return art
static func boat(w,x,y,size_px,variant=0,drift=false):
	var hull=place(w,"drifter" if drift else "banca",x,y,-9,size_px,variant)
	hull.paint=["b64b32","197d75","37597c","c48234"][variant%4]
	place(hull,"ripples",0,0,-1,1.,variant)
func _process(delta):
	age+=delta
	var next=floori(age*12.)
	if frame==next:return
	frame=next
	if kind=="ripples":
		queue_redraw()
	else:
		var ph=age*1.4+seed_px*1.84
		var drift=sin(age*.22)*23. if kind=="drifter" else 0.
		position=base+Vector2(roundf(drift+sin(ph*.58)*1.35),roundf(sin(ph)*1.55+cos(.6*ph)*.45))
func r(x,y,w,h,c):
	draw_rect(Rect2(roundf(x),roundf(y),roundf(w),roundf(h)),Color(c))
func ln(x,y,a,b,c,thick=1):
	draw_line(Vector2(roundf(x),roundf(y)),Vector2(roundf(a),roundf(b)),Color(c),thick)
func px(x,y,c):r(x,y,1,1,c)
func box(x,y,w,h,col,top="",border=INK):
	r(x,y,w,h,border);r(x+1,y+1,w-2,h-2,col)
	if top!="":r(x+1,y+1,w-2,1,top)
	r(x+1,y+h-2,w-2,1,"2014274d")
func spot(x,y,a,b,c):
	draw_set_transform(Vector2(x,y),0.,Vector2(1.,float(b)/a))
	draw_circle(Vector2.ZERO,a,Color(c))
	draw_set_transform(Vector2.ZERO)
func reeds(x,y):
	spot(x,y,7,2,"18383387")
	for i in 9:
		var dx=rng.randi_range(-8,8)
		var h=rng.randi_range(5,14)
		ln(x+i%4-2,y,x+dx,y-h,"2d492c",2)
		ln(x+i%4-1,y-1,x+dx+1,y-h,["8e9a48","5c823c","b0ab5c"][i%3])
	for i in [0,4]:
		r(x+i-3,y-16+i,2,5,"78412b");px(x+i-3,y-16+i,"da9d55")
func rock(x,y,s):
	spot(x+1,y+2,s+2,s*.48,"12383d85")
	for j in range(-s,s+1):
		var t=absf(float(j)/s)
		var h=roundi(s*(.78-.45*t)) if t<.83 else 1
		r(x+j,y-h,1,h+1,"373e42")
		if h>1:r(x+j,y-h,1,h-1,"60685f" if j>1 else "848577")
		if h>2:r(x+j,y-h,1,1,"b5ac87")
	r(x-s+1,y+2,s+3,1,"9bd1bdbb")
func lilies(x,y):
	for i in 6:
		var a=x+rng.randi_range(-11,11)
		var b=y+rng.randi_range(-6,6)
		spot(a,b+1,5,3,"0c383b")
		spot(a,b,5,2,"567737" if i%2 else "749446")
		r(a-3,b-2,5,1,"a3b85c");r(a,b,5,1,"164445")
		if i==5:
			r(a-2,b-4,5,4,"c14e68");r(a-1,b-5,3,4,"ffaaa0");r(a,b-3,2,2,"fce7a4")
func shore():
	if section in ["hilaga","timog"]:
		for side in [-1,1]:
			var path=shoreline if side==-1 else far_shore
			for p in path:
				var x=p.x
				var y=p.y
				var offset=rng.randi_range(0,2)
				r(x-4,y,9,2,"2a433c")
				r(x-3,y-1,6,2,"786c4b")
				r(x+2*side-1,y,3,2,"9f8a60")
				r(x+side*4,y-1,3,3,["4b602d","778442","7b903c"][offset])
				if rng.randf()<.5:r(x-side*5,y,4,1,"9ce1c461")
			for i in range(1,path.size()-3,6):
				var p=path[i]
				rock(p.x+side*2,p.y,rng.randi_range(3,8))
				if i%4==1:reeds(p.x+side*7,p.y)
				if (i+side*2)%5==2 and (p.y<136 or p.y>307):lilies(p.x-side*17,p.y+3)
	elif section in ["isla","palengke"]:
		for p in shoreline:
			var x=p.x
			var y=p.y
			var h=19+floori(5.*sin(.06*x))+rng.randi_range(0,3)
			r(x,y,2,h,"ae935c");r(x,y,2,h-2,"d5b579")
			r(x,y,2,4,"b19358");r(x,y,2,1,"ffedb9")
			if rng.randf()<.5:r(x,y+rng.randi_range(4,h-1),2,1,"eacb8d")
			if rng.randf()<.33:r(x,y+h-1,3,2,"71823d")
		for i in range(5,shoreline.size(),16):
			var p=shoreline[i]
			if absf(p.x-344)<42:continue
			if rng.randf()<.62:rock(p.x,p.y+3,rng.randi_range(3,8))
			if rng.randf()<.43:reeds(p.x+6,p.y+13)
	elif section in ["daungan","muelle"]:
		var front=section=="muelle"
		for p in shoreline:
			var y=p.y-5 if front else p.y-7
			r(p.x,y,2,13,DARK);r(p.x,y+1,2,8,STONE)
			r(p.x,y+1,2,2,CAP)
			if int(p.x)%16==0:r(p.x,y,1,10,"50483e")
			if rng.randf()<.6:r(p.x,y+9,2,rng.randi_range(1,4),"41604e")
		for x in [164,521]:
			for y in range(278 if front else 0,395 if front else 89,14):
				box(x-5,y,12,15,STONE,CAP,DARK)
				r(x-3,y+1,2,12,"d1c19e")
		for x in [180,237,452,510]:bollard(x,269 if front else 116)
func bollard(x,y):
	spot(x+1,y,7,2,"17282f96")
	box(x-4,y-11,8,12,"60554b","bc9267")
	box(x-6,y-13,12,5,"514747","af9380");r(x-4,y-5,8,2,SAND)
func lantern(x,y):
	box(x-5,y-7,11,8,"524539","bba063")
	box(x-3,y-23,7,17,"584330",BRASS)
	r(x-1,y-22,2,14,"ab753f")
	box(x-6,y-25,13,5,BRASS,WHITE)
	box(x-7,y-42,15,18,"935825","ffe2a0")
	r(x-5,y-40,11,13,"ffd375");r(x-3,y-39,5,11,"fff1b9")
	for a in [-4,4]:r(x+a,y-40,1,13,"bc8045")
	for j in 5:
		r(x-2-2*j,y-49+j*2,5+4*j,2,INK)
		r(x-1-2*j,y-49+j*2,3+j*2,1,"756147")
	r(x-1,y-52,3,4,DARK);px(x,y-52,CAP)
	for j in 4:spot(x,y-34,10+j*3,11+j*3,"ffce6711")
func brick(x,y,width,height):
	box(x,y,width,height,["94816a","9e9077","948872","877b68"][rng.randi_range(0,3)],"c7b491","514a44")
	for i in range(0,width,4):
		r(x+rng.randi_range(1,width-2),y+rng.randi_range(2,height-2),2,1,["51413433","dab98166"][i%2])
func masonry(x,y,width,height):
	for row in range(0,height,9):
		var offset=0
		while offset<width:
			var n=mini(width-offset,13 if offset==0 and row%2 else 23)
			if n>2:brick(x+offset,y+row,n,9)
			offset+=n
func vine(x,y,n):
	for j in n:
		var dx=x+roundi(2.*sin(j*.75))
		var dy=y+j*3
		dx+=rng.randi_range(-2,2)
		r(dx,dy,2,4,"31442e")
		for side in [-1,1]:
			r(dx+side*2-1,dy+1,4,3,"364a2d")
			r(dx+side*2-1,dy,4,2,"6a7834" if j%2 else "71863d")
			r(dx+side*2,dy,2,1,"98a050")
func parapet():
	box(-103,-7,206,8,"827562","decc9d",DARK)
	for x in range(-100,99,8):
		r(x,-18,4,12,"2a3839");r(x+1,-17,1,8,"718179")
		r(x-1,-15,6,3,"485048");r(x,-15,3,1,"a19971")
	box(-105,-22,210,6,STONE,CAP,DARK)
	r(-104,-20,208,1,"b3a17a")
	for x in [-96,-49,0,49,96]:
		box(x-7,-25,14,25,STONE,CAP,DARK)
		r(x-5,-22,3,20,"c4b799");r(x+4,-22,2,20,"685e4f")
		box(x-9,-28,18,6,"b4a489",CAP,DARK)
		box(x-8,-5,16,6,"998874",CAP,DARK)
		if abs(x)==96 and kind=="railing":lantern(x,-27)
func span():
	for j in range(-87,88):
		var arch=roundi(sqrt(maxf(0.,1.-j*j/7569.))*44.)
		var h=63-arch
		r(j,0,1,h+17,"101d2973");r(j,0,1,h+9,"16202a")
		r(j,0,1,h+6,"383633");r(j,0,1,h+1,"252936")
		r(j,0,1,h-1,"756854");r(j,h-13,1,11,"b4a284")
		r(j,h-12,1,2,"e8d7ac");r(j,h-3,1,1,"7f735f")
		if j%7==0:r(j,6,2,3,"554c40")
	for i in range(1,22):
		var a=i*PI/22
		ln(cos(a)*87,62-sin(a)*44,cos(a)*94,62-sin(a)*56,"615544",2)
	for sx in [-1,1]:
		var x=sx*90
		masonry(x-11,4,23,54)
		box(x-13,56,27,8,"786952","b4aa86",DARK)
		r(x-11,63,24,3,"1b353be6");r(x-9,66,22,1,"8dc3b5a0")
		brick(x-10,7,20,20)
		box(x-7,10,15,26,"534837","c79058")
		box(x-6,17,13,16,"e9a54e","ffd288",WOOD)
		r(x-3,19,6,11,"fff4b8")
		for j in range(5):spot(x,24,11+j*3,12+j*3,"ffbd4210")
		for j in 4:r(x-2-j*2,11+j*2,5+j*4,2,INK)
		vine(x-sx*10,3,9);vine(x+sx*8,8,13)
	for y in range(0,21):
		var d=9-floori(y*.2)
		r(-d,y,d*2+1,1,DARK);r(-d+1,y,d*2-1,1,"d9ba83")
	r(-3,8,7,7,"876541");r(-1,9,3,4,"efce83")
	box(-106,-3,212,9,"98856c",CAP,DARK)
	for x in range(-102,102,17):r(x,-2,1,6,"574a42")
	for x in [-66,71]:vine(x,2,5)
	draw_set_transform(Vector2.ZERO,0.,Vector2(1,.62))
	parapet()
	draw_set_transform(Vector2.ZERO)
func deck(w,h):
	var left=-floori(w*.5)
	r(left-3,2,w+6,h+5,"0b29387a");r(left-1,0,w+2,h+2,WOOD)
	for y in range(0,h,7):
		var col=["a7744b","916040","aa784b","9d6c48"][rng.randi_range(0,3)]
		box(left,y,w,8,col,"dba96d","57382c")
		for j in 7:r(left+rng.randi_range(4,w-19),y+rng.randi_range(2,5),rng.randi_range(3,14),1,"59332755")
		for dx in [left+5,-left-6]:r(dx,y+3,2,2,DARK);px(dx,y+3,CAP)
		if w>90:
			for x in range(left+38+(y%3)*19,-left-12,87):
				r(x,y+1,1,6,WOOD)
				for dx in [-3,3]:px(x+dx,y+3,DARK)
	for x in [left+1,-left-5]:
		r(x,0,4,h,"78482f");r(x,0,1,h,"bc8653")
	for x in [left+2,-left-2]:
		for y in range(5,h+1,35):bollard(x,y)
func wharf():
	for x in [-207,-123,-39,39,123,207]:
		bollard(x,1)
		if x not in [-39,207]:
			for i in 84:
				var dy=roundi(sin(i*PI/84)*6)
				r(x+i,-8+dy,1,2,WOOD);px(x+i,-9+dy,SAND)
	if kind=="wharf":
		for x in [-38,38]:lantern(x,1)
func underpass():
	for x in [189,495]:
		spot(x+4,132,44,7,"19303366")
		masonry(x-24,0,48,130)
		for a in [-24,14]:box(x+a,20,10,108,"837768","a99b78",DARK)
		box(x-31,116,62,10,"a4906b",CAP,DARK)
		box(x-34,125,68,9,"817864","ac997a",DARK)
		for j in range(12):r(x-19+rng.randi_range(0,35),111+rng.randi_range(0,10),3,3,"526039bb")
		for i in range(-28,30,13):vine(x+i,26,rng.randi_range(3,10))
	for x in range(-30,700,61):
		box(x,0,61,37,"655747","b4a182",DARK)
		for j in range(3):r(x+1,4+j*8,59,2,"3e3732")
	box(-10,26,710,10,"968463",CAP,DARK)
	for x in [118,260,427,570]:lantern(x,95)
func banca():
	for y in [-24,5]:
		box(-53,y,107,4,"ae7c4c","efd395",WOOD)
		for x in range(-48,53,17):r(x,y,2,4,"745237")
		for s in [-1,1]:ln(s*52,y+2,s*59,y-1,"d2a26d",2)
	for x in [-36,30]:
		ln(x+7,-24,x-4,6,WOOD,4);ln(x+7,-24,x-4,6,"f5d398",2)
	box(-51,-17,103,8,"4f392c",SAND)
	for i in 6:box(-45+16*i,-18,7,5,OAK,SAND)
	for x in [-32,29]:
		r(x,-35,4,22,WOOD);r(x+1,-35,1,20,"f3c481")
	# Seat backs, fishing gear and a covered ice chest.
	for x in [-26,-7,13]:
		box(x,-24,16,9,"784836","b88253",WOOD)
		r(x+2,-21,12,2,"ad7042")
	if seed_px%2==0:
		box(-20,-29,17,13,"c6b18d",WHITE)
		r(-18,-25,13,5,"3d8081")
	else:
		for x in [-17,-7,3]:
			box(x,-30,10,12,"626f65","bda56a",WOOD)
			r(x+2,-29,2,9,"988358")
	for j in 8:
		var d=3*j
		r(-65+d,-16+j*2,130-d*2,2,[INK,WHITE,"1d575c","297577",paint,"cf933e","683931",INK][j])
	for x in [-65,58]:
		r(x,-18,8,4,INK);r(x+1,-17,7,2,WHITE)
	for x in [-40,35]:
		r(x,-13,3,4,OAK);r(x,-13,2,2,CAP)
	for j in 5:
		r(-33-2*j,-47+j*2,67+4*j,2,paint)
		r(-32-2*j,-47+j*2,2,2,SAND)
		r(32+j*2,-47+j*2,2,2,WOOD)
		for x in range(-21,34,11):r(x,-47+j*2,2,2,"e9ca872e")
	for x in [-31,29]:
		r(x,-32,2,16,WOOD)
	box(-40,-39,81,7,paint,SAND)
	for i in 9:
		var x=-39+i*9
		r(x,-38,8,2,"ffd89653");r(x,-35,8,3,"20193255")
		r(x,-33,2,3,WHITE if i%2 else paint)
	r(-41,-40,84,1,INK);r(-33,-48,67,1,INK);r(-30,-47,62,1,SAND)
	r(-39,-16,72,1,"ffd998")
	r(-31,-6,62,2,paint)
	for x in [-29,23]:
		r(x,-15,2,11,WOOD);r(x+1,-13,2,7,SAND)
	# Life ring and marker lamp
	spot(16,-19,7,7,INK);spot(16,-19,6,6,"e07538")
	r(14,-25,4,12,WHITE);r(10,-21,12,4,WHITE)
	spot(16,-19,3,3,WOOD)
	box(-51,-29,3,14,"ac743d")
	r(-53,-30,7,3,INK);r(-52,-29,5,3,WHITE)
	r(-49,-27,10,1,"122c36")
	box(41,-25,9,9,"494a50","8f9b92");r(41,-22,9,2,paint)
	for x in [-39,27]:
		r(x,-9,12,1,WHITE);px(x+4,-8,WHITE)
	for x in [-25,25]:
		ln(x,-7,x-4,6,WOOD,3);ln(x,-7,x-4,6,"d9b677")
		box(x-7,4,6,5,"ad7952",WHITE,WOOD)
func wake():
	spot(2,2,62,6,"1233427a")
	for j in 17:
		var x=(j*43)%122-63+sin(age*1.6+j*.3)*5.
		r(x,2+posmod(j*11,13),4+(j%8),1,"b1e3d3a3" if j%3 else "fcf2d5b2")
	for j in 10:r(-29+j*6+sin(age+j)*3,10+posmod(j*3,9),7,1,Color(get_parent().paint,.30))
func _draw():
	rng.seed=73+seed_px
	match kind:
		"edge":shore()
		"span":span()
		"railing":parapet()
		"underpass":underpass()
		"banca","drifter":banca()
		"ripples":wake()
		"wharf","mooring":wharf()
		"slip":
			deck(57 if seed_px==0 else 68,77)
			if seed_px==0:
				for x in [-26,26]:lantern(x,55)
		"jetty":deck(463,238)
