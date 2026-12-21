extends Control
# A small, live reconstruction of the evidence. The text remains usable without audio or motion.
const GOLD=Color("efc474")
const MINT=Color("84d4bc")
const IVORY=Color("eee4bf")
const DIM=Color("417071")
const INK=Color("0a1b29")
var b
var id
var progress
var stop
var pulse=-1
var sprites
var jeep
var elapsed=0.
var tick=0.
func setup(owner):
	b=owner
	id=b.puzzle
	progress=b.progress.duplicate()
	stop=b.stop
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	custom_minimum_size.y=96
	clip_contents=true
	texture_filter=TEXTURE_FILTER_NEAREST
	sprites=preload("res://scripts/human_walk.gd").SHEET
	if id==1:jeep=b.g.world.atlas(b.g.world.STREET_PROPS,3)
	set_process(not b.v.prefs.low and id in [1,4,11,15,17,18])
func _process(dt):
	elapsed+=dt
	if elapsed-tick>.08:
		tick=elapsed
		queue_redraw()
func block(x,y,w,h,c):draw_rect(Rect2(roundf(x),roundf(y),w,h),c)
func disk(x,y,r,c):draw_circle(Vector2(x,y),r,c)
func line(x,y,x1,y1,c,w=2):draw_line(Vector2(x,y),Vector2(x1,y1),c,w)
func label(x,y,s,c=IVORY,font=16,w=140):
	draw_string(ThemeDB.fallback_font,Vector2(x-w*.5,y),str(s),HORIZONTAL_ALIGNMENT_CENTER,w,font,c)
func sheet(x,w,c):
	block(x-w*.5+4,19,w,66,Color("040d16"))
	block(x-w*.5,14,w,66,c)
	block(x-w*.5+5,19,w-10,2,Color(INK,.33))
	block(x-w*.5+5,73,w-10,2,Color(INK,.33))
func dial(x,minutes,c):
	disk(x,47,35,c)
	disk(x,47,32,INK)
	for i in 12:
		var v=Vector2.UP.rotated(i*TAU/12.)
		draw_line(Vector2(x,47)+v*25,Vector2(x,47)+v*29,DIM,2)
	for angle in [minutes*TAU/720.,minutes*TAU/60.]:
		draw_line(Vector2(x,47),Vector2(x,47)+Vector2.UP.rotated(angle)*(17 if angle==minutes*TAU/720. else 24),c,3)
	disk(x,47,3,IVORY)
func person(x,n,small=false):
	var s=52 if small else 68
	draw_texture_rect_region(sprites,Rect2(x-s*.5,78-s,s,s),Rect2(64,256*n,64,64))
