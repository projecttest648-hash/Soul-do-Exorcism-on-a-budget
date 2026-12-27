extends Node2D
## Hospital props in 688 x 384 world pixels. Negative Y is above the floor contact.
const INK="283442"
const PORCELAIN="e4eee7"
const SHADOW="8ba6ae"
var kind:String
var variant:int

static func put(w,what:String,x:int,y:int,width:int=0,depth:int=0,style:int=0):
	var prop=new()
	prop.kind=what
	prop.variant=style
	prop.position=Vector2(x,y)
	prop.name=what.capitalize().replace(" ","")
	prop.z_index=y if width else -2
	w.add_child(prop,true)
	if width:
		w.solids.append(Rect2(x-width*.5,y-depth,width,depth+1))
		w.contact_shadow(Vector2(x,y-1),Vector2(width*.62,4),.26)
	return prop

func _draw():
	match kind:
		"dispenser":cooler()
		"orchid":orchid()
		"landscape":landscape()
		"exam":exam_table()
		"certificate":certificate()
		"lightbox":lightbox()
		"coat":white_coat()

func r(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))

func box(x,y,w,h,fill,edge=INK):
	r(x,y,w,h,edge)
	r(x+1,y+1,w-2,h-2,fill)

# The coat follows the four facing rows of the human walk sheet.
static func equip_doctor(sprite):
	var coat=new()
	coat.kind="coat"
	sprite.add_child(coat)
	sprite.frame_changed.connect(coat.face_doctor)
	coat.face_doctor()

func face_doctor():
	var sprite=get_parent()
	variant=floori((sprite.frame-sprite.first_frame)/4.)
	queue_redraw()

func white_coat():
	if variant==3:
		box(-8,-27,16,19,"d8e8e9","78989c")
		r(-6,-26,12,3,"f9ffef")
		r(-1,-22,2,13,"aec6c9")
		r(-7,-16,14,2,"f2f9f4")
		return
	if variant in [1,2]:
		var sign_x=-1 if variant==1 else 1
		box(-6,-26,12,18,"e4f0ec","77949f")
		r(-4,-25,8,2,"fffbe9")
		r(-2,-22,4,6,"b8d3d0")
		r(sign_x*5,-25,1,12,INK)
		r(sign_x*5-1,-15,3,3,"3d6372")
		r(sign_x*5,-14,1,1,"e7f0cc")
		return
	r(-8,-27,16,18,"acc5c4")
	r(-7,-27,14,17,"e6f1e8")
	r(-3,-27,6,18,"397a7c")
	for side in [-1,1]:
		r(5*side,-27,2,8,"faf7e7")
		r(4*side,-26,1,7,"304257")
		r(3*side,-20,1,3,"304257")
		r(2*side,-18,1,2,"304257")
		r(3*side,-26,1,2,"a8c2c3")
	r(-2,-17,5,1,"304257")
	r(0,-16,1,4,"304257")
	r(-1,-13,3,3,"24384a")
	r(0,-12,1,1,"e4dfbe")
	r(4,-18,4,4,"608596")
	r(4,-17,4,2,"fffadd")
	r(5,-17,2,1,"bd5d57")

func cooler():
	# White cabinet, inset drip tray, two taps and louvred service panel.
	r(-10,-2,20,2,INK)
	box(-11,-34,22,33,SHADOW)
	r(-10,-33,17,29,PORCELAIN)
	r(-9,-32,1,27,"fffff2")
	r(8,-31,1,26,"c1d1cf")
	box(-8,-30,15,14,"546c78")
	r(-7,-28,13,10,"405564")
	r(-6,-20,11,2,"68828c")
	for x in [-6,1]:
		r(x,-30,5,6,INK)
		r(x+1,-29,3,3,"eb785b" if x<0 else "64bded")
		r(x+2,-26,2,3,PORCELAIN)
	r(-8,-17,15,1,"b7cacc")
	for x in range(-6,7,3):r(x,-18,1,1,INK)
	r(-10,-15,17,1,SHADOW)
	r(-4,-13,7,2,"5297a2")
	for y in [-9,-7,-5]:r(-6,y,11,1,SHADOW)
	# Inverted refill jug with visible water line, glass ribs and a socket.
	box(-6,-38,12,5,"557a93")
	r(-8,-52,16,14,INK)
	r(-6,-54,12,18,INK)
	r(-5,-53,10,16,"4f92bc")
	r(-7,-51,14,12,"83c2d3")
	r(-6,-47,12,8,"3479aa")
	r(-6,-47,12,1,"d0f6f3")
	r(4,-50,2,11,"35658f")
	for y in [-50,-42]:
		r(-7,y,14,1,"a3dbea")
		r(-7,y+1,14,1,"386f9b")
	r(-5,-51,2,7,"caeeec")
	r(-5,-43,1,4,"8ccee6")
	r(-3,-52,5,1,"e3faf2")
	r(-10,-34,20,1,INK)
	r(-9,-33,18,1,"fffdf0")

