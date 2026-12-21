extends Control
## Small, unfiltered evidence studies at 2x. Characters and controls use the game's own theme.
const PAPER=Color("e5cf9e")
const BRASS=Color("e6b363")
const BLUE=Color("619bc4")
const INK=Color("101e29")
const MINT=Color("86e3c7")
const SHADE=Color("91694e")
const PEARL=Color("fff2d4")
const WOOD=Color("563840")
var case_id=0
var sequence=[]

func box(x,y,w,h,color):
	draw_rect(Rect2(x,y,w,h),color)

func label(x,y,content,color=INK):
	draw_string(ThemeDB.fallback_font,Vector2(x-20,y),content,HORIZONTAL_ALIGNMENT_CENTER,40,9,color)

func paper(x,y,w,h):
	box(x+2,y+2,w,h,WOOD)
	box(x,y,w,h,PAPER)
	box(x,y,w,1,PEARL)
	box(x+w-5,y,5,4,BRASS)
	for i in 3:box(x+4,y+6+4*i,w-10-3*(i%2),1,SHADE)

func _draw():
	draw_set_transform(Vector2(floorf(size.x*.5),0),0,Vector2(2,2))
	box(-166,0,332,46,Color("122936"))
	for side in [-1,1]:
		for n in 6:box(side*(158-3*n),21-n,1,3+n*2,Color("27424c"))
	match case_id:
		0:
			draw_circle(Vector2(0,36),5,SHADE)
			box(-3,4,6,8,BRASS)
			for i in 13:
				var w=7+roundi(7*pow(float(i)/12,3))
				box(-w,10+i*2,w*2,2,BRASS)
				box(-w,10+i*2,3,2,SHADE)
				box(w-5,10+i*2,2,2,PEARL)
			box(-17,33,34,3,SHADE)
			box(-16,32,32,2,PEARL)
			for i in 3:box(-60+i*16,22,12 if i==2 else 4,4,MINT if i<sequence.size() else PAPER)
			for i in 8:
				var pt=Vector2(35+i%4*16,15+floori(i/4.)*16)
				draw_circle(pt,7,BLUE)
				draw_circle(pt,5,PEARL)
				if i!=7:draw_circle(pt,3,SHADE)
		1:
			for i in 18:
				var y=roundi(6*sin(.33*i))
				box(-70+i*8,16+y,8,13,BLUE)
				box(-70+i*8,15+y,8,2,MINT)
				box(-70+i*8,28+y,8,2,Color("31567b"))
			for i in 3:label(-15+10*i,25+roundi(6*sin(.33*(7+i))),"LUZ"[i],PEARL)
			for i in 5:
				box(88+i*8,15+i%2*8,4,7,SHADE)
				box(88+i*8,23+i%2*8,3,2,SHADE)
		2:
			box(-92,4,184,38,WOOD)
			box(-88,6,176,3,SHADE)
			for j in 14:
				box(-84+j*12,11,11,27,BRASS if j in sequence else PAPER)
				box(-84+j*12,37,11,2,SHADE)
			for j in 13:
				if j%7 not in [2,6]:
					box(-76+j*12,11,7,17,INK)
					box(-75+j*12,25,5,1,BLUE)
		3:
			for i in 14:
				var w=55-i
				box(-w,9+i*2,w*2,2,BLUE.darkened(i*.022))
			for j in 3:label(-18+j*18,26,"ZUL"[j],PEARL)
			for x in [-55,50]:
				box(x,6,6,32,SHADE)
				box(x+1,7,2,30,BRASS)
			box(-56,6,112,3,BRASS)
			box(-57,37,114,3,BRASS)
		4:
			for j in 3:
				var x=-75+75*j
				paper(x-26,6,52,33)
				label(x,33,["21:00","20:00","17:10"][j])
				if j in sequence:draw_circle(Vector2(x+20,12),4,WOOD)
		5:
			for j in 8:
				var top=37-4*j
				box(-95+j*16,top,16,42-top,WOOD)
				box(-97+j*16,top-1,18,2,BRASS)
				box(-95+j*16,top+1,15,2,SHADE)
			draw_circle(Vector2(71,23),18,BRASS)
			draw_circle(Vector2(71,23),16,PAPER)
			for j in 12:draw_circle(Vector2(71,23)+Vector2(13,0).rotated(j*TAU/12),1,SHADE)
			draw_line(Vector2(71,23),Vector2(71,11),INK,2)
			draw_line(Vector2(71,23),Vector2(63,28),INK,2)
		6:
			for j in 7:
				var x=-108+j*36
				var stone=BLUE if j in [1,4] else PAPER
				box(x-12,14,24,22,stone)
				box(x-9,10,18,4,stone)
				box(x-6,8,12,2,stone)
				box(x-14,36,28,3,SHADE)
				label(x,28,"ACIMPRS"[j])
		7:
			paper(-60,5,120,35)
			box(-33,17,66,5,INK)
			draw_line(Vector2(-34,21),Vector2(36,16),INK,2)
			draw_circle(Vector2(35,30),7,Color("903b38"))
			label(35,33,"I",BRASS)
		8:
			draw_circle(Vector2(0,22),19,BRASS)
			draw_circle(Vector2(0,22),17,BLUE)
			for j in 3:
				draw_arc(Vector2(0,22),6+5*j,0,TAU,20,INK)
			box(-1,4,2,36,PEARL)
			box(-18,21,36,2,PEARL)
			for i in 3:label(-45 if i!=1 else 45,19+5*i,"W" if i!=1 else "E",MINT)
		9:
			for side in [-1,1]:
				for j in 4:
					var x=side*(32+j*14)
					var y=14-j*3
					box(x-3,y,7,37-y,PAPER)
					box(x-3,y,2,37-y,SHADE)
					box(x-1,y-4,3,5,BRASS)
					box(x,y-6,1,6,PEARL)
			box(-90,37,180,4,SHADE)
			box(-90,36,180,2,BRASS)
			draw_circle(Vector2(0,15),9,BRASS)
			draw_circle(Vector2(0,15),6,INK)
			box(-2,22,4,13,BRASS)
			box(2,29,5,4,BRASS)
