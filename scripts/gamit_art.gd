extends RefCounted
## World drawings use feet as the origin, inventory uses the icon centre.
const K="211b29"
const W="463039"
const A="784433"
const B="ad6740"
const H="ebae65"
const E="ffe1a0"
const D="31303d"
const T="385060"
const F="6a8590"
const S="acc6be"
const P="f6ecce"
const M="77e7c4"
const R="bd4937"
const L="24605e"
const C="358783"
const PALETTE=[R,L,"c88a39","536180","775066","687c49","b86640"]
const ICONS = ["bag", "map", "notes", "lens", "recorder", "tape", "torch", "phone", "cell", "key", "ticket_stub", "fare_change", "coffee", "fish", "books", "flowers", "salt", "ward"]
const MOVING_ICONS = ["recorder", "phone", "coffee"]
const MOVING_PROPS = ["reader", "projector", "mix", "press", "monitor", "timbang", "parola", "banderitas", "kabaong"]

var surface:CanvasItem
var phase:int
var position:Vector2

func paint(canvas:CanvasItem, what:String, style:String, frame:int, at:Vector2):
	surface=canvas
	position=at
	phase=frame%8
	art(what,style)
	surface=null

func icon(canvas:CanvasItem, what:String, frame:int):
	surface=canvas
	phase=frame%8
	pocket(what)
	surface=null

func r(x,y,w,h,col):
	surface.draw_rect(Rect2(roundf(x),roundf(y),roundf(w),roundf(h)),Color(col))

func words(s,x,y,w,sz,col):
	surface.draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER,w,sz,Color(col))

func dot(x,y,col):
	r(x,y,1,1,col)
func trimbox(x,y,w,h,col):
	r(x+1,y,w-2,h,col)
	r(x,y+1,w,h-2,col)
func rim(x,y,w,h,col,hi,lo=K):
	trimbox(x,y,w,h,lo)
	r(x+1,y+1,w-2,h-2,col)
	r(x+2,y+1,w-4,1,hi)
	r(x+1,y+2,1,h-4,Color(hi).darkened(.18))
	r(x+2,y+h-2,w-3,1,"0b0c2260")
func el(x,y,rx,ry,col):
	for i in range(-ry,ry+1):
		var m=roundi(rx*sqrt(1.-pow(i/(ry+.28),2)))
		r(x-m,y+i,m*2+1,1,col)
func coin(x,y,n,col,hi=E):
	el(x,y,n,n,K)
	el(x,y,n-1,n-1,col)
	r(x-1,y-n+1,3,1,hi)
	dot(x-n+1,y,hi)
func ln(x,y,u,v,col,wide=1):
	var n=maxi(1,maxi(abs(x-u),abs(y-v)))
	for j in n+1:
		var f=float(j)/n
		r(roundi(lerpf(x,u,f)),roundi(lerpf(y,v,f)),wide,wide,col)
func shine(x,y,n):
	for i in range(n,0,-3):el(x,y,i,i,"ffb8530b")
func shadefoot(w):
	el(1,-1,w,3,"100d231e")
	el(0,-1,w-4,2,"0e0b2436")
func board(x,y,w,h,base=A):
	rim(x,y,w,h,base,"d68a51")
	r(x+2,y+2,w-4,1,"ffcf803c")
	for j in range(0,maxi(1,roundi(w*h*.018))):
		var u=x+2+(j*27+abs(y))%(w-7)
		var v=y+2+posmod(j*17+u,h-3)
		r(u,v,mini((j*7)%8+2,x+w-u-2),1,"3d1f2d65" if j%2 else "ffa6665a")
func leg(x,y,h):
	rim(x,y,6,h,A,H)
	r(x+2,y+2,1,h-3,B)
	for dy in [4,h-4]:
		r(x,y+dy,6,2,W)
		r(x+1,y+dy,4,1,"c17a48")
	r(x-1,y+h-2,8,2,K)
	r(x,y+h-2,5,1,A)
func top(w):
	shadefoot(w)
	for x in [-w+3,w-9]:leg(x,-19,19)
	board(-w+2,-22,w*2-4,10)
	board(-w,-30,w*2,12,"a86339")
	r(-w+2,-25,w*2-4,1,"824636")
	r(-w+1,-21,w*2-2,1,H)
	r(-w+2,-17,w*2-4,2,"2d152a8e")
func boxpull(x,y,w,h):
	rim(x,y,w,h,"965337","c4824f",W)
	r(x+3,y+3,w-6,h-6,A)
	var m=x+roundi(w*.5)
	var v=y+floori(h*.5)
	r(m-4,v-1,8,4,W)
	r(m-3,v-1,6,1,H)
	r(m-2,v,4,1,"ad763f")
	dot(m-2,v-1,E)
func binding(x,y,w,i):
	var j=PALETTE[i%7]
	rim(x,y-5,w,6,j,Color(j).lightened(.2))
	r(x+3,y-3,w-5,2,"edc88e")
	r(x+4,y-2,w-6,1,"bc906b")
	r(x+1,y-4,1,4,j)
func vase(x,y):
	el(x,y,9,2,"23162570")
	for i in 11:
		var u=x+posmod(i*17,25)-12
		var v=y-17-((i*7)%13)
		ln(x,y-9,u,v,"3d543a")
		el(u,v+2,3,2,"25383b")
		ln(u-2,v+1,u+2,v+2,"799145")
		if i%3!=1:flower(u,v-1,i)
	el(x,y-6,6,6,K)
	el(x,y-6,5,5,"326571")
	el(x-1,y-7,4,4,"58a9a2")
	r(x-3,y-13,7,4,T)
	r(x-4,y-13,9,2,S)
	r(x-4,y-12,8,1,H)
	r(x-5,y-7,10,2,"eadfac")
	r(x-3,y-8,1,4,P)
	r(x-4,y-2,9,2,D)
	r(x-3,y-2,6,1,H)
func flower(x,y,i):
	var col=["bb4150","e69343","cb726f","f2dfb8"][i%4]
	el(x,y,3,3,"462939")
	for a in 4:
		var u=x+[-2,0,2,0][a]
		var v=y+[0,-2,0,2][a]
		el(u,v,1,1,Color(col).darkened(.25 if a>1 else 0.))
	r(x-1,y-1,2,2,"ffb549")
	dot(x-1,y-2,"fff0bc")
	dot(x-2,y-1,"ffe5b4")
