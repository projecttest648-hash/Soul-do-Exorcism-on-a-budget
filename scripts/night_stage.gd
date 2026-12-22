extends Node2D
# Lives and dies with one map. Only the strength of the haunting travels.
var g
var w
var clock=0.
var blink=0.
var wait=0.
var ghost=Vector2.ZERO
var follow=0.
var prop
var base=Vector2.ZERO
var event=0.
var amber=0.
var last_light=-1.
var marked=false
var shade
var party=0.
var festival=-1
func setup(game):
	g=game
	w=g.world
	z_index=389
	shade=g.actor.get_node("FootShadow")
	wait=randf_range(16.,38.)
	ghost=g.actor.position*.5

func lighting():
	if not is_instance_valid(g.time_button):return
	var minutes=g.game_minutes
	var sunlight=g.time_button.daylight
	var angle=clampf((minutes-720.)/395.,-1,1)
	if w.is_indoor():angle=0.
	shade.scale=Vector2(1.+absf(angle)*sunlight*.85,1.+sunlight*.2)
	shade.position.x=roundf(angle*sunlight*14.)
	shade.color=Color(.015,.029,.055,.25+.16*sunlight)
	amber=0. if w.is_indoor() else .075*(1.-smoothstep(0.,140.,minf(absf(minutes-386.),absf(minutes-1055.))))
	if absf(last_light-amber)>.001:
		last_light=amber
		queue_redraw()

func arrive():
	var state=g.vigil.estate.town.d
	if state.shadow<=0 or g.vigil.estate.x.haunt<1:return
	state.shadow-=1
	follow=7.
	ghost=g.actor.position*.5+Vector2(-75,-30)
	g.mission.sounds.play("step189",-13,.79)

func disturb():
	if event>0:return
	prop=null
	if w.is_indoor():
		var items=[]
		for node in w.get_children():
			if node.has_meta("furniture"):items.append(node)
		if not items.is_empty():
			prop=items.pick_random()
			base=prop.position
	event=3.
	g.mission.sounds.play("knock",-12,.71)

func advance(dt):
	clock+=dt
	blink+=dt
	if blink<(.095 if g.vigil.prefs.low else .045):return
	dt=blink
	blink=0.
	if not is_instance_valid(shade) or not is_instance_valid(g.time_button):return
	lighting()
	var h=g.vigil.estate.x.haunt
	var night=g.time_button.is_night
	var at=g.actor.position*.5
	if night and not w.wild and not w.passage and not g.city.road.driving and (h>=25 or (g.quest_step>=g.Step.DONE and w.downpour)):
		wait-=dt*(1.5 if w.downpour else 1.)
		if wait<=0:
			wait=randf_range(65.,115.)
			disturb()
	if event>0:
		event=maxf(0,event-dt)
		if is_instance_valid(prop):
			var lift=sin(PI*event/3.)
			prop.position=base+Vector2(roundf(sin(clock*31)*3*lift),-roundf(6*lift))
			if event==0:
				prop.position=base
				g.mission.sounds.play("drop189",-11)
		queue_redraw()
	if follow>0:
		follow=maxf(0,follow-dt) if h>0 else 0.
		ghost=ghost.move_toward(at,dt*19.)
		if ghost.distance_to(at)<20.:follow=minf(.35,follow)
		queue_redraw()
	if party>0:
		party=maxf(0.,party-dt)
		queue_redraw()
	if marked or h>=50 or clock<.48:queue_redraw()
	marked=h>=50

func celebrate(date):
	festival=date
	party=6.
	g.mission.sounds.play("bell145",-8,1.12)

func _draw():
	if not is_instance_valid(g) or g.closing or g.world!=w or not is_instance_valid(g.actor):return
	if amber>.001:draw_rect(Rect2(0,0,688,384),Color(1.,.55,.19,amber))
	if clock>0 and clock<.3:
		draw_rect(Rect2(0,0,688,384),Color(.02,.05,.08,.29*(1.-smoothstep(0.,.3,clock))))
	var at=g.actor.position*.5
	var h=g.vigil.estate.x.get("haunt",0)
	if follow>0:
		var fade=smoothstep(0.,.65,follow)*smoothstep(0.,.7,7.-follow)
		var height=w.adult_height()*1.55
		var origin=ghost-Vector2(height*.5,height)
		var texture=g.vigil.estate.cast.frame("Luz",clock)
		draw_texture_rect(texture,Rect2(origin,Vector2.ONE*height),false,Color(.11,.17,.23,.62*fade))
		for dx in [-2,2]:draw_rect(Rect2(ghost.x+dx,ghost.y-height*.7,1,1),Color(.7,1,.91,fade))
	if event>0:
		var phase=1.-event/3.
		if w.is_indoor():
			var p=Vector2(168+21*phase,66)
			if w.home_plan and w.home_plan.mirrored:p.x=688-p.x
			var shade_color=Color(.025,.04,.07,.91*sin(PI*phase))
			draw_circle(p,5,shade_color)
			draw_rect(Rect2(p.x-7,p.y+4,14,7),shade_color)
		else:
			for i in 4:
				if phase>.17*i:draw_circle(at+Vector2((i%2)*4-2,54-i*10),2,Color(.39,.68,.68,.65*(1.-phase)))
	if h>=50 and not w.passage:
		for j in 5:
			var t=fposmod(clock*1.2+j*.21,1.)
			var p=at+Vector2(sin(j*4.+t*4.)*12.,-w.adult_height()*t)
			draw_rect(Rect2(p.round(),Vector2(2,4)),Color(.49,.85,.81,sin(t*PI)*.6))
	if party>0:
		for j in 14:
			var u=fposmod((6.-party)*.51+j*.07,1.)
			var p=at+Vector2(cos(j*2.4)*46.*u,-20.-u*(45+j%4*10))
			var color=Color("f4be75" if festival in [300,301] else (["ef9a72","9ae1ba","ffd87e"][j%3]))
			color.a=sin(u*PI)*minf(1.,party)
			draw_rect(Rect2(p.round(),Vector2(2,3)),color)
			if festival>=345:draw_rect(Rect2((p-Vector2(1,0)).round(),Vector2(4,1)),color)
