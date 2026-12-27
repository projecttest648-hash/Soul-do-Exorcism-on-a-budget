extends Node2D
## Street traffic, drawn at the map's pixel scale. The body faces right locally.
const Walk = preload("res://scripts/human_walk.gd")
const BUS = 16
const BIKE = 15
const INK = "1c202b"
const STEEL = "899099"
const CREAM = "f5e7c4"
const GLOW = "fff0b6"
const LETTERS = {
	"A":[2,5,7,5,5], "B":[6,5,6,5,6], "Y":[5,5,2,2,2], "N":[5,7,7,7,5],
	"P":[6,5,6,4,4], "L":[4,4,4,4,7], "Z":[7,1,2,4,7]
}
var spring=preload("res://scripts/rolling_stock.gd").Suspension.new()
var shade_power=1.
var pulse=0.0
var special=0
var trips=0
var kind: int
var flip_h: bool
var variant: int
var lit := false
var braking := false
var angle := 0.0
var rolling := 0.0
var rider_id := 0
var seat_ids: Array[int] = []

func _init(model: int, left: bool, number: int):
	kind = model
	variant = number
	flip_h = left
	scale.x = -1 if left else 1
	name = ("Bus" if kind == BUS else "Motor") + str(number)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	new_trip()

func new_trip():
	if kind==BUS and variant==1:
		special=[0,1,0,2,0,3][trips%6]
		trips+=1
	rider_id = randi_range(0, 7)
	seat_ids.clear()
	for j in 5:
		seat_ids.append(-1 if randf() < .25 else (rider_id + 3*j) % 8)

func roll(distance: float, dt: float, night: bool, brake: bool):
	pulse+=dt
	spring.step(distance,dt,brake)
	angle = fposmod(angle + absf(distance) / (7.0 if kind == BUS else 6.0), TAU)
	rolling = move_toward(rolling, clampf(absf(distance)/maxf(.01, dt*42), 0, 1), dt*5)
	lit = night
	braking = brake
	queue_redraw()

func box(x, y, width, height, tint):
	draw_rect(Rect2(round(x), round(y), width, height), Color(tint))

func line(x, y, end_x, end_y, tint, width := 1.0):
	draw_line(Vector2(x, y), Vector2(end_x, end_y), Color(tint), width)

func quad(a, b, c, d, tint):
	draw_colored_polygon(PackedVector2Array([a,b,c,d]), Color(tint))

var sun_offset=0.
func shadow(x, y, width):
	x+=sun_offset
	width+=absf(sun_offset)*.65
	for j in 3:
		box(x+j*3, y-j, width-j*6, 2+j*2, Color(.074,.082,.13,.22*shade_power))

func wheel(x, y, radius, bike):
	var center = Vector2(x, y-spring.displacement)
	draw_circle(center, radius, Color(INK))
	draw_circle(center, radius-1, Color("30303a"))
	draw_circle(center, radius-2, Color("b8b7ac"))
	draw_circle(center, radius-3, Color("353a49"))
	for j in 6:
		var spoke = Vector2.from_angle(angle + TAU*j/6.0)
		draw_line(center+spoke, center+spoke*(radius-2), Color("c4cbd0" if bike else "9fa5ac"), 1)
		if j == 0:
			draw_line(center+spoke*(radius-1),center+spoke*radius,Color("ffc365"),1.4)
	draw_circle(center,1.65,Color("f5ddad" if bike else "535461"))
	box(x-1,y-1,1,1,"fff3ce")

func lamp(x, y, reach):
	if lit:
		for j in 4:
			var tip = Vector2(x+reach, y+10)
			var half = Vector2(0,6+j*3)
			draw_colored_polygon(PackedVector2Array([Vector2(x,y),tip-half,tip+half]),Color(1,.85,.47,.036))
			draw_circle(Vector2(x,y),4+j*2,Color(1,.81,.43,.076))
	box(x-2,y-1,4,2,GLOW if lit else "dcd8bb")
	if lit:box(x-1,y-1,2,1,"ffffff")

func head(x, y, look):
	if look < 0:return
	draw_texture_rect_region(Walk.SHEET,Rect2(x-5,y,11,11),Rect2(79,look*256+2,34,36),Color("ffdfb6" if lit else "d2d9d5"))

