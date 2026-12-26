extends Node2D
## Secondary movement in the player's local pixel space. Does not move their feet.
var game
var height=52.
var time=0.
var left=0.
var motion=""
var rest=0.
var pant=false
var fear=false
var active=false
var breath=0.
func setup(g,h):
	game=g
	height=h
	scale=Vector2.ONE*h/50.
	z_index=5

var momentum=Vector2.ZERO
var easing=0.
var distance=0.
var splash=0.
var wet=0.
var lead=1
func travel(step,fast):
	if step.length_squared()<.000001:return
	var speed=1. if fast else .36
	var goal=step.normalized()*speed
	if momentum.dot(goal)<-.08:easing=.14
	momentum=momentum.lerp(goal,.32)
	distance+=step.length()
	var sky=game.ext.view
	if distance>=12:
		distance=0.
		lead=-lead
		if is_instance_valid(sky) and not sky.roof and sky.level>0:
			splash=.31
			if game.expansion.x.gear==0:wet=3.2
			if sky.level>=2 and not game.vigil.prefs.low:game.mission.sounds.play("drop189",-23,randf_range(.85,1.1))
func perform(action):
	motion=action
	left=.82
	active=true
	queue_redraw()

func _process(dt):
	if game==null or game.closing or not is_instance_valid(game.actor) or game.actor!=get_parent():return
	rest-=dt
	if rest>0:return
	var stride=.08 if game.vigil.prefs.low else .045
	dt=stride-rest
	rest=stride
	time+=dt
	var state=game.life.state
	var fight=is_instance_valid(game.modal) and game.modal.name=="EresaHunt"
	if fight and game.modal.frozen:return
	var tired=state.energy<18
	fear=state.fear>70
	var hit=game.world.wild and game.world.wild.watch and game.world.wild.watch.blink>0.
	if left>0.:left=maxf(0.,left-dt)
	if not fight:
		easing=maxf(0.,easing-dt)
		momentum=momentum.move_toward(Vector2.ZERO,dt*3.3)
		game.avatar.rotation=.058*momentum.x
		splash=maxf(0.,splash-dt)
		wet=maxf(0.,wet-dt)
	var should=tired or fear or left>0 or hit or wet>0 or splash>0 or easing>0 or momentum.length_squared()>.002
	if active or should:
		active=should
		pant=tired
		if not fight:
			breath=sin(time*8.) if tired else 0.
			game.avatar.position=Vector2(roundf(sin(time*36.)*2) if hit else 0.,roundf(1.+breath*2.) if tired else 0.)
			if left>0 and motion=="talk":game.avatar.position.y+=roundf(2*sin(left*15.))
			if easing>0.:game.avatar.position.y+=2.
			game.avatar.modulate=Color("ffab96") if hit else Color.WHITE.lerp(Color("aad3f4"),.48*minf(1.,wet))
		queue_redraw()

