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

var in_seat=false
var momentum=Vector2.ZERO
var easing=0.
var distance=0.
var splash=0.
var wet=0.
var lead=1
var steps_left:=0.
var ascent:=true
func stairs(up):
	steps_left=.56
	ascent=up

var coast=0.
var pivot=0.
var heading=Vector2.ZERO
var startled=0.
var avoid=1.
var drip=0.
func flinch(direction):
	if startled>0.:return
	startled=1.45
	avoid=direction

func stride_pose(dt):
	coast=maxf(0.,coast-dt)
	pivot=maxf(0.,pivot-dt)
	startled=maxf(0.,startled-dt)
	var sky=game.ext.view
	if is_instance_valid(sky) and not sky.roof and sky.level>0 and game.expansion.x.gear==0 and not is_instance_valid(game.modal):
		wet=3.2
	drip=fposmod(time*1.7,1.)
func travel(step,fast):
	if step.length_squared()<.000001:return
	var speed=1. if fast else .36
	var goal=step.normalized()*speed
	if momentum.dot(goal)<-.08:easing=.14
	if heading!=Vector2.ZERO and heading.dot(goal.normalized())<.6:pivot=.17
	heading=goal.normalized()
	coast=.22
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
	left=3.2 if action=="sit" else .82
	active=true
	queue_redraw()

# The phone uses the front cell without changing the player's heading or walk frame.
# Keep the costume, bag and face. Replace the two hanging forearms at the cuffs.
var phone_lift:=0.
var phone_age:=0.
var typing:=0.
var ear:=0.
const Gear=preload("res://scripts/rain_gear.gd")

func update_phone(dt):
	var reading=is_instance_valid(game.modal) and game.modal.get_meta("reading_phone",false)
	var rain=game.avatar.get_node_or_null("RainGear")
	if not reading and phone_lift==0. and ear==0.:
		if rain:rain.folding=false
		return
	var calling=reading and game.modal.get_meta("on_call",false)
	# World time pauses under the phone menu. Fold the canopy on pose time.
	if rain and reading and rain.spread>0.:
		if game.vigil.prefs.low:dt=.35
		rain.folding=true
		rain.umbrella(dt,time)
		if rain.spread>0.:return
	if rain:rain.folding=reading or phone_lift>0.
	ear=move_toward(ear,float(calling),dt*3.6)
	if game.vigil.prefs.low:ear=float(calling)
	var shown=phone_lift>0.
	phone_lift=move_toward(phone_lift,1. if reading else 0.,dt/(.34 if reading else .24))
	if game.vigil.prefs.low:phone_lift=float(reading)
	var replay=is_instance_valid(game.modal) and game.modal.get_meta("holding_book",false)
	if not reading and (replay or (game.modal==null and momentum.length_squared()>.002)):
		# Never cover the first walking frame or the book when replaying.
		phone_lift=0.
	if phone_lift==0.:
		ear=0.
		if rain:rain.folding=false
	if shown!=(phone_lift>0.):
		game.avatar.visible=phone_lift==0.
		var tool=game.expansion.scene.hand
		if is_instance_valid(tool):tool.modulate.a=float(phone_lift==0.)
		phone_age=0.
	phone_age+=dt
	typing=maxf(0.,typing-dt) if reading else 0.

func front_piece(rect:Rect2,dy=0):
	var source=Rect2(rect.position+Vector2(64,0),rect.size)
	draw_texture_rect_region(game.avatar.texture,Rect2(rect.position+Vector2(0,dy),rect.size),source)

