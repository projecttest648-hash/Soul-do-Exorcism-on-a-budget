extends Sprite2D
## Animated dispensers and potted plants share the old Sprite2D floor anchor.
var kind:String
var detail:String
var compact:=false
var phase:=0
var age:=0.0

func _init(what:String, style:String):
	kind=what
	detail=style
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST

func _process(delta:float):
	age=fmod(age+delta,2.08)
	var next:=floori(age/0.26)%8
	if phase!=next:
		phase=next
		queue_redraw()

func r(x,y,w,h,col):
	draw_rect(Rect2(roundf(x),roundf(y),roundf(w),roundf(h)),Color(col))

const OUT="162332"
const FRAME="344758"
const BLUE="355275"
const IVORY="f6f4d7"
const SEA="428d92"
const EM="183538"
const SHADOW="18333a"
func _draw():
	if kind=="cool":dispenser(detail=="clinic")
	elif detail=="pink":bougainvillea()
	elif detail=="snake":sansevieria()
	elif detail=="orchid":orchid()
	else:calathea()
func p(x,y,c):
	r(x,y,1,1,c)
func span(x,y,half,c):
	r(x-half,y,half*2+1,1,c)
func oblong(x,y,w,h,c):
	for a in range(-h,h+1):
		span(x,y+a,roundi(w*sqrt(maxf(0,1.-pow(a/(h+.24),2)))),c)
func edge(x,y,w,h,c):
	r(x+1,y,w-2,h,c)
	r(x,y+1,w,h-2,c)
func wire(x,y,x2,y2,c):
	var dist=maxi(1,maxi(abs(x-x2),abs(y-y2)))
	for k in dist+1:
		p(roundi(lerpf(x,x2,float(k)/dist)),roundi(lerpf(y,y2,float(k)/dist)),c)
func foot(w):
	oblong(1,-1,w+1,3,"0d162921")
	oblong(1,-1,w,2,"0b102a47")
	oblong(0,-1,w-3,1,"0b102a50")
func jug(y,clinic):
	var glass="3b869b" if clinic else "3467a3"
	var surface_light="73d5d6" if clinic else "7dbfe8"
	var mid="369bb8" if clinic else "4388c5"
	var band="204e77" if clinic else "254177"
	var white="d4f6f6"
	r(-5,y-5,11,6,OUT)
	r(-4,y-4,9,5,band)
	r(-2,y-4,4,4,mid)
	for i in 17:
		var w=[6,7,8,8,8,9,9,8,8,8,8,9,9,8,8,7,5][i]
		var v=y-19+i
		span(0,v,w,OUT)
		if i==0:continue
		span(0,v,w-1,glass if i<6 else band)
		r(-w+2,v,2*w-5,1,"80c6d8" if i<6 else mid)
		if i in [1,5,11,15]:r(-w+1,v,2*w-1,1,surface_light)
		if i in [6,12]:r(-w+1,v,2*w-1,1,glass if i==12 else white)
		p(w-2,v,band)
		p(-w+2,v,white if i<6 else surface_light)
		if i in [2,3,4,8,9,10,13]:p(-w+3,v,white if i<4 else "a5e8fa")
	r(-4,y-18,7,1,white)
	r(-1,y-17,5,1,"aeebef")
	r(-3,y-3,7,1,glass)
	for i in 2:
		var u=(phase+4*i)%8
		if u<7:
			var x=-2+4*i+([0,0,1,1,0,0,-1,0][u] if i==0 else 0)
			var v=y-5-u
			p(x,v,white)
			if i==0 and u in [2,3,4,5]:
				p(x+1,v,"87e7ef");p(x,v+1,"9defee");p(x+1,v+1,glass)
	r(-6,y-2,13,3,OUT)
	r(-5,y-2,11,1,surface_light)
	r(-5,y-1,10,1,"36557c")
