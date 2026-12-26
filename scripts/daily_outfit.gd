extends RefCounted
## Modular civilian costumes, drawn on the same four-direction, 64px walk grid
## as the job sprites. A role keeps its own face, hair, skin tone and gait.
const INK := Color("#20191e")
const SOLE := Color("#392e31")
const WHITE := Color("#f8ecd7")
# Shirt, fabric in shadow, trim, bottoms, shadow, skin, skin in shadow.
const COLORS := {
	"Raketero": ["f1e4c9","bcae98","37657a","526e86","34485f","f3bc80","bc7950"],
	"Albularyo":["b187af","795574","f7d6a5","b187af","795574","f0ba8c","b47555"],
	"Drayber":  ["a2473e","763438","f6d9a2","b59065","7d604b","f2b17f","ae6c4a"],
	"Maya":     ["ec8c76","b45a53","ffe6bb","405775","2a374d","f7bb85","c47c56"],
	"Nico":     ["e2ab49","a86936","34435b","404154","282836","f0ae79","b96648"]
}
# Crown-to-chin height on the source grid and horizontal registration for
# each direction. Body equipment stays with the original job layer.
const HEADS := {
	"Raketero": [Vector2i(33,28),Vector2i(32,27),Vector2i(33,27),Vector2i(33,26)],
	"Albularyo":[Vector2i(32,29),Vector2i(31,27),Vector2i(33,27),Vector2i(32,28)],
	"Drayber":  [Vector2i(32,30),Vector2i(32,29),Vector2i(32,29),Vector2i(32,28)],
	"Maya":     [Vector2i(32,27),Vector2i(32,27),Vector2i(32,27),Vector2i(32,26)],
	"Nico":     [Vector2i(32,29),Vector2i(32,27),Vector2i(32,27),Vector2i(32,26)]
}
var sheet := Image.create(256,256,false,Image.FORMAT_RGBA8)
var offset := Vector2i.ZERO
var role: String
var shirt: Color
var shade: Color
var trim: Color
var pants: Color
var denim: Color
var skin: Color
var skin_shade: Color
var side: bool
var back: bool
var stride: int
var bob: int

var umbrella_row=-1
func build(who: String, original: Texture2D, umbrella:=false) -> Texture2D:
	role=who
	var c: Array=COLORS[role]
	shirt=Color(c[0])
	shade=Color(c[1])
	trim=Color(c[2])
	pants=Color(c[3])
	denim=Color(c[4])
	skin=Color(c[5])
	skin_shade=Color(c[6])
	var faces := original.get_image()
	for row in range(4):
		umbrella_row=row if umbrella else -1
		back=row==3
		side=row==1 or row==2
		for frame in range(4):
			offset=Vector2i(frame*64+32,row*64)
			stride=[1,0,-1,0][frame]
			bob=absi(stride)
			draw_body()
			# The two side profiles are mirrored below the neck only.
			if row==2:
				var tile := Rect2i(offset-Vector2i(32,0),Vector2i(64,64))
				var pose := sheet.get_region(tile)
				pose.flip_x()
				sheet.blit_rect(pose,Rect2i(0,0,64,64),tile.position)
			head(faces,row)
	return ImageTexture.create_from_image(sheet)

func head(faces: Image, row: int) -> void:
	var anchor: Vector2i=HEADS[role][row]
	for y in range(anchor.y):
		var lo := 13
		var hi := 51
		if role=="Raketero" and y>=17:
			if row in [0,1]: hi=43 if y<22 else 41
			else: lo=22 if y<22 else 25
		if y>=anchor.y-3:
			var half := 11-(y-anchor.y+3)*2
			var middle := anchor.x+(-3 if row==1 else (3 if row==2 else 0))
			lo=maxi(lo,middle-half)
			hi=mini(hi,middle+half+1)
		if role=="Nico" and row==0 and y>=24:
			var width := 8-(y-24)
			lo=maxi(lo,anchor.x-width)
			hi=mini(hi,anchor.x+width)
		var source := Rect2i(64+lo,row*64+y,hi-lo,1)
		var dest := offset+Vector2i(lo-anchor.x,28+bob-anchor.y+y)
		sheet.blend_rect(faces,source,dest)

func bar(x: int,y: int,w: int,h: int, color: Color) -> void:
	sheet.fill_rect(Rect2i(offset+Vector2i(x,y),Vector2i(w,h)),color)

