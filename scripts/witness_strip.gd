extends Control
## Small 2D vignettes for the radio and the recovered exhibits.
const INK=Color("091527")
const PAPER=Color("f6dfb7")
const GOLD=Color("f0bb72")
const MINT=Color("78dfc5")
const SLATE=Color("273c57")
const SEA=Color("386982")
const ROSE=Color("ba5952")
const DARK=Color("37273b")
var t=0.
var chapter=0
var index=0
var stage=0
var captions=[]
var reduced=false
static func mount(parent,g,section,i,progress):
	var panel=new()
	panel.chapter=section
	panel.index=i
	panel.stage=progress
	panel.reduced=g.vigil.prefs.low
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	panel.custom_minimum_size.y=92 if section==7 else 76
	panel.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	panel.captions=[g.life.t("Hanapin","Locate"),g.life.t("Suriin","Examine"),g.life.t("Isara ang kaso","Close case")]
	parent.add_child(panel)
func _process(delta):
	t+=delta
	if chapter!=7:return
	var hz=6 if reduced else 14
	if int(t*hz)!=int((t-delta)*hz):queue_redraw()
func bar(x,y,w,h,c):
	draw_rect(Rect2(round(x),round(y),w,h),c)
func line(x,y,u,v,c,w=1.):
	draw_line(Vector2(x,y),Vector2(u,v),c,w)
func plate(x,y,w,h,c):
	bar(x+2,y,w-4,h,c)
	bar(x,y+2,w,h-4,c)
	bar(x+1,y+1,w-2,h-2,c)
func face(x,mila):
	# Mila, left, is heard on the old studio headset. Ana wears a sampaguita clip.
	var lamp=MINT if mila else GOLD
	var hair=Color("223248") if mila else Color("311f2e")
	var hairlight=Color("52677d") if mila else Color("704454")
	var skin=Color("edb285") if mila else Color("ffd098")
	var shade=Color("b76e61")
	var shift=1 if mila else -1
	var phase=fposmod(t+(0. if mila else 2.1),4.8)
	draw_set_transform(Vector2(x,4),0.,Vector2(2,2))
	plate(0,0,44,42,SLATE)
	plate(1,1,42,40,INK)
	for y in range(3,40,3):bar(3,y,38,1,Color(lamp,.065))
	var h=1 if phase<1.8 else 0
	bar(13,32,18,8,INK)
	plate(10,31+h,24,9-h,Color("356776") if mila else ROSE)
	bar(17,31+h,10,3,shade)
	bar(19,33+h,6,2,skin)
	for i in 4:
		bar(14+i*2,32+i+h,4,2,PAPER)
		bar(26-i*2,32+i+h,4,2,PAPER)
	if mila:plate(10,2+h,15,11,hairlight)
	plate(9,8+h,26,22,hair)
	plate(12,6+h,20,17,hair)
	if not mila:
		plate(9,16+h,8,20,hair)
		bar(11,22+h,2,12,hairlight)
		plate(30,18+h,5,17,hair)
	var u=22+shift
	plate(u-10,13+h,20,17,shade)
	plate(u-9,14+h,18,16,skin)
	bar(u-6,29+h,12,2,shade)
	bar(u-5,29+h,10,2,skin)
	for i in 6:
		bar(u-11,12+i+h,14-2*i,2,hair)
		bar(u+3+i,12+i+h,8-i,2,hair)
	bar(15,9+h,12,1,hairlight)
	bar(13,10+h,6,2,hairlight)
	bar(12,12+h,3,2,hairlight)
	for off in [-6,3]:
		var ex=u+off
		bar(ex,18+h,4,1,hair)
		bar(ex+(2 if off<0 else 0),17+h,2,1,hair)
		if phase<4.58:
			bar(ex,21+h,4,1,hair)
			bar(ex+1,22+h,2,3,INK)
			bar(ex+2,22+h,1,1,PAPER)
		else:bar(ex,23+h,4,1,hair)
		bar(ex,25+h,3,1,Color(shade,.45))
		if mila:bar(ex+1,21+h,2,1,Color("bce1dd"))
	var talking=stage>0 and (index in [0,7,8] if mila else index==3)
	if index==9:talking=(t<2. and not mila) or (t>=2. and t<4. and mila) or (t>=4. and stage>0 and not mila)
	talking=talking and t<7.
	bar(u-2,27+h,4,2 if talking and int(t*6)%2 else 1,DARK)
	if mila:
		bar(10,11+h,2,13,SLATE)
		bar(13,7+h,15,1,SEA)
		plate(7,18+h,7,9,INK)
		bar(8,20+h,4,6,SEA)
		bar(9,20+h,1,5,MINT)
		line(11,26+h,16,30+h,INK,2)
		bar(15,29+h,6,2,INK)
		bar(18,29+h,2,1,MINT)
		bar(29,16+h,2,5,hairlight)
	else:
		for q in [Vector2(0,2),Vector2(0,-2),Vector2(-2,0),Vector2(2,0)]:bar(30+q.x,13+h+q.y,3,3,PAPER)
		bar(31,14+h,2,2,GOLD)
	bar(2,40,40,1,lamp)
	if talking:draw_rect(Rect2(0,0,44,42),lamp,false,1)