func dispenser(clinic):
	var hi="f5f8eb" if clinic else "ffecc8"
	var base="dae6db" if clinic else "e0c3a0"
	var side="93b5b9" if clinic else "bd8c69"
	var trim="336e77" if clinic else "445770"
	var y=-34 if clinic else -31
	foot(12)
	for u in [-8,5]:r(u,-4,4,4,OUT)
	edge(-10,y,21,-y-1,OUT)
	r(-9,y+2,19,-y-5,side)
	r(-9,y+2,16,-y-5,base)
	r(-8,y+2,1,-y-6,hi)
	r(7,y+4,1,-y-8,"1c294329")
	edge(-11,y-2,23,6,OUT)
	r(-10,y-1,21,3,trim)
	r(-9,y-1,18,1,hi)
	r(-9,y+2,18,1,side)
	edge(-8,y+4,16,13,FRAME)
	r(-7,y+6,14,9,"243747")
	r(-6,y+10,12,4,"385363")
	r(-5,y+13,10,1,"436774")
	for i in 2:
		var x=-6+7*i
		r(x,y+4,5,5,OUT)
		r(x+1,y+4,3,3,"52b2e7" if i else "ca5442")
		r(x+1,y+4,2,1,"a9e3fd" if i else "ffac74")
		r(x+1,y+8,3,2,"92b6c0");p(x+1,y+8,hi)
		r(x+1,y+10,2,1,OUT)
	r(-8,y+15,16,2,"829da3")
	for x in range(-6,7,3):r(x,y+15,2,1,FRAME)
	r(-8,y+16,16,1,"dce4db");r(-7,y+17,14,1,trim)
	r(-9,y+19,16,1,side)
	r(-8,y+20,15,1,hi)
	r(-9,-4,18,2,trim);r(-8,-4,14,1,FRAME)
	if clinic:
		edge(-6,-12,12,8,side)
		r(-5,-11,10,6,"bbd4ce")
		for h in [-10,-8,-6]:r(-4,h,8,1,"55737e")
		r(-4,y+2,6,1,"50bbc0");p(6,y+1,"aef4ae")
		r(-1,-14,3,1,SEA)
	else:
		r(-5,-9,9,2,side);r(-4,-9,7,1,FRAME)
		r(-7,-6,13,1,"b7896c")
		edge(10,-28,6,17,OUT)
		r(11,-26,4,13,"818b8a")
		r(11,-25,3,10,"cac1a7")
		for z in range(-25,-14,3):r(11,z,3,1,hi)
		r(10,-28,6,2,trim);r(11,-28,4,1,hi)
		r(11,-14,4,2,trim);r(12,-12,2,2,hi)
	jug(y-1,clinic)

func planter(style):
	foot(10)
	var glazed=style in ["pink","orchid"]
	var body="49939a" if style=="pink" else ("7896ac" if glazed else "bd7140")
	var dark="305061" if glazed else "663934"
	var light="9bd9c4" if glazed else "e9a559"
	oblong(0,-1,7,1,OUT)
	for j in 11:
		var n=[8,8,8,8,8,8,7,7,6,6,6][j] if glazed else [9,9,9,8,8,8,8,7,7,7,7][j]
		var y=-11+j
		span(0,y,n,OUT)
		span(0,y,n-1,dark)
		r(-n+2,y,n*2-5,1,body)
		r(-n+3,y,2,1,light)
		if j in [0,9]:span(0,y,n-1,dark)
		if glazed and j in [2,6]:r(-n+1,y,2*n-3,1,"f5dc9f")
		if style=="leaf" and j in [1,3,5,7]:
			for x in range(-n+2+(j%3),n-1,4):r(x,y,2,1,"f7c375")
	if style=="pink":
		r(-2,-8,3,3,"f3cd73");r(-3,-7,5,1,"f3cd73");p(-1,-7,"b66d3e")
	if style=="orchid":
		for u in [-4,0,4]:p(u,-7,IVORY);p(u+1,-6,light)
	edge(-10,-14,21,5,OUT)
	r(-9,-13,19,3,dark);r(-8,-13,15,1,light)
	r(-8,-11,16,1,body);r(-6,-12,12,1,"4d372c")
func drift(j):
	return roundi(sin((phase+j)*PI*.25))
