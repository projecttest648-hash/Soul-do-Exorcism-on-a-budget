extends "res://scripts/hardware_shop.gd"
const Leaf=preload("res://scripts/tubig.gd")
const Walk=preload("res://scripts/human_walk.gd")
const DARK="30232c"
const WOOD="7d432d"
const MID="ae6035"
const SUN="efb868"
const PALE="ffdf99"
const INK="272032"
const AQUA="55afa0"
const GOLD="ffcb65"
const GREEN="1b514e"
var phase=0
var night=false
var seat
var seat_hi

func strip(x,y,w,c,lit,shade):
	b(x,y,w,5,DARK);b(x+1,y+1,w-2,3,c);b(x+1,y+1,w-2,1,lit);b(x+2,y+3,w-3,1,shade)

func plank(x,y,w,h):
	trim(x,y,w,h,WOOD,"d78945","542e29")
	for j in range(2,h-2,2):
		for i in range(0,w-6,16):
			var p=rng.randi_range(0,7)+i+2
			if p>=w-3:continue
			b(x+p,j+y,min(rng.randi_range(3,14),w-p-2),1,["d28a4840","381c2444","4b293038"][j%3])

func top(x,y,w,h=10):
	plank(x,y,w,h)
	b(x+1,y+1,w-2,h-4,"c37c46")
	b(x+2,y+1,w-3,1,"f4bd73")
	for n in range(1,w-15,12):
		b(x+n+3,y+rng.randi_range(2,h-4),rng.randi_range(2,10),1,["8a4f3955","f0ba694f"][n%5%2])
	b(x+1,y+h-4,w-2,1,"ffc378");b(x+2,y+h-3,w-4,1,"975331")

func contact(x,y,w,d=10):
	for i in range(d+3,0,-2):
		b(x-floori(i*.45)+floori(i*.8),y-d-i*.18,w+i,d+i*.50,"20172c0b")
	b(x+2,y-5,w-2,7,"24172751");b(x+1,y-2,w-1,3,"231a2a70")

func linep(x,y,u,v,c):
	var a=maxi(1,maxi(abs(x-u),abs(y-v)))
	for j in a+1:b(roundi(lerpf(x,u,float(j)/a)),roundi(lerpf(y,v,float(j)/a)),1,1,c)

func bloom(x,y,rx,ry,c,amount):
	for j in range(9,0,-1):
		var col=Color(c)
		col.a=amount*.16
		oval(x,y,maxi(1,roundi(rx*j*.111)),maxi(1,roundi(ry*j*.111)),col)

func speck(x,y,w,h,n,palette):
	for i in n:b(x+rng.randi_range(0,w-2),y+rng.randi_range(0,h-1),rng.randi_range(1,2),1,palette[rng.randi_range(0,palette.size()-1)])

func pane(x,y,w):
	plank(x,y,w,48)
	frame(x+3,y+3,w-6,41,"233b3b")
	for j in 3:
		for i in 6:
			var a=x+5+i*10
			var c=y+5+j*12
			b(a,c,9,11,(["305169","1c354c","204258","193249"] if night else ["dcecc5","add4b5","8bbda9","76aba0"])[rng.randi_range(j,3)])
			b(a+1,c+1,7,1,"fce6a269");b(a+1,c+2,1,7,"faf0bb48")
			b(a,c+10,8,1,"325c5b96")
	b(x+33,y+2,4,41,WOOD);b(x+34,y+2,1,41,SUN)
	strip(x-3,y+44,w+6,MID,PALE,WOOD)

func rhomb(x,y,r,c):
	for k in range(-r,r+1):b(x-r+abs(k),y+k,2*(r-abs(k))+1,1,c)

func notice(x,y,w,h,n):
	b(x+1,y+1,w,h,"28152780")
	b(x,y,w,h,["fff0cb","fce3af","cbe4dd","fbd5b2"][n%4])
	b(x,y,w,1,"fff2ca")
	b(x+1,y+h-1,w-1,1,"c29a72")
	for j in range(3,h-1,3):
		b(x+2,y+j,w-rng.randi_range(4,7),1,"845849" if j==3 else "7d7673ad")
	if n==2:
		b(x+1,y+2,5,6,"35606a");b(x+2,y+3,3,3,"efbd83")
		b(x+1,y+6,5,2,"587089")
	var q=x+floori(w*.5)
	b(q-1,y-1,3,3,"5f3432")
	b(q-1,y-1,2,2,["c84234","2a6466","c84234","35528c"][n%4])
	b(q-1,y-1,1,1,"ffefb7")

