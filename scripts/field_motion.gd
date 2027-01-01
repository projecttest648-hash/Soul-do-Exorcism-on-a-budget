extends Node2D
## Secondary movement in the player's local pixel space. Does not move their feet.
const Grip=preload("res://scripts/kumpas.gd")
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
var acting=false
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
	left=3.2 if action=="sit" else 1.56 if action in ["pay","purchase"] else .96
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
	var cuff=35
	var ink=Color("211b28")
	var skin=game.ext.skin_color(Color(game.DailyOutfit.COLORS[game.player_role][5]))
	var shade=skin.darkened(.28)
	var rim=skin.lerp(Color("c3fffc"),.44)
	var top=roundi(34.-5.*u)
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
	front_piece(Rect2(25,cuff,14,46-cuff))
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
	# The holding hand drives the case from the reading pose up to the ear.
	var fingers=[]
	var slide=Vector2(32,top+7).lerp(Vector2(20,22.5),lift)
	var breadth=roundi(4.-2.*lift)
	for s in [-1,1]:
		var base_arm=Vector2(32+9*s,30)
		var target=Vector2(32+s*5,top+7)
		target=target.lerp(Vector2(18.,24.) if s<0 else Vector2(42,42),lift)
		fingers.append(Grip.arm(self,base_arm,target,s,skin,shirt_color(),Vector2(.82*s,1.4)))
	var x0=roundi(slide.x)-breadth
	var y0=roundi(slide.y)-7
	draw_rect(Rect2(x0,y0,2*breadth,14),ink)
	draw_rect(Rect2(x0+1,y0+1,2*breadth-2,12),Color("335069"))
	draw_rect(Rect2(x0+1,y0+1,2*breadth-2,1),Color("9aeee2"))
	draw_rect(Rect2(x0+1,y0+2,1,9),Color("63829a"))
	if breadth>2:
		draw_rect(Rect2(x0+1,y0+2,3,5),Color("101822"))
		for j in [3,5]:draw_rect(Rect2(x0+2,y0+j,1,1),Color("81d4cd"))
		draw_rect(Rect2(x0+4,y0+3,1,1),Color("fff2b8"))
		draw_rect(Rect2(x0+3,y0+8,2,2),Color("72abaa"))
	for idx in 2:
		var hand=fingers[idx]
		var s=1 if idx==0 else -1
		var keep=idx==0 or lift<.22
		Grip.palm(self,hand,s,skin,"hold" if keep else "loose")
		if keep:
			var knuckle=hand+Vector2(s*1.6,-2.-int(tap==-s))
			draw_rect(Rect2(knuckle,Vector2(1.5,1.5)),rim)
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
	if motion=="sit" and is_instance_valid(game.counter_life) and game.counter_life.seated>0.:left=1.
	elif left>0.:left=maxf(0.,left-dt)
	if not fight:
		easing=maxf(0.,easing-dt)
		momentum=momentum.move_toward(Vector2.ZERO,dt*3.3)
		var recoil=sin(PI*clampf((1.45-startled)/.42,0.,1.))
		game.avatar.rotation=.058*momentum.x+.055*heading.x*sin(pivot*PI/.17)+avoid*.11*recoil
		splash=maxf(0.,splash-dt)
		wet=maxf(0.,wet-dt)
	var leaving=is_instance_valid(game.counter_life) and game.counter_life.rising>0.
	var sitting=((motion=="sit" and left>0) or leaving) and coast<=0. and phone_lift==0.
	var riding=game.expansion.community.rolling or sitting
	var should=riding or holding_purchase() or steps_left>0 or coast>0 or pivot>0 or startled>0 or phone_lift>0. or tired or fear or left>0 or hit or wet>0 or splash>0 or easing>0 or momentum.length_squared()>.002
	if active or should:
		active=should
		pant=tired
		if not fight:
			breath=sin(time*8.) if tired else 0.
			game.avatar.position=Vector2(roundf(sin(time*36.)*2) if hit else 0.,roundf(1.+breath*2.) if tired else 0.)
			var was_hidden=in_seat or acting
			in_seat=riding
			acting=active_pose()
			if was_hidden and not riding and not acting:game.avatar.self_modulate.a=1.
			if acting:game.avatar.self_modulate.a=0.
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
	if phone_lift>0.:
		phone_pose()
		return
	if in_seat:
		if game.expansion.community.rolling:draw_chair(side)
		else:desk_pose()
		return
	if acting:
		upper(motion)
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
	if fear and game.facing==0:
		for i in [-1,1]:
			draw_line(Vector2(7*i,-33),Vector2(3*i,-35),Color("482836"),1.)
		draw_rect(Rect2(-1,-28,3,2),Color("5f3b3b"))
	if pant or fear:
		for j in 2:
			var u=fposmod(time*.98+j*.51,1.)
			if fear:draw_rect(Rect2(12*side,-42+14*u,2,4),Color(.64,.88,.98,1.-u))
			if pant:draw_circle(Vector2(side*(11+11*u),-32-u*10),2.+u,Color(.81,.93,.97,(1.-u)*.55))
	return

