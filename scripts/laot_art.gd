extends RefCounted
## Scenic layers in the game's native 688 x 384 coordinate system.
const INK="0b1523"
const GOLD="ffda8d"
const PAPER="f2eadd"
const MINT="89f1d3"
const RED="ff9378"
const GOAL=[
	"Layagan ang tatlong ilaw. Iwasan ang ipoipo.|Sail to three lanterns. Avoid the whirlpool.",
	"Pagsamahin ang mga pabigat para sa 24 kg.|Toggle the weights to balance 24 kg.",
	"Patayin ang tatlong switch at tumakbo sa gate.|Cut three breakers and reach the gate.",
	"Isara ang balbula. Sumagap ng hangin sa mga bula.|Seal the valves. Breathe at the bubbles.",
	"Sundan ang pintig ng mga kandila.|Follow the pulse of each candle.",
	"Tanungin ang dalawa at tingnan ang kamera.|Interview both witnesses and review the footage.",
	"Bilang ng sakay, saka ang pahina. Itaas o ibaba ang numero.|Passenger count, then page. Turn each dial up or down.",
	"Gayahin ang tatlong nota ng saklolo.|Repeat the three-note distress call.",
	"Umakyat sa dalawang hagdan ng parola.|Climb two flights inside the lighthouse.",
	"Alaala ni Ramon   ·   Iligtas ang tatlo bago lumubog.|Ramon’s memory   ·   Rescue three before the boat sinks."
]
var c
var t
var i
var cast
func box(x,y,w,h,ink):
	c.draw_rect(Rect2(round(x),round(y),round(w),round(h)),Color(ink))
func edge(x,y,w,h,ink):
	c.draw_rect(Rect2(round(x),round(y),round(w),round(h)),Color(ink),false,1)
func line(a,b,col,w=1):
	c.draw_line(a.round(),b.round(),Color(col),w)
func dot(a,r,col):c.draw_circle(a.round(),r,Color(col))
func rim(a,r,col,w=2):c.draw_arc(a.round(),r,0.,TAU,40,Color(col),w)
func glow(a,r,col):
	for j in 5:dot(a,r*(1.-j*.16),Color(Color(col),.065))
func label(s,x,y,sz=11,col=PAPER,width=648):
	var font=ThemeDB.fallback_font
	while sz>8 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>width:sz-=1
	c.draw_string(font,Vector2(x-width*.5,y).round(),s,HORIZONTAL_ALIGNMENT_CENTER,width,sz,Color(col))
func p(s):return c.p(s)
func lamp(a,hot=false):
	var col=RED if hot else GOLD
	box(a.x-6,a.y-8,12,18,INK)
	box(a.x-4,a.y-6,8,12,col)
	box(a.x-1,a.y-6,2,12,PAPER)
	for k in [-7,5]:box(a.x-5,a.y+k,10,2,"a9724b")
	glow(a,26+sin(t*5+a.x)*3,col)

func hall(metal=false):
	box(0,50,688,250,"162335" if metal else "211d2b")
	for j in 16:
		var x=j*44
		box(x,54,41,88,"243b4a" if metal else "47303a")
		box(x,54,2,88,"607283" if metal else "674342")
		for y in [61,126]:box(x+6,y,3,3,"9b856c")
	for x in [83,520]:
		box(x-5,58,90,67,INK)
		for j in 5:
			for k in 4:
				var pane="365164" if (j+k)%3 else "304056"
				box(x+j*16,62+k*14,14,12,pane)
				box(x+j*16,62+k*14,13,2,"68979b65")
		box(x-8,121,96,5,"796559")
		for j in 9:
			line(Vector2(x+5+j*8,67),Vector2(x+j*8,82),"a3c2d54a")
	if i in [1,2,3]:
		for x in [205,462]:
			for j in 6:
				box(x+7*j,55,3,27+j%4*3,"080f1c")
				box(x+7*j,79+j%4*3,3,6,"e8a254")
	for j in 11:
		var y=132+j*15
		box(0,y,688,14,["344751","2f404c","344652"][j%3] if metal else ["56393a","543437","4c3134"][j%3])
		box(0,y,688,1,"b19b7b35")
		for k in 10:
			var x=(j*87+k*79)%699
			box(x,y,2,14,"10162788")
			box(x+7,y+8,19,1,"16132536")
	for j in 96:
		var x=(j*123+13)%687
		var y=135+(j*49)%158
		box(x,y,3+j%13,1,"160f2438")
		box(x+2,y+1,1+j%4,1,"b6b49422")
	for x in [26,627]:
		box(x,50,35,103,INK)
		box(x+5,50,24,100,"355262" if metal else "593b36")
		box(x+5,50,3,98,"958064")
		for y in [60,121,139]:box(x,y,34,6,"14222d")
		lamp(Vector2(x+17,99),i==2 and sin(t*4)>0)
	for j in 5:
		for x in [0,688-(5-j)*17]:box(x,46,(5-j)*17,255,"070f2020")