func lum(x,y):
	el(x,y,8,2,"2f171b8e")
	rim(x-7,y-4,14,5,"865530",H)
	rim(x-2,y-19,5,16,"a1653d",H)
	coin(x,y-8,3,"b87a39")
	ln(x+5,y-18,x+5,y-11,"c28a4b")
	dot(x+5,y-11,E)
	for j in 14:
		var a=6+floori(j*.39)
		r(x-a-1,y-29+j,a*2+3,1,W)
		if j>0 and j<13:
			r(x-a,y-29+j,a*2+1,1,"c26a35")
			r(x-a+2,y-29+j,a*2-4,1,"f4a648")
			r(x-2,y-29+j,5,1,"ffe295")
			dot(x+4+floori(j*.15),y-29+j,"de883b")
	r(x-8,y-17,17,1,E)
	r(x-4,y-15,9,1,"fff6c3")
	dot(x,y-30,H)
	shine(x,y-18,19)
func steam(x,y):
	for j in 2:
		for k in 6:
			var u=x+j*5+roundi(1.3*sin((phase+j)*.7854+k*.82))
			dot(u,y-k-(phase+j)%3,Color(.99,.92,.76,(7-k)*.1))
func mug(x,y):
	el(x,y,7,2,W)
	el(x,y-1,6,1,"c2b89d")
	coin(x+4,y-5,3,"9cbfb3")
	el(x+4,y-5,1,1,W)
	rim(x-5,y-9,10,9,"a4c8bd",P)
	r(x-3,y-6,4,4,P)
	r(x-4,y-9,8,2,P)
	r(x-3,y-9,6,1,W)
	r(x-4,y-4,8,1,C)
	steam(x-2,y-11)
func folio(x,y,m):
	el(x,y+1,m+2,3,"39202888")
	for i in range(-m,m+1):
		var h=roundi(m*.7)
		var z=y-roundi(sin(PI*abs(i)/m)*2)
		r(x+i,z-h,1,h+2,W)
		r(x+i,z-h,1,h,"c4966a")
		r(x+i,z-h,1,h-2,"f6dea3" if i<0 else "e2c18e")
		if absi(i)<2 or abs(i)>m-2:continue
		for j in range(2,h-2,3):
			if (i*7+j*3)%11!=0:dot(x+i,z-h+j,"9d6e50")
	r(x,y-roundi(m*.7),1,roundi(m*.7),A)
	r(x+2,y-3,2,6,R)
func weave(w,h,col):
	var x=-roundi(w*.5)
	var mid=-roundi(h*.5)
	for j in range(x+1,-x-1,3):
		var sz=2+posmod(j,3)
		for y in [-h,-sz]:r(j,y,2,sz,"d9a773")
	r(x,-h+2,w,h-4,K)
	r(x+1,-h+3,w-2,h-6,col)
	for j in range(4,h-4,2):
		r(x+2,-j,w-4,1,"170e251c")
	for off in [3,6,8]:
		var tint="dea15c" if off!=6 else "4b2a38"
		for y in [-h+off+1,-off-2]:r(x+off,y,w-off*2,1,tint)
		for u in [x+off-1,-x-off]:r(u,-h+off,1,h-off*2,tint)
	for j in range(x+5,-x-4,5):
		for y in [-h+6,-7]:dot(j,y,E)
	for v in range(-h+14,-12,7):
		for u in range(x+14,-x-11,8):
			dot(u,v,"ffdc9855")
	var long_mat=h>100
	var m=15 if long_mat else (11 if h>40 else 5)
	for j in range(-2,3):
		var u=0 if long_mat else j*(28 if h>40 else 14)
		var v=mid+(36*j if long_mat else 0)
		var sz=m if j==0 or long_mat else roundi(m*.6)
		for dy in range(-sz,sz+1):
			var a=sz-abs(dy)
			r(u-a,v+dy,2*a+1,1,"db9557")
			if a>0:r(u-a+1,v+dy,2*a-1,1,"4c2937")
			if a>2:r(u-a+3,v+dy,2*a-5,1,col)
		for s in [-1,1]:
			for a in range(2,maxi(2,sz-3)):
				r(u-1,v+s*a,3,1,"e19556")
				r(u+s*a,v-1,1,3,"e19556")
		r(u-1,v-1,3,3,E)
func arch(x,y,w,h):
	for j in 14:
		var indent=roundi(12.-sqrt(169.-pow(13.-j,2)))
		r(x+indent,y+j,w-2*indent,1,K)
		if j>0:r(x+indent+2,y+j,w-2*indent-4,1,"bb8145" if j<3 else A)
	r(x-1,y+13,w+2,h-13,K)
	r(x+1,y+13,w-2,h-14,A)
