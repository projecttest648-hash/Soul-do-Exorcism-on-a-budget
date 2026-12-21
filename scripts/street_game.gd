extends Node2D
## One continuous possession on a 488 x 190 court, shown at two scales.
const WALK := preload("res://assets/barangay-walk-v19.png")
const PLAY := 13.0
const SIZE := Vector2(488,190)
const FINISH := [Vector2(128,1),Vector2(27,-62),Vector2(2,52),Vector2(119,-44),Vector2(145,58)]
const GUARD := [Vector2(193,2),Vector2(78,-68),Vector2(53,66),Vector2(157,-54),Vector2(187,48)]
const BREAK := [Vector2(-110,-2),Vector2(60,-65),Vector2(-35,64),Vector2(-41,-38),Vector2(54,23)]
const SET := [Vector2(7,3),Vector2(140,-60),Vector2(-67,53),Vector2(65,-36),Vector2(101,50)]
const INK := Color("#261c26")
const SKINS := [Color("#da9760"),Color("#b97951"),Color("#efb07b"),Color("#c78753"),Color("#e49a64")]

class Hooper extends Node2D:
	var team: int
	var number: int
	var stride := 0.0
	var run := 0.0
	var jump := 0.0
	var arms := 0.0
	var handling := false
	var bounce := 0.0
	var face := 1
	var defending := false
	var shade: Polygon2D

	func limb(a: Vector2, b: Vector2, c: Vector2, skin: Color) -> void:
		var points := PackedVector2Array([a,b,c])
		draw_polyline(points,INK,3.6)
		draw_polyline(points,skin,2.0)
		draw_circle(c,1.45,INK)
		draw_circle(c,0.94,skin.lightened(0.08))

	func _draw() -> void:
		var jersey := Color("#ed5542") if team==0 else Color("#379dea")
		var trim := Color("#fff0bb")
		var skin: Color = SKINS[(number+2*team)%5]
		var bob := absf(sin(stride))*run*0.95
		draw_set_transform(Vector2(0,-jump-bob),0,Vector2(face,1))
		for d: int in [-1,1]:
			var leg := cos(stride)*run*d
			var heel := Vector2(2.6*d+leg*3.3,-1+bob-maxf(0,-sin(stride)*d)*run*2.6-jump*0.18)
			limb(Vector2(1.6*d,-8),Vector2(2.6*d+leg*2.0+1,-4.6),heel,skin.darkened(0.15 if d==-1 else 0.0))
			draw_rect(Rect2(heel+Vector2(-1.5,-1.3),Vector2(4.7,2.6)),INK)
			draw_rect(Rect2(heel+Vector2(-1,-0.7),Vector2(3.7,1)),trim)
		var swing := run*cos(stride)*2.4
		var reach := Vector2(6.5,-11.5+swing)
		if defending: reach = Vector2(6,-15+swing)
		if handling: reach = Vector2(7,-12+bounce*4)
		reach = reach.lerp(Vector2(6,-24),arms)
		limb(Vector2(2,-15),Vector2(5,-12-7*arms),reach,skin.darkened(0.12))
		draw_rect(Rect2(-4.5,-11,9,5),INK)
		draw_rect(Rect2(-3.5,-10,7,3.1),jersey.darkened(0.52))
		draw_rect(Rect2(-3.5,-8,1,1.5),trim)
		draw_rect(Rect2(-4.2,-17,8.4,8),INK)
		draw_rect(Rect2(-3.4,-16.5,6.8,6.6),jersey)
		draw_rect(Rect2(-3.4,-16,1.3,6),jersey.darkened(0.32))
		draw_rect(Rect2(-1.8,-10.9,5.1,0.8),trim)
		# Small white jersey numbers, legible from either direction.
		var digits := [0x2492,0x73e7,0x73cf,0x5bc9,0x79cf]
		for i in range(15):
			if digits[number] & (1 << (14-i)):
				draw_rect(Rect2(0.4+face*(i%3-1)*0.83,-15.6+floori(i/3.0)*0.83,0.88,0.88),trim)
		var other := Vector2(-5,-10-swing)
		if defending: other = Vector2(-6,-14.5-swing)
		limb(Vector2(-3,-15),Vector2(-5,-13-4*arms),other.lerp(Vector2(1,-23),arms),skin)
		# Use the barangay pedestrian's side profile with the home team's colors.
		draw_texture_rect_region(WALK,Rect2(-6,-27,13,11),Rect2(16,1666,32,27),Color.WHITE.lerp(skin,0.32))
		if number==1 or number==4:
			draw_rect(Rect2(-5.6,-22.8,10.4,1.2),jersey.lightened(0.2))
			draw_rect(Rect2(-6.8,-22.8,2,1.8),jersey)

