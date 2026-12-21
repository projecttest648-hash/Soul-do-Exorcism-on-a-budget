extends Node2D
## Shared court for the street and playable area. The markings follow a
## projected 480 x 180 slab. Uprights stay vertical and sort by their feet.
enum Part { FLOOR, FENCE, BASKET }
const PAINT := Color("#e6dec2")
const CLAY := Color("#a6553c")
const METAL := Color("#252e38")
const STEEL := Color("#576471")
const GLINT := Color("#acb6ac")
var part: Part
var span: Vector2
var compact: bool
var stroke: float
var lit := true

func set_lit(value: bool) -> void:
	if part == Part.FENCE and lit != value:
		lit = value
		queue_redraw()

func install(world, slab: Rect2) -> void:
	var small := slab.size.x < 200
	var mid := slab.get_center()
	setup(world,Part.FLOOR,slab,slab.position,-19)
	# A faint concrete grain runs through the old paint and the lane markings.
	world.field_polygon(outline(),world.CONCRETE,-18,Color(0.90,0.84,0.77,0.22))
	var rear := Vector2(mid.x,slab.position.y-2)
	var fence = get_script().new()
	fence.setup(world,Part.FENCE,slab,rear,int(rear.y))
	world.solids.append(Rect2(rear-Vector2(slab.size.x*0.45,3),Vector2(slab.size.x*0.90,5)))
	for side: int in [-1,1]:
		var foot := mid+Vector2(side*slab.size.x*0.48,2)
		var basket = get_script().new()
		basket.setup(world,Part.BASKET,slab,foot,int(foot.y))
		basket.scale = Vector2(-side,1) * (0.46 if small else 1.0)
		world.baskets.append(basket)
		var block := Vector2(6,4) if small else Vector2(10,7)
		world.solids.append(Rect2(foot-block*Vector2(0.5,0.8),block))
		world.contact_shadow(foot,Vector2(block.x*0.83,block.y*0.55),0.55)
		var lamp: Vector2 = rear+Vector2(side*slab.size.x*0.32,-fence.lamp_height())
		world.add_night_light(lamp,16 if small else 29,1.1)
		world.add_night_light(Vector2(lamp.x,mid.y-3),77 if small else 250,0.73)

func fade_behind_player(feet: Vector2) -> void:
	if part != Part.BASKET: return
	var p := transform.affine_inverse()*feet
	var behind := p.y <= 0 and p.y > -110
	var dx := absf(p.x-clampf(p.x,0,49 if p.y < -29 else 0))
	self_modulate.a = lerpf(0.25,1.0,smoothstep(6.0,20.0,dx*absf(scale.x))) if behind else 1.0

func setup(world, type: Part, slab: Rect2, at: Vector2, depth: int) -> void:
	part = type
	span = slab.size
	compact = span.x < 200
	stroke = 0.78 if compact else 1.7
	position = at
	z_index = depth
	world.add_child(self)

func _draw() -> void:
	match part:
		Part.FLOOR: draw_surface()
		Part.FENCE: draw_fence()
		Part.BASKET: draw_basket()

func project(x: float, y: float) -> Vector2:
	var t := y/180.0
	return Vector2((0.5+(x/480.0-0.5)*lerpf(0.84,1.0,t))*span.x,t*span.y)

func quad(l: float, t: float, r: float, b: float) -> PackedVector2Array:
	return PackedVector2Array([project(l,t),project(r,t),project(r,b),project(l,b)])

func outline() -> PackedVector2Array:
	var corners := quad(0,0,480,180)
	for i in range(4): corners[i] += position
	return corners

func oval(x: float, radius: float, start := 0.0, finish := TAU) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(49):
		var angle := lerpf(start,finish,i/48.0)
		points.append(project(x+cos(angle)*radius,90.0+sin(angle)*radius*0.61))
	return points

