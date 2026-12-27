extends Node2D
# Overlay in the source cell's coordinates. Wheels turn with distance, including reverse.
# Damped travel in road pixels. Drive it from distance, not a repeating wheel angle.
class Suspension:
	var displacement:=0.
	var speed:=0.
	var travel:=0.
	var previous:=0.
	func step(distance:float,dt:float,brake:bool):
		if dt<=0.:return
		var pace=clampf(absf(distance)/(dt*56.),0.,1.6)
		travel=fposmod(travel+absf(distance),TAU*100.)
		speed+=clampf(previous-pace,-1.,1.)*(12. if brake else 7.)
		previous=pace
		var target=pace*(sin(travel*.19)*.47+sin(travel*.37)*.23)
		var remain=minf(dt,.5)
		while remain>0.:
			var h=minf(.012,remain)
			speed+=((target-displacement)*185.-speed*13.)*h
			displacement=clampf(displacement+speed*h,-1.2,1.2)
			remain-=h

var spring=Suspension.new()
var body_y:=0.
var kind:int
var angle:=0.0
var rolling:=0.0
var load_count:=0
var lit:=false
var braking:=false
var timer:=0.0
var parked:=true
var sun_offset=0.
var floor_shade:Node2D
var shadow_shift:=0.
# Center x, y, radius x, y in the source art.
const TYRES={
	3:[Vector4(137,251,24,32),Vector4(248,222,19,27)],
	2:[Vector4(207,253,18,34),Vector4(52,229,13,32)],
	15:[Vector4(62,229,38,39),Vector4(258,225,37,40)]
}

func setup(id:int,sprite:Sprite2D):
	kind=id
	name="RunningGear"
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	position=Vector2(0,sprite.offset.y-64)
	scale=Vector2(128.0/313.5,128.0/313.5)
	sprite.add_child(self)
	floor_shade=Node2D.new()
	floor_shade.name="WheelShadow"
	floor_shade.show_behind_parent=true
	# Feet stay fixed to the road while the suspension changes sprite.offset.
	floor_shade.position.y=-float(sprite.get_meta("ground"))
	floor_shade.draw.connect(draw_shadow)
	sprite.add_child(floor_shade)
	align_wheels()

func align_wheels():
	var sprite=get_parent() as Sprite2D
	scale.x=absf(scale.x)*(-1 if sprite.flip_h else 1)
	floor_shade.scale=scale
	# Sun moves in world space. Only the cast penumbra drifts, never the tyres.
	var shift=sun_offset/(sprite.scale.x*scale.x)
	if not is_equal_approx(shadow_shift,shift):
		shadow_shift=shift
		floor_shade.queue_redraw()

func oval(x,y,rx,ry,angle_rad,strength):
	floor_shade.draw_set_transform(Vector2(x-156.75,y),angle_rad,Vector2(rx,ry))
	floor_shade.draw_circle(Vector2.ZERO,1.,Color(.034,.043,.079,strength))

func draw_shadow():
	# The jeep recedes to the right. A tricycle's sidecar sits further back
	# than the front tyre. Use the same source grid as the wheel overlays.
	var span=absf(shadow_shift)*.42
	# Dense contact under the axle, with a softer outer edge.
	for wheel_at in TYRES[kind]:
		oval(wheel_at.x+shadow_shift*.35,wheel_at.y+wheel_at.w,wheel_at.z*1.9,10,0.,.105)
	match kind:
		3:
			oval(148+shadow_shift,256,149+span,29,-.115,.14)
			oval(148+shadow_shift*.4,258,141+span*.5,23,-.115,.18)
			oval(150,259,126,17,-.12,.21)
			oval(40,276,22,7,0.,.32)
		2:
			oval(141+shadow_shift,259,117+span,31,.118,.14)
			oval(139+shadow_shift*.4,260,109+span*.5,24,.118,.18)
			oval(129,259,94,17,.12,.19)
		15:
			oval(159+shadow_shift,265,137+span,15,0.,.16)
			oval(159,265,125,10,0.,.18)
	for tyre in TYRES[kind]:
		var bottom=tyre.y+tyre.w
		oval(tyre.x,bottom-1,tyre.z*1.3,8,0.,.24)
		oval(tyre.x,bottom,tyre.z*.88,4,0.,.46)
	floor_shade.draw_set_transform(Vector2.ZERO)

func roll(distance:float,dt:float,night:bool,brake:bool=false):
	timer+=dt
	settle=move_toward(settle,0.0,dt*2.8)
	var sprite=get_parent() as Sprite2D
	var size=maxf(absf(sprite.scale.x)*128.0/313.5,0.02)
	angle=fposmod(angle+distance/(size*(31 if kind!=15 else 39)),TAU)
	rolling=move_toward(rolling,clampf(absf(distance)/maxf(.01,dt*48),0,1),dt*6)
	parked=false
	lit=night
	braking=brake
	spring.step(distance,dt,brake)
	body_y=spring.displacement+sin(settle*PI)*1.4
	sprite.offset.y=64.0-float(sprite.get_meta("ground"))+body_y
	position.y=sprite.offset.y-64
	align_wheels()
	queue_redraw()