# All points are relative to the character's feet in local pixel units.
func segments(points,col,width):
	for i in range(1,points.size()):
		draw_line(points[i-1],points[i],col,width)
		draw_circle(points[i-1],width*.5,col)
func sprite_part(frame,x,y,w,h,at,ratio):
	var uv=Vector2((frame%4)*64,floori(frame/4.)*64)
	draw_texture_rect_region(game.avatar.texture,Rect2(at+Vector2(x,y)*ratio,Vector2(w,h)*ratio),Rect2(uv+Vector2(x,y),Vector2(w,h)))
func skin_tone():
	return game.ext.skin_color(Color(game.DailyOutfit.COLORS[game.player_role][5]))
func shirt_color():
	return Color(game.DailyOutfit.COLORS[game.player_role][0])
func holding_purchase():
	if motion!="purchase" or not is_instance_valid(game.counter_life):return false
	var age=game.counter_life.tick-game.counter_life.paid_at
	return age>=0. and age<6.
func active_pose():
	return (left>0. or holding_purchase()) and motion in ["sip","drink","eat","cell","pay","purchase","talk","clue","lamp","radio","camera"] and phone_lift<=0. and not in_seat and coast<=0.
func upper(action):
	var paying=action in ["pay","purchase"]
	var t=clampf(1.-left/(1.56 if paying else .96),0.,1.)
	var u=smoothstep(0.,.39,t)*(1.-smoothstep(.62,.99,t))
	if paying:u=smoothstep(.05,.28,t)*(1.-smoothstep(.64,.96,t))
	var drinking=action in ["sip","drink","eat"]
	var row=0 if drinking or action in ["camera","cell","radio","lamp","clue"] else game.facing
	var body=game.avatar
	var frame=game.HumanWalk.pose(row,0.,false)
	var ratio=body.scale/scale
	var lean=Vector2.ZERO
	var start=-Vector2(32,game.frame_baseline(frame))*ratio+lean
	var col=skin_tone()
	var ink=Color("241e2a")
	var side=-1 if row==1 else 1
	var profile=row in [1,2]
	var two=action in ["clue","camera"]
	var cloth=shirt_color()
	sprite_part(frame,0,0,64,35,start,ratio)
	if profile:
		sprite_part(frame,0,35,25,11,start,ratio)
		sprite_part(frame,38,35,26,11,start,ratio)
		draw_rect(Rect2(-5,-24,10,12),ink)
		draw_rect(Rect2(-4,-23,8,10),cloth.darkened(.16))
	else:
		sprite_part(frame,25,35,14,11,start,ratio)
	sprite_part(frame,0,46,64,18,start-lean,ratio)
	var hands=[]
	for s in [-1,1]:
		if profile and s!=side:continue
		var base=Vector2(s*8.5 if not profile else 0.,start.y+30.*ratio.y)
		var rest_at=Vector2(s*(9.7 if not profile else 0.),-15.)
		if two:rest_at=Vector2(s*6.6,-16.5)
		var target=Vector2(17*s,-24)
		if row==3:target=Vector2(15*s,-31.)
		if profile:target=Vector2(s*11.5,-24.5)
		if drinking:target=Vector2(5.5,-27.5)
		if action in ["radio","lamp","cell"]:target=Vector2(6,-23.)
		if two:target=Vector2(s*6.6,-25.)
		var a=u if s==side or two else 0.
		var end=rest_at.lerp(target,a)
		end.y-=sin(a*PI)*1.1
		if paying and s==side:
			end+=Vector2(1.2*s,2.)*smoothstep(.33,.43,t)*(1.-smoothstep(.45,.57,t))
		var hand=Grip.arm(self,base,end,s,col,cloth,Vector2(s*(.18 if profile else .92),1.4))
		hands.append(hand)
		if not two and s!=side:Grip.palm(self,hand,s,col,"loose")
	var wrist=hands[-1]
	if action=="talk":
		Grip.palm(self,wrist,side,col,"open" if u>.47 else "loose")
		return
	if paying:
		var style="cash"
		if t<.36:Grip.bill(self,wrist,side)
		elif t<.47:style="open"
		elif t<.73:
			Grip.coin(self,wrist+Vector2(2*side,-2.5))
			style="lap"
		else:
			style="handle"
			if holding_purchase():
				Grip.bag(self,wrist)
		Grip.palm(self,wrist,side,col,style)
		return
	if two:
		var center=(hands[0]+hands[1])*.5
		var w=7.4
		draw_rect(Rect2(center-Vector2(w,6),Vector2(w*2.,10)),ink)
		if action=="clue":
			draw_rect(Rect2(center-Vector2(w-1,5),Vector2(2*w-2.,8)),Color("ffdda3"))
			for j in 3:draw_rect(Rect2(center+Vector2(-4,-4+2*j),Vector2(7-j,1)),Color("895542"))
		else:
			draw_rect(Rect2(center-Vector2(w-1.,5),Vector2(2*w-2.,7)),Color("48586a"))
			draw_circle(center-Vector2(0,1),4,ink)
			draw_circle(center-Vector2(0,1),2,Color("73aebd"))
			draw_rect(Rect2(center+Vector2(4,-4),Vector2(2,1)),Color("f2cc79"))
		for i in 2:Grip.palm(self,hands[i],1 if i==0 else -1,col,"hold")
		return
	draw_set_transform(wrist,(-.46*u if drinking else 0.),Vector2(side,1))
	if action in ["drink","sip","eat","cell"]:
		if action=="eat":
			draw_circle(Vector2(-2,-3),5,Color("6e3828"))
			draw_circle(Vector2(-2,-3),4,Color("de8a42"))
			draw_rect(Rect2(-4,-5,5,2),Color("fdcd78"))
		else:
			draw_rect(Rect2(-6,-7,9,11),ink)
			draw_rect(Rect2(-5,-6,7,9),Color("83b8c5" if action!="cell" else "6de3a2"))
			draw_rect(Rect2(-4,-5,2,7),Color("d6faff"))
			draw_rect(Rect2(-5,-6,7,1),Color("51627a"))
			if action=="cell":draw_rect(Rect2(-3,-9,3,2),ink)
	else:
		draw_rect(Rect2(-4,-8,8,12),ink)
		draw_rect(Rect2(-3,-7,6,10),Color("4a6567"))
		if action=="lamp":draw_rect(Rect2(-4,-8,8,3),Color("ffdf90"))
		else:
			draw_rect(Rect2(-3,-13,1,6),ink)
			draw_rect(Rect2(-2,-6,4,3),Color("79f0c2"))
	draw_set_transform(Vector2.ZERO)
	Grip.palm(self,wrist,1,col,"hold")
