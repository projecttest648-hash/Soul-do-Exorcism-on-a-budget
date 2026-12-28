extends Node2D
## Accessories on the same pixel grid as the bed. Their base is the sorting origin.
var piece=""
var clock=0.
var state=0.
var number=0
var active=false
var ink="213042"
var white="e2f2ec"
var steel="759198"
var aqua="62dfcf"

static func put(w,key,x,y,z):
	var obj=new()
	obj.piece=key
	obj.position=Vector2(x,y)
	obj.z_index=z
	w.add_child(obj)
	return obj

func rect(x,y,b,h,tint):
	draw_rect(Rect2(x,y,b,h),Color(tint))

func box(x,y,b,h,tint):
	rect(x,y,b,h,ink)
	rect(x+1,y+1,b-2,h-2,tint)
	rect(x+2,y+1,b-4,1,white)

func caption(at,label,tint,size_px):
	draw_string(ThemeDB.fallback_font,at,label,HORIZONTAL_ALIGNMENT_CENTER,-1,size_px,Color(tint))

func _draw():
	match piece:
		"queue":
			box(-31,-14,62,28,"123947")
			rect(-28,-10,56,20,"0f2531")
			caption(Vector2(-23,5),"A %03d"%number,"ffdc89",13)
			rect(23,-4,3,8,aqua if active else steel)
		"oxygen":
			rect(-8,-3,18,4,"324a5066")
			var pipe=PackedVector2Array([Vector2(0,-45),Vector2(9,-44),Vector2(11,-28),Vector2(15,-18),Vector2(24,-17)])
			draw_polyline(pipe,Color(ink),3)
			draw_polyline(pipe,Color("9bc8c9"),1)
			box(-6,-37,13,33,"307777")
			box(-4,-40,9,6,"c2d9ce")
			rect(-3,-34,3,27,"75c0ad")
			rect(-5,-28,11,8,white)
			rect(-2,-26,4,4,"357679")
			rect(-2,-45,4,6,ink)
			draw_circle(Vector2(0,-45),5,Color(ink))
			draw_circle(Vector2(0,-45),3,Color(white))
			draw_line(Vector2(0,-45),Vector2(2,-47),Color("b9463b"),1)
			box(-9,-6,19,5,steel)
			for i in [-6,6]:rect(i-1,-2,4,3,ink)
		"rail":
			box(-64,-4,128,8,"6e8e93")
			for x in range(-58,62,10):rect(x,2,3,6,ink)
			var length=10+roundi(52*state)
			for side in [-1,1]:
				for x in length:
					var dx=(62-x)*side
					var sway=roundi(sin(float(x)*.38+state)*1.6)
					rect(dx,5,1,84+sway,["28565f","477f84","649e9e","74aeab","619999","508688","427b83","3c6e76"][x%8])
					rect(dx,14,1,5,"bbdbce")
					rect(dx,84+sway,1,2,"2e5968")
				rect((62-length)*side,5,2,84,ink)
		"chart":
			box(-12,-24,24,25,"b78156")
			rect(-9,-21,18,19,white)
			rect(-5,-25,10,5,ink)
			rect(-4,-24,8,3,steel)
			for i in 3:rect(-5,-16+4*i,10-i*2,1,"577283")
			rect(4,-8,3,4,"d48a64")
		"monitor":
			box(-23,-21,46,29,"486574")
			rect(-20,-18,40,19,"0d2c34")
			for x in 38:
				var phase=posmod(x-int(clock*16),26)
				var h=[0,-2,0,5,-6,2,0,-1][phase] if phase<8 else 0
				rect(x-19,-9+h,1,2,aqua)
			for x in 3:rect(3+5*x,3,3,2,aqua if x==1 else "f6cd7e")
		"microscope":
			box(-14,-5,30,5,steel)
			box(-4,-27,11,23,"b2cacc")
			draw_line(Vector2(-1,-25),Vector2(-10,-35),Color(ink),9)
			draw_line(Vector2(-1,-25),Vector2(-10,-35),Color(steel),6)
			rect(-14,-38,8,5,ink)
			rect(-14,-14,18,3,ink)
			rect(-11,-16,10,2,"95e9d0")
			draw_circle(Vector2(3,-16),5,Color(ink))
			draw_circle(Vector2(3,-16),3,Color(white))
		"tray":
			box(-27,-5,55,6,steel)
			for x in [-20,-6,8]:
				box(x,-18,8,14,white)
				rect(x+1,-10,6,4,"5799a6" if x<0 else "d5916b")
				rect(x,-20,8,3,"263e53")
		"xray":
			box(-28,-28,56,56,steel)
			rect(-24,-24,48,48,"17384b")
			for i in [-1,1]:
				var joint=Vector2(6*i,2)
				draw_line(joint,Vector2(12*i,-18),Color("a0c9d6"),4)
				draw_line(joint+Vector2(0,6),Vector2(9*i,20),Color("a0c9d6"),3)
				draw_circle(joint,4,Color("daeedf"))
				draw_circle(joint+Vector2(0,6),3,Color("b7d2df"))
			if active:rect(-18,1,10,2,"f3a059")
		"cctv":
			rect(-10,-8,21,4,ink)
			box(-7,-5,15,9,"50646c")
			rect(-2,0,5,6,ink)
			rect(-1,1,3,3,"f55845" if active else aqua)