func bar(x,y,w,h,color):
	draw_rect(Rect2(round(x-156.75),round(y),w,h),Color(color))

func wheel(x,y,rx,ry):
	draw_set_transform(Vector2(x-156.75,y),0.0,Vector2(rx,ry))
	draw_circle(Vector2.ZERO,1.0,Color("#171821"))
	draw_circle(Vector2.ZERO,.77,Color("#373743"))
	draw_circle(Vector2.ZERO,.65,Color("#b6a493"))
	draw_circle(Vector2.ZERO,.52,Color("#343543"))
	for j in 5:
		var arm=Vector2.from_angle(angle+TAU*j/5.0)
		draw_line(arm*.18,arm*.55,Color("#dce0cf") if j!=0 else Color("#f7aa4b"),.13)
		draw_line(arm*.8,arm*.96,Color("#676570"),.12)
	draw_circle(Vector2.ZERO,.24,Color("#928880"))
	draw_circle(Vector2(-.06,-.05),.13,Color("#f1e3c7"))
	draw_set_transform(Vector2.ZERO)

# The actor on the pavement and the passenger inside share a walk sheet,
# a hair style and a shirt. All coordinates here are in the vehicle's art cell.
const Walk=preload("res://scripts/human_walk.gd")
var passenger_look:=7
var passenger_color:=Color("#cc765e")
var passenger_sheet:Texture2D
var driver_look:=4
var front_seat:=-1
var boarding:=-1.0
var boarding_from:=Vector2.ZERO
var boarding_size:=Vector2.ONE
var settle:=0.0

func empty_cabin():
	load_count=0
	passenger_sheet=null
	boarding=-1
	settle=0
	queue_redraw()

func seat_player(sheet:Texture2D,driver:int):
	passenger_sheet=sheet
	driver_look=driver
	load_count=1
	parked=false
	queue_redraw()

func take_step(rider:Sprite2D,look:int,shirt:Color):
	passenger_look=look
	passenger_color=shirt
	boarding_from=to_local(rider.global_position)+Vector2(156.75,0)
	boarding_size=(rider.global_scale/global_scale).abs()
	boarding=0
	rider.hide()

func seated():
	load_count=1
	boarding=-1
	settle=1.0
	queue_redraw()

func line(x,y,xx,yy,tint,w:=2.0):
	draw_line(Vector2(x-156.75,y),Vector2(xx-156.75,yy),Color(tint),w)

func pane(x,y,width,height,rise,tint):
	var p=Vector2(x-156.75,y)
	draw_colored_polygon(PackedVector2Array([p,p+Vector2(width,-rise),p+Vector2(width,height-rise),p+Vector2(0,height)]),Color(tint))

# Head and shoulders only, behind the window rail. Keep the face in the
# front-facing pose even when the road sprite is mirrored.
func portrait(x,y,width,height,look,shirt,hero:Texture2D=null):
	var sheet=hero if hero else Walk.SHEET
	var src=Rect2(79,2 if hero else look*256+2,34,36)
	var dst=Rect2(x-156.75-width*.5,y,width,height)
	draw_texture_rect_region(sheet,dst,src,Color("#ffebd3") if lit else Color("#fff4e6"))
	if hero==null:
		pane(x-width*.28,y+height*.79,width*.56,height*.24,0,shirt.darkened(.25))
		bar(x-width*.17,y+height*.81,width*.26,height*.16,shirt)
		line(x-width*.12,y+height*.78,x+width*.05,y+height*.88,"ebbb86",2.4)

