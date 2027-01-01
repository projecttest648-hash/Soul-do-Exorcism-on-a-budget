extends Node2D
const Grip=preload("res://scripts/kumpas.gd")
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
	sprite.self_modulate.a=0.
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

# The actor on the pavement and the passenger inside share a walk sheet,
# a hair style and a shirt. All coordinates here are in the vehicle's art cell.
const Walk=preload("res://scripts/human_walk.gd")
var passenger_look:=7
var passenger_id:=-1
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
	passenger_id=-1
	boarding=-1
	settle=0
	queue_redraw()

func seat_player(sheet:Texture2D,driver:int):
	passenger_sheet=sheet
	passenger_id=-1
	driver_look=driver
	load_count=1
	parked=false
	queue_redraw()

func take_step(rider:Walk):
	passenger_id=rider.identity
	passenger_sheet=null
	passenger_look=floori(rider.first_frame/16.)
	passenger_color=Color(Walk.SHIRTS[passenger_id])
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
func portrait(x,y,width,height,look,shirt,hero:Texture2D=null,identity:=-1):
	var sheet=hero if hero else Walk.SHEET
	var src=Rect2(79,2 if hero else look*256+2,34,36)
	if identity>=0:
		sheet=Walk.tile(identity,32)
		src=Rect2(15,2,34,36)
	var dst=Rect2(x-156.75-width*.5,y,width,height)
	draw_texture_rect_region(sheet,dst,src,Color("#ffebd3") if lit else Color("#fff4e6"))
	if hero==null and identity<0:
		pane(x-width*.28,y+height*.79,width*.56,height*.24,0,shirt.darkened(.25))
		bar(x-width*.17,y+height*.81,width*.26,height*.16,shirt)
		line(x-width*.12,y+height*.78,x+width*.05,y+height*.88,"ebbb86",2.4)

var hitchhiker:=0.0
var haunting_age:=0.
const MASK=[
 "....hhhhhh....",
 "...hmmmhmhh...",
 "..hmnnmhhhah..",
 ".hhnmhmmhhhhh.",
 ".hmhhsppshmhh.",
 ".hhhspppppshh.",
 ".hhphsppshphh.",
 "mhphhhpphhhpmm",
 "mhphwhpphwhphm",
 "hhpshsssshpshm",
 "hhsstpppptsshh",
 "hhhsthpphtshhh",
 "hhhspphhppshhh",
 "hhmhhsssshhhmh",
 "hmaammssmmaamh",
 "mnaapaaaaapaam"]
const INK={"h":"081021","m":"122d40","n":"2a555b","s":"599792","p":"bbebc9","w":"fffcd2","t":"389a98","a":"57948a"}
func haunted_seat(foot:float):
	if hitchhiker<=0.:return
	var from_glass=Vector2(213-156.75,foot-138)
	var dip=roundi(10*(1.-hitchhiker))
	var turn=smoothstep(1.6,2.28,haunting_age)
	var hold=smoothstep(1.55,1.95,haunting_age)*(1.-smoothstep(2.45,3.,haunting_age))
	var still=haunting_age>=2.65
	draw_rect(Rect2(from_glass+Vector2(-14,0),Vector2(28,36)),Color(.04,.13,.19,.9*hitchhiker))
	for r in MASK.size():
		var y=roundi(2.25*r)+dip
		if y>=35:break
		var shift=roundi((r-10.)*.25*turn)
		for k in 14:
			var key=MASK[r][k]
			if key==".":continue
			if r==8 and key=="w" and haunting_age>1.92 and haunting_age<2.075:key="h"
			var col=Color(INK[key])
			var x=2*k-14+shift
			if x< -14 or x>12:continue
			col.a=hitchhiker
			if still:col.a*=clampf(1.-(1.-hitchhiker)*(1.+.035*r+.18*sin(k*5+r)),0.,1.)
			if key=="w":
				x-=roundi(turn)
				draw_circle(from_glass+Vector2(x+1,y+1),4,Color(.1,1.,.85,.22*col.a))
			draw_rect(Rect2(from_glass+Vector2(x,y),Vector2(2,mini(3,36-y))),col)
	if hold>.0:
		for side in [-1,1]:
			var pos=from_glass+Vector2(9*side-4,35.-roundi(6.*hold))
			draw_rect(Rect2(pos,Vector2(8,6)),Color(.04,.11,.17,hold))
			for j in 3:
				draw_rect(Rect2(pos+Vector2(j*3,1),Vector2(2,3+posmod(j,2))),Color(.69,.9,.75,hold))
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
	var src=Rect2(78,source_row*64,36,31)
	if passenger_id>=0:
		sheet=Walk.tile(passenger_id,32+row)
		src=Rect2(14,0,36,31)
	draw_texture_rect_region(sheet,Rect2(head+Vector2(-18,-2),Vector2(36,31)),src)
	var shoulder=head+Vector2(0,27)
	var hand=shoulder+Vector2(dir*(5+6*stride),10-14*stride)
	var rail=295.0 if jeep else 84.0
	hand.x=lerpf(hand.x,clampf((rail-foot.x)/scale_body.x,-16,16),stride)
	var wrist=Grip.arm(self,shoulder,hand,dir,Color("e8aa72"),passenger_color)
	Grip.palm(self,wrist,dir,Color("e8aa72"),"hold" if stride>.55 else "loose")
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

const Paint=preload("res://scripts/pasada_art.gd")
func _draw():
	var foot:=float(get_parent().get_meta("ground"))/absf(scale.y)
	var left:=kind!=2
	draw_set_transform(Vector2(0,foot),0,Vector2(-1 if left else 1,1))
	Paint.paint(self,{3:0,2:1,15:3}[kind],angle,296. if kind==3 else 260.,1.31 if kind==3 else 1.09)
	draw_set_transform(Vector2.ZERO)
	if kind in [2,3]:
		if kind==3:
			if get_parent().has_meta("depot"):
				for slot in [182,213,244]:
					bar(slot-13,foot-139,27,36,"18263a")
					bar(slot-12,foot-138,24,16,"243746")
					line(slot-10,foot-120,slot+5,foot-136,"44576b",2.)
					bar(slot-12,foot-108,24,5,"854236")
			if front_seat>=0:portrait(182,foot-135,26,33,front_seat,Color("#ca8043"))
			if load_count>0:portrait(244,foot-139+2*settle,29,34,passenger_look,passenger_color,passenger_sheet,passenger_id)
			if hitchhiker>0:haunted_seat(foot)
		elif load_count>0:portrait(117,foot-125+2*settle,39,39,passenger_look,passenger_color,passenger_sheet,passenger_id)
		if boarding>=0:board()
		if braking:bar(292 if kind==3 else 38,foot-52,9,10,"ff6239")
		lamp(18 if left else 272,foot-52,not left)
	else:lamp(61,foot-94,false)
