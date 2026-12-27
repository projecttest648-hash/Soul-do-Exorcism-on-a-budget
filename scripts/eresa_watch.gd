extends Node2D
## A pursuer heard on the boards, distinct from the visible mother and child.
var w
var hiding=""
var behind=Vector2(344,146)
var elapsed=0.
var next_step=2.
var steps=0
var locked=0.
var startle=0.
var safety=0.
var once=false
var facing=Vector2.UP
var feet=Vector2.ZERO
var changed=false
var watching=false
var veil
var hush=0.
var search=0.
var last_spot=""
var noise=0.
var recent=0.
var last_feet=Vector2.ZERO
var threat=0.
var landing=Vector2.ZERO
var launch=Vector2.ZERO
var next_throw=12.
var blink=0.
const SHUT=Color("1b1320")
const RUST=Color("805345")
const BRASS=Color("eab675")
func install(host):
	w=host
	veil=Node2D.new()
	veil.z_index=420
	add_child(veil)
	veil.draw.connect(overlay)

func hide_at(id):
	var game=w.estate.g
	var spot=1 if id=="bed" else 2
	var data=w.estate.x
	var now=w.estate.v.data.seconds
	var repeated=(id==last_spot and recent>0) or (data.last_hide==spot and data.search_until>now)
	hiding="" if id=="unhide" else id
	if hiding!="":
		data.last_hide=spot
		data.search_until=now+35
		last_spot=id
		recent=18.
		search=randf_range(2.5,4.3) if (repeated or noise>0.) and w.estate.x.ending!=2 else 0.
	game.actor.visible=hiding==""
	game.mission.sounds.play("knock",-5,.64)
	safety=4.
	if hiding!="":
		locked=0.
		behind=Vector2(344,175)
		w.settle(game.mission.sounds)
		game.life.toast(w.estate.t("Wag kang gagalaw. Pakinggan mo ang mga yapak.","Stay still. Listen to the footsteps."))
		hush=1.4
	game.update_world()
	veil.queue_redraw()

func tick(dt,at,sounds):
	var book=w.estate
	if not book or not book.open():return
	var game=book.g
	feet=at
	elapsed+=dt
	queue_redraw()
	veil.queue_redraw()
	if book.x.ending==2:
		locked=0.
		startle=0.
		return
	safety=maxf(0.,safety-dt)
	locked=maxf(0.,locked-dt)
	startle=maxf(0.,startle-dt)
	recent=maxf(0.,recent-dt)
	blink=maxf(0.,blink-dt)
	noise=maxf(0.,noise-dt)
	if last_feet!=Vector2.ZERO and last_feet.distance_to(at)>dt*83. and game.ext.input.sprint() and game.life.can_run():noise=2.8
	last_feet=at
	if hiding!="":
		threat=0.
		if search>0.:
			search-=dt
			if search<=0.:
				hide_at("unhide")
				game.life.fright(5.)
				book.haunt(10)
				sounds.play("knock",-1,.6)
				game.life.toast(book.t("Nahanap ka. Lumipat ng taguan.","It found you. Change hiding places."))
				return
		if hush>0.:
			hush-=dt
			if hush<=0. and search<=0 and book.x.calm_until<=book.v.data.seconds:
				book.x.calm_until=book.v.data.seconds+24
				game.life.fright(-6)
				sounds.play("wind",-8,.84)
		return
	if threat>0.:
		threat-=dt
		if threat<=0.:
			sounds.play("knock",-3,.9)
			if at.distance_to(landing)<26:
				game.life.fright(7.)
				book.haunt(15)
				game.life.tiredness(-10.)
				blink=.55
	elif elapsed>=next_throw and at.y<293:
		next_throw=elapsed+randf_range(15.,31.)
		threat=1.6
		landing=at
		launch=Vector2(112 if at.x>344 else 550,140)
		sounds.play("wind",-4,1.32)
	var toward=feet.direction_to(Vector2(188,64)).dot(facing)
	if toward<-.25 and watching:changed=not changed
	if toward>.35:watching=true
	elif toward<-.25:watching=false
	if elapsed<next_step or safety>0.:return
	steps+=1
	var dist=behind.distance_to(at)
	var upstairs=w.area!="eresa_hall"
	# Stops dead when looked at. Slow retreat buys the player time.
	var seen=feet.direction_to(behind).dot(facing)>.55
	behind=behind.move_toward(at,(-11 if seen and noise<=0. else (37 if noise>0. else 24)))
	behind=behind.clamp(Vector2(77,150),Vector2(608,325))
	next_step=elapsed+randf_range(.75,1.25)*(.37 if noise>0. else (.61 if upstairs else .87))+(randf_range(.7,1.7) if steps%4==0 else 0.)
	if book.x.ending==1:next_step+=1.6
	if not seen or upstairs:
		sounds.play("estate_step",-3.-minf(14.,dist*.045),.84+.15*(steps%2))
	if w.area in w.ROOMS and not once and steps>=5 and at.y<305 and book.x.n<10:
		locked=5.5
		once=true
		sounds.play("knock",1,.53)
		game.life.toast(book.t("Kumandado ang pinto. Huwag maingay.","The door locked. Keep quiet."))
	if not seen and dist<42 and steps>3:
		var fear=game.life.state.fear
		safety=12.
		behind=Vector2(590 if at.x<344 else 92,170)
		if fear>=65 and book.v.prefs.flash and not book.v.prefs.low:
			startle=.86
			sounds.play("appear",-4,.76)
		else:sounds.play("wind",-5,.76)
		game.life.fright(4)