func destination():
	# The route board reads left to right on both sides of the road.
	var route = "PLAZA" if flip_h else "BAYAN"
	box(30,-43,24,7,"14272a")
	for j in route.length():
		var glyph = LETTERS[route[j]]
		for row in 5:
			for col in 3:
				if glyph[row] & (4 >> col):
					var px = j*4+col
					box(51-px if flip_h else 33+px,-42+row,1,1,"ffcf65" if lit else "ffd98b")

func bus():
	var stripe = "1d676d" if variant == 0 else "98433b"
	var edge = "398b8b" if variant == 0 else "cd6543"
	var hem = "184555" if variant == 0 else "673640"
	quad(Vector2(-60,-10),Vector2(-38,-17),Vector2(60,-4),Vector2(30,2),Color(.074,.082,.13,.39*shade_power))
	box(18,-9,33,6,INK)
	wheel(48,-9,6,false)
	# Roof plane, vent cover, gutters and side panel.
	draw_set_transform_matrix(Transform2D(Vector2(1,.12),Vector2(0,1),Vector2(0,-3.24+spring.displacement)))
	shadow(-53,-3,81)
	box(-51,-10,80,7,INK)
	box(-58,-41,87,32,INK)
	quad(Vector2(-58,-41),Vector2(-36,-51),Vector2(51,-51),Vector2(28,-41),INK)
	quad(Vector2(-56,-41),Vector2(-36,-50),Vector2(49,-50),Vector2(28,-41),"c5c4b6")
	box(-36,-49,80,1,"f3e7cc")
	box(-41,-45,73,1,"a19f94")
	box(-48,-43,77,1,"ece0c5")
	box(-29,-49,33,5,"727985")
	box(-28,-50,32,4,"dedaca")
	quad(Vector2(-28,-50),Vector2(-22,-53),Vector2(9,-53),Vector2(4,-50),"f6eacc")
	for j in 9:box(-26+j*3,-49,2,2,"888d8c")
	box(-57,-41,87,31,"d7c9aa")
	box(-56,-41,83,2,CREAM)
	box(-57,-39,85,2,stripe)
	box(-56,-37,82,15,"222e37")
	for j in 5:
		var x = -55+j*13
		box(x,-36,12,13,"554542" if lit else "365563")
		box(x,-36,12,2,"f8ba64" if lit else "65858b")
		box(x,-28,12,5,"493338" if lit else "233645")
		head(x+5,-34,seat_ids[j])
		box(x,-33,12,10,"62879639")
		line(x+1,-28,x+6,-35,"a9dcd440",2)
		box(x,-24,12,1,"8f9891")
		box(x+12,-37,1,15,INK)
		box(x+11,-36,1,12,"11162270")
		box(x,-32,11,1,"acc6cd55")
		if j%2==0:box(x+1,-36,2,11,"a4bad521")
	box(-56,-22,81,2,CREAM)
	box(-57,-18,84,8,stripe)
	box(-57,-13,84,3,hem)
	box(-55,-12,79,1,edge)
	box(-56,-10,81,1,"7c8186")
	box(-55,-10,77,1,"f9d6a583")
	quad(Vector2(-57,-21),Vector2(-23,-21),Vector2(2,-15),Vector2(-19,-15),edge)
	quad(Vector2(-45,-20),Vector2(-27,-20),Vector2(0,-16),Vector2(-18,-16),"ffc455")
	box(-57,-20,23,1,"ffce6a")
	box(-25,-19,36,1,"dc8e3d")
	for j in 4:box(-55,-17+j*2,8,1,INK)
	for x in [-25,-11,4]:
		box(x,-16,1,6,hem)
		box(x+5,-15,3,1,"c5bc9f")
	# Folding door and side mirror.
	box(11,-37,15,28,INK)
	for x in [12,19]:
		box(x,-35,5,19,"354b56")
		box(x,-35,5,3,"628089")
		box(x,-21,5,1,STEEL)
		box(x,-14,5,4,hem)
		line(x,-28,x+4,-34,"87a5a4")
	box(10,-10,17,2,"8c9293")
	box(12,-10,13,1,"e4d8b4")
	for x in [-37,3]:
		draw_arc(Vector2(x,-8),9.5,PI,2*PI,15,Color("bcb096"),1.5)
		draw_circle(Vector2(x,-8),9,Color(INK))
		draw_circle(Vector2(x,-8),8,Color("575462"))
		wheel(x,-7,7,false)
	box(-58,-20,3,7,INK)
	box(-58,-19,2,4,"ff5234" if braking else "a52d2c")
	box(-58,-15,2,1,"ffb442")
	if braking:draw_circle(Vector2(-58,-17),5,Color("ff684736"))
	# Split windshield, wipers, grille and bumper.
	draw_set_transform(Vector2(0,spring.displacement))
	quad(Vector2(26,-41),Vector2(50,-48),Vector2(56,-43),Vector2(57,-39),INK)
	quad(Vector2(26,-41),Vector2(50,-47),Vector2(55,-43),Vector2(56,-40),CREAM)
	box(27,-43,31,36,INK)
	box(28,-44,28,2,CREAM)
	box(28,-42,29,34,CREAM)
	box(29,-44,25,1,"fff8dc")
	box(55,-42,2,32,"9c8e81")
	box(28,-43,28,22,"172530")
	destination()
	box(29,-35,26,12,"345061" if not lit else "303a3f")
	head(48,-34,rider_id)
	box(29,-35,26,3,"47677066")
	line(30,-27,36,-35,"badacf52",3)
	line(36,-26,43,-35,"a8d6d631",2)
	box(40,-35,1,12,INK)
	box(28,-25,27,2,"15233265")
	for x in [31,44]:line(x,-23,x+7,-26,INK)
	box(29,-22,25,1,"899395")
	box(28,-21,29,2,edge)
	box(28,-19,29,6,stripe)
	box(29,-19,26,1,"e6b669")
	box(29,-18,26,1,hem)
	box(34,-17,17,6,INK)
	for y in [-16,-14,-12]:box(35,y,15,1,STEEL)
	box(42,-17,2,2,"d7bc87")
	box(28,-10,30,3,INK)
	box(29,-10,28,2,"bbb9a8")
	box(30,-10,26,1,"e8d9b9")
	box(40,-11,6,3,"dcab4e")
	box(41,-10,4,1,"77502f")
	for x in [31,54]:
		box(x-3,-17,6,5,INK)
		lamp(x,-15,41)
		box(x-2,-13,4,1,"ffad42")
		box(x-2,-16,3,1,"fff5da")
		box(x-1,-44,2,1,"f7993c")
	box(53,-37,8,2,INK)
	box(59,-36,3,6,INK)
	box(60,-35,1,4,"c1c8c2")
	box(23,-36,5,2,INK)
	box(22,-35,3,6,INK)
	box(23,-34,1,4,STEEL)