const Ball=preload("res://scripts/basketball.gd")

var players: Array[Hooper] = []
var ball := Ball.new(4.5,18.0)
var ball_shadow: Polygon2D
var center: Vector2
var ratio: Vector2
var unit: float
var rim: Vector2
var ball_handler := 0
var action := "dribble"

func shadow(radius: Vector2) -> Polygon2D:
	var node := Polygon2D.new()
	var points := PackedVector2Array()
	for i in range(16):
		points.append(Vector2.from_angle(i*TAU/16)*radius)
	node.polygon = points
	node.color = Color("#18152268")
	node.z_index = -2
	add_child(node)
	return node

func setup(world) -> void:
	name = "StreetBasketball"
	var left_hoop = world.baskets[0]
	center = (left_hoop.position+world.baskets[1].position)/2.0-Vector2(0,2)
	ratio = Vector2(128,50)/SIZE if world.kind=="hub" else Vector2.ONE
	unit = 0.45 if world.kind=="hub" else 1.0
	rim = world.baskets[1].transform*Vector2(41,-59)-center
	for i in range(10):
		var boy := Hooper.new()
		boy.name = ("Red" if i<5 else "Blue")+str(1+i%5)
		boy.team = int(i/5.0)
		boy.number = i%5
		boy.scale = Vector2.ONE*unit*(0.92+0.02*(i%5))
		boy.stride = float(i)*1.7
		boy.shade = shadow(Vector2(7,2.4)*unit)
		players.append(boy)
		add_child(boy)
	ball_shadow = shadow(Vector2(4,1.5)*unit)
	ball.scale = Vector2.ONE*(0.56 if unit<1 else 1.0)
	add_child(ball)

func target(slot: int, defending: bool, t: float) -> Vector2:
	# The last defender collects the ball under the basket. The next play
	# begins on that exact spot, with the two teams switching directions.
	var start: Vector2 = (FINISH if defending else GUARD)[slot]*Vector2(-1,1)
	var finish: Vector2 = (GUARD if defending else FINISH)[slot]
	var field: Vector2 = BREAK[slot]
	var setup_point: Vector2 = SET[slot]
	if defending:
		field += Vector2(39+slot*4,10 if slot%2 else -8)
		setup_point += Vector2(42,-12 if slot%2 else 12)
	var delay := slot*0.15
	var p := start.lerp(field,smoothstep(delay,3.9+delay,t))
	p = p.lerp(setup_point,smoothstep(3.95+delay,7.0+delay,t))
	p = p.lerp(finish,smoothstep(7.6+delay,10.85+delay,t))
	var drift := smoothstep(0,1,t)*(1-smoothstep(9.8 if slot==0 else 12.1,11.0 if slot==0 else PLAY,t))
	return p+Vector2(7.0*sin(t*2+slot),6.0*sin(t*2.3+slot*1.7))*drift