func drawer(x,y,w,h):
	trim(x,y,w,h,"694030","d79959","412530")
	b(x+3,y+2,w-6,h-4,"8e5132")
	var a=x+floori(w/2.)-6
	frame(a,y+3,12,5,"be8650")
	b(a+2,y+4,8,2,"f9dfa0");b(a+3,y+5,4,1,"a37550")
	b(a+2,y+9,8,2,"45242b");b(a+3,y+8,6,1,"ffca6a")

func binders(x,y,count):
	for k in count:
		var d=rng.randi_range(11,16)
		var color=rng.randi_range(0,5)
		var a=x+k*7
		frame(a,y-d,7,d,["a23f32","286065","336c63","c68736","47587e","aa6937"][color])
		b(a+1,y-d+1,1,d-3,"fffcd943")
		b(a+1,y-d+3,5,4,"e8d5a6");b(a+2,y-d+4,3,1,"9f7963")
		b(a+3,y-4,1,2,"292036")

func papers(x,y,w,num):
	for j in num:
		var a=x+rng.randi_range(-1,1)
		var t=y-j*3
		b(a,t-3,w,4,DARK)
		b(a+1,t-2,w-2,2,["c58f54","579792","b35e41","e6b75a"][j%4])
		b(a+4,t-2,w-6,1,"fff1c1")

func printer():
	trim(525,97,33,15,"456270","9eb6b6","233343")
	var f=mini(6,floori(phase/2.))
	var y=90+(f if phase<14 else 0)
	frame(531,y,21,14,"f3e9cd","37424a")
	b(533,y+2,11,1,"648991");b(533,y+4,15,1,"a9aca3")
	trim(523,103,37,13,"a6b6b0","ebe2be","5e777e")
	frame(527,106,23,7,"213b47")
	b(553,106,4,2,"83f1bb" if phase%6<4 else GREEN)
	b(553,110,3,1,N)
	trim(525,113,28,5,"52677a","a8b8b4",N)
	if phase>=5 and phase<=18:
		var u=mini(8,phase-4)
		b(529,110,19,u,"eee4ca")
		b(531,110,9,1,"718b8b")
		if u>=4:b(531,112,15,1,"b4987b")

func stamp(x,y):
	oval(x,y,5,2,"4929359a")
	frame(x-4,y-4,9,5,"9c4233");b(x-3,y-3,7,1,"ffb073")
	b(x-1,y-7,3,4,DARK)
	oval(x,y-8,3,3,I);oval(x,y-8,2,2,"b44532");b(x-1,y-9,2,1,"f9864d")

func penjar(x,y):
	oval(x,y,7,2,"26162770")
	for i in 3:
		var ex=x-6+i*6
		var ey=y-15-i%2*3
		linep(x+i-1,y-4,ex,ey,I);linep(x+i,y-4,ex+1,ey,["e6ae54","73a1a9","c45b46"][i])
		b(ex,ey,2,1,PALE)
	trim(x-5,y-9,11,9,"245355","80b0a4","15343b")
	b(x-4,y-7,9,1,SUN);b(x-4,y-3,9,1,"b78d51")

func lamp(x,y):
	oval(x+1,y,10,2,"33192e65")
	oval(x,y-1,8,2,DARK);oval(x,y-2,7,1,"be8948")
	trim(x-2,y-19,5,17,"ad824a","feda88","82502e")
	b(x-10,y-22,21,5,DARK)
	oval(x,y-22,10,5,I);oval(x,y-22,9,4,"25816b")
	b(x-8,y-24,17,3,"419e76");b(x-5,y-25,10,1,"8dc29a");b(x-7,y-24,3,1,"b1cc8f")
	b(x-10,y-20,21,3,I);b(x-9,y-19,19,1,"e6a855")
	b(x-7,y-17,15,1,"fff3aa");var cord=roundi(1.2*sin(phase*TAU/12.)) if x==283 else 0
	linep(x+8,y-16,x+8+cord,y-10,"664138")
	b(x+8+cord,y-10,2,2,"884721");b(x+8+cord,y-10,1,1,GOLD)
	b(x-6,y-23,10,1,"75b790")
	bloom(x,y-16,16,10,"ffc362",.26 if night else .055)