func motorcycle():
	var jacket = ["bd5037","387697","c58728","438365"][variant]
	var paint = ["b43735","245592","55776e","af6035"][variant]
	shadow(-19,-2,40)
	wheel(-13,-6,6,true)
	wheel(14,-6,6,true)
	line(-13,-6,1,-7,"636571",3)
	line(-12,-7,-8,-14,INK,3)
	line(-13,-7,-8,-14,"e1c39c")
	box(-19,-16,17,5,INK)
	box(-18,-15,15,3,paint)
	box(-17,-15,9,1,"fab674")
	box(-19,-15,3,2,"ff4e30" if braking else "962521")
	box(-16,-17,18,3,"312837")
	box(-15,-17,12,1,"735253")
	line(9,-19,14,-6,INK,4)
	line(10,-18,15,-6,"c0c2b8",1.6)
	box(10,-14,8,2,paint)
	box(16,-13,3,2,paint)
	box(-4,-13,11,8,INK)
	for j in 3:box(-3,-11+j*2,7,1,"a0a8a5")
	line(-16,-10,-4,-6,INK,4)
	line(-16,-10,-4,-6,"b9bbb3",2)
	box(0,-18,9,6,INK)
	box(1,-17,7,4,paint)
	box(2,-14,5,1,"371b36aa")
	box(2,-17,4,1,"f8aa65")
	line(10,-20,12,-25,INK)
	box(11,-26,4,2,INK)
	box(12,-26,2,1,"c4e1d9")
	box(8,-21,7,6,INK)
	lamp(14,-18,29)
	# Foot down at a stop, knee tucked up in motion.
	var foot = Vector2(-3+4*rolling,-1-5*rolling).round()
	var knee = Vector2(4,-13)
	var hip = Vector2(-6,-18)
	var shoulder = Vector2(-4+round(3*rolling),-25)
	var elbow = shoulder+Vector2(4,6)
	for thick in [true,false]:
		draw_polyline(PackedVector2Array([hip,knee,foot]),Color(INK if thick else "485373"),6 if thick else 3)
		draw_line(hip,shoulder,Color(INK if thick else jacket),10 if thick else 8)
		draw_polyline(PackedVector2Array([shoulder,elbow,Vector2(10,-20)]),Color(INK if thick else jacket),5 if thick else 3)
	line(foot.x-1,foot.y,foot.x+3,foot.y,INK,2)
	line(foot.x,foot.y-1,foot.x+2,foot.y-1,"b89675")
	line(-6,-18,3,-14,"748199")
	line(shoulder.x-2,-25,-7,-18,"13192870",2)
	line(shoulder.x,-25,elbow.x,-20,"ffe8b461")
	line(elbow.x,-20,8,-20,"ffe1ba88")
	box(8,-21,3,2,"e8aa73")
	box(10,-21,2,2,INK)
	box(shoulder.x-4,-24,4,1,"ffdf92")
	box(shoulder.x-7,-25,4,8,"293240")
	box(shoulder.x-6,-24,2,6,"65726c")
	var x = shoulder.x-4
	box(x,-36,11,10,INK)
	box(x-1,-34,13,6,INK)
	box(x+2,-37,7,2,INK)
	box(x,-34,10,6,"bdc0b6")
	box(x+1,-35,8,2,CREAM)
	box(x+2,-36,5,1,"edead4")
	box(x,-30,5,3,"80888a")
	box(x+1,-35,2,2,"fff3c5")
	box(x,-33,5,2,paint)
	box(x+5,-33,7,5,INK)
	box(x+5,-32,6,2,"46687c")
	box(x+8,-32,2,1,"c1ebdf")
	box(x+10,-31,1,1,"a1bdcc")
	box(x+2,-30,2,2,"656167")
	box(x+5,-28,5,1,"e39c65")