func sea(dawn=false):
	var sky=["3b435b","784965","bc6661","ef9766","ffc373"] if dawn else ["101833","142540","173553","285365","417785"]
	for j in 5:box(0,40+j*17,688,18,sky[j])
	var moon=Vector2(465,88)
	glow(moon,61,GOLD if dawn else MINT)
	dot(moon,23,"ffe5a1" if dawn else "cdf3df")
	for j in 51:
		var x=posmod(j*103,688)
		if not dawn:box(x,53+(j*51)%65,1,1,"bddcee")
		var h=5+(j*143)%14+abs(x-350)/16.
		box(x,129-h,26,h,"152434")
		if j%3==1:box(x+3,134-h,2,2,GOLD)
	for x in [51,170,548,652]:
		box(x,71,3,59,INK)
		box(x-8,77,20,3,INK)
		for j in 17:
			var u=float(j)/16
			line(Vector2(x+j*7,78+sin(PI*u)*9),Vector2(x+j*7+7,78+sin(PI*(u+.0625))*9),INK)
		box(x+7,80,3,3,GOLD)
	for j in 6:box(0,127+j*30,688,30,["31566a","20445d","18394f","163149","13293e","102038"][j])
	for j in 160:
		var y=131+(j*47)%166
		var x=fposmod(j*179+t*(8+j%7),710)-20
		box(x,y+2*sin(t+j),5+j%19,1+(j%2),"76a8aa64" if abs(x-460)>30+j%39 else ("ffcb79ac" if dawn else "c6fcec9e"))
	if not dawn and not c.outro:
		for j in 50:
			var q=Vector2(posmod(89*j-int(t*64),688),58+posmod(j*67+int(t*180),232))
			line(q,q+Vector2(-3,8),"9cbeca58")

func boat(pt,sinking=false,open=false):
	var a=pt.round()+Vector2(0,round(sin(t*3)*2))
	for j in 5:
		box(a.x-43+j*7,a.y+7+j*2,81-j*13,2,"85d5d071")
	for side in [-1,1]:line(a+Vector2(side*15,0),a+Vector2(side*29,13),"c4a478",2)
	box(a.x-37,a.y+12,74,3,"7a5648")
	box(a.x-37,a.y+12,74,1,GOLD)
	for j in 6:box(a.x-41+j*3,a.y-4+j*2,82-j*6,2,["dfac67","754336","7b4640","642f32","32202c",INK][j])
	if open:
		box(a.x-38,a.y-7,76,4,"9b6049")
		box(a.x-36,a.y-7,72,1,GOLD)
		for x in [-28,-14,0,14,28]:box(a.x+x,a.y-2,3,7,"442335")
		line(a+Vector2(20,-15),a+Vector2(39,12),"eab47c",3)
		return
	box(a.x-21,a.y-31,3,28,"764337")
	box(a.x+21,a.y-31,3,28,"764337")
	box(a.x-25,a.y-34,54,5,"933a34")
	box(a.x-25,a.y-34,54,2,"ecc17f")
	lamp(a+Vector2(27,-18))
	if sinking:box(a.x-39,a.y+1,78,11,"255575cd")
func whirl(pt):
	for j in 5:
		var a=t*3+j*1.8
		c.draw_arc(pt,7+j*5,a,a+4,18,Color("76d4df" if j%2 else "112036"),3)
	for j in 3:dot(pt+Vector2.from_angle(j*TAU/3.+t*3)*24,2,RED)

