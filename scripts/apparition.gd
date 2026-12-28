extends Node2D
var variant=0
var timer=0.0
const DARK=Color("#131326")
const LIT=Color("#bfede1")
const Himay=preload("res://scripts/himay.gd")
var mist
var progress:=0.
var instant:=false
var leaving:=false
var initial:=1.
var duration:=Himay.FALL

func _ready():
	if variant<6:
		mist=Himay.new()
		add_child(mist)
		mist.configure(variant+6,48)
		visibility_changed.connect(restart)
		restart()

func restart():
	if not visible or not mist:return
	timer=0.
	progress=1. if instant else 0.
	leaving=false
	mist.pose(0.,progress,false)

func vanish(seconds:=Himay.FALL):
	if not visible or leaving:return
	duration=seconds
	initial=progress
	timer=0.
	leaving=true

func _process(dt):
	if not visible:return
	var frame=int(timer*24)
	timer+=dt
	if mist:
		if leaving:
			progress=initial*(1.-smoothstep(0.,duration,timer))
			if timer>=duration:hide()
		else:progress=1. if instant else smoothstep(0.,Himay.RISE,timer)
		mist.pose(mist.age+dt,progress,leaving)
		return
	if int(timer*24)!=frame:queue_redraw()
func b(x,y,w,h,c):draw_rect(Rect2(round(x),round(y),w,h),c)
func _draw():
	if variant>=7:
		memory(variant-7)
		return
	if variant<6:return
	var wave=round(sin(timer*3)*2)
	for i in 9:draw_circle(Vector2(0,-17),43-i*4,Color(.2,.97,.82,.042) if variant==6 else Color(.32,.78,.91,.052))
	if variant==6:
		b(-14,-37,28,38,DARK)
		b(-12,-35,24,33,Color("#497074"))
		for x in [-10,1]:
			b(x,-33,9,30,Color("#284653"))
			for y in range(-30,-21,3):b(x+1,y,7,1,Color("#78ae9e"))
		for x in [-4,2]:b(x,-16,2,4,Color("#edc36d"))
		b(-16,-38,32,3,LIT)
		for i in 5:b(i-5,-50+wave+i,10-2*i,1,LIT)
		for x in [-14,13]:b(x,-35,1,34,Color("#78cab9"))
		b(-9,-2,18,1,LIT)
		b(-4,-19,8,2,LIT)
		return
# Wide pixel-art vignettes for the statements that open a case.
func memory(chapter):
	var sea=Color("#1d4d5c")
	var light=Color("#ffcf80")
	var night=Color("#0e1b31")
	var teal=Color("#408581")
	var rust=Color("#a85138")
	b(0,0,360,74,night)
	for i in 8:b(0,4+i*7,360,7,night.lerp(sea,.113*i))
	var shift=int(timer*6)%380
	for i in 38:b(posmod(i*119-shift,360),i*17%33,1,1,LIT)
	draw_circle(Vector2(295,19),10,Color("#f3cb91"))
	draw_circle(Vector2(290,16),9,Color("#112539"))
	for j in 22:
		var h=12+posmod(j*31,17)
		var x=18*j-10
		b(x,56-h,19,h,night)
		for m in 3:
			if (m+j)%3==0:b(x+3+5*m,60-h,3,4,light.darkened(.3))
	b(0,56,360,18,sea.darkened(.4))
	for i in 31:b(posmod(i*61+shift,360),57+i*7%16,4+i%9,1,teal)
	var wave=round(sin(timer*3)*2)
	match chapter:
		0:
			b(119,7,116,54,DARK)
			b(122,10,110,48,LIT.darkened(.12+.06*sin(timer*18)))
			for x in [97,116,231,249]:
				b(x,3,16,58,rust)
				for i in 3:b(x+i*6,4,2,54,rust.darkened(.33))
			var p=146+round(sin(timer*.84)*21)
			draw_circle(Vector2(p,32),7,DARK)
			b(p-5,37,11,20,DARK)
			for x in range(103,267,16):b(x,60,13,14,DARK)
		1:
			b(130,4,90,65,DARK)
			b(134,8,82,61,teal)
			b(141,10,68,59,sea)
			b(151,13,48,18,night)
			draw_string(ThemeDB.fallback_font,Vector2(151,28),"13",HORIZONTAL_ALIGNMENT_CENTER,48,15,LIT)
			for j in 220:b(64+j,53+sin(j*.05+timer*3)*4,2,2,Color("#f6655b"))
		2:
			var x=140+round(sin(timer*.51)*22)
			for j in 9:b(x+j*2,51+j+wave,94-4*j,1,light if j==0 else rust)
			b(x+31,20+wave,2,32,DARK)
			for j in 24:b(x+33,22+j+wave,j*1.48,1,LIT)
			b(x+56,42+wave,6,8,light)
		3:
			var x=posmod(int(timer*39),490)-100
			b(x,31,96,29,rust)
			b(x+89,42,16,17,teal)
			b(x-3,27,98,6,light)
			for j in 6:b(x+5+14*j,34,11,10,night)
			b(x,49,105,3,light)
			for j in [16,82]:
				draw_circle(Vector2(x+j,60),9,DARK)
				draw_circle(Vector2(x+j,60),4,LIT)
			for j in 41:b(x+105+j,49-j*.28,1,4+j*.65,Color(1,.8,.45,.3))
		4:
			b(140,30,83,35,Color("#b37853"))
			for j in 26:b(131+j*2,31-j,100-j*4,1,rust if j%4 else DARK)
			for x in [148,198]:b(x,37,15,13,light)
			b(172,35,17,30,DARK)
			for j in 6:b(141+j*16,55,4,13,night)
			b(138,56,89,3,night)
			for j in 8:draw_circle(Vector2(109+j*20,43+sin(timer*2+j)*9),1.5,light)
		_:
			b(132,19+wave,96,49,DARK)
			for j in 44:
				b(137+j,20+j*.59+wave,1,2,light)
				b(223-j,20+j*.59+wave,1,2,light)
			draw_circle(Vector2(180,44+wave),7,rust)
			draw_circle(Vector2(180,44+wave),3,light)
	for i in [0,72]:b(0,i,360,2,DARK)