func book(x,y):
	b(x+1,y+2,32,14,"4222316f")
	frame(x-1,y-1,33,15,"884031")
	for i in [0,15]:
		b(x+i,y,15,12,"c6ad83")
		b(x+i+1,y-1,13,12,"ffedbe")
		b(x+i+2,y,12,1,"fff5db")
		b(x+i+2,y+1,6,1,"a3573e")
		for j in [4,6,8]:
			b(x+i+2,y+j,11,1,"9b8674")
			b(x+i+5,y+j,2,1,"604953")
	b(x+14,y,1,12,"86573a")
	b(x+16,y+7,2,7,"b42b31")

func seal(x,y):
	oval(x+1,y+2,15,15,"48232b76")
	for v in [[15,"302532"],[14,"a16436"],[13,"ffe294"],[12,"1b4045"],[9,"db8841"],[8,"204d4c"]]:
		oval(x,y,v[0],v[0],v[1])
	for j in 16:
		var d=Vector2.from_angle(j*TAU/16.)*10.75
		b(x+roundi(d.x),y+roundi(d.y),1,1,"ffc870")
	oval(x,y-3,3,3,"f8b642")
	for k in 5:b(x-1-k,y-6+k,3+2*k,1,"ffe797")
	for j in range(-4,6,4):b(x+j-1,y-1,2,5,"ffe09b")
	b(x-6,y+3,13,1,"c99149");b(x-5,y+5,11,1,"85d1bf")

func parquet():
	for j in 22:
		for k in 12:
			var x=106+44*k-22*(j%2)
			var y=124+j*10
			var left=max(106,x)
			var w=min(582,x+44)-left
			if w<3:continue
			b(left,y,w,10,"573431")
			b(left,y,w-1,9,["ab6745","b0724d","a96547","a0664a","b7774c"][rng.randi_range(0,4)])
			b(left,y,w-1,1,"ecad717a")
			for q in 3:
				var a=rng.randi_range(0,w-3)
				b(left+a,y+q*2+2,mini(w-1-a,rng.randi_range(3,16)),1,"55273235")
	for k in 11:b(106,124+k*2,476,2,Color(.15,.07,.14,.3-.027*k))

func panel(x,y,w,h,c):
	b(x+2,y+3,w,h,"22172c66")
	trim(x,y,w,h,WOOD,"f4c276","4c272a")
	frame(x+2,y+2,w-4,h-4,c,"422934")
	frame(x+4,y+4,w-8,h-8,c,"d69950")
	for a in [x+2,x+w-4]:
		for k in [y+2,y+h-4]:dot(a,k)

func display_unit(x,y,mode):
	b(x-12,y-4,24,4,"283140")
	trim(x-3,y-11,7,9,"485664","829992","293039")
	trim(x-17,y-28,35,23,"23333e","889794","161625")
	frame(x-15,y-26,31,18,["163f48","134a4a","154053","334053","274554","1d4147","154968"][mode])
	b(x-13,y-24,27,2,"77b1ae")
	for i in 4:
		if mode in [2,6]:
			var d=3+(i*2+int(phase*.25))%8
			b(x-11+i*6,y-10-d,4,d,"76c9b4" if i!=2 else GOLD)
		else:
			b(x-12,y-20+i*3,2,1,GOLD)
			b(x-8,y-20+i*3,10+(i*7)%11,1,"8ecebb")
	if phase%8<4:b(x+11,y-12,2,2,"d5eb9a")
	b(x+12,y-7,2,1,"6af6ad")
	trim(x-13,y+1,26,6,"435467","93a6a4","282a39")
	for j in [2,4]:
		for i in range(-11,12,3):b(x+i,y+j,2,1,"bed6c9")
	oval(x+18,y+3,3,3,I);oval(x+18,y+3,2,2,"869591")