func phone_pose():
	var body=game.avatar
	var ratio=body.scale/scale
	var base=body.position/scale-Vector2(32,game.frame_baseline(1))*ratio
	var u=smoothstep(0.,1.,phone_lift)
	var job=game.quest_step>=game.Step.STORE
	var cuff=36 if job else 37
	var ink=Color("211b28")
	var skin=game.ext.skin_color(Color(game.DailyOutfit.COLORS[game.player_role][5]))
	var shade=skin.darkened(.28)
	var rim=skin.lerp(Color("c3fffc"),.44)
	var top=roundi(39.-10.*u)
	var tap=0
	if not game.vigil.prefs.low:
		if typing>0.:tap=[-1,0,1,0][int(typing*16.)%4]
		elif fposmod(phone_age,3.4)>3.19:tap=1
		if u>=1. and sin(phone_age*2.8)<-.65:top+=1
	draw_set_transform(base,0.,ratio)
	var lift=smoothstep(0.,1.,ear)
	var bow=roundi(2.*u*(1.-lift))
	front_piece(Rect2(0,0,64,27),bow)
	front_piece(Rect2(0,27,64,cuff-27))
	front_piece(Rect2(26 if job else 25,cuff,13 if job else 18,46-cuff))
	front_piece(Rect2(0,46,64,18))
	# Read downwards. Incoming notifications illuminate the cheeks, not the hair.
	var eyes=Gear.LIDS[game.player_role][int(job)]
	var row=game.frame_baseline(1)+eyes.z+bow
	var close=Gear.closure(phone_age+.88)
	var worry=game.life.state.fear>55
	for x in [eyes.x,eyes.y]:
		var px=x+32
		var h=4 if game.player_role in ["Maya","Drayber"] else 3
		if close>.01:
			draw_rect(Rect2(px-1,row,4,ceili(h*close)),skin)
			if close>.7:draw_rect(Rect2(px-1,row+h-2,4,1),ink)
		elif bow>0:draw_rect(Rect2(px,row,2,1),shade)
		if worry:
			draw_rect(Rect2(px-1,row-2,3,1),ink)
			draw_rect(Rect2(px+int(x>0),row-3,2,1),ink)
	if lift>.8:
		draw_rect(Rect2(30,25,4,2),skin)
		draw_rect(Rect2(31,25,2,1+int(sin(phone_age*14.)>.45)),Color("774442"))
	else:
		var light=u*(1.-lift)*(.85+.15*sin(phone_age*5.))
		for j in 4:
			draw_rect(Rect2(25+j,19+j,14-2*j,8-j),Color(.52,.96,1.,.067*light))
	# Work in mirrored half-poses. The palm remains wrapped around the phone
	# while the thumb moves on the far (screen) side of the case.
	for s in [-1,1]:
		draw_set_transform(base+Vector2(32*ratio.x,0),0.,Vector2(ratio.x*s,ratio.y))
		var elbow=9 if job else 10
		var bend=roundi(43.-3.*u)
		if lift>0.:
			var target=Vector2(11,24) if s<0 else Vector2(elbow,44)
			var wrist=Vector2(1 if s<0 else 5,top+7).lerp(target,lift).round()
			var arm=PackedVector2Array([Vector2(elbow,cuff),Vector2(elbow+roundi(lift*2),bend-4*lift),wrist])
			draw_polyline(arm,ink,6)
			draw_polyline(arm,shade,4)
			draw_polyline(arm,skin,3)
			if s<0:
				draw_set_transform(base+Vector2(32-wrist.x,wrist.y)*ratio,0.,ratio)
				var width=roundi(8-4*lift)
				draw_rect(Rect2(-4,-8,width,14),ink)
				draw_rect(Rect2(-3,-7,width-2,12),Color("456079"))
				draw_rect(Rect2(-3,-7,width-2,1),Color("8be2db"))
				draw_rect(Rect2(-5,-2,6,6),ink)
				draw_rect(Rect2(-4,-1,4,4),skin)
				draw_rect(Rect2(-4,1,3,1),shade)
			continue
		var grip=top+7
		for layer in 2:
			var radius=3-layer
			var tint=ink if layer==0 else shade
			draw_rect(Rect2(elbow-radius,cuff-1,2*radius,bend-cuff+radius),tint)
			for x in range(5,elbow+1):
				var y=roundi(lerpf(grip,bend,(x-5.)/(elbow-5.)))
				draw_rect(Rect2(x-1,y-radius,2,2*radius),tint)
				if layer:draw_rect(Rect2(x-1,y-2,2,3),skin)
		draw_rect(Rect2(elbow-2,cuff,3,bend-cuff),skin)
		draw_rect(Rect2(3,grip-3,5,6),ink)
		draw_rect(Rect2(4,grip-2,4,4),skin)
		draw_rect(Rect2(4,grip-2,3,1),rim)
		draw_rect(Rect2(4,grip+2,3,1),shade)
		var thumb=grip-3-int(tap==s)
		draw_rect(Rect2(3,thumb-1,4,3),ink)
		draw_rect(Rect2(4,thumb,2,3),skin)
		draw_rect(Rect2(4,thumb,1,1),rim)
		draw_rect(Rect2(5,grip+1,2,1),shade)
	if lift>0.:
		draw_set_transform(Vector2.ZERO)
		return
	draw_set_transform(base+Vector2(32,top)*ratio,0.,ratio)
	# Back cover toward the viewer, glass and screen light toward the reader.
	draw_rect(Rect2(-4,1,8,11),ink)
	draw_rect(Rect2(-3,0,6,13),ink)
	draw_rect(Rect2(-3,1,6,11),Color("335069"))
	draw_rect(Rect2(-3,1,6,1),Color("91f7e6"))
	draw_rect(Rect2(-3,2,1,9),Color("63829a"))
	draw_rect(Rect2(2,2,1,10),Color("1e3141"))
	draw_rect(Rect2(-3,2,3,3),Color("101822"))
	draw_rect(Rect2(-2,3,1,1),Color("71babf"))
	draw_rect(Rect2(0,3,1,1),Color("fff0b0"))
	draw_rect(Rect2(-1,7,2,2),Color("72abaa"))
	for x in [-4,3]:
		draw_rect(Rect2(x,6,1,4),skin)
		draw_rect(Rect2(x,6,1,1),rim)
		draw_rect(Rect2(x,8,1,1),shade)
	draw_set_transform(Vector2.ZERO)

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
	update_phone(dt)
	stride_pose(dt)
	if is_instance_valid(game.modal) or game.mission.locked:steps_left=0.
	steps_left=maxf(0.,steps_left-dt)
	var tired=state.energy<18
	fear=state.fear>70
	var hit=game.world.wild and game.world.wild.watch and game.world.wild.watch.blink>0.
	if left>0.:left=maxf(0.,left-dt)
	if not fight:
		easing=maxf(0.,easing-dt)
		momentum=momentum.move_toward(Vector2.ZERO,dt*3.3)
		var recoil=sin(PI*clampf((1.45-startled)/.42,0.,1.))
		game.avatar.rotation=.058*momentum.x+.055*heading.x*sin(pivot*PI/.17)+avoid*.11*recoil
		splash=maxf(0.,splash-dt)
		wet=maxf(0.,wet-dt)
	var sitting=motion=="sit" and left>0 and coast<=0. and phone_lift==0.
	var riding=game.expansion.community.rolling or sitting
	var should=riding or steps_left>0 or coast>0 or pivot>0 or startled>0 or phone_lift>0. or tired or fear or left>0 or hit or wet>0 or splash>0 or easing>0 or momentum.length_squared()>.002
	if active or should:
		active=should
		pant=tired
		if not fight:
			breath=sin(time*8.) if tired else 0.
			game.avatar.position=Vector2(roundf(sin(time*36.)*2) if hit else 0.,roundf(1.+breath*2.) if tired else 0.)
			if in_seat and not riding:game.avatar.self_modulate.a=1.
			in_seat=riding
			if riding:
				game.avatar.frame=game.HumanWalk.pose(game.facing,0.,false)
				game.avatar.self_modulate.a=0.
			elif game.expansion.x.injury and coast>.06:
				var drag=maxf(0.,sin(time*8.))
				game.avatar.rotation+=.095*drag
				game.avatar.position.y+=roundf(3.*drag)
			if left>0 and motion=="talk":game.avatar.position.y+=roundf(2*sin(left*15.))
			if easing>0.:game.avatar.position.y+=2.
			if phone_lift==0.:
				var settle=sin(clampf(coast/.18,0.,1.)*PI)
				game.avatar.position+=Vector2(roundf(heading.x*settle*2.),roundf(settle*1.6))
				if (game.nearby in ["stairs","downstairs","ligaya_up"] or game.nearby.begins_with("floor")) and coast>.13:
					game.avatar.position.y-=roundf(4.*absf(sin(time*13.)))
				if startled>1.:game.avatar.position.y-=roundf(3.*sin(PI*(startled-1.)/.45))
			if steps_left>0:
				var u=steps_left/.56
				var step=absf(sin(3.*PI*u))
				game.avatar.position.y+=roundf((12 if ascent else -12)*u-4.*step)
				game.avatar.rotation+=.045*sin(3.*PI*u)
			game.avatar.modulate=Color("ffab96") if hit else Color.WHITE.lerp(Color("aad3f4"),.48*minf(1.,wet))
		queue_redraw()