func receiver():
	var w=floori(size.x)
	face(4,true)
	face(w-93,false)
	draw_set_transform(Vector2.ZERO)
	for x in range(109,w-105,9):
		bar(x,9,2,10 if (x-109)%45==0 else 4,SEA)
	var pos=w*.5+(0. if stage else round(30*sin(t*2)))
	bar(pos-1,6,3,18,GOLD)
	for x in range(150,w-149,5):
		var h=2+floori(absf(sin(x*.045-t*3)*sin(x*.13+t*4))*(20 if stage else 10))
		bar(x,46-h,3,h*2,MINT if stage else SEA)
	for k in range(10):
		var span=floori((w-302)/10.)
		bar(151+k*span,80,span-4,3,GOLD if k==index else (MINT if k<index else SLATE))
	for cx in [121,w-121]:
		var at=Vector2(cx,46)
		draw_circle(at,19,SEA)
		draw_circle(at,16,SLATE)
		for i in 3:draw_circle(at+Vector2.RIGHT.rotated(i*TAU/3+t*1.3)*10,4,MINT)
		draw_circle(at,4,GOLD)
func exhibit():
	draw_set_transform(Vector2(18,8),0.,Vector2.ONE*2)
	plate(0,0,49,30,SLATE)
	plate(1,1,47,28,Color("142437"))
	bar(4,25,40,1,INK)
	match index:
		0,4,8,9:
			plate(10,5,28,19,Color("a57554"))
			bar(11,4,26,18,PAPER)
			bar(14,4,2,18,ROSE)
			for j in 4:bar(19,7+3*j,10+(index+j)%6,1,SEA)
			if index==4:
				bar(11,5,26,4,ROSE)
				for x in [15,31]:bar(x,3,2,4,INK)
			if index==8:line(21,20,31,15,DARK,2)
			if index==9:bar(29,15,5,5,ROSE)
		1:
			for i in 7:
				bar(6+i,15+i,36-2*i,1,PAPER if i<4 else GOLD)
				bar(14+i,15-i,21-i*2,1,Color("b8d4d7"))
			bar(8,23,33,1,SEA)
		2:
			draw_circle(Vector2(15,14),8,GOLD)
			draw_circle(Vector2(15,14),4,SLATE)
			bar(21,12,20,4,GOLD)
			for x in [26,31,36]:bar(x,16,2,4,GOLD)
			for y in [10,16]:bar(9,y,2,2,DARK)
			bar(22,12,19,1,PAPER)
		3:
			for x in [12,26]:
				plate(x,7,10,17,SEA)
				plate(x,6,10,16,MINT)
				for s in [-1,1]:line(x+5,10,x+5+s*4,15,SLATE,2)
			bar(28,8,3,10,PAPER)
		5:
			plate(10,6,29,7,ROSE)
			bar(16,9,17,5,INK)
			plate(13,13,23,10,ROSE)
			for j in 3:
				for k in 3:bar(19+4*j,14+3*k,3,2,PAPER)
		6:
			plate(5,8,38,15,PAPER)
			for j in range(7):bar(9+5*j,12,3,7,INK)
			bar(20,12,2,7,PAPER)
		7:
			plate(8,9,33,14,Color("a66743"))
			bar(8,8,33,4,GOLD)
			bar(19,12,11,7,PAPER)
			bar(22,15,6,1,DARK)
	draw_set_transform(Vector2.ZERO)
	var span=floori((size.x-157)/3.)
	for i in 3:
		var x=140+i*span
		var tint=GOLD if i==stage else (MINT if i<stage else Color("8aa3bc"))
		draw_string(ThemeDB.fallback_font,Vector2(x,39),"%02d   "%(i+1)+captions[i],HORIZONTAL_ALIGNMENT_LEFT,span-6,16,tint)
		bar(x,54,span-11,3,tint if i<=stage else SLATE)
func _draw():
	bar(0,0,size.x,size.y,INK)
	if chapter==7:receiver()
	else:exhibit()
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(Vector2.ZERO,size),Color("314a63"),false,1)