func draw_surface() -> void:
	draw_colored_polygon(quad(-1,0,481,184),Color("#454339"))
	draw_colored_polygon(quad(0,0,480,180),Color("#aca38d"))
	draw_colored_polygon(quad(3,3,477,177),Color("#79756b"))
	draw_colored_polygon(quad(11,10,469,170),Color("#706e68"))
	draw_polyline(quad(11,10,469,170)+PackedVector2Array([project(11,10)]),PAINT,stroke)
	var center := oval(240,31)
	draw_colored_polygon(center,Color("#a05745"))
	draw_polyline(center,PAINT,stroke)
	draw_line(project(240,10),project(240,170),PAINT,stroke)
	for side: int in [1,-1]:
		var end := 240-229*side
		var line := end+91*side
		var key := quad(end,66,line,114)
		draw_colored_polygon(key,CLAY)
		draw_polyline(key+PackedVector2Array([key[0]]),PAINT,stroke)
		var angle := -PI*0.5*side
		draw_polyline(oval(line,35,angle,angle+PI),PAINT,stroke)
		for i in range(7):
			var a := angle+PI+i*PI/7.0
			draw_polyline(oval(line,35,a,a+0.23),Color("#e7dcb8ae"),stroke*0.8)
		var arc := oval(end+22*side,123,angle,angle+PI)
		arc.insert(0,project(end,90-75.03*side))
		arc.append(project(end,90+75.03*side))
		draw_polyline(arc,PAINT,stroke)
		for offset in [25,45,65]:
			for edge in [-1,1]:
				draw_line(project(end+offset*side,90+24*edge),project(end+offset*side,90+28*edge),PAINT,stroke)
		# Recessed drain covers on the apron.
		var drain := 240+side*123
		draw_colored_polygon(quad(drain-11,172,drain+11,177),Color("#413e38"))
		for x in range(drain-10,drain+11,4):
			draw_line(project(x,172),project(x,177),Color("#999384"),stroke)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1301
	for i in range(100 if compact else 600):
		var mark := project(rng.randf_range(4,476),rng.randf_range(3,177))
		draw_rect(Rect2(mark,Vector2(stroke*rng.randf_range(0.5,2.0),stroke*0.6)),Color("#3a362c40") if i%2 else Color("#ead5af33"))
	for p in [Vector2(4,28),Vector2(65,152),Vector2(310,3),Vector2(406,118),Vector2(190,157)]:
		var crack := PackedVector2Array()
		for step in [Vector2.ZERO,Vector2(8,4),Vector2(6,7),Vector2(14,12),Vector2(14,17),Vector2(25,21)]:
			crack.append(project(p.x+step.x,p.y+step.y))
		draw_polyline(crack,Color("#393a3777"),stroke*0.57)

func lamp_height() -> float:
	return 43.0 if compact else 89.0

func draw_fence() -> void:
	var w := span.x*0.90
	var h := 17.0 if compact else 37.0
	var step := 2.8 if compact else 4.5
	var panel := Rect2(-w*0.5,-h,w,h)
	draw_rect(panel,Color("#1e373a65"))
	var mesh := PackedVector2Array()
	for i in range(ceili((w+h)/step)):
		var x := -w*0.5-h+step*i
		var left := maxf(x,-w*0.5)
		var right := minf(x+h,w*0.5)
		if right <= left: continue
		mesh.append_array(PackedVector2Array([Vector2(left,left-x-h),Vector2(right,right-x-h),Vector2(left,x-left),Vector2(right,x-right)]))
	draw_multiline(mesh,Color("#15252d88"),0.5 if compact else 0.64)
	draw_rect(panel,METAL,false,stroke*1.6)
	draw_line(panel.position,Vector2(w*0.5,-h),Color("#889795"),stroke*0.75)
	var bays := 7 if compact else 12
	for i in range(bays+1):
		var x := -w*0.5+w*i/bays
		draw_rect(Rect2(x-stroke*1.25,-h-2,stroke*2.5,h+3),METAL)
		draw_rect(Rect2(x-stroke*0.65,-h-1,stroke,h+1),Color("#758486"))
		draw_rect(Rect2(x-stroke,-h-2,stroke*2,1),GLINT)
	for side: int in [-1,1]:
		var x := span.x*side*0.32
		draw_set_transform(Vector2(x,0),0,Vector2.ONE*(0.48 if compact else 1.0))
		var top := -lamp_height()/(0.48 if compact else 1.0)
		draw_rect(Rect2(-2.5,top,5,-top),METAL)
		draw_rect(Rect2(-1.5,top,1.5,-top),GLINT)
		draw_rect(Rect2(-5,-4,10,5),METAL)
		draw_rect(Rect2(-4,-4,8,2),Color("#838474"))
		draw_rect(Rect2(-16,top-8,32,17),METAL)
		draw_rect(Rect2(-15,top-7,30,14),STEEL)
		for col in [-1,0,1]:
			for row in [-1,1]:
				var cell := Rect2(col*9-4,top+row*3.5-3,8,6)
				draw_rect(cell,Color("#51493a"))
				draw_rect(cell.grow(-1),Color("#fffad1") if lit else Color("#b3b6b0"))
		for i in range(4 if lit else 0):
			var reach := 32.0+float(i)*8
			var beam := PackedVector2Array([Vector2(-13,top+5),Vector2(13,top+5),Vector2(reach,57),Vector2(-reach,57)])
			var warm := Color(1.0,0.84,0.46,0.083)
			draw_polygon(beam,PackedColorArray([warm,warm,Color(warm,0),Color(warm,0)]))
		draw_set_transform(Vector2.ZERO)