func _draw():
	if not game or not active:return
	var side=-1 if game.facing==1 else 1
	if in_seat and phone_lift==0.:draw_chair(side)
	if in_seat and motion=="sit":return
	if left>0 and motion=="pay":
		var palm=Vector2(side*(8+roundf(10*sin(left*3.8))),-17-roundf(7*sin(left*3.8)))
		draw_line(Vector2(side*6,-19),palm,Color("362634"),6)
		draw_line(Vector2(side*6,-19),palm,game.ext.skin_color(Color(game.DailyOutfit.COLORS[game.player_role][5])),4)
		draw_rect(Rect2(palm-Vector2(5,6),Vector2(12,8)),Color("202a33"))
		draw_rect(Rect2(palm-Vector2(4,5),Vector2(10,6)),Color("89cfa7"))
		draw_circle(palm+Vector2(1,-2),2,Color("367267"))
		return
	if wet>0 and phone_lift==0.:
		var sheen=Color(.58,.82,.94,.58*minf(wet,1.))
		for p in [Vector2(-5,-45),Vector2(-3,-46),Vector2(5,-44),Vector2(-6,-23),Vector2(5,-18)]:
			draw_rect(Rect2(p,Vector2(2,1)),sheen)
		draw_rect(Rect2(7,-36+roundf(drip*drip*31),1,2),sheen)
	if startled>1.08:
		for i in [-1,0,1]:
			draw_line(Vector2(-avoid*10,-38+i*3),Vector2(-avoid*14,-38+i*5),Color("fcd994"),1)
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
	if left>0 and motion=="wear" and phone_lift==0.:
		for j in 4:
			var pos=Vector2(15*cos(j*2.),-4-j*9-(.82-left)*14).round()
			draw_rect(Rect2(pos,Vector2(1,5)),Color(1,.85,.45,left))
			draw_rect(Rect2(pos+Vector2(-2,2),Vector2(5,1)),Color(1,.85,.45,left))
		return
	if phone_lift>0.:
		phone_pose()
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