func drawers(x,y,w,d):
	contact(x,y,w,10)
	plank(x,y-d,w,d)
	for xx in [x+2,x+w-6]:b(xx,y-1,4,3,I)
	var width=int((w-6)*.5)
	for j in 2:
		for i in 2:drawer(x+3+width*i,y-27+12*j,width,13)
	strip(x-1,y-3,w+2,WOOD,MID,"532a28")
	top(x-2,y-d-2,w+4,8)

func label_strip(x,y,s,c):
	var w=12+6*s.length()
	var a=x-floori(w*.5)
	trim(a,y,w,14,c,"e6b466","4e302b");txt(x,y+3,s,"fff0c6")

func shelf_case(x,y,w,rows):
	var h=rows*21+9
	contact(x,y,w)
	plank(x,y-h,w,h)
	frame(x+4,y-h+5,w-8,h-9,"37252b")
	for j in rows:strip(x+3,y-6-21*j,w-6,MID,"efb46a","6a362a")
	for xx in [x+1,x+w-6]:
		b(xx,y-h,3,h,"915033");b(xx+1,y-h,1,h,"cf8547")
		b(xx-1,y-3,6,5,I)
	strip(x-2,y-h,w+4,WOOD,"ebab5d",DARK)

func coins(x,y,n):
	oval(x,y,6,2,"40242761")
	for i in n:
		oval(x,y-i*2,4,2,"754126");oval(x,y-i*2-1,4,1,"ffc443");b(x-2,y-i*2-1,4,1,"fff49a")

func rolls(x,y):
	for i in range(4):
		var h=17+(i*7)%11
		var k=x+i*6
		trim(k,y-h,7,h,"e9cda0","fff3c4","ab815a")
		b(k+1,y-h+1,5,2,"94704c");b(k+2,y-h+1,3,1,"c59b60")
		b(k+1,y-9,5,3,"8c4335" if i%2 else "26536a")

func aidbox(x,y):
	trim(x,y-16,30,16,"b57943","efbd77","73462e")
	b(x+2,y-12,26,1,"814d31");b(x+13,y-15,4,7,"dfae6e")
	b(x+9,y-10,12,8,"f1deaa");b(x+14,y-9,2,6,"307968");b(x+12,y-7,6,2,"307968")

func blanket(x,y):
	for j in 3:
		trim(x-15,y-6-j*5,29,7,["3f676e","af5742","bf8a46"][j],"edd4a5","552e30")
		b(x-10,y-4-j*5,2,3,"ffd78d");b(x-7,y-4-j*5,1,3,"ede6b1")

func trophy(x,y,m):
	var color=["ae604d","bbbca8","f6ba48","c37338"][m]
	for d in [-1,1]:
		oval(x+4*d,y-14,4,4,color);oval(x+4*d,y-14,3,3,"422725")
	oval(x,y-13,5,5,color)
	b(x-5,y-18,11,6,color);b(x-6,y-18,13,2,PALE)
	b(x-3,y-16,2,6,"ffe8a3");b(x-1,y-10,3,7,color)
	trim(x-7,y-5,15,6,"733f31",SUN,I);b(x-3,y-3,7,2,PALE)

func landscape(x,y,w,h):
	panel(x,y,w,h,"dbad64")
	for j in range(6,h-6):b(x+6,y+j,w-12,1,Color("5a9ead").lerp(Color("f6c175"),float(j)/h*1.4))
	oval(x+52,y+17,6,6,"fff3b8")
	for j in range(6,w-6):
		var d=roundi(abs(j-26)*.48)+13
		var e=roundi(abs(j-59)*.52)+20
		if d<32:b(x+j,y+d,1,32-d,"426267")
		if e<32:b(x+j,y+e,1,32-e,"1d4847")
	b(x+6,y+29,w-12,5,"46767a");b(x+45,y+29,13,1,"e8cc80");b(x+51,y+31,9,1,"ebbb73")

func phone(x,y):
	trim(x-11,y-13,23,14,"364657","98a99f","1c2536")
	for i in 3:
		for j in 3:b(x-5+i*4,y-7+j*2,3,1,"9db2a3")
	trim(x-13,y-17,27,6,"35434d","9bb6a8",I)
	for a in [x-14,x+8]:trim(a,y-17,7,9,"536472","a2aea6","191a2d")