func gear(a,r,angle):
	dot(a,r+2,INK)
	for j in 12:
		var u=Vector2.from_angle(angle+j*PI/6)
		line(a+u*r*.8,a+u*(r+3),"879aa2",6)
	dot(a,r,"485565")
	rim(a,r-3,"c79867")
	for j in 4:line(a,a+Vector2.from_angle(angle+j*PI/2)*(r-4),INK,3)
	dot(a,6,INK)
	dot(a,4,RED)
func sack(a):
	for j in 9:
		var w=[6,4,8,12,14,15,16,16,13][j]
		box(a.x-w,a.y-36+j*4,2*w,5,INK)
		box(a.x-w+2,a.y-35+j*4,2*w-4,3,"aa7048")
		box(a.x-w+3,a.y-35+j*4,3,3,"dda96b")
	box(a.x-6,a.y-31,12,2,"773e34")
	box(a.x-8,a.y-20,16,9,"6f4634")
	box(a.x-6,a.y-16,12,2,GOLD)
func bell(a,r,tilt,on):
	var q=a+Vector2(tilt,0)
	line(a-Vector2(0,60),q,"ba9661",3)
	dot(q+Vector2(tilt,15),6,INK)
	dot(q+Vector2(tilt,15),4,GOLD)
	if on:glow(q,55,GOLD)
	for j in 11:
		var w=r*[.32,.57,.73,.78,.8,.82,.86,.91,1.,1.15,1.18][j]
		var y=q.y-33+j*4
		box(q.x-w,y,w*2,4,"684439")
		box(q.x-w*.8,y,w*1.47,4,GOLD if j in [2,8,10] or on else "bd7945")
		box(q.x-w*.56,y,w*.23,4,"ffe7ab")
	box(q.x-r*1.17,q.y+10,r*2.34,3,INK)