func limb(x0: int,y0: int,x1: int,y1: int,r: int,base: Color,dark: Color) -> void:
	# Pixel stair steps leave the same one-pixel ink edge on diagonal strides.
	for y in range(y0-1,y1+2):
		var x := roundi(lerpf(x0,x1,clampf(float(y-y0)/maxi(1,y1-y0),0,1)))
		var w := r if y<y0 or y>y1 else r+1
		bar(x-w,y,w*2+1,1,INK)
		if y>=y0 and y<=y1:
			bar(x-r,y,2*r+1,1,dark)
			if y<y1:
				bar(x-r,y,2*r-1,1,base)
				if y>y0 and y<y1-1: bar(x-r,y,1,1,base.lightened(0.12))

func shoe(x: int, y: int, far: bool) -> void:
	var flipflop := role in ["Raketero","Albularyo"]
	var shoe_color := Color("#315175") if role=="Raketero" else Color("#874735")
	if role=="Maya": shoe_color=Color("#dac8a9")
	if role=="Nico": shoe_color=WHITE
	if far: shoe_color=shoe_color.darkened(0.22)
	var start := x-4 if not side else x-6
	var size := 8 if not side else 10
	bar(start+1,y-4,size-2,5,INK)
	if not flipflop:
		bar(x-3,y-5,6,1,INK)
		bar(x-2,y-5,4,2,shoe_color.darkened(0.16))
	bar(start,y-3,size,3,INK)
	bar(start+1,y-3,size-2,3,SOLE)
	bar(start+1,y-3,size-2,2,shoe_color)
	if flipflop:
		bar(start+2,y-4,size-4,1,skin_shade)
		if not back:
			bar(start+1,y-1,3 if side else size-2,1,skin if not far else skin_shade)
			bar(start+1,y-2,2,1,shoe_color.lightened(0.22))
	elif not back:
		bar(start+2,y-3,3,1,WHITE if role!="Drayber" else Color("#bf8965"))
		if role in ["Maya","Nico"]: bar(start+1,y-1,size-2,1,Color("#a8a6a0"))

func leg(sign_x: int, far: bool) -> void:
	var action := stride*sign_x
	var x := 0 if side else sign_x*4
	var knee := x
	var foot := x
	var floor_y := 60
	if side:
		knee=-action*4
		foot=-action*(9 if role!="Albularyo" else 7)
		if action<0: floor_y-=2
	elif action < 0:
		floor_y-=5

	var shorts := role in ["Raketero","Albularyo","Nico"]
	var base := denim if far else pants
	var tone := skin_shade if far else skin
	if not side and action>0: knee+=sign_x
	if shorts:
		limb(knee,47,foot,floor_y-4,2,tone,skin_shade.darkened(0.12))
		if role!="Albularyo":
			limb(x,41,knee,49 if action>=0 else 47,3,base,denim)
			if role=="Raketero": bar(knee-3,48 if action>=0 else 46,6,1,base.lightened(0.18))
	else:
		limb(x,41,foot,floor_y-4,3,base,denim)
		bar(foot-3,floor_y-6,6,1,denim)
		bar(foot-2,floor_y-6,3,1,base.darkened(0.12))
		bar(x-2,44,4,1,denim)
		bar(x-1,45,3,1,base.darkened(0.12))
	shoe(foot,floor_y,far)

func arm(sign_x: int, far: bool) -> void:
	if umbrella_row>=0 and sign_x==(-1 if umbrella_row<2 else 1):return
	var swing := stride*sign_x
	var shoulder := sign_x*7 if not side else 1
	var elbow := sign_x*10 if not side else shoulder+4*swing
	var hand := sign_x*(9 if swing<0 else 10) if not side else shoulder+10*swing
	var bottom := 44 if swing==0 else (41 if side else (40 if far else 42))
	var base := shade if far else shirt
	var tone := skin_shade if far else skin
	var shadow := skin_shade.darkened(0.15)
	var cuff := 35+bob
	limb(elbow,cuff,hand,bottom-1,2,tone,shadow)
	# Rounded hand and thumb. The front hand swings opposite the leading leg.
	bar(hand-2,bottom-2,5,4,INK)
	bar(hand-2,bottom-3,5,3,shadow)
	bar(hand-2,bottom-3,4,3,tone)
	bar(hand-1,bottom,3,1,skin_shade)
	bar(hand-1,bottom-2,2,1,tone.lightened(0.14))
	limb(shoulder,30+bob,elbow,cuff,3,base,shade)
	bar(elbow-3,cuff,6,1,trim if role in ["Raketero","Drayber","Nico"] else shade)
	bar(shoulder-1,30+bob,3,1,base.lightened(0.12))

