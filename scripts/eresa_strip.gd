extends Control
## A notched brass room-key and a strip of ten capiz windows, one per case.
var done=0
const BRASS=Color("eeb96a")
const MINT=Color("86ddc8")
const INK=Color("0b1824")
const BLUE=Color("4987ba")
func box(x,y,w,h,c):
	draw_rect(Rect2(roundf(x),y,roundf(w),h),c)

func _draw():
	box(0,0,size.x,70,INK)
	box(0,69,size.x,1,Color("3b555e"))
	# Folded ribbon, pin and key.
	box(49,25,11,31,Color("254365"))
	box(46,25,10,25,BLUE)
	box(46,25,2,24,Color("88d1ed"))
	box(52,22,48,5,Color("936242"))
	box(52,21,48,3,BRASS)
	box(89,24,4,9,BRASS)
	box(96,24,4,6,BRASS)
	for i in 3:
		draw_circle(Vector2(41,24),[14,11,7][i],[Color("81553a"),BRASS,INK][i])
	box(35,13,10,2,Color("fff3b4"))
	box(47,21,11,6,BLUE)
	box(47,21,11,2,Color("93d4fb"))
	box(119,8,1,54,Color("314756"))
	var spacing=(size.x-143)/10.0
	for i in 10:
		var px=roundf(131+(i+.5)*spacing)
		var c=MINT if i<done else (BRASS if i==done else Color("425864"))
		if i<=done:
			for j in 4:draw_circle(Vector2(px,25),14+j*4,Color(c,.04))
		box(px-12,16,24,21,Color("233544"))
		box(px-14,13,28,3,c)
		box(px-14,36,28,3,c)
		box(px-10,10,20,3,c.darkened(.35))
		for row in 2:
			for k in 3:box(px-10+k*7,18+row*9,6,7,c if i<=done else c.darkened(.36))
		draw_string(ThemeDB.fallback_font,Vector2(px-20,59),"%03d"%(51+i),HORIZONTAL_ALIGNMENT_CENTER,40,14,c.lightened(.18))