func art(what,style):
	var col=style if style!="" else "785347"
	match what:
		"mat":weave(88,34,col)
		"rug":weave(156,62,col)
		"runner":weave(88,218,col)
		"seat":
			shadefoot(13)
			for x in [-10,6]:
				rim(x,-31,4,31,A,H)
				rim(x,-10,4,10,A,H)
			board(-12,-31,24,7)
			for x in range(-6,7,3):r(x,-24,2,9,B);r(x,-24,1,9,H)
			board(-12,-19,24,5)
			rim(-12,-16,24,10,col,H)
			for u in range(-9,10,3):
				for v in [-13,-11]:dot(u+v%2,v,"ffd48295")
			r(-10,-9,20,1,B)
		"pew":
			shadefoot(53)
			for x in [-50,44]:leg(x,-21,21)
			for x in [-50,0,46]:rim(x,-31,4,18,A,H)
			board(-52,-33,104,7,col)
			board(-52,-24,104,7,col)
			board(-53,-16,106,11,"995634")
			r(-50,-12,100,1,"6a392f")
			r(-49,-10,98,1,H)
			for x in [-53,46]:
				rim(x,-22,7,19,A,H)
				board(x-1,-23,9,7)
				dot(x+3,-10,E)
			for u in [-41,0,41]:dot(u,-30,E);dot(u,-21,H)
		"end":
			top(20)
			boxpull(-17,-20,34,13)
			if style=="vase":vase(0,-24)
			elif style!="bare":lum(-1,-24)
		"reader":
			top(57)
			boxpull(-22,-19,45,9)
			r(-34,-29,10,8,"216160")
			r(-31,-29,1,8,H)
			var mode=posmod(floori(position.y/41.)+floori(position.x/151.),3)
			if mode!=2:lum(-44,-25)
			else:
				binding(-54,-24,21,3)
				binding(-52,-29,21,4)
			if mode==1:vase(40,-24)
			else:
				binding(28,-24,23,4)
				binding(30,-29,20,0)
				binding(27,-34,22,1)
			folio(-6,-22,15)
			if mode!=2:mug(17,-23)
			else:
				rim(13,-36,11,13,L,H)
				ln(17,-33,22,-43,H,2)
				ln(15,-34,14,-43,R,2)
			ln(-24,-26,-17,-32,H)
		"console":
			shadefoot(44)
			for u in [-40,34]:leg(u,-17,17)
			board(-42,-29,84,25)
			for u in [-39,1]:
				for v in [-25,-15]:boxpull(u,v,38,10)
			board(-45,-34,90,8)
			r(-19,-33,39,6,"edd3a3")
			for i in range(-18,20,3):r(i,-28,1,3,E)
			lum(-31,-29)
			vase(29,-29)
			rim(-11,-55,23,26,"b97941",E)
			rim(-8,-52,17,19,"476172",S)
			for u in [-4,3]:
				var v=-44 if u<0 else -46
				el(u,v,3,4,K);el(u,v+1,2,3,"dda06c")
				el(u,-37,3,3,"98514a" if u>0 else "568b83")
			r(-7,-35,14,1,E)
		"mirror":
			shadefoot(28)
			arch(-24,-76,48,72)
			coin(0,-75,4,B)
			for i in 19:
				var off=maxi(0,roundi(17-sqrt(289.-pow(17-mini(i,17),2))))
				r(-19+off,-71+i,39-2*off,1,W)
				if i>1:r(-17+off,-71+i,35-2*off,1,F)
			r(-19,-53,39,46,W)
			r(-17,-54,35,46,T)
			for j in 53:
				var y=-60+j
				r(-16,y,33,1,Color("8fb8b8").lerp(Color("345065"),j/54.))
			for i in [0,3,9]:
				ln(-16,-28+i,15,-58+i,"bad5ce70",2)
			for u in [-25,20]:
				rim(u,-59,6,54,A,H)
				coin(u+2,-58,3,B)
				coin(u+2,-11,3,B)
			board(-28,-9,56,8)
		"divider":
			shadefoot(92)
			for u in range(-87,86,9):
				rim(u,-17,5,16,A,H)
				r(u-1,-12,7,3,W);r(u,-12,5,1,B)
			board(-93,-6,186,6)
			board(-93,-20,186,6)
			for u in [-91,-32,26,85]:
				rim(u,-23,7,23,A,H);coin(u+3,-23,3,B)
		_:work(what,col)

func stack(x,y,i):
	var col=PALETTE[i%7]
	var h=13+((7*i+3)%6)
	rim(x,y-h,8,h,col,Color(col).lightened(.32))
	r(x+1,y-h+4,6,1,H)
	r(x+1,y-4,6,1,"daa275")
	r(x+3,y-h+6,2,3,"f6d595")
func cab(w,h):
	shadefoot(w)
	board(-w+2,-h+1,w*2-4,h-2)
	r(-w+6,-h+6,w*2-12,h-11,"2d2431")
	board(-w,-h,w*2,6)
	board(-w,-7,w*2,6)
func tumbler(x,y,h,i):
	var tone=["a35f32",C,"915035","68805b","ba7947","3e7d89"][posmod(i,6)]
	rim(x-4,y-h+4,9,h-3,tone,Color(tone).lightened(.2))
	r(x-2,y-h+1,5,5,tone)
	rim(x-3,y-h,7,4,R if i%3==0 else F,P)
	r(x-3,y-6,7,4,"e6cea2")
	r(x-1,y-5,3,1,tone)
	r(x-2,y-h+5,1,h-6,"fffad67f")
func jar(x,y,i):
	if i%3==1:
		rim(x-4,y-14,10,15,"c8c2a7",P)
		r(x-3,y-11,8,4,PALETTE[i%7])
		r(x-2,y-6,5,1,A);r(x-2,y-4,3,1,A)
		r(x+3,y-13,2,13,"4c293957")
	else:tumbler(x,y,15 if i%3 else 12,i)
func reel2(x,y):
	coin(x,y,13,F,P)
	el(x,y,10,10,T)
	el(x,y,9,9,S)
	for i in 5:
		var a=TAU*(i/5.+phase/40.)
		el(x+roundi(cos(a)*6),y+roundi(sin(a)*6),2,2,D)
	coin(x,y,3,B)