func puzzle():
	hall(i==6)
	if i!=4:cast.paint(c,i,Vector2(122 if i!=5 else 93,205),t,84)
	match i:
		1:
			for x in [497,530,563,596]:
				for y in [138,173,208]:sack(Vector2(x,y))
			box(230,183,226,38,INK)
			box(234,185,218,32,"33505a")
			label("%d  /  24 kg"%c.weight(),344,208,17,GOLD)
			var tilt=(24-c.weight())*.7
			line(Vector2(255,144+tilt),Vector2(433,144-tilt),"d3a264",5)
			line(Vector2(344,142),Vector2(344,184),"d3a264",7)
			dot(Vector2(344,144),8,INK)
			dot(Vector2(344,144),4,GOLD)
			for signum_x in [-1,1]:
				var q=Vector2(344+signum_x*85,144-signum_x*tilt)
				line(q-Vector2(32,0),q+Vector2(32,0),"b8c6be",4)
			sack(Vector2(259+sin(t*5)*5,139+tilt-abs(sin(t*4))*6))
			for j in 4:
				var a=c.choice(j)
				if c.marks&(1<<j):box(399+16*j,125-tilt,13,16,GOLD)
				box(a.x-26,237,52,38,"284657" if c.marks&(1<<j) else INK)
				edge(a.x-26,237,52,38,GOLD if j==c.pick else "597383")
				label(str(c.WEIGHTS[j])+" kg",a.x,261,12,GOLD if j==c.pick else MINT)
		4:
			for j in 8:
				var a=c.choice(j)
				box(a.x-25,a.y-47,50,37,INK)
				box(a.x-22,a.y-45,44,35,"9c5943")
				cast.paint(c,[0,1,2,3,4,5,7,8][j],a-Vector2(0,5),t+j*.33,61)
				if j in [0,4]:
					box(128,a.y-10,432,46,INK)
					box(131,a.y-9,426,40,"8f4843")
					box(131,a.y+24,426,3,GOLD)
					box(131,a.y+28,426,6,"553136")
				dot(a+Vector2(0,5),12,"edd5af")
				dot(a+Vector2(0,5),9,"a28776")
				dot(a+Vector2(0,5),6,"f6deb1")
				var light=a+Vector2(23,0)
				box(light.x-2,light.y-8,5,18,PAPER)
				if c.marks&(1<<j):
					glow(light,21,GOLD)
					box(light.x-2,light.y-15,4,7,"f29a4a")
					box(light.x-1,light.y-15,2,6,PAPER)
				elif not c.result and j==c.TABLE[c.step]:
					glow(light,24+sin(t*6)*6,MINT)
					dot(light-Vector2(0,12),4,MINT)
				if j==c.pick:edge(a.x-28,a.y-13,57,38,GOLD)
				box(a.x-19,a.y,2,16,"c4bfb0")
				dot(a+Vector2(-18,0),3,"ddcfb3")
		5:
			for j in 3:
				var a=c.choice(j)
				box(a.x-43,111,48,10,"bc9059")
				box(a.x-44,119,88,72,INK)
				box(a.x-41,121,82,67,"dab581")
				for k in 5:box(a.x-30,161+4*k,54-k%2*12,1,"94694a")
				label(["MANDO","MILA","CCTV"][j],a.x,150,12,INK)
				if c.marks&(1<<j):rim(a+Vector2(19,11),11,"9e4340")
				if j==c.pick:edge(a.x-47,115,94,80,GOLD)
			box(89,212,510,68,INK)
			if c.seen>=0:
				var words=p(c.RECORDS[c.pick if c.step else c.seen]).split("\n")
				label(words[0],344,238,12,GOLD,490)
				label(words[1],344,262,12,PAPER,490)
			else:label(p("Buksan ang mga tala.|Open the files."),344,251,13,MINT)
		6:
			dot(Vector2(344,185),120,INK)
			dot(Vector2(344,185),114,"435366")
			rim(Vector2(344,185),106,"99aba9",4)
			for j in 18:dot(Vector2(344,185)+Vector2.from_angle(TAU*j/18)*99,3,INK)
			gear(Vector2(541,157),40,t*.12)
			gear(Vector2(589,212),32,-t*.16)
			box(228,152,232,69,INK)
			for j in 3:
				var x=274+j*70
				var col=GOLD if c.pick==j else MINT
				box(x-26,158,52,56,"1f3745")
				edge(x-26,158,52,56,col)
				label(str(c.digits[j]),x,198,32,col)
				label("+",x,145,18,col)
				label("−",x,241,18,col)
			label(p("8 sakay   /   p. 17|8 aboard   /   p. 17"),344,269,11)
		7:
			box(164,87,364,10,"a27553")
			for j in 3:
				var a=c.choice(j)
				var on=c.show_note()==j or j in c.BELLS.slice(0,c.step)
				bell(a,33-j*5,sin(t*12)*6 if on else 0,on)
				label(p(["Baba|Low","Gitna|Mid","Taas|High"][j]),a.x,237,13,MINT if on else PAPER)
				if c.pick==j:edge(a.x-45,119,90,129,GOLD)
			for j in 3:box(296+j*36,265,26,4,GOLD if j<c.step else INK)

func movie():
	var end=c.file.x.verdict
	var progress=clampf((t-1.)/5.,0.,1.)
	if end==0:
		hall()
		box(218,65,252,108,INK)
		edge(221,68,246,102,"b68d57")
		label(p("SA ALAALA NG WALO|IN MEMORY OF THE EIGHT"),344,91,12,GOLD)
		for j in 8:
			var x=260+j%4*56
			if t>.7*j:
				label(["Rosa","Pilo","Dado","Selya","Paz","Nita","Igo","Luz"][j],x,119+floori(j/4.)*25,12,MINT)
		for x in [137,551]:bell(Vector2(x,140),32,4*sin(t*3),c.ending_page==1)
		for j in 8:lamp(Vector2(106+68*j,267))
	else:
		sea(true)
		for j in 4:box(0,256+j*11,688,10,"684642")
		for x in [108,580]:
			box(x-8,183,16,116,"50383b")
			lamp(Vector2(x,182))
	var sailing=clampf((t-6.5)*.17,0.,1.) if end==1 else 0.
	var point=Vector2(344+186*sailing,239-57*sailing)
	var dist=111-87*progress
	cast.paint(c,8,point-Vector2(dist,0),t,80)
	c.file.book.cast.paint(c,"Luz",point+Vector2(dist,0),t,61,0.,"idle",true)
	if end==1:boat(point+Vector2(0,2),false,true)
	if progress>=1.:glow(point-Vector2(0,32),50,GOLD)