func orchid():
	# Broad leaves, arched flowering stems, glazed ceramic pot.
	var palette=[["994353","dd6871","ffb697"],["834366","cf6797","ffc6d8"],["b57036","efab4e","ffe69a"]][variant%3]
	for side in [-1,1]:
		for i in 12:
			var x=side*(i-1)
			var y=-13-mini(i,6)+maxi(i-8,0)
			r(x,y,2,4,"254d45")
			r(x,y,1,2,"6da45e" if side<0 else "548c58")
		for i in 7:
			r(side*i,-13-i*2,3,5,"244739")
			r(side*i+1,-13-i*2,1,3,"8bb958")
	for i in 21:
		r(-2-floori(i*.18),-12-i,2,1,"325943")
		r(1+floori(i*.31),-10-i,1,1,"35573c")
	for flower in [Vector2(-10,-28),Vector2(3,-27),Vector2(9,-31),Vector2(-4,-34)]:
		var x=flower.x
		var y=flower.y
		r(x-4,y-1,9,4,palette[0])
		r(x-2,y-4,5,9,palette[0])
		r(x-3,y-1,7,3,palette[1])
		r(x-1,y-3,3,7,palette[1])
		r(x-3,y-1,2,1,palette[2])
		r(x-1,y-3,2,2,palette[2])
		r(x,y,2,2,"ffe390")
	box(-7,-12,14,11,"bacdc6")
	r(-5,-11,8,9,"f4efd7")
	r(-6,-6,12,2,"43848b")
	r(-5,-6,2,2,"96c5c5")
	box(-9,-14,18,4,"669397")
	r(-7,-13,10,1,"b7dfd6")
	r(-5,-2,10,2,INK)

func frame(w,h):
	var x=-floori(w*.5)
	r(x+2,2,w,h,"10192363")
	box(x,0,w,h,"9f613e","2e2525")
	r(x+1,1,w-2,1,"f0bf77")
	r(x+1,2,1,h-4,"ce945b")
	box(x+3,3,w-6,h-6,"f2e6c1","543830")

func landscape():
	frame(44,30)
	var dusk=variant%2==1
	r(-16,6,32,18,"ec966b" if dusk else "72b4c9")
	r(-16,12,32,4,"ffcd89" if dusk else "c8ddcb")
	r(6,8,4,6,"fff0a6")
	r(5,9,6,4,"fff0a6")
	r(-12,9,9,1,"fff4da")
	r(-9,8,4,1,"fff4da")
	for i in 32:
		var h=maxi(0,8-floori(abs(i-(21 if dusk else 10))*.75))
		r(i-16,17-h,1,h,"506078" if dusk else "438389")
		var near_h=maxi(0,6-floori(abs(i-4)*.5))
		r(i-16,17-near_h,1,near_h,"314652" if dusk else "376358")
	r(-16,17,32,7,"546285" if dusk else "28738a")
	for i in 3:
		r(4+i,17+i*2,7-i*2,1,"ffd693")
		r(-8+i*3,18+i*2,3,1,"9cc7d0")
	# A small banca with outriggers on the bay.
	r(-11,19,10,1,INK)
	r(-10,20,8,1,INK)
	r(-8,15,1,4,INK)
	r(-7,16,2,3,"fff5d3")
	r(-5,18,2,1,"fff5d3")

func certificate():
	frame(26,32)
	r(-7,7,14,2,"34767d")
	for i in 4:r(-7,12+i*2,14-i%2*4,1,"a5906f")
	r(-6,23,7,1,"3f4d5e")
	r(4,24,3,4,"aa5039")
	draw_circle(Vector2(5,23),3,Color("dfa54e"))
	r(4,22,2,1,"fff7bc")

func lightbox():
	box(-23,0,46,33,"c1d6d5")
	for x in [-20,1]:
		box(x,3,19,26,"244157")
		r(x+9,7,1,16,"a5d4df")
		for side in [-1,1]:
			for i in 5:
				var start=x+(3 if side<0 else 11)
				r(start,9+i*3,5,1,"86b5ca")
				r(start+(0 if side<0 else 4),10+i*3,1,1,"c6e6df")
		r(x+6,2,7,2,"7c9aa8")
	r(15,30,3,1,"448766")

func exam_table():
	for x in [-36,29]:box(x,-10,7,10,SHADOW)
	box(-39,-30,78,24,SHADOW)
	for x in [-37,-12,13]:
		box(x,-24,24,16,PORCELAIN,"627983")
		r(x+7,-21,10,2,"566674")
	box(-42,-36,84,10,"427780")
	r(-40,-35,79,2,"87b6b6")
	r(-39,-33,15,1,"c8ebe0")
	box(-39,-41,22,9,"fffae4")
	r(-37,-35,18,2,"c7cec0")
	r(13,-35,19,12,"e8e3d1")
	r(15,-35,1,12,"b2cfce")
	r(29,-35,2,12,"b2cfce")