func work(what,col):
	match what:
		"rack","rx":
			var meds=what=="rx"
			var w=44 if meds else 37
			cab(w,65)
			if meds:
				for i in 3:
					var y=-45+i*18
					for j in 7:jar(-32+11*j,y,i*3+j+i+1)
					board(-w+3,y+1,2*w-6,4)
			else:
				for j in 4:stack(-29+j*8,-36,j)
				for i in 3:binding(6-i,-36-i*5,20,5-i)
				board(-34,-35,68,6)
				rim(-29,-24,28,17,"ba7b40",H)
				r(-28,-21,26,2,A);r(-21,-17,12,5,P);r(-19,-15,8,1,A)
				r(-6,-23,2,15,T)
				for j in 3:stack(4+8*j,-8,j+2)
		"lesson":
			top(27)
			folio(-10,-21,10)
			binding(5,-23,17,1)
			binding(7,-28,16,0)
			ln(2,-23,3,-32,H,2)
			rim(-16,-15,32,6,W,B)
			r(-12,-13,19,2,"b99571")
		"projector":
			top(48)
			ln(-19,-58,-8,-34,K,2);ln(15,-56,8,-32,K,2)
			rim(-25,-50,47,27,T,S)
			rim(-23,-47,25,20,D,F)
			for j in 6:r(-20+j*3,-43,1,12,K);r(-19+j*3,-43,1,12,F)
			rim(5,-47,12,19,"554039",H)
			coin(11,-41,4,F,P);r(8,-34,6,2,"fca544")
			rim(18,-46,17,14,D,F)
			for x in [21,25,29]:r(x,-45,2,12,F)
			rim(31,-48,6,18,T,S)
			r(35,-46,2,14,"fff5b2")
			shine(37,-39,14+phase%2)
			for j in [-2,-1,0,1,2]:
				r(37,-40+j*2,10-abs(j)*3,1,"ffe19830")
			reel2(-15,-59);reel2(12,-59)
			rim(-24,-27,46,5,T,F)
		"mix":
			top(48)
			rim(-36,-44,74,24,T,S)
			for side in [-1,1]:
				rim(-14 if side<0 else 3,-53,16,10,D,F)
			for i in 2:
				for j in 3+posmod(phase*3+i*5,8):r(-12+i*17+j,-49,1,3,M if j<7 else H)
			for j in 10:
				var x=-32+j*7
				for u in 2:rim(x,-41+u*5,4,4,[C,B,F,R][(j+u)%4],S)
				r(x+1,-30,2,8,K)
				rim(x-1,-31+(j*3)%6,6,4,"bec4b6" if j!=9 else R,P)
			ln(-42,-26,-42,-44,K,3)
			ln(-42,-43,-28,-54,K,3)
			ln(-41,-43,-27,-54,S)
			ln(-32,-57,-23,-51,K,6)
			ln(-31,-56,-23,-51,F,3)
			rim(-23,-53,8,8,D,F)
			for i in 3:dot(-21+i*2,-50,S)
		"press":
			top(49)
			rim(-31,-65,62,29,T,S)
			rim(-24,-62,48,23,"dfd3b7",P)
			for i in 4:r(-20,-58+i*3,32+i%3*3,1,F)
			rim(-40,-48,80,25,F,S)
			rim(-37,-45,55,13,D,T)
			rim(-34,-43,49,7,"7b7a72",S)
			for x in [-31,9]:r(x,-42,3,6,W)
			rim(20,-45,16,10,K,T);r(23,-42,10,4,M)
			r(-32,-33,56,5,K)
			var dy=phase%6
			r(-23,-32,41,8+dy,"efe6cd")
			r(-20,-31,10,6,F)
			for i in range(3+floori(dy*.33)):r(-7,-31+i*2,21,1,T)
		"locker":
			shadefoot(48)
			rim(-48,-61,96,60,D,S)
			for j in 4:
				var x=-47+23*j
				var tone=Color(col).lightened(j*.035)
				rim(x,-59,24,55,tone,Color(col).lightened(.32))
				for y in [-54,-51,-48,-13,-10]:
					r(x+6,y,12,1,D);r(x+6,y+1,12,1,"ecfac74a")
				rim(x+5,-43,14,7,"e2d8af",P)
				r(x+8,-40,5+j,1,W)
				rim(x+16,-32,5,11,D,S)
				r(x+17,-30,1,5,P)
				if j%2==1:
					rim(x+14,-27,7,8,B,H);dot(x+17,-23,W)
				else:r(x+4,-22,2,2,"edbb7650")
				dot(x+3,-9,F)
			r(-46,-4,92,2,T)
		"keybox":
			cab(44,47)
			for j in 12:
				var x=-32+j%6*13
				var y=-36+floori(j/6.)*16
				r(x-5,y-3,11,13,W)
				r(x-4,y-2,9,3,"ead4a5")
				r(x-2,y-1,2+j%4,1,A)
				dot(x,y+2,S)
				if j in [1,5,9]:continue
				coin(x,y+4,2,"c68840");r(x,y+6,1,5,H);r(x,y+9,3,1,E)
				r(x-4,y+5,3,3,R if j%2 else C)
		"deskbell":
			shadefoot(13)
			rim(-12,-5,24,6,W,B)
			rim(-2,-16,4,6,W,E)
			rim(-4,-16,8,4,B,E)
			for i in 8:
				var w=roundi(sqrt(81-pow(9-i,2)))
				r(-w-1,-12+i,2*w+3,1,W)
				r(-w,-12+i,2*w+1,1,"c7863b")
				r(-floori(w*.58),-12+i,mini(w,3),1,E)
			r(-10,-6,20,1,H)
		"trophy":
			cab(50,59)
			r(-44,-52,88,43,"243946")
			for j in 5:
				var x=-34+j*17
				var h=[15,21,29,22,17][j]
				var y=-13-h
				var tone=F if j%2 else "c47a35"
				var bright=S if j%2 else E
				rim(x-7,-16,15,8,W,H)
				r(x-4,-13,8,3,bright)
				rim(x-2,y+6,5,h-7,tone,bright)
				for k in [-1,1]:
					el(x+k*5,y+4,3,4,tone);el(x+k*5,y+4,2,3,T)
				for a in 10:
					var u=6-floori(a*.4)
					r(x-u,y+a,2*u+1,1,tone);r(x-u+1,y+a,2,1,bright)
				r(x-7,y,15,2,bright)
			for u in [-30,9]:ln(u,-14,u+14,-49,"ddf7f51e",4)
		"garden":
			shadefoot(77)
			board(-75,-22,150,21)
			for x in range(-68,71,15):r(x,-20,2,17,W);r(x+2,-20,1,16,B)
			for x in [-70,68]:rim(x,-21,5,21,T,S);dot(x+2,-16,P)
			board(-78,-25,156,7)
			r(-72,-26,144,4,W)
			for j in 15:
				var x=-65+j*9
				var y=-34-(7*j)%18
				ln(x,-22,x-1,y,"50713a",2)
				for h in 5:
					var u=x+(1 if h%2 else -1)*(3+(h+j)%4)
					var v=-24-roundi(((-25-y)/5.)*h)+j%3
					el(u,v,5,3,"213c33")
					el(u-1,v-1,4,2,["346247","4b7e43","638f46"][posmod(j+h,3)])
					ln(u-3,v-2,u+2,v,"96b655")
				if j%3==0 or col=="flowers":flower(x,y-1,j);flower(x+4,y+2,j+1)
		_:shop(what,col)

func satchel(x,y,i):
	var c=PALETTE[i%7]
	rim(x-4,y-17,8,7,A,H)
	r(x-2,y-15,4,4,D)
	rim(x-7,y-13,15,14,c,Color(c).lightened(.25))
	rim(x-6,y-12,13,7,Color(c).lightened(.1),Color(c).lightened(.4))
	r(x-1,y-8,3,4,H);dot(x,y-7,E)
func dial(x,y):
	coin(x,y,14,T,P)
	el(x,y,11,11,"ebd296")
	el(x,y,9,9,"f6e6bb")
	for j in range(-6,7):
		var a=j*PI/8.
		ln(x+roundi(sin(a)*8),y-roundi(cos(a)*8),x+roundi(sin(a)*10),y-roundi(cos(a)*10),A if j<4 else R)
	r(x-4,y+5,9,2,T)
	ln(x,y,x+[-3,-1,1,2,2,1,0,-2][phase],y-8,R,2)
	coin(x,y,2,W)