func beacon():
	sea()
	var pos=Vector2(522,205)
	boat(pos)
	var origin=Vector2(277,105)
	var a=c.beam()
	c.draw_colored_polygon(PackedVector2Array([origin,origin+Vector2.from_angle(a-.135)*405,origin+Vector2.from_angle(a+.135)*405]),Color("ffe5a546"))
	for j in 7:
		box(255-j*3,124+25*j,44+j*6,25,"9f554d" if j%2 else "b0bfb8")
		box(255-j*3,124+25*j,14,25,"12152969")
		box(270,131+j*25,10,13,INK)
	box(238,119,78,9,INK)
	box(249,83,56,36,"44343a")
	box(254,85,46,32,GOLD)
	for j in 5:box(254+j*11,85,2,34,INK)
	for j in 6:box(240+5*j,81-j*4,74-10*j,4,"884543")
	for j in 3:
		var y=135+j*50
		box(270,y-4,10,2,"815842")
		box(272,y-2,5,7,GOLD)
		box(268,y+8,14,2,INK)
	for x in [230,324]:
		line(Vector2(x,298),Vector2(277+signi(x-277)*23,128),"173248",3)
	for j in 9:box(237+10*j,107,2,17,INK)
	box(237,107,83,2,INK)
	for j in 56:box(245+j*17%57,134+j*37%154,3+j%5,2,"2b203b28")
	glow(origin,43,GOLD)
	cast.paint(c,8,Vector2(202,280),t,68)
	rim(pos,44,MINT if c.aligned() else "ad755d")
	if c.aligned():glow(pos,62,GOLD)

