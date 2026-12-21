extends Control
## Letterbox dioramas, timed to the testimony. A page stays open when the clip ends.
var book
var cue=""
var listener=false
var who=""
var t=0.
var low=false
var wall:Texture2D
var duration=7.
var portrait=false
const INK=Color("0c1323")
const WARM=Color("ffcc7e")
const TIDE=Color("416475")
const WAX=Color("fff2bb")
const RED=Color("aa5244")
const COPPER=Color("85534c")
const MINT=Color("90d5c1")

func setup(owner,clip,is_face):
	book=owner
	cue=clip
	portrait=is_face
	who=book.D.LINES[clip][0]
	low=book.v.prefs.low
	mouse_filter=MOUSE_FILTER_IGNORE
	texture_filter=TEXTURE_FILTER_NEAREST
	clip_contents=true
	custom_minimum_size=Vector2(94,96) if portrait else Vector2(0,178)
	if cue in ["c58","end1"]:wall=load("res://assets/eresa-chapel.png")
	elif cue=="end2":wall=load("res://assets/eresa-149.png")

func _process(delta):
	var voice=book.g.mission.voice
	if voice.playing and voice.stream:duration=maxf(4.,voice.stream.get_length())
	var hz=10 if low else 20
	var f=floori(t*hz)
	t+=delta
	if f!=floori(t*hz):queue_redraw()

func box(x,y,w,h,c):
	draw_rect(Rect2(roundf(x),roundf(y),w,h),c)
func halo(p,c,r):
	for i in range(6,0,-1):draw_circle(p,r*i/6.,Color(c,.055))