func plush(x,y):
	for u in [-5,5]:
		coin(x+u,y-16,3,A);el(x+u,y-5,2,4,B)
	el(x,y-6,5,6,B);el(x,y-4,3,3,H)
	coin(x,y-13,6,B,H)
	for u in [-2,2]:dot(x+u,y-14,K)
	el(x,y-11,3,2,H);dot(x,y-12,K)
func shop(what,col):
	match what:
		"monitor":
			shadefoot(14)
			for x in [-8,8]:coin(x,0,2,T)
			rim(-10,-7,21,6,F,S)
			rim(-4,-18,9,14,F,S)
			rim(-11,-24,23,12,"98afad",P)
			r(-8,-21,16,5,T);r(-4,-20,8,1,M)
			for y in [-28,-24,-20,-16]:el(11,y,2,3,T)
			rim(-14,-45,29,23,F,P)
			rim(-12,-43,25,16,"102739",T)
			for j in 21:
				var t=posmod(j-phase*3,21)
				var dy=[0,0,-1,0,0,1,-3,-5,2,0,0,0,-1,-1,0,0,0,0,0,0,0][t]
				r(j-10,-34+min(0,dy),1,abs(dy)+1,M)
				if j%4==0:dot(j-10,-30,F)
			for x in [-9,-6,-3,0]:r(x,-25,2,1,S)
			r(7,-26,3,2,H if phase<5 else M)
		"screen":
			shadefoot(23)
			for x in [-21,19]:
				rim(x,-50,4,49,F,P)
				rim(x-3,-4,10,4,F,P)
				for d in [-2,4]:coin(x+d,0,2,T)
			rim(-23,-54,47,5,F,P)
			for j in 7:
				var x=-18+j*5
				rim(x+1,-54,4,8,T,S)
				var h=37+[0,2,3,2,1,3,1][j]
				r(x,-48,6,h,"366867");r(x+1,-48,4,h-1,"659c8f");r(x+1,-47,2,h-3,"94c8af")
				r(x,-41,5,2,"c6dfc6");r(x,-15,5,1,"32645e")
		"showcase":
			shadefoot(56)
			board(-57,-30,114,30)
			rim(-54,-27,108,22,"263541",F)
			for j in 6:
				var x=-44+17*j
				if col=="bag":satchel(x,-8,j)
				elif col=="rx":jar(x,-8,j)
				elif j%3==0:tumbler(x,-8,18,j)
				elif j%3==1:
					for v in 3:binding(x-6,-9-v*5,14,v+1)
				else:
					rim(x-6,-23,13,16,R,H);r(x-5,-20,11,2,E)
					el(x,-15,4,3,"e49142");dot(x,-15,E)
			for x in [-49,-9,30]:
				ln(x,-8,x+9,-25,"bfdac73f",3)
			for x in [-20,15]:rim(x,-28,4,22,T,S)
			board(-59,-35,118,8)
			rim(18,-40,31,10,F,S)
			rim(24,-50,20,11,D,F);r(27,-47,13,5,"21484d")
			for u in [29,32,35,38]:r(u,-46,2,3,M)
			for x in range(22,44,4):r(x,-37,3,2,D)
			if col=="rx":
				rim(-48,-53,22,22,L,M)
				r(-39,-49,5,14,P);r(-44,-45,15,5,P)
			elif col=="bag":satchel(-32,-32,2)
			else:
				tumbler(-42,-32,15,0);tumbler(-32,-32,17,1)
				rim(-17,-38,23,7,A,H)
				for i in 3:el(-13+i*7,-38,4,3,"de8b43");r(-15+i*7,-40,4,1,E)
		"timbang":
			shadefoot(42)
			for x in [-38,32]:leg(x,-15,15)
			board(-39,-15,78,9)
			board(-43,-21,86,9)
			rim(-22,-25,45,8,L,S)
			for i in 15:r(-16+floori(i*.5),-25-i,33-floori(i*.5)*2,1,L)
			rim(-5,-60,11,13,T,S)
			dial(0,-38)
			for j in 7:
				var d=25-j*2
				r(-d,-63+j,d*2+1,1,[K,S,P,F,F,T,K][j])
			el(0,-63,25,3,T)
			el(0,-64,24,2,S)
			el(0,-64,21,1,F)
			r(-16,-64,13,1,P)
		"laruan":
			shadefoot(40)
			board(-39,-24,78,23)
			for x in [-36,30]:leg(x,-19,19)
			board(-42,-27,84,8)
			plush(-29,-25)
			coin(22,-37,13,R)
			for u in [-1,1]:
				for j in range(-9,10):
					dot(22+u*(4+floori(j*j/15.)),-37+j,K)
			r(22,-49,1,25,W);r(10,-37,25,1,W)
			r(17,-46,4,1,H)
			rim(-15,-38,13,11,C,M);r(-12,-36,8,4,S)
			rim(-17,-33,25,8,R,H)
			for u in [-12,2]:coin(u,-26,3,F)
			rim(-13,-17,26,12,B,H);r(-5,-14,10,3,E)
		"pasada":
			shadefoot(59)
			board(-57,-60,114,60)
			for u in range(-54,54,8):r(u,-52,1,48,W);r(u+1,-52,1,48,B)
			rim(-52,-53,68,35,T,B)
			for i in range(-49,13,10):
				rim(i,-51,10,15,"6e9994",S)
				ln(i+2,-43,i+6,-48,"ccd6b580")
			r(-50,-36,64,15,"1e202e")
			rim(-41,-32,17,11,F,P)
			r(-39,-30,13,4,K);r(-38,-29,8,2,M)
			for i in 3:r(-14+i,-24-i*2,21,3,P)
			board(-57,-23,76,7)
			rim(20,-51,33,45,"dac28a",E)
			r(22,-47,29,7,L)
			for i in 5:
				var y=-37+i*6
				r(24,y,12+i%3*2,2,A);r(44,y,6,2,W);r(23,y+3,28,1,"ad814f")
			for j in 12:
				var d=57+floori(j*.5)
				r(-d,-70+j,d*2+1,1,col)
				for x in range(-54,55,9):
					r(x+roundi(x*j*.008),-70+j,2,1,"121d2877")
					dot(x+roundi(x*j*.008)-1,-70+j,S)
			rim(-63,-59,126,6,T,S)
			rim(-42,-79,84,18,L,H)
			words("BILIHAN NG TIKET",-40,-66,80,8,P)
			for x in [-52,52]:
				rim(x-4,-56,9,9,A,H);r(x-2,-54,5,6,E);shine(x,-51,13)
		_:street2(what,col)