func draw_chair(side):
	var rim=Color("1f2838")
	var hub=Color("c6d2ce")
	var lateral=game.facing in [1,2]
	var frame=game.avatar.frame
	var ratio=game.avatar.scale/scale
	var crop=game.frame_baseline(frame)-15
	var source=Rect2((frame%game.avatar.hframes)*64,floori(float(frame)/game.avatar.hframes)*64,64,crop)
	var bottom=Vector2(-32.*ratio.x,-13.-crop*ratio.y)
	draw_texture_rect_region(game.avatar.texture,Rect2(bottom,source.size*ratio),source)
	draw_rect(Rect2(-12,-14,24,9),rim)
	draw_rect(Rect2(-10,-13,20,4),Color("387c89"))
	if game.facing==3:draw_rect(Rect2(-10,-29,20,19),Color("346576"))
	if lateral:
		var leg=PackedVector2Array([Vector2(0,-14),Vector2(10*side,-12),Vector2(10*side,-6)])
		draw_polyline(leg,rim,8.)
		draw_polyline(leg,Color("496785"),5.)
		draw_rect(Rect2(11*side-4,-8,9,4),rim)
	if not game.expansion.community.rolling:
		if is_instance_valid(game.counter_life) and game.counter_life.seated>0.:
			for j in [-1,1]:
				var start=Vector2(j*4,-13)
				var bend=Vector2(j*6,-9)
				var ankle=Vector2(j*6,-3)
				var leg=PackedVector2Array([start,bend,ankle])
				draw_polyline(leg,rim,9.)
				draw_polyline(leg,Color("58687e"),6.)
				draw_rect(Rect2(ankle-Vector2(4,1),Vector2(9,4)),rim)
				draw_rect(Rect2(ankle-Vector2(3,1),Vector2(7,2)),Color("c58959"))
			return
		draw_rect(Rect2(-13,-12,26,4),Color("ad704f"))
		for x in [-11,9]:draw_rect(Rect2(x,-8,3,9),Color("654534"))
		return
	for edge in [-1,1]:
		var k=Vector2(edge*12,-10)
		if lateral:
			var large=edge!=side
			var radius=10 if large else 4
			k=Vector2(edge*(7 if large else 12),-radius)
			draw_circle(k,radius,rim)
			draw_arc(k,radius-2.,0,TAU,22,hub,1.25)
			var spin=side*(game.anim*8.)
			if large:
				for i in 6:draw_line(k,k+Vector2.from_angle(spin+i*PI/3)*7,Color("899aa3"),1.)
			draw_circle(k,2,hub)
		else:
			draw_rect(Rect2(11*edge-2,-21,5,21),rim)
			draw_rect(Rect2(11*edge-1,-19,2,17),hub)
			draw_rect(Rect2(5*edge-3,-6,7,6),Color("39495a"))
			draw_rect(Rect2(5*edge-3,-2,7,1),hub)
