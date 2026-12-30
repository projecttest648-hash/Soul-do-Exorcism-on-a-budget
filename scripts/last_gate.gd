extends RefCounted
## A street-level view of the last address. Integer translation keeps the
## ironwork, paving and the handoff on the same pixel grid during the pan.
const Homes=preload("res://assets/barangay-homes-v10.png")
const Plants=preload("res://assets/flora-v4.png")
const Props=preload("res://assets/pinoy-props-v5.png")
const INK="0c1827"
var glow:GradientTexture2D

func _init():
	var ramp=Gradient.new()
	ramp.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.54),Color(1,1,1,.18),Color(1,1,1,0)])
	ramp.offsets=PackedFloat32Array([0.,.21,.53,1.])
	glow=GradientTexture2D.new()
	glow.width=128
	glow.height=128
	glow.fill=GradientTexture2D.FILL_RADIAL
	glow.fill_from=Vector2(.5,.5)
	glow.fill_to=Vector2(1,.5)
	glow.gradient=ramp

func light(c,x,y,w,h,tone):
	c.draw_texture_rect(glow,Rect2(x-w,y-h,2*w,2*h),false,Color(tone))

func tile(c,sheet,id,x,y,w,h,tone):
	var size=sheet.get_size()/Vector2(4,2 if sheet==Homes else 4)
	var at=Vector2(id%4,floori(id/4.))*size
	c.draw_texture_rect_region(sheet,Rect2(roundf(x-w*.5),y-h,w,h),Rect2(at,size),Color(tone))

func lane(c):
	c.box(0,181,640,102,"233242")
	for row in 6:
		var y=182+row*9
		for col in 30:
			var x=col*23-11*(row%2)
			var key=(row*17+col*13)%7
			c.box(x,y,22,8,["485765","425261","445663","495762","445365","3c4d5e","465866"][key])
			c.box(x,y,22,1,"8192a134")
			c.box(x+key*2,y+2+key%4,2,1,"20283450")
			if key==1:c.box(x+9,y+5,6,1,"78879655")
	c.box(0,235,640,9,INK)
	for i in 19:
		c.box(i*35,235,34,6,"364452")
		c.box(i*35,235,34,2,"72808a")
		c.box(i*35,238,34,1,"48525a")
	for i in 145:
		c.box(i*131%633,245+i*7%29,i%8+2,1,"8099a223")
	for x in [170,285,419,590]:
		light(c,x,211,83,34,"ffbc6565")
		light(c,x,250,41,14,"f8b96538")
		for i in 7:
			c.box(x-15+(i*17)%23,245+i*2,5+(i*11)%19,1,"fbd39740")
	for j in 29:
		var x=j*73%608
		var y=190+j*17%45
		c.box(x,y,4,1,"192735")
		c.box(x+1,y-1,2,1,"a38051" if j%3 else "768252")

func pier(c,x,t):
	c.box(x-11,128,22,60,INK)
	c.box(x-10,130,20,53,"3d3940")
	for j in 7:
		var y=132+j*7
		c.box(x-9,y,18,6,"665859" if j%2 else "6f6260")
		c.box(x-8,y,14,1,"9b8372")
		c.box(x+6,y+1,3,5,"49434b")
		c.box(x-7+j%4,y+4,2,1,"584946")
	c.box(x-12,180,24,7,"202838")
	c.box(x-11,181,22,4,"524e52")
	c.box(x-11,179,22,2,"917568")
	c.box(x-14,125,28,7,INK)
	c.box(x-13,125,26,4,"78645b")
	c.box(x-12,125,24,2,"c79b6e")
	c.box(x-8,122,16,3,INK)
	c.box(x-6,108,12,16,INK)
	c.box(x-5,109,10,12,"d48743")
	c.box(x-4,110,8,10,"fff1ac")
	for d in [-1,1]:c.box(x+d*3,109,1,13,"8b502b")
	for i in 5:
		c.box(x-9+2*i,108-i,19-i*4,1,INK)
		c.box(x-8+2*i,107-i,7-i,1,"9d7753")
	c.box(x,101,1,4,"2b2020")
	c.box(x-1,101,3,2,"ae7851")
	light(c,x,115,48,49,Color(1.,.63,.22,.42+sin(t*3+x)*.025))
	light(c,x,115,16,19,"ffc95788")