func _draw():
	draw_set_transform(Vector2(0,spring.displacement))
	if special>0:emergency()
	elif kind == BUS:bus()
	else:
		motorcycle()
		if variant%2==1:
			box(-21,-28,14,14,INK)
			box(-20,-27,12,11,"dc5736")
			box(-20,-25,12,1,"ffc878")
			box(-18,-21,8,2,CREAM)
			box(-16,-23,4,2,CREAM)
func emergency():
	shadow(-47,-3,94)
	var tint=["ebdebf","b63831","294b71"][special-1]
	box(-46,-37,65,29,INK)
	box(-45,-36,62,27,tint)
	box(-42,-35,56,3,"fff0c3")
	box(16,-29,21,21,INK)
	box(35,-22,11,14,INK)
	box(18,-27,17,12,"59808a")
	line(22,-18,28,-26,"d9dcae")
	box(16,-16,28,7,tint)
	box(-44,-14,87,3,"db4841" if special==1 else "efdfac")
	if special==1:
		box(-27,-27,15,5,"ad3936")
		box(-22,-32,5,15,"ad3936")
	elif special==2:
		for i in 6:box(-40,-29+i*2,44,1,STEEL)
		for y in [-42,-38]:box(-48,y,66,2,STEEL)
		for x in range(-44,16,6):box(x,-42,2,5,CREAM)
	else:
		box(-39,-31,40,13,"25405b")
		for i in 3:box(-36+i*13,-30,10,9,"658b9b")
		draw_circle(Vector2(7,-22),5,Color(GOLD90))
	for x in [-28,26]:wheel(x,-7,7,false)
	box(10,-40,10,4,INK)
	var color="ff573a" if fmod(pulse,1.1)<.55 else "669dff"
	box(11,-39,8,3,color)
	draw_circle(Vector2(15,-39),10,Color(Color(color),.16))
	lamp(43,-18,30)
const GOLD90="f8c764"