func blue_sheet(x,y,w,h):
	frame(x,y,w,h,"256381","123349")
	for m in range(4,w-2,5):b(x+m,y+1,1,h-2,"77bdd741")
	for m in range(4,h-2,5):b(x+1,y+m,w-2,1,"7ccfe33e")
	for i in 2:
		frame(x+3+i*(int(w*.35)),y+3,int(w*.38),h-6,"3986a0","b6e4df")
		b(x+6+i*int(w*.35),y+4,1,h-8,"daeee3")

func bridge(x,y,w,h):
	frame(x,y,w,h,"184762","82bbbb")
	for i in range(4,w-2,6):b(x+i,y+1,1,h-2,"ace6f422")
	for i in range(4,h-2,6):b(x+1,y+i,w-2,1,"ace6f422")
	txt(x+57,y+5,"TULAY","cee7dc")
	for i in range(4):
		var a=x+10+24*i
		for j in 25:
			var k=roundi(sin(PI*j/24)*11)
			b(a+j,y+30-k,1,2,"bde6db")
			if j%6==0:b(a+j,y+31-k,1,9+k,"74acc0")
		b(a-1,y+37,4,12,"b8d7cd");b(a-2,y+48,6,2,"b8d7cd")
	b(x+7,y+37,101,2,"d7fcef")
	b(x+104,y+38,4,11,"8cc4cb")
	for i in range(7,106,9):b(x+i,y+53,6,1,"a3cccc")
	b(x+77,y+57,34,1,"daddc8")

func helmet(x,y):
	oval(x,y-2,13,3,"55243188");oval(x,y-5,10,9,I);oval(x,y-5,9,8,"e58a29")
	b(x-8,y-9,14,6,"efb036");b(x-2,y-13,4,10,"d57822")
	b(x-2,y-13,2,10,"ffe670");b(x-6,y-10,2,5,PALE)
	trim(x-12,y-5,26,6,"e6a736","ffe56e","8c4924")

func toolbox(x,y):
	frame(x+10,y-18,13,8,"8b7360")
	b(x+12,y-16,9,5,"493633")
	trim(x,y-14,33,15,"a03c32","ee9e60","662331");b(x,y-8,33,2,I)
	for j in [5,24]:b(x+j,y-9,4,5,"ccb579")

func table(x,y,w):
	var a=x-floori(w*.5)
	contact(a+3,y,w-6,11)
	for u in [a+6,a+w-14]:
		trim(u,y-32,9,33,WOOD,"dca163","482732")
		strip(u-1,y-5,11,WOOD,"a96439",I)
	plank(a+12,y-31,w-24,19)
	for k in range(a+16,a+w-21,6):b(k,y-20,2,9,"6e392e")
	top(a,y-46,w,26)
	strip(a,y-24,w,WOOD,"f3b465","532d28")

func tripod(x,y):
	oval(x,y,19,3,"30233352")
	for d in [-1,0,1]:
		for i in range(4):
			linep(x+i-2,y-36,x+d*16+i-2,y-(3 if d!=0 else 0),I if i in [0,3] else "e3a433")
		b(x+d*16-3,y-6,6,4,"354550")
	trim(x-10,y-41,21,7,"647882","bcc5b6","263346")
	trim(x-9,y-55,19,15,"dc8835","ffdc7b","8c362b")
	trim(x-12,y-51,26,7,"eabc44","fff284","a17832")
	oval(x+8,y-48,6,6,"202539");oval(x+8,y-48,4,4,"487588");b(x+6,y-51,3,2,"d8f4ed")

func armchair(x,y):
	oval(x,y,17,4,"25203663")
	for d in [-13,9]:trim(x+d,y-12,5,13,WOOD,MID,I)
	trim(x-15,y-28,30,22,"733640","d79268","331f2f")
	trim(x-13,y-25,26,14,"8f4446","b0635b","5f2b32")
	for d in [-7,0,7]:b(x+d,y-19,2,2,"562733")
	trim(x-16,y-12,32,7,"6c2634","d69363","502134")
	for d in [-16,12]:trim(x+d,y-16,5,12,WOOD,SUN,I)