var hitchhiker:=0.0
func jeep_cabin():
	# Split windshield, sun strip, chrome edge and a steering wheel.
	bar(48,146,71,25,"19232c")
	if not parked:
		portrait(93,140,38,37,driver_look,Color("#437984"))
		line(82,172,91,167,"141d29",4.0)
		line(91,167,103,172,"141d29",4.0)
	bar(49,148,69,23,"52959532")
	bar(49,173,69,4,"b9ada0")
	bar(66,147,3,24,"293b48")
	line(51,161,61,149,"adcac968",4.0)
	bar(45,138,75,8,"233139")
	for n in range(48,117,9):bar(n,139,6,4,"ffd778")
	# Narrow headliner above two recessed passenger windows.
	pane(189,143,82,40,16,"191c29")
	pane(192,145,76,33,15,"352d32" if not lit else "503835")
	pane(192,165,76,10,15,"8b4934")
	pane(192,146,76,3,15,"edaa60" if lit else "74524b")
	if hitchhiker>0:
		# Draw in the same centered cell coordinates as the other passengers.
		var seat=Vector2(208-156.75,138+roundi(7*(1-hitchhiker)))
		var gleam=Color(.32,1,.86,.16*hitchhiker)
		draw_circle(seat+Vector2(0,18),17,gleam)
		draw_texture_rect_region(Walk.SHEET,Rect2(seat-Vector2(17,0),Vector2(34,36)),Rect2(79,2,34,36),Color(.61,1,.96,hitchhiker))
		draw_circle(seat+Vector2(0,19),12,gleam)
		for side in [-1,1]:
			var eye=seat+Vector2(side*5,18)
			draw_circle(eye,4,Color(.08,.85,.86,.28*hitchhiker))
			draw_rect(Rect2(eye-Vector2(2,1),Vector2(4,2)),Color(.78,1,.95,hitchhiker))
			draw_rect(Rect2(eye+Vector2(0,1),Vector2(1,5)),Color(.23,.83,.86,.71*hitchhiker))
		for j in 3:draw_rect(Rect2(seat+Vector2(-10+j*3,30),Vector2(2,6)),Color(.64,1,.91,hitchhiker))
	if load_count>=3:portrait(229,130,31,33,(passenger_look+2)%8,Color('43a3a2'))
	if front_seat>=0:
		portrait(208,137+sin(timer*2.6),36,38,front_seat,Color("#ca8043"))
	if load_count>0:
		var shift=2*settle+sin(timer*3)*.8
		portrait(248,128+shift,38,38,passenger_look,passenger_color,passenger_sheet)
	pane(189,180,82,7,16,"701f21")
	pane(189,180,82,3,16,"eb774c")
	pane(187,187,84,5,16,"bcb5a7")
	pane(188,187,82,2,16,"f7dfbe")
	if load_count>0 and settle<.4:
		bar(235,168,9,4,"cf8e64")
		bar(236,167,7,2,"f5bd82")
	bar(226,136,6,41,"262431")
	bar(227,136,3,41,"b4aa9b")
	pane(187,140,84,4,16,"211f29")
	pane(189,140,82,2,16,"e6b369")

func sidecar():
	bar(91,149,57,48,"151d2b")
	bar(95,151,49,43,"273543" if not lit else "513e37")
	bar(95,180,49,14,"694132")
	if load_count>0:
		portrait(120,149+settle*4+sin(timer*3.1),44,45,passenger_look,passenger_color,passenger_sheet)
	bar(91,150,56,45,"6897a623")
	line(94,170,107,151,"d6f8ef61",4.0)
	line(96,178,111,155,"b5e1dc4a",2.0)
	bar(90,194,59,4,"322538")
	bar(90,198,59,4,"f5dfc1")
	bar(90,148,59,3,"151e2c")
	if not parked:
		bar(176,129,37,48,"242534")
		portrait(194,126,40,45,driver_look,Color("#426e75"))
		bar(182,168,23,12,"315766")
		line(182,162,176,166,"36616a",8.0)
		line(208,161,216,168,"376776",8.0)
		bar(212,165,8,6,"d9a06f")
		bar(173,164,8,6,"e9b27b")
		bar(186,170,19,4,"9ba7a4")

# Hand reaches the rail, the leading knee comes up, then the rider ducks
# behind the rear frame / sidecar canopy. No dissolve or second passenger.
func boarding_pose(foot:Vector2,t:float,jeep:bool):
	var dir=-1.0 if jeep else 1.0
	var scale_body=boarding_size.lerp(Vector2.ONE*(1.12 if jeep else 1.34),smoothstep(.32,.91,t))
	var duck=smoothstep(.22,.74,t)*(6.0 if jeep else 12.0)
	var stride=sin(clampf((t-.04)/.66,0,1)*PI)
	var head=Vector2(dir*(duck*.62+stride*2),-56+duck)
	var hip=Vector2(0,-19+duck*.44)
	draw_set_transform(foot-Vector2(156.75,0),dir*duck*.015,scale_body)
	var ink=Color("#201b2a")
	for leg in [-1,1]:
		var bend=stride if leg==1 else sin(smoothstep(.41,.96,t)*PI)*.62
		var shoe=Vector2(dir*leg*(3+5*stride),-1-10*bend)
		var knee=(hip+shoe)*.5+Vector2(dir*(2+6*bend),-2*bend)
		for size in [7.0,4.0]:
			var cloth=ink if size>5 else Color("#48455a")
			draw_polyline(PackedVector2Array([hip,knee,shoe]),cloth,size)
		draw_line(shoe+Vector2(-dir,0),shoe+Vector2(5*dir,0),ink,4)
		draw_line(shoe+Vector2(1*dir,-1),shoe+Vector2(4*dir,-1),Color("#aa7752"),2)
	draw_line(hip+Vector2(0,1),head+Vector2(0,24),ink,17)
	draw_line(hip,head+Vector2(0,24),passenger_color,13)
	draw_line(hip+Vector2(-dir*5,0),head+Vector2(-dir*4,24),passenger_color.darkened(.38),4)
	var row=1 if jeep else 2
	var sheet=passenger_sheet if passenger_sheet else Walk.SHEET
	var source_row=row if passenger_sheet else passenger_look*4+row
	draw_texture_rect_region(sheet,Rect2(head+Vector2(-18,-2),Vector2(36,31)),Rect2(78,source_row*64,36,31))
	var shoulder=head+Vector2(0,27)
	var hand=shoulder+Vector2(dir*(5+6*stride),10-14*stride)
	var rail=295.0 if jeep else 84.0
	hand.x=lerpf(hand.x,clampf((rail-foot.x)/scale_body.x,-16,16),stride)
	var elbow=shoulder.lerp(hand,.5)+Vector2(-dir*2,3)
	draw_polyline(PackedVector2Array([shoulder,elbow,hand]),ink,7)
	draw_line(shoulder,elbow,passenger_color.lightened(.12),5)
	draw_line(elbow,hand,Color("#d89d70"),4)
	draw_circle(hand,2.5,Color("#f4bc83"))
	draw_set_transform(Vector2.ZERO)