func street2(what,col):
	match what:
		"rail":
			shadefoot(49)
			for x in [-46,0,46]:leg(x-3,-25,25)
			for j in range(-46,47):
				var y=-20+roundi(5*sin(PI*posmod(j,46)/46.))
				r(j,y,1,4,W);r(j,y+1,1,2,H if j%4 else B)
			board(-49,-10,98,6)
			for x in [-46,0,46]:
				for y in [-22,-20,-18]:r(x-4,y,8,1,H)
				dot(x,-7,E)
		"parola":
			shadefoot(12)
			rim(-4,-46,9,44,T,F)
			r(-2,-42,1,34,H)
			for j in 3:rim(-5-j*2,-11+j*3,11+j*4,5,D,F)
			rim(-7,-58,15,18,W,H)
			r(-5,-56,11,13,"d38b48");r(-3,-55,6,12,E)
			r(-3,-53,2,9,"fff8d7")
			r(3,-56,1,13,A)
			rim(-9,-43,19,5,D,H)
			for i in 7:
				r(-2-i,-65+i,5+2*i,1,D)
				r(-1-i,-65+i,1+i,1,"677071")
			rim(-11,-59,23,4,T,H);coin(0,-66,2,B)
			shine(0,-49,19+[0,2,3,1,1,2,0,1][phase])
		"banka":
			shadefoot(52)
			board(-47,-28,95,5)
			for x in [-34,27]:
				rim(x,-42,4,24,A,E)
				ln(x+1,-36,x+11,-23,H)
			for j in 7:
				var x=33+j
				r(-x,-46+j,2*x,1,col)
				for u in range(-3,4):r(u*(10+floori(j*.34)),-46+j,3,1,"ffd99c9c")
			rim(-40,-40,80,4,B,E)
			for i in 15:
				var a=55-i
				r(-a,-23+i,a*2,1,[K,P,S,T,C,C,L,L,S,H,R,"83382d",A,W,K][i])
			for u in [-36,27]:
				ln(u,-22,u-8,-5,K,5);ln(u+1,-22,u-7,-5,"cc9457",3);ln(u+1,-22,u-7,-5,E)
			rim(-51,-6,96,6,B,H)
			for u in [-42,-40,19,21]:r(u,-6,1,5,W)
			coin(-18,-22,7,"d15033");el(-18,-22,3,3,T)
			for x in [-25,-14]:r(x,-23,4,2,P)
			r(-20,-29,3,4,P);r(-20,-18,3,3,P)
			for u in range(-7,12,4):r(u,-19,2,3,P)
		"valve":
			shadefoot(14)
			rim(-9,-56,19,57,A,H)
			r(-7,-53,4,52,F);r(-6,-52,2,51,S);r(-3,-53,6,52,"897569")
			for y in [-53,-10]:
				rim(-13,y,27,9,T,F)
				for x in [-10,-3,6]:rim(x,y+2,5,5,F,S)
			for i in 10:dot(-2+i%6,-44+i*4,R)
			for j in 5:el(0,-27,18-j,18-j,[K,"e9a157",R,"85312c",D][j])
			for j in 6:
				var a=j*TAU/6.
				ln(-1,-28,roundi(14*cos(a))-1,-28+roundi(14*sin(a)),R,3)
				ln(0,-28,roundi(14*cos(a)),-28+roundi(14*sin(a)),H)
			coin(0,-27,6,A);coin(0,-27,3,F,S)
		"banderitas":
			for i in range(-128,129):
				var y=-22-roundi(i*i/1040.)
				dot(i,y,K);dot(i,y+1,B)
				if i%16:continue
				var tone=PALETTE[posmod(floori(i/16.),7)]
				for j in 13:
					var off=roundi(sin(phase*.7854+i+j*.1)*j*.3)
					var a=6-floori(j*.5)
					r(i-a+off,y+j+2,2*a+1,1,tone)
					r(i-a+off,y+j+2,1,1,Color(tone).lightened(.23))
					dot(i+a+off,y+j+2,Color(tone).darkened(.27))
		"bumper":
			el(0,-1,69,3,"201e2c75")
			rim(-70,-12,140,13,"434451","8b938b")
			for x in range(-64,63,16):
				for i in 8:r(x-i,-10+i,8,1,H if i<2 else "c89339")
			for x in [-60,-18,18,55]:coin(x,-7,2,T,S)
			for i in 34:dot(-62+posmod(i*17,119),-9+i%6,"3b2b3b75")
		"cell":
			shadefoot(82)
			rim(-82,-68,164,68,D,F)
			for i in 7:
				var y=-64+i*8
				r(-79,y,158,7,"36434d")
				for x in range(-79+10*(i%2),76,20):r(x,y,1,7,D)
			for x in [-63,34]:
				rim(x,-59,28,19,"172532",T)
				for j in range(3,28,5):
					r(x+j,-56,2,13,F);ln(x+j,-43,x+j-9,-31,"97c6da20",2)
			for x in [-71,11]:
				for u in [x+2,x+54]:rim(u,-21,5,17,T,F)
				rim(x,-26,60,11,"78868b",S)
				rim(x+3,-31,16,9,"bcbb9e",P)
				rim(x+28,-26,21,13,L,C)
				r(x+30,-24,16,1,S)
			for x in range(-81,82,10):rim(x,-67,5,66,T,F)
			for y in [-68,-36,-7]:
				rim(-82,y,164,7,D,F)
				for u in range(-79,82,20):dot(u,y+3,S)
			rim(-5,-41,16,17,B,H);coin(2,-34,3,W);r(1,-34,3,7,K)
		"kabaong":
			shadefoot(61)
			for x in [-49,43]:leg(x,-14,14)
			board(-59,-10,118,7)
			board(-55,-30,110,22)
			for u in [-51,-16,19]:boxpull(u,-26,32,15)
			board(-61,-35,122,8)
			board(-54,-40,108,7,"9f5930")
			for i in 19:
				var u=-27+i*3
				var y=-41-(i*5)%6
				el(u,y,5,3,"355643")
				if i%2:flower(u,y-2,3 if i%3 else 0)
			for x in [-46,46]:
				rim(x-2,-51,5,11,"dfc387",P)
				el(x,-53,2,3,"f49c3a")
				r(x,-54,1,4,P);shine(x,-52,13+phase%3)
		"wreath":
			shadefoot(22)
			for u in [-1,1]:
				ln(0,-49,u*17,-2,W,4)
				ln(1,-49,u*17+1,-2,H)
			for i in 33:
				var a=TAU*i/33.
				var x=roundi(cos(a)*17)
				var y=-42+roundi(sin(a)*19)
				el(x,y,5,6,"244534");el(x,y-1,4,4,"538045")
				if i%2:flower(x,y-1,3 if i%3 else 0)
			for i in range(-18,19):
				var y=-46-roundi(sin(.13*i)*3)
				r(i,y,1,8,A);r(i,y+1,1,6,P)
				if i%5:dot(i,y+3,B)
			for i in [-1,1]:
				ln(-2,-24,i*8-2,-10,R,5);ln(-2,-24,i*8-2,-10,H)
		"archive","shelf":
			var files=what=="archive"
			var w=26 if files else 22
			var variant=posmod(floori(position.x/54.),3)
			var h=64 if files else 53
			cab(w,h)
			for j in 3:
				var y=-h+6+(j+1)*(18 if files else 14)
				var order=(j+variant)%3
				if files:
					if order==1:
						for a in 2:
							rim(-20+a*20,y-16,20,14,B,H)
							r(-19+a*20,y-13,18,2,W);r(-16+a*20,y-9,11,4,P);r(-14+a*20,y-8,6,1,A)
					else:
						for u in 5 if order!=2 else 2:
							var x=-20+u*8
							rim(x,y-17,8,16,PALETTE[(j+u+variant*2+1)%7],S)
							r(x+2,y-14,5,5,P);r(x+3,y-12,3,1,A);r(x+3,y-6,3,2,D)
						if order==2:
							for z in 3:rim(-2,y-6-z*5,21,5,T,S)
				else:
					for i in 6 if order!=1 else 3:
						var v=-16+i*5
						var hh=10+posmod(7*i+order,4)
						r(v,y-hh,4,hh-1,PALETTE[(j*2+i+variant)%7]);r(v,y-hh,1,hh-1,"f7bd703f")
						r(v,y-hh+2,4,1,H);dot(v+2,y-4,E)
					if order==1:
						binding(1,y-3,16,2);binding(0,y-8,16,4)
				board(-w+1,y-3,2*w-2,4)
		"desk":
			var game=col=="game"
			var w=40 if game else 53
			top(w)
			board(-w+4,-24,2*w-8,21,"824831")
			for u in [-w+6,w-25]:
				boxpull(u,-23,20,10);boxpull(u,-13,20,9)
			rim(-w+26,-22,w*2-52,16,W,B)
			rim(-w-1,-35,2*w+2,10,B,H)
			rim(-6,-40,12,9,T,S)
			rim(-20,-64,40,28,D,F)
			r(-17,-60,34,19,"273550")
			dot(15,-39,M)
			if game:
				for j in 7:r(-17+j*5,-51-j%3*2,5,11+j%3*2,T)
				r(-17,-44,34,4,C)
				r(-12+phase*2,-48-roundi(5*sin(phase*PI/7.)),4,5,H)
				r(-15,-58,12,2,R);r(10,-58,5,2,M)
				rim(-35,-55,10,23,D,C)
				coin(-30,-48,4,C);coin(-30,-39,4,"866392")
				rim(28,-53,4,21,T,S)
				rim(23,-54,14,10,D,S);r(25,-51,10,9,T)
				for u in [22,34]:rim(u,-49,5,9,K,C)
				r(24,-34,13,2,D)
			else:
				r(-15,-59,30,2,M)
				for j in 4:r(-14,-55+j*3,13-j*2,1,S)
				for i in 4:r(2+i*3,-48-i,2,5+i,M if i!=1 else H)
				for i in 3:binding(28+i,-32-i*5,17,i)
				for i in 3:ln(-39+i*3,-38,-41+i*4,-51,PALETTE[i+1],2)
				rim(-42,-41,13,10,T,S)
				rim(-33,-36,15,9,"dbc59b",P);r(-31,-33,11,1,A);r(-31,-31,7,1,A)
			rim(-15,-34,30,8,D,F)
			for j in 2:
				for i in 9:r(-13+i*3,-32+j*2,2,1,M if game else S)
			el(20,-30,3,4,K);el(20,-31,2,3,F);dot(20,-32,P)