func grille(c):
	c.box(278,181,132,6,"111e2c")
	c.box(278,181,132,2,"7f7670")
	for side in [-1,1]:
		var x=344+side*32
		c.box(x-32,141,64,40,"101f2d90")
		for j in 9:
			var a=x-28+7*j
			var high=131+roundi(pow((a-344)/65.,2)*9)
			c.box(a-1,high,3,35,INK)
			c.box(a,high,1,30,"50606a")
			c.box(a-2,high-1,5,2,INK)
			c.box(a-1,high-3,3,2,"493c36")
			c.box(a,high-5,1,5,"d6a667")
			c.box(a,high-6,1,1,"ffe4a1")
			if j<8:
				c.line(a,high+9,a+4,high+14,"8e7859")
				c.line(a+4,high+14,a+7,high+9,"8e7859")
		for y in [145,161,178]:
			c.box(x-33,y,66,3,INK)
			c.box(x-32,y,64,1,"55616a")
		for i in 4:
			c.box(x-31+i*16,164,15,14,"1e3443")
			c.box(x-30+i*16,165,13,11,"354955")
			c.box(x-29+i*16,166,12,10,"142634")
		c.box(342+side*3,130,5,51,INK)
		c.box(343+side*3,130,1,49,"666461")
		c.box(343+side*5,151,3,8,"b48247")
		c.box(344+side*5,152,1,6,"ffe199")
	for i in range(-65,66):
		var top=135+roundi(pow(i/65.,2)*9)
		c.box(344+i,top,1,4,INK)
		c.box(344+i,top,1,1,"baa06e")

func yard(c,t):
	for i in 42:c.box(0,51+i*3,640,3,Color("111c38").lerp(Color("976064"),i/42.))
	for i in 29:
		var h=52+(i*67)%29
		c.box(i*23,187-h,24,h,"243452")
		c.box(i*23+4,191-h,4,5,"d6a473")
	for i in 16:
		tile(c,Plants,0,i*47,178,91,112+i*17%36,"304963")
	tile(c,Homes,5,111,178,162,150,"8296b0")
	tile(c,Homes,1,515,178,148,156,"7787a0")
	tile(c,Homes,4,345,190,222,174,"8799b4")
	for x in [130,336,365,500]:light(c,x,109,40,46,"ffc16e59")
	for side in [-1,1]:
		var base=0 if side<0 else 417
		var wide=272 if side<0 else 220
		c.box(base,138,wide,49,"192535")
		c.box(base,141,wide,37,"435161")
		for j in 8:
			for i in 16:
				var px=base+i*16+8*(j%2)
				if px+15>base+wide:continue
				c.box(px,143+j*4,15,3,"63707d" if (i+j)%4 else "566677")
		c.box(base,137,wide,2,"968579")
		c.box(base,141,wide,2,"2c343f")
		c.box(base,178,wide,2,"516070")
		for i in 6:tile(c,Plants,5,base+i*42+16,145,55,42,"789272")
	for tree in [[50,0,111,144],[174,3,124,162],[497,0,143,169],[585,2,118,145]]:
		light(c,tree[0],191,66,9,"080d1ac0")
		tile(c,Plants,tree[1],tree[0],193,tree[2],tree[3],"586c8b")
	light(c,345,148,70,51,"f9a95249")
	grille(c)
	c.box(0,63,640,122,"121e4240")
	for x in [268,420]:pier(c,x,t)
	# Tin mailbox with inset slot, brass latch and a folded note.
	c.box(247,146,24,19,INK)
	c.box(248,147,22,16,"813c39")
	c.box(248,147,20,14,"bd5240")
	c.box(251,150,14,3,"43212a")
	c.box(254,150,8,2,"f7d693")
	c.box(246,145,25,3,"442b2d")
	c.box(247,145,23,1,"f3915d")
	c.box(257,157,3,3,"e3a352")
	c.box(258,158,1,2,INK)
	for x in [61,155,188,474,521,574]:
		light(c,x,191,52,10,"080e1dca")
		tile(c,Plants,4,x,197,63,41,"5c7691")
		tile(c,Plants,9 if x%2 else 8,x-14,198,25,23,"b9ada5")
	for x in [113,227,454,580]:
		light(c,x,191,30,5,"05091acc")
		tile(c,Props,10 if x in [227,580] else 9,x,193,42,53,"bbb0b0")
		tile(c,Plants,6 if x<300 else 14,x+19 if x<300 else x-16,194,35,31,"8094a0")
	for x in [260,421]:
		light(c,x,179,67,77,"ffa84820")

func draw(c,t):
	var focus=344.-84.*(1.-smoothstep(.7,6.1,t))
	c.draw_set_transform(Vector2(688-roundf(3*focus),-180),0,Vector2(3,3))
	lane(c)
	yard(c,t)
	for i in 13:
		var a=maxf(0.,sin(t*1.7+i*14.))*.67
		var x=roundf(207+i*37%270+sin(i+t)*4)
		var y=roundf(138+i*13%50+cos(i+t)*3)
		c.box(x,y,1,1,Color(1.,.88,.46,a))
		light(c,x,y,5,5,Color(.95,.83,.36,a*.28))
	c.box(0,65,640,190,"09193e35")
	for x in [268,420]:
		light(c,x,131,76,81,"ff9f4228")
		light(c,x,191,79,17,"ffac5d37")
	light(c,344,221,68,21,"fbc6761c")
	c.handoff.exchange(c,t)
	for x in [32,71,126,559,606]:
		tile(c,Plants,5,x,276,94,79,"3e5267")
	c.draw_set_transform(Vector2.ZERO,0,Vector2(2,2))