func _draw():
	var cast=book.cast
	var voice=book.g.mission.voice
	if listener:
		draw_rect(Rect2(Vector2.ZERO,size),INK)
		var g=book.g
		var scare=cue in ["glass","boss","c58","retry","chase"]
		var relieved=cue=="end2"
		var startle=exp(-3.*t) if scare else 0.
		var breath=sin(t*(9. if scare else 3.2))
		halo(Vector2(45,55),RED if scare else TIDE,52.)
		var px=roundf(47+5*startle*sin(29*t))
		var py=roundf(105+breath*1.6-10*startle)
		var frame=1 if t>.43 or not scare else 5
		var k=112./g.player_sprite_height()
		var h=64*k
		draw_texture_rect_region(g.avatar.texture,Rect2(px-h*.5,py-g.frame_baseline(frame)*k,h,h),Rect2(frame%4*64,floori(frame/4.)*64,64,64),Color.WHITE if relieved else Color("c5d9e2"))
		if t>.45 and (scare or relieved):
			for side in [-1,1]:
				var eye=Vector2(px+side*8,py-79)
				draw_line(eye,eye+Vector2(side*6,3 if scare else -1),Color("412427"),2)
			if relieved:draw_arc(Vector2(px,py-70),5,.3,PI-.3,8,Color("7f4332"),1.)
		if scare:
			var u=fposmod(t,1.)
			draw_circle(Vector2(72,31+19*u),2,Color(.65,.95,1.,1.-u))
			for i in 3:box(8+6*i,18-i*3,2,7,Color("ffb172"))
		draw_rect(Rect2(Vector2.ZERO,size),Color("896b4b"),false,2)
		return
	if portrait:
		draw_rect(Rect2(Vector2.ZERO,size),INK)
		halo(Vector2(47,46),RED if who=="Maniningil" else TIDE,58)
		var tex=cast.frame(who,t,voice.playing,cue.begins_with("end"))
		var dy=roundf(1.5*sin(t*2.6))
		draw_texture_rect_region(tex,Rect2(2,2+dy,90,96),Rect2(9,0,30,32),Color.WHITE)
		draw_rect(Rect2(Vector2.ZERO,size),Color("537779"),false,2)
		for x in [2,84]:box(x,2,8,2,WARM)
		return
	var u=clampf(t/duration,0.,1.)
	var ease=smoothstep(.06,.92,u)
	var mid=size.x*.25
	draw_set_transform(Vector2(floorf(size.x*.5),0),0,Vector2(2,2))
	box(-mid,0,2*mid+2,89,INK)
	if wall:
		if cue=="end2":
			draw_texture_rect_region(wall,Rect2(-285,-61,460,256),Rect2(0,0,wall.get_width(),wall.get_height()),Color(.44+.24*ease,.47+.19*ease,.67,.9))
		else:draw_texture_rect_region(wall,Rect2(-224,-58,448,220),Rect2(80,0,528,258),Color(.42,.48,.68))
	else:
		for j in 11:box(-mid,j*8,2*mid+1,8,INK.lerp(TIDE,j*.073))
		var moon=Vector2(105,22)
		halo(moon,WARM,39)
		draw_circle(moon,12,WAX)
		for i in 28:
			var x=-236+i*18
			var y=26+roundi(11*sin(i*15.2))
			box(x,y,19,50,Color("1e2c40"))
			for j in 4:
				box(x+j*4+1,y+3,2,3,WARM if (j+3*i)%5==0 else TIDE)
	match cue:
		"c52":
			box(-mid,50,mid*2,40,Color("2e242d"))
			for i in 10:box(-mid,50+i*4,mid*2,1,Color("49323a"))
			box(27,16,60,49,INK)
			for j in 5:
				box(30+j*11,18,4,34,COPPER)
				box(30+j*11,55,6,10,COPPER)
			box(26,52,63,4,WARM)
			halo(Vector2(52,38),MINT,27)
			cast.paint(self,"Luz",Vector2(-90+104*ease,74),t,46,0.,"walk")
			for i in 17:box(16+i*2,41+sin(t*3+i*.21)*3,2,5,Color("438ab9"))
		"c55":
			# Seven fares on the river. Their lanterns wink out as the boat arrives.
			box(-mid,45,mid*2+2,44,Color("224051"))
			for j in 50:box(-230+fposmod(j*87.+t*8,460),46+(j*17)%43,5+j%14,1,Color("487081"))
			var bx=-96+184*ease
			var by=56+2*sin(t*2.5)
			for j in 7:
				var x=bx-48+16*j
				draw_circle(Vector2(x,by-16),5,INK)
				box(x-6,by-11,12,12,INK)
				if u<.49+j*.06:
					halo(Vector2(x,by-6),WARM,11)
					box(x-1,by-8,3,4,WARM)
			for j in 10:box(bx-68+j*2,by+j,136-4*j,1,COPPER if j==1 else INK)
			rain()
		"c58":
			# Isabel turns the key. The child vanishes behind two moving leaves.
			cast.paint(self,"Luz",Vector2(0,70),t,49)
			var w=roundi(45*smoothstep(.24,.66,u))
			for s in [-1,1]:
				var x=-45 if s==-1 else 45-w
				box(x,1,w,87,Color("332335"))
				if w>8:
					box(x+3,4,w-6,78,COPPER)
					box(x+4,6,w-8,74,Color("442e39"))
					box(x+floori(w*.5),12,1,59,INK)
				if u>=.66:box(s*4,51,2,3,WARM)
			cast.paint(self,"Isabel",Vector2(-100+45*ease,85),t,72,0.,"walk")
			cast.paint(self,"Maniningil",Vector2(62,87),t,78,1.-smoothstep(.62,.95,u))
		"end0":
			box(-mid,59,2*mid+2,31,Color("443442"))
			box(-52,7,104,74,COPPER);box(-49,10,98,67,INK)
			for j in 8:
				var c=WARM if j==7 else MINT
				if u>j*.085:
					box(-39,15+j*7,4,3,c)
					box(-31,16+j*7,35+(7*j)%35,1,c)
			for i in 12:
				var x=(79+16*(i%6))*(1 if i<6 else -1)
				draw_circle(Vector2(x,55+i%4*3),6,INK)
				box(x-6,60+i%4*3,13,30,INK)
				box(x+6,64,2,7,WARM)
			if u>.6:
				halo(Vector2(0,69),WARM,32)
				draw_string(ThemeDB.fallback_font,Vector2(-36,74),"LUZ ERESA",HORIZONTAL_ALIGNMENT_CENTER,72,10,WAX)
			cast.paint(self,"Luz",Vector2(64,83),t,52,0.,"idle",true)
		"end1":
			cast.paint(self,"Isabel",Vector2(64,80),t,66,0.,"idle",true)
			var h=roundi(48*(1.-ease))
			box(-18,71-h,36,h,WARM)
			for j in 5:
				if h>8+j*6:box(-14,77-h+j*6,24,1,COPPER)
			for j in 24:
				var a=fposmod(t*.94+j*.381,1.)
				var x=sin(j*5.3)*(18.+5*a)
				var y=71-a*36
				halo(Vector2(x,y),RED,15)
				box(x,y,3,4,Color(WAX.lerp(RED,a),1.-a))
			cast.paint(self,"Maniningil",Vector2(-85,87),t,73,ease)
		"end2":
			halo(Vector2(0,33),WARM,120*ease)
			for j in 2:
				var x=(-108+97*ease) if j==0 else 100-90*ease
				for n in 20:box(x-7+n*(1 if j else -1),69+n,13,1,Color(INK,ease*.77))
				cast.paint(self,["Isabel","Luz"][j],Vector2(x,71),t,63 if j==0 else 47,0.,"walk" if u<.91 else "idle",true)
			if u>.94:draw_line(Vector2(-3,48),Vector2(3,54),WARM,2.)
	for side in [-1,1]:
		for j in 30:box(side*(mid-j),0,1,89,Color(INK,.84-.027*j))
	box(-mid,0,mid*2+2,1,COPPER)
	box(-mid,88,mid*2+2,1,COPPER)
	if not cue.begins_with("end"):
		var header=book.t("ALAALA","MEMORY")
		box(-mid+7,6,61,14,INK)
		draw_string(ThemeDB.fallback_font,Vector2(-mid+8,16),header,HORIZONTAL_ALIGNMENT_CENTER,58,9,WARM)
func rain():
	for j in 90:
		var p=Vector2(-220+fposmod(j*73.-t*38,440),fposmod(j*27+t*126,92))
		draw_line(p,p+Vector2(-2,6),Color("adcdde55"))