func _draw():
	if not game or not active:return
	var side=-1 if game.facing==1 else 1
	if splash>0.:
		var phase=1.-splash/.31
		var color=Color(.72,.89,1.,.72*(1.-phase))
		var center=Vector2(lead*4,1)
		draw_set_transform(center,0,Vector2(1,.38))
		draw_arc(Vector2.ZERO,3.+11.*phase,0,TAU,14,color,1.5)
		draw_set_transform(Vector2.ZERO)
		for i in [-2,-1,1,2]:
			var p=center+Vector2(i*6*phase,-sin(phase*PI)*(4+abs(i)*2))
			draw_rect(Rect2(p.round(),Vector2(2,2)),color)
	if left>0 and motion=="wear":
		for j in 4:
			var pos=Vector2(15*cos(j*2.),-4-j*9-(.82-left)*14).round()
			draw_rect(Rect2(pos,Vector2(1,5)),Color(1,.85,.45,left))
			draw_rect(Rect2(pos+Vector2(-2,2),Vector2(5,1)),Color(1,.85,.45,left))
		return
	if fear and game.facing==0:
		for i in [-1,1]:
			draw_line(Vector2(7*i,-33),Vector2(3*i,-35),Color("482836"),1.)
		draw_rect(Rect2(-1,-28,3,2),Color("5f3b3b"))
	if pant or fear:
		for j in 2:
			var u=fposmod(time*.98+j*.51,1.)
			if fear:draw_rect(Rect2(12*side,-42+14*u,2,4),Color(.64,.88,.98,1.-u))
			if pant:draw_circle(Vector2(side*(11+11*u),-32-u*10),2.+u,Color(.81,.93,.97,(1.-u)*.55))
	if left<=0:return
	var u=sin(left*PI/.82)
	var eating=motion in ["sip","eat"]
	var ink=Color("221a26")
	var hand=game.ext.skin_color(Color("e9b179"))
	# Bend the elbow towards the face. Position the hand and prop from the same wrist.
	var wrist=Vector2(13,-17-roundf(11*u))
	if eating:wrist=Vector2(14-roundf(9*u),-17-roundf(10*u))
	elif motion=="clue":wrist=Vector2(12+roundf(4*u),-9-roundf(15*u))
	draw_set_transform(Vector2.ZERO,0,Vector2(side,1))
	var arm=PackedVector2Array([Vector2(8,-20),Vector2(11,-16-roundf(4*u)),wrist])
	draw_polyline(arm,ink,5)
	draw_polyline(arm,hand,3)
	draw_set_transform(Vector2(wrist.x*side,wrist.y),0,Vector2(side,1))
	if motion=="talk":return
	if motion=="phone":
		draw_rect(Rect2(-1,-11,9,15),ink)
		draw_rect(Rect2(0,-10,7,13),Color("395276"))
		draw_rect(Rect2(1,-9,5,9),Color("72dfd7"))
		for y in [-7,-5,-3]:draw_rect(Rect2(2,y,3,1),Color("285575"))
		draw_rect(Rect2(-2,0,5,3),hand)
		return
	if motion in ["sip","eat","cell"]:
		if motion=="sip":
			draw_set_transform(Vector2(wrist.x*side,wrist.y),-.42*u*side,Vector2(side,1))
			draw_rect(Rect2(1,-4,5,6),ink)
			draw_rect(Rect2(2,-3,3,4),Color("9fdada"),false,1)
			draw_rect(Rect2(-5,-6,8,10),ink)
			draw_rect(Rect2(-4,-5,6,8),Color("93cbd1"))
			draw_rect(Rect2(-4,-5,6,1),Color("56392b"))
			draw_rect(Rect2(-4,-4,2,6),Color("e5f7e8"))
		elif motion=="eat":
			draw_rect(Rect2(-5,-5,8,8),Color("6e3828"))
			draw_rect(Rect2(-6,-3,10,4),Color("74381e"))
			draw_rect(Rect2(-5,-3,8,4),Color("ce733c"))
			draw_rect(Rect2(-4,-4,6,4),Color("f2b753"))
			for i in 3:draw_rect(Rect2(-4+2*i,-4,1,2),Color("ffe89e"))
		else:
			draw_rect(Rect2(-2,-10,7,13),Color("183444"))
			draw_rect(Rect2(-1,-8,5,8),Color("80e9bc"))
			draw_rect(Rect2(0,-12,3,2),Color("d3b775"))
		draw_rect(Rect2(-2,0,5,5),ink)
		draw_rect(Rect2(-1,0,4,3),hand)
		return
	if motion=="lamp":
		draw_rect(Rect2(-2,-3,8,6),ink)
		draw_rect(Rect2(-1,-2,7,3),Color("38676a"))
		draw_rect(Rect2(2,-3,2,1),Color("e8b75f"))
		draw_rect(Rect2(5,-5,5,10),ink)
		draw_rect(Rect2(6,-4,3,8),Color("93aca4"))
		draw_rect(Rect2(9,-3,2,6),Color("ffe8a6"))
		draw_colored_polygon(PackedVector2Array([Vector2(11,-3),Vector2(33,-10),Vector2(33,10),Vector2(11,3)]),Color(1.,.86,.49,.19*u))
		draw_rect(Rect2(-2,0,5,4),hand)
		return
	var paper=motion=="clue"
	draw_rect(Rect2(0,-7,11,13),Color("101b28"))
	draw_rect(Rect2(1,-6,9,11),Color("ffe2aa") if paper else Color("375660"))
	if paper:
		for row in 3:draw_rect(Rect2(2,-4+2*row,6,1),Color("956141"))
		draw_circle(Vector2(7,2),1.5,Color("b65135"))
	elif motion=="radio":
		draw_rect(Rect2(1,-14,2,9),Color("131723"))
		for row in 3:draw_rect(Rect2(3,-2+row*2,5,1),Color("78c8ba"))
	else:
		draw_circle(Vector2(6,0),4,Color("131723"))
		draw_circle(Vector2(6,0),2,Color("fcce73") if motion=="lamp" else Color("9ee2ef"))
		if u>.8 and game.vigil.prefs.flash:
			for j in 5:draw_circle(Vector2(6,0),5+3*j,Color(.8,.97,1.,.09))
	draw_rect(Rect2(-1,1,4,4),hand)