func pursuit():
	if i in [0,9]:
		sea()
		if c.boss():
			for j in 16:
				box(j*43,137,41,163,"46313b" if j%2 else "503a3e")
				box(j*43+2,138,3,159,"b4805936")
				for y in [144,286]:box(j*43+17,y,4,4,INK)
				for k in 5:box(j*43+9+(k*5+j)%28,148+(k*13+j*9)%88,1,20+k*4,"15142455")
			for y in [133,291]:
				box(0,y,688,6,"271e29")
				box(0,y,688,1,"a9765a")
				for k in 9:
					var x=k*90-14
					box(x,y-12,12,20,"271f28")
					box(x+2,y-12,3,17,"805145")
					box(x-2,y-12,16,4,"bf8358")
					for h in 3:box(x-2,y-6+h*3,16,1,"b08965")
			var a=c.attack
			if a>=1.25:
				if c.stage==1:
					c.draw_dashed_line(c.ghost,c.aim,Color(RED),3,8)
					rim(c.aim,35,RED)
				if c.stage==2:rim(c.ghost,31+sin(t*9)*4 if a<2 else (a-2.)*315,RED,3)
				if c.stage==3:
					for pt in c.shots:
						rim(pt,37,RED)
						if a>=2 and a<2.38:
							line(pt-Vector2(0,140),pt,RED,3)
							c.draw_arc(pt,12,0.,PI,10,Color(GOLD),4)
		else:
			if i==9:
				var sink=8+c.clock*1.4
				boat(Vector2(549,109+sink),true)
				c.file.book.cast.paint(c,"Luz",Vector2(598,124+sink),t,51)
			else:
				cast.paint(c,0,Vector2(579,130),t,62)
				boat(Vector2(579,130))
			whirl(c.swell())
	elif i==8 and c.step>=2:
		beacon()
		return
	else:
		hall(i in [2,3])
		if i==8:
			for j in 9:
				var pos=Vector2(344,215)+Vector2.from_angle(j*TAU/9.+t*.36)*30
				dot(pos,1,MINT)
			for x in [182,474]:
				box(x,92,33,36,INK)
				box(x+2,95,29,31,"45717c")
				box(x+15,97,3,27,INK)
				box(x+2,110,29,2,INK)
				box(x+12,124,9,4,GOLD)
			cast.paint(c,8,Vector2(344,157),t,68)
			for j in 9:
				box(c.target().x-46,109+j*10,92,9,"65463d")
				box(c.target().x-46,109+j*10,92,2,"ba956c")
			for j in 4:box(131+j*129,73,42,3,"927257")
			label(str(c.step+1)+"F",344,221,26,"eacf8d88")
		if i==1:
			for x in [105,222,395,493]:
				for j in 3:sack(Vector2(x+29*j,122))
			for j in 2:
				var a=c.obstacle(j)
				line(Vector2(a.x,54),a,"a68b78",2)
				sack(a+Vector2(0,13))
				rim(a,24,RED,1)
		if i==2:
			for j in 7:gear(Vector2(90+j*85,91),26,t*(-1 if j%2 else 1))
			cast.paint(c,2,Vector2(344,136),t,63)
			for j in 2:gear(c.gear(j),25,t*2)
			for x in [122,554]:
				var q=Vector2(x,78)
				dot(q,8,RED)
				glow(q,45+12*sin(t*4),RED)
			box(575,140,61,104,INK)
			for j in 6:box(578+j*10,141,6,97,"404758" if c.step<3 else "4eae9644")
		if i==3:
			for j in 4:
				box(81+j*133,86,124,20,"536771")
				box(82+j*133,89,121,4,"a2b3a9")
			box(0,c.flood(),688,300-c.flood(),"0c566ba0")
			box(0,c.flood(),688,2,"80c0c5")
			for j in 3:
				var a=c.bubble(j)
				for k in 5:rim(a-Vector2(7*cos(k+t*3),fposmod(t*30+k*12,57)),3+k%3,MINT,1)
	if c.slots:
		if i==3 and c.attack>=1.45:
			rim(c.aim,24,"f89b89")
			c.draw_dashed_line(c.ghost,c.aim,Color(RED),1,4)
		var shift=c.boss() and c.intro and c.stage>1 and t<1.
		var phase=c.stage if c.boss() else 0
		if shift:
			for j in 26:
				var a=Vector2.from_angle(j*.61+t*2.)
				var q=c.ghost-Vector2(0,43)+a*(68-58*sin(PI*t))
				dot(q,1+j%3,"f2af87")
			if t<.45:phase-=1
			glow(c.ghost-Vector2(0,43),90*sin(PI*t),RED)
		cast.paint(c,i,c.ghost,t,62+10*phase,phase)
	if not c.boss() and not c.result:
		var pt=c.target()
		glow(pt,28+sin(t*5)*4,GOLD)
		rim(pt,22,GOLD,1)
		match i:
			0:lamp(pt)
			2:
				box(pt.x-8,pt.y-12,16,24,INK)
				box(pt.x-5,pt.y-9,10,9,GOLD)
			3:gear(pt,15,t)
			9:
				cast.paint(c,c.step+1,pt+Vector2(0,13),t,43)
				rim(pt,16,RED,4)
			_:label("!",pt.x,pt.y+7,20,GOLD)
	var hero=c.hero.round()
	if c.grace>0:rim(hero-Vector2(0,20),28,RED,1)
	if i==9 and not c.boss():cast.paint(c,8,hero,t,59)
	else:
		box(hero.x-13,hero.y-2,26,4,"10122088")
		var pose=c.g.HumanWalk.player_pose(c.g.avatar.texture,c.facing,t,c.moving)
		c.draw_texture_rect_region(c.g.avatar.texture,Rect2(hero.x-29,hero.y-54,58,58),Rect2((pose%4)*64,floori(pose/4.)*64,64,64))
		if i==0:boat(hero,false,true)
		if i==3 and hero.y>c.flood():box(hero.x-15,hero.y-16,30,16,"447c9f80")
	if c.slots:c.slots.paint(c,hero,t)