func torso() -> void:
	var width := 6 if side else (8 if role=="Drayber" else 7)
	var top := 28+bob
	for y in range(top,43+bob):
		var w := width
		if y==top: w-=2
		elif y==top+1 or y==42+bob: w-=1
		if role in ["Maya","Albularyo"] and y>=top+8 and y<top+12: w-=1
		bar(-w-1,y,w*2+2,1,INK)
		if y==42+bob: continue
		bar(-w,y,w*2,1,shade)
		if y<41+bob:
			bar(-w+1,y,w*2-3,1,shirt)
			bar(w-3,y,1,1,shirt.lerp(shade,0.42))
	bar(-width+1,top+10,3,1,shirt.lerp(shade,0.65))
	bar(-width+1,top+11,2,1,shade)
	bar(width-5,top+12,4,1,shade)
	bar(width-3,top+11,2,1,shade)
	bar(-width+2,top+3,3,1,shirt.lightened(0.12))
	if back:
		bar(-4,top,8,1,shade)
		bar(-3,top+1,6,1,shade)
	if role=="Drayber":
		bar(-width,top+6,width*2,1,trim)
		bar(-width,top+8,width*2,1,shade)
	if role=="Maya":
		bar(-width,top+11,width*2,1,trim)
	if not side and not back:
		bar(-5,top,10,2,shade)
		bar(-4,top+1,8,2,shade)
		bar(-3,top+2,6,1,trim if role!="Drayber" else shade)
		bar(-4,top,8,2,INK)
		bar(-3,top-1,6,2,skin_shade)
		bar(-2,top+1,4,1,skin)
		if role=="Drayber":
			bar(-1,top+2,2,4,shade)
			bar(0,top+3,1,1,WHITE)
		if role=="Raketero":
			bar(2,top+5,4,4,shade)
			bar(2,top+5,4,1,trim)
			bar(2,top+6,3,2,shirt)
		if role=="Nico": bar(-5,top+6,10,2,trim)
	if role=="Albularyo":
		for y in range(37,53):
			var w := width+int((y-37)/4.0)
			bar(-w-1,y,w*2+2,1,INK)
			if y!=52:
				bar(-w,y,w*2,1,shade)
				bar(-w+2,y,w*2-5,1,shirt)
			if y>=46: bar(w-5,y,1,1,shirt.lerp(shade,0.65))
		for point in [Vector2i(2,34),Vector2i(-3,40),Vector2i(4,44),Vector2i(-5,47)]:
			bar(point.x,point.y+bob,1,3,trim)
			bar(point.x-1,point.y+1+bob,3,1,trim)
		bar(-width-2,50,width*2+4,1,trim)

# Small canvas satchel for the folded street map, separate from job gear.
func map_pouch() -> void:
	var canvas:=Color("#587369")
	var edge:=Color("#2e4543")
	var leather:=Color("#845239")
	var x := 5 if side else (-7 if back else 3)
	var y := 38+bob
	for i in 12:
		var strap: int
		if side: strap=-2+int(i*0.65)
		elif back: strap=6-i
		else: strap=i-6
		bar(strap-1,29+bob+i,3,1,INK)
		bar(strap,29+bob+i,1,1,leather)
	var w:=8 if not back else 11
	bar(x,y,w,8,INK)
	bar(x+1,y+1,w-2,6,edge)
	bar(x+1,y+1,w-2,3,canvas)
	bar(x+1,y+1,w-2,1,Color("#8ca289"))
	bar(x+2,y+5,w-4,1,canvas)
	bar(x+1,y+6,w-2,1,edge.darkened(.3))
	bar(x+int(w/2.0)-1,y+3,2,2,Color("#dea254"))
	bar(x+int(w/2.0)-1,y+3,2,1,Color("#ffd38e"))
	if side or back:
		bar(x+2,y-2,w-4,2,INK)
		bar(x+3,y-1,w-6,1,WHITE)

func draw_body() -> void:
	var near_side := stride if stride!=0 and not side else 1
	if side:
		arm(-1,true)
		leg(-1,true)
		leg(1,false)
		torso()
		map_pouch()
		arm(1,false)
	else:
		leg(-near_side,stride!=0)
		leg(near_side,false)
		arm(near_side,stride!=0)
		if stride==0: arm(-near_side,false)
		torso()
		map_pouch()
		if stride!=0: arm(-near_side,false)