func draw_basket() -> void:
	# Side-on boards, mirrored on the far end. Coordinates relative to the foot.
	draw_colored_polygon(PackedVector2Array([Vector2(0,0),Vector2(6,0),Vector2(-12,29),Vector2(-17,30)]),Color("#15192369"))
	draw_colored_polygon(PackedVector2Array([Vector2(-16,22),Vector2(2,24),Vector2(-5,34),Vector2(-23,32)]),Color("#1519234d"))
	draw_rect(Rect2(-7,-5,14,7),Color("#282b2c"))
	draw_rect(Rect2(-6,-5,12,5),Color("#716f66"))
	draw_rect(Rect2(-6,-6,12,3),Color("#bbb497"))
	draw_rect(Rect2(-4,-66,8,63),Color("#19202a"))
	draw_rect(Rect2(-3,-65,5,60),STEEL)
	draw_rect(Rect2(-2,-65,1.5,60),GLINT)
	for y in [-52,-14,-10]:
		draw_rect(Rect2(-4,y,8,2),METAL)
		draw_rect(Rect2(-3,y,3,1),GLINT)
	for y in [-64,-49]:
		draw_line(Vector2(0,y),Vector2(25,-73),METAL,5)
		draw_line(Vector2(0,y-1),Vector2(25,-74),Color("#738395"),2)
	draw_line(Vector2(12,-61),Vector2(12,-69),METAL,2)
	var board := PackedVector2Array([Vector2(20,-91),Vector2(34,-77),Vector2(34,-44),Vector2(20,-57)])
	draw_colored_polygon(board,Color("#dad3b7"))
	draw_colored_polygon(PackedVector2Array([Vector2(21,-84),Vector2(33,-72),Vector2(33,-63),Vector2(21,-75)]),Color("#f5eacf"))
	draw_polyline(board+PackedVector2Array([board[0]]),Color("#383737"),2.3)
	draw_line(Vector2(21,-89),Vector2(21,-58),Color("#ffefbd"),2.0)
	draw_line(Vector2(21,-89),Vector2(33,-77),Color("#ffe4ac"),1.3)
	for pt in [Vector2(23,-83),Vector2(23,-60),Vector2(31,-52),Vector2(31,-76)]:
		draw_rect(Rect2(pt,Vector2(1.3,1.5)),Color("#60564c"))
	draw_polyline(PackedVector2Array([Vector2(25,-63),Vector2(25,-75),Vector2(31,-69),Vector2(31,-57)]),Color("#904433"),1.5)
	var rim := Vector2(41,-59)
	for n in range(6):
		var start := rim+Vector2(n*3.6-9,1)
		for d in [1,-1]:
			var end := rim+Vector2(clampf((n-2.5)*2+d*4,-5,5),17)
			draw_line(start,end,Color("#44372e"),1.8)
			draw_line(start,end,Color("#e6dfbf"),0.85)
	for y: int in [6,12]:
		var w := 9-y*0.2
		draw_line(rim+Vector2(-w,y),rim+Vector2(w,y),Color("#e2d9c7b5"),0.7)
	draw_line(rim+Vector2(-5,17),rim+Vector2(5,17),PAINT,1)
	draw_line(rim+Vector2(-13,0),rim,Color("#6e3225"),3)
	var ring := PackedVector2Array()
	for i in range(21):
		var a := TAU*i/20.0
		ring.append(rim+Vector2(cos(a)*10,sin(a)*3))
	draw_polyline(ring,Color("#54251d"),4)
	draw_polyline(ring,Color("#ed632a"),2)
	draw_line(rim+Vector2(-6,-3),rim+Vector2(6,-3),Color("#ff985c"),1)
	draw_line(rim+Vector2(-6,3),rim+Vector2(6,3),Color("#ffae62"),1)