func board():
	var jeep=kind==3
	var t=boarding
	var entry=Vector2(304,233) if jeep else Vector2(54,243)
	var seat=Vector2(248,185) if jeep else Vector2(116,210)
	var foot=boarding_from.lerp(entry,smoothstep(0,.52,t))
	foot=foot.lerp(seat,smoothstep(.48,1,t))
	# A short step onto the running board, then lift into the cabin.
	foot.y-=sin(smoothstep(.14,.5,t)*PI)*11+sin(smoothstep(.53,.94,t)*PI)*8
	if jeep:
		# Jeepney rear entrance, non-slip step and vertical grab bar.
		bar(279,135,17,83,"221f27")
		bar(282,141,11,63,"49372d")
		bar(284,142,8,4,"ffcd72")
		bar(283,212,24,7,"716653")
		bar(288,216,5,15,"504b48")
		bar(301,216,5,15,"504b48")
		bar(287,227,32,8,"23212b")
		bar(287,226,32,3,"e1d3b0")
		for x in [290,300,310]:bar(x,230,5,3,"d68e31")
	else:
		bar(50,151,34,75,"152235")
		bar(55,156,25,57,"47352f")
		bar(50,225,35,5,"cecea9")
		bar(36,240,40,6,"232438")
		bar(36,238,40,4,"d2c198")
	boarding_pose(foot,t,jeep)
	# Foreground metalwork hides the legs first as the rider slips inside.
	if jeep:
		if t>.59:
			pane(231,172,50,7,10,"963b32")
			pane(231,172,50,3,10,"e88454")
			pane(231,179,50,6,10,"c2baab")
			pane(234,185,46,10,9,"395789")
		bar(276,134,6,78,"37313a")
		bar(278,135,3,76,"e8d9bb")
		bar(294,144,3,61,"9c9686")
	else:
		if t>.56:
			bar(77,193,72,5,"f4e2be")
			bar(77,199,72,20,"1e4576")
			bar(78,216,70,4,"f3ba4d")
		bar(82,148,5,70,"b0b7b6")
		bar(84,148,2,69,"fbdbab")
		bar(48,145,40,7,"30568d")
		bar(53,151,24,3,"99bcdc")

func lamp(x,y,right):
	if not lit:return
	var start=Vector2(x-156.75,y)
	var end=start+Vector2(190 if right else -190,40)
	for j in 6:
		var w=14.0+j*8
		draw_colored_polygon(PackedVector2Array([start,end+Vector2(0,w),end-Vector2(0,w)]),Color(1,.85,.49,.022))
		draw_circle(start,9+j*5,Color(1,.79,.44,.065))
	draw_circle(start,9,Color("#fffac7"))

func _draw():
	for tyre in TYRES[kind]:wheel(tyre.x,tyre.y-body_y/scale.y,tyre.z,tyre.w)
	if kind==3:
		jeep_cabin()
		if boarding>=0:board()
		bar(176,244,47,5,"a5aba5")
		bar(181,250,34,4,"26212b")
		bar(282,192,7,14,"ff6239" if braking else "a03728")
		lamp(22,212,false)
		lamp(106,216,false)
	elif kind==2:
		bar(104,204,52,16,"183a66")
		bar(111,210,16,5,"ffe19b")
		bar(132,210,14,5,"ffe19b")
		sidecar()
		if boarding>=0:board()
		bar(67,205,6,13,"ff653d" if braking else "982f29")
		lamp(211,194,true)
	elif kind==15:
		lamp(69,147,false)