func goal():
	if c.outro:return c.file.ending() if c.ending_page else p("Sa wakas, narinig ni Luz ang tinig ng kanyang ama.|At last, Luz hears her father’s voice.")
	if c.cue>0 and not c.walk():return p("Suriin ulit ang bakas at subukan muli.|Check the clue and try again.")
	if i==1 and c.stage:return p("Kunin ang susi at tumakas. Iwasan ang mga sako.|Take the key and escape. Dodge the swinging sacks.")
	if i==5 and c.step:return p("Kaninong pahayag ang salungat sa kuha ng kamera?|Whose testimony contradicts the footage?")
	if i==7 and c.clock<2.28 and not c.intro:return p("Makinig at tingnan ang ilaw.|Listen and watch the lights.")
	if i==8 and c.step==2:return p("Pindutin kapag tumama ang sinag sa bangka.|Confirm when the beam hits the boat.")
	if c.boss():return p(["Iwasan ang salpok, saka lumapit at umatake.|Dodge the rush, then close in and strike.","Ilagan ang alon o gumamit ng kalasag.|Dodge through the wave or use your shield.","Lumayo sa mga bilog bago bumagsak ang mga kawit.|Leave the circles before the hooks fall."][c.stage-1])
	return p(GOAL[i])

func render(scene):
	c=scene
	t=c.age
	i=c.idx
	cast=c.file.cast
	box(0,0,688,384,INK)
	if c.outro:movie()
	elif c.walk() or i==8:pursuit()
	else:puzzle()
	box(0,0,688,49,INK)
	box(0,48,688,1,"426364")
	box(0,299,688,85,INK)
	box(0,299,688,1,"426364")
	label(c.file.title(i),344,20,15,GOLD,424)
	label(goal(),344,39,11,PAPER,622)
	label("LAOT   /   %02d"%(i+1),64,20,10,MINT,110)
	var status=""
	if not c.outro:
		if c.boss():status="%d / 3"%c.stage
		elif i==3:status="O₂    %d%%"%maxi(0,int(c.air))
		elif i in [2,9]:status="%d s"%maxi(0,ceili(c.remaining()))
		elif i in [0,4,7]:status="%d / %d"%[c.step,8 if i==4 else 3]
		if c.walk():
			for j in c.hearts:box(558+j*13,13,10,6,RED)
	label(status,640,20,11,GOLD,81)
	var action=c.file.v.key(5)+" / A"
	var leave="Esc / B"
	var help=c.file.movement_hint()+" / D-pad    ·    "+action
	if c.walk():help=c.file.movement_hint()+" / D-pad"
	elif i==8:help=action+"    "+p("Itutok ang ilaw|Signal the boat")
	if c.slots:help+="     Z / X   "+p("Atake|Strike")+"     1–6 / RB + R3"
	if c.intro or c.outro:
		var n=c.line_id
		var who=cast.NAMES[n] if n not in [9,15,16] else p("Ang Tagalunod|The Drowner")
		var speech=p(cast.LINES[n])
		label(who+"     “"+speech+"”",344,325,12,PAPER,645)
		label(action+"     "+(p("Tuloy|Continue") if c.intro else p("Mga tala|Case files")),344,353,12,GOLD)
		if c.awarded:label("+₱1,525    ·    +350 XP",344,373,10,MINT)
	else:
		label(help,344,321,11,MINT,640)
		if not c.slots and not c.lost and not c.result and not (i==8 and c.step==2):
			label(p("Sundan ang gintong bilog|Follow the golden ring") if c.walk() else p("Pumili at kumpirmahin|Select and confirm"),344,349,11,GOLD)
	if not c.outro:
		label(leave,56,372,10,"adc6ca",90)
		label(c.file.pause_hint(),627,372,10,"adc6ca",105)
	if c.boss() and c.playing():
		box(18,29,91,7,"402337")
		var filled=89.*c.slots.vitality/c.slots.maximum
		box(19,30,filled,5,"db5365")
		box(19,30,filled,1,"fdb086")
	if c.paused or c.lost or c.result:
		box(0,49,688,250,"091122ba")
		box(110,134,468,83,INK)
		edge(110,134,468,83,"967a51")
		var caption=p("Nakahinto|Paused") if c.paused else (p("Nilamon ng alon|Lost to the tide") if c.lost else p("Nabawi ang alaala|Memory recovered"))
		label(caption,344,168,17,GOLD)
		label(c.file.pause_hint() if c.paused else action+"     "+(p("Subukan muli|Retry") if c.lost else p("Pagdugtungin ang mga bakas|Link the clues")),344,197,12,MINT)
	c=null