func pocket(id):
	match id:
		"bag":
			rim(-8,-16,16,9,A,H);r(-5,-13,10,4,D)
			rim(-15,-10,31,25,A,H)
			rim(-13,-9,27,22,B,H)
			for x in [-11,2]:rim(x,3,10,9,"b47140",H)
			rim(-15,-11,31,13,"b56938",H)
			r(-13,-9,27,3,"d58b46")
			for j in range(-12,14,2):dot(j,-3,H)
			for x in [-9,6]:
				rim(x,-10,4,18,A,B)
				rim(x-1,-1,6,6,H,E);r(x+1,1,2,2,A)
		"map":
			for i in range(-16,17):
				var dy=roundi(3*sin(i*PI/11.))
				r(i,-12+dy,1,26,K)
				r(i,-11+dy,1,24,"e9bd83" if abs(i)<6 else "f6dd9e")
				r(i,-9+dy,1,5+abs(i)%3,"92a25d")
				r(i,roundi(sin(i*.37)*2)+6,1,3,"548f9a")
			for x in [-6,6]:r(x,-11,1,22,"86513355")
			for j in 7:r(-13+j*3,2+roundi(sin(j)*2),2,2,A)
			coin(9,-5,4,R);r(8,-4,3,5,R);r(8,-6,2,2,P)
		"notes":
			rim(-12,-15,25,30,A,H)
			rim(-11,3,23,10,"d9b184",P)
			r(-8,11,17,1,"a16e52")
			rim(-12,-15,24,25,L,C)
			r(-9,-14,2,22,D)
			rim(-5,-11,14,10,"ebd7a8",E)
			r(-3,-8,10,1,W);r(-3,-6,6,1,W)
			for u in range(-12,6,5):r(-13,u,4,2,H)
			r(3,5,4,11,R);r(4,5,1,9,H)
		"lens":
			rim(-7,-12,11,6,T,S);r(-4,-10,5,2,M)
			rim(8,-11,6,6,B,H)
			rim(-15,-8,31,20,D,F);r(-14,-6,28,6,"889da1")
			rim(-13,-6,8,5,S,P);r(-12,-5,6,2,P)
			r(-13,2,5,7,T)
			for i in 4:r(-12,2+i*2,4,1,D)
			coin(2,2,9,F,S);coin(2,2,7,L,M);coin(2,2,5,"1a263d",C)
			r(-1,-1,3,2,P);dot(4,4,M);dot(12,-4,R)
		"recorder":
			rim(-8,-16,5,8,F,P);rim(2,-14,6,8,B,E)
			rim(-11,-12,23,27,T,S)
			rim(-9,-10,19,10,"143140",F)
			for x in range(-6,8,2):r(x,-3-(x+phase*3+8)%5,1,1+(x+phase*3+8)%5,M)
			for y in range(2,11,2):r(-8,y,9,1,K)
			coin(6,5,3,R if phase>1 else W)
			r(3,10,5,2,S)
		"tape":
			rim(-16,-11,33,23,D,S)
			rim(-14,-9,29,15,"d4b389",P)
			r(-13,-7,27,2,R);r(-10,-4,21,1,A)
			rim(-12,-3,25,8,T,F)
			for x in [-7,7]:coin(x,1,3,S);dot(x,1,K)
			r(-2,0,5,2,B)
			rim(-11,6,23,5,F,S)
			for x in [-7,7]:dot(x,8,D)
		"torch":
			rim(-5,-6,11,21,T,F)
			for j in range(0,13,3):r(-4,j,9,1,K);r(-3,j+1,7,1,F)
			rim(-2,1,5,7,B,H)
			for i in 6:r(-9+floori(i*.6),-9+i,19-2*floori(i*.6),1,D)
			el(0,-9,10,6,K);el(0,-10,9,5,F);el(0,-10,7,4,H);el(0,-11,6,3,E);el(-1,-12,3,2,P)
			rim(-6,-5,13,4,T,S)
		"phone":
			rim(-10,-16,21,33,T,S)
			rim(-9,-15,19,30,D,F)
			r(-7,-11,15,22,"1b5057")
			r(-3,-13,6,1,S);dot(5,-13,M)
			rim(-6,-9,13,9,C,M)
			r(-4,-6,9,1,P);r(-4,-4,5,1,P);dot(-4,0,M)
			if phase>1:
				rim(-4,1,12,7,"e6c78e",P);r(-2,4,7,1,A)
			r(-2,12,5,1,S)
			if phase in [1,2,5,6]:
				for x in [-1,1]:r(12*x,-5,1,9,H);r(15*x,-3,1,5,M)
		"cell":
			rim(-4,-16,9,7,F,P)
			rim(-9,-12,19,28,L,M)
			rim(-9,-12,19,10,B,H)
			r(-6,-10,3,6,E);r(-6,-1,2,13,C)
			r(-7,13,15,1,S)
			ln(2,0,-2,6,E,2);r(-2,6,6,2,H);ln(2,7,-1,11,E,2)
		"key":
			rim(-6,-2,22,6,"c68637",E)
			for u in [6,11]:rim(u,1,5,7,B,E)
			r(0,-1,15,2,H)
			rim(-2,-4,5,10,B,H)
			coin(-8,0,8,B)
			coin(-8,0,6,"d18e45")
			el(-9,0,3,3,K)
			el(-9,0,2,2,T)
			dot(-13,-2,E)
		"ticket_stub":
			rim(-12,-7,25,15,"e4b97c",P)
			r(-10,-5,6,11,R);r(-9,-4,4,1,E);r(-9,2,4,1,E)
			for j in range(-6,7,3):r(-3,j,1,2,A)
			r(-1,-5,12,2,L)
			for j in range(4):r(j*2,0,1,4-j%2,A)
			el(9,4,1,1,W);dot(9,4,K)
		"fare_change":
			for a in [[-8,-3,B],[7,-2,F],[0,5,B]]:
				coin(a[0],a[1],7,a[2]);coin(a[0],a[1]-1,5,H if a[2]==B else S)
				r(a[0]-1,a[1]-4,2,7,A)
				for u in [-2,0,2]:r(a[0]-3,a[1]+u-1,6,1,A)
		"coffee":
			el(0,9,14,4,K);el(0,8,13,3,S);el(0,8,10,2,P)
			coin(10,1,6,S,P);el(10,1,3,3,K)
			rim(-11,-6,20,16,"b9c3ac",P)
			r(-9,-4,12,11,P);r(-10,4,18,2,C)
			el(-1,-6,10,4,D);el(-1,-6,9,3,P);el(-1,-6,7,2,A)
			r(-6,-7,6,1,H);steam(-4,-10)
		"fish":
			for i in range(-6,7):
				var a=roundi(11*sqrt(1.-pow(i/6.4,2)))
				r(3-a,i,2*a+1,1,K);r(4-a,i,2*a-1,1,S if i>0 else F)
				r(-15,i,7-abs(i),1,C if i<0 else L)
			for i in 5:r(-5+i,-9+i,6,1,T)
			for j in range(-6,6,3):r(j,-2+(j+6)%2,2,1,P);r(j+1,2,2,1,C)
			r(-9,-3,3,7,R);r(-9,-2,1,3,H)
			ln(7,-4,5,0,T);ln(5,0,7,4,T);coin(10,-1,2,H);dot(10,-1,K)
		"books":
			for i in 4:binding(-12+(i*3)%5,11-i*6,23,i+1)
			r(-6,-6,2,6,R);dot(-6,-1,H)
		"flowers":
			for i in range(-10,11):r(i,abs(i)-2,1,15-abs(i),H if i<0 else B)
			for x in range(-9,10,4):ln(x,-6,0,11,L,2);el(x,-5,4,4,"4f8241")
			for i in 6:flower(-9+i%3*8+i/3.*2,-10+floori(i/3.)*7,i+1)
			rim(-6,6,13,5,R,H);ln(0,9,4,15,R,2)
		"salt":
			rim(-6,-14,13,8,"c7e4de",P)
			rim(-5,-10,11,5,A,H)
			for i in range(-11,12):
				var y=-7+roundi(pow(i/5.,2))
				r(i,y,1,14-y,K);r(i,y+1,1,12-y,S if i>4 else P)
			rim(-10,-1,21,11,L,M)
			for x in [-5,0,5]:el(x,5 if x else 3,2,2,P);dot(x,4,S)
		"ward":
			for j in range(-12,13):
				var y=roundi(sqrt(144.-j*j))
				r(j,-y+1,1,2*y+1,W)
			coin(0,0,12,B);coin(0,0,10,H);coin(0,0,8,R)
			r(-1,-6,3,14,E);r(-5,-2,11,3,E)
			coin(0,-13,3,B);dot(0,-13,K)
			ln(-2,-14,-9,-16,A);ln(2,-14,9,-16,A)