func desk_pose():
	var q=game.counter_life
	var stool=q.seated<=0. and q.rising<=0.
	var study=not stool and game.facing==3
	var typing_keys=study and game.world.kind=="302"
	var frame=game.HumanWalk.pose(0 if stool else game.facing,0.,false)
	var blend=1. if stool else (smoothstep(.015,.32,q.seated) if q.seated>0. else smoothstep(.0,.2,q.rising))
	if study:draw_set_transform(Vector2(0,roundf(-5*blend)),0.)
	var ratio=game.avatar.scale/scale
	var floor_y=game.frame_baseline(frame)
	var lean=roundf((12. if typing_keys else 6.)*blend) if study else 0.
	var yy=-floor_y*ratio.y+roundf(6.*blend)-lean
	var pos=Vector2(-32*ratio.x,yy)
	var cloth=shirt_color()
	var ink=Color("231a28")
	var leg_color=Color(game.DailyOutfit.COLORS[game.player_role][3])
	var skin=skin_tone()
	if stool:
		draw_rect(Rect2(-13,-12,26,4),Color("ad704f"))
		for x in [-11,9]:draw_rect(Rect2(x,-8,3,9),Color("654534"))
	var beat=q.seated if q.seated>0. else 0.
	var writing=study and not typing_keys
	var a=clampf(beat-.4,0.,1000.)
	var stroke=fposmod(a,1.22)
	var line=posmod(int(a/1.22),3)
	var travel=smoothstep(0.,.82,stroke)*(1.-smoothstep(.91,1.21,stroke))
	if study and blend>.2:
		if writing:
			# Slide the paper to the reader's edge instead of reaching to the back of the table.
			var page=Vector2(6,-42)
			draw_rect(Rect2(page+Vector2(-1,-1),Vector2(16,13)),Color("693f29"))
			draw_rect(Rect2(page,Vector2(15,11)),Color("fae1a7"))
			draw_rect(Rect2(page+Vector2(2,1),Vector2(1,9)),Color("dc9067"))
			for n in 3:
				draw_rect(Rect2(page+Vector2(4,2+2*n),Vector2(9,1)),Color("c3ad8f"))
				var done=8 if line>n else int(8*smoothstep(0.,.85,stroke)) if n==line else 0
				draw_rect(Rect2(page+Vector2(4,2+2*n),Vector2(done,1)),Color("5a5151"))
		else:
			draw_rect(Rect2(-19,-44,26,6),Color("201c22"))
			for k in 10:
				for j in 2:draw_rect(Rect2(-18+2*k,-43+2*j,1,1),Color("85acb8"))
			draw_rect(Rect2(-9,-40,7,1),Color("d5ddd4"))
			draw_rect(Rect2(8,-45,12,8),Color("383644"))
			draw_circle(Vector2(14,-41),3.,Color("17202b"))
	for s in [-1,1]:
		var knee=Vector2(s*lerpf(4.,8.,blend),-10.-(7.*blend if study else 0.)).round()
		var shoe=knee+Vector2(s,8 if study else 7)
		var leg=PackedVector2Array([Vector2(s*4,-14),knee,shoe])
		segments(leg,ink,8.5)
		segments(leg,leg_color,6.)
		draw_rect(Rect2(shoe-Vector2(4,2),Vector2(9,5)),ink)
		draw_rect(Rect2(shoe-Vector2(3,1),Vector2(7,2)),Color("8e6746"))
		if not study:draw_rect(Rect2(shoe-Vector2(2,6),Vector2(5,4)),skin)
	if study:
		draw_rect(Rect2(-8,-24,16,14),ink)
		draw_rect(Rect2(-7,-23,14,12),cloth.darkened(.17))
		draw_line(Vector2(-3,-23),Vector2(-7,-17),Color("50312b"),2)
	sprite_part(frame,0,0,64,35,pos,ratio)
	sprite_part(frame,25,35,14,8,pos,ratio)
	for s in [-1,1]:
		var shoulder=Vector2(s*8.5,yy+30*ratio.y)
		var target=Vector2(5*s,-11.5)
		var style="lap"
		var tap=sin(beat*13.+s*1.1)
		if typing_keys:
			target=Vector2(-14+sin(beat*4.) if s<0 else 14+sin(beat*3.),-39.+(.5*tap if s<0 else sin(beat*3.5)))
			style=("keys" if tap<.4 else "tap") if s<0 else "mouse"
		elif writing:
			target=Vector2(12+3*travel,-31.+line*.65+sin(beat*33.)*.39) if s>0 else Vector2(-13,-30)
			style="pen" if s>0 else "keys"
		var hand=Grip.arm(self,shoulder,Vector2(s*9.5,shoulder.y+10.).lerp(target,blend),s,skin,cloth,Vector2(s,1.3))
		if writing and s==1 and blend>.88:
			var tip=Vector2(11.+travel*6.,-39.5+line*2.+sin(beat*33.)*.46)
			var butt=hand+(hand-tip).normalized()*4.
			draw_line(tip,butt,ink,2.35)
			draw_line(tip.lerp(butt,.17),butt,Color("ffc555"),1.2)
			draw_line(butt.lerp(tip,.17),butt,Color("d47961"),1.1)
		Grip.palm(self,hand,s,skin,style if blend>.51 else "loose")
	if study and blend>.28:
		# Backrest hides the hips; shoes stay tucked beneath the desk.
		draw_rect(Rect2(-14,-16,28,9),ink)
		draw_rect(Rect2(-13,-15,26,7),Color("22596c" if typing_keys else "84412f"))
		draw_rect(Rect2(-13,-15,26,2),Color("d59059"))
		draw_rect(Rect2(-13,-9,26,1),Color("572c25"))
		for s in [-1,1]:
			draw_rect(Rect2(s*10,-12,2,2),Color("efb56c"))
			draw_rect(Rect2(s*10-1,-7,4,7),ink)
			draw_rect(Rect2(s*10,-7,2,6),Color("9e5c3b"))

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
		segments(leg,rim,8.)
		segments(leg,Color("496785"),5.)
		draw_rect(Rect2(11*side-4,-8,9,4),rim)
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
