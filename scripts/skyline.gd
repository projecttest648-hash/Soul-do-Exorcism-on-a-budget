extends Node2D
## A 400 x 80 cut-paper skyline. Geometry stays in pixel space.
var chapter=0
var case_no=1
var depth=-1
var site=""
func rect(x,y,w,h,c):
	draw_rect(Rect2(roundf(x),roundf(y),w,h),Color(c))
func line(x,y,a,b,c):
	draw_line(Vector2(x,y),Vector2(a,b),Color(c),1)
func landmark():
	var ink="081629"
	var light="ffcc7e"
	var brick="442b40"
	if site in ["church","convent","eresa_chapel"]:
		rect(243,38,63,42,brick)
		for i in 19:rect(241+2*i,39-i,70-4*i,1,ink)
		rect(275,12,2,13,light)
		rect(271,15,10,2,light)
		for x in [248,258,287,297]:
			rect(x,46,5,13,ink)
			rect(x+1,48,3,8,light)
		rect(267,56,18,24,ink)
		draw_circle(Vector2(276,44),4,Color(light))
	elif site in ["hospital","police","tower","old","net","silangan","mall","call","cinema"]:
		rect(235,25,73,55,ink)
		rect(268,19,33,9,ink)
		for j in 3:
			for x in 8:
				rect(239+x*9,30+j*9,5,6,light if (x+2*j+case_no)%6==0 else "314764")
		rect(234,56,75,3,"bd7053")
		rect(253,59,36,21,"294258")
		for j in 4:rect(255+j*9,62,6,16,ink)
		if site=="hospital":
			rect(278,15,6,15,"fc7365")
			rect(273,20,16,5,"fc7365")
	elif site in ["pier","busport","terminal","avenida","bridge","bank"]:
		for x in [235,311]:rect(x,46,3,26,ink)
		rect(229,43,90,4,ink)
		for i in 4:rect(231+i*23,47,13,2,light)
		rect(246,56,48,11,brick)
		rect(242,64,56,7,ink)
		for j in 6:rect(248+j*7,58,5,5,light if j!=4 else "7d828d")
		for x in [252,287]:draw_circle(Vector2(x,71),4,Color(ink))
	elif site=="court":
		for x in range(244,382,6):rect(x,55,1,17,"536174")
		rect(244,54,138,2,ink)
		rect(235,29,3,44,ink)
		for i in 5:rect(226+i*4,27,3,4,light)
		rect(250,72,145,2,"c5855f")

func _draw():
	var colors=["993f50","427a87","99694d","735377","496899","55647c","2c7990","af5552","965239","587c8e"]
	var dusk=Color(colors[chapter])
	var night=Color("0c162b")
	if depth in [-1,0]:
		for i in 40:rect(0,i*2,400,2,night.lerp(dusk,i/39.))
		draw_circle(Vector2(279+case_no%6*11,28),14,Color("ffdda0"))
		for i in 19:rect(180+(i*87+case_no)%192,6+i*13%36,5+i*11%37,1,"f6ce9426")
	if depth in [-1,1]:
		for i in 29:
			var x=i*15-8
			var y=34+(i*7+case_no*3)%19
			rect(x,y,14+i%5,50,night.lerp(dusk,.48))
			for j in 4:rect(x+3+j*3,y+3+i%4,1,2,"f2cc8377")
	if depth in [-1,2]:
		for i in 11:
			var x=42*i-16
			var y=42+(i*17+case_no)%18
			rect(x,y,40,43,"142236")
			rect(x-2,y-2,43,3,"0e192e")
			for j in 5:rect(x+2+j*7,y+5,4,5,"d99255" if (i+j+case_no)%3==0 else "273d51")
		if chapter in [1,4,6,9]:
			rect(-12,61,424,22,"142a40")
			for i in 88:rect((i*29)%392,62+(i*7)%18,2+i%9,1,"f8c686aa" if i%6==0 else "406278")
			rect(288,46,2,21,"0d1526")
			rect(270,54,39,3,"0c192b")
			rect(274,57,3,9,"0c192b")
			rect(303,57,3,9,"0c192b")
			for i in 7:rect(263+i,65+i,55-i*2,1,"081428")
		elif chapter==5:
			rect(246,34,92,42,"0f1a2b")
			for i in 12:rect(235+i,34-i,114-2*i,1,"101426")
			for i in 8:rect(251+11*i,39,7,11,"f6b56c" if i==5 else "354556")
			for i in 4:rect(250+27*i,52,3,24,"354556")
		else:
			for x in [224,353]:
				rect(x,19,3,63,"0b1223")
				rect(x-8,22,18,2,"0b1223")
				for j in 9:
					var end=x+9*j
					line(end,23+sin(j*.35)*9,end+9,23+sin((j+1)*.35)*9,"071322")
			if chapter==0:
				rect(302,47,3,33,"070f1e")
				rect(296,40,15,13,"b98463")
				rect(298,42,11,9,"493c40")
				rect(300,49,11,2,"ea7648")
		if not site.is_empty():landmark()
		for i in 50:rect(i*8,0,8,80,Color(0.025,0.065,0.13,.95*clampf(1-i/33.,0.,1.)))