func leaf(x,y,u,v,width,tone,ribs=false):
	var axis=Vector2(u-x,v-y)
	var n=roundi(axis.length())
	var normal=Vector2(-axis.y,axis.x).normalized()
	var colors=[["163a36","2e6650","509253","9ebf66"],["133735","22513e","3d7643","78ab53"],["204236","44743a","7ea74b","c4d36e"],["193e42","2f6c61","56a477","a4d280"]][tone]
	for t in n+1:
		var point=Vector2(x,y)+axis*float(t)/n
		var w=roundi(width*pow(maxf(0.,sin(PI*float(t)/n)),.7))
		for j in range(-w,w+1):
			var a=(point+normal*j).round()
			var col=colors[0 if abs(j)==w else (1 if j>0 else 2)]
			if j==0 and w>0:col=colors[3]
			if ribs and abs(j)>0 and abs(j)<w and t>2 and posmod(t-abs(j),4)==0:col=colors[2 if j>0 else 3]
			p(a.x,a.y,col)
func calathea():
	planter("leaf")
	for i in 7:
		var x=[-7,5,12,-14,-16,16,-1][i]+drift(i)
		if compact and x>8:x-=5
		var y=[-41,-40,-32,-33,-22,-22,-29][i]
		var a=roundi(x*.3)
		var b=roundi((-12+y)*.5)+4
		wire(0,-12,a,b,EM)
		leaf(a,b,x,y,4 if i!=6 else 5,[1,3,1,0,2,0,3][i],true)
func sansevieria():
	planter("snake")
	for i in 8:
		var x=[-9,4,0,10,-12,6,-6,1][i]+drift(i)
		var h=[22,25,29,21,14,16,17,12][i]
		for j in h:
			var f=float(j)/h
			var u=roundi(lerpf(x*.37,x,pow(f,1.6)))
			var w=2 if j<h-4 else (1 if j<h-1 else 0)
			span(u,-12-j,w,EM)
			if w<1:continue
			span(u,-12-j,w-1,"397851" if i%2 else "346345")
			if w==2:
				p(u-1,-12-j,"b7be57")
				if j%4==1:r(u,-12-j,2,1,"789947")
				if j%5==3:p(u,-12-j,"528b49")
func petal(x,y,shade):
	var tone=[["6d304c","c13c64","f37985"],["862d4d","dc5674","ffa5a5"],["573459","9b518b","df8fcb"],["794b74","dfa0ca","fff2d5"],["a75332","e69049","ffce7c"]][shade]
	oblong(x,y,3,2,tone[0])
	span(x,y-2,2,tone[0]);span(x,y,3,tone[0])
	for delta in [Vector2(-2,-1),Vector2(0,-2),Vector2(1,-1),Vector2(-1,0)]:
		r(x+delta.x,y+delta.y,2,2,tone[1])
	r(x-1,y-2,2,1,tone[2]);p(x-2,y-1,tone[2]);p(x+2,y-1,tone[2])
	p(x,y,"fff1b4");p(x,y+1,"ffaf5d")
func bougainvillea():
	planter("pink")
	for i in 7:
		var x=[-13,13,-5,1,8,-10,3][i]+drift(i)
		var y=[-26,-23,-34,-26,-31,-19,-19][i]
		var u=roundi(x*.48)
		wire(0,-12,u,-19,"593d32");wire(u,-19,x,y,"3d543c")
		leaf(u,-19,x,y-3,3,i%3)
		leaf(x,y+4,x+(-6 if x>0 else 5),y+1,2,(i+2)%3)
		petal(x-2,y-1,i%2);petal(x+2,y,1-i%2)
		if i%2:petal(x,y+3,0)
func orchid():
	planter("orchid")
	for i in 2:
		var end=drift(2*i)+(-11 if i==0 else 10)
		var y=-39 if i==0 else -32
		wire(0,-13,end*.4,y+2,"2c4e39")
		wire(end*.4,y+2,end,y,"528749")
		for j in 3:
			var u=roundi(end*(.39+.36*j))
			var z=y+[3,0,4][j]
			petal(u,z,4 if position.x>300 else 2+(j%2))
			p(u+1,z+1,"893854")
		oblong(end,y+7,1,2,"b35d93")
	for side in [-1,1]:
		leaf(0,-13,side*8,-25,3,1)
		leaf(0,-13,side*14,-18,3,0)
		leaf(0,-13,side*11,-11,2,3)