func _draw():
	if not w.estate or not w.estate.open():return
	var book=w.estate
	if w.area=="eresa_hall" and book.x.ending!=2:
		for i in 17:
			var mote=Vector2(436+sin(i*1.75+elapsed*.7)*26,117-fposmod(elapsed*8+i*39,65.))
			draw_rect(Rect2(mote.round(),Vector2(1,2)),Color(.51,.87,.88,.24+.18*sin(i+elapsed*2.)))
		for side in [-1,1]:
			for j in 5:
				var p=Vector2(344+side*(90+j*29),234+j%2*29)
				draw_polyline(PackedVector2Array([p,p+Vector2(7,-2),p+Vector2(5,2),p+Vector2(17,1)]),Color("14131ac4"),1)
	if w.area=="eresa_hall" and book.x.n>=6:
		for i in 6:
			draw_rect(Rect2(277,119+i*5,26,5),SHUT)
			draw_rect(Rect2(277,119+i*5,26,1),RUST)
		draw_arc(Vector2(290,134),4,0,TAU,12,BRASS,2)
		draw_circle(Vector2(290,134),10,Color(1.,.8,.4,.14+.08*sin(elapsed*3)))
	if book.x.ending==2:return
	if threat>0:
		var u=clampf((1.6-threat)*.83,0.,1.)
		var obj=launch.lerp(landing,u)-Vector2(0,55*sin(PI*u))
		draw_circle(landing,26,Color("ae4a393f"))
		draw_arc(landing,26,0,TAU,22,Color("ed9465"),1.5)
		draw_set_transform(obj,u*TAU*1.6,Vector2.ONE)
		draw_rect(Rect2(-9,-6,18,12),SHUT)
		draw_rect(Rect2(-8,-5,16,10),RUST)
		draw_rect(Rect2(-6,-4,2,8),BRASS)
		draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	if blink>0:
		draw_string(ThemeDB.fallback_font,feet-Vector2(13,60),"-10",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("ff9567"))
	if w.area=="eresa_hall" and changed:
		draw_rect(Rect2(158,48,64,33),Color("111726"))
		for i in 3:
			var x=169+i*19
			draw_circle(Vector2(x,64-4*(i%2)),8,SHUT)
			draw_rect(Rect2(x-8,70,16,10),SHUT)
			for dx in [-3,3]:draw_rect(Rect2(x+dx,63-4*(i%2),2,2),BRASS)
	# The watcher's face is confined to the glass, never drawn in the room.
	if w.area in ["eresa_hall","eresa_suite"]:
		var c=Vector2(465,105) if w.area=="eresa_hall" else Vector2(517,80)
		if feet.distance_to(c)<160. and sin(elapsed*1.43)>.0:
			var tex=book.cast.frame("Maniningil",elapsed)
			draw_texture_rect_region(tex,Rect2(c-Vector2(12,18),Vector2(24,36)),Rect2(11,2,26,40),Color(.7,1.,1.,.78))
			draw_line(c+Vector2(-10,10),c+Vector2(9,-12),Color("a5e4eb8e"))
	if locked>0.:
		for s in [-1,1]:
			var x=344+roundf(s*(16+31*smoothstep(5.15,5.5,locked)))
			draw_rect(Rect2(x-16,313,32,51),SHUT)
			for j in 4:draw_rect(Rect2(x-15+j*8,315,6,46),RUST)
			for y in [322,353]:draw_rect(Rect2(x-16,y,32,4),SHUT)
		draw_rect(Rect2(337,334,14,10),BRASS)
		draw_rect(Rect2(343,336,2,5),SHUT)

func overlay():
	if not w.estate:return
	if hiding!="":
		veil.draw_rect(Rect2(0,0,688,384),Color("050816ac"))
		var vertical=hiding=="wardrobe"
		for j in [0,1]:
			var r=Rect2(j*388,0,300,384) if vertical else Rect2(0,j*229,688,155)
			veil.draw_rect(r,Color("080c16f6"))
			veil.draw_rect(r.grow(-4),Color("322430"),false,2)
		var x=344+sin(elapsed*6)*18 if search>0. else 140+fposmod(elapsed*73,400)
		if search>0.:veil.draw_rect(Rect2(x-23,191,12,3),Color("ff714f"))
		veil.draw_rect(Rect2(x,191,17,2),Color("efc28d"))
	if startle<=0.:return
	var u=1.-startle/.86
	var a=minf(1.,startle*3.)
	veil.draw_rect(Rect2(0,0,688,384),Color(.02,.025,.06,.76*a))
	var tex=w.estate.cast.frame("Maniningil",elapsed,true,false,"dash")
	var height=132+120*smoothstep(.0,.33,u)
	veil.draw_texture_rect_region(tex,Rect2(Vector2(344,192)-Vector2(.43,.5)*height,Vector2(.86,1)*height),Rect2(9,1,30,35),Color(1,.78,.64,a))
	for j in [0,1]:veil.draw_rect(Rect2(0,329*j,688,55),SHUT)