func _draw():
	block(0,0,size.x,96,Color("081923"))
	for j in 6:block(0,7+j*16,size.x,1,Color(DIM,.12))
	for k in range(8,int(size.x),22):block(k,0,11,2,DIM);block(k,94,11,2,DIM)
	draw_set_transform(Vector2(roundf(size.x*.5),0))
	var n=progress.size()
	match id:
		0,8:
			for i in 2:
				var x=i*210-105
				sheet(x,175,IVORY if i==0 else Color("9fb8bb"))
				label(x,43,["2   ×   ₱18","₱54"][i] if id==0 else ["1962","1967"][i],INK,18)
				if id==0:
					for j in range(2+i):
						disk(x-11*(1+i)+22*j,59,9,Color("b87332"))
						disk(x-11*(1+i)+22*j-2,57,7,GOLD)
						block(x-11*(1+i)+22*j,47,6,4,DIM)
				else:label(x,66,["C. Reyes","E. Reyes"][i],DIM)
		1:
			block(-300,57,600,4,DIM)
			for i in 4:
				var x=i*200-300
				disk(x,59,7,GOLD if i==stop else MINT)
				label(x,84,b.p(b.Files.FILES[id][1][i]),GOLD if i==stop else IVORY,14)
			draw_texture_rect(jeep,Rect2(stop*200-346,5+roundf(sin(elapsed*5)),92,52),false)
		2:
			for i in 3:
				var x=i*160-160
				var door=(i+n)%3
				block(x-31,11,62,74,DIM)
				block(x-27,15,54,70,Color("2b3b44"))
				if door==0:
					for k in 4:block(x-18+20*(k%2),22+18*floori(k/2.),16,15,MINT)
				elif door==1:
					disk(x,36,17,IVORY);disk(x,36,14,DIM)
					line(x-8,42,x+5,28,MINT,3)
				else:
					disk(x,38,17,IVORY);line(x,38,x,25,INK);line(x,38,x+10,43,INK)
				block(x+14,65,6,4,GOLD)
		3,7:
			for i in 3:
				var x=i*124-124
				sheet(x,94,IVORY if i<n or id==7 else DIM)
				block(x-39,20,78,53,Color("233643"))
				if id==7:person(x,[6,7,2][i],i==1)
				elif i<n:person(x,[0,4,6][progress[i]],progress[i]==2)
				else:label(x,55,"?",DIM,23)
		4,18:
			for j in 5:block(-304,25+j*11,608,1,DIM)
			var order=b.Files.FILES[id][2]
			for i in order.size():
				var x=(i-(order.size()-1)*.5)*124
				var y=65-["Do","Mi","Sol"].find(b.Files.FILES[id][1][order[i]])*13
				var c=GOLD if i==pulse else (MINT if i<n else IVORY)
				if i==pulse:disk(x,y,19+sin(14*elapsed)*3,Color(c,.17))
				disk(x,y,8,c);block(x+6,y-26,3,26,c);block(x+6,y-26,13,4,c)
		5,6,11:
			var minute={5:705,6:700,11:710}[id]
			if n>0:minute+=12 if id==6 else 5
			dial(-97,minute,GOLD)
			if id==11:
				for k in 3:
					var x=34+32*k
					block(x,41,18,38,IVORY)
					block(x+8,34,2,8,DIM)
					if k<=n:
						disk(x+9,28,14+sin(elapsed*4),Color(GOLD,.13))
						block(x+6,23,6,12,GOLD);block(x+8,17,3,8,IVORY)
			else:
				sheet(65,179,MINT if id==5 else IVORY)
				label(65,49,"17-B" if id==5 else ("23:40" if n==0 else "23:52"),INK,22)
				for k in 32:block(-2+4*k,56,1+k%3,12,INK)
		9,19:
			for i in 3:
				var x=(i-1)*175
				if i<2:block(x+60,45,55,2,DIM)
				sheet(x,120,IVORY if i<n else Color("23404c"))
				label(x,53,b.p(b.Files.FILES[id][1][progress[i]]) if i<n else "%02d"%(i+1),INK if i<n else MINT,16,116)
		10,12:
			for i in 4:
				var x=(i-1.5)*117
				var c=GOLD if id==10 else MINT
				disk(x,47,31,c);disk(x,47,27,INK);disk(x,47,24,c if i in progress else Color("1c3441"))
				label(x,53,b.Files.FILES[id][1][i],INK if i in progress else IVORY,16)
		13,17:
			var cap=18 if id==13 else 8
			var current=6 if id==13 else (8 if n==0 else 3)
			for i in cap:
				var w=396./cap
				block(-198+w*i,33,w-2,34,DIM)
				if i<current:block(-198+w*i,35+floori(2*sin(i+3*elapsed)),w-2,30,GOLD if id==13 else MINT)
			label(-235,55,current,GOLD,22)
			label(235,55,cap,IVORY,22)
		14:
			for i in 42:
				var x=(i%14)*28-182
				var y=floori(i/14.)*26+15
				var c=MINT if i<33 else (GOLD if n>0 and i<37 else DIM)
				disk(x,y+3,5,c);block(x-8,y+10,16,7,c)
		15:
			for k in 9:
				var x=(k-4)*51
				var w=40 if k in [3,4,5] else 15
				var c=GOLD if k<3*n else MINT
				if floori(elapsed*3)%11==k:disk(x,48,25,Color(c,.18))
				block(x-w*.5,42,w,12,c)
		16:
			for i in 3:
				var x=160*(i-1)
				var c=[Color("e3efea"),Color("c98c53"),Color("81949e")][i]
				disk(x-33,46,19,c);disk(x-33,46,11,INK)
				block(x-16,42,61,9,c)
				for j in range(2+i):block(x+37-j*11,48,7,8+j*2,c)
				if i in progress:block(x-51,78,102,2,GOLD)
