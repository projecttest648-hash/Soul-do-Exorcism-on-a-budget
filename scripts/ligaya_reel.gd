extends "res://scripts/bayan_art.gd"
## 244 x 88 projection, also used for the small live previews behind the curtain.
var number=0
var elapsed=0.0
var tick=0.0
var story=false

func _process(dt):
	tick+=dt
	if tick>=.08:
		elapsed+=tick
		tick=0.0
		queue_redraw()

func _draw():
	var sky=["553e60","203953","193453","442651"][number]
	var horizon=["ea8754","467083","397e86","c55557"][number]
	for j in 15:
		r(0,j*4,244,4,Color(sky).lerp(Color(horizon),j/14.0))
	for i in 27:
		r(posmod(i*29,239),4+posmod(i*37,34),1,1,"fff7bc" if i%5==0 else "ece9f385")
	var sun=[177,63,168,58][number]
	for radius in [20,16,13]:oval(sun,26,radius,radius,"ffeead10")
	oval(sun,26,10,10,"ffda88" if number==0 else "eaeec0")
	for j in 41:
		var x=j*6
		var h=5+posmod(j*31,14)
		r(x,58-h,mini(6,244-x),h,"253451")
		if j%2==0:r(x+1,60-h,2,1,"f9b570")
	r(0,57,244,31,"192d46")
	for j in 56:
		var y=58+j%29
		var dx=roundi(4*sin(elapsed*1.9+j))
		r(posmod(j*73+dx,231),y,2+j%9,1,"396580")
		if j%3==0:r(sun-12+posmod(j*13,23)+dx,y,4+j%7,1,"edb570" if number==0 else "92c3c3")
	match number:
		0:river()
		1:train()
		2:beacon()
		3:wheel()
	r(0,86,244,2,"0c1521")

func river():
	for x in [16,54,93]:
		r(x,41,32,20,"172133")
		for j in 6:r(x-3+j*2,41-j,38-4*j,1,"131d2f")
		for j in 4:
			r(x+2+j*8,45,5,6,"ffa362" if j%2==0 else "c67151")
			r(x+2+j*8,48,5,1,"442e38")
			r(x+2+j*8,60,2,6,"131e31")
	for j in 11:r(0,68+j*2,125+j*3,2,"101b30")
	r(102,57,3,17,"2b1b28")
	oval(102,49,3,4,"1c1d2a")
	r(98,53,9,14,"311f32")
	for j in 7:r(89+j*2,48-j,27-j*4,1,"d55348")
	for i in 50:r(posmod(i*19,244),posmod(i*17+int(elapsed*53),82),1,4,"bbddfc60")

func train():
	r(0,54,244,32,"121c2d")
	var shift=posmod(int(elapsed*25),64)
	for j in 5:
		var dx=j*64-shift
		var a=maxi(0,dx)
		var b=mini(244,dx+62)
		if b<=a:continue
		r(a,34,b-a,27,"a2abb2")
		r(a,33,b-a,3,"405361")
		r(a,53,b-a,6,"2b8587")
		r(a,56,b-a,1,"eed397")
		for i in 5:
			var wx=dx+3+i*12
			if wx<0 or wx>235:continue
			frame(wx,39,9,11,"efbe80")
			r(wx+1,43,7,1,"766057")
			if i%2==0:r(wx+3,46,3,4,"53454b")
	for y in [64,70,79]:r(0,y,244,2,"364350")
	for x in [22,211]:
		r(x,14,3,68,"101929")
		r(x-7,17,18,2,"101929")
		oval(x,25,7,7,"fde38a20")
		r(x-2,22,6,4,"ffe092")

func beacon():
	for j in 11:r(0,56+j*3,75+5*j,3,"102138")
	for j in 10:r(44-int(j*.5),20+j*4,11+j,4,"efcf9b" if j%4<2 else "aa4941")
	frame(41,13,17,11,"e8a24e")
	r(39,22,21,2,"302239")
	for j in 6:r(40+j,12-j,19-2*j,1,"331f33")
	var pulse=sin(elapsed*1.72)
	if not story or elapsed<10 or elapsed>=15:
		draw_colored_polygon(PackedVector2Array([Vector2(50,17),Vector2(238,27+pulse*16),Vector2(238,57+pulse*16)]),Color("ffefaf38"))
		oval(49,17,4,3,"fffaad")
	var x=roundi(181+21*sin(elapsed*.42))
	var y=69+roundi(sin(elapsed*2))
	for j in 5:r(x-18+j*2,y+j,36-4*j,1,"0d1827")
	r(x-7,y-9,16,9,"402e36")
	r(x-9,y-11,20,3,"ad6554")
	for j in 3:r(x-5+j*5,y-7,3,4,"ffc65b")
	r(x+8,y-18,1,9,"3f303a")
	if story and elapsed>=15:
		oval(x+9,y-16,7,7,"8effe350")
		r(x+7,y-19,4,6,"bfffe7")
		for j in 5:r(x+posmod(3*j,9),77+2*j,4,1,"9ae4c1")
		if fposmod(elapsed,1.9)<1.2:
			for dx in [-8,8]:
				oval(x+dx,80,5,4,"54eef451")
				oval(x+dx,80,2,1,"c2fbe3")

func wheel():
	var hub=Vector2(151,38)
	for j in [-1,1]:
		draw_line(hub,Vector2(151+22*j,82),Color("10172d"),4)
	for rad in [29,32]:
		draw_arc(hub,rad,0,TAU,44,Color("181a34"),2)
	for j in 12:
		var point=(hub+Vector2.from_angle(j*TAU/12+elapsed*.33)*31).round()
		draw_line(hub,point,Color("202337"),1)
		r(point.x-1,point.y,2,4,"161e34")
		frame(point.x-4,point.y+3,9,7,["c55458","b88049","1d6a77"][j%3])
		r(point.x-2,point.y+4,5,2,"ffdf84" if not story or elapsed<10 or j==2 else "463648")
	oval(151,38,5,5,"e88449")
	oval(151,38,2,2,"ffdc8e")
	for i in 5:
		var x=24+i*40
		r(x-15,72,32,14,"1d172b")
		for j in 10:r(x-18+j,72-j,36-j*2,1,"ae4346" if i%2 else "365771")
		for j in 5:r(x-14+j*6,72,2,2,"fbcb66")
	if story and elapsed>=15:
		for x in [80,89]:
			oval(x,71,3,3,"111c29")
			r(x-3,74,7,12,"111c29")