func update_game(seconds: float, delta: float, hero: Vector2) -> void:
	var play := floori(seconds/PLAY)
	var attack := play%2
	var direction := 1 if attack==0 else -1
	var t := fmod(seconds,PLAY)
	var wing := 1 if (int(play/2.0))%2==0 else 2
	var chain := [0,wing,3-wing,4 if wing==1 else 3,0]
	var times := [1.40,4.5,6.55,8.38]
	var passes := [0.64,0.85,0.66,0.60]
	var receiver := -1
	var progress := 0.0
	ball_handler = attack*5
	action = "dribble"
	for k in range(4):
		if t < times[k]: break
		if t < times[k]+passes[k]:
			action = "pass"
			receiver = attack*5+chain[k+1]
			progress = (t-times[k])/passes[k]
			break
		ball_handler = attack*5+chain[k+1]
	if t >= 11: action = "shot" if t<12.12 else "rebound"
	var phase := fmod(t,0.53)/0.53
	var bounce := pow(2*phase-1,2.0)*smoothstep(0,0.18,t)
	for k in range(4):
		bounce *= smoothstep(0,0.23,absf(t-times[k]))*smoothstep(0,0.23,absf(t-times[k]-passes[k]))
	for i in range(10):
		var boy := players[i]
		boy.defending = boy.team != attack
		var p := target(i%5,boy.defending,t)
		var feet := center+p*ratio*Vector2(direction,1)
		var displacement := feet-boy.position
		var speed := displacement.length()/maxf(0.001,delta*ratio.x) if delta>0 else 0.0
		boy.run = clampf(speed/28.0,0,1)
		boy.stride += delta*(8.5+minf(speed,100.0)*0.075)
		boy.face = direction*(-1 if boy.defending else 1)
		if absf(displacement.x)>delta*ratio.x*24 and delta>0: boy.face=1 if displacement.x>0 else -1
		boy.handling = i==ball_handler and action=="dribble"
		if boy.handling: boy.face=direction
		boy.bounce = bounce
		var shooting := i==attack*5 and t>10.45
		boy.jump = 9*maxf(0.0,1.0-pow((t-11)/0.37,2)) if shooting else 0.0
		boy.arms = smoothstep(10.5,10.94,t)*(1.0-smoothstep(11.24,11.56,t)) if shooting else 0.0
		if action=="pass" and i==ball_handler: boy.arms=0.46*(1.0-progress)
		if boy.defending and i%5==0:
			boy.arms=smoothstep(10.3,11.0,t)*(1-smoothstep(11.8,12.9,t))
			boy.jump=6.0*maxf(0,1-pow((t-11.2)/0.34,2))
		boy.position = feet
		boy.z_index = int(feet.y)
		boy.shade.position = feet
		boy.modulate.a = lerpf(0.32,1.0,smoothstep(8,22,feet.distance_to(hero)))
		boy.queue_redraw()
	var handler := players[ball_handler]
	var ground := handler.position+Vector2(8*direction,0)*unit
	var height := lerpf(12.0-8.0*bounce,25.0,handler.arms)*unit+handler.jump*unit
	if action=="pass":
		ground = ground.lerp(players[receiver].position+Vector2(8*direction,0)*unit,progress)
		height = (13.0+4.0*progress*(1-progress)*11.0)*unit
	elif action=="shot" or action=="rebound":
		var hoop := center+Vector2(direction*rim.x,2)
		var rim_height := 2.0-rim.y
		if action=="shot":
			var u := (t-11)/1.12
			ground = ground.lerp(hoop,u)
			height = lerpf(34*unit,rim_height,u)+4*u*(1-u)*30.0*unit
		else:
			var u := (t-12.12)/0.88
			ground = hoop.lerp(players[(1-attack)*5].position-Vector2(8*direction,0)*unit,u)
			height = lerpf(rim_height,4*unit,pow(u/0.7,2)) if u<0.7 else lerpf(4*unit,12*unit,1-pow((1-u)/0.3,2))
	ball.position = ground-Vector2(0,height)
	ball.z_index = int(ground.y)+2 if action=="dribble" else 395
	ball.spin(-0.58+t*direction*5.9)
	ball_shadow.position = ground
	ball_shadow.modulate.a = 1.0-clampf(height/(90*unit),0,0.82)
	ball_shadow.scale = Vector2.ONE*(1.0+minf(height/(150*unit),0.48))
